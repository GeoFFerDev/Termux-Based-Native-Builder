# 04 · Building

## Compile-fast loop (recommended during development)

```bash
cd ~/my-app
./gradlew :app:compileDebugKotlin --no-daemon        # ~1-2 min incremental
```

Treat **`BUILD SUCCESSFUL`** as the definition of "done" and **any `e:` line**
(an error) as "not done". `w:` lines are deprecation warnings — fix if trivial.

## Full APK

```bash
./gradlew :app:assembleDebug --no-daemon
```

Output: `app/build/outputs/apk/debug/app-debug.apk`

## Always `--no-daemon`

The Gradle daemon is flaky under Termux memory pressure. Keep daemon off
(`org.gradle.daemon=false`) and prefer `--no-daemon`.

## Memory / CPU tuning (`gradle.properties`)

```properties
org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=UTF-8 -Djava.io.tmpdir=$HOME/tmp
org.gradle.parallel=false
org.gradle.daemon=false
```

- `-Xmx1536m` caps the JVM heap so Termux doesn't get OOM-killed.
- `-Djava.io.tmpdir=$HOME/tmp` points temp storage somewhere writable.
- Keep parallelism off to limit peak RAM.

## Cold builds are slow — be patient

First builds can take **several minutes** (downloading Gradle dist + deps).
Subsequent incremental builds are ~1–2 min. Do not kill a cold build early.

## If a build "hangs"

1. Check memory: `termux-battery-status` / `free -h`.
2. Retry once — transient OOM/dex issues often pass.
3. Ensure `ANDROID_HOME` is set and `aapt2FromMavenOverride` is correct
   (see `02` & `03`).

## Verifying what resolved

```bash
./gradlew :app:dependencies --configuration debugRuntimeClasspath   # heavy, but shows versions
```