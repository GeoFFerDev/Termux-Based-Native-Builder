# 07 · Giving your AI CLI the rules (AGENTS.md)

The whole point of this repo is that an **interactive AI CLI** (opencode, claude,
etc.) drives the build for you. To get reliable, compiling code instead of
broken edits, drop this `AGENTS.md` into **your app project root**. It encodes
the hard-won lessons that make Termux native builds work.

```markdown
# AGENTS.md — rules for AI coding agents in this project

## Build command (non-negotiable)
After EVERY feature/edit, run and fix errors before reporting done:

    cd <PROJECT> && ./gradlew :app:compileDebugKotlin --no-daemon

Treat `BUILD SUCCESSFUL` as the ONLY definition of "done".
Any line matching `e:` = not done. `w:` (deprecation) is acceptable.

## Validate BEFORE building (saves 1–3 min per Gradle run)
Before invoking Gradle, self-check every edited Kotlin file:
- Scope correctness: a `val` declared inside a composable lambda whose consumer
  is outside it will not compile. Check where declarations live vs where they're
  read.
- Imports: every Compose modifier used must be imported. `androidx.compose.foundation.*`
  does NOT cover foundation items like `horizontalScroll`/`verticalScroll`/`clip`
  (those need `androidx.compose.foundation.*` explicit import lines).
- No duplicate declarations left after moving blocks.
- String vs Char literals: `'abc'` is a compile error; use `"abc"`.
- Compose scope lambdas: `Box { }` content is `BoxScope.() -> Unit`; don't pass
  a bare `@Composable () -> Unit` where a scoped receiver is expected.

## Project conventions
- Screens: Jetpack Compose + Material 3. Prefer M3 components; deprecated names
  (Divider→HorizontalDivider, TabRow→PrimaryTabRow) are warnings only.
- Don't add big dependency libraries for one icon/glyph; use material icons or
  draw a small inline Canvas/Text glyph.
- `LaunchedEffect` for setup; `rememberCoroutineScope`+`launch` for
  user-triggered async. Never block the main thread with I/O.
- Any new persisted object must be `@kotlinx.serialization.Serializable` and
  wired through the repository + StateFlow + `collectAsState` in the screen.

## Environment (Termux)
- JAVA_HOME=$PREFIX/lib/jvm/java-21-openjdk
- ANDROID_HOME=$PREFIX/opt/android-sdk
- Use `--no-daemon`; never start the Gradle daemon.
- The `android.aapt2FromMavenOverride` line in gradle.properties MUST stay set
  to the native aapt2 or every build fails.

## Verification before claiming success
- After assembleDebug: re-sign externally (zipalign + apksigner from $PREFIX/bin),
  `adb -s <ip:port> install -r`, force-stop, relaunch, screenshot. Confirm the UI
  rendered before saying "done".
```

## Making it project-agnostic

Replace `<PROJECT>` with the actual path and `com.your.app` with your
`applicationId`. Keep the checklist section verbatim — those specific failure
patterns (missing imports, scope leaks, string-vs-char) are the ones that break
Compose builds most often.