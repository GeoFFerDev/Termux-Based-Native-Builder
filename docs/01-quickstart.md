# 01 · Quickstart (manual, step-by-step)

If you ran `scripts/setup.sh`, most of this is already done. These are the exact
manual steps, kept here so you know precisely what's happening and can
reproduce it anywhere.

## 1. Install Termux prerequisites

```bash
pkg update -y && pkg upgrade -y
pkg install -y \
  git curl wget unzip zip which file \
  openjdk-21 \
  gh \
  android-sdk android-tools \
  apksigner d8 zipalign \
  termux-api
```

`android-sdk` gives you native build-tools 36.1.0 *and* a glibc-free `aapt2`.
`android-tools` gives you `adb`. `termux-api` is optional but useful for
device-facing calls.

## 2. Set environment variables

```bash
export ANDROID_HOME="$PREFIX/opt/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/platform-tools:$PATH"
```

Persist them in `~/.bashrc`.

## 3. Accept SDK licenses

Termux ships pre-accepted licenses, but if you build with a downloaded SDK you
may need:

```bash
mkdir -p "$ANDROID_HOME/licenses"
echo 24333f8a63b6825ea9c5514f83c2829b004d1fee > "$ANDROID_HOME/licenses/android-sdk-license"
```

## 4. Bootstrap the Gradle wrapper

A real Android project has `gradlew` + `gradlew.bat` + `gradle/wrapper/*` and a
`gradle-wrapper.properties` pinning **Gradle 8.11.1**:

```properties
# gradle/wrapper/gradle-wrapper.properties
distributionUrl=https\://services.gradle.org/distributions/gradle-8.11.1-bin.zip
networkTimeout=10000
```

If you don't have a wrapper jar yet, create it from any machine/the AI CLI by
generating a project scaffold (see `03-project-scaffold.md`), or download the
Gradle zip and symlink its `bin/gradle`.

## 5. Create the project files

See `docs/03-project-scaffold.md` — these are the `build.gradle.kts`,
`settings.gradle.kts`, and `gradle.properties` that compile.

## 6. Build

```bash
cd ~/my-app
./gradlew :app:compileDebugKotlin --no-daemon   # fast iteration
./gradlew :app:assembleDebug --no-daemon        # full APK
```

## 7. Sign (critical — see 05-signing.md)

```bash
PREFIX="$PREFIX"
"$PREFIX/bin/zipalign" -f 4 app-debug.apk aligned.apk
"$PREFIX/bin/apksigner" sign --ks ~/debug.keystore \
  --ks-key-alias androiddebugkey --ks-pass pass:android --key-pass pass:android \
  --v2-signing-enabled true --v3-signing-enabled true --v1-signing-enabled false \
  --out app-signed.apk aligned.apk
```

## 8. Deploy over wireless adb

```bash
adb connect YOUR_DEVICE_IP:PORT
adb -s YOUR_DEVICE_IP:PORT install -r app-signed.apk
adb -s YOUR_DEVICE_IP:PORT shell monkey -p com.your.app -c android.intent.category.LAUNCHER 1
```