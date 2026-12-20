#!/bin/bash
# recursion.sh - a function calling itself

factorial() {
    local n=$1
    if [ "$n" -le 1 ]; then
        echo 1
    else
        local prev
        prev=$(factorial $((n - 1)))
        echo $((n * prev))
    fi
}

fib() {
    local n=$1
    if [ "$n" -lt 2 ]; then echo "$n"; return; fi
    echo $(( $(fib $((n - 1))) + $(fib $((n - 2))) ))
}

echo "5! = $(factorial 5)"
echo "10! = $(factorial 10)"
echo "fib(10) = $(fib 10)"
# bash integers are 64-bit: 20! is the largest factorial that fits.
