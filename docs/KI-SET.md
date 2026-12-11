# KI-Set (ki-generiert/)

Im privaten Repo `belegscanner-testbons` liegen unter `ki-generiert/`
KI-generierte Bonbilder (K01–K48, 1500 × 2000). Sie sind **nicht Teil des
echten Sets** und werden nie mit ihm verrechnet: Es gibt einen eigenen
Messlauf mit eigenem Bericht. Die Bilder bleiben im privaten Repo, hier
liegen nur Format, Werkzeug und Workflow-Vorlage.

## Manifest `ki-generiert/erwartet.json`

Schema: [`schemas/ki-erwartet.schema.json`](../schemas/ki-erwartet.schema.json),
Beispiel: [`docs/beispiel-ki-erwartet.json`](beispiel-ki-erwartet.json).
Prüfen mit `python3 tools/schemas/pruefe.py --ki ki-generiert/erwartet.json`.

Ein Eintrag je **Aufnahme**. Eine Aufnahme ist ein Foto oder ein langer Bon
in mehreren Teilen:

| Feld | Pflicht | Bedeutung |
|---|---|---|
| `id` | ja | Name der Aufnahme, wird Ordnername (`K21`, `K37-K38`) |
| `dateien` | ja | Bilddateien in `ki-generiert/`, in Seitenreihenfolge. **Teile eines langen Bons (`-1`/`-2`) sind eine Aufnahme mit mehreren Seiten**; die Pipeline erkennt die Überlappung |
| `bon` | ja | Kennung des Bons. **Aufnahmen desselben Bons tragen dieselbe Kennung** (a/b-Paare wie K21/K22, auch K23/K24/K43). Daran wird die Konsistenz gemessen |
| `erwartet` | ja | `ok` (Bon stimmt in sich), `widerspruch` (SUMME oder MwSt ≠ Positionen: K01, K06, K35/36, K37–K40), `zwei_bons` (zwei Bons auf einem Foto: K44) |
| `haendler` | – | Marktname (Treffer: enthalten oder ähnlich ≥ 0,8) |
| `datum` | – | `JJJJ-MM-TT` |
| `summe_cents` | – | gedruckte Bonsumme (bei `widerspruch` wie gedruckt) |
| `positionen_summe_cents` | – | Σ der gedruckten Positionen, falls abweichend |
| `mwst` | – | `[{satz_permille, brutto_cents}]`, z. B. 7 % = 70 |
| `positionen` | – | `[{name, betrag_cents, menge?, typ?}]` wie gedruckt; zwei gleiche Zeilen sind zwei Einträge |
| `bons` | – | bei `zwei_bons`: `[{haendler, summe_cents}]` |
| `flags` | – | Merkmale: `trinkgeld`, `handschrift`, `kartenbeleg`, `mehrteilig`, `schraeg`, `zerknittert`, `verblasst` … |
| `notiz` | – | freier Text |

Geld immer in Cent. Was nicht bekannt ist, bleibt weg; bewertet wird nur, was
angegeben ist.

**Beispiel** (ein a/b-Paar, ein Widerspruch in zwei Teilen, zwei Bons auf
einem Foto, Restaurant mit Trinkgeld):

```json
{"id": "K21", "dateien": ["K21-netto-a.jpg"], "bon": "netto-1", "erwartet": "ok",
 "haendler": "Netto", "datum": "2026-11-03", "summe_cents": 2347,
 "mwst": [{"satz_permille": 70, "brutto_cents": 1838}, {"satz_permille": 190, "brutto_cents": 509}]}
{"id": "K22", "dateien": ["K22-netto-b.jpg"], "bon": "netto-1", "erwartet": "ok", "summe_cents": 2347}
{"id": "K37-K38", "dateien": ["K37-lang-1.jpg", "K38-lang-2.jpg"], "bon": "lang-1",
 "erwartet": "widerspruch", "summe_cents": 6094, "positionen_summe_cents": 6034, "flags": ["mehrteilig"]}
{"id": "K44", "dateien": ["K44-zwei-bons.jpg"], "bon": "k44", "erwartet": "zwei_bons"}
{"id": "K48", "dateien": ["K48-restaurant.jpg"], "bon": "k48", "erwartet": "ok", "summe_cents": 4280,
 "flags": ["trinkgeld", "handschrift", "kartenbeleg"]}
```

## Messung

```sh
python3 tools/ki_set/faelle.py --manifest ki-generiert/erwartet.json --bilder ki-generiert --ziel ki-faelle
bash tools/erfassung/ocr_im_emulator.sh ki-faelle --alle      # ML Kit, legt ki-faelle/<id>/ocr.json an
bench ki --manifest ki-generiert/erwartet.json --faelle ki-faelle --engine pipeline --out ki-messung
```

Im privaten Repo läuft das als Workflow
[`vorlagen/belegscanner-testbons/.github/workflows/ki-messen.yml`](../vorlagen/belegscanner-testbons/.github/workflows/ki-messen.yml).
Die Fallordner entstehen nur im Runner; der Bericht ist ein privates Artefakt.

**Kennzahlen** (`ki-messung/bericht.md`, `bericht.json`):

| Kennzahl | Definition |
|---|---|
| ok-Fälle korrekt | `ok` und alles Angegebene stimmt (Summe, MwSt, Händler, Datum, Positionen) |
| Summen-, MwSt-Treffer | nur `ok`-Fälle mit Angabe |
| Widerspruch erkannt | `widerspruch` und **nicht grün** (Braucht Blick) |
| Zwei Bons erkannt | `zwei_bons` und **nicht grün** |
| Bons konsistent über Aufnahmen | je Bon mit mehreren Aufnahmen: gleiche Summe und gleiche Positionsbeträge (Multimenge) |
| **Falsch-grün** | grün, aber eine **Zahl** falsch: Summe, MwSt, Positionsbeträge (Multimenge) oder Anzahl der Positionen. Dazu jeder grüne `widerspruch` oder `zwei_bons`. Muss 0 sein; `--pruefe-falsch-gruen` lässt den Lauf dann scheitern |
| Grün, Text abweichend | grün, alle Zahlen richtig, aber Namen (Ähnlichkeit < 0,8), Händler oder Datum weichen ab. Dafür gibt es keine Prüfregel; das zeigt OCR-Fehler im Text oder eine andere Schreibweise im Manifest, ist aber nicht gefährlich |
| Beträge (Spalte) | Soll-Positionen, deren Betrag sich im Ist findet (Multimenge), ohne Blick auf den Namen |

Unter „Positionen ohne Zuordnung“ listet der Bericht je nicht korrekter
Aufnahme die Soll-Positionen ohne Gegenstück und die Ist-Positionen ohne
Gegenstück (Betrag und Name). Steht derselbe Betrag auf beiden Seiten, weicht
nur der Name ab.

Eine Aufnahme ohne `ocr.json` zählt als „nicht gelesen“ und nie als erkannt.
