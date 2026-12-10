#!/usr/bin/env python3
"""Schwärzen: persönliche Nummern und Namen in Bild **und** OCR-JSON.

    python3 tools/erfassung/schwaerzen.py FALLORDNER [--auto]
        [--box SEITE:LINKS,OBEN,RECHTS,UNTEN ...] [--wort WORT-ID ...] [--probe]

--auto   erkennt typische Stellen (Konzept 6): Kartennummern (auch maskiert),
         IBAN, lange Ziffernfolgen (Kunden-, Payback-, TA-Nummern), Werte
         neben Schlüsselwörtern wie „Kunden-Nr.“, „Payback“, „TA-Nr.“,
         „Trace“, „Terminal“, „Genehmigung“, und Namen hinter „Es bediente
         Sie“ / „Kassierer“.
--box    zusätzliche Fläche (Pixel, Seite ab 1); alle Wörter darin werden
         mitgeschwärzt.
--wort   zusätzliche Wort-IDs aus ocr.json.
--probe  nichts ändern, nur zeigen, was geschwärzt würde (IDs und Regeln,
         nie den Text, damit nichts in CI-Protokollen landet).

Wirkung: Im Bild werden die Boxen schwarz gefüllt (mit Rand), in ocr.json
wird der Text der Wörter durch `#` gleicher Länge ersetzt und der
Zeilentext neu gebildet. Beträge, Datum und Uhrzeit bleiben stehen.
Protokoll (ohne Text) in `schwaerzung.json`. Mehrfach aufrufen schadet nicht.
"""

import argparse
import json
import os
import re
import sys

BETRAG = re.compile(r"^-?\d{1,5}[.,]\d{2}-?$")
DATUM_ZEIT = re.compile(r"^\d{1,2}[./:]\d{1,2}([./]\d{2,4})?$|^\d{4}-\d{2}-\d{2}")
MASKIERT = re.compile(r"[*#Xx]{4,}\d{2,4}$|^[*#Xx]{4,}$")
IBAN = re.compile(r"^[A-Z]{2}\d{2}[A-Z0-9]{10,30}$")
SCHLUESSEL = re.compile(
    r"kunden|kd\.?-?nr|payback|deutschlandcard|karten?-?nr|kartennummer|\bpan\b|ta-?\s?nr|"
    r"trace|terminal|\btid\b|genehmigung|autoris|\baid\b|iban|\bbic\b|mitglied|vorteils|"
    r"bonus-?nr|beleg-?nr|vu-?nr|referenz|kundenkarte|app-?id",
    re.I,
)
NAME_SCHLUESSEL = re.compile(r"es bediente sie|kassierer|bediener|ihr berater|name", re.I)


def ziffern(t):
    return sum(c.isdigit() for c in t)


def woerter(doc):
    """(seite, zeile, wort) für alle Wörter."""
    for p in doc["pages"]:
        for b in p["blocks"]:
            for ln in b["lines"]:
                for w in ln.get("words", []):
                    yield p, ln, w


def gleiche_hoehe(a, b):
    """Liegen zwei Boxen auf derselben Bonzeile (Mitte von b in der Höhe von a)?"""
    cy = (b["top"] + b["bottom"]) / 2
    pad = (a["bottom"] - a["top"]) * 0.3
    return a["top"] - pad <= cy <= a["bottom"] + pad


def bereits(w):
    return w["text"] and set(w["text"]) == {"#"}


def auto_treffer(doc):
    """Liste (wort-id, regel)."""
    treffer = {}
    alle = list(woerter(doc))
    for p, ln, w in alle:
        t = w["text"].strip()
        if bereits(w) or not t:
            continue
        roh = re.sub(r"[\s-]", "", t)
        if MASKIERT.search(t):
            treffer[w["id"]] = "kartennummer"
        elif IBAN.match(roh):
            treffer[w["id"]] = "iban"
        elif ziffern(roh) >= 10 and not BETRAG.match(t):
            treffer[w["id"]] = "lange_nummer"
    # Werte neben Schlüsselwörtern: gleiche Bonzeile, auch in anderen Blöcken.
    for p, ln, _ in alle:
        if SCHLUESSEL.search(ln["text"]):
            for p2, ln2, w2 in alle:
                if p2 is not p or bereits(w2):
                    continue
                if not gleiche_hoehe(ln["bbox"], w2["bbox"]):
                    continue
                t = w2["text"].strip()
                if ziffern(t) >= 4 and not BETRAG.match(t) and not DATUM_ZEIT.match(t):
                    treffer.setdefault(w2["id"], "schluesselwort")
        if NAME_SCHLUESSEL.search(ln["text"]):
            m = NAME_SCHLUESSEL.search(ln["text"])
            schluessel_woerter = set(m.group(0).lower().split())
            for p2, ln2, w2 in alle:
                if p2 is not p or bereits(w2) or not gleiche_hoehe(ln["bbox"], w2["bbox"]):
                    continue
                t = w2["text"].strip(" :")
                if t.lower() in schluessel_woerter or t.lower() in ("sie", "es", "bediente", ":"):
                    continue
                if t and t[0].isalpha() and w2["bbox"]["left"] >= ln["bbox"]["left"]:
                    treffer.setdefault(w2["id"], "name")
    return treffer


