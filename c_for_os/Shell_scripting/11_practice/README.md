# Practice questions (exam style)

Try each one yourself **with only the man pages** (`man`, `help`) before opening `solutions/`.
Time yourself: 20 minutes per question.

Every script must start with a comment holding your name and SID, be indented, and have comments.

---

## P1. Organize files by size
A directory has many files. Write `p1_organize_by_size.sh` that moves each regular file to:
- `small/`  if the size is below 1024 bytes
- `medium/` if 1024 to 10240 bytes
- `large/`  if above 10240 bytes

Create the folders if missing. Print one line per file and a summary with the total and the count per folder.
Hints: `wc -c`, `stat -c %s`, `mkdir`, `mv`, `test`.

## P2. Menu calculator with functions, output to a file
Write `p2_menu_calculator.sh` that:
1. Asks for two integers (error and exit if either is not an integer).
2. Shows a menu: 1. Add  2. Subtract  3. Multiply  4. Divide.
3. Each operation is its own function that takes the two numbers as arguments.
4. Division by zero must print an error.
5. Writes everything to `result.txt` (first line: `Numbers entered: A B`).

## P3. Log summary
Given a log file whose lines look like `2024-05-01 ERROR disk full`, write `p3_log_summary.sh <logfile>` that prints:
- the number of lines for each level (INFO, WARN, ERROR)
- the most frequent message text
Exit with an error if the file is missing or no argument is given.
Hints: `cut`, `sort`, `uniq -c`, `grep -c`, `awk`.

## P4. Bulk rename and report
Write `p4_rename.sh DIR` that renames every `.txt` file in DIR to `.bak`, skips a file if the `.bak` already exists,
and prints `renamed X` / `skipped X` and a final count of each.
Hints: `${f%.txt}`, `[ -e ]`, `mv`.

## P5. Prime table with until loop
Write `p5_primes.sh N` that prints all primes up to N, five per line, using an `until` loop for the outer loop
and a function `is_prime`. Reject N that is not a positive integer.

---

### After solving
```
bash -n script.sh      # syntax check
bash -x script.sh      # trace
```
Test the edge cases: empty input, 0, negative numbers, file names with spaces, boundary values (exactly 100, 500...).
