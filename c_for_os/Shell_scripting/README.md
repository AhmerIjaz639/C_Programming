# OS Lab: Shell Scripting (A to Z)

Runnable, commented examples for the **shell scripting** part of the OS final lab:
intro to shell scripting, functions, `for` loops, `while` / `until` loops, plus the redirection and pipe basics that go with them.
Everything is plain bash. No internet or extra packages needed.

> Exam rules to practise for: no internet, only man pages, answers submitted as files, name and SID as the first comment,
> comments and indentation required, tar named `YOUR_SID.tar` (underscores).

## How to use this repo
```bash
git clone <this repo> && cd OS-Shell-Scripting
chmod +x */*.sh                     # give every script execute permission
./01_basics/hello.sh                # run one
bash -n 01_basics/hello.sh          # syntax check without running
bash -x 01_basics/hello.sh          # trace it line by line
```
Read the script, run it, **change it**, break it, fix it. Then do the practice questions without looking at the solutions.

## Contents (study in this order)
| Folder | What you learn | Scripts |
|---|---|---|
| `01_basics` | shebang, `chmod`, variables, quoting, arithmetic, `export` | hello, variables, quoting |
| `02_input_and_arguments` | `read`, `$1 $# $@ $?`, `shift` | read_input, arguments |
| `03_conditions` | `if/elif/else`, `[ ]`, `[[ ]]`, file tests, `case` | if_else, test_operators, file_tests, case_menu |
| `04_loops` | `for`, `while`, `until`, `break`, `continue`, reading files | for_loops, while_loop, until_loop, break_continue, read_file_lines |
| `05_functions` | functions, `local`, `return` vs `echo`, recursion | functions_basic, return_vs_echo, local_variables, recursion |
| `06_redirection_and_pipes` | `> >> < 2> 2>&1`, pipes, `tee`, here-doc | redirection, pipes, heredoc_herestring |
| `07_validation_and_exit_codes` | exit status, error handling, input validation | exit_codes, validate_input |
| `08_text_tools` | `wc cut sort uniq tr grep sed awk head tail` | text_tools |
| `09_file_handling` | organize files, names with spaces, rename | organize_by_extension, spaces_in_names |
| `10_debugging` | `bash -n`, `bash -x`, `set -x` | debug_demo |
| `11_practice` | 5 exam-style questions + solutions | `solutions/` |
| `assignment` | the lab assignment: starters, makefile, auto-tester | see its README |

Extra files: `cheatsheet.md` (one-page summary) and `MAN_PAGES_GUIDE.md` (how to find answers in man pages with no internet).

## Suggested plan
1. Folders 01 to 03: one evening.
2. Folders 04 to 05: one evening. Retype the loops and functions from memory.
3. Folders 06 to 08: one evening, with man pages open.
4. Folders 09 to 11: solve P1 to P5 yourself, timed (20 minutes each), man pages only.
5. Do the `assignment` folder, then run `test_assignment.sh`.

## Common mistakes to avoid
- Spaces around `=` in `x = 5` (wrong) vs `x=5` (right).
- Missing spaces inside `[ ... ]`.
- Unquoted variables: always `"$var"` (file names with spaces!).
- Forgetting `local` in functions.
- Using `return` to give back a value (only 0 to 255 status). Use `echo` and `$( )`.
- Wrong tar name: `FA24-BCS-123.tar` is wrong, `FA24_BCS_123.tar` is right.
- Submitting executables or extra files in the tar.
