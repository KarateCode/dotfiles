#!/bin/zsh
# List the zsh snippets (ABBR entries in snippets/snippets.sh) for a quick glance.
# Sources the file for the exact values, but takes the order from the file
# itself since zsh associative arrays are unordered.

file=~/dotfiles/snippets/snippets.sh
source $file

keys=(${(f)"$(sed -n "s/^ABBR\[\([^]]*\)\].*/\1/p" $file)"})

if [[ -t 1 ]]; then
    key_c=$'\e[1;36m' hole_c=$'\e[1;33m' dim=$'\e[2m' reset=$'\e[0m'
fi

width=0
for k in $keys; (( ${#k} > width )) && width=${#k}

for k in $keys; do
    printf '%s%*s%s%s:%s %s\n' "$key_c" $width "$k" "$reset" "$dim" "$reset" \
        "${ABBR[$k]//\%/${hole_c}%${reset}}"
done

printf '\n%sExpand with space . / or Ctrl-Space; Tab jumps to the next %%%s\n' "$dim" "$reset"
