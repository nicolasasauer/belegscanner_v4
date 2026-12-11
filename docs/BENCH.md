# bench – die Messlatte

`bench` misst, wie gut eine Engine Kassenbons liest: Ergebnisse gegen das
Soll (`truth.json`), Kennzahlen aus Konzept 6, Bericht als JSON, Markdown und
HTML.

## Befehle
```sh
bench engines                                   # eingebaute Engines
bench run     --set S --engine E --out DIR      # Engine auf alle Fälle → DIR/<fall>.json
bench score   --set S --results DIR [--json B.json] [--html B.html] [--markdown B.md]
              [--vorher ALT.json] [--pruefe-regression]
bench measure --set S --engine E --out DIR [--vorher ALT.json] [--pruefe-regression] [--lernen]
              # run + score → DIR/ergebnisse/, DIR/bericht.{json,html,md}
bench holdout --set S [--anteil 0.2] [--schreiben | --pruefen]
bench draft   --fall FALLORDNER [--engine E]    # truth.entwurf.json aus der OCR vorbelegen
```
Aufruf aus dem Repo: `cargo run -p bench -- <befehl> …` (schneller:
`cargo build --release -p bench`, dann `./target/release/bench`).

`score` bewertet **jedes** Ergebnisverzeichnis, das dem Schema
`result.schema.json` folgt, egal ob die Ergebnisse von einer eingebauten
Engine, einer Cloud-Engine oder von Hand stammen. Ein fehlendes Ergebnis
zählt als leer und falsch.

## Zuordnung Soll ↔ Ist
Je Fall werden Soll- und Ist-Positionen als **Multimenge** gepaart
(Hungarian-Verfahren, maximale Anzahl Paare). Ein Paar ist erlaubt, wenn
- der **Betrag exakt** gleich ist,
- der **Typ** gleich ist,
- die **Namen** unscharf passen (normalisierte Levenshtein-Ähnlichkeit ≥ 0,8).

Bei Gleichstand gewinnen ähnlichere Namen, passende Bildstelle und passende
Menge. Zwei gleiche Soll-Positionen brauchen also zwei Ist-Positionen.

## Kennzahlen
| Kennzahl | Definition |
|---|---|
| Positions-Präzision / -Recall / -F1 | Paare / Ist-Positionen, Paare / Soll-Positionen, harmonisches Mittel (über alle Fälle summiert) |
| F1 nur Betrag | wie F1, aber nur der Betrag muss stimmen (Diagnose: trennt Namens- von Betragsfehlern) |
| Menge richtig | Anteil der Paare mit richtiger Menge (Soll ohne Menge = 1) |
| Verschluckte Duplikate | Summe über Gruppen gleicher Soll-Positionen (Typ, Betrag, Name; n ≥ 2) von n − m, m = gepaarte Positionen der Gruppe. Auch `2 × MILCH 2,38` statt zweier Zeilen zählt hier |
| Phantom-Positionen | Ist-Positionen ohne Paar, nach Zone der ersten Quellzeile (Zonenbänder aus dem Soll; ohne Bänder „unbekannt“) |
| Summen-Treffer | `total_cents` exakt |
| MwSt-Treffer | MwSt-Tabelle exakt (Satz, Brutto; Netto und Steuer, wenn im Soll); nur Fälle mit Tabelle im Soll |
| Kopf-Treffer | Markt (normalisiert, Soll in Ist enthalten) und Datum exakt |
| **Bon ohne Korrektur korrekt** | alle Soll-Positionen gepaart, keine Phantome, alle Mengen richtig, Summe, MwSt und Kopf richtig – **Leitkennzahl** |
| Falsch-grün | Anteil **aller** Bons mit `status: ok` (alle Prüfungen bestanden), die trotzdem nicht korrekt sind; muss nahe 0 sein |
| Markier-Treffer | Anteil der nicht korrekten Bons, die die Engine als `needs_review`/`failed` markiert hat |
| Bildstelle richtig | Anteil der Paare, deren Quellzeilen in der Soll-Box liegen (nur wo beides bekannt) |
| Laufzeit, Kosten | Mittel `runtime_ms`, Summe `cost_micro_eur` |

Alle Kennzahlen gibt es für **alle**, **training** und **holdout** sowie je
Merkmal (`tags`).

## Holdout und CI-Regel
- Etwa 20 % der **Gruppen** (Varianten eines Bons gemeinsam) sind Holdout:
  eine Gruppe gehört dazu, wenn FNV-1a(Gruppe) mod 1000 < 200. Die
  Zuordnung hängt nur am Namen, darum wechselt ein Bon nie nachträglich
  zwischen Training und Holdout, wenn das Set wächst. `bench holdout
  --schreiben` setzt das Feld, `--pruefen` prüft es (CI).
- Holdout-Fälle werden **nie** zum Optimieren von Regeln angesehen. Im
  Bericht stehen sie getrennt.
- `--pruefe-regression` vergleicht den **Trainingsteil** mit `--vorher` und
  bricht ab, wenn eine dieser Kennzahlen schlechter wird: Bon ohne Korrektur,
  F1, verschluckte Duplikate, Phantome, Summen-Treffer, falsch-grün.
