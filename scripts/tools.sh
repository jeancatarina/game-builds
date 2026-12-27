#!/usr/bin/env bash
# The program that seals and opens (age), checked by its sum. Leaves it in $RUNNER_TEMP/age.
set -euo pipefail
v=v1.4.0
case "$RUNNER_OS" in
  Linux) f=age-$v-linux-amd64.tar.gz s=63d2f666efd5456eff86c956449ecb322f2b6eb6c5a5af4714ebb318650867cd ;;
  Windows) f=age-$v-windows-amd64.zip s=127128b0b996b289f83515cf623665c720260cbfbb3546fbf5954e5f50b7b45f ;;
  macOS) f=age-$v-darwin-arm64.tar.gz s=4df1e454ac5385da12332df159e74c1c834cd59aac80dc084d0dcac3a9ce4876 ;;
esac
cd "$RUNNER_TEMP"
curl -fsSL --retry 5 --retry-all-errors -o "$f" "https://github.com/FiloSottile/age/releases/download/$v/$f"
if command -v sha256sum > /dev/null; then sha256sum "$f"; else shasum -a 256 "$f"; fi | grep -q "^\\\\\?$s " || { echo "::error::the sum of the sealing program is wrong"; exit 1; }
case "$f" in *.zip) 7z x -y -bso0 "$f" ;; *) tar -xzf "$f" ;; esac
