"""Künstliche Testbons: Inhalt und Aufbau.

Alle Namen, Anschriften und Nummern sind erfunden. Keine echten Ketten,
keine Logos. Beträge in Cent; Summen und MwSt rechnet der Generator aus.

Bausteine einer Positionsliste:
    A(name, preis, code="A", n=1)   Artikel, n > 1 mit Mengenzeile
    G(name, kg, preis_je_kg, code)  Gewichtsware mit Gewichtszeile
    R(text, betrag, code)           Rabatt/Preisvorteil (negativ)
    C(text, betrag, code)           Coupon (negativ)
    P(betrag, code)                 Pfand (positiv)
    L(betrag, code)                 Leergut (negativ)
    S(name, betrag, code)           Storno (negativ, bezieht sich auf name)
    F(name, betrag, code)           Gebühr (Tüte)
    ZS                              Zwischensumme drucken
"""

import random

# Erfundene Märkte: (Name, Straße, Ort, Stil, Breite in Zeichen, Steuerkennzeichen)
MAERKTE = {
    "frischmarkt": ("FRISCHMARKT LINDENHOF", "Lindenallee 12", "12345 Musterstadt", "A", 42, ("A", "B")),
    "sparkauf": ("SPARKAUF", "Am Wiesengrund 3", "23456 Beispielfeld", "B", 40, ("A", "B")),
    "drogerie": ("DROGERIE KAISERTAL", "Kaiserstr. 88", "34567 Probstadt", "C", 42, ("1", "2")),
    "kleinmarkt": ("KLEINMARKT AM ECK", "Eckweg 1", "45678 Dorfheim", "B", 32, ("A", "B")),
    "biohof": ("BIOHOF SONNENFELD", "Feldweg 7", "56789 Grünau", "A", 42, ("A", "B")),
    "baumarkt": ("WERKHAUS BAUMARKT", "Industriestr. 40", "67890 Werkstadt", "C", 42, ("1", "2")),
}

# Steuersätze je Kennzeichen (Promille).
SAETZE = {"A": 190, "B": 70, "1": 190, "2": 70}


def A(name, preis, code="B", n=1):
    return {"art": "artikel", "name": name, "preis": preis, "code": code, "n": n}


def G(name, kg, preis_je_kg, code="B"):
    return {"art": "gewicht", "name": name, "kg": kg, "preis": preis_je_kg, "code": code}


def R(text, betrag, code="B"):
    return {"art": "rabatt", "name": text, "betrag": -abs(betrag), "code": code}


def C(text, betrag, code="A"):
    return {"art": "coupon", "name": text, "betrag": -abs(betrag), "code": code}


def P(betrag, code="A", text="Pfand"):
    return {"art": "pfand", "name": text, "betrag": abs(betrag), "code": code}


def L(betrag, code="A", text="Leergut"):
    return {"art": "leergut", "name": text, "betrag": -abs(betrag), "code": code}


def S(name, betrag, code="B"):
    return {"art": "storno", "name": name, "betrag": -abs(betrag), "code": code}


def F(name, betrag, code="A"):
    return {"art": "gebuehr", "name": name, "betrag": abs(betrag), "code": code}


ZS = {"art": "zwischensumme"}