- Die CI misst `baseline-akt` (Referenz `berichte/referenz.json`),
  `pipeline` (Referenz `berichte/referenz-pipeline.json`) und den Lernlauf
  `pipeline --lernen` (Referenz `berichte/referenz-lernen.json`; siehe
  `docs/PIPELINE.md`, Abschnitt „Lernen“). Wird eine Engine
  besser, im selben PR ihre Referenz aus dem neuen `bericht.json` erneuern.

## HTML-Bericht
Kennzahlen mit Δ zur Vorversion, Phantome je Zone, Kennzahlen je Merkmal,
veränderte Fälle, Liste aller Bons und eine **Ansicht je Bon**: Bild mit
OCR-Zeilen (grau), Soll-Positionen (grün = gefunden, rot = fehlt) und
Phantomen (orange), daneben Soll ↔ Ist mit markierten Unterschieden und den
Prüfungen der Engine.

## Selbsttest der Messlatte
`crates/bench/tests/messlatte.rs` prüft bench an den künstlichen Testbons:
- das Soll als Ergebnis („Orakel“) ergibt überall 100 %, alle Bildstellen
  stimmen, das Soll erfüllt selbst alle Prüfregeln;
- ein entferntes Duplikat erscheint als verschluckt und falsch-grün,
  ein zusammengefasstes Duplikat als verschluckt plus Phantom,
  eine Zahlungszeile als Phantom in Zone „zahlung“;
- falscher Betrag, Summe, Datum werden erkannt; eine Verschlechterung nur
  im Holdout ist keine Regression, im Training schon.

## Grundmessung `baseline-akt`
Erste Engine: der Ansatz des Beleglesers aus auto-kosten-tracker
(`receipt_parser.dart`, `ocr_layout.dart`), übertragen auf Positionen:
Bonzeilen aus Koordinaten (Mitte in der Zeilenhöhe, 20 % Spielraum),
Normalisierung in Zahlenkontexten, Menge × Preis ≈ Betrag zum Zuordnen von
Mengen- und Gewichtszeilen, allgemeine Schlüsselwörter für Summe, Zahlung
und MwSt, Positionstyp über Schlüsselwörter und Vorzeichen. **Nicht**
enthalten (kommt mit der Pipeline in M2): Zonen, Betragsspalte, Grundlinie
mit Schräglage, Seitenüberlappung.

Stand 10.12.2026, künstliche Testbons (24 Bons, je gedruckt und
„fotografiert“, 48 Fälle):

| Kennzahl | alle (48) | training (40) | holdout (8) |
|---|---:|---:|---:|
| Bon ohne Korrektur korrekt | 66,7 % | 65,0 % | 75,0 % |
| Positions-F1 | 0,878 | 0,871 | 0,910 |
| Positions-Präzision | 0,869 | 0,868 | 0,874 |
| Positions-Recall | 0,887 | 0,874 | 0,950 |
| F1 nur Betrag | 0,946 | 0,947 | 0,946 |
| Verschluckte Duplikate | 14 | 14 | 0 |
| Phantom-Positionen | 62 | 51 | 11 |
| Summen-Treffer | 93,8 % | 95,0 % | 87,5 % |
| MwSt-Treffer | 85,4 % | 85,0 % | 87,5 % |
| Kopf-Treffer | 100 % | 100 % | 100 % |
| Falsch-grün | 0,0 % | 0,0 % | 0,0 % |
| Markier-Treffer | 100 % | 100 % | 100 % |

| Merkmal | Fälle | Bon ohne Korrektur | F1 | Phantome | verschluckt |
|---|---:|---:|---:|---:|---:|
| gedruckt (`flach`) | 24 | 75,0 % | 0,969 | 15 | 0 |
| fotografiert (`foto`) | 24 | 58,3 % | 0,783 | 47 | 14 |
| mehrseitig | 12 | 0,0 % | 0,813 | 48 | 6 |
| gleiche Artikel mehrfach | 36 | 61,1 % | 0,872 | 57 | 14 |

Alle 18 gedruckten **einseitigen** Bons liest die Grundlinie richtig. Die
Fehler kommen aus den „fotografierten“ Varianten und aus mehrseitigen Bons:
- **Schräglage:** Bei 2–3° Drehung rutscht die Zeilenbildung über die
  Zeilen; Namen landen beim Preis der Nachbarzeile (Konzept 2, „Artikel
  falsch zugeordnet“). Die Summenprüfung bleibt dabei oft grün, weil sich nur
  die Zuordnung verschiebt; die MwSt-Prüfungen fangen es ab.
- **Mehrseitig:** Die Überlappung wird doppelt gelesen (Phantome in der
  Positionszone).
- Falsch-grün bleibt bei 0 %, weil gescheiterte Prüfungen den Bon markieren.

Wichtig für die Einordnung: Der Belegleser im Auto Tracker liest
**Tankbelege** (Menge, Preis, Betrag, Datum) und liegt dort laut Besitzer
praktisch nie falsch. Die Messung hier betrifft eine andere Aufgabe
(viele Positionen je Bon) und sagt nichts gegen den Auto Tracker aus. Die
künstlichen Bons messen die Messlatte und grobe Fehlerbilder; belastbare
Zahlen kommen erst aus dem echten Set (mit echtem ML Kit).
