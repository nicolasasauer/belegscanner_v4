# Positions-Pipeline (M2)

Engine `pipeline` in `crates/receipt-core/src/pipeline/`, umgesetzt nach
Konzept 3.1 bis 3.8. Die App ruft sie über `crates/receipt-bridge` mit der
ML-Kit-Aufzeichnung auf; `bench` misst sie auf denselben Daten.

## Stufen

| Stufe | Konzept | Umsetzung |
|---|---|---|
| Zeilen | 3.3 | Jede ML-Kit-Zeile wird mit ihrem Winkel entzerrt. Ein Teil gehört zu einer Bonzeile, wenn er auf der verlängerten Grundlinie liegt (Abstand ≤ halbe Schrifthöhe). Teile, die sich waagerecht überlappen, kommen nie in dieselbe Zeile, deshalb werden gleich aussehende Zeilen nie verschmolzen. |
| Überlappung | 3.1 | Die längste Folge (≥ 2 Zeilen), die am Ende von Seite n und am Anfang von Seite n+1 gleich ist, zählt nur einmal. Eine einzelne gleiche Zeile reicht nicht, sie kann ein zweimal gekaufter Artikel sein. Die Zahl landet in `receipt_file.overlap_prev_lines`. |
| Betragsspalte | 3.4 | Je Seite die rechte Kante, an der die meisten Beträge enden (Toleranz 4 % der Breite). Ein Betrag außerhalb der Spalte wird höchstens eine Position mit Konfidenz „prüfen“. |
| Zonen | 3.5 | Der Kopf reicht bis vor die erste Zeile mit einem Betrag in der Spalte; Mengenzeilen direkt darüber gehören schon zu den Positionen. Die Positionszone reicht bis zur **letzten** Summenzeile vor der Zahlung. Danach kommen Zahlung, MwSt und Fuß. Was außerhalb der Positionszone steht, ist nie eine Position: Kartenbeleg, MwSt-Tabelle und Bonnummer fallen damit ohne Ausschlussliste weg. |
| Zeilentyp | 3.6 | Jede Zeile bekommt genau einen Typ (`ARTIKEL`, `RABATT`, `PFAND`, `STORNO`, `GEBUEHR`, `MENGE_DETAIL`, `GEWICHT_DETAIL`, `NAME_FORTSETZUNG`, `ZWISCHENSUMME`, `SUMME`, `ZAHLUNG`, `MWST`, `KOPF`, `FUSS`, `RAUSCHEN`) und eine Begründung. Schlüsselwörter entscheiden nur noch den Typ innerhalb der Zone. |
| Positionen | 3.7 | Mengen- und Gewichtszeilen ergänzen die Nachbarposition, bei der Menge × Einzelpreis = Betrag aufgeht. Passen beide Nachbarn, entscheidet die Richtung, die auf diesem Bon sonst eindeutig ist (über oder unter dem Artikel). Identität = Quellzeilen, nie Name oder Preis. |
| Prüfungen | 3.8 | `checks::run_all` mit allen Beträgen der Spalte. Die Ziffernreparatur greift nur, wenn sie **eindeutig** ist: (a) in der Mengenzeile, wenn danach Menge × Preis exakt den Betrag ergibt, (b) im Betrag, wenn er so exakt Menge × Preis wird, (c) über die Summe, wenn eine zweite Rechnung (MwSt oder Zahlung) sie bestätigt und keine Prüfung neu scheitert. Reparierte Positionen werden als „prüfen“ markiert. |
| Konfidenz | 3.8 | Eine Position in einer gescheiterten Prüfung ist **unsicher**; scheitert die Summenprüfung, sind alle übrigen Positionen „prüfen“. Zusätzlich zählt die OCR-Konfidenz der **Namenswörter**: unter 0,75 unsicher, unter 0,85 prüfen. Zahlen zählen dafür nicht, weil die Rechnungen sie absichern. Status `ok` gibt es nur, wenn alle Prüfungen grün sind und keine Position unsicher ist. |

Die Zwischendaten stehen in `debug` des Ergebnisses (`zeilen` mit Zone,
Typ und Grund, `spalten`, `ueberlappung`, Reparaturen). Die App speichert
sie in `extraction.lines_json`, `columns_json` und `field_confidence_json`.

## Messung (künstliche Testbons)

