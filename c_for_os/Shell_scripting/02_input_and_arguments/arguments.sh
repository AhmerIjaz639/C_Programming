#!/bin/bash
# arguments.sh - command line arguments
# Try:  ./arguments.sh apple "red banana" cherry

echo "Script name         : $0"
echo "Number of arguments : $#"
echo "First argument      : $1"
echo "Second argument     : $2"
echo "All (as separate)   : $@"     # use "$@" in loops - keeps each argument whole
echo "All (as one string) : $*"
echo "PID of this script  : $$"

echo "--- looping over arguments ---"
for arg in "$@"; do
    echo "arg: $arg"
done

# Check that enough arguments were given
if [ $# -lt 1 ]; then
    echo "Usage: $0 word [word ...]" >&2    # >&2 sends the message to stderr
    exit 1
fi

# shift removes $1 and moves the others down
shift
echo "After shift, \$1 is: $1  and count is $#"

# $? holds the exit status of the LAST command (0 = success)
ls /nonexistent_folder 2>/dev/null
echo "exit status of the failed ls: $?"
