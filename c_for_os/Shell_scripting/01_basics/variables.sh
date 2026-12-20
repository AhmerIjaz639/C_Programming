#!/bin/bash
# variables.sh - variables, command substitution, arithmetic, export

name="Ali"          # NO spaces around =   (name = "Ali" is an error)
age=20
readonly PI=3       # a constant: trying to change it gives an error

echo "Name: $name, Age: $age"
echo "Braces help when text follows: ${name}_khan"

# Command substitution: the output of a command becomes a value
today=$(date +%F)
echo "Today is $today"

# Arithmetic uses $(( ))
echo "age + 5  = $((age + 5))"
echo "age * 2  = $((age * 2))"
echo "age % 3  = $((age % 3))"
echo "2 ** 5   = $((2 ** 5))"
count=0
count=$((count + 1))        # increment
echo "count = $count"

# Default value when a variable is empty or unset
unset name
echo "name is now: ${name:-<empty>}"

# export makes a variable visible to child processes
export MYVAR="visible to children"
bash -c 'echo "child sees: $MYVAR"'
