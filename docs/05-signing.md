# 05 · Signing the APK (the #1 failure point)

## The problem, explained

Android requires every APK (even debug) to be **signed**. There are two
byte-tools involved:

- **zipalign** — aligns zip entries so the OS can mmap them directly.
- **apksigner** — signs using the v2/v3 APK signature schemes.

On a normal computer you use the binaries inside `build-tools/`. **On Termux
they're the wrong architecture and crash.** The SDK-shipped `apksigner`/`zipalign`
are ELF binaries built for x86/glibc and simply won't run on aarch64/bionic.

**The fix:** use the **Termux-native** binaries at:

```bash
"$PREFIX/bin/zipalign"
"$PREFIX/bin/apksigner"
```

(These come from the `zipalign` and `apksigner` Termux packages.)

## Why the Gradle-built APK isn't trusted afterward

When Gradle signs a debug build it uses `~/.android/debug.keystore`. That
produces a signature that doesn't match re-signing with our external tools —
so you **re-sign externally** to get a consistent, installable APK.

## The keystore

Create one (or use `scripts/generate-keystore.sh`):

```bash
keytool -genkeypair -v \
  -keystore ~/debug.keystore \
  -alias androiddebugkey \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass android -keypass android \
  -dname "CN=Android Debug,O=Android,C=US"
```

## Signing commands

```bash
PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"

"$PREFIX/bin/zipalign" -f 4 app-debug.apk signed-align.apk

"$PREFIX/bin/apksigner" sign \
  --ks ~/debug.keystore \
  --ks-key-alias androiddebugkey \
  --ks-pass pass:android \
  --key-pass pass:android \
  --v2-signing-enabled true \
  --v3-signing-enabled true \
  --v1-signing-enabled false \
  --out app-signed.apk signed-align.apk

rm -f signed-align.apk
```

> `--v1-signing-enabled false` plus v2/v3 true matches current Android defaults
> and is required for modern minSdk/targetSdk.

## Verify

```bash
"$PREFIX/bin/apksigner" verify --verbose app-signed.apk
# Expect: Verifies ... v2 scheme: true, v3 scheme: true
```

## For a production app

Use a **release keystore** (never commit it — see `.gitignore`), keep the
passphrase in an env var or a secrets manager, and sign the release build the
same way. Only the keystore + versions change.