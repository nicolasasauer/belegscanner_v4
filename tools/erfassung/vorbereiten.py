#!/usr/bin/env python3
"""Fotos aus dem Eingang zu Fällen machen.

    python3 tools/erfassung/vorbereiten.py --eingang eingang --faelle faelle [--entfernen]

Eingang:
  - eine Datei je Bon (`IMG_2041.jpg`), oder
  - mehrere Seiten mit gleichem Namen und Nummer am Ende
    (`edeka-1.jpg`, `edeka-2.jpg`), oder
  - ein Unterordner je Bon (Seiten nach Namen sortiert).
Formate: JPEG, PNG, HEIC/HEIF (mit pillow-heif).

Je Bon entsteht `faelle/R###/seite-N.jpg` mit der nächsten freien Nummer:
Drehung aus den EXIF-Daten angewandt, **alle Metadaten entfernt** (auch
GPS), lange Seite höchstens 4000 px. Mit --entfernen werden die
Eingangsdateien danach gelöscht.
"""

import argparse
import os
import re
import sys

BILD = re.compile(r"\.(jpe?g|png|heic|heif)$", re.I)
SEITE_NR = re.compile(r"^(.*?)[-_ ](\d{1,2})$")
FALL = re.compile(r"^R(\d{3,})$")
MAX_SEITE = 4000


def oeffnen(pfad):
    from PIL import Image, ImageOps

    if pfad.lower().endswith((".heic", ".heif")):
        try:
            import pillow_heif

            pillow_heif.register_heif_opener()
        except ImportError:
            sys.exit(f"{pfad}: HEIC braucht pillow-heif (pip install pillow-heif)")
    im = Image.open(pfad)
    im = ImageOps.exif_transpose(im)
    im = im.convert("RGB")
    if max(im.size) > MAX_SEITE:
        f = MAX_SEITE / max(im.size)
        im = im.resize((round(im.width * f), round(im.height * f)), Image.LANCZOS)
    # Neues Bild ohne Metadaten (EXIF, GPS, ICC bleiben zurück).
    sauber = Image.new("RGB", im.size)
    sauber.paste(im)
    return sauber


def bons_im_eingang(eingang):
    """Liste von (Name, [Seitenpfade])."""
    bons = []
    einzel = {}
    for name in sorted(os.listdir(eingang)):
        p = os.path.join(eingang, name)
        if os.path.isdir(p):
            seiten = sorted(os.path.join(p, n) for n in os.listdir(p) if BILD.search(n))
            if seiten:
                bons.append((name, seiten))
        elif BILD.search(name):
            stamm = BILD.sub("", name)
            m = SEITE_NR.match(stamm)
            if m:
                einzel.setdefault(m.group(1), []).append((int(m.group(2)), p))
            else:
                einzel.setdefault(stamm, []).append((1, p))
    for stamm, seiten in einzel.items():
        bons.append((stamm, [p for _, p in sorted(seiten)]))
    bons.sort(key=lambda b: b[0])
    return bons


def naechste_nummer(faelle):
    nummern = [int(m.group(1)) for n in os.listdir(faelle) if (m := FALL.match(n))] if os.path.isdir(faelle) else []
    return max(nummern, default=0) + 1


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--eingang", required=True)
    ap.add_argument("--faelle", required=True)
    ap.add_argument("--entfernen", action="store_true", help="Eingangsdateien nach Erfolg löschen")
    a = ap.parse_args()
    os.makedirs(a.faelle, exist_ok=True)
    nr = naechste_nummer(a.faelle)
    bons = bons_im_eingang(a.eingang)
    for _, seiten in bons:
        fall = f"R{nr:03d}"
        ziel = os.path.join(a.faelle, fall)
        os.makedirs(ziel)
        for i, s in enumerate(seiten, 1):
            oeffnen(s).save(os.path.join(ziel, f"seite-{i}.jpg"), quality=92)
        print(f"{fall}: {len(seiten)} Seite(n)")
        nr += 1
        if a.entfernen:
            for s in seiten:
                os.remove(s)
    if a.entfernen:
        for name in os.listdir(a.eingang):
            p = os.path.join(a.eingang, name)
            if os.path.isdir(p) and not os.listdir(p):
                os.rmdir(p)
    print(f"{len(bons)} Bon(s) vorbereitet.")


if __name__ == "__main__":
    main()
