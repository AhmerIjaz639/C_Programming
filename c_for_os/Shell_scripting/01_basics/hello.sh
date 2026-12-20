#!/bin/bash
# hello.sh - the smallest shell script.
# The first line (#!/bin/bash) is the "shebang": it tells Linux which program runs this file.
#
# Run it in either way:
#   chmod +x hello.sh && ./hello.sh     (needs execute permission)
#   bash hello.sh                       (no permission needed)

echo "Hello from a shell script"
echo "My PID is $$"            # $$ = process id of this script
echo "Script name is $0"       # $0 = name used to run the script
