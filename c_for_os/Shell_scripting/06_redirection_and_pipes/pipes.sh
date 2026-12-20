#!/bin/bash
# pipes.sh - cmd1 | cmd2 : stdout of cmd1 becomes stdin of cmd2

echo "--- count files in /etc ---"
ls /etc | wc -l

echo "--- most common words ---"
printf 'apple\nbanana\napple\ncherry\nbanana\napple\n' | sort | uniq -c | sort -rn

echo "--- first 3 lines, then the last of those ---"
seq 1 10 | head -3 | tail -1

echo "--- tee: show on screen AND save to a file ---"
f=$(mktemp)
echo "hello" | tee "$f"
echo "file now contains: $(cat "$f")"
rm -f "$f"

echo "--- pipe into a while loop ---"
printf 'a 1\nb 2\n' | while read -r k v; do echo "key=$k value=$v"; done

echo "--- grep in a pipeline ---"
ps -e | grep -c bash
