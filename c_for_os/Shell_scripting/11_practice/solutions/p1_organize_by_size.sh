#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# p1_organize_by_size.sh - sort files into small/ medium/ large/ by size in bytes
# Usage: ./p1_organize_by_size.sh [directory]

dir=${1:-.}
[ -d "$dir" ] || { echo "Error: '$dir' is not a directory" >&2; exit 1; }
cd "$dir" || exit 1

# Create the folders only if they are missing
for d in small medium large; do
    [ -d "$d" ] || mkdir "$d"
done

total=0; small=0; medium=0; large=0

for file in *; do
    [ -f "$file" ] || continue                 # only regular files
    size=$(wc -c < "$file")                    # size in bytes, number only

    if [ "$size" -lt 1024 ]; then
        dest=small;  small=$((small + 1))
    elif [ "$size" -le 10240 ]; then
        dest=medium; medium=$((medium + 1))
    else
        dest=large;  large=$((large + 1))
    fi

    mv -- "$file" "$dest/"
    echo "Moved $file ($size bytes) -> $dest/"
    total=$((total + 1))
done

echo "--- Summary ---"
echo "Total files: $total"
echo "small/ : $small"
echo "medium/: $medium"
echo "large/ : $large"
