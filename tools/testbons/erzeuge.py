#!/usr/bin/env python3
"""Erzeugt die künstlichen Testbons mit bekannter Wahrheit.

Für jeden Bon aus bons.py entstehen zwei Fälle:
  <id>-flach/  wie gedruckt (gerade, sauber)
  <id>-foto/   wie mit dem Handy fotografiert (schräg, gewölbt, Lesefehler)
Je Fall: ocr.json (simulierte ML-Kit-Ausgabe mit Blöcken, Zeilen, Wörtern,
Boxen, Konfidenz), truth.json (Soll), seite-N.png/.jpg (Bild).

Die OCR wird hier simuliert, damit die Messlatte ohne Gerät läuft und ihre
Wahrheit exakt kennt. Mit echtem ML Kit lassen sich dieselben Bilder im
Emulator lesen (siehe docs/ERFASSUNG.md).

    python3 tools/testbons/erzeuge.py               # alles nach testbons/kuenstlich
    python3 tools/testbons/erzeuge.py --ohne-bilder # nur JSON
    python3 tools/testbons/erzeuge.py --pruefen     # JSON neu erzeugen und vergleichen

Gleiche Eingabe ergibt gleiche JSON-Dateien (fester Zufall je Bon).
"""

import argparse
import json
import math
import os
import random
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from bons import MAERKTE, SAETZE, alle_bons  # noqa: E402

CW = 14  # Zeichenbreite in Pixeln
LH = 30  # Zeilenhöhe
RAND_X = 28
RAND_OBEN = 40
HOLDOUT_ANTEIL = 0.2
WURZEL = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ZIEL = os.path.join(WURZEL, "testbons", "kuenstlich")


# ---------------------------------------------------------------------------
# Hilfen


def eur(c, minus_hinten=False):
    s = f"{abs(c) // 100},{abs(c) % 100:02d}"
    if c < 0:
        return s + "-" if minus_hinten else "-" + s
    return s


def fnv1a(s):
    h = 0xCBF29CE484222325
    for b in s.encode("utf-8"):
        h ^= b
        h = (h * 0x100000001B3) & 0xFFFFFFFFFFFFFFFF
    return h


def holdout_gruppen(gruppen, anteil=HOLDOUT_ANTEIL):
    """Wie `bench holdout`: nach FNV-1a sortiert, die ersten round(anteil·n)."""
    g = sorted(set(gruppen))
    n = _rust_round(len(g) * anteil)
    g.sort(key=lambda x: (fnv1a(x), x))
    return sorted(g[:n])


def _rust_round(x):
    # Rust rundet .5 von der Null weg, Python zur geraden Zahl.
    return int(math.floor(x + 0.5))


def zeile(links, rechts, breite):
    """Links Text, rechts bündig Betrag (mit Kennzeichen)."""
    platz = breite - len(rechts) - 2
    links = links[:platz]
    return links.ljust(breite - len(rechts)) + rechts


def mitte(text, breite):
    return text[:breite].center(breite).rstrip()


# ---------------------------------------------------------------------------
# Druckbild


class Druck:
    def __init__(self, breite):
        self.breite = breite
        self.zeilen = []  # dict(text, zone, gross)

    def add(self, text, zone, gross=False):
        self.zeilen.append({"text": text.rstrip(), "zone": zone, "gross": gross})
        return len(self.zeilen) - 1


