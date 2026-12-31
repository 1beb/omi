#!/usr/bin/env bash
# Pull upstream (BasedHardware/omi) into this fork. One merge commit on main,
# per repo convention (merge commits, never squash). Run from a clean tree.
#
#   ./scripts/sync-upstream.sh
set -euo pipefail
cd "$(dirname "$0")/.."
git fetch upstream main
git checkout main
git merge --no-ff upstream/main -m "Merge upstream/main ($(date +%F))"
git push origin main
echo "Synced. Now rebase feat branches on main and check omi-local gates:" \
     "kOmiLocalBuild, MODEL_QOS=local, scripts/omi-local-*."