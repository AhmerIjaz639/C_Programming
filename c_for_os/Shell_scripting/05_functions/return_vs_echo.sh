#!/bin/bash
# return_vs_echo.sh - how a function gives something back
#   return N : only an exit STATUS 0-255 (0 = success). Read it with $?
#   echo ... : prints a VALUE. Capture it with $( ).

is_even() {
    if [ $(($1 % 2)) -eq 0 ]; then
        return 0      # success = "yes, even"
    else
        return 1      # failure = "no"
    fi
}

square() {
    echo $(($1 * $1))    # a value, so use echo
}

if is_even 10; then echo "10 is even"; fi
is_even 7 || echo "7 is odd"
is_even 4; echo "status for 4 = $?"

x=$(square 9)
echo "9 squared = $x"
# return 81 would NOT work well: values above 255 wrap around.
