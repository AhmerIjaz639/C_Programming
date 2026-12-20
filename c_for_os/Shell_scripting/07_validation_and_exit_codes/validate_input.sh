#!/bin/bash
# validate_input.sh - checking that input is a positive integer

is_positive_int() {
    case "$1" in
        ''|*[!0-9]*) return 1 ;;     # empty, or contains a non-digit
    esac
    [ "$((10#$1))" -gt 0 ]           # 10# avoids octal surprises like 08
}

# Test it on several inputs
for v in 17 0 -5 abc 3.5 "" 007 "12 3"; do
    if is_positive_int "$v"; then
        echo "'$v' -> valid"
    else
        echo "'$v' -> NOT valid"
    fi
done

# Real use: ask until valid
# (feed input:  printf 'abc\n-1\n42\n' | ./validate_input.sh)
while true; do
    read -r -p "Enter a positive integer: " n || exit 1
    is_positive_int "$n" && break
    echo "Error: not a positive integer, try again." >&2
done
echo "You entered $((10#$n))"
