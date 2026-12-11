# Stärkere Stufe: KI als Zeilen-Beschrifter (M5)

Konzept 3.10, Variante C. **Stand M5a: Schnittstelle, Protokoll, Prüfung und
Attrappe. Kein Netz, keine Konten, keine Schlüssel, nichts deployt.** Welche
Infrastruktur dahinter kommt, entscheidet der Besitzer
([ENTSCHEIDUNG-STUFE.md](ENTSCHEIDUNG-STUFE.md)).

## Ablauf

```
lokale Erkennung (Pipeline) ── grün? ──► fertig
        │ nicht grün
        ▼
Freigabe durch den Nutzer? ── nein ──► lokal bleibt (nichts verlässt das Gerät)
        │ ja
        ▼
Anfrage (Rust: baue_anfrage) ──► Beschrifter (Worker / Server / Attrappe)
                                         │ Antwort
                                         ▼
Prüfung (Rust: uebernimm): Grounding + alle Prüfregeln
        ▼
Wahl (Rust: waehle): mehr bestandene Prüfungen gewinnt, Gleichstand → lokal
```

Ein Netz- oder Formatfehler des Beschrifters lässt das lokale Ergebnis
stehen. Wahl und Verstöße stehen in `debug.stufe` des Ergebnisses.

## Protokoll

**Anfrage** (`schemas/stufe-anfrage.schema.json`, `receipt_core::stufe::Anfrage`):
- `zeilen`: nummerierte Bonzeilen `Z1`, `Z2`, … mit Text, Seite, Box und
  den OCR-Zeilen-IDs. **Nur Zonen `positionen` und `summe`**: Kopf
  (Anschrift) und alles nach der Summe (Zahlung, Kartendaten, TSE,
  Kundennummern) bleiben auf dem Gerät.
- `ausschnitte`: Box der Positionszone je Seite; ein Beschrifter mit Bild
  bekommt nur diesen Ausschnitt.
- `summe_cents`: Bonsumme als Hinweis.

**Antwort** (`schemas/stufe-antwort.schema.json`, `receipt_core::stufe::Antwort`):
`modell`, `positionen` mit `type`, `line_ids` (Z-IDs), `name`, `qty`,
`unit`, `unit_price_cents`, `amount_cents`, `tax_code`, optional
`kosten_mikro_eur`.

**Regeln, die der Kern durchsetzt** (`uebernimm`). Ein Verstoß verwirft die
ganze Antwort:
- jede Position nennt mindestens eine Zeile, nur Zeilen aus der Anfrage,
- **jede Zeile höchstens einmal**: zwei gleiche Bonzeilen bleiben zwei
  Positionen, ein Zusammenfassen zu „2 ×“ fällt auf,
- **der Betrag steht in den genannten Zeilen** (Grounding): kein erfundener
  Betrag, keine Position ohne Quellzeile,
- danach laufen dieselben Prüfregeln wie lokal (Summe, MwSt, Menge ×
  Preis, Betragsspalte, …). Es gilt das Ergebnis mit mehr bestandenen
  Prüfungen; eine Stufe mit roter Prüfung gewinnt nie gegen ein lokales
  Ergebnis ohne rote.

Kopf, Summe, MwSt-Tabelle und Zahlung kommen weiter aus der lokalen
Erkennung, nur die Positionen kommen vom Beschrifter.

## Attrappe

`receipt_core::stufe::attrappe` beschriftet die Zeilen so, wie die lokale
Erkennung sie verstanden hat, ohne Netz und ohne Modell. Sie prüft die
Schnittstelle von Anfang bis Ende, kann ein Ergebnis aber nie verbessern. Im
Kern, in der App (`AttrappeBeschrifter`) und in der CI:

```sh
bench anfragen --set testbons/kuenstlich --out stufe --attrappe   # *.anfrage.json, *.antwort.json
bench measure  --set testbons/kuenstlich --engine pipeline --antworten stufe \
               --out messung-stufe --vorher berichte/referenz-pipeline.json --pruefe-regression
python3 tools/schemas/pruefe.py --stufe stufe
```

Die CI zeigt so, dass die Stufe mit Attrappe nichts verschlechtert (heute:
6 Anfragen, 0 übernommen, 1 verworfen, weil die Pipeline dort eine Ziffer
repariert hat, die so nicht in der Zeile steht. Das Grounding lässt das
absichtlich nicht durch).

## Engine-Vergleich ohne Schlüssel in diesem Repo

`bench anfragen` schreibt die Anfragen und `bench measure --antworten`
bewertet beliebige Antworten. Ein echtes Modell lässt sich deshalb später
**außerhalb** dieses Repos fragen, etwa im privaten Repo mit eigenem
Secret: Die Antworten landen als `<fall>.antwort.json` im Ordner und werden
mit derselben Messlatte gemessen. Antworten gehören nie in dieses
öffentliche Repo, wenn sie aus echten Belegen stammen.

## App

`app/lib/stufe/stufe.dart`:
- `Beschrifter` ist die Schnittstelle (später Worker oder Server), heute
  gibt es nur `AttrappeBeschrifter`.
- `StufenDienst` prüft zuerst, ob die Stufe nötig ist, dann die Freigabe,
  ruft dann den Beschrifter und lässt den Kern prüfen und wählen.
- `Verarbeitung` nimmt einen optionalen `StufenDienst`. Die App übergibt
  noch keinen und hat noch keinen Schalter, solange es keinen echten
  Beschrifter gibt.

## Geplante Schnittstelle zum Worker (nicht gebaut)

Nur als Vorschlag für die Entscheidung, noch nicht umgesetzt:

```
POST /v1/beschriften
Authorization: Bearer <Gerätetoken>        # kein Anbieter-Schlüssel in der App
Content-Type: application/json
{ "anfrage": <stufe-anfrage>, "bilder": ["<JPEG der Ausschnitte, base64>"] }

200 → <stufe-antwort>
401 Token ungültig · 402 Kontingent erschöpft · 429 zu viele Anfragen · 5xx Anbieterfehler
```

Der Worker hält den Anbieter-Schlüssel als Secret, prüft das Gerätetoken
und das Kontingent, speichert nichts und reicht die Antwort durch. Prüfung
und Wahl bleiben in der App (Rust-Kern), damit ein fehlerhafter Worker nie
ein Ergebnis verschlechtern kann.
