#!/usr/bin/env bash
# Run on the owner's computer: add-game.sh NAME OWNER/PRIVATE-REPO
# Makes an environment for the project, with a new key that only reads that repository, and the key that opens what was sealed.
# NAME shows up in public: choose one that says nothing.
set -euo pipefail
name="$1" private="$2" here="${BUILDS_REPO:-jeancatarina/game-builds}" seal="$HOME/.config/game-builds/seal.key"
[[ "$name" =~ ^[a-z0-9-]{1,20}$ ]] || { echo "a short name: small letters, digits and -"; exit 1; }
[ "$(gh api "repos/$private" --jq .private)" = true ] || { echo "$private is not private"; exit 1; }
safe="$(mktemp -d)"
trap 'rm -rf "$safe"' EXIT
gh api -X PUT "repos/$here/environments/$name" --input - > /dev/null <<'JSON'
{"deployment_branch_policy": {"protected_branches": false, "custom_branch_policies": true}}
JSON
gh api "repos/$here/environments/$name/deployment-branch-policies" --jq '.branch_policies[].name' | grep -qx main \
  || gh api -X POST "repos/$here/environments/$name/deployment-branch-policies" -f name=main > /dev/null
ssh-keygen -q -t ed25519 -N '' -C "$name" -f "$safe/key"
for id in $(gh api "repos/$private/keys" --jq '.[] | select(.title == "game-builds '"$name"'") | .id'); do gh api -X DELETE "repos/$private/keys/$id"; done
gh api -X POST "repos/$private/keys" -f title="game-builds $name" -f key="$(cat "$safe/key.pub")" -F read_only=true > /dev/null
gh secret set DEPLOY_KEY -R "$here" --env "$name" < "$safe/key"
printf '%s' "$private" | gh secret set REPO -R "$here" --env "$name"
gh secret set SEAL_KEY -R "$here" --env "$name" < "$seal"
echo "$name is ready"
