# CLAUDE.md – Belegscanner v4

Hinweise für Claude Code und alle, die in diesem Repo arbeiten. Sprache in
Code-Kommentaren, Doku, Commits und PRs: **Deutsch**.

## Projekt
Neuer Belegscanner mit Fokus auf **genaue Positionen** (Konzept:
`docs/KONZEPT.md`, Abschnitt 12 „Entscheidungen des Besitzers“ hat Vorrang).
Flutter-App mit **Rust-Kern** `receipt-core` für Positions-Pipeline,
Prüfregeln und Messlatte. Stand: **M4 – Suche, Kategorien, Export**
(M4a: Suche FTS5, Kategorien mit Regeln und Lernen, Artikel, Preisverlauf,
Ausgaben; M4b: Export/Import als ZIP, Feedback-Export „Erkennung melden“;
`docs/APP.md`). M5a: stärkere Stufe nur als Schnittstelle und Attrappe
(`docs/STUFE.md`, Entscheidung offen: `docs/ENTSCHEIDUNG-STUFE.md`; keine
Konten, keine Schlüssel). M0 (bench), M1 (App-Gerüst), M2 (Pipeline) und
M3 (Korrektur-UI, Lernen) sind fertig.

## Ordner
| Ordner | Inhalt |
|---|---|
| `crates/receipt-core/` | Kern: OCR-Typen, Ergebnis/Soll, Prüfregeln (3.8), Engine-Schnittstelle, Engines (`baseline-akt`, `pipeline` in `src/pipeline/`), Lernen (`src/lernen.rs`: Wörterbuch, Vorlage), stärkere Stufe (`src/stufe.rs`: Protokoll, Grounding, Wahl, Attrappe) |
| `crates/receipt-bridge/` | schmale Brücke App ↔ Kern (flutter_rust_bridge): OCR-JSON rein, Ergebnis-JSON raus |
| `app/` | Flutter-App (Android): `lib/design` Tokens/Theme, `lib/komponenten` Katalog, `lib/daten` Drift, `lib/erfassung`, `lib/queue`, `lib/kern`, `lib/korrektur` (Bearbeitung, Speicher), `lib/kategorien` (Regeln, Lernen), `lib/export` (Export/Import ZIP, Feedback-Export), `lib/stufe` (Beschrifter-Schnittstelle, Attrappe) |
| `crates/bench/` | Befehlszeilenwerkzeug `bench` (Messlatte), Selbsttest in `tests/messlatte.rs` |
| `schemas/` | JSON-Schemas: `ocr`, `truth`, `result` (+ `common`), `ki-erwartet` (KI-Set), `export` (ZIP-Export der App), `stufe-anfrage`/`stufe-antwort` (stärkere Stufe) |
| `testbons/kuenstlich/` | **einziger** Ort für Bonbilder, `ocr.json`, `truth.json` (nur künstlich, vom Generator) |
| `tools/testbons/` | Generator der künstlichen Testbons |
| `tools/schemas/` | Schema-Prüfung |
| `tools/schutz/` | CI-Schutz gegen echte Belege |
| `tools/erfassung/` | Erfassung echter Bons: Vorbereiten, OCR im Emulator, Schwärzen, truth-Editor |
| `android/ocr-erfassung/` | Android-App (nur Test) für ML-Kit-OCR im Emulator |
| `vorlagen/belegscanner-testbons/` | Vorlage für das private Repo (README, Workflows, `ki-messen.yml`) |
| `tools/ki_set/` | KI-Set (nur im privaten Repo): Fallordner aus `ki-generiert/erwartet.json`, Messlauf `bench ki` (`docs/KI-SET.md`) |
| `berichte/referenz.json`, `referenz-pipeline.json`, `referenz-lernen.json` | Referenzmessungen (baseline-akt, pipeline, pipeline mit Lernen) für den Vergleich in der CI |
| `docs/` | Konzept, Formate, Bench, Erfassung, App; `docs/bilder/ui/` Screenshots (Goldens) |

