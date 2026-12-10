#!/usr/bin/env python3
"""Künstliche Testbons für einen Lauf mit echtem ML Kit vorbereiten.

    python3 tools/erfassung/kuenstliche_faelle.py ZIEL [--nur K001,K002]

Kopiert aus testbons/kuenstlich/ je Fall die Seitenbilder und truth.json
nach ZIEL/<fall>-mlkit/ (receipt_id angepasst, Gruppe bleibt). Danach liest
tools/erfassung/ocr_im_emulator.sh die Bilder mit ML Kit, und bench misst
die Engines auf echter statt simulierter OCR.
"""

import argparse
import json
import os
import re
import shutil

WURZEL = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
QUELLE = os.path.join(WURZEL, "testbons", "kuenstlich")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ziel")
    ap.add_argument("--nur", default="", help="Gruppen, z. B. K001,K009")
    a = ap.parse_args()
    nur = {g for g in a.nur.split(",") if g}
    os.makedirs(a.ziel, exist_ok=True)
    n = 0
    for fall in sorted(os.listdir(QUELLE)):
        q = os.path.join(QUELLE, fall)
        if not os.path.isdir(q) or (nur and fall.split("-")[0] not in nur):
            continue
        neu = f"{fall}-mlkit"
        z = os.path.join(a.ziel, neu)
        os.makedirs(z, exist_ok=True)
        for name in os.listdir(q):
            if re.match(r"^seite-\d+\.(png|jpg)$", name):
                shutil.copy(os.path.join(q, name), z)
        t = json.load(open(os.path.join(q, "truth.json"), encoding="utf-8"))
        t["receipt_id"] = neu
        t["tags"] = sorted(set(t.get("tags", [])) | {"mlkit"})
        with open(os.path.join(z, "truth.json"), "w", encoding="utf-8") as f:
            f.write(json.dumps(t, ensure_ascii=False, indent=2) + "\n")
        n += 1
    print(f"{n} Fälle nach {a.ziel}")


if __name__ == "__main__":
    main()
