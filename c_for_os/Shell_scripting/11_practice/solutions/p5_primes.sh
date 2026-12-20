#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# p5_primes.sh - print primes up to N, five per line
# Usage: ./p5_primes.sh N

is_prime() {
    local n=$1 i
    [ "$n" -lt 2 ] && return 1
    for ((i = 2; i * i <= n; i++)); do
        [ $((n % i)) -eq 0 ] && return 1
    done
    return 0
}

case "$1" in
    ''|*[!0-9]*) echo "Error: N must be a positive integer" >&2; exit 1 ;;
esac
n=$((10#$1))
[ "$n" -gt 0 ] || { echo "Error: N must be a positive integer" >&2; exit 1; }

i=2
printed=0
until [ "$i" -gt "$n" ]; do
    if is_prime "$i"; then
        echo -n "$i "
        printed=$((printed + 1))
        [ $((printed % 5)) -eq 0 ] && echo      # newline after every 5th
    fi
    i=$((i + 1))
done
[ $((printed % 5)) -ne 0 ] && echo      # finish the last line if it is not full