# Handverlesene Bons: jeder prüft etwas Bestimmtes.
HAND = [
    dict(id="K001", markt="frischmarkt", datum="2026-11-03 14:12", zahlung=("bar", 2000),
         notiz="gleiche Artikel untereinander, Mengenzeile unter dem Artikel",
         pos=[A("MILCH 3,5% 1L", 119), A("MILCH 3,5% 1L", 119), A("BROETCHEN", 35, n=6),
              A("BUTTER", 199), A("APFELSAFT 1L", 149, "A"), P(25), A("APFELSAFT 1L", 149, "A"), P(25)]),
    dict(id="K002", markt="sparkauf", datum="2026-11-05 09:41", zahlung=("karte", None),
         notiz="Mengenzeile über dem Artikel, Rabatt nach Zwischensumme",
         pos=[A("JOGHURT NATUR", 49, n=4), A("KAFFEE GEMAHLEN", 499, "A"),
              G("BANANEN", 0.912, 199), A("NUDELN", 89, n=2), ZS, C("COUPON KAFFEE", 100, "A")]),
    dict(id="K003", markt="drogerie", datum="2026-11-07 17:03", zahlung=("karte", None),
         notiz="Steuerkennzeichen 1/2, gleiche Artikel, Preisvorteil",
         pos=[A("ZAHNCREME", 145, "1"), A("ZAHNCREME", 145, "1"), A("ZAHNCREME", 145, "1"),
              A("SHAMPOO VOLUMEN", 295, "1"), R("Preisvorteil", 50, "1"), A("TASCHENTUECHER", 99, "1", n=3),
              F("TRAGETASCHE", 20, "1")]),
    dict(id="K004", markt="kleinmarkt", datum="2026-11-08 11:20", zahlung=("bar", 1000),
         notiz="schmaler Bon (58 mm), Storno",
         pos=[A("BROT", 249), A("BUTTER", 199), S("BUTTER", 199), A("KAESE", 279), A("EIER 10ER", 289)]),
    dict(id="K005", markt="biohof", datum="2026-11-10 16:45", zahlung=("karte", None),
         notiz="mehrere Gewichtszeilen, Rabatt auf Artikel",
         pos=[G("TOMATEN", 0.456, 399), G("AEPFEL", 1.234, 249), G("AEPFEL", 1.234, 249),
              A("HONIG", 549), R("Rabatt 10%", 55), A("HAFERMILCH", 199), A("HAFERMILCH", 199)]),
    dict(id="K006", markt="frischmarkt", datum="2026-11-12 18:02", zahlung=("bar", 5000),
         notiz="Pfand und Leergut, Getränkekiste",
         pos=[A("WASSER 1,5L", 25, n=6), P(150, text="Pfand Kiste"),
              A("COLA 1L", 119, "A"), P(25), L(300), A("CHIPS", 179, "A")]),
    dict(id="K007", markt="baumarkt", datum="2026-11-14 10:15", zahlung=("karte", None),
         notiz="Baumarkt, hohe Beträge, Mengenzeile",
         pos=[A("SCHRAUBEN 4X40", 399, "1", n=3), A("DUEBEL 6MM", 249, "1"), A("WANDFARBE WEISS 10L", 4999, "1"),
              R("Rabatt", 500, "1"), A("PINSEL", 299, "1"), A("PINSEL", 299, "1")]),
    dict(id="K008", markt="sparkauf", datum="2026-11-15 12:30", zahlung=("bar", 2000),
         notiz="zweimal Storno, gleiche Artikel",
         pos=[A("SCHOKOLADE", 99, "B"), A("SCHOKOLADE", 99, "B"), A("SCHOKOLADE", 99, "B"),
              S("SCHOKOLADE", 99), A("GUMMIBAERCHEN", 129), A("CHIPS", 179, "A"), S("CHIPS", 179, "A")]),
    dict(id="K009", markt="frischmarkt", datum="2026-11-17 19:55", zahlung=("karte", None), seiten=2,
         notiz="mehrseitig mit Überlappung",
         pos=[A(n_, p_) for n_, p_ in [("MILCH 3,5% 1L", 119), ("QUARK", 79), ("SAHNE", 89), ("BUTTER", 199),
                                         ("KAESE GOUDA", 249), ("SALAMI", 199), ("SCHINKEN", 229), ("BROT", 249),
                                         ("BROETCHEN", 35), ("BROETCHEN", 35), ("MARMELADE", 189), ("HONIG", 499),
                                         ("MUESLI", 299), ("HAFERFLOCKEN", 79), ("REIS", 129), ("NUDELN", 89),
                                         ("TOMATENSOSSE", 149), ("OLIVENOEL", 699), ("ESSIG", 99), ("SALZ", 49)]]
         + [A("WASCHMITTEL", 599, "A"), A("SPUELI", 129, "A")]),
    dict(id="K010", markt="biohof", datum="2026-11-19 08:10", zahlung=("bar", 2000), seiten=2,
         notiz="mehrseitig, Gewichtsware über die Seitengrenze",
         pos=[A("DINKELBROT", 449), G("KAROTTEN", 0.812, 249), A("EIER 6ER", 279), A("EIER 6ER", 279),
              G("ZWIEBELN", 0.5, 199), A("KAEFIR", 129), A("KAEFIR", 129), A("APFELSAFT 1L", 249, "A"), P(15, "A"),
              A("LINSEN", 199), A("TOFU", 249), G("KARTOFFELN", 2.5, 129), A("BLUMEN", 499, "B")]),
    dict(id="K011", markt="drogerie", datum="2026-11-21 15:33", zahlung=("karte", None),
         notiz="Coupon nach Zwischensumme, Artikelanzahl gedruckt",
         pos=[A("DUSCHGEL", 95, "1", n=2), A("ZAHNBUERSTE", 199, "1"), A("WATTEPADS", 89, "1"),
              A("BABYNAHRUNG", 129, "2", n=4), ZS, C("COUPON 10%", 102, "1")], anzahl=True),
    dict(id="K012", markt="kleinmarkt", datum="2026-11-23 20:01", zahlung=("bar", 500),
         notiz="sehr kurzer Bon, ein Artikel zweimal",
         pos=[A("ZEITUNG", 150, "B"), A("ZEITUNG", 150, "B"), A("KAUGUMMI", 99, "A")]),
]

