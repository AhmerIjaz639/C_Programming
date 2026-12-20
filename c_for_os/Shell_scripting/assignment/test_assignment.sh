#!/bin/bash
# test_assignment.sh - checks your Q1a.sh and Q1b.sh against the assignment sample
# Usage (run inside the assignment folder where Q1a.sh and Q1b.sh are):
#   ./test_assignment.sh FA24_BCS_123
# It works in a temporary folder, so your own files are never touched.

SID=${1:?"Usage: $0 YOUR_SID   (example: $0 FA24_BCS_123)"}
HERE=$(pwd)
pass=0; fail=0

check() {   # check "name" "got" "expected"
    if [ "$2" = "$3" ]; then
        echo "PASS: $1"; pass=$((pass + 1))
    else
        echo "FAIL: $1"; echo "      expected: $3"; echo "      got     : $2"
        fail=$((fail + 1))
    fi
}

mkwords() { # mkwords COUNT FILE : file with COUNT words
    : > "$2"; local i
    for ((i = 0; i < $1; i++)); do printf 'w ' >> "$2"; done
}

#################### Q1a ####################
echo "===== Q1a ====="
if [ ! -f "$HERE/Q1a.sh" ]; then
    echo "FAIL: Q1a.sh not found"; fail=$((fail + 1))
else
    T=$(mktemp -d); cp "$HERE/Q1a.sh" "$T/"; cd "$T" || exit 1
    mkwords 25 hosts.txt;   mkwords 99 b99.txt
    mkwords 100 b100.txt;   mkwords 500 b500.txt
    mkwords 501 b501.txt;   mkwords 1773 services.txt
    echo "ignore me" > notes.md

    out=$(bash ./Q1a.sh 2>&1)
    check "short/ holds 25 and 99 words"        "$(ls short 2>/dev/null | tr '\n' ' ')"  "b99.txt hosts.txt "
    check "medium/ holds 100 and 500 words"     "$(ls medium 2>/dev/null | tr '\n' ' ')" "b100.txt b500.txt "
    check "long/ holds 501 and 1773 words"      "$(ls long 2>/dev/null | tr '\n' ' ')"   "b501.txt services.txt "
    check "non-txt file untouched"              "$(ls notes.md 2>/dev/null)" "notes.md"
    check "header line"        "$(echo "$out" | sed -n 1p)" "--- File Organization Started ---"
    check "line for hosts.txt" "$(echo "$out" | grep 'hosts.txt')" "Processed hosts.txt (Words: 25) -> Moved to short/"
    check "summary total"      "$(echo "$out" | grep 'Total')"    "Total .txt files processed: 6"
    check "summary short"      "$(echo "$out" | grep "'short/'")"  "Files moved to 'short/': 2 (< 100 words)"
    check "summary medium"     "$(echo "$out" | grep "'medium/'")" "Files moved to 'medium/': 2 (100 - 500 words)"
    check "summary long"       "$(echo "$out" | grep "'long/'")"   "Files moved to 'long/': 2 (> 500 words)"
    check "last line"          "$(echo "$out" | tail -1)" "Process finished."

    # second run: folders already exist, no txt files left
    out2=$(bash ./Q1a.sh 2>&1)
    check "rerun with existing folders (0 files)" "$(echo "$out2" | grep 'Total')" "Total .txt files processed: 0"
    cd "$HERE"; rm -rf "$T"
fi

#################### Q1b ####################
echo "===== Q1b ====="
if [ ! -f "$HERE/Q1b.sh" ]; then
    echo "FAIL: Q1b.sh not found"; fail=$((fail + 1))
else
    T=$(mktemp -d); cp "$HERE/Q1b.sh" "$T/"; cd "$T" || exit 1

    runq() { rm -f "$SID.txt"; printf -- "$1" | bash ./Q1b.sh >/dev/null 2>&1; echo $?; }
    content() { cat "$SID.txt" 2>/dev/null; }

    runq '17\n2\n' >/dev/null;  check "17 prime"       "$(content)" $'Number entered: 17\n17 is a prime number'
    runq '17\n1\n' >/dev/null;  check "17 factorial"   "$(content)" $'Number entered: 17\nFactorial of 17 is 355687428096000'
    runq '17\n3\n' >/dev/null;  check "17 reverse"     "$(content)" $'Number entered: 17\nReverse of 17 is 71'
    runq '9\n2\n' >/dev/null;   check "9 not prime"    "$(content)" $'Number entered: 9\n9 is not a prime number'
    runq '1\n2\n' >/dev/null;   check "1 not prime"    "$(content)" $'Number entered: 1\n1 is not a prime number'
    runq '2\n2\n' >/dev/null;   check "2 is prime"     "$(content)" $'Number entered: 2\n2 is a prime number'
    runq '0\n1\n' >/dev/null;   check "0 factorial is not asked (rejected)" "$([ -f "$SID.txt" ] && echo file || echo nofile)" "nofile"
    runq '5\n1\n' >/dev/null;   check "5 factorial"    "$(content)" $'Number entered: 5\nFactorial of 5 is 120'

    for bad in 'abc' '-3' '0' '3.5' ''; do
        rc=$(runq "$bad\n1\n")
        if [ "$rc" != "0" ]; then echo "PASS: rejects '$bad' (exit $rc)"; pass=$((pass + 1))
        else echo "FAIL: '$bad' should be rejected with a non-zero exit"; fail=$((fail + 1)); fi
    done
    rc=$(runq '17\n9\n')
    if [ "$rc" != "0" ]; then echo "PASS: invalid menu choice rejected"; pass=$((pass + 1))
    else echo "FAIL: invalid menu choice should exit non-zero"; fail=$((fail + 1)); fi

    # the required function names must exist in the file
    for fn in factorial is_prime reverse_number; do
        if grep -Eq "^\s*(function\s+)?$fn\s*(\(\))?\s*\{" "$HERE/Q1b.sh"; then
            echo "PASS: function $fn defined"; pass=$((pass + 1))
        else echo "FAIL: function $fn not found"; fail=$((fail + 1)); fi
    done
    # first comment must carry name + SID
    if sed -n 2p "$HERE/Q1b.sh" | grep -qi 'name'; then
        echo "PASS: name/SID comment on line 2"; pass=$((pass + 1))
    else echo "FAIL: line 2 of Q1b.sh should be '# Name: ... | SID: ...'"; fail=$((fail + 1)); fi
    cd "$HERE"; rm -rf "$T"
fi

echo
echo "Passed: $pass   Failed: $fail"
[ "$fail" -eq 0 ] && echo "All checks passed. Now test the tar by extracting it in a fresh folder." || exit 1
