#!/usr/bin/env bash
# Emulator E2E gate: boot omi-dev, install the release APK, run the smoke
# integration test, and fail if the app hits a loopback address. This is the
# check that runs before any APK reaches the phone.
#
#   ./scripts/omi-local-e2e.sh
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/apps/jdk-21/bin:$HOME/apps/flutter-3.44.5/bin:$HOME/apps/android-sdk/platform-tools:$PATH"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/apps/android-sdk}"
export JAVA_HOME="${JAVA_HOME:-$HOME/apps/jdk-21}"
AVD="${AVD_NAME:-omi-dev}"
export ANDROID_SERIAL="${ANDROID_SERIAL:-emulator-5554}"
TAILNET="$(tailscale ip -4 2>/dev/null || echo 127.0.0.1)"
export OMI_API_BASE_URL="${OMI_API_BASE_URL:-http://${TAILNET}:8100/}"
export OMI_FIREBASE_AUTH_EMULATOR_HOST="${OMI_FIREBASE_AUTH_EMULATOR_HOST:-$TAILNET}"
export OMI_FIREBASE_AUTH_EMULATOR_PORT="${OMI_FIREBASE_AUTH_EMULATOR_PORT:-9200}"

if ! adb devices | grep -q "$ANDROID_SERIAL.*device"; then
  echo "Booting AVD $AVD..."
  "$ANDROID_HOME/emulator/emulator" -avd "$AVD" -no-window -gpu swiftshader_indirect -memory 4096 -accel on &
  trap 'kill $! 2>/dev/null || true' EXIT
  adb wait-for-device
  until adb -s "$ANDROID_SERIAL" shell getprop sys.boot_completed 2>/dev/null | grep -q '^1$'; do sleep 5; done
fi

echo "Installing release APK..."
adb -s "$ANDROID_SERIAL" install -r app/build/app/outputs/flutter-apk/app-dev-release.apk

echo "Smoke test on emulator..."
cd app
flutter test integration_test/omi_local_smoke_test.dart -d "$ANDROID_SERIAL" --flavor dev \
  --dart-define=OMI_APP_PROFILE=local_dev \
  --dart-define=OMI_LOCAL_BUILD=true \
  --dart-define="OMI_API_BASE_URL=$OMI_API_BASE_URL" \
  --dart-define="OMI_FIREBASE_AUTH_EMULATOR_HOST=$OMI_FIREBASE_AUTH_EMULATOR_HOST" \
  --dart-define="OMI_FIREBASE_AUTH_EMULATOR_PORT=$OMI_FIREBASE_AUTH_EMULATOR_PORT"

echo "Launch check: no loopback socket errors in logcat..."
adb -s "$ANDROID_SERIAL" logcat -c
adb -s "$ANDROID_SERIAL" shell monkey -p com.friend.ios.dev -c android.intent.category.LAUNCHER 1 >/dev/null
sleep 8
if adb -s "$ANDROID_SERIAL" logcat -d | grep -aiE 'SocketException' | grep -av 'Conscrypt' | grep -q '127\.0\.0\.1'; then
  echo "FAIL: app used 127.0.0.1" >&2
  adb -s "$ANDROID_SERIAL" logcat -d | grep -ai 'SocketException' | grep -av Conscrypt | head -10 >&2
  exit 1
fi
echo "E2E gate passed. Safe to install on phone."