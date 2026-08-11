#!/usr/bin/env bash
# ==============================================================================
# Deploy a built APK to a phone over wireless ADB (no USB cable needed).
#
# Usage:
#   bash deploy.sh <apk> [device-ip:port]
#
# The device's port rotates on every boot/reconnect, so you'll usually supply
# it (or scan with the helper below).
# ==============================================================================
set -euo pipefail

APK="${1:?Usage: deploy.sh <apk> [device-ip:port]}"
DEVICE="${2:-}"

if [ -z "$DEVICE" ]; then
  echo "No device given. Scanning common subnets for an adb device..."
  # Example for the common LAN 192.168.1.x. Adjust to your network.
  for p in $(seq 30000 39000); do
    adb connect "YOUR_DEVICE_IP:$p" 2>/dev/null | grep -q "connected" && { DEVICE="YOUR_DEVICE_IP:$p"; break; }
  done
fi
[ -z "$DEVICE" ] && { echo "No device found. Pass it: bash deploy.sh <apk> ip:port" >&2; exit 1; }

adb connect "$DEVICE" 2>&1 | tail -1
adb -s "$DEVICE" install -r "$APK" 2>&1 | tail -1
adb -s "$DEVICE" shell am force-stop com.your.app 2>/dev/null || true
adb -s "$DEVICE" shell monkey -p com.your.app -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 || true
echo "==> Launched. (Replace com.your.app with your applicationId.)"