#!/bin/bash
# heredoc_herestring.sh - feeding text into a command

# Here-document: many lines until the EOF marker
cat <<EOT
Name   : $(whoami)
Today  : $(date +%F)
(variables and command substitution are expanded because EOT is not quoted)
EOT

# Quoted marker: NO expansion
cat <<'EOT'
Literal: $(whoami) stays as text
EOT

# Here-string: one string as stdin
wc -w <<< "count the words in this sentence"

# Write a file with a here-document
f=$(mktemp)
cat > "$f" <<EOT
line one
line two
EOT
echo "file has $(wc -l < "$f") lines"
rm -f "$f"
