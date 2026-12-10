# CLAUDE.md – Belegscanner v4

Hinweise für Claude Code und alle, die in diesem Repo arbeiten. Sprache in
Code-Kommentaren, Doku, Commits und PRs: **Deutsch**.

## Projekt
Neuer Belegscanner mit Fokus auf **genaue Positionen** (Konzept:
`docs/KONZEPT.md`, Abschnitt 12 „Entscheidungen des Besitzers“ hat Vorrang).
Flutter-App (ab M1) mit **Rust-Kern** `receipt-core` für Positions-Pipeline,
Prüfregeln und Messlatte. Stand: **M0 – Messlatte** (bench, Formate,
künstliche Testbons, Erfassungsweg für das echte Set).

## Ordner
| Ordner | Inhalt |
|---|---|
| `crates/receipt-core/` | Kern: OCR-Typen, Ergebnis/Soll, Prüfregeln (3.8), Engine-Schnittstelle, Engines (`baseline-akt`) |
| `crates/bench/` | Befehlszeilenwerkzeug `bench` (Messlatte), Selbsttest in `tests/messlatte.rs` |
| `schemas/` | JSON-Schemas: `ocr`, `truth`, `result` (+ `common`) |
| `testbons/kuenstlich/` | **einziger** Ort für Bonbilder, `ocr.json`, `truth.json` (nur künstlich, vom Generator) |
| `tools/testbons/` | Generator der künstlichen Testbons |
| `tools/schemas/` | Schema-Prüfung |
| `tools/schutz/` | CI-Schutz gegen echte Belege |
| `tools/erfassung/` | Erfassung echter Bons: Vorbereiten, OCR im Emulator, Schwärzen, truth-Editor |
| `android/ocr-erfassung/` | Android-App (nur Test) für ML-Kit-OCR im Emulator |
| `vorlagen/belegscanner-testbons/` | Vorlage für das private Repo (README, Workflows) |
| `berichte/referenz.json` | Referenzmessung für den Vergleich in der CI |
| `docs/` | Konzept, Formate, Bench, Erfassung |

## Befehle
```sh
cargo test --all                                   # alle Tests, inkl. Selbsttest der Messlatte
cargo fmt --all && cargo clippy --all-targets -- -D warnings
cargo run -p bench -- measure --set testbons/kuenstlich --engine baseline-akt \
    --out messung --vorher berichte/referenz.json  # Messung + HTML-Bericht in messung/
python3 tools/testbons/erzeuge.py                  # Testbons neu erzeugen (Pillow, numpy)
python3 tools/testbons/erzeuge.py --pruefen        # deterministisch?
python3 tools/schemas/pruefe.py testbons/kuenstlich
python3 tools/schutz/pruefe_repo.py                # Schutzprüfung wie in der CI
python3 -m unittest discover -s tools/erfassung    # Erfassungswerkzeuge
bash tools/erfassung/ocr_im_emulator.sh ORDNER -s emulator-5554  # ML-Kit-OCR (Gerät/Emulator)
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
- Wird eine Engine besser: `berichte/referenz.json` im selben PR aus
  `messung/bericht.json` erneuern und die Kennzahlen im PR nennen.
- UI-Texte (ab M1) nur über ARB-Dateien (de/en), nie fest im Code.
- Im Repo `auto-kosten-tracker` wird nichts geändert; Übernahmen dorthin erst
  nach gemessener Überlegenheit.
