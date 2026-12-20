#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# p4_rename.sh - rename *.txt to *.bak in a directory without overwriting
# Usage: ./p4_rename.sh DIR

[ $# -eq 1 ] && [ -d "$1" ] || { echo "Usage: $0 DIR" >&2; exit 1; }
cd "$1" || exit 1

renamed=0; skipped=0
for f in *.txt; do
    [ -e "$f" ] || continue            # no .txt files at all
    new="${f%.txt}.bak"                # strip .txt, add .bak
    if [ -e "$new" ]; then
        echo "skipped $f"
        skipped=$((skipped + 1))
    else
        mv -- "$f" "$new"
        echo "renamed $f"
        renamed=$((renamed + 1))
    fi
done
echo "Renamed: $renamed, Skipped: $skipped"
