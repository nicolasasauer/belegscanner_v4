#!/usr/bin/env python3
"""KI-Set vorbereiten: aus ki-generiert/erwartet.json und den Bildern in
ki-generiert/ einen Fallordner je Aufnahme bauen (für die OCR im Emulator).

    python3 tools/ki_set/faelle.py --manifest ki-generiert/erwartet.json \\
        --bilder ki-generiert --ziel ki-faelle

Jede Aufnahme wird ein Ordner <id>/ mit seite-1.jpg, seite-2.jpg, … in der
Reihenfolge von „dateien“ (lange Bons in Teilen sind eine Aufnahme mit
mehreren Seiten). Die Bilder werden nur kopiert, nie verändert. Läuft nur im
privaten Repo; KI-Bilder gehören nicht in belegscanner_v4.
"""

import argparse
import json
import os
import re
import shutil
import sys

ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]*$")


def pruefe(manifest):
    fehler = []
    if manifest.get("schema_version") != 1 or manifest.get("set") != "ki-generiert":
        fehler.append("schema_version 1 und set „ki-generiert“ erwartet")
    ids, dateien = set(), set()
    for a in manifest.get("aufnahmen", []):
        i = a.get("id", "")
        if not ID.match(i):
            fehler.append(f"ungültige id: {i!r}")
        if i in ids:
            fehler.append(f"id doppelt: {i}")
        ids.add(i)
        if a.get("erwartet") not in ("ok", "widerspruch", "zwei_bons"):
            fehler.append(f"{i}: erwartet muss ok, widerspruch oder zwei_bons sein")
        if not a.get("dateien"):
            fehler.append(f"{i}: keine dateien")
        for d in a.get("dateien", []):
            if "/" in d or d in dateien:
                fehler.append(f"{i}: Datei {d} ungültig oder doppelt")
            dateien.add(d)
    return fehler


def baue(manifest, bilder, ziel):
    os.makedirs(ziel, exist_ok=True)
    for a in manifest["aufnahmen"]:
        ordner = os.path.join(ziel, a["id"])
        os.makedirs(ordner, exist_ok=True)
        for n, d in enumerate(a["dateien"], 1):
            quelle = os.path.join(bilder, d)
            if not os.path.exists(quelle):
                raise FileNotFoundError(f"{a['id']}: {quelle} fehlt")
            endung = os.path.splitext(d)[1].lower().replace(".jpeg", ".jpg")
            shutil.copyfile(quelle, os.path.join(ordner, f"seite-{n}{endung}"))
    return len(manifest["aufnahmen"])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--bilder", required=True)
    ap.add_argument("--ziel", required=True)
    args = ap.parse_args()
    manifest = json.load(open(args.manifest, encoding="utf-8"))
    fehler = pruefe(manifest)
    if fehler:
        print("Manifest ungültig:\n  " + "\n  ".join(fehler), file=sys.stderr)
        return 1
    print(f"{baue(manifest, args.bilder, args.ziel)} Aufnahmen nach {args.ziel}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
