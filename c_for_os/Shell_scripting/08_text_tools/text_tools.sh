#!/bin/bash
# text_tools.sh - wc cut sort uniq tr grep sed awk head tail
# Use  man <tool>  to find more options during the exam.

f=$(mktemp)
cat > "$f" <<'EOT'
ali,21,lahore
sara,19,karachi
usman,21,lahore
zain,25,multan
sara,19,karachi
EOT

echo "--- wc: lines, words, bytes ---";      wc -l "$f"; wc -w < "$f"; wc -c < "$f"
echo "--- cut: field 1 / chars 1-3 ---";     cut -d, -f1 "$f" | head -2; cut -c1-3 "$f" | head -2
echo "--- sort: by age (field 2, numeric) -"; sort -t, -k2 -n "$f"
echo "--- uniq: remove duplicate lines ---"; sort "$f" | uniq
echo "--- uniq -c: count each city ---";     cut -d, -f3 "$f" | sort | uniq -c
echo "--- tr: lower to upper ---";           echo "hello" | tr 'a-z' 'A-Z'
echo "--- tr -d: delete digits ---";         echo "a1b2c3" | tr -d '0-9'
echo "--- grep: lines with lahore ---";      grep lahore "$f"
echo "--- grep -c: count / -v: invert ---";  grep -c lahore "$f"; grep -v lahore "$f" | head -1
echo "--- head / tail ---";                  head -2 "$f"; tail -1 "$f"
echo "--- sed: replace / delete line ---";   sed 's/lahore/LHR/' "$f" | head -1; sed '2d' "$f" | head -2
echo "--- awk: print fields / sum ---";      awk -F, '{print $1" is "$2}' "$f" | head -2
awk -F, '{sum += $2} END {print "total age:", sum}' "$f"

rm -f "$f"
