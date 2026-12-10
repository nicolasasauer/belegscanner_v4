#!/usr/bin/env bash
# Startet einen Android-Emulator ohne Fenster (für GitHub-Runner, ubuntu-latest
# mit KVM). Nutzt das vorinstallierte Android-SDK ($ANDROID_HOME), kein
# Fremd-Action. Wartet, bis das Gerät gebootet ist.
#
#   bash tools/erfassung/emulator_starten.sh [API-Level, Standard 34]
set -euo pipefail

api="${1:-34}"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if [ -z "$sdk" ]; then
  echo "ANDROID_HOME ist nicht gesetzt." >&2
  exit 1
fi
bin="$sdk/cmdline-tools/latest/bin"
image="system-images;android-$api;google_apis;x86_64"

yes | "$bin/sdkmanager" --licenses >/dev/null || true
"$bin/sdkmanager" --install "emulator" "platform-tools" "$image" >/dev/null
echo "no" | "$bin/avdmanager" create avd --force -n ocr -k "$image" -d pixel_6 >/dev/null

export PATH="$sdk/emulator:$sdk/platform-tools:$PATH"
nohup emulator -avd ocr -no-window -no-audio -no-boot-anim -no-snapshot \
  -gpu swiftshader_indirect -memory 4096 -camera-back none -camera-front none \
  >"${RUNNER_TEMP:-/tmp}/emulator.log" 2>&1 &

adb wait-for-device
for i in $(seq 1 180); do
  if [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; then
    break
  fi
  sleep 2
done
if [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" != "1" ]; then
  echo "Emulator nicht gebootet:" >&2
  tail -50 "${RUNNER_TEMP:-/tmp}/emulator.log" >&2
  exit 1
fi
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb shell settings put global animator_duration_scale 0
adb shell input keyevent 82 || true
echo "Emulator bereit: $(adb devices | sed -n 2p)"
