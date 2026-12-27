#!/usr/bin/env bash
# Run on the owner's computer: burn.sh RUN ...     Takes the sealed files of a run away from GitHub, once they are here.
set -euo pipefail
here="${BUILDS_REPO:-jeancatarina/game-builds}"
for run in "$@"; do
  [ "$(gh api "repos/$here/actions/runs/$run" --jq .status)" = completed ] || { echo "$run is still at work"; exit 1; }
  for id in $(gh api "repos/$here/actions/runs/$run/artifacts?per_page=100" --jq '.artifacts[].id'); do gh api -X DELETE "repos/$here/actions/artifacts/$id"; done
  echo "$run: $(gh api "repos/$here/actions/runs/$run/artifacts" --jq .total_count) left"
done
