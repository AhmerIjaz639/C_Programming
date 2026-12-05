# Task 13: Multithreaded TCP Server and Dining Philosophers

Category: After Mids

This task has two parts: a multithreaded TCP server that converts 32-bit numbers by hand, and the dining philosophers problem solved with threads and System V semaphores.

## Files

| File | Part | Purpose |
| --- | --- | --- |
| `threaded_server.c` | A | Server that creates a thread per client and converts byte order manually |
| `threaded_client.c` | A | Client that sends 32-bit numbers and prints the replies |
| `dining.c` | B | Dining philosophers with threads and semaphores |
| `Makefile` | Both | Build rules (uses `-pthread`) |

---

## Part A: Multithreaded TCP Server

### Process versus Thread

| | Process (`fork`) | Thread (`pthread`) |
| --- | --- | --- |
| Memory | Own copy of memory | Shares memory with the other threads |
| Cost to create | Heavy | Light |
| Communication | Needs IPC | Can use shared variables |

```
Process with threads (shared memory)
+-----------------------------------------+
| Code | Heap | Global variables           |
+-----------------------------------------+
      |           |            |
  Thread 1    Thread 2     Thread 3
 (client 1)  (client 2)   (client 3)
```

### Manual 32-bit Byte Swap

Instead of calling `htonl()`, the program swaps the four bytes with shifts and masks:

```c
static uint32_t swap32(uint32_t v)
{
    return ((v & 0x000000FFu) << 24) |   // byte 0 goes to byte 3
           ((v & 0x0000FF00u) << 8)  |   // byte 1 goes to byte 2
           ((v & 0x00FF0000u) >> 8)  |   // byte 2 goes to byte 1
           ((v & 0xFF000000u) >> 24);    // byte 3 goes to byte 0
}
```

Example: `0x12345678` becomes `0x78563412`.

The program uses `<endian.h>` to check the machine type. On a little-endian CPU `my_htonl` swaps the bytes. On a big-endian CPU it returns the value unchanged. `my_ntohl` does the same operation in reverse.

### Server Code Explanation

1. A listening socket is created, bound to the port and put in listen mode. `SO_REUSEADDR` lets the server restart quickly on the same port.
2. For each client, a `struct client_info` is allocated with `malloc`. It holds the client socket and address.
3. `pthread_create` starts a thread running `handle_client`, and `pthread_detach` lets the system release the thread automatically when it ends, so `pthread_join` is not needed.
4. `handle_client` loops:
   - `recv(..., MSG_WAITALL)` waits until all 4 bytes have arrived. Without this flag, `recv` might return after only part of the number.
   - `my_ntohl` converts the number to host order.
   - The server adds 1, converts back with `my_htonl` and sends the reply.
5. When the client disconnects, the thread closes the socket and frees the `client_info` memory.

The memory is allocated by the main thread and freed by the worker thread. Passing the address of a local variable instead would be a bug, because the next loop iteration would overwrite it.

### Build and Run

```bash
make

# Terminal 1
./threaded_server 8080

# Terminal 2 (more than one client can run at the same time)
./threaded_client 127.0.0.1 8080 1 255 65535
```

Client output:

```text
Sent 1, server replied 2
Sent 255, server replied 256
Sent 65535, server replied 65536
```

Server output:

```text
Threaded server listening on port 8080
Thread: received 1 from client
Thread: received 255 from client
Thread: received 65535 from client
```

---

## Part B: Dining Philosophers

### The Problem

Five philosophers sit around a table with five chopsticks, one between each pair. Each philosopher repeats: think, pick up two chopsticks, eat, put them down. A philosopher needs both the left and the right chopstick to eat.

```
Philosopher i uses chopsticks i (left) and (i + 1) % 5 (right)

P0: 0, 1     P1: 1, 2     P2: 2, 3     P3: 3, 4     P4: 4, 0
```

### Deadlock

If all five pick up their left chopstick at the same moment, each holds one and waits for the one held by the neighbor. Nobody can proceed and nobody lets go. This is a circular wait, and it is a deadlock.

### Solution: Asymmetric Pickup

Philosophers 0 to 3 pick up the left chopstick first, then the right one. Philosopher 4 picks up the right one first, then the left one. This breaks the circle, so a deadlock cannot form.

```c
int first  = (id == N - 1) ? right : left;
int second = (id == N - 1) ? left  : right;
```

### Implementation

- One System V semaphore set with 5 semaphores. Each semaphore is one chopstick. Value 1 means free, value 0 means in use.
- `lock_chopstick(n)` is the P operation (value minus 1, waits if 0).
- `unlock_chopstick(n)` is the V operation (value plus 1).
- Each philosopher is a thread running `philosopher()`.
- `main` creates the set, starts 5 threads, sleeps for `RUN_SECONDS` (15 by default), stops the threads, and removes the semaphore set with `IPC_RMID`.

### How the Program Stops

A simple approach is to call `pthread_cancel` on every thread, but this can hang. A thread blocked inside `semop` is not at a cancellation point, so it never acts on the cancel request, and `pthread_join` waits forever.

This program uses a stop flag instead:

1. `main` sets the atomic flag `stop`.
2. `lock_chopstick` uses `semtimedop` with a 100 ms timeout in a loop, so a waiting thread checks the flag every 100 ms.
3. If a philosopher is stopped while holding one chopstick, it puts it back before exiting.
4. `main` joins all threads and removes the semaphore set cleanly.

### Build and Run

```bash
gcc -Wall -Wextra -pthread dining.c -o dining
./dining
```

Sample output (order varies on each run):

```text
Philosopher #2 wants to eat
Philosopher #2 GOING TO EAT
Philosopher #4 wants to eat
Philosopher #4 GOING TO EAT
Philosopher #0 wants to eat
...
Main: Time up! Cleaning up...
Main: Semaphores cleaned up. Exiting.
```

For a shorter test run: `gcc -Wall -Wextra -pthread -DRUN_SECONDS=4 dining.c -o dining`.

---

## Common Mistakes

- Forgetting `-pthread` when compiling.
- Passing the address of a loop variable to `pthread_create`. Use an array such as `ids[i]`.
- Using `recv` without `MSG_WAITALL` for fixed-size data.
- Forgetting to free memory allocated for the thread, or freeing it twice.
- Letting every philosopher use the same pickup order, which can deadlock.
- Leaving the semaphore set in the kernel (check with `ipcs -s`, remove with `ipcrm -S 789`).
