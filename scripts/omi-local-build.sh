#!/usr/bin/env bash
# Build the omi-local Android APK: local_dev profile, no paywalls/marketing
# onboarding, backend on the Tailscale network.
#
#   OMI_API_BASE_URL=http://<host>.ts.net:8000/ ./scripts/omi-local-build.sh
#   OMI_API_BASE_URL=http://100.64.0.9:8000/    ./scripts/omi-local-build.sh
#   ./scripts/omi-local-build.sh                # emulator loopback default
set -euo pipefail
# Prefer the Flutter/JDK this machine builds with: Flutter 3.44.5 (Gradle
# 8.14.2) and JDK 21. Falls back to PATH when they are absent.
export PATH="$HOME/apps/jdk-21/bin:$HOME/apps/flutter-3.44.5/bin:$HOME/apps/android-sdk/platform-tools:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/apps/android-sdk}"
export JAVA_HOME="${JAVA_HOME:-$HOME/apps/jdk-21}"
cd "$(dirname "$0")/../app"
# Auth emulator: same Tailscale host and port as omi-local-up (9200, not the
# 9099 default, which the homelab auth emulator holds). Without these defines
# the app checks 127.0.0.1:9099 on the phone and reports 'cannot reach'.
exec flutter build apk --flavor dev --release \
  --dart-define=OMI_APP_PROFILE=local_dev \
  --dart-define=OMI_LOCAL_BUILD=true \
  --dart-define="OMI_API_BASE_URL=${OMI_API_BASE_URL:-http://$(tailscale ip -4 2>/dev/null || echo 127.0.0.1):8100/}" \
  --dart-define="OMI_FIREBASE_AUTH_EMULATOR_HOST=${OMI_FIREBASE_AUTH_EMULATOR_HOST:-$(tailscale ip -4 2>/dev/null || echo 127.0.0.1)}" \
  --dart-define="OMI_FIREBASE_AUTH_EMULATOR_PORT=${OMI_FIREBASE_AUTH_EMULATOR_PORT:-9200}"