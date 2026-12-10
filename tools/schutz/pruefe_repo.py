#!/usr/bin/env python3
"""Schutz für das öffentliche Repo: keine echten Belege.

Schlägt fehl, wenn
  1. Bilder oder PDFs außerhalb von testbons/kuenstlich/ liegen,
  2. Soll- oder OCR-Dateien (truth.json, truth.entwurf.json, ocr.json)
     außerhalb von testbons/kuenstlich/ liegen,
  3. in testbons/kuenstlich/ ein Ordner nicht wie ein künstlicher Fall heißt
     (K###-flach, K###-foto, optional mit -mlkit) oder fremde Dateien enthält,
  4. ein Bild in testbons/kuenstlich/ Kamera-Metadaten (EXIF Make/Model/GPS)
     trägt, also nach echtem Foto aussieht.

Echte Belege gehören nur ins private Repo belegscanner-testbons.

    python3 tools/schutz/pruefe_repo.py            # alle Dateien im Git-Index
    python3 tools/schutz/pruefe_repo.py DATEI...   # nur diese (für Tests)
"""

import os
import re
import subprocess
import sys

ERLAUBT = "testbons/kuenstlich/"
BILD = re.compile(r"\.(jpe?g|png|heic|heif|webp|tiff?|bmp|gif|pdf|dng|raw)$", re.I)
SOLL = re.compile(r"(^|/)(truth(\.[\w-]+)?\.json|ocr\.json)$", re.I)
FALL = re.compile(r"^K\d{3}-(flach|foto)(-mlkit)?$")
FALL_DATEI = re.compile(r"^(ocr\.json|truth\.json|seite-\d+\.(png|jpg))$")
# Dateien, die Bilder sein dürfen, ohne Belege zu sein: App-Symbole,
# Screenshots der Oberfläche und Golden-Bilder der UI-Tests (nur PNG, aus
# erfundenen Daten und künstlichen Testbons gerendert).
AUSNAHMEN = re.compile(
    r"^(android/[^/]+/src/main/res/|app/(android|ios)/.*/res/|docs/bilder/ui/[^/]+\.png$|app/test/goldens/.+\.png$)"
)


def dateien():
    out = subprocess.run(["git", "ls-files", "-z"], capture_output=True, check=True).stdout
    return [p for p in out.decode("utf-8").split("\0") if p]


def exif_verdaechtig(pfad):
    try:
        from PIL import Image
    except ImportError:
        return None
    try:
        with Image.open(pfad) as im:
            exif = im.getexif()
    except Exception:
        return None
    # 271 Make, 272 Model, 34853 GPSInfo
    treffer = [k for k in (271, 272, 34853) if k in exif]
    return treffer or None


def pruefe(pfade, dateisystem=True):
    fehler = []
    for p in pfade:
        if p.startswith(ERLAUBT):
            rest = p[len(ERLAUBT):].split("/")
            if len(rest) == 1:
                if rest[0] not in ("README.md",):
                    fehler.append(f"{p}: in {ERLAUBT} sind nur Fallordner und README.md erlaubt")
                continue
            if len(rest) != 2 or not FALL.match(rest[0]) or not FALL_DATEI.match(rest[1]):
                fehler.append(f"{p}: kein künstlicher Testbon (Ordner K###-flach/-foto, Dateien ocr.json, truth.json, seite-N.png/jpg)")
                continue
            if dateisystem and BILD.search(p) and os.path.exists(p):
                tags = exif_verdaechtig(p)
                if tags:
                    fehler.append(f"{p}: Kamera-Metadaten (EXIF {tags}), sieht nach echtem Foto aus")
            continue
        if BILD.search(p) and not AUSNAHMEN.match(p):
            fehler.append(f"{p}: Bild/PDF außerhalb von {ERLAUBT} (echte Belege nur ins private Repo)")
        elif BILD.search(p) and dateisystem and os.path.exists(p):
            tags = exif_verdaechtig(p)
            if tags:
                fehler.append(f"{p}: Kamera-Metadaten (EXIF {tags}), sieht nach echtem Foto aus")
        if SOLL.search(p) and not p.endswith(".schema.json"):
            fehler.append(f"{p}: Soll-/OCR-Datei außerhalb von {ERLAUBT} (echte Belege nur ins private Repo)")
    return fehler


def main():
    pfade = sys.argv[1:] or dateien()
    fehler = pruefe(pfade, dateisystem=True)
    if fehler:
        print("Schutzprüfung fehlgeschlagen:")
        for f in fehler:
            print("  " + f)
        sys.exit(1)
    print(f"Schutzprüfung bestanden ({len(pfade)} Dateien).")


if __name__ == "__main__":
    main()
