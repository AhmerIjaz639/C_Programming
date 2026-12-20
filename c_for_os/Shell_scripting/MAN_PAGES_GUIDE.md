# Finding answers with man pages only (exam mode)

No internet in the exam. Practise with the browser closed.

| Need | Command |
|---|---|
| Find a command by topic | `man -k "word count"` or `apropos copy` |
| One-line description | `whatis wc` |
| Read a command | `man wc` |
| Bash built-ins (`read`, `test`, `cd`...) | `help read`, `help test` |
| Bash syntax (loops, functions, `[[ ]]`) | `man bash`, then search `/Compound Commands` |
| Operators of `[ ]` | `man test` or `help test` |

## Inside a man page
| Key | Action |
|---|---|
| `/word` + Enter | search forward, `n` next, `N` previous |
| `g` / `G` | top / bottom |
| `q` | quit |

Read in this order: **SYNOPSIS** (usage), **DESCRIPTION / OPTIONS** (flags), **EXAMPLES**, **SEE ALSO**.

## Useful searches inside `man bash`
- `/Parameter Expansion` for `${var%pattern}` and friends
- `/Conditional Expressions` for all `[ ]` and `[[ ]]` tests
- `/Arithmetic Evaluation` for `$(( ))`
- `/REDIRECTION` for `>`, `2>&1`, here-docs
- `/Shell Function Definitions`

## Drills (time yourself, 5 minutes each)
1. Find the option of `sort` that sorts numerically.
2. Find how to make `cut` use a comma as separator.
3. Find how `wc` counts only words.
4. Find the `test` operator that checks "file exists and is not empty".
5. Find how to print only the file name from a path (`basename`).
6. Find the `tar` flag combination to create, list and extract.
7. Find how `read` shows a prompt (`help read`).
