#!/bin/bash
# spaces_in_names.sh - file names with spaces break scripts unless you quote

dir=$(mktemp -d); cd "$dir" || exit 1
echo "one two three" > "my file.txt"

echo "--- WRONG (unquoted) ---"
for f in $(ls); do echo "got: [$f]"; done        # splits into 'my' and 'file.txt'

echo "--- RIGHT (glob + quotes) ---"
for f in *.txt; do echo "got: [$f]"; wc -w < "$f"; done

# Parameter expansion: change the extension without sed
for f in *.txt; do
    mv -- "$f" "${f%.txt}.bak"       # ${var%pattern} cuts the end
    echo "renamed to ${f%.txt}.bak"
done
ls

cd / && rm -rf "$dir"
