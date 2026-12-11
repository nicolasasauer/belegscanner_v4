# Formate der Messlatte

Drei JSON-Formate, alle mit Schema in `schemas/` und `schema_version: 1`.
Geld immer in **Cent** (ganze Zahl, mit Vorzeichen), Steuersätze in
**Promille** (19 % = `190`), Boxen in **Bildpixeln** (`left`, `top`,
`right`, `bottom`), Datum `JJJJ-MM-TT`, Uhrzeit `HH:MM`.

## Ein Fall = ein Ordner
```
<set>/<fall-id>/
  ocr.json      OCR-Fixture (Pflicht)
  truth.json    Soll-Ergebnis (Pflicht zum Messen)
  seite-1.jpg   Bilder der Seiten (optional, für den HTML-Bericht)
  seite-2.jpg
```
Die Fall-ID ist der Ordnername und steht als `receipt_id` in `ocr.json` und
`truth.json`. Ergebnisse einer Engine liegen getrennt davon als
`<ergebnisse>/<fall-id>.json`.

## 1. OCR-Fixture `ocr.json` (`schemas/ocr.schema.json`)
Die aufgezeichnete Ausgabe von **ML Kit Text Recognition v2**, so roh wie
möglich: Seiten → Blöcke → Zeilen → Wörter, jeweils mit Box, Eckpunkten
(gedrehte Boxen), Konfidenz und Winkel, soweit ML Kit sie liefert.

```json
{
  "schema_version": 1,
  "receipt_id": "K001-flach",
  "source": { "engine": "mlkit-text-recognition-v2", "engine_version": "16.0.1",
              "device": "emulator-api34-x86_64", "recorded_at": "2026-12-10T20:00:00Z" },
  "pages": [{
    "index": 0, "width": 652, "height": 1480, "image": "seite-1.png",
    "blocks": [{
      "id": "p0b6", "bbox": { "left": 28, "top": 255, "right": 266, "bottom": 285 },
      "lines": [{
        "id": "p0b6l0", "text": "MILCH 3,5% 1L",
        "bbox": { "left": 28, "top": 255, "right": 210, "bottom": 275 },
        "corners": [{ "x": 28, "y": 255 }, { "x": 210, "y": 255 }, { "x": 210, "y": 275 }, { "x": 28, "y": 275 }],
        "confidence": 0.95, "angle": 0.0,
        "words": [{ "id": "p0b6l0w0", "text": "MILCH", "bbox": { "left": 28, "top": 255, "right": 98, "bottom": 275 }, "confidence": 0.97 }]
      }]
    }]
  }]
}
```

Wichtig:
- Eine ML-Kit-**Zeile** ist nicht die **Bonzeile**. ML Kit trennt
  zweispaltige Bons oft in Namen- und Preisblöcke; die Bonzeilen bildet erst
  die Engine aus den Koordinaten.
- Zeilen- und Wort-IDs sind innerhalb eines Falls eindeutig. Engines
  verweisen über sie auf die Quelle einer Position (`source_line_ids`).
- `source.engine = "simuliert"` kennzeichnet die Fixtures der künstlichen
  Testbons, deren OCR der Generator nachbildet.

## 2. Soll-Ergebnis `truth.json` (`schemas/truth.schema.json`)
Was auf dem Bon **gedruckt** steht (Konzept 6).

| Feld | Bedeutung |
|---|---|
| `receipt_id` | Fall-ID |
| `group` | Varianten desselben Bons (z. B. `K001` für `K001-flach` und `K001-foto`); der Holdout wird je Gruppe vergeben |
| `holdout` | gehört zu den 20 %, die nie zum Optimieren benutzt werden |
| `tags` | Merkmale: `duplikate`, `menge`, `gewicht`, `rabatt`, `pfand`, `storno`, `mehrseitig`, `foto`, `flach`, `zerknittert`, `ausland`, `ebon`, … |
| `store` | `name` (wie im Kopf gedruckt), optional `chain` |
| `date`, `time`, `currency` | Kaufdatum, Uhrzeit, Währung |
| `total_cents` | Bonsumme (Zahlbetrag) |
| `tax[]` | MwSt-Tabelle: `code`, `rate_permille`, `net_cents`, `tax_cents`, `gross_cents` |
| `payment` | `method`, `given_cents`, `change_cents`, `card_cents`, `voucher_cents` |
| `items[]` | Positionen in Bonreihenfolge |
| `zones[]` | Zonenbänder `{zone, page, top, bottom}` (kopf, positionen, summe, zahlung, mwst, fuss); damit ordnet bench Phantom-Positionen einer Zone zu |
| `printed_item_count` | gedruckte Artikelanzahl, falls vorhanden |
| `note` | freie Notiz |

