#!/bin/bash
# quoting.sh - the difference between "double", 'single' and unquoted text

city="Lahore"
echo "Double quotes expand variables: $city"
echo 'Single quotes do NOT expand:    $city'
echo "Escape a dollar sign: \$city"

# Why quoting matters: a value with spaces
file="my notes.txt"
echo "Unquoted would split into two words, quoted stays as one:"
printf '[%s]\n' $file          # two lines: [my] and [notes.txt]  (WRONG)
printf '[%s]\n' "$file"        # one line:  [my notes.txt]        (RIGHT)

# Rule of thumb: ALWAYS write "$variable" in double quotes.
