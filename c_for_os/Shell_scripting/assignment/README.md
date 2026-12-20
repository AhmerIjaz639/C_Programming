# Assignment: Shell scripting (Q1a + Q1b)

> Do this assignment yourself. These are **starter files and a tester only**, not solutions.
> Learn the topics in folders 01 to 10 first, then fill in the TODOs.

## Rules
- Write comments and keep the code properly indented.
- Your **name and SID must be the first comment** in every file.
- Submit **one** file: `YOUR_SID.tar` (underscores, not hyphens, e.g. `FA24_BCS_123.tar`), with the source files and the makefile, no executables.
- Submitting more than once counts as no submission.

## Q1a  (20 marks): `Q1a.sh`
A directory has many `.txt` files. Move them by word count (use `wc`, `cut`, `mv`, `mkdir`, `test`, `echo`):
- fewer than 100 words -> `short/`
- 100 to 500 words -> `medium/`
- more than 500 words -> `long/`

Create the folders if they do not exist, then print the summary. Sample run:
```
$ ./Q1a.sh
--- File Organization Started ---
Processed hosts.txt (Words: 25) -> Moved to short/
Processed passwd.txt (Words: 92) -> Moved to short/
Processed services.txt (Words: 1773) -> Moved to long/

--- Organization Summary ---
Total .txt files processed: 3
Files moved to 'short/': 2 (< 100 words)
Files moved to 'medium/': 0 (100 - 500 words)
Files moved to 'long/': 1 (> 500 words)
Process finished.
```

## Q1b  (20 marks): `Q1b.sh`
1. Prompt for a positive integer; print an error and exit if it is not one.
2. Show the menu: `1. Factorial  2. Check prime  3. Reverse the number` and read the choice.
3. Each option is a separate function (`factorial`, `is_prime`, `reverse_number`) that receives the number as an argument.
4. Store the output in a file named after your SID, e.g. `FA24_BCS_123.txt`.

Sample runs and file contents:
```
Number entered: 17
17 is a prime number
-----
Number entered: 17
Factorial of 17 is 355687428096000
-----
Number entered: 17
Reverse of 17 is 71
```

## Files here
| File | Purpose |
|---|---|
| `Q1a_starter.sh`, `Q1b_starter.sh` | skeletons with TODO comments. Copy to `Q1a.sh` / `Q1b.sh` |
| `makefile` | `make` checks syntax, `make tar SID=FA24_BCS_123` builds the tar |
| `test_assignment.sh` | automatic checker for your two scripts |

## Workflow
```bash
cp Q1a_starter.sh Q1a.sh ; cp Q1b_starter.sh Q1b.sh     # then edit them
make                                                    # syntax check
./test_assignment.sh FA24_BCS_123                       # run the checks
make tar SID=FA24_BCS_123                               # create the tar
mkdir /tmp/check && cp FA24_BCS_123.tar /tmp/check && cd /tmp/check && tar -xvf FA24_BCS_123.tar   # test the tar
```
