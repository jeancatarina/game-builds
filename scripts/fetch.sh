#!/usr/bin/env bash
# Brings one commit with a key that can only read, and leaves no credential behind: no key file, no remote.
#   DEPLOY_KEY=... REPO=owner/name fetch.sh FOLDER COMMIT
set -euo pipefail
dest="$1" sha="$2"
[ -n "${DEPLOY_KEY:-}" ] && [ -n "${REPO:-}" ] || { echo "::error::this name has no key here"; exit 1; }
[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || { echo "::error::not a commit"; exit 1; }
safe="$(mktemp -d)"
trap 'rm -rf "$safe"' EXIT
(umask 077 && printf '%s\n' "$DEPLOY_KEY" > "$safe/key")
# The host keys GitHub publishes (api.github.com/meta): a false github.com is refused.
cat > "$safe/hosts" <<'KEYS'
github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl
github.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBEmKSENjQEezOmxkZMy7opKgwFB9nkt5YRrYMjNuG5N87uRgg6CLrbo5wAdT/y6v0mKV0U2w0WZ2YB/++Tpockg=
KEYS
export GIT_SSH_COMMAND="ssh -i '$safe/key' -o IdentitiesOnly=yes -o UserKnownHostsFile='$safe/hosts' -o StrictHostKeyChecking=yes -o BatchMode=yes" GIT_TERMINAL_PROMPT=0
git init --quiet "$dest"
git -C "$dest" remote add origin "git@github.com:$REPO.git"
for try in 1 2 3 4 5; do
  if git -C "$dest" fetch --quiet --depth="${DEPTH:-1}" origin "$sha" > /dev/null 2>&1; then
    git -C "$dest" checkout --quiet --detach FETCH_HEAD > /dev/null 2>&1
    git -C "$dest" remote remove origin
    exit 0
  fi
  sleep $((try * 4))
done
echo "::error::the commit did not come"
exit 1
