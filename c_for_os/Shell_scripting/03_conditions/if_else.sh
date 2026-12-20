#!/bin/bash
# if_else.sh - if / elif / else
# Try:  ./if_else.sh 85

marks=${1:-70}       # first argument, default 70

if [ "$marks" -ge 90 ]; then
    echo "Grade A"
elif [ "$marks" -ge 80 ]; then
    echo "Grade B"
elif [ "$marks" -ge 60 ]; then
    echo "Grade C"
else
    echo "Fail"
fi

# Combine conditions
if [ "$marks" -ge 50 ] && [ "$marks" -le 100 ]; then
    echo "Valid passing marks"
fi
if [ "$marks" -lt 0 ] || [ "$marks" -gt 100 ]; then
    echo "Invalid marks"
fi
