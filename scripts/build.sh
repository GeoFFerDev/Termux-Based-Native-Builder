#!/usr/bin/env bash
# ==============================================================================
# Build an Android app with Gradle on Termux, then sign the APK with the
# Termux-native signing tools (see docs/05-signing.md for WHY external signing).
#
# Usage:
#   bash build.sh <project-dir> [debug|release]
#   bash build.sh ~/my-app debug
# ==============================================================================
set -euo pipefail

PROJECT_DIR="${1:?Usage: build.sh <project-dir> [debug|release]}"
BUILD_TYPE="${2:-debug}"

if [ ! -d "$PROJECT_DIR" ]; then
  echo "Project dir not found: $PROJECT_DIR" >&2
  exit 1
fi

export ANDROID_HOME="${ANDROID_HOME:-$PREFIX/opt/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/platform-tools:$PATH"

cd "$PROJECT_DIR"

echo "==> Compiling (${BUILD_TYPE}) ..."
if [ "$BUILD_TYPE" = "debug" ]; then
  ./gradlew :app:assembleDebug --no-daemon
  APK="$PROJECT_DIR/app/build/outputs/apk/debug/app-debug.apk"
else
  ./gradlew :app:assembleRelease --no-daemon
  APK="$PROJECT_DIR/app/build/outputs/apk/release/app-release-unsigned.apk"
fi

if [ ! -f "$APK" ]; then
  echo "Expected APK not found. Build output differs; check the task output." >&2
  exit 1
fi

OUT="${OUT_DIR:-$PROJECT_DIR/app/build/outputs/apk}"
SIGNED="${OUT}/app-signed_${BUILD_TYPE}.apk"
KEYSTORE="${KEYSTORE:-$HOME/debug.keystore}"
ALIAS="${KEYSTORE_ALIAS:-androiddebugkey}"
PASS="${KEYSTORE_STOREPASS:-android}"

mkdir -p "$OUT"
# External zipalign + apksigner (SDK/Userland versions are the wrong arch;
# Termux's build-tools provide aapt/aapt2 which Gradle needs, while these
# binaries are used for alignment/signing only).
"$PREFIX/bin/zipalign" -f 4 "$APK" "$OUT/signed-align.apk"
"$PREFIX/bin/apksigner" sign --ks "$KEYSTORE" \
  --ks-key-alias "$ALIAS" --ks-pass "pass:$PASS" --key-pass "pass:$PASS" \
  --v2-signing-enabled true --v3-signing-enabled true --v1-signing-enabled false \
  --out "$SIGNED" "$OUT/signed-align.apk"

rm -f "$OUT/signed-align.apk"

echo "==> Signed APK: $SIGNED"
"$PREFIX/bin/apksigner" verify --verbose "$SIGNED" 2>&1 | grep -iE "verif|scheme" | head -5