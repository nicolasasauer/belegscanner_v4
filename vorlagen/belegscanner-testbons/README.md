# belegscanner-testbons (privat)

Das **echte Testset** (Golden Set) für den Belegscanner: Fotos echter
Kassenbons, die OCR dazu und das Soll (`truth.json`). Dieses Repo ist
**privat** und muss es bleiben. Code und Werkzeuge liegen im öffentlichen
Repo `nicolasasauer/belegscanner_v4`; hier liegen nur Daten.

## Ordner
| Ordner | Inhalt |
|---|---|
| `eingang/` | hier Fotos hochladen; wird nach dem Erfassen geleert |
| `faelle/R001/` | ein Bon: `seite-1.jpg` (geschwärzt), `ocr.json` (ML Kit, geschwärzt), `truth.entwurf.json` → `truth.json`, `schwaerzung.json` |
| `berichte/referenz.json` | letzte angenommene Messung (zum Vergleich) |
| `.github/workflows/` | `erfassen.yml` (Fotos → Fälle), `messen.yml` (bench auf dem Set), `ki-messen.yml` (KI-Set, getrennt; siehe `docs/KI-SET.md` in belegscanner_v4) |

## So geht’s (Besitzer)
1. **Fotografieren** (Tipps unten) und die Fotos in `eingang/` hochladen:
   auf github.com „Add file → Upload files“, oder per Git. Ein Foto je Bon.
   Lange Bons in 2–3 Fotos mit ein paar Zeilen Überlappung, Namen mit Nummer
   am Ende (`edeka-1.jpg`, `edeka-2.jpg`) oder je Bon ein Unterordner.
2. Der Workflow **„Erfassen“** startet von selbst (Actions-Tab). Er macht
   daraus `faelle/R###/`, liest die Bilder mit **ML Kit im Android-Emulator**,
   schwärzt Nummern und Namen in Bild **und** OCR, legt einen Entwurf
   `truth.entwurf.json` an und checkt alles ein. Dauer: etwa 15–25 Minuten.
3. **Schwärzung kontrollieren:** `seite-1.jpg` ansehen. Fehlt etwas
   (Name, Kundennummer), Stelle notieren und nachschwärzen:
   `python3 tools/erfassung/schwaerzen.py faelle/R007 --box 1:LINKS,OBEN,RECHTS,UNTEN`
   (im geklonten belegscanner_v4) oder im Chat Bescheid geben.
4. **Soll erfassen:** `tools/erfassung/truth-editor.html` aus belegscanner_v4
   im Browser öffnen (läuft lokal, lädt nichts hoch). Dateien wählen:
   `ocr.json`, `seite-*.jpg`, `truth.entwurf.json` des Falls. Kopf, Summe,
   MwSt-Tabelle und jede Position prüfen und korrigieren, Merkmale ankreuzen,
   „truth.json speichern“. Die Datei nach `faelle/R###/truth.json`
   hochladen; den Entwurf darf man löschen.
5. Der Workflow **„Messen“** läuft danach von selbst (und montags) und legt
   den Bericht als Artefakt ab (Actions → Lauf → „messbericht“,
   `messung/bericht.html` öffnen).

Regeln für das Soll (Kurzfassung, ausführlich in belegscanner_v4
`docs/FORMATE.md`):
- Positionen **wie gedruckt**: zwei gleiche Zeilen = zwei Positionen.
- `2 x 1,29` und `2,58` = **eine** Position mit Menge 2.
- Rabatt, Leergut, Storno als eigene **negative** Positionen; der
  stornierte Artikel bleibt stehen.
- Zwischensummen sind keine Positionen.
- Bei mehreren Fotos: die überlappenden Zeilen nur einmal erfassen.
- Jede Position mit Stelle im Bild (im Editor: Zeilen antippen, „Neue
  Position aus Auswahl“).

## Checkliste: welche Bons fotografieren (60–80 Stück)
Ziel aus dem Konzept (Abschnitt 6). Ein Bon darf mehrere Punkte abdecken.

- [ ] mindestens **10** Bons mit **gleichen Artikeln mehrfach** (z. B. 2× Milch untereinander)
- [ ] mindestens **10** mit **Mengen- oder Gewichtszeilen** (`2 x 1,29`, `0,456 kg x 2,99 EUR/kg`)
- [ ] mindestens **10** mit **Rabatt oder Coupon** (auch „Preisvorteil“, App-Rabatt, Rabatt nach Zwischensumme)
- [ ] mindestens **10** mit **Pfand oder Leergut** (auch Pfandbon eingelöst)
- [ ] mindestens **5** mit **Storno**
- [ ] mindestens **5** **lange Bons** (2–3 Fotos mit Überlappung)
- [ ] mindestens **5** **zerknittert oder verblasst**
- [ ] mindestens **5** **aus dem Ausland**
- [ ] mindestens **5** **E-Bons** (PDF: vorerst als Bildschirmfoto hochladen)
- [ ] Ketten möglichst gemischt: REWE, EDEKA, Aldi, Lidl, Kaufland, Penny,
      Netto, dm, Rossmann, Müller, Tankstelle, Gastronomie, Bau- und
      Möbelhaus, Apotheke
- [ ] einige mit **Kartenzahlung** (Kartenbeleg unten dran) und einige **bar** (Gegeben/Rückgeld)

## Foto-Tipps
- Bon flach auf dunklen, ruhigen Untergrund, gutes Licht, kein Blitz.
- Ganzer Bon im Bild, alle vier Kanten sichtbar, möglichst gerade von oben.
- Lieber eine natürliche Handyaufnahme als ein perfekter Scan: Das Set soll
  zeigen, wie die App später fotografiert wird. Einige leicht schräge oder
  gewölbte Fotos sind ausdrücklich erwünscht.
- Nicht selbst schwärzen oder zuschneiden, das macht der Workflow
  (Nummern und Namen). Danach kurz kontrollieren.

## Datenschutz
- Repo **privat** lassen. Keine Bilder, OCR- oder truth-Dateien in das
  öffentliche Repo kopieren (dort bricht die CI ab).
- `vorbereiten` entfernt alle Metadaten (auch GPS) aus den Bildern.
- Die Originalfotos aus `eingang/` bleiben in der Git-Historie dieses
  privaten Repos. Wer das nicht möchte, kann die Historie später bereinigen
  (z. B. mit `git filter-repo`) oder die Fotos zuerst lokal vorbereiten:
  `python3 tools/erfassung/vorbereiten.py --eingang ~/bons --faelle faelle`.

## Kosten
Die Workflows laufen auf GitHub-Runnern (keine eigenen Rechner). Bei
privaten Repos zählen die Minuten gegen das Actions-Kontingent des Kontos
(im kostenlosen Plan 2000 Minuten im Monat). Ein Erfassungslauf braucht etwa
15–25 Minuten, eine Messung 2–3 Minuten.
