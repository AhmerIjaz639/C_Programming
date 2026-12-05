# Task 7: System V Semaphores (Donut Shop)

Category: After Mids

## Objective

Use a System V semaphore set to control access to shared resources. A shop has three kinds of donuts, and a customer must receive all the donuts requested together, or wait until they are all available.

## Files

| File | Purpose |
| --- | --- |
| `myheader.h` | Shared header: key, item indexes and `union semun` |
| `prod.c` | Customer program: shows stock, asks for donuts, takes them atomically |
| `restock.c` | Helper program: adds donuts back to the shop |
| `Makefile` | Build rules |

## The Problem

The shop starts with 2 Plain, 3 Chocolate and 4 Sugar donuts. Two customers arrive. If each one checks and takes donuts one item at a time, the CPU may switch between them in the middle. One customer can end up holding part of what the other needs, and both wait forever. This is a deadlock.

The solution is an all-or-nothing request: take every item together, or take nothing and sleep until everything is available.

## Key Concepts

**Semaphore.** A counter managed by the kernel. A value greater than 0 means the resource is available. A value of 0 means it is used up.

**Semaphore set.** System V semaphores always come as an array. Here the set has three semaphores, one per donut type:

| Index | Name | Starting value |
| --- | --- | --- |
| 0 | PLAIN | 2 |
| 1 | CHOC | 3 |
| 2 | SUGAR | 4 |

**Atomic operation.** `semop()` can apply several operations in one call. The kernel either applies all of them, or applies none and puts the process to sleep. No other process can see a half-finished state.

## Important Structures and Calls

```c
union semun {
    int val;                 // used to set one semaphore (SETVAL)
    struct semid_ds *buf;    // used to read kernel status (IPC_STAT)
    unsigned short *array;   // used to set or get the whole set (SETALL, GETALL)
};

struct sembuf {
    unsigned short sem_num;  // which semaphore in the set
    short          sem_op;   // what to do (see below)
    short          sem_flg;  // flags, normally 0
};
```

`union semun` must be defined by the program on Linux, so it is placed in `myheader.h`.

**The three meanings of `sem_op`:**

| Value | Meaning |
| --- | --- |
| Negative (for example -2) | Take 2. If fewer than 2 are available, the process sleeps until they are. |
| Positive (for example +5) | Add 5. Sleeping processes that can now proceed are woken. |
| Zero | Wait until the semaphore value becomes exactly 0. |

**System calls:**

| Call | Purpose |
| --- | --- |
| `semget(key, nsems, flags)` | Create or open a semaphore set |
| `semctl(id, 0, SETALL, arg)` | Set all values from `arg.array` |
| `semctl(id, 0, GETALL, arg)` | Read all values into `arg.array` |
| `semctl(id, 0, IPC_RMID)` | Remove the set |
| `semop(id, sops, nops)` | Apply `nops` operations atomically |

In `semctl(id, 0, SETALL, arg)` the `0` is ignored, because `SETALL` and `GETALL` always apply to the whole set.

## Code Explanation: prod.c

**Step 1: create or connect.**

```c
sem_id = semget(SEMKEY, NITEMS, IPC_CREAT | IPC_EXCL | 0666);
if (sem_id < 0) {
    sem_id = semget(SEMKEY, NITEMS, 0666);   // already exists, just connect
} else {
    // brand new set: set the starting stock to 2, 3, 4
}
```

`IPC_CREAT | IPC_EXCL` means "create only if it does not already exist". The first program to run creates the set and sets the starting stock. Every later program fails the create, connects to the existing set, and keeps the current stock. Stock is therefore never reset by accident.

**Step 2: read the stock** with `GETALL` and print it.

**Step 3: ask the user** for the number of Plain, Chocolate and Sugar donuts.

**Step 4: fill the operation cards.** One `sembuf` per requested item, with a negative `sem_op` so the counters are reduced.

**Step 5: call `semop` once** with all the cards. If any item is short, the process sleeps here until the full request can be satisfied.

**Step 6: read and print the new stock.**

### Note on zero quantities

Because `sem_op = 0` means "wait until the semaphore is zero", a request such as `5 0 0` must not create operation cards for the two items with quantity 0. The code skips items with quantity 0 and passes only the real operations to `semop`. Without this, the program would wait for Chocolate and Sugar to become exactly zero.

## Code Explanation: restock.c

A small helper used to demonstrate waking a sleeping process. It connects to the existing set and applies positive operations:

```bash
./restock 5 0 0     # add 5 Plain donuts
```

## Build and Run

```bash
make
./prod
```

Sample run (input `1 1 2`):

```text
Current values are Plain: 2, Chocolate: 3, Sugar: 4
Enter how many Plain, Chocolate and Sugar donuts you want: 1 1 2
New values are Plain: 1, Chocolate: 2, Sugar: 2
```

## Blocking Experiment

Use two terminals.

Terminal 1 asks for more Plain donuts than the shop has:

```bash
./prod
# Enter: 5 0 0
```

The program stops and waits. It does not crash and does not return.

Terminal 2 adds stock:

```bash
./restock 5 0 0
```

Terminal 1 wakes up immediately, takes 5 Plain donuts and prints the new values. This is process synchronization handled by the kernel.

## Inspecting and Removing the Set

```bash
ipcs -s            # list semaphore sets
ipcrm -S 456       # remove the set by key
```

The set stays in the kernel after the programs exit, so remove it when finished.

## Common Mistakes

- Forgetting to define `union semun`, which causes a compile error on Linux.
- Using a positive `sem_op` when the intention is to take items.
- Passing `sem_op = 0` for items that are not wanted, which makes the process wait for zero.
- Using `IPC_EXCL` without a fallback connect, which makes the second program fail.
- Leaving the semaphore set in the kernel after testing.
