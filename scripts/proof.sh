#!/usr/bin/env bash
# Run on the owner's computer: proof.sh RUN WORD
# Looks for a word of the project in everything the public sees of a run: its page, its logs, its notes and its files. Says how much it looked at.
set -euo pipefail
run="$1" word="$2" here="${BUILDS_REPO:-jeancatarina/game-builds}"
safe="$(mktemp -d)"
trap 'rm -rf "$safe"' EXIT
gh api "repos/$here/actions/runs/$run" > "$safe/run.json"
[ "$(jq -r .status "$safe/run.json")" = completed ] || { echo "$run is still at work: its logs cannot be read yet"; exit 1; }
gh api "repos/$here/actions/runs/$run/jobs?per_page=100" > "$safe/jobs.json"
gh api "repos/$here/actions/runs/$run/artifacts?per_page=100" > "$safe/files.json"
gh api "repos/$here/deployments?per_page=100" > "$safe/deployments.json"
gh api "repos/$here/actions/caches" > "$safe/caches.json"
for id in $(jq -r '.jobs[].id' "$safe/jobs.json"); do
  gh api "repos/$here/check-runs/$id" > "$safe/check-$id.json"
  gh api "repos/$here/check-runs/$id/annotations" > "$safe/notes-$id.json"
done
gh api "repos/$here/actions/runs/$run/logs" > "$safe/logs.zip"
mkdir "$safe/logs" "$safe/files"
unzip -q "$safe/logs.zip" -d "$safe/logs"
rm "$safe/logs.zip"
gh run download "$run" -R "$here" -D "$safe/files" > /dev/null
curl -fsSL "https://github.com/$here/actions/runs/$run" > "$safe/page.html"
open=0
while read -r f; do [ "$(head -c 21 "$f")" = "age-encryption.org/v1" ] || { echo "NOT SEALED: ${f#"$safe"/}"; open=1; }; done < <(find "$safe/files" -type f)
echo "looked at $(find "$safe" -type f | wc -l | tr -d ' ') things, $(du -sk "$safe" | cut -f1) KB; caches: $(jq .total_count "$safe/caches.json"); notes: $(cat "$safe"/notes-*.json | jq -r '.[].message' | sort | uniq -c | tr '\n' ';')"
if grep -rIl -i -- "$word" "$safe" || grep -rl -a -i -- "$word" "$safe" || find "$safe" | grep -i -- "$word"; then echo "LEAK"; exit 1; fi
[ "$open" = 0 ] || exit 1
echo "nothing of \"$word\""
