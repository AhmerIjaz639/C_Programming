#!/bin/bash
# organize_by_extension.sh - move files into folders named after their extension
# Usage:  ./organize_by_extension.sh [directory]
# With no argument it builds a demo folder so you can see it work.

if [ $# -ge 1 ]; then
    dir=$1
else
    dir=$(mktemp -d)
    touch "$dir"/a.txt "$dir"/b.txt "$dir"/c.log "$dir"/d.sh "$dir"/README
    echo "(demo directory: $dir)"
fi

[ -d "$dir" ] || { echo "Error: '$dir' is not a directory" >&2; exit 1; }

moved=0; skipped=0
for file in "$dir"/*; do
    [ -f "$file" ] || continue              # skip directories
    base=$(basename "$file")
    case "$base" in
        *.*) ext=${base##*.} ;;             # text after the last dot
        *)   ext="no_extension" ;;
    esac
    [ -d "$dir/$ext" ] || mkdir "$dir/$ext" # create the folder if missing
    if [ -e "$dir/$ext/$base" ]; then       # never overwrite an existing file
        echo "$base: skipped ($ext/ already has a file with this name)"
        skipped=$((skipped + 1))
        continue
    fi
    mv -- "$file" "$dir/$ext/"
    echo "$base -> $ext/"
    moved=$((moved + 1))
done
echo "Moved $moved files, skipped $skipped."
[ $# -eq 0 ] && ls -R "$dir"
