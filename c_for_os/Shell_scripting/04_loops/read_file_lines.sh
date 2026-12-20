#!/bin/bash
# read_file_lines.sh - read a file line by line (the correct way)

file=$(mktemp)
printf 'ali 80\nsara 95\nusman 60\n' > "$file"

# IFS= keeps leading spaces, -r keeps backslashes
n=0
while IFS= read -r line; do
    n=$((n + 1))
    echo "line $n: $line"
done < "$file"                  # the file is redirected INTO the loop

echo "--- split each line into fields ---"
total=0
while read -r name marks; do
    echo "$name scored $marks"
    total=$((total + marks))
done < "$file"
echo "Total = $total"

rm -f "$file"
