#!/bin/bash
# read_input.sh - reading input from the user
# Try:  ./read_input.sh
# Or non-interactive:  printf 'Ali\n21\n' | ./read_input.sh

read -r -p "Enter your name: " name      # -p prompt, -r do not treat \ specially
read -r -p "Enter your age: " age
echo "Hello $name, next year you will be $((age + 1))."

# Read several values in one line
echo "Enter two numbers separated by a space:"
read -r a b
echo "Sum = $((a + b))"

# Silent input (like a password): read -s
# read -s -p "Password: " pw
