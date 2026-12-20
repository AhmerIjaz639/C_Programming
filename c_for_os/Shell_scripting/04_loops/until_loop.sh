#!/bin/bash
# until_loop.sh - repeats UNTIL the condition becomes true
# (the opposite of while: until [ cond ] == while [ ! cond ])

i=1
until [ "$i" -gt 5 ]; do
    echo "i = $i"
    i=$((i + 1))
done

# Countdown
n=5
until [ "$n" -eq 0 ]; do
    echo -n "$n "
    n=$((n - 1))
done
echo "Liftoff!"

# Wait until a file appears (here we create it ourselves so it ends)
f=$(mktemp -u)
( sleep 1; touch "$f" ) &
until [ -e "$f" ]; do
    echo "waiting for file..."
    sleep 0.5
done
echo "file appeared"
rm -f "$f"
