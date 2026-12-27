#!/usr/bin/env bash
# Emulator E2E: boot the omi-dev AVD, build the omi-local APK, run the smoke
# integration test. No phone, no QA loop. Needs Android SDK + Flutter on PATH.
#
#   ./scripts/omi-local-e2e.sh
#   AVD_NAME=Pixel_8 ./scripts/omi-local-e2e.sh
set -euo pipefail
cd "$(dirname "$0")/.."
AVD="${AVD_NAME:-omi-dev}"
export ANDROID_SERIAL="${ANDROID_SERIAL:-emulator-5554}"

if ! adb devices | grep -q "$ANDROID_SERIAL.*device"; then
  echo "Booting AVD $AVD (first boot takes a few minutes)..."
  "$ANDROID_HOME/emulator/emulator" -avd "$AVD" -no-window -gpu swiftshader_indirect -memory 2048 &
  EMU_PID=$!
  trap 'kill $EMU_PID 2>/dev/null || true' EXIT
  adb wait-for-device
  until adb -s "$ANDROID_SERIAL" shell getprop sys.boot_completed 2>/dev/null | grep -q '^1$'; do sleep 5; done
fi

cd app
flutter test integration_test/omi_local_smoke_test.dart -d "$ANDROID_SERIAL" \
  --dart-define=OMI_APP_PROFILE=local_dev \
  --dart-define=OMI_LOCAL_BUILD=true \
  --dart-define="OMI_API_BASE_URL=${OMI_API_BASE_URL:-http://127.0.0.1:8000/}"