#!/bin/sh
set -eu

APK_COUNT="$(find dist -type f -name '*universal*foss*release*.apk' -print | wc -l | tr -d '[:space:]')"
if [ "$APK_COUNT" -ne 1 ]; then
  echo "FAIL: expected exactly one universal FOSS release APK; found $APK_COUNT"
  find dist -type f -name '*.apk' -print
  exit 1
fi

APK="$(find dist -type f -name '*universal*foss*release*.apk' -print | sed -n '1p')"
if [ -z "$APK" ]; then
  echo "FAIL: universal FOSS release APK path is empty"
  exit 1
fi

echo "Installing: $APK"
adb install -r "$APK"
adb shell am force-stop echo.music.iad1tya
adb logcat -c
adb shell am start -W -n echo.music.iad1tya/.MainActivity
sleep 20

PID="$(adb shell pidof echo.music.iad1tya | tr -d '\r')"
if [ -z "$PID" ]; then
  echo "FAIL: app process is not running after launch"
  adb logcat -d -s AndroidRuntime:E
  exit 1
fi

adb logcat -d -s AndroidRuntime:E > runtime-smoke-logcat.txt
if grep -q "FATAL EXCEPTION" runtime-smoke-logcat.txt; then
  echo "FAIL: fatal Android runtime exception detected"
  cat runtime-smoke-logcat.txt
  exit 1
fi

echo "PASS: universal APK installed; MainActivity launched; process $PID remained alive for 20 seconds; no fatal AndroidRuntime exception."
