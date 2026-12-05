# Task 14: Matrix Addition using a Thread Pool

Category: Before Mids (LAB MID EXAM Q)

## Objective

Add two 8 x 8 matrices using a pool of worker threads. A shared task queue is protected by a mutex, and condition variables put idle workers to sleep and wake them when needed.

## Files

| File | Purpose |
| --- | --- |
| `matadd.c` | Thread pool that computes C = A + B |
| `Makefile` | Build rules (uses `-pthread`) |

## Why a Thread Pool

- Creating one thread per task is expensive. With 10,000 tasks the system would run out of memory and waste time switching between threads.
- Workers that check the queue in a loop use the CPU even when there is no work. This is called busy waiting.

A thread pool creates a fixed number of worker threads once. They take tasks from a shared queue and sleep when the queue is empty.

## The Work

Each element is added independently:

```
C[i][j] = A[i][j] + B[i][j]
```

The work is split into tasks of `CHUNK = 2` rows each:

| Task | Rows |
| --- | --- |
| 0 | 0 and 1 |
| 1 | 2 and 3 |
| 2 | 4 and 5 |
| 3 | 6 and 7 |

There are 4 worker threads. Each takes one task at a time from the queue.

## Key Concepts

**Mutex (`pthread_mutex_t`).** A lock that allows only one thread at a time to use the shared queue, so two threads cannot take the same task or corrupt the queue.

```c
pthread_mutex_lock(&mtx);
// read or change the queue
pthread_mutex_unlock(&mtx);
```

**Condition variable (`pthread_cond_t`).** Lets a thread sleep until something happens.

| Call | Effect |
| --- | --- |
| `pthread_cond_wait(&cond, &mtx)` | Unlocks the mutex, sleeps, and locks the mutex again when woken |
| `pthread_cond_signal(&cond)` | Wakes one sleeping thread |
| `pthread_cond_broadcast(&cond)` | Wakes all sleeping threads |

Two condition variables are used:

- `work`: wakes workers when there is something to do or when the pool is shutting down.
- `fin`: wakes the main thread when all tasks are finished.

## Code Explanation

**Shared data**

```c
typedef struct { int r0, r1; } task_t;     // add rows r0 up to r1 - 1
static task_t queue[MAXTASK];
static int head = 0, tail = 0;             // take from head, add at tail
static int done = 0, total = 0;            // finished tasks and total tasks
static int stopping = 0;                   // shutdown flag
```

**Worker thread**

1. Lock the mutex.
2. While the queue is empty and the pool is not stopping, call `pthread_cond_wait(&work, &mtx)`.
3. If the queue is empty and `stopping` is set, unlock and exit.
4. Take a task from the queue and unlock the mutex.
5. Add the rows. No lock is needed here, because each task writes only its own rows of C.
6. Lock again, increase `done`, and if `done == total`, signal `fin`. Unlock.

The `while` loop around `pthread_cond_wait` is required. A thread must re-check the condition after waking up, because another thread may have taken the task first.

**Main thread**

1. Fills A and B (`A[i][j] = i + j`, `B[i][j] = 1`).
2. Pushes all tasks into the queue.
3. Starts the 4 workers.
4. Waits on `fin` until `done == total`.
5. Sets `stopping = 1` and calls `pthread_cond_broadcast(&work)`. Broadcast is needed because every sleeping worker must wake up to see the flag and exit. A single signal would wake only one.
6. Joins all workers and prints the result.

## Build and Run

```bash
gcc -Wall -Wextra -pthread matadd.c -o matadd
./matadd
```

## Output

```text
Thread 0 added rows 0 to 1
Thread 1 added rows 2 to 3
Thread 2 added rows 4 to 5
Thread 3 added rows 6 to 7

C = A + B:
  1  2  3  4  5  6  7  8
  2  3  4  5  6  7  8  9
  3  4  5  6  7  8  9 10
  4  5  6  7  8  9 10 11
  5  6  7  8  9 10 11 12
  6  7  8  9 10 11 12 13
  7  8  9 10 11 12 13 14
  8  9 10 11 12 13 14 15
```

The matrix is always the same. The lines that say which thread did which rows can differ from run to run, and one thread may even do all four tasks if it is fast. This is normal for threads.

## Common Mistakes

- Using `if` instead of `while` around `pthread_cond_wait`.
- Calling `pthread_cond_signal` instead of `pthread_cond_broadcast` at shutdown, which leaves some workers asleep and makes `pthread_join` hang.
- Holding the mutex while doing the addition, which removes all parallelism.
- Forgetting `-pthread`.
- Letting two tasks overlap the same rows, which creates a data race.
