#!/usr/bin/env bash
# SEAL_KEY=... open.sh FILE FOLDER
set -euo pipefail
safe="$(mktemp -d)"
trap 'rm -rf "$safe"' EXIT
(umask 077 && printf '%s\n' "$SEAL_KEY" > "$safe/key")
mkdir -p "$2"
"$RUNNER_TEMP/age/age" -d -i "$safe/key" "$1" 2> /dev/null | tar -C "$2" -xzf - 2> /dev/null || { echo "::error::it did not open"; exit 1; }