Eine Position (`items[]`):

| Feld | Bedeutung |
|---|---|
| `type` | `article`, `discount`, `coupon`, `deposit`, `deposit_return`, `storno`, `fee` |
| `name` | wie gedruckt (ohne Betrag und Steuerkennzeichen) |
| `qty`, `unit` | nur wenn gedruckt: `2` + `stk`, `0.456` + `kg` |
| `unit_price_cents` | Einzelpreis, wenn gedruckt |
| `amount_cents` | Betrag mit Vorzeichen (Rabatt, Leergut, Storno negativ) |
| `tax_code` | Steuerkennzeichen (`A`, `B`, `1`, …) |
| `source` | Quellzeile im Bild: `{page, bbox}` (alle Bonzeilen der Position, z. B. Artikel- und Mengenzeile) |

Regeln beim Erfassen:
- **Zwei gleiche Bonzeilen sind zwei Positionen.** Nie zusammenfassen.
- `2 x 1,29` / `2,58` ist **eine** Position mit `qty: 2`, so wie gedruckt.
- Storno bleibt als eigene negative Position stehen; der stornierte Artikel
  bleibt ebenfalls.
- Zwischensummen sind keine Positionen.
- Bei mehrseitigen Bons zählt die überlappende Stelle nur einmal; `source`
  zeigt auf die erste Seite, auf der die Position zu sehen ist.

## 3. Ergebnis einer Engine (`schemas/result.schema.json`)
Gleiches Format für lokale und Cloud-Engines.

| Feld | Bedeutung |
|---|---|
| `receipt_id`, `engine`, `engine_version` | Fall und Herkunft |
| `store`, `date`, `time`, `currency`, `total_cents`, `tax`, `payment` | wie im Soll |
| `items[]` | wie im Soll, aber statt `source` die **`source_line_ids`** (OCR-Zeilen- oder Wort-IDs) und optional `confidence` (`sicher`, `pruefen`, `unsicher`) |
| `checks[]` | Prüfregeln mit `name`, `outcome` (`passed`, `failed`, `skipped`), Erwartet/Ist, Meldung |
| `status` | `ok` (alle Prüfungen bestanden, „grün“), `needs_review`, `failed` |
| `runtime_ms`, `cost_micro_eur` | Laufzeit, Kosten (Cloud) |
| `debug` | freie Diagnose, wird nicht bewertet |

Prüfregeln (`receipt-core::checks`, Konzept 3.8): `sum`, `tax_per_rate`,
`tax_total`, `tax_arithmetic`, `line_math`, `payment`, `amount_column`,
`item_count`, `plausibility`; dazu `unique_digit_repair` (Reparatur nur bei
genau einer passenden Ziffernverwechslung). „Grün“ heißt: Summenprüfung
bestanden und keine Prüfung gescheitert.

## 4. Export der App (`schemas/export.schema.json`)

`belege.json` im ZIP-Export der App: Belege mit erkanntem Lauf (Ergebnis nach
Abschnitt 3, OCR nach Abschnitt 1), korrigiertem Stand, Positionen (einzeln,
mit Quellzeilen und Kategorie), Kategorien, Regeln und gelerntem Wissen.
Einzelheiten in [APP.md](APP.md#export-import-und-feedback-m4b). Der
Feedback-Export der App liefert einen Fallordner wie oben, mit
`truth.entwurf.json` statt `truth.json`.

## Engine-Schnittstelle
Lokale Engines implementieren `receipt_core::engine::Engine`
(`recognize(&OcrDocument, &EngineContext) -> ReceiptResult`). Cloud- oder
VLM-Engines (ab M5) liefern Ergebnis-JSON; `bench score` bewertet jedes
Ergebnisverzeichnis gleich. Für den Zeilen-Beschrifter aus Konzept 3.10
prüft `items_from_labels` das Grounding: jede Position braucht Quellzeilen,
jede Zeilen-ID höchstens einmal, der Betrag muss in den Zeilen stehen.
