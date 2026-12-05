# Task 8: POSIX Signals and Signal Masking

Category: After Mids

## Objective

Show how a process behaves with the default signal action, with a custom signal handler, and with a signal blocked using a signal mask.

## Files

| File | Purpose |
| --- | --- |
| `signal_demo.c` | Runs five phases that demonstrate signal handling |
| `Makefile` | Build rules (links the math library) |

## Key Concepts

**Signal.** A software interrupt sent to a process by the kernel or by another process. Each signal is an integer.

| Signal | Number | Typical cause |
| --- | --- | --- |
| SIGINT | 2 | Ctrl+C |
| SIGKILL | 9 | Force kill (cannot be caught or blocked) |
| SIGSEGV | 11 | Invalid memory access |
| SIGALRM | 14 | Timer expired, or `kill -ALRM <pid>` |

**Default action.** Every signal has one. For SIGINT it is to terminate the process.

**Signal handler.** A function written by the programmer that runs instead of the default action.

**Signal mask (blocking).** A set of signals that the process asks the kernel to hold back. A blocked signal is not lost. It becomes pending and is delivered when the signal is unblocked.

## How the Kernel Decides

The kernel keeps two bitmasks for each process:

1. The blocked mask: signals currently held back.
2. The pending mask: signals that arrived but are blocked.

When a signal arrives:

- If it is in the blocked mask, it is placed in the pending set.
- If not, it is delivered at once: the handler runs, or the default action happens.

## Important Calls and Structures

```c
struct sigaction act;
act.sa_handler = my_sig_handler;   // function to run
act.sa_flags = 0;
sigemptyset(&act.sa_mask);         // block no extra signals while the handler runs

sigaction(SIGINT, &act, NULL);     // install the handler
```

| Call | Purpose |
| --- | --- |
| `sigemptyset(&set)` | Make the set empty |
| `sigfillset(&set)` | Put every signal in the set |
| `sigaddset(&set, sig)` | Add one signal |
| `sigdelset(&set, sig)` | Remove one signal |
| `sigprocmask(how, &set, &old)` | Change the blocked mask |

Values for `how`:

| Value | Effect |
| --- | --- |
| `SIG_BLOCK` | Add the signals in the set to the blocked mask |
| `SIG_UNBLOCK` | Remove the signals in the set from the blocked mask |
| `SIG_SETMASK` | Replace the blocked mask with the set |

## Code Explanation

Each phase runs a long loop of `sin()` calculations (1 billion iterations by default, around 3 to 5 seconds) to keep the process busy while you send signals.

| Phase | What happens | What to try |
| --- | --- | --- |
| 1. Before handler | Default actions are active | Press Ctrl+C. The program is killed. |
| 2. Install handler | `sigaction` is called for SIGINT and SIGSEGV | No visible output |
| 3. After handler | Handler is active | Press Ctrl+C. It prints `Handler called for 2` and keeps running. |
| 4. Block SIGALRM | `sigprocmask(SIG_BLOCK, ...)` | From another terminal run `kill -ALRM <pid>`. Nothing happens, the signal is pending. |
| 5. Unblock SIGALRM | `sigprocmask(SIG_UNBLOCK, ...)` | The pending signal is delivered now |

`#define _POSIX_C_SOURCE 200809L` at the top enables the modern POSIX signal declarations.

## Build and Run

The `sin()` function is in the math library, so `-lm` is needed:

```bash
gcc -Wall -Wextra signal_demo.c -o signal_demo -lm
./signal_demo
```

The loop length can be changed at compile time for faster tests:

```bash
gcc -Wall -Wextra -DLOOP_COUNT=100000000 signal_demo.c -o signal_demo -lm
```

## Sample Output

Pressing Ctrl+C twice during phase 3:

```text
Before handler is installed
After handler is installed
^CHandler called for 2
^CHandler called for 2
SIGALRM is now blocked
```

## What Happens in Phase 5

No handler is installed for SIGALRM. If a SIGALRM was sent during phase 4, it is delivered the moment it is unblocked, and the default action for SIGALRM is to terminate the process. The shell then prints `Alarm clock`, and the last two lines of the program are not printed. This shows clearly that the signal was held while blocked and not discarded.

If no SIGALRM is sent, the program prints `SIGALRM is now unblocked` and exits normally.

## Notes

- `SIGKILL` and `SIGSTOP` can never be caught, blocked or ignored.
- Calling `printf` inside a handler is used here only for demonstration. It is not async-signal-safe. Real programs should use `write()` or set a flag in the handler.

## Common Mistakes

- Forgetting `-lm` when compiling, which gives an undefined reference to `sin`.
- Thinking that a blocked signal is discarded. It stays pending.
- Using `signal()` instead of `sigaction()`. `sigaction` has more reliable, portable behavior.
- Expecting SIGKILL to be handled.
