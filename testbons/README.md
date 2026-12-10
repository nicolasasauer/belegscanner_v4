# Künstliche Testbons

`kuenstlich/` enthält **nur erfundene** Kassenbons mit bekannter Wahrheit.
Echte Belege gehören nie in dieses Repo (die CI prüft das, siehe
`tools/schutz/`).

Erzeugt von `tools/testbons/erzeuge.py` aus `tools/testbons/bons.py`:
24 Bons, je zwei Fälle:

| Fall | Inhalt |
|---|---|
| `K###-flach` | wie gedruckt: gerade, sauber, OCR ohne Lesefehler |
| `K###-foto` | wie fotografiert: Drehung bis 2,5°, Wölbung, Licht, Rauschen, Unschärfe; OCR mit typischen Lesefehlern („45, 03“, O statt 0, selten 6↔8, Buchstaben in Namen) |

Je Fall: `ocr.json` (simulierte ML-Kit-Ausgabe: Spalten als getrennte
Blöcke, Wörter mit Boxen und Konfidenz), `truth.json` (Soll mit Quellstellen
und Zonenbändern), `seite-N.png/jpg`.

Abgedeckte Merkmale (Tags in `truth.json`): gleiche Artikel mehrfach,
Mengenzeilen über, unter und in der Artikelzeile, Gewichtszeilen,
Rabatt/Preisvorteil/Coupon (auch nach Zwischensumme), Pfand und Leergut,
Storno, mehrseitig mit 3 Zeilen Überlappung, Steuerkennzeichen A/B und 1/2,
Minus vorn und hinten (`0,99-`), Barzahlung mit Rückgeld, Kartenzahlung mit
Kartenbeleg (wiederholt die Summe), MwSt-Tabelle, TSE-Block, gedruckte
Artikelanzahl, schmale 58-mm-Bons. Die Fälle K001–K012 sind von Hand
gebaut (je eine Notiz in `truth.json`), K013–K024 zufällig mit festem Seed.
Holdout: die Gruppen K005, K010, K015, K021 (Regel siehe docs/BENCH.md).

```sh
python3 tools/testbons/erzeuge.py           # neu erzeugen (Pillow, numpy)
python3 tools/testbons/erzeuge.py --pruefen # entspricht der Generator den Dateien?
```

Die simulierte OCR ist eine Annäherung. Mit echtem ML Kit lassen sich
dieselben Bilder im Emulator lesen (Erfassungsweg, siehe
`docs/ERFASSUNG.md`, sobald vorhanden).
