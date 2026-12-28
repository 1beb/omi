#!/usr/bin/env bash
# Stop the stack, exporting Firestore+Auth first so nothing since the last
# clean shutdown is lost. Use this instead of `make dev-down` for omi-local.
set -euo pipefail
cd "$(dirname "$0")/.."
./scripts/omi-local-backup.sh || echo "backup failed; continuing with dev-down" >&2
exec make dev-down