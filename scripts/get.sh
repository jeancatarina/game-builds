#!/usr/bin/env bash
# Run on the owner's computer: get.sh RUN FOLDER [PART ...]   Brings what a run left and opens it. Each part goes to a folder of its own.
set -euo pipefail
run="$1" to="$2"; shift 2
here="${BUILDS_REPO:-jeancatarina/game-builds}" age="${AGE:-$HOME/.local/share/game-builds/bin/age}" seal="$HOME/.config/game-builds/seal.key"
safe="$(mktemp -d)"
trap 'rm -rf "$safe"' EXIT
gh run download "$run" -R "$here" -D "$safe" $(for p in "$@"; do printf -- '-n %s ' "$p"; done)
find "$safe" -name '*.age' | while read -r f; do
  n="$(basename "$f" .age)"
  mkdir -p "$to/$n"
  "$age" -d -i "$seal" "$f" | tar -C "$to/$n" -xzf -
  echo "$n"
done
