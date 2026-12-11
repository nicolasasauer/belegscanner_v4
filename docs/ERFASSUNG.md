# Erfassung des echten Sets

Das echte Testset (60–80 Bons) liegt **nur** im privaten Repo
`nicolasasauer/belegscanner-testbons`. Der Besitzer legt dort nur Fotos ab;
alles Weitere machen Workflows auf GitHub-Runnern mit den Werkzeugen aus
diesem Repo.

```
eingang/foto.jpg
   │ tools/erfassung/vorbereiten.py      EXIF-Drehung, Metadaten weg, faelle/R###/seite-N.jpg
   ▼
faelle/R###/seite-1.jpg
   │ tools/erfassung/emulator_starten.sh Android-Emulator (API 34, x86_64) ohne Fenster
   │ tools/erfassung/ocr_im_emulator.sh  ML Kit Text Recognition v2 → ocr.json
   ▼
faelle/R###/ocr.json
   │ tools/erfassung/schwaerzen.py --auto Nummern und Namen in Bild und OCR
   │ bench draft                          truth.entwurf.json aus der Pipeline
   ▼
faelle/R###/truth.entwurf.json
   │ tools/erfassung/truth-editor.html    Besitzer prüft und speichert truth.json
   ▼
faelle/R###/truth.json  ──►  bench measure (Workflow „Messen“)
```

## OCR mit ML Kit im Emulator
- `android/ocr-erfassung/` ist eine Android-App ohne Oberfläche. Ihr
  Instrumentierungstest `OcrAufzeichnung` holt die Bilder über HTTP vom
  Rechner (`adb reverse` auf 127.0.0.1), liest sie mit
  `com.google.mlkit:text-recognition` (gebündeltes Modell, keine
  Play-Dienste nötig) und schickt je Fall eine `ocr.json` zurück: Blöcke,
  Zeilen, Wörter mit Box, Eckpunkten, Konfidenz und Winkel
  (`schemas/ocr.schema.json`).
- `tools/erfassung/ocr_server.py` liefert `liste.json` und die Bilder und
  nimmt nur `PUT /<fall>/ocr.json` an.
- Vorbild ist die Messung im Emulator des Beleglesers im Auto Tracker
  (`teste_im_emulator.sh`, `adb reverse` statt 10.0.2.2, weil der Emulator
  über 10.0.2.2 das Ende größerer Dateien abschneidet).
- Auf einem GitHub-Runner (`ubuntu-latest`, KVM frei) startet
  `emulator_starten.sh` den Emulator aus dem vorinstallierten Android-SDK,
  ohne Fremd-Action.
- Lokal mit Handy oder Emulator:
  `bash tools/erfassung/ocr_im_emulator.sh ORDNER -s <gerät>`.

Der Workflow `.github/workflows/ocr-emulator.yml` in diesem Repo liest die
**künstlichen** Testbons mit echtem ML Kit und misst baseline-akt darauf
(Artefakt `mlkit-fixtures-und-bericht`). Er prüft damit den Erfassungsweg
bei jeder Änderung an `android/` oder `tools/erfassung/` und zeigt, wie weit
die simulierte OCR von echter ML-Kit-Ausgabe abweicht. Die Fixtures werden
nicht eingecheckt.

## Schwärzen
`tools/erfassung/schwaerzen.py FALL --auto` schwärzt in **Bild und
`ocr.json`**:
- Kartennummern (auch maskiert, `############4711`), IBAN,
- Ziffernfolgen ab 10 Stellen (Kunden-, Payback-, TA-Nummern),
- Werte auf derselben Bonzeile wie „Kunden-Nr.“, „Payback“, „TA-Nr.“,
  „Trace“, „Terminal“, „Genehmigung“, „Beleg-Nr.“, „Referenz“ u. a. (ab 4
  Ziffern, keine Beträge, kein Datum),
- Namen hinter „Es bediente Sie“, „Kassierer“, „Bediener“.

Dazu `--box SEITE:L,O,R,U` und `--wort ID` von Hand, `--probe` zeigt nur die
Wort-IDs und Regeln (nie den Text, damit nichts im CI-Protokoll landet).
Im Bild wird schwarz gefüllt, in `ocr.json` wird der Text durch `#` gleicher
Länge ersetzt; Beträge bleiben stehen. Protokoll ohne Text:
`schwaerzung.json`.

## Soll erfassen
`bench draft --fall faelle/R###` belegt `truth.entwurf.json` mit dem
Ergebnis der Engine `pipeline` vor (Positionen mit Stelle im Bild, Summe,
MwSt-Tabelle, Zahlung). `tools/erfassung/truth-editor.html` ist eine
einzelne HTML-Datei ohne Abhängigkeiten, die lokal im Browser läuft:
- Bild mit OCR-Zeilen; Zeilen antippen → „Neue Position aus Auswahl“
  (Name, Betrag, Menge, Steuerkennzeichen werden vorgeschlagen), „Stelle
  setzen“, „Zone setzen“,
- Positionen, Kopf, Zahlung, MwSt-Tabelle, Merkmale bearbeiten,
- Prüfungen live (Σ Positionen = Summe, je Steuerkennzeichen, Menge × Preis,
  Zahlung, Stellen vollständig),
- speichert eine `truth.json` nach `schemas/truth.schema.json`.

## Privates Repo einrichten
Die Vorlage steht in `vorlagen/belegscanner-testbons/` (README mit
Anleitung und Checkliste, Workflows `erfassen.yml` und `messen.yml`,
Ordner). In das private Repo kopieren, fertig. Die Workflows holen das
Werkzeug aus diesem öffentlichen Repo (nur lesen, ohne Token). Im privaten
Repo braucht es unter Settings → Actions → General „Read and write
permissions“ für den `GITHUB_TOKEN`, damit „Erfassen“ einchecken darf.

## Werkzeuge testen
```sh
python3 -m unittest discover -s tools/erfassung   # Schwärzen, Vorbereiten, Server
```
