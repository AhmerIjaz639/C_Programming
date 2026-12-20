#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# p3_log_summary.sh - summarize a log file whose lines look like: DATE LEVEL message...
# Usage: ./p3_log_summary.sh logfile

if [ $# -ne 1 ]; then
    echo "Usage: $0 logfile" >&2
    exit 1
fi
log=$1
[ -f "$log" ] || { echo "Error: '$log' not found" >&2; exit 1; }

echo "--- Lines per level ---"
for level in INFO WARN ERROR; do
    # field 2 (space separated) is the level
    count=$(cut -d' ' -f2 "$log" | grep -c "^$level$")
    echo "$level: $count"
done

echo "--- Most frequent message ---"
# fields 3 onward are the message text
cut -d' ' -f3- "$log" | sort | uniq -c | sort -rn | head -1
