#!/bin/bash
# while_loop.sh - repeats WHILE the condition is true

i=1
while [ "$i" -le 5 ]; do
    echo "i = $i"
    i=$((i + 1))
done

# Sum of digits using while
n=12345
sum=0
while [ "$n" -gt 0 ]; do
    sum=$((sum + n % 10))     # last digit
    n=$((n / 10))             # remove last digit
done
echo "Sum of digits of 12345 = $sum"

# Menu that repeats until the user quits
# (feed input:  printf '1\n2\n0\n' | ./while_loop.sh)
while true; do
    read -r -p "Enter 1 to continue, 0 to quit: " ans || break   # break on end of input
    [ "$ans" = "0" ] && break
    echo "continuing..."
done
echo "done"
