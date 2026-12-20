#!/bin/bash
# case_menu.sh - case ... esac (a cleaner way than many elifs)
# Try:  echo 2 | ./case_menu.sh

echo "1. Say hello"
echo "2. Show date"
echo "3. Show current directory"
read -r -p "Your choice (1-3): " choice

case "$choice" in
    1)   echo "Hello!" ;;
    2)   date ;;
    3)   pwd ;;
    q|Q) echo "bye" ;;              # several patterns with |
    *)   echo "Invalid choice" >&2  # * = everything else
         exit 1 ;;
esac