def in_box(w, box):
    b = w["bbox"]
    cx, cy = (b["left"] + b["right"]) / 2, (b["top"] + b["bottom"]) / 2
    return box[0] <= cx <= box[2] and box[1] <= cy <= box[3]


def anwenden(fall, ids, boxen_extra, probe=False):
    pfad = os.path.join(fall, "ocr.json")
    doc = json.load(open(pfad, encoding="utf-8"))
    ziele = {}  # seite → Liste bbox
    protokoll = []
    for p, ln, w in woerter(doc):
        regel = ids.get(w["id"])
        if regel is None:
            for (seite, box) in boxen_extra:
                if seite == p["index"] and in_box(w, box):
                    regel = "box"
        if regel is None:
            continue
        ziele.setdefault(p["index"], []).append(w["bbox"])
        protokoll.append({"seite": p["index"] + 1, "wort": w["id"], "regel": regel, "bbox": w["bbox"]})
        if not probe:
            w["text"] = "#" * len(w["text"])
    for (seite, box) in boxen_extra:
        ziele.setdefault(seite, []).append({"left": box[0], "top": box[1], "right": box[2], "bottom": box[3]})
        protokoll.append({"seite": seite + 1, "regel": "box", "bbox": dict(zip(("left", "top", "right", "bottom"), box))})
    if probe:
        return protokoll
    # Zeilentext neu bilden.
    for p in doc["pages"]:
        for b in p["blocks"]:
            for ln in b["lines"]:
                if ln.get("words"):
                    ln["text"] = " ".join(w["text"] for w in ln["words"])
    with open(pfad, "w", encoding="utf-8") as f:
        f.write(json.dumps(doc, ensure_ascii=False, indent=1) + "\n")
    # Bilder.
    from PIL import Image, ImageDraw

    for p in doc["pages"]:
        if p["index"] not in ziele or not p.get("image"):
            continue
        bild = os.path.join(fall, p["image"])
        if not os.path.exists(bild):
            continue
        im = Image.open(bild)
        im.load()
        d = ImageDraw.Draw(im)
        for bb in ziele[p["index"]]:
            rand = max(3, (bb["bottom"] - bb["top"]) * 0.15)
            d.rectangle([bb["left"] - rand, bb["top"] - rand, bb["right"] + rand, bb["bottom"] + rand], fill=0)
        if bild.lower().endswith((".jpg", ".jpeg")):
            im.save(bild, quality=92)
        else:
            im.save(bild)
    log = os.path.join(fall, "schwaerzung.json")
    alt = json.load(open(log, encoding="utf-8")) if os.path.exists(log) else []
    with open(log, "w", encoding="utf-8") as f:
        f.write(json.dumps(alt + protokoll, ensure_ascii=False, indent=1) + "\n")
    return protokoll


def box_arg(s):
    m = re.match(r"^(\d+):(-?[\d.]+),(-?[\d.]+),(-?[\d.]+),(-?[\d.]+)$", s)
    if not m:
        raise argparse.ArgumentTypeError("Format SEITE:LINKS,OBEN,RECHTS,UNTEN (Seite ab 1)")
    return int(m.group(1)) - 1, tuple(float(m.group(i)) for i in range(2, 6))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("fall")
    ap.add_argument("--auto", action="store_true")
    ap.add_argument("--box", type=box_arg, action="append", default=[])
    ap.add_argument("--wort", action="append", default=[])
    ap.add_argument("--probe", action="store_true")
    a = ap.parse_args()
    if not os.path.exists(os.path.join(a.fall, "ocr.json")):
        sys.exit(f"{a.fall}: keine ocr.json (erst OCR erfassen)")
    doc = json.load(open(os.path.join(a.fall, "ocr.json"), encoding="utf-8"))
    ids = auto_treffer(doc) if a.auto else {}
    for w in a.wort:
        ids[w] = "wort"
    prot = anwenden(a.fall, ids, a.box, probe=a.probe)
    regeln = {}
    for e in prot:
        regeln[e["regel"]] = regeln.get(e["regel"], 0) + 1
    was = ", ".join(f"{k}: {v}" for k, v in sorted(regeln.items())) or "nichts"
    print(f"{os.path.basename(os.path.normpath(a.fall))}: {'würde schwärzen' if a.probe else 'geschwärzt'}: {was}")
    if a.probe:
        for e in prot:
            print(f"  Seite {e['seite']} {e.get('wort', '')} {e['regel']}")


if __name__ == "__main__":
    main()
