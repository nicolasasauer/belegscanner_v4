#!/usr/bin/env bash
# Formatiert nur handgeschriebenen Dart-Code. Erzeugte Dateien (Drift, l10n,
# flutter_rust_bridge, Schema-Helfer) bleiben so, wie der Generator sie
# schreibt; sonst meldet die CI-Prüfung „erzeugter Code ist aktuell“ Abweichungen.
#   tool/format.sh                                        # formatieren
#   tool/format.sh --output=none --set-exit-if-changed    # nur prüfen (CI)
set -euo pipefail
cd "$(dirname "$0")/.."
find lib test -name '*.dart' \
  ! -name '*.g.dart' \
  ! -path 'lib/l10n/generiert/*' \
  ! -path 'lib/kern/rust/*' \
  ! -path 'test/drift/belege/generated/*' \
  -print0 | xargs -0 dart format "$@"
