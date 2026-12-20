#!/bin/bash
# functions_basic.sh - defining and calling functions
# A function must be defined BEFORE it is called.

greet() {
    echo "Hello, $1!"            # $1 here is the function's first argument
}

add() {
    echo $(( $1 + $2 ))
}

show_args() {
    echo "function got $# arguments: $@"
}

greet "Ali"
greet "Sara"
result=$(add 7 5)                # capture what the function prints
echo "7 + 5 = $result"
show_args a b c
