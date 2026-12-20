#!/bin/bash
# debug_demo.sh - finding mistakes in scripts
#
#   bash -n script.sh   : check SYNTAX only, runs nothing
#   bash -x script.sh   : TRACE - prints every command with + before it
#   set -x / set +x     : trace only part of a script
#   set -e              : stop at the first failing command
#   echo "DEBUG: x=$x" >&2   : the classic print debugging

x=5
y=0

set -x                      # tracing ON
z=$((x + 3))
set +x                      # tracing OFF

echo "z = $z"
if [ "$y" -eq 0 ]; then
    echo "y is zero, so we avoid dividing by it"
else
    echo "x / y = $((x / y))"
fi

# Try:  bash -n debug_demo.sh   then   bash -x debug_demo.sh
