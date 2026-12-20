#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# Q1b.sh - factorial / prime / reverse menu, output saved in SID.txt

OUTFILE="FA24_BCS_XXX.txt"      # TODO: put your own SID here (underscores)

# TODO 1: function factorial - receives the number as $1, prints "Factorial of N is R"
factorial() {
    :
}

# TODO 2: function is_prime - receives $1, prints "N is a prime number" or "N is not a prime number"
#         (remember: 0 and 1 are not prime)
is_prime() {
    :
}

# TODO 3: function reverse_number - receives $1, prints "Reverse of N is R"
reverse_number() {
    :
}

# TODO 4: ask the user for a number and validate it
#         must be digits only AND greater than 0, else print an error and exit 1
read -r -p "Enter a positive integer : " num

# TODO 5: print the menu (3 lines) and read the choice
echo "1. Factorial"
echo "2. Check prime"
echo "3. Reverse the number"
read -r -p "Your choice (1-3): " choice

# TODO 6: write "Number entered: N" to $OUTFILE (use >), then call the chosen
#         function and append its output (use >>). Use case for the choice.
#         An invalid choice should print an error and exit 1.
