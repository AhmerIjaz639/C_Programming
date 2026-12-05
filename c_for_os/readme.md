# C for Operating Systems: Lab Practice

A collection of C programs that demonstrate core Linux operating system concepts: processes, process creation, program execution, inter-process communication, synchronization, signals, network programming, remote procedure calls, and threads. Each task has its own folder with source code and a detailed README.

The work is divided into two groups:

- **Before Mids:** Tasks 1 to 6,14
- **After Mids:** Tasks 7 to 13

## Download

The Before Mids tasks, with all code and explanations, are also available as a single PDF for offline revision.

[![Download PDF](https://img.shields.io/badge/Download-PDF-blue?style=for-the-badge)](OS_Lab_Codes_Before_Mids.pdf?raw=true)

Direct link: [OS_Lab_Codes_Before_Mids.pdf](OS_Lab_Codes_Before_Mids.pdf?raw=true)

The After Mids (so far) tasks, with all code and explanations, are also available as a single PDF for offline revision.

[![Download PDF](https://img.shields.io/badge/Download-PDF-blue?style=for-the-badge)](OS_Lab_Codes_After_Mids.pdf?raw=true)

Direct link: [OS_Lab_Codes_Before_Mids.pdf](OS_Lab_Codes_After_Mids.pdf?raw=true)

**Note:** Task 14 (Thread Pool) was originally part of the Before-Mids tasks, but due to an organizational error, its code is included in the After-Mids PDF.

## Repository Structure

### Before Mids

| Folder | Topic | Main System Calls / Tools |
| --- | --- | --- |
| Task 1 | Process ID and Parent ID, Makefile | `getpid`, `getppid`, `make` |
| Task 2 | Process fan and process chain | `fork`, `wait` |
| Task 3 | Running programs in child processes | `fork`, `execl`, `wait` |
| Task 4 | Shared memory | `shmget`, `shmat`, `shmdt` |
| Task 5 | Message queues | `msgget`, `msgsnd`, `msgrcv` |
| Task 6 | Static library | `gcc -c`, `ar`, `-L`, `-l` |
| Task 14 | Matrix addition with a thread pool | `pthread_mutex_*`, `pthread_cond_*` |

### After Mids

| Folder | Topic | Main System Calls / Tools |
| --- | --- | --- |
| Task 7 | System V semaphores (donut shop) | `semget`, `semctl`, `semop` |
| Task 8 | Signals and signal masking | `sigaction`, `sigprocmask` |
| Task 9 | Concurrent TCP server using `fork()` | `socket`, `bind`, `listen`, `accept`, `connect` |
| Task 10 | Remote Procedure Call | `rpcgen`, `clnt_create` |
| Task 11 | TCP client and socket inspection | `netstat`, `ss` |
| Task 12 | Byte ordering (endianness) | `htons`, `ntohs`, `htonl`, `ntohl` |
| Task 13 | Multithreaded server and dining philosophers | `pthread_create`, `recv`, `semtimedop` |


## Requirements

- Linux or WSL
- `gcc`, `make`
- For Task 10: `rpcgen`, `libtirpc-dev`, `rpcbind`
- For Task 11: `netstat` (package `net-tools`) or `ss`, and optionally `nc`

---

# Part 1: Before Mids Concepts

## 1. Programs and Processes

A program is an executable file on disk. A process is a program that is running in memory. The kernel tracks each process using a Process Control Block (PCB), which stores the PID, parent PID, state and memory information.

- **PID:** unique number identifying a process.
- **PPID:** PID of the process that created it. For programs started from a terminal, the parent is the shell.

## 2. System Calls and Kernel Mode

A system call is a request from a user program to the kernel. When one is made, the CPU switches from user mode to kernel mode, the kernel performs the work, and control returns to the program. Calls such as `fork`, `exec`, `shmget`, `msgsnd`, `semop` and `socket` are system calls or thin wrappers around them.

## 3. Process Creation with fork()

`fork()` creates a copy of the calling process. It is called once and returns twice:

| Where | Return value |
| --- | --- |
| Child | `0` |
| Parent | Child's PID |
| Failure | `-1` |

Parent and child continue from the same point but have separate memory.

- **Process fan:** the parent creates all children (`if (childpid <= 0) break;`).
- **Process chain:** each child creates the next one (`if (childpid > 0) break;`).

## 4. Waiting and Zombie Processes

When a child exits, the kernel keeps a small record of it until the parent collects its exit status. If the parent never does, the child remains a zombie. `wait()` collects the status. To wait for all children use:

```c
while (wait(NULL) > 0);
```

A server can also ignore `SIGCHLD` so the kernel cleans up children automatically.

## 5. Executing Programs with exec

The `exec` family replaces the current process image with a new program. The PID stays the same. On success `exec` never returns. The usual pattern is `fork()`, then `exec` in the child, then `wait()` in the parent, which is how a shell runs commands.

```c
execl("/usr/bin/ls", "ls", "-l", NULL);   // NULL terminates the list
```

## 6. Inter-Process Communication (IPC)

Processes are isolated from each other, so the kernel provides IPC mechanisms. Tasks 4, 5 and 7 cover three System V mechanisms.

| Feature | Shared Memory | Message Queue | Semaphore |
| --- | --- | --- | --- |
| Purpose | Share data | Send messages | Synchronize access |
| Data model | Raw block of memory | Discrete typed messages | A set of counters |
| Speed | Fastest | Slower (copied through kernel) | Not for data transfer |
| Synchronization | None built in | Receiver blocks until a message arrives | Provides it |
| Key calls | `shmget`, `shmat`, `shmdt` | `msgget`, `msgsnd`, `msgrcv` | `semget`, `semctl`, `semop` |

All System V IPC objects are persistent. They remain in the kernel after the programs exit and must be removed manually.

```bash
ipcs -m / ipcrm -M <key>     # shared memory
ipcs -q / ipcrm -Q <key>     # message queue
ipcs -s / ipcrm -S <key>     # semaphore set
```

## 7. Libraries and the Build Process

A static library is an archive (`.a`) of object files. Its code is copied into the executable at link time.

```bash
gcc -c mymath.c                          # source to object
ar rcs libmymath.a mymath.o              # object to archive
gcc -o prog main.o -L. -lmymath          # link
```

The file must be named `lib<name>.a` and linked with `-l<name>`.

## 8. Makefiles

A Makefile describes targets, their dependencies and the commands to build them. Make rebuilds only what is out of date. Recipe lines must start with a TAB. `.PHONY` marks targets such as `run` and `clean` that do not correspond to files.

---

# Part 2: After Mids Concepts

## 9. Synchronization and Semaphores (Task 7)

When several processes share a resource, access must be coordinated, or they can corrupt data or deadlock.

A System V semaphore is a counter managed by the kernel, and it always comes as an array (a set). One `semop()` call can apply several operations atomically: either all succeed together, or the process sleeps until they can.

`sem_op` meanings in `struct sembuf`:

| Value | Meaning |
| --- | --- |
| Negative | Take that many. Sleep if not enough are available. |
| Positive | Add that many. Wake waiting processes. |
| Zero | Wait until the semaphore becomes exactly zero. |

`union semun` must be defined by the program on Linux and is used with `semctl` commands such as `SETALL` and `GETALL`. The pattern `IPC_CREAT | IPC_EXCL` followed by a plain `semget` lets the first program initialize the set while later programs just connect to it.

## 10. Signals (Task 8)

A signal is a software interrupt sent to a process.

| Signal | Number | Cause |
| --- | --- | --- |
| SIGINT | 2 | Ctrl+C |
| SIGKILL | 9 | Force kill, cannot be caught or blocked |
| SIGSEGV | 11 | Invalid memory access |
| SIGALRM | 14 | Timer or `kill -ALRM` |

- **Default action:** what the kernel does if the program does nothing (often terminate).
- **Handler:** a function installed with `sigaction()` that runs instead.
- **Blocking:** `sigprocmask()` holds signals back. A blocked signal becomes pending and is delivered when unblocked. It is not discarded.
- Build signal sets with `sigemptyset`, `sigfillset`, `sigaddset`, `sigdelset`.

## 11. TCP Sockets and Concurrent Servers (Tasks 9 and 11)

A socket is a network endpoint that behaves like a file descriptor. TCP is reliable and connection oriented.

| Side | Sequence |
| --- | --- |
| Server | `socket`, `bind`, `listen`, `accept`, `read`/`write`, `close` |
| Client | `socket`, `connect`, `read`/`write`, `close` |

A concurrent server creates a child process (or thread) for each client so it can serve many at once. After `fork()`, the child closes the listening socket and the parent closes the client socket.

`netstat -tp` or `ss -tpa` shows live connections, their TCP states (`LISTEN`, `ESTABLISHED`, `TIME_WAIT`) and the owning process.

## 12. Remote Procedure Call (Task 10)

RPC lets a program call a function on another machine as if it were local. The programmer writes an interface file (`.x`), the server function and the client. `rpcgen` creates the client stub, the server skeleton, the data encoding code (XDR) and a header.

- Server function name: `<procedure>_<version>_svc`, and it returns a pointer to a `static` result.
- Client call name: `<procedure>_<version>`.
- On modern Linux, compile with `-I/usr/include/tirpc` and link with `-ltirpc`. The `rpcbind` service must be running.

## 13. Byte Ordering (Tasks 12 and 13)

CPUs store multi-byte numbers in different orders. x86 is little-endian (low byte first). The network standard is big-endian (high byte first). Numbers must be converted before they are sent.

| Function | Purpose | Size |
| --- | --- | --- |
| `htons` / `ntohs` | Host to network and back | 16 bits |
| `htonl` / `ntohl` | Host to network and back | 32 bits |

A 32-bit swap can also be written by hand with shifts and masks. When reading fixed-size data from a socket, use `recv(..., MSG_WAITALL)` so partial reads do not happen.

## 14. Threads (Tasks 13 and 14)

A thread is a lightweight unit of execution. Threads in one process share the same memory, so creating them is cheaper than creating processes, and they can share variables directly. Compile with `-pthread`.

| Call | Purpose |
| --- | --- |
| `pthread_create` | Start a thread |
| `pthread_join` | Wait for a thread to finish |
| `pthread_detach` | Let the system clean up the thread when it ends |

## 15. Mutexes and Condition Variables (Task 14)

Shared data needs protection. A mutex allows one thread at a time into a critical section. A condition variable lets a thread sleep until a condition becomes true, instead of wasting CPU in a loop.

| Call | Purpose |
| --- | --- |
| `pthread_mutex_lock` / `unlock` | Enter and leave a critical section |
| `pthread_cond_wait` | Release the mutex, sleep, and re-lock when woken |
| `pthread_cond_signal` | Wake one waiting thread |
| `pthread_cond_broadcast` | Wake all waiting threads (used for shutdown) |

Always wait inside a `while` loop that rechecks the condition. A thread pool combines these tools: a fixed set of workers, a shared task queue protected by a mutex, and condition variables to sleep and wake.

## 16. Deadlock and the Dining Philosophers (Task 13)

A deadlock happens when processes wait for each other in a circle. It needs mutual exclusion, hold and wait, no preemption, and circular wait. Breaking any one condition prevents it. In the dining philosophers problem, the last philosopher picks up the chopsticks in the opposite order, which removes the circular wait.

---

# Quick Reference

| Need | Command |
| --- | --- |
| Compile with warnings | `gcc -Wall -Wextra -o out file.c` |
| Compile with threads | `gcc -Wall -Wextra -pthread -o out file.c` |
| Compile with math library | `gcc file.c -o out -lm` |
| Find a program path | `which ls` |
| Show shell PID | `echo $$` |
| List processes | `ps`, `ps aux` |
| Send a signal | `kill -INT <pid>`, `kill -ALRM <pid>` |
| List shared memory | `ipcs -m` |
| Remove shared memory | `ipcrm -M <key>` or `ipcrm -m <shmid>` |
| List message queues | `ipcs -q` |
| Remove message queue | `ipcrm -Q <key>` |
| List semaphore sets | `ipcs -s` |
| Remove semaphore set | `ipcrm -S <key>` |
| Show TCP connections | `netstat -tp` or `ss -tpa` |
| Generate RPC code | `rpcgen -C file.x` |
| List archive contents | `ar t libname.a` |

## Common Error Checklist

- Always check return values: `fork() == -1`, `shmget() == -1`, `shmat() == (void *)-1`, `msgget() == -1`, `semget() < 0`, `connect() < 0`.
- Always `return 1;` after an argument validation failure.
- Always terminate `execl` arguments with `NULL`.
- Always `wait()` for every child, or ignore `SIGCHLD` in servers.
- Use TAB characters in Makefiles.
- Remove IPC objects after testing.
- Print `pid_t` values with `(long)` and `%ld`.
- Convert port numbers and other multi-byte network data with `htons` and `htonl`.
- Use `-lm`, `-pthread` and `-ltirpc` where needed.
- Remember that `sem_op = 0` waits for zero, so skip items with quantity 0.
- Use `while`, not `if`, around `pthread_cond_wait`.

## Viva Questions

### Before Mids

1. Why does `fork()` return twice?
2. What is the difference between a process fan and a process chain?
3. What happens to the PID when `exec` is called?
4. Why does code after a successful `exec` never run?
5. Why does shared memory still exist after the writer exits?
6. Why does `msgsnd` not include `mtype` in the size?
7. What do `-L` and `-l` do in a link command?
8. What is a zombie process and how is it avoided?

### After Mids

9. Why does a semaphore set allow all-or-nothing allocation?
10. What are the three meanings of `sem_op`?
11. Why is `IPC_CREAT | IPC_EXCL` used followed by a second `semget`?
12. What is the difference between a blocked signal and an ignored signal?
13. Why can SIGKILL not be handled?
14. Why does the child close the listening socket after `fork()` in a server?
15. Why must the result variable in an RPC server function be `static`?
16. What does `rpcgen` generate?
17. What are little-endian and big-endian, and what does `htons` do?
18. What does `MSG_WAITALL` do?
19. What is the difference between a process and a thread?
20. What does `pthread_cond_wait` do with the mutex?
21. Why is `pthread_cond_broadcast` used at shutdown of a thread pool?
22. How does the asymmetric pickup prevent deadlock in the dining philosophers problem?

## How to Build Any Task

```bash
cd <task folder>
make            # if a Makefile is present
# or
gcc -Wall -Wextra -o program program.c
./program
```

Each task folder contains its own README with a full explanation of the code.



## Disclaimer & Community Contributions

**Disclaimer:**  
This project is provided for learning, exploration, and practical use. I do not guarantee that all code, documentation, implementations, or other materials in this repository are 100% correct, error-free, or complete.

There may be bugs, logical errors, security issues, outdated information, or other flaws that have not yet been identified.

**Found a Bug or Want to Improve Something?**

Contributions are welcome!

If you notice any mistakes, bugs, incorrect implementations, missing features, or areas for improvement, you are encouraged to:

- Open an Issue describing the problem.
- Suggest improvements.
- Submit a Pull Request with a fix or enhancement.

All contributions will be reviewed before being merged.

**Contributor Recognition:**

Contributors whose Pull Requests are accepted and merged will be credited by name in the project's README or Contributors section.

Your contribution deserves recognition!

Thank you to everyone who helps identify problems, improve code quality, and make this project better.

---

**Remember:** Contributions are welcome, but the project's original ownership and copyright remain with the original author, subject to the applicable contribution agreement.