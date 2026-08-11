# 06 · Deploying over wireless adb

Debugging on a real phone beats emulators (and Termux can't run the Android
emulator). Push your APK straight from your own phone to itself over **wireless
adb** — no USB cable.

## Wireless setup (one-time)

Enable wireless debugging on the device (Developer options →
"Wireless debugging"). On first connect you pair with a code; afterwards the
device is rememberable.

All termux-side `adb` comes from the `android-tools` package.

## Connect

ADB's wireless **port rotates** every reconnect, so connect fresh each session:

```bash
adb connect YOUR_DEVICE_IP:PORT
adb devices          # confirm it shows "device" (not "unauthorized")
```

If the port is unknown, scan a plausible one:
```bash
for p in $(seq 30000 39000); do
  adb connect YOUR_DEVICE_IP:$p 2>/dev/null | grep -q connected && break
done
adb devices
```
(Adjust the subnet/range to your LAN. `adb connected` on a useless port emits
"failed to connect"; only a real port prints "connected".)

## Install & relaunch

```bash
adb -s YOUR_DEVICE_IP:PORT install -r app-signed.apk      # -r keeps app data
adb -s YOUR_DEVICE_IP:PORT shell am force-stop com.your.app
adb -s YOUR_DEVICE_IP:PORT shell monkey -p com.your.app -c android.intent.category.LAUNCHER 1
```

`monkey ... 1` is the standard way to launch an app on a device via adb.

## Screenshot (UI verification)

```bash
adb -s YOUR_DEVICE_IP:PORT exec-out screencap -p > screen.png
adb -s YOUR_DEVICE_IP:PORT shell "uiautomator dump /sdcard/ui.xml"
adb -s YOUR_DEVICE_IP:PORT shell cat /sdcard/ui.xml
```

`uiautomator dump` + read the XML back gives you the current UI text — great for
verifying your app actually rendered what you expect.

## Logs & crash inspection

```bash
adb -s YOUR_DEVICE_IP:PORT logcat -d | grep -iE "yourpack|AndroidRuntime|FATAL"
adb -s YOUR_DEVICE_IP:PORT shell ps | grep yourpack        # is the process alive?
```

## Alternative: file-based install (no adb)

If adb is unavailable, copy the APK to shared storage and open it:
```bash
termux-setup-storage
cp app-signed.apk ~/storage/downloads/
termux-open --content-type application/vnd.android.package-archive \
  ~/storage/downloads/app-signed.apk
```

## Reconnect after the port changes

If a previous session's port dies, just re-run `adb connect` with the new port
and re-`install -r`. App data is preserved thanks to `-r`.