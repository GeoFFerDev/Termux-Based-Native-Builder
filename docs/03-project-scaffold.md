# 03 · Project scaffold (the Gradle/Kotlin/Compose files)

This is a minimal, proven skeleton. Have your AI CLI generate an app on top of
this structure. Paths shown for a project at `~/my-app`.

## `settings.gradle.kts`

```kotlin
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "MyApp"
include(":app")
```

## Root `build.gradle.kts`

```kotlin
plugins {
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.4.0" apply false
    id("org.jetbrains.kotlin.plugin.serialization") version "2.4.0" apply false
    id("org.jetbrains.kotlin.plugin.parcelize") version "2.4.0" apply false
    id("com.google.gms.google-services") version "4.4.2" apply false   // only if Firebase
}
```

## `gradle.properties` (THE critical file)

```properties
android.useAndroidX=true
android.nonTransitiveRClass=true
android.enableJetifier=false

org.gradle.jvmargs=-Xmx1536m -XX:MaxMetaspaceSize=512m -Dfile.encoding=UTF-8 -Djava.io.tmpdir=$HOME/tmp
org.gradle.parallel=false
org.gradle.daemon=false
org.gradle.configureondemand=false

kotlin.suppressGradlePluginWarnings=DeprecatedGradleVersionWarning

# MANDATORY on Termux: use the native bionic aapt2, not the glibc one from Maven.
android.aapt2FromMavenOverride=$PREFIX/opt/android-sdk/build-tools/36.1.0/aapt2
```

> `android.aapt2FromMavenOverride` is the single most important line. Without it
> the build fails with an "exec format / cannot execute binary" style error.
> Replace `$PREFIX` with the literal path, e.g.
> `/data/data/com.termux/files/usr/opt/android-sdk/build-tools/36.1.0/aapt2`.

## `app/build.gradle.kts`

```kotlin
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
    id("org.jetbrains.kotlin.plugin.serialization")
    id("org.jetbrains.kotlin.plugin.parcelize")
}
android {
    namespace = "com.your.app"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.your.app"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    buildFeatures { compose = true }
}
kotlin {
    compilerOptions { jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17) }
}
dependencies {
    implementation(platform("androidx.compose:compose-bom:2024.12.01"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.activity:activity-compose:1.9.3")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.7")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.7")
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
    debugImplementation("androidx.compose.ui:ui-tooling")
}
```

> Read the Compose / lifecycle BOM versions from what resolves — let the AI CLI
> pick current stable versions; the structure above is what compiles on this
> stack.

## `local.properties`

```properties
sdk.dir=$PREFIX/opt/android-sdk
```
(or the literal path, e.g. `/data/data/com.termux/files/usr/opt/android-sdk`).
> Warning: contains a machine-specific path — do NOT commit it (see `.gitignore`).

## AndroidManifest and source tree

```
app/src/main/AndroidManifest.xml
app/src/main/java/com/your/app/MainActivity.kt
app/src/main/res/values/themes.xml, strings.xml, colors.xml
```

`MainActivity.kt` should call `setContent { ... }` with your Compose UI and use
an `AppCompat`/M3 theme. Your AI CLI fills this out.

## The wrapper

```
gradlew
gradlew.bat
gradle/wrapper/gradle-wrapper.jar        (binary — committed)
gradle/wrapper/gradle-wrapper.properties (Gradle 8.11.1)
```

Generate with `gradle wrapper --gradle-version 8.11.1` or have the AI CLI add it.