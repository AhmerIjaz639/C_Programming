#!/bin/bash
# for_loops.sh - the three kinds of for loop

echo "--- list of words ---"
for fruit in apple banana cherry; do
    echo "fruit: $fruit"
done

echo "--- numbers: brace expansion ---"
for i in {1..5}; do
    echo -n "$i "
done
echo

echo "--- C-style loop ---"
for ((i = 1; i <= 5; i++)); do
    echo "square of $i = $((i * i))"
done

echo "--- files (glob) ---"
tmp=$(mktemp -d); touch "$tmp"/a.txt "$tmp"/b.txt "$tmp"/c.log
for f in "$tmp"/*.txt; do
    echo "text file: $(basename "$f")"
done
rm -rf "$tmp"

echo "--- step of 2 ---"
for i in $(seq 0 2 10); do echo -n "$i "; done
echo
