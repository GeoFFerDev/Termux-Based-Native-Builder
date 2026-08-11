# Termux-Based-Native-Builder

Build **real, native Android apps** entirely on your phone using **Termux** and an
**AI CLI** (like opencode). No PC. No cloud. No root. No Docker. Just Termux,
one userland, an interactive AI coding agent, and Gradle.

This repository is a **proven, working recipe** — every command & version below
was validated on a real device (Android, aarch64, Termux). It documents the full
toolchain, the non-obvious fixes that normally waste days, and ready-to-run
scripts.

> The app code itself is **not** included — this repo is the *builder*, so that
> anyone can bootstrap the environment and use their AI CLI to generate their
> own app.

---

## Table of contents
1. [What this gives you](#what-this-gives-you)
2. [How it works (architecture)](#how-it-works)
3. [Quick start](#quick-start)
4. [The toolchain](#the-toolchain)
5. [Critical gotchas (read first)](#critical-gotchas---read-before-you-run)
6. [Docs](#docs)
7. [License](#license)

---

## What this gives you

- A **one-shot `setup.sh`** that installs the entire toolchain.
- Proven **Kotlin + Jetpack Compose** Gradle builds on-device.
- **Correct signing** workflow (the single most common failure point).
- **Wireless ADB deployment** to your phone with screenshots.
- An **AGENTS.md** you drop into your project so your AI CLI knows the rules
  (compile-first, self-validate Kotlin before Gradle, never edit fragile code).
- Exact package names, versions, and environment variables that *actually work*
  (no guesswork).

## How it works

```
Termux (apps run Android natively)
 └─ openjdk-21  (Gradle + Kotlin compiler)
 └─ android-sdk (Termux package: build-tools 36.1.0, aapt2, platform-tools)
 └─ gradle wrapper 8.11.1  +  AGP 8.7.3 / Kotlin 2.4.0
 └─ AI CLI (opencode) drives edits + runs the build commands
 └─ zipalign + apksigner (Termux-native) sign the APK
 └─ adb (wireless) installs the APK onto the same phone
```

## Quick start

```bash
# 1. Clone this repo
git clone https://github.com/GeoFFerDev/Termux-Based-Native-Builder.git
cd Termux-Based-Native-Builder

# 2. Install everything (or run the steps manually, see docs/)
bash scripts/setup.sh

# 3. Generate your signing keystore
bash scripts/generate-keystore.sh

# 4. Make your Android project (AI CLI helps here):
#    - create build.gradle.kts / settings.gradle.kts / gradle wrapper
#    - copy AGENTS.md (docs/07-ai-cli-guide.md) into your project root
bash scripts/build.sh ~/my-app debug

# 5. Deploy to your phone over wireless adb
bash scripts/deploy.sh ~/my-app/app/build/outputs/apk/debug/app-signed_debug.apk 192.168.1.x:PORT
```

See [docs/01-quickstart.md](docs/01-quickstart.md) for the manual, step-by-step
version.

## The toolchain

Validated versions (aarch64 / Termux):

| Tool | Version | Package / source |
|---|---|---|
| Java (JDK) | OpenJDK **21.0.12** | `pkg install openjdk-21` |
| Gradle | **8.11.1** | wrapper (services.gradle.org) |
| Android Gradle Plugin | **8.7.3** | google() maven |
| Kotlin | **2.4.0** (android + compose + serialization + parcelize plugins) | mavenCentral |
| compileSdk / targetSdk | **35** | SDK platform android-35 |
| minSdk | **26** | app manifest |
| Android SDK | Termux package **android-sdk 36.0.0** (build-tools **36.1.0**) | `pkg install android-sdk` |
| Build tools / signing | `aapt2`, `zipalign`, `apksigner`, `d8` | termux packages |
| ADB | `android-tools` | `pkg install android-tools` |
| GitHub CLI | `gh 2.97.0` | `pkg install gh` |

## Critical gotchas — read before you run

1. **The aapt2 override is mandatory.** Gradle downloads a glibc `aapt2`, which
   **cannot run** on Android's bionic libc. You must tell Gradle to use Termux's
   native one:
   ```
   android.aapt2FromMavenOverride=$PREFIX/opt/android-sdk/build-tools/36.1.0/aapt2
   ```
   (in `gradle.properties` — the setup.sh guides you, full detail in
   [docs/04-building.md](docs/04-building.md)). Without this, builds fail with a
   cryptic "cannot execute binary" / linker error.

2. **Do NOT sign with `build-tools/apksigner`.** The SDK-shipped `apksigner` is
   built for the wrong architecture and crashes on Termux. Use the Termux-native
   binaries instead: `$PREFIX/bin/zipalign` and `$PREFIX/bin/apksigner` (see
   [docs/05-signing.md](docs/05-signing.md)).

3. **Gradle daemon is unreliable; use `--no-daemon`.** Termux memory pressure
   makes the daemon flaky. Prefer `./gradlew :app:assembleDebug --no-daemon`.
   Also cap heap in `gradle.properties` (`-Xmx1536m -XX:MaxMetaspaceSize=512m`)
   and give Gradle a real tmp dir (`-Djava.io.tmpdir=$HOME/tmp`).

4. **Java 17 vs 21.** AGP 8.7.3 works with JDK 17 or 21. Set `JAVA_HOME` to a real
   OpenJDK install (e.g. `$PREFIX/lib/jvm/java-21-openjdk`).

5. **`npm`/Node is not needed** for a pure Kotlin/Compose app. Don't waste time
   installing it.

## Docs

| Path | What's inside |
|---|---|
| [docs/01-quickstart.md](docs/01-quickstart.md) | Full manual install + build, step by step |
| [docs/02-prerequisites.md](docs/02-prerequisites.md) | Termux prerequisite packages & env vars |
| [docs/03-project-scaffold.md](docs/03-project-scaffold.md) | Gradle/Kotlin/Compose project files |
| [docs/04-building.md](docs/04-building.md) | Building, gradle.properties, memory tuning |
| [docs/05-signing.md](docs/05-signing.md) | Why + how to sign correctly on Termux |
| [docs/06-deploying.md](docs/06-deploying.md) | Wireless ADB deploy & screenshots |
| [docs/07-ai-cli-guide.md](docs/07-ai-cli-guide.md) | AGENTS.md to give your AI CLI the rules |
| [docs/design/color-palette.md](docs/design/color-palette.md) | A reusable M3 teal palette |
| [scripts/setup.sh](scripts/setup.sh) | One-shot environment installer |
| [scripts/generate-keystore.sh](scripts/generate-keystore.sh) | Local debug keystore |
| [scripts/build.sh](scripts/build.sh) | Build + sign an APK |
| [scripts/deploy.sh](scripts/deploy.sh) | Wireless ADB deploy |

## License

MIT © GeoFFerDev. See [LICENSE](LICENSE).