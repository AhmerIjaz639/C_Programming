#!/bin/bash
# local_variables.sh - variables are GLOBAL by default; use 'local' inside functions

counter=100

bad_function() {
    counter=5            # changes the global variable!
}

good_function() {
    local counter=5      # a separate variable that disappears when function ends
    echo "inside good_function: $counter"
}

good_function
echo "after good_function: $counter"   # still 100

bad_function
echo "after bad_function: $counter"    # now 5
