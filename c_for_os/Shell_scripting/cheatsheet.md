# Shell scripting cheat sheet

## Script basics
```bash
#!/bin/bash                 # shebang, first line
# Name: ... | SID: ...       # first comment
chmod +x s.sh && ./s.sh      # or: bash s.sh
```

## Variables
```bash
x=5                          # no spaces around =
echo "$x"  "${x}abc"         # always quote
y=$(date +%F)                # command substitution
z=$((x * 2 + 1))             # arithmetic
${var:-default}  ${#var}  ${f%.txt}  ${f##*.}
```
Special: `$0` name, `$1..$9` args, `$#` count, `$@` all, `$?` last status, `$$` PID.

## Input / output
```bash
read -r -p "prompt: " v          # read from user
echo "text" > f   >> f   < f     # overwrite / append / input
cmd 2> err   cmd > o 2>&1   cmd 2>/dev/null
cmd1 | cmd2     cmd | tee file
cat <<EOF ... EOF       wc -w <<< "a string"
```

## Tests ( [ ] with spaces! )
| Numbers | Strings | Files |
|---|---|---|
| `-eq -ne -lt -le -gt -ge` | `= != -z -n` | `-e -f -d -r -w -x -s` |

`[[ $s == *.txt ]]`, `[[ $n =~ ^[0-9]+$ ]]`, `&&`, `||`, `!`

## Control flow
```bash
if [ c ]; then ...; elif [ c ]; then ...; else ...; fi
case "$x" in a) ... ;; b|c) ... ;; *) ... ;; esac
for i in 1 2 3; do ...; done
for ((i=0;i<5;i++)); do ...; done
for f in *.txt; do ...; done
while [ c ]; do ...; done        # runs while TRUE
until [ c ]; do ...; done        # runs until TRUE
break   continue
while IFS= read -r line; do ...; done < file
```

## Functions
```bash
name() { local a=$1; echo "value"; return 0; }
r=$(name 5)     # capture echo output
name 5; echo $? # read return status
```

## Exit codes
`exit 0` success, `exit 1` error, `cmd && ok || fail`, `echo "err" >&2`

## Must-know commands for scripts
`wc -l -w -c`  `cut -d, -f1`  `sort -n -r -u`  `uniq -c`  `tr a-z A-Z`  `grep -c -v -i -n`  `sed 's/a/b/'`  `awk '{print $1}'`
`head -n`  `tail -n`  `basename`  `dirname`  `mkdir -p`  `mv -n`  `find . -name "*.txt"`  `stat -c %s`  `seq 1 10`  `date +%F`

## Debug
`bash -n s.sh` (syntax)  `bash -x s.sh` (trace)  `set -x / set +x`