| Kennzahl (Training, 40 Bons) | baseline-akt | pipeline |
|---|---|---|
| Bon ohne Korrektur korrekt | 65,0 % | **97,5 %** |
| Positions-F1 | 0,871 | **0,997** |
| Verschluckte Duplikate | 14 | **0** |
| Phantom-Positionen | 51 | **1** |
| Summen-Treffer | 95,0 % | **100 %** |
| MwSt-Treffer | 85,0 % | **100 %** |
| Falsch-grün | 0,0 % | 0,0 % |
| Markier-Treffer | 100 % | 100 % |

Holdout (8 Bons, nur berichtet): Bon ohne Korrektur 87,5 %, F1 0,994,
falsch-grün 0 %.

Im Training bleibt ein Fehler übrig: Ein OCR-Lesefehler im Namen („FIS“
statt „EIS“) lässt sich nicht nachrechnen. Die Position ist aber über die
Wortkonfidenz als unsicher markiert, der Bon landet in „Braucht Blick“. Das
Artikel-Wörterbuch (3.9, M3) soll solche Fälle später beheben.

Die künstlichen Testbons sind gutmütiger als echte. Aussagekräftig wird die
Messung erst mit dem echten Set im privaten Repo `belegscanner-testbons`.

## CI

Der Job **Messung** misst beide Engines. Die Pipeline wird gegen
`berichte/referenz-pipeline.json` auf Verschlechterung des Trainingsteils
geprüft, `baseline-akt` weiter gegen `berichte/referenz.json`. Wird die
Pipeline besser, im selben PR `berichte/referenz-pipeline.json` aus
`messung-pipeline/bericht.json` erneuern und die Kennzahlen im PR nennen.

## Lernen aus Korrekturen (M3, Konzept 3.9)

`crates/receipt-core/src/lernen.rs` beschreibt das Wissen der App als reine
Datenstruktur (`Wissen`, als JSON gespeichert):

- **Artikel-Wörterbuch** je Kette (Schlüssel: die ersten zwei Wörter des
  Marktnamens). Es bildet den OCR-Rohnamen auf den bestätigten Namen ab.
  Unbekannte Namen werden nur umbenannt, wenn **genau ein** bekannter Name
  passt:
  - gleich nach Normalisierung,
  - eine einzelne typische Verwechslung (E↔F, I↔l, O↔0 …),
  - oder Ähnlichkeit ≥ 0,85 mit Abstand zum nächsten Kandidaten.

  **Zahlen im Namen werden nie unscharf geändert**: „MILCH 1,5 %“ ist ein
  anderes Produkt als „MILCH 3,5 %“. Umbenannte Positionen sind mindestens
  „prüfen“. War eine Position nur wegen eines unsicheren Namens unsicher, wird
  sie durch einen eindeutigen Treffer „prüfen“.
- **Händler-Vorlage** je Kette. Sie zählt bestätigte Bons, merkt sich Zeilen,
  die der Nutzer als „kein Artikel“ markiert hat, und die Richtung der
  Mengenzeilen. Wirksam ist sie erst ab 3 bestätigten Bons, und auch dann nur
  als Ausgangswert.
- `erkenne_mit_wissen`: Die erste Erkennung findet die Kette. Ist ihre
  Vorlage aktiv, folgt eine zweite Erkennung mit Vorlage, danach greift das
  Wörterbuch (Diagnose in `debug.woerterbuch`). `pruefe_neu` rechnet nach
  einer Korrektur alle Prüfungen und den Status neu. `Wissen::lerne` lernt aus
  „erkannt“ und „bestätigt“; Paare entstehen über die Quellzeilen.
- Die Brücke bietet dafür `erkenne_mit_wissen`, `pruefe` und `lerne` an
  (JSON rein, JSON raus).

**Messung:** `bench measure --lernen` simuliert die Nutzung. Jeder Fall wird
mit dem Wissen erkannt, das aus den Soll-Daten **früherer Trainingsgruppen**
gelernt wurde, so als hätte der Nutzer diese Bons korrigiert und bestätigt.
Gelernt wird nie aus derselben Gruppe, also nicht vom gleichen Bon in anderer
Aufnahme, und nie aus dem Holdout.

| Kennzahl (Training) | pipeline | pipeline mit Lernen |
|---|---|---|
| Bon ohne Korrektur korrekt | 97,5 % | **100 %** |
| Positions-F1 | 0,997 | **1,000** |
| Phantom-Positionen | 1 | **0** |
| Falsch-grün | 0 % | 0 % |

Der eine Rest aus M2 („FIS“ statt „EIS“) wird über das Wörterbuch behoben.
Die CI prüft den Lernlauf gegen `berichte/referenz-lernen.json`.