## Befehle
```sh
cargo test --all                                   # alle Tests, inkl. Selbsttest der Messlatte
cargo fmt --all && cargo clippy --all-targets -- -D warnings
cargo run -p bench -- measure --set testbons/kuenstlich --engine baseline-akt \
    --out messung --vorher berichte/referenz.json  # Messung + HTML-Bericht in messung/
python3 tools/testbons/erzeuge.py                  # Testbons neu erzeugen (Pillow, numpy)
python3 tools/testbons/erzeuge.py --pruefen        # deterministisch?
python3 tools/schemas/pruefe.py testbons/kuenstlich   # auch --export belege.json, --ki …
python3 tools/schutz/pruefe_repo.py                # Schutzprüfung wie in der CI
python3 -m unittest discover -s tools/erfassung    # Erfassungswerkzeuge
bash tools/erfassung/ocr_im_emulator.sh ORDNER -s emulator-5554  # ML-Kit-OCR (Gerät/Emulator)

# App (Flutter 3.50.1, in app/)
cargo build -p receipt-bridge                      # Rust-Bibliothek für den Brückentest
cd app && flutter pub get && tool/format.sh && flutter analyze && flutter test
flutter test --update-goldens                      # Goldens neu (Unterschiede ansehen!)
flutter gen-l10n                                   # nach ARB-Änderungen
dart run build_runner build -d                     # nach Änderungen an lib/daten/
dart run drift_dev make-migrations                 # nach neuer schemaVersion
flutter_rust_bridge_codegen generate               # nach Änderungen an receipt-bridge/src/api.rs
```

## Regeln
- **Code nur per Pull Request** auf `main`; nie selbst mergen. **Doku** (`docs/`,
  `*.md`) darf direkt auf `main`.
- PR-Beschreibung beginnt mit `## Was hat sich geändert`, dann `## Tests`.
- Kein Force-Push. Tests nie überspringen oder deaktivieren. Rote CI selbst beheben.
- **Öffentliches Repo:** keine echten Belege (weder Bild noch OCR noch
  truth), keine Secrets/API-Schlüssel, keine lokalen Pfade, keine
  persönlichen Daten. Echte Belege liegen nur im privaten Repo
  `belegscanner-testbons`. Die CI (`tools/schutz/`) bricht sonst ab.
- Lizenz: **MIT OR Apache-2.0** (beide Dateien im Wurzelordner).
- Geld immer in **Cent** (ganze Zahlen). Steuersätze in Promille.
- **Identität einer Position = ihre Quellzeile(n)** (`source_line_ids`). Nie
  nach Name/Preis entdoppeln oder gruppieren.
- Holdout (20 %, `holdout: true` in truth.json) nie zum Optimieren von Regeln
  ansehen; die CI prüft nur den Trainingsteil auf Verschlechterung.
- Wird eine Engine besser: ihre Referenz im selben PR erneuern
  (`berichte/referenz-pipeline.json` aus `messung-pipeline/bericht.json`,
  `berichte/referenz-lernen.json` aus `messung-lernen/bericht.json`,
  `berichte/referenz.json` aus `messung/bericht.json`) und die Kennzahlen im
  PR nennen.
- UI-Texte nur über ARB-Dateien (`app/lib/l10n`, de/en), nie fest im Code
  (`test/texte_test.dart` prüft das).
- UI nur mit Tokens aus `app/lib/design/`; feste Höhen, Tippflächen ≥ 48 dp.
  Jede Komponente und jeder Screen hat Goldens (hell/dunkel, Schrift
  1,0/1,3/2,0). Goldens nur mit Flutter 3.50.1 auf Linux erzeugen.
- `extraction` wird nie überschrieben (Trigger); neue Schemaversion immer mit
  Migration und Abzug in `app/drift_schemas/`.
- Release-Signatur nur mit eigenem Schlüssel (`app/android/key.properties`,
  nie einchecken); die CI baut nur Debug-APKs.
- Im Repo `auto-kosten-tracker` wird nichts geändert; Übernahmen dorthin erst
  nach gemessener Überlegenheit.
