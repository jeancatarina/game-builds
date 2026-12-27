#!/usr/bin/env bash
# Runs one script of the recipe with its mouth shut. What it says goes to $OUT/log.txt, which leaves sealed; here only the time and the end.
# The runner reads commands from what a step prints and from some files: the script gets neither.
#   lane.sh FOLDER_OF_THE_SCRIPT SCRIPT     (IN: what came from before, OUT: what stays)
set -uo pipefail
cd "$1" || exit 1
if command -v cygpath > /dev/null; then export OUT="$(cygpath -u "$OUT")" IN="$(cygpath -u "${IN:-.}")"; fi
mkdir -p "$OUT"
start=$SECONDS code=0
for v in $(compgen -e | grep -E '^(GITHUB|ACTIONS)_'); do unset "$v"; done
# When each line of the script began goes to times.txt: it says where the time went.
PS4='$SECONDS s: ' BASH_XTRACEFD=9 bash -x "$2" > "$OUT/log.txt" 2>&1 < /dev/null 9> "$OUT/times.txt" || code=$?
echo "ended with $code after $((SECONDS - start)) s"
exit "$code"
