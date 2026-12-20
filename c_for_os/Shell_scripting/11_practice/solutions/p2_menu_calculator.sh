#!/bin/bash
# Name: YOUR NAME | SID: FA24_BCS_XXX
# p2_menu_calculator.sh - menu calculator, results saved in result.txt

OUT="result.txt"

add()      { echo $(( $1 + $2 )); }
subtract() { echo $(( $1 - $2 )); }
multiply() { echo $(( $1 * $2 )); }
divide() {
    [ "$2" -eq 0 ] && return 1      # status 1 = cannot divide
    echo $(( $1 / $2 ))
}

# Accept optional minus sign: integers, not only positive
is_int() {
    case "$1" in
        ''|-|*[!0-9-]*|?*-*) return 1 ;;
    esac
    return 0
}

read -r -p "Enter first integer : " a
read -r -p "Enter second integer: " b
if ! is_int "$a" || ! is_int "$b"; then
    echo "Error: both inputs must be integers" >&2
    exit 1
fi

echo "1. Add"
echo "2. Subtract"
echo "3. Multiply"
echo "4. Divide"
read -r -p "Your choice (1-4): " choice

echo "Numbers entered: $a $b" > "$OUT"
case "$choice" in
    1) echo "$a + $b = $(add "$a" "$b")"      >> "$OUT" ;;
    2) echo "$a - $b = $(subtract "$a" "$b")" >> "$OUT" ;;
    3) echo "$a * $b = $(multiply "$a" "$b")" >> "$OUT" ;;
    4) if res=$(divide "$a" "$b"); then
           echo "$a / $b = $res" >> "$OUT"
       else
           echo "Error: division by zero" >> "$OUT"
           echo "Error: division by zero" >&2
       fi ;;
    *) echo "Error: invalid choice" >&2; rm -f "$OUT"; exit 1 ;;
esac
