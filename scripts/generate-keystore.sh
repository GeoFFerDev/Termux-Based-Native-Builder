#!/usr/bin/env bash
# ==============================================================================
# Generate a local debug keystore used to sign your APK.
# Safe to re-run; regenerates the same store at the default path.
# ==============================================================================
set -euo pipefail

KEYSTORE="${KEYSTORE:-$HOME/debug.keystore}"
ALIAS="${KEYSTORE_ALIAS:-androiddebugkey}"
STOREPASS="${KEYSTORE_STOREPASS:-android}"
KEYPASS="${KEYSTORE_KEYPASS:-$STOREPASS}"

KEYTOOL="$(which keytool || echo "$PREFIX/opt/openjdk-21/bin/keytool")"
if [ ! -x "$KEYTOOL" ]; then
  echo "keytool not found. Install openjdk-21 (run scripts/setup.sh)." >&2
  exit 1
fi

if [ -f "$KEYSTORE" ]; then
  echo "Keystore already exists at $KEYSTORE (using it)."
  exit 0
fi

echo "==> Generating debug keystore at $KEYSTORE"
"$KEYTOOL" -genkeypair -v \
  -keystore "$KEYSTORE" \
  -alias "$ALIAS" \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$STOREPASS" -keypass "$KEYPASS" \
  -dname "CN=Android Debug,O=Android,C=US" 2>/dev/null || \
"$KEYTOOL" -genkeypair -v \
  -keystore "$KEYSTORE" \
  -alias "$ALIAS" \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$STOREPASS" -keypass "$KEYPASS" \
  -dname "CN=debug,O=debug,C=US"

echo "==> Done."
echo "    Store : $KEYSTORE"
echo "    Alias : $ALIAS"
echo "    Pass  : <stored in environment> (default is debug-only, fine for testing)"