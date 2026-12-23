
#!/bin/bash

echo "---  File Organization Started ---"

mkdir -p short medium long

total=0
short=0
medium=0
long=0

for file in *.txt
do
    if [ -f "$file" ]; then

        words=$(wc -w < "$file")
        total=$((total + 1))

        if [ "$words" -lt 100 ]; then
            mv "$file" short/
            echo " Processed $file (Words: $words) -- Moved to short/"
            short=$((short + 1))

        elif [ "$words" -le 500 ]; then
            mv "$file" medium/
            echo "Processed $file (Words: $words) -- Moved to medium/"
            medium=$((medium + 1))

        else
            mv "$file" long/
            echo "Processed $file ( Words: $words) -> Moved to long/"
            long=$((long + 1))
        fi

    fi
done

echo ""
echo "--- Organization Summary --- "
echo " Total .txt files processed: $total"
echo "Files moved to 'short/': $short (< 100 words)"
echo "Files moved to 'medium/': $medium (100 - 500 words)"
echo "Files moved to 'long/': $long (> 500 words)"

echo "Process finished "
