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

echo "SDK-Pakete installieren …"
yes 2>/dev/null | "$bin/sdkmanager" --licenses >/dev/null || true
"$bin/sdkmanager" --install "emulator" "platform-tools" "$image" >/dev/null
# avdmanager und emulator müssen denselben AVD-Ordner nutzen; sonst findet
# der Emulator das AVD nicht („Unknown AVD name“).
export ANDROID_USER_HOME="${ANDROID_USER_HOME:-$HOME/.android}"
export ANDROID_AVD_HOME="$ANDROID_USER_HOME/avd"
mkdir -p "$ANDROID_AVD_HOME"
echo "AVD anlegen in $ANDROID_AVD_HOME …"
echo "no" | "$bin/avdmanager" create avd --force -n ocr -k "$image" -d pixel_6 \
  -p "$ANDROID_AVD_HOME/ocr.avd" >/dev/null
if [ ! -f "$ANDROID_AVD_HOME/ocr.ini" ]; then
  echo "ocr.ini fehlt in $ANDROID_AVD_HOME; gefunden:" >&2
  find "$HOME" -name 'ocr.ini' 2>/dev/null >&2 || true
  exit 1
fi

export PATH="$sdk/emulator:$sdk/platform-tools:$PATH"
log="${RUNNER_TEMP:-/tmp}/emulator.log"
echo "Emulator: $(emulator -version 2>/dev/null | head -1)"
emulator -list-avds
ls -l /dev/kvm || true
adb start-server >/dev/null
nohup emulator -avd ocr -no-window -no-audio -no-boot-anim -no-snapshot \
  -gpu swiftshader_indirect -memory 4096 -camera-back none -camera-front none \
  -accel on >"$log" 2>&1 &
pid=$!

abbruch() {
  echo "Emulator nicht bereit: $1" >&2
  tail -80 "$log" >&2 || true
  adb devices >&2 || true
  kill "$pid" 2>/dev/null || true
  exit 1
}

# Höchstens 10 Minuten bis zum fertigen Start; nie ohne Zeitlimit warten.
bereit=""
for i in $(seq 1 120); do
  kill -0 "$pid" 2>/dev/null || abbruch "Prozess beendet"
  if [ "$(timeout 10 adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; then
    bereit=1
    break
  fi
  if [ $((i % 12)) -eq 0 ]; then
    echo "… warte seit $((i * 5)) s: $(adb devices | sed -n 2p)"
  fi
  sleep 5
done
[ -n "$bereit" ] || abbruch "Zeitlimit"
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
adb shell settings put global animator_duration_scale 0
adb shell input keyevent 82 || true
echo "Emulator bereit: $(adb devices | sed -n 2p)"