KATALOG = [
    ("MILCH 1,5% 1L", 109, "B"), ("BROT", 239, "B"), ("BUTTER", 199, "B"), ("KAESE", 279, "B"),
    ("JOGHURT", 59, "B"), ("BANANEN", 0, "B"), ("AEPFEL", 0, "B"), ("KAFFEE", 549, "B"),
    ("TEE", 199, "B"), ("SAFT 1L", 149, "A"), ("WASSER 1,5L", 29, "A"), ("BIER 0,5L", 89, "A"),
    ("WEIN ROT", 499, "A"), ("CHIPS", 179, "A"), ("SCHOKOLADE", 99, "B"), ("NUDELN", 89, "B"),
    ("REIS", 129, "B"), ("TOMATEN", 0, "B"), ("GURKE", 69, "B"), ("PAPRIKA", 99, "B"),
    ("SPUELMITTEL", 129, "A"), ("KUECHENROLLE", 249, "A"), ("SEIFE", 89, "A"), ("EIS", 299, "B"),
]
GEWICHT = {"BANANEN": 199, "AEPFEL": 249, "TOMATEN": 399}


def zufallsbons(anzahl=12, start=13):
    """Weitere Bons mit festem Zufall: Mischung aller Merkmale."""
    out = []
    for k in range(anzahl):
        rnd = random.Random(1000 + k)
        markt = rnd.choice(["frischmarkt", "sparkauf", "kleinmarkt", "biohof"])
        pos = []
        for _ in range(rnd.randint(4, 14)):
            name, preis, code = rnd.choice(KATALOG)
            if preis == 0:
                kg = round(rnd.uniform(0.2, 2.0), 3)
                pos.append(G(name, kg, GEWICHT[name], code))
                continue
            wurf = rnd.random()
            if wurf < 0.15:
                pos.append(A(name, preis, code, n=rnd.randint(2, 6)))
            elif wurf < 0.3:
                pos.extend([A(name, preis, code), A(name, preis, code)])
            else:
                pos.append(A(name, preis, code))
            if "1,5L" in name or "0,5L" in name:
                pos.append(P(25))
            if rnd.random() < 0.08 and pos[-1]["art"] == "artikel":
                pos.append(R("Preisvorteil", max(10, pos[-1]["preis"] // 5), pos[-1]["code"]))
        if rnd.random() < 0.25:
            letzte = [p for p in pos if p["art"] == "artikel" and p["n"] == 1]
            if letzte:
                z = letzte[-1]
                pos.append(S(z["name"], z["preis"], z["code"]))
        if rnd.random() < 0.2:
            pos.append(L(rnd.choice([25, 75, 150, 300])))
        tag = 1 + k % 27
        zahlung = ("bar", None) if rnd.random() < 0.5 else ("karte", None)
        out.append(dict(
            id=f"K{start + k:03d}", markt=markt, datum=f"2026-10-{tag:02d} {8 + k % 12:02d}:{(7 * k) % 60:02d}",
            zahlung=zahlung, seiten=2 if len(pos) > 13 else 1, notiz="Zufallsbon", pos=pos,
        ))
    return out


def alle_bons():
    return HAND + zufallsbons()
