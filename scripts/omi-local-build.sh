#!/usr/bin/env bash
# Build the omi-local Android APK: local_dev profile, no paywalls/marketing
# onboarding, backend on the Tailscale network.
#
#   OMI_API_BASE_URL=http://100.87.230.70:8080/ ./scripts/omi-local-build.sh
#   OMI_API_BASE_URL=http://<host>.ts.net:8080/  ./scripts/omi-local-build.sh
#   ./scripts/omi-local-build.sh                # primary backend default
set -euo pipefail
# Prefer the Flutter/JDK this machine builds with: Flutter 3.44.5 (Gradle
# 8.14.2) and JDK 21. Falls back to PATH when they are absent.
export PATH="$HOME/apps/jdk-21/bin:$HOME/apps/flutter-3.44.5/bin:$HOME/apps/android-sdk/platform-tools:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/apps/android-sdk}"
export JAVA_HOME="${JAVA_HOME:-$HOME/apps/jdk-21}"
cd "$(dirname "$0")/../app"
# Auth emulator: primary's homelab Auth emulator listens on 9099. Without these
# defines the app checks 127.0.0.1:9099 on the phone and reports 'cannot reach'.
exec flutter build apk --flavor dev --release \
  --dart-define=OMI_APP_PROFILE=local_dev \
  --dart-define=OMI_LOCAL_BUILD=true \
  --dart-define="OMI_API_BASE_URL=${OMI_API_BASE_URL:-http://100.87.230.70:8080/}" \
  --dart-define="OMI_FIREBASE_AUTH_EMULATOR_HOST=${OMI_FIREBASE_AUTH_EMULATOR_HOST:-100.87.230.70}" \
  --dart-define="OMI_FIREBASE_AUTH_EMULATOR_PORT=${OMI_FIREBASE_AUTH_EMULATOR_PORT:-9099}"