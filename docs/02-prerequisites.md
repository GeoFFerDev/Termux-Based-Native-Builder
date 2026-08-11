# 02 · Prerequisites & environment

## Why this works on Termux at all

Android apps are built with Java/Kotlin. Termux can run a full OpenJDK and
executes normal Linux binaries, so Gradle and the Kotlin compiler run natively
on the phone. The only real blockers are:

1. **aapt2** (from Google Maven) is built for Linux glibc, but Android uses the
   **bionic** libc → it won't execute. Fixed by the `android.aapt2FromMavenOverride`
   in `gradle.properties`, pointing to **Termux's native aapt2**.
2. **Architecture** of helper binaries — SDK-shipped `apksigner` is the wrong
   arch → use `$PREFIX/bin/apksigner` and `$PREFIX/bin/zipalign`.

## Package list

Install with `pkg install ...`:

| Package | Provides | Required |
|---|---|---|
| `openjdk-21` | JDK 21 (javac, kotlinc deps, keytool) | yes |
| `android-sdk` | build-tools 36.1.0, **native aapt2**, platform-tools, sdkmanager | yes |
| `android-tools` | `adb`, `fastboot` | yes (deploy) |
| `apksigner` | APK v2/v3 signing | yes |
| `d8` | D8 dexer (used at build time) | yes |
| `zipalign` | APK alignment | yes |
| `git` | version control + push | yes |
| `gh` | GitHub CLI (auth, repos) | recommended |
| `curl wget unzip zip file` | general tooling | yes |

## Environment variables

Put these in `~/.bashrc`:

```bash
export ANDROID_HOME="$PREFIX/opt/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export JAVA_HOME="$PREFIX/lib/jvm/java-21-openjdk"
export PATH="$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/platform-tools:$PATH"
```

> Prefer `/usr/lib/jvm/java-21-openjdk` if that's where your JDK landed on your
> build — detect with `readlink -f $(which java)` or
> `ls $PREFIX/lib/jvm`.

## Verifying the install

```bash
java -version          # openjdk 21.x
git --version
adb version            # Android Debug Bridge version ...
which aapt2 zipalign apksigner
```

Every one of these must succeed before building.