#!/usr/bin/env bash
# seal.sh FOLDER FILE: the whole folder in one file that only the owner's key opens.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
[ -d "$1" ] || { mkdir -p "$1"; echo nothing > "$1/log.txt"; }
mkdir -p "$(dirname "$2")"
tar -C "$1" -cf - . 2> /dev/null | gzip -1 | "$RUNNER_TEMP/age/age" -R "$here/seal.pub" -o "$2" 2> /dev/null
[ "$(head -c 21 "$2")" = "age-encryption.org/v1" ] || { rm -f "$2"; echo "::error::it did not seal"; exit 1; }
