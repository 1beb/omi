#!/usr/bin/env bash
# Build the omi-local Android APK: local_dev profile, no paywalls/marketing
# onboarding, backend on the Tailscale network.
#
#   OMI_API_BASE_URL=http://<host>.ts.net:8000/ ./scripts/omi-local-build.sh
#   OMI_API_BASE_URL=http://100.64.0.9:8000/    ./scripts/omi-local-build.sh
#   ./scripts/omi-local-build.sh                # emulator loopback default
set -euo pipefail
cd "$(dirname "$0")/../app"
exec flutter build apk --flavor dev --release \
  --dart-define=OMI_APP_PROFILE=local_dev \
  --dart-define=OMI_LOCAL_BUILD=true \
  --dart-define="OMI_API_BASE_URL=${OMI_API_BASE_URL:-http://127.0.0.1:8000/}"