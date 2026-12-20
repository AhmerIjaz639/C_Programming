#!/bin/bash
# redirection.sh - >  >>  <  2>  2>&1  &>
# Every process has 3 streams: 0 = stdin, 1 = stdout, 2 = stderr

dir=$(mktemp -d); cd "$dir" || exit 1

echo "first line"  > out.txt       # > overwrites
echo "second line" >> out.txt      # >> appends
echo "--- out.txt ---"; cat out.txt

ls /nonexistent 2> err.txt         # 2> sends only errors to a file
echo "--- err.txt ---"; cat err.txt

ls . /nonexistent > both.txt 2>&1  # 2>&1 : errors go where stdout goes
echo "--- both.txt ---"; cat both.txt

ls /nonexistent 2>/dev/null        # /dev/null throws output away
echo "(error hidden)"

wc -l < out.txt                    # < feeds a file into stdin
sort < out.txt > sorted.txt        # both in one command
echo "--- sorted.txt ---"; cat sorted.txt

echo "message to stderr" >&2       # >&2 prints on stderr

cd / && rm -rf "$dir"
