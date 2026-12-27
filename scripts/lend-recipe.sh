#!/usr/bin/env bash
# Run on the owner's computer: lend-recipe.sh NAME FOLDER     The recipe for the commits of NAME that have none.
set -euo pipefail
here="${BUILDS_REPO:-jeancatarina/game-builds}"
[ -f "$2/build.sh" ] || { echo "no build.sh in $2"; exit 1; }
COPYFILE_DISABLE=1 tar -C "$2" -czf - . | base64 | tr -d '\n' | gh secret set RECIPE -R "$here" --env "$1"
