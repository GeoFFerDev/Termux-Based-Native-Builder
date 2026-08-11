#!/usr/bin/env bash
# ==============================================================================
# One-shot Termux environment setup for building native Android apps.
#
#   bash setup.sh
#
# This installs EVERYTHING needed to compile an Android app entirely on-device
# with Termux (no PC, no root, no Docker), and is safe to re-run.
#
# It does NOT contain or require any secrets. A debug keystore is generated
# locally (see scripts/generate-keystore.sh).
# ==============================================================================
set -euo pipefail

echo "==> Updating package lists"
pkg update -y
pkg upgrade -y

echo "==> Installing base tooling"
pkg install -y \
  git \
  curl \
  wget \
  unzip \
  zip \
  which \
  openjdk-21 \
  gh \
  android-tools \
  apksigner \
  d8 \
  zipalign \
  file

echo "==> SDK layout"
# $ANDROID_HOME is the location of the Android SDK. Termux's android-sdk
# package already provides native build-tools (incl. a glibc-free aapt2) so we
# simply point the layout at it.
export ANDROID_HOME="${ANDROID_HOME:-$PREFIX/opt/android-sdk}"
echo "export ANDROID_HOME=$ANDROID_HOME" >> ~/.bashrc
echo "export ANDROID_SDK_ROOT=$ANDROID_HOME" >> ~/.bashrc
export PATH="$ANDROID_HOME/build-tools/36.1.0:$ANDROID_HOME/platform-tools:$PATH"
echo "export PATH=\"$ANDROID_HOME/build-tools/36.1.0:\$ANDROID_HOME/platform-tools:\$PATH\"" >> ~/.bashrc

# Android SDK components provided by the termux 'android-sdk' package.
# If your GNU/Linux-style SDK lives elsewhere (e.g. ~/android-sdk), install it
# separately with sdkmanager and set ANDROID_HOME accordingly. The aapt2
# OVERRIDE below is the critical part that makes Gradle work on Termux at all.
pkg install -y android-sdk

echo "==> Verifying toolchain"
java -version 2>&1 | head -1
git --version
adb version 2>&1 | head -1
which zipalign apksigner aapt2

echo "==> Finished. Source your shell:  source ~/.bashrc"
echo "    Then run:  bash scripts/generate-keystore.sh"