#!/bin/bash
# exit_codes.sh - 0 means success, anything else means failure

true;  echo "true  returned $?"
false; echo "false returned $?"

grep -q root /etc/passwd
echo "grep found root: status $?"

# && runs the next command only on success; || only on failure
mkdir -p /tmp/os_demo && echo "directory ready"
ls /nonexistent 2>/dev/null || echo "ls failed, so this ran"

# A function that exits the whole script on error
die() {
    echo "Error: $1" >&2
    exit "${2:-1}"
}

[ -d /tmp ] || die "no /tmp"
echo "about to fail on purpose..."
die "demo failure" 3
echo "this line is never reached"
# After running, check the status:  echo $?   (prints 3)
