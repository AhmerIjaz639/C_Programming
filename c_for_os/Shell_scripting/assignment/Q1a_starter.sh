#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# Q1a.sh - organize .txt files into short/, medium/ and long/ by word count

# TODO 1: create the folders short, medium and long ONLY if they do not exist
#         (hint: test -d / [ -d ... ] and mkdir)

# TODO 2: set counters for total and for each category to 0

echo "--- File Organization Started ---"

# TODO 3: loop over every .txt file in the current directory
#         (hint: for file in *.txt; skip it if it is not a real file)
#   TODO 3a: get the number of words (hint: wc -w with input redirection)
#   TODO 3b: decide the category with if / elif / else
#            < 100 -> short, 100 to 500 -> medium, > 500 -> long
#   TODO 3c: move the file there (mv) and add 1 to the right counters
#   TODO 3d: print: Processed <file> (Words: <n>) -> Moved to <category>/

echo
echo "--- Organization Summary ---"
# TODO 4: print the total and the three category counts in the exact sample format
echo "Process finished."
