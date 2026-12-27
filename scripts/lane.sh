#!/usr/bin/env bash
# Runs one script of the recipe with its mouth shut. What it says goes to $OUT/log.txt, which leaves sealed; here only the time and the end.
# The runner reads commands from what a step prints and from some files: the script gets neither.
#   lane.sh FOLDER_OF_THE_SCRIPT SCRIPT     (IN: what came from before, OUT: what stays)
set -uo pipefail
cd "$1" || exit 1
if command -v cygpath > /dev/null; then export OUT="$(cygpath -u "$OUT")" IN="$(cygpath -u "${IN:-.}")"; fi
mkdir -p "$OUT"
start=$SECONDS code=0
env -u GITHUB_OUTPUT -u GITHUB_ENV -u GITHUB_PATH -u GITHUB_STATE -u GITHUB_STEP_SUMMARY -u GITHUB_TOKEN \
  bash "$2" > "$OUT/log.txt" 2>&1 < /dev/null || code=$?
echo "ended with $code after $((SECONDS - start)) s"
exit "$code"
