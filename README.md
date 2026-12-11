# Belegscanner v4

Kassenbons fotografieren und **jede Position genau** erfassen: Artikel,
Mengen, Rabatte, Pfand, Storno, auch gleiche Artikel mehrfach. Ziel sind
Ausgaben und Preisverlauf **je Artikel**, nicht nur je Markt.

Das Konzept steht in [`docs/KONZEPT.md`](docs/KONZEPT.md). Gebaut wird in
Meilensteinen; zuerst kommt die **Messlatte (M0)**, damit jede Erkennung
objektiv gemessen wird, bevor die App entsteht.

## Stand: M1 – App-Gerüst
- **Flutter-App** (Android) in [`app/`](app): Designsystem (Material 3, eigenes
  Farbschema, Tokens, gleich breite Ziffern) mit Komponentenkatalog und
  Golden-Tests in hell, dunkel und großer Schrift; Erfassung über Document
  Scanner (Serie, mehrseitig), Galerie und Teilen-Ziel; Originale unverändert
  in `Pictures/Belegscanner`, SHA-256-Duplikatprüfung; Warteschlange über
  WorkManager; Datenbank mit Drift; Liste mit Filter „Braucht Blick“ und
  Belegansicht mit Zoom. Lokalisiert (de, en). Mehr in [docs/APP.md](docs/APP.md).
- **`receipt-bridge`** (Rust): schmale Brücke der App zum Kern
  (flutter_rust_bridge).
- **M2 – Positions-Pipeline** (Engine `pipeline`): Zeilen über die
  Grundlinie mit Schräglage, Seitenüberlappung, Betragsspalte, Zonen,
  Zeilentyp, Mengenzeilen nach Rechnung, eindeutige Ziffernreparatur und
  Konfidenz je Position. Auf den künstlichen Testbons (Training) steigt „Bon
  ohne Korrektur“ von 65 % (baseline-akt) auf 97,5 %, falsch-grün bleibt
  0 %. Die App liest Belege mit ML Kit und ruft die Pipeline auf. Mehr in
  [docs/PIPELINE.md](docs/PIPELINE.md).
- **M3 – Korrektur und Lernen:** Korrektur direkt am Bild, mit
  Bearbeitungszeile, Teilen und Zusammenführen, „kein Artikel“, „fehlt“,
  Verlauf mit Rückgängig. „Fertig“ lernt Artikel-Wörterbuch und
  Händler-Vorlage. Mit Lernen erreicht die Pipeline im Training 100 % „Bon
  ohne Korrektur“.

| Liste | Beleg |
|---|---|
| ![Liste](docs/bilder/ui/liste_hell.png) | ![Beleg](docs/bilder/ui/detail_dunkel.png) |

## M0 – Messlatte
- **`receipt-core`** (Rust): Datentypen für OCR-Wörter und -Zeilen mit Boxen,
  Beleg-Ergebnis, Positionen mit Typ und Quellzeilen, Prüfregeln (Summe, MwSt
  je Satz, Zeilenrechnung, Zahlung, Betragsspalte, Plausibilität) als reine
  Funktionen, Engine-Schnittstelle.
- **`bench`** (Rust): misst Engine-Ergebnisse gegen das Soll – Positions-F1
  als Multimenge, verschluckte Duplikate, Phantom-Positionen je Zone,
  Summen-, MwSt- und Kopf-Treffer, **Bon ohne Korrektur**, falsch-grün,
  Markier-Treffer. Bericht als JSON, Markdown und HTML (Ansicht je Bon,
  Vergleich zur Vorversion), Holdout 20 %.
- **Künstliche Testbons** mit bekannter Wahrheit (gedruckt und
  „fotografiert“) in [`testbons/`](testbons/README.md).
- **Grundmessung** `baseline-akt`: der Ansatz des Beleglesers aus dem Auto
  Tracker, übertragen auf Positionen.

- **Erfassungsweg für das echte Set:** ML Kit im Android-Emulator auf
  GitHub-Runnern, Schwärz-Werkzeug, truth-Editor, Vorlage für das private
  Repo ([Erfassung](docs/ERFASSUNG.md)).

Mehr: [Formate](docs/FORMATE.md) · [bench](docs/BENCH.md) ·
[Erfassung](docs/ERFASSUNG.md)

## Schnellstart
```sh
cargo test --all
cargo run -p bench -- measure --set testbons/kuenstlich --engine baseline-akt --out messung
# Bericht: messung/bericht.html
```

## Datenschutz
Dieses Repo ist öffentlich und enthält **nur künstliche Testbons**. Echte
Belege liegen ausschließlich in einem privaten Repo; eine CI-Prüfung
verhindert, dass Bonbilder oder Soll-Dateien hier landen.

## Lizenz
Wahlweise [MIT](LICENSE-MIT) oder [Apache-2.0](LICENSE-APACHE).