def drucke(bon):
    name, strasse, ort, stil, breite, codes = MAERKTE[bon["markt"]]
    d = Druck(breite)
    datum, uhr = bon["datum"].split()
    j, m, t = datum.split("-")
    bonnr = 1000 + fnv1a(bon["id"]) % 9000

    # Kopf
    d.add(mitte(name, breite), "kopf", gross=(stil == "A"))
    d.add(mitte(strasse, breite), "kopf")
    d.add(mitte(ort, breite), "kopf")
    d.add(mitte("Tel. 01234/567890", breite), "kopf")
    if stil == "B":
        d.add(f"Datum: {t}.{m}.{j[2:]}  Zeit: {uhr}", "kopf")
    elif stil == "A":
        d.add(zeile(f"{t}.{m}.{j} {uhr}", f"Bon {bonnr}", breite), "kopf")
    else:
        d.add(mitte(f"Filiale 0815  Kasse 2  Bon {bonnr}", breite), "kopf")
    d.add("", "kopf")
    if stil != "C":
        d.add(zeile("", "EUR", breite), "kopf")

    minus_hinten = stil == "B"
    items = []  # Wahrheit: dict(item, zeilen)
    laufend = 0

    def betrag_rechts(c, code):
        return f"{eur(c, minus_hinten)} {code}"

    for p in bon["pos"]:
        art = p["art"]
        if art == "zwischensumme":
            d.add(zeile("Zwischensumme", eur(laufend), breite), "positionen")
            continue
        if art == "artikel":
            n, preis = p["n"], p["preis"]
            betrag = n * preis
            item = {"type": "article", "name": "", "amount_cents": betrag, "tax_code": p["code"]}
            if n > 1:
                item.update({"qty": n, "unit": "stk", "unit_price_cents": preis})
            if n > 1 and stil == "B":
                i0 = d.add(f"{n} x {eur(preis)}", "positionen")
                txt = zeile(p["name"], betrag_rechts(betrag, p["code"]), breite)
                i1 = d.add(txt, "positionen")
                rows = [i0, i1]
            elif n > 1 and stil == "C":
                detail = f" {n} x {eur(preis)}"
                rechts = betrag_rechts(betrag, p["code"])
                links = p["name"][: breite - len(rechts) - len(detail) - 3] + detail
                rows = [d.add(zeile(links, rechts, breite), "positionen")]
            elif n > 1:
                i0 = d.add(zeile(p["name"], betrag_rechts(betrag, p["code"]), breite), "positionen")
                i1 = d.add(f"  {n} Stk x {eur(preis)}", "positionen")
                rows = [i0, i1]
            else:
                rows = [d.add(zeile(p["name"], betrag_rechts(betrag, p["code"]), breite), "positionen")]
        elif art == "gewicht":
            kgm = int(round(p["kg"] * 1000))
            betrag = (kgm * p["preis"] + 500) // 1000
            item = {"type": "article", "name": "", "qty": kgm / 1000, "unit": "kg",
                    "unit_price_cents": p["preis"], "amount_cents": betrag, "tax_code": p["code"]}
            kg_txt = f"{kgm // 1000},{kgm % 1000:03d} kg x {eur(p['preis'])} EUR/kg"
            if stil == "B":
                i0 = d.add(kg_txt, "positionen")
                i1 = d.add(zeile(p["name"], betrag_rechts(betrag, p["code"]), breite), "positionen")
                rows = [i0, i1]
            else:
                i0 = d.add(zeile(p["name"], betrag_rechts(betrag, p["code"]), breite), "positionen")
                i1 = d.add("  " + kg_txt, "positionen")
                rows = [i0, i1]
        else:
            typ = {"rabatt": "discount", "coupon": "coupon", "pfand": "deposit", "leergut": "deposit_return",
                   "storno": "storno", "gebuehr": "fee"}[art]
            betrag = p["betrag"]
            text = p["name"]
            if art == "storno":
                text = f"STORNO {p['name']}"
            einzug = "  " if art in ("rabatt", "pfand") and stil != "C" else ""
            item = {"type": typ, "name": "", "amount_cents": betrag, "tax_code": p["code"]}
            rows = [d.add(zeile(einzug + text, betrag_rechts(betrag, p["code"]), breite), "positionen")]
        laufend += betrag
        # Name wie gedruckt: Text der Zeile mit dem Betrag, ohne Betrag.
        haupt = [r for r in rows if d.zeilen[r]["text"].rstrip().endswith(p.get("code", ""))][-1]
        gedruckt = d.zeilen[haupt]["text"]
        rechts = betrag_rechts(item["amount_cents"], item["tax_code"])
        name_txt = gedruckt[: len(gedruckt) - len(rechts)].strip()
        if art == "artikel" and p["n"] > 1 and stil == "C":
            name_txt = name_txt[: name_txt.rfind(f" {p['n']} x ")].strip()
        item["name"] = name_txt
        items.append({"item": item, "zeilen": rows})

    gesamt = sum(i["item"]["amount_cents"] for i in items)
    d.add("-" * breite, "summe")
    d.add(zeile("SUMME EUR" if stil != "C" else "SUMME", eur(gesamt), breite), "summe", gross=(stil != "B"))
    if bon.get("anzahl"):
        stueck = sum(i["item"].get("qty", 1) if i["item"]["type"] == "article" and i["item"].get("unit") != "kg" else (1 if i["item"]["type"] == "article" else 0) for i in items)
        d.add(f"Anzahl Artikel: {int(stueck)}", "summe")

    # Zahlung
    art, gegeben = bon["zahlung"]
    payment = {}
    if art == "bar":
        if gegeben is None or gegeben < gesamt:
            gegeben = ((gesamt + 999) // 1000) * 1000
        d.add(zeile("Gegeben BAR", eur(gegeben), breite), "zahlung")
        d.add(zeile("Rückgeld", eur(gegeben - gesamt), breite), "zahlung")
        payment = {"method": "bar", "given_cents": gegeben, "change_cents": gegeben - gesamt}
    else:
        d.add(zeile("Kartenzahlung girocard", eur(gesamt), breite), "zahlung")
        payment = {"method": "karte", "card_cents": gesamt}
    d.add("", "zahlung")

    # MwSt-Tabelle
    tax = []
    d.add(zeile("MwSt     Netto", "MwSt   Brutto", breite), "mwst")
    for code in codes:
        brutto = sum(i["item"]["amount_cents"] for i in items if i["item"]["tax_code"] == code)
        if brutto == 0:
            continue  # Kassen drucken leere Steuersätze nicht
        satz = SAETZE[code]
        netto = int(round(brutto * 1000 / (1000 + satz)))
        steuer = brutto - netto
        tax.append({"code": code, "rate_permille": satz, "net_cents": netto, "tax_cents": steuer, "gross_cents": brutto})
        sz = f"{satz // 10},{satz % 10}0%"
        d.add(zeile(f"{code} {sz:>6} {eur(netto):>8}", f"{eur(steuer):>6} {eur(brutto):>8}", breite), "mwst")
    d.add("", "mwst")

    # Fuß: Kartenbeleg (wiederholt den Betrag!), TSE, Dank
    if art == "karte":
        d.add(mitte("Kartenzahlung", breite), "fuss")
        d.add(zeile("Terminal-ID", "56781234", breite), "fuss")
        d.add(zeile("Karte", "############4711", breite), "fuss")
        d.add(zeile("Betrag EUR", eur(gesamt), breite), "fuss")
        d.add(zeile("Genehmigungs-Nr.", "123456", breite), "fuss")
        d.add("", "fuss")
    if stil == "C":
        d.add(zeile(f"{t}.{m}.{j}", uhr, breite), "fuss")
    d.add(f"TSE-Start: {j}-{m}-{t}T{uhr}:03", "fuss")
    d.add(f"TSE-Ende:  {j}-{m}-{t}T{uhr}:41", "fuss")
    d.add("TSE-Seriennr.: 3a9f0c7d21be44", "fuss")
    d.add(mitte("Vielen Dank für Ihren Einkauf!", breite), "fuss")

    truth = {
        "store": {"name": name},
        "date": f"{j}-{m}-{t}",
        "time": uhr,
        "currency": "EUR",
        "total_cents": gesamt,
        "tax": tax,
        "payment": payment,
    }
    if bon.get("anzahl"):
        truth["printed_item_count"] = int(stueck)
    return d, items, truth


# ---------------------------------------------------------------------------
# Geometrie und simulierte OCR


def seiten_aufteilen(d, bon):
    """Lange Bons auf zwei Fotos, mit 3 Zeilen Überlappung."""
    n = len(d.zeilen)
    if bon.get("seiten", 1) == 1:
        return [list(range(n))]
    pos = [i for i, z in enumerate(d.zeilen) if z["zone"] == "positionen"]
    schnitt = pos[len(pos) // 2]
    return [list(range(0, schnitt + 3)), list(range(schnitt, n))]


def layout_seite(d, idx):
    """y-Position je Druckzeile auf einer Seite (flach)."""
    y = RAND_OBEN
    out = {}
    for i in idx:
        h = LH * (2 if d.zeilen[i]["gross"] else 1)
        out[i] = (y, h)
        y += h
    breite_px = 2 * RAND_X + d.breite * CW
    return out, breite_px, y + RAND_OBEN


def segmente(text, breite):
    """Teilt eine Druckzeile an Lücken ≥ 3 Leerzeichen (wie ML Kit Spalten)."""
    out = []
    i = 0
    n = len(text)
    while i < n:
        while i < n and text[i] == " ":
            i += 1
        if i >= n:
            break
        j = i
        while j < n and not (text[j:j + 3] == "   "):
            j += 1
        seg = text[i:j].rstrip()
        out.append((i, seg))
        i = j
    return out


class Transform:
    """Flach → Foto: Drehung, Wölbung, Maßstab, Versatz."""

    def __init__(self, rnd, w, h, foto):
        self.foto = foto
        self.w, self.h = w, h
        if not foto:
            self.a, self.k, self.s, self.tx, self.ty = 0.0, 0.0, 1.0, 0.0, 0.0
            self.out_w, self.out_h = w, h
            return
        self.a = math.radians(rnd.uniform(-2.5, 2.5))
        self.k = rnd.uniform(-14, 14)  # Wölbung in Pixeln an den Rändern
        self.s = rnd.uniform(0.92, 1.05)
        self.tx = rnd.uniform(30, 70)
        self.ty = rnd.uniform(30, 70)
        ecken = [self.fwd(x, y) for x, y in [(0, 0), (w, 0), (0, h), (w, h)]]
        min_x = min(e[0] for e in ecken)
        min_y = min(e[1] for e in ecken)
        self.tx -= min(0, min_x)
        self.ty -= min(0, min_y)
        ecken = [self.fwd(x, y) for x, y in [(0, 0), (w, 0), (0, h), (w, h)]]
        self.out_w = int(max(e[0] for e in ecken) + 40)
        self.out_h = int(max(e[1] for e in ecken) + 60)

    def fwd(self, x, y):
        if not self.foto:
            return x, y
        u = (x - self.w / 2) / (self.w / 2)
        y2 = y + self.k * u * u
        c, s = math.cos(self.a), math.sin(self.a)
        return (self.s * (c * x - s * y2) + self.tx, self.s * (s * x + c * y2) + self.ty)

    def box(self, l, t, r, b):
        pts = [self.fwd(x, y) for x, y in [(l, t), (r, t), (r, b), (l, b)]]
        return pts


def r1(v):
    return round(v, 1)


def bbox_von(pts):
    return {"left": r1(min(p[0] for p in pts)), "top": r1(min(p[1] for p in pts)),
            "right": r1(max(p[0] for p in pts)), "bottom": r1(max(p[1] for p in pts))}


def stoere_wort(w, rnd, foto):
    """OCR-Lesefehler im Foto: (neuer Text, Konfidenz, zusätzliche Aufteilung)."""
    conf = rnd.uniform(0.9, 0.99)
    if not foto:
        return [w], conf
    ist_betrag = any(ch.isdigit() for ch in w) and ("," in w)
    if ist_betrag:
        if rnd.random() < 0.10 and "," in w and len(w.split(",")[-1]) >= 2:
            a, b = w.split(",", 1)
            return [a + ",", b], conf - 0.15
        if rnd.random() < 0.04 and "0" in w:
            i = w.index("0")
            return [w[:i] + "O" + w[i + 1:]], conf - 0.2
        if rnd.random() < 0.015:
            for x, y in (("8", "6"), ("6", "8"), ("3", "8")):
                if x in w:
                    i = w.rindex(x)
                    return [w[:i] + y + w[i + 1:]], conf - 0.3
    elif w.isalpha() and rnd.random() < 0.03:
        for x, y in (("E", "F"), ("I", "l"), ("O", "0"), ("U", "V")):
            if x in w:
                return [w.replace(x, y, 1)], conf - 0.25
    return [w], conf


def ocr_seite(d, idx, seiten_nr, rnd, foto, receipt_id):
    ys, w, h = layout_seite(d, idx)
    tr = Transform(rnd, w, h, foto)
    # ML-Kit-Zeilen: (druckzeile, start_spalte, text, seite links/rechts)
    segs = []
    for i in idx:
        z = d.zeilen[i]
        for start, txt in segmente(z["text"], d.breite):
            seite = "r" if start >= d.breite * 0.5 else "l"
            segs.append((i, start, txt, seite))
    # Blöcke: aufeinanderfolgende Druckzeilen gleicher Zone und Seite.
    bloecke = []
    offen = {}
    letzte_zeile = {}
    for (i, start, txt, seite) in segs:
        key = (d.zeilen[i]["zone"], seite)
        pos_i = idx.index(i)
        if key in offen and letzte_zeile.get(key) == pos_i - 1:
            offen[key]["segs"].append((i, start, txt))
        else:
            b = {"segs": [(i, start, txt)], "erste": pos_i, "seite": seite}
            bloecke.append(b)
            offen[key] = b
        letzte_zeile[key] = pos_i
    bloecke.sort(key=lambda b: (b["erste"], b["seite"]))

    zeilen_boxen = {}  # druckzeile → Liste Eckpunkte (für Wahrheit und Zonen)
    out_blocks = []
    for bi, b in enumerate(bloecke):
        lines = []
        for li, (i, start, txt) in enumerate(b["segs"]):
            y, hz = ys[i]
            gross = d.zeilen[i]["gross"]
            top, bottom = (y + 4, y + hz - 4) if gross else (y + 5, y + hz - 5)
            words = []
            col = start
            text_teile = []
            wi = 0
            for wort in txt.split(" "):
                if wort == "":
                    col += 1
                    continue
                teile, conf = stoere_wort(wort, rnd, foto)
                anteil = 0
                for t in teile:
                    lenk = len(t.rstrip(",")) + (1 if t.endswith(",") else 0)
                    x0 = RAND_X + (col + anteil) * CW
                    x1 = x0 + lenk * CW
                    pts = tr.box(x0, top, x1, bottom)
                    words.append({"id": f"p{seiten_nr}b{bi}l{li}w{wi}", "text": t, "bbox": bbox_von(pts),
                                  "confidence": round(max(0.3, conf), 3)})
                    text_teile.append(t)
                    anteil += lenk
                    wi += 1
                col += len(wort) + 1
            x0 = RAND_X + start * CW
            x1 = RAND_X + (start + len(txt)) * CW
            pts = tr.box(x0, top, x1, bottom)
            zeilen_boxen.setdefault(i, []).extend(pts)
            winkel = round(math.degrees(tr.a), 2)
            lines.append({
                "id": f"p{seiten_nr}b{bi}l{li}",
                "text": " ".join(text_teile),
                "bbox": bbox_von(pts),
                "corners": [{"x": r1(px), "y": r1(py)} for px, py in pts],
                "confidence": round(sum(wd["confidence"] for wd in words) / max(1, len(words)), 3),
                "angle": winkel,
                "words": words,
            })
        alle = [c for ln in lines for c in ln["corners"]]
        out_blocks.append({"id": f"p{seiten_nr}b{bi}", "bbox": bbox_von([(c["x"], c["y"]) for c in alle]),
                           "lines": lines})
    endung = "jpg" if foto else "png"
    page = {"index": seiten_nr, "width": tr.out_w, "height": tr.out_h, "image": f"seite-{seiten_nr + 1}.{endung}",
            "blocks": out_blocks}
    return page, zeilen_boxen, tr, ys, w, h


# ---------------------------------------------------------------------------
# Bilder


def bild_seite(d, idx, tr, ys, w, h, foto, rnd, pfad):
    from PIL import Image, ImageDraw, ImageFilter, ImageFont

    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 23)
    img = Image.new("L", (w, h), 250)
    dr = ImageDraw.Draw(img)
    for i in idx:
        z = d.zeilen[i]
        y, hz = ys[i]
        if not z["text"]:
            continue
        if z["gross"]:
            tmp = Image.new("L", (w, LH), 250)
            ImageDraw.Draw(tmp).text((RAND_X, 2), z["text"], fill=25, font=font)
            tmp = tmp.resize((w, 2 * LH))
            img.paste(tmp, (0, y), mask=Image.eval(tmp, lambda v: 255 if v < 200 else 0))
        else:
            dr.text((RAND_X, y + 2), z["text"], fill=25, font=font)
    if not foto:
        img.save(pfad, optimize=True)
        return
    import numpy as np

    saat = fnv1a(os.path.join(os.path.basename(os.path.dirname(pfad)), os.path.basename(pfad)))
    src = np.asarray(img, dtype=np.float32)
    oh, ow = tr.out_h, tr.out_w
    vv, uu = np.mgrid[0:oh, 0:ow].astype(np.float32)
    # Umkehrung: Versatz, Maßstab, Drehung zurück, dann Wölbung abziehen.
    c, s = math.cos(-tr.a), math.sin(-tr.a)
    px = (uu - tr.tx) / tr.s
    py = (vv - tr.ty) / tr.s
    x = c * px - s * py
    y2 = s * px + c * py
    u = (x - w / 2) / (w / 2)
    y = y2 - tr.k * u * u
    xi = np.round(x).astype(np.int32)
    yi = np.round(y).astype(np.int32)
    inside = (xi >= 0) & (xi < w) & (yi >= 0) & (yi < h)
    hintergrund = 95 + 40 * (vv / oh) + 20 * (uu / ow)
    out = np.where(inside, src[np.clip(yi, 0, h - 1), np.clip(xi, 0, w - 1)], hintergrund)
    # Licht und Schatten
    licht = 1.0 - 0.18 * ((uu / ow) - random.Random(saat).uniform(0.2, 0.8)) ** 2 - 0.12 * (vv / oh)
    out = out * licht
    rng = np.random.default_rng(saat % (2 ** 32))
    out = out + rng.normal(0, 4, out.shape)
    out = np.clip(out, 0, 255).astype(np.uint8)
    im = Image.fromarray(out, "L").filter(ImageFilter.GaussianBlur(0.7))
    im.save(pfad, quality=72, optimize=True)


# ---------------------------------------------------------------------------
# Fälle schreiben


def schreibe_json(pfad, obj):
    with open(pfad, "w", encoding="utf-8") as f:
        f.write(json.dumps(obj, ensure_ascii=False, indent=2) + "\n")


TAGS = {
    "duplikate": lambda b, items: _hat_duplikate(items),
    "menge": lambda b, items: any(i["item"].get("unit") == "stk" for i in items),
    "gewicht": lambda b, items: any(i["item"].get("unit") == "kg" for i in items),
    "rabatt": lambda b, items: any(i["item"]["type"] in ("discount", "coupon") for i in items),
    "pfand": lambda b, items: any(i["item"]["type"] in ("deposit", "deposit_return") for i in items),
    "storno": lambda b, items: any(i["item"]["type"] == "storno" for i in items),
    "mehrseitig": lambda b, items: b.get("seiten", 1) > 1,
}


def _hat_duplikate(items):
    keys = [(i["item"]["type"], i["item"]["amount_cents"], i["item"]["name"]) for i in items]
    return len(keys) != len(set(keys))


def erzeuge_fall(bon, foto, ziel, bilder, holdout):
    fall = f"{bon['id']}-{'foto' if foto else 'flach'}"
    ordner = os.path.join(ziel, fall)
    os.makedirs(ordner, exist_ok=True)
    rnd = random.Random(f"{bon['id']}-{foto}")
    d, items, truth = drucke(bon)
    pages = []
    zeilen_ort = {}  # druckzeile → (seite, punkte) beim ersten Auftreten
    zonen = {}
    for sn, idx in enumerate(seiten_aufteilen(d, bon)):
        page, boxen, tr, ys, w, h = ocr_seite(d, idx, sn, rnd, foto, fall)
        pages.append(page)
        for i, pts in boxen.items():
            zeilen_ort.setdefault(i, (sn, pts))
        # Zonenbänder (über alle Druckzeilen der Zone, auch leere)
        for i in idx:
            y, hz = ys[i]
            pts = tr.box(RAND_X, y, RAND_X + d.breite * CW, y + hz)
            key = (d.zeilen[i]["zone"], sn)
            ys_ = [p[1] for p in pts]
            lo, hi = zonen.get(key, (1e9, -1e9))
            zonen[key] = (min(lo, min(ys_)), max(hi, max(ys_)))
        if bilder:
            bild_seite(d, idx, tr, ys, w, h, foto, rnd, os.path.join(ordner, page["image"]))
    ocr = {
        "schema_version": 1,
        "receipt_id": fall,
        "source": {"engine": "simuliert", "engine_version": "testbons-1", "device": "generator"},
        "pages": pages,
    }
    t_items = []
    for it in items:
        item = dict(it["item"])
        orte = [zeilen_ort[z] for z in it["zeilen"] if z in zeilen_ort]
        if orte:
            seite = orte[0][0]
            pts = [p for s, ps in orte if s == seite for p in ps]
            item["source"] = {"page": seite, "bbox": bbox_von(pts)}
        t_items.append(item)
    # Bänder nach oben/unten an die Nachbarzone anschließen, sortiert.
    bands = []
    for (zone, sn), (lo, hi) in sorted(zonen.items(), key=lambda kv: (kv[0][1], kv[1][0])):
        bands.append({"zone": zone, "page": sn, "top": r1(lo), "bottom": r1(hi)})
    tags = sorted(k for k, f in TAGS.items() if f(bon, items)) + (["foto"] if foto else ["flach"])
    t = {
        "schema_version": 1,
        "receipt_id": fall,
        "group": bon["id"],
        "holdout": holdout,
        "tags": tags,
        **truth,
        "items": t_items,
        "zones": bands,
        "note": bon.get("notiz", ""),
    }
    schreibe_json(os.path.join(ordner, "ocr.json"), ocr)
    schreibe_json(os.path.join(ordner, "truth.json"), t)


def erzeuge_alle(ziel, bilder):
    bons = alle_bons()
    hold = set(holdout_gruppen([b["id"] for b in bons]))
    if os.path.isdir(ziel):
        for name in os.listdir(ziel):
            p = os.path.join(ziel, name)
            if os.path.isdir(p) and name[:1] == "K":
                if bilder:
                    shutil.rmtree(p)
                else:
                    for f in ("ocr.json", "truth.json"):
                        if os.path.exists(os.path.join(p, f)):
                            os.remove(os.path.join(p, f))
    for b in bons:
        for foto in (False, True):
            erzeuge_fall(b, foto, ziel, bilder, b["id"] in hold)
    return bons, hold


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--ziel", default=ZIEL)
    ap.add_argument("--ohne-bilder", action="store_true")
    ap.add_argument("--pruefen", action="store_true", help="JSON neu erzeugen und mit --ziel vergleichen")
    a = ap.parse_args()
    if a.pruefen:
        with tempfile.TemporaryDirectory() as tmp:
            erzeuge_alle(tmp, bilder=False)
            abw = []
            for fall in sorted(os.listdir(tmp)):
                for f in ("ocr.json", "truth.json"):
                    neu = open(os.path.join(tmp, fall, f), encoding="utf-8").read()
                    alt_p = os.path.join(a.ziel, fall, f)
                    alt = open(alt_p, encoding="utf-8").read() if os.path.exists(alt_p) else None
                    if neu != alt:
                        abw.append(f"{fall}/{f}")
            vorhanden = {n for n in os.listdir(a.ziel) if os.path.isdir(os.path.join(a.ziel, n))}
            extra = sorted(vorhanden - set(os.listdir(tmp)))
            if abw or extra:
                print("Testbons weichen vom Generator ab:", *abw, *(f"{e} (überzählig)" for e in extra), sep="\n  ")
                print("Neu erzeugen: python3 tools/testbons/erzeuge.py")
                sys.exit(1)
            print(f"Testbons stimmen mit dem Generator überein ({len(os.listdir(tmp))} Fälle).")
            return
    bons, hold = erzeuge_alle(a.ziel, bilder=not a.ohne_bilder)
    print(f"{len(bons)} Bons, {2 * len(bons)} Fälle nach {os.path.relpath(a.ziel, WURZEL)}; Holdout: {', '.join(sorted(hold))}")


if __name__ == "__main__":
    main()
