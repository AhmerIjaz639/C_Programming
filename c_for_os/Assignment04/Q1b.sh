
#!/bin/bash

SID="FA24_BCS_010"
file="$SID.txt"

factorial() {
    num=$1
    fact=1

    for ((i=1; i<=num; i++))
    do
        fact=$((fact * i))
    done

    echo "Factorial of  $num is $fact" >> "$file"
}

is_prime() {
    num=$1
    flag=0

    if [ "$num" -eq 1 ]; then
        flag=1
    else
        for ((i=2; i*i<=num; i++))
        do
            if [ $((num % i)) -eq 0 ]; then
                flag=1
                break
            fi
        done
    fi

    if [ "$flag" -eq 0 ]; then
        echo "$num is a prime number" >> "$file"
    else
        echo "$num is not a prime number" >> "$file"
    fi
}

reverse_number() {
    num=$1
    original=$num
    rev=0

    while [ "$num" -gt 0 ]
    do
        digit=$((num % 10))
        rev=$((rev * 10 + digit))
        num=$((num / 10))
    done

    echo "Reverse of $original is $rev" >> "$file"
}

echo -n "Enter a positive integer: "
read num

if ! [[ "$num" =~ ^[0-9]+$ ]] || [ "$num" -eq 0 ]; then
    echo "Error: Enter a positive integer."
    exit 1
fi

echo "1. Factorial"
echo "2. Check prime"
echo "3. Reverse the number"

echo -n "Your choice (1-3): "
read choice

> "$file"

echo "Number entered: $num" >> "$file"

case $choice in
    1)
        factorial "$num"
         ;;
    2)
        is_prime "$num"
        ;;
    3)
        reverse_number "$num"
         ;;
    *)
        echo "Invalid choice "
        exit 1
        ;;
esac
