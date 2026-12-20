#!/bin/bash
# break_continue.sh - break leaves the loop, continue skips to the next round

echo "--- continue: print only odd numbers ---"
for i in {1..10}; do
    [ $((i % 2)) -eq 0 ] && continue
    echo -n "$i "
done
echo

echo "--- break: stop at the first multiple of 7 ---"
for i in {1..50}; do
    if [ $((i % 7)) -eq 0 ]; then
        echo "found $i"
        break
    fi
done

echo "--- nested loops: multiplication table ---"
for i in {1..3}; do
    for j in {1..3}; do
        echo -n "$((i * j))	"
    done
    echo
done
