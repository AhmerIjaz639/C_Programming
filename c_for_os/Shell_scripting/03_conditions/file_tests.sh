#!/bin/bash
# file_tests.sh - testing files and directories
#   -e exists   -f regular file   -d directory   -r readable
#   -w writable -x executable     -s not empty   -L symlink

dir=$(mktemp -d)                   # a temporary playground
echo "hello" > "$dir/a.txt"
: > "$dir/empty.txt"               # creates an empty file
mkdir "$dir/sub"

for item in "$dir/a.txt" "$dir/empty.txt" "$dir/sub" "$dir/missing"; do
    name=$(basename "$item")
    if [ ! -e "$item" ]; then
        echo "$name: does not exist"
    elif [ -d "$item" ]; then
        echo "$name: directory"
    elif [ -s "$item" ]; then
        echo "$name: file with content"
    else
        echo "$name: empty file"
    fi
done

# Create a directory only if it does not exist
[ -d "$dir/new" ] || mkdir "$dir/new"
echo "created: $(ls "$dir" | tr '\n' ' ')"

rm -rf "$dir"                      # clean up
