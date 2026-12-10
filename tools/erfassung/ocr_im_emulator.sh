#!/usr/bin/env bash
# Liest Bonbilder mit echtem ML Kit im Emulator (oder auf einem Handy) und
# legt je Fall eine ocr.json in den Fallordner.
#
#   bash tools/erfassung/ocr_im_emulator.sh ORDNER [--alle] [-s GERÄT]
#
# ORDNER enthält Fallordner mit seite-1.jpg, seite-2.jpg, … Ohne --alle
# werden nur Fälle ohne ocr.json gelesen. Baut die Erfassungs-App
# (android/ocr-erfassung), startet tools/erfassung/ocr_server.py, leitet den
# Port per adb reverse aufs Gerät und führt den Instrumentierungstest aus.
#
# Warum adb reverse statt 10.0.2.2: Über 10.0.2.2 schneidet der Emulator das
# Ende größerer Dateien ab (gemessen im Auto Tracker).
set -euo pipefail

wurzel="$(cd "$(dirname "$0")/../.." && pwd)"
ordner=""
alle=""
geraet=""
while [ $# -gt 0 ]; do
  case "$1" in
    --alle) alle="--alle" ;;
    -s) geraet="$2"; shift ;;
    *) ordner="$1" ;;
  esac
  shift
done
if [ -z "$ordner" ] || [ ! -d "$ordner" ]; then
  echo "Aufruf: $0 ORDNER [--alle] [-s GERÄT]" >&2
  exit 2
fi
port="${OCR_PORT:-8765}"
# adb aus dem PATH, sonst aus dem Android-SDK (auf GitHub-Runnern nicht im PATH).
adb_bin="adb"
if ! command -v adb >/dev/null 2>&1; then
  sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
  adb_bin="$sdk/platform-tools/adb"
fi
adb=("$adb_bin")
if [ -n "$geraet" ]; then adb=("$adb_bin" -s "$geraet"); fi

server=""
aufraeumen() {
  "${adb[@]}" reverse --remove "tcp:$port" >/dev/null 2>&1 || true
  if [ -n "$server" ]; then kill "$server" 2>/dev/null || true; fi
}
trap aufraeumen EXIT

python3 "$wurzel/tools/erfassung/ocr_server.py" "$ordner" --port "$port" $alle &
server=$!
sleep 1
"${adb[@]}" reverse "tcp:$port" "tcp:$port" >/dev/null

(cd "$wurzel/android/ocr-erfassung" && ./gradlew --no-daemon -q assembleDebug assembleDebugAndroidTest)
apk="$wurzel/android/ocr-erfassung/app/build/outputs/apk"
"${adb[@]}" install -r -t "$apk/debug/app-debug.apk" >/dev/null
"${adb[@]}" install -r -t "$apk/androidTest/debug/app-debug-androidTest.apk" >/dev/null

name="$("${adb[@]}" shell getprop ro.product.model | tr -d '\r')"
api="$("${adb[@]}" shell getprop ro.build.version.sdk | tr -d '\r')"
abi="$("${adb[@]}" shell getprop ro.product.cpu.abi | tr -d '\r')"
log="$(mktemp)"
"${adb[@]}" shell am instrument -w -r \
  -e server "http://127.0.0.1:$port" \
  -e geraet "'$name API $api $abi'" \
  -e class de.belegscanner.ocrerfassung.OcrAufzeichnung \
  de.belegscanner.ocrerfassung.test/androidx.test.runner.AndroidJUnitRunner | tee "$log" | grep -E 'OCR-ERFASSUNG|FAILURES|OK \(|Error|Exception' || true

if grep -q "FAILURES!!!" "$log" || ! grep -q "OK (1 test)" "$log"; then
  echo "OCR-Erfassung fehlgeschlagen:" >&2
  tail -60 "$log" >&2
  exit 1
fi
echo "OCR-Erfassung fertig."
