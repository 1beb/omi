#!/usr/bin/env bash
# Export Firestore + Auth from the running emulators to the import dir, then
# copy it to a timestamped backup. Run while the stack is up (or before
# dev-down). The emulator only exports on exit, so this is the crash guard.
#
#   ./scripts/omi-local-backup.sh
set -euo pipefail
cd "$(dirname "$0")/.."
BASE="${OMI_LOCAL_STATE_ROOT:-$HOME/.local/share/omi-local}"
INSTANCE="${OMI_HARNESS_INSTANCE:-default}"
STATE="$BASE/$INSTANCE"
EXPORT_DIR="$STATE/services/firebase-export"
STAMPED="$STATE/services/backups/$(date +%Y%m%d-%H%M%S)"
PROJECT="${FIREBASE_PROJECT_ID:-demo-omi-local}"
PINNED="$(python3 -c 'import json; print(json.load(open("package.json"))["devDependencies"]["firebase-tools"])')"

mkdir -p "$EXPORT_DIR" "$STAMPED"
npx --yes "firebase-tools@${PINNED}" emulators:export "$EXPORT_DIR" --project "$PROJECT"
cp -r "$EXPORT_DIR/." "$STAMPED/"
echo "Backed up Firestore+Auth to $EXPORT_DIR and $STAMPED"