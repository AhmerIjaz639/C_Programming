#!/bin/bash
# test_operators.sh - the operators of [ ] (the 'test' command)
# man test   or   help test   lists all of them.

a=10; b=20
echo "--- numbers: -eq -ne -lt -le -gt -ge ---"
[ "$a" -eq "$b" ] && echo "equal"      || echo "$a is not equal to $b"
[ "$a" -lt "$b" ] && echo "$a < $b"
[ "$a" -ge "$b" ] || echo "$a is not >= $b"

echo "--- strings: =  !=  -z (empty)  -n (not empty) ---"
s1="abc"; s2="abd"; empty=""
[ "$s1" = "$s2" ]  || echo "strings differ"
[ -z "$empty" ]    && echo "empty is empty"
[ -n "$s1" ]       && echo "s1 is not empty"

echo "--- [[ ]] extras (bash only): pattern and regex ---"
file="report.txt"
[[ "$file" == *.txt ]] && echo "$file is a text file"
input="12345"
[[ "$input" =~ ^[0-9]+$ ]] && echo "$input is all digits"

echo "--- negation ---"
[ ! -d /nonexistent ] && echo "/nonexistent is not a directory"

# IMPORTANT: spaces are required inside brackets:  [ "$a" -lt "$b" ]
# Use quotes around variables so an empty value does not break the test.
