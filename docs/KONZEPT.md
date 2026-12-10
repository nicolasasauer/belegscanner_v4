# Belegscanner neu: Konzept v2, ausgerichtet auf genaue Positionen und Korrektur-UI

*Überarbeitet nach der Antwort des Besitzers. Diese Fassung ersetzt die erste: Abschnitte 2 bis 6 sind neu oder stark erweitert, Recherche und Varianten sind gekürzt übernommen. Weiterhin nur Konzept, kein Code. belegscanner_mobile konnte ich nicht lesen.*

---

## 0. Ausgangslage in einem Satz
Seit v1 sind die Anforderungen dieselben, nur die **Positionserkennung** war nie verlässlich: Artikel fehlten, waren falsch zugeordnet, standen doppelt da, Kopf- oder Zahlungszeilen landeten als Artikel, und zweimal gekaufte Artikel wurden verschluckt. Dazu kam eine Oberfläche, die nicht professionell wirkte. **Das neue Konzept setzt deshalb nicht auf ein besseres Modell, sondern auf eine nachprüfbare Positions-Pipeline mit festen Regeln, die sich selbst kontrollieren und Fehler sichtbar machen, eine schnelle Korrektur am Bild und eine Messlatte, die jede Änderung misst.**

---

## 1. TL;DR
1. **Erkennung über das Layout statt über Textzeilen:** Erst Zonen bestimmen (Kopf, Positionen, Summenblock, Zahlung, MwSt-Tabelle, Fuß/TSE), dann die Spalten (Betrag, Steuerkennzeichen, Menge). Jede Zeile bekommt einen **Zeilentyp**. Nur Zeilen vom Typ ARTIKEL, RABATT, PFAND, STORNO oder GEBÜHR werden Positionen.
2. **Eine Regel, die doppelte und verschluckte Artikel abfängt:** Jeder Betrag in der Betragsspalte der Positionszone gehört **zu genau einer Position**. Bleibt einer übrig, fehlt eine Position. Ist einer doppelt vergeben, ist eine Position doppelt. Positionen werden **nie** über Name und Preis entdoppelt, die Identität ist die Stelle im Bild.
3. **Selbstprüfung mit mehreren unabhängigen Rechnungen:** Σ Positionen = Summe; Σ je Steuerkennzeichen = MwSt-Brutto je Satz (das **zeigt sogar, welche Gruppe falsch ist**); Menge × Einzelpreis = Betrag; Gegeben − Rückgeld = Summe. Jedes Feld bekommt eine Konfidenz, Abweichungen werden markiert und nie still gespeichert.
4. **Ein KI-Modell (wenn überhaupt) beschriftet und verknüpft nur OCR-Zeilen über ihre IDs**, statt Positionen frei zu erfinden. Halluzinationen und das Zusammenfassen gleicher Artikel sind damit ausgeschlossen.
5. **Korrektur am Bild:** Positionen und Bildstelle sind gekoppelt. Antippen, Zeile teilen und zusammenführen, „ist kein Artikel“, „fehlt, hier im Bild“. Jede Korrektur lehrt **Händler-Vorlagen** und ein **Artikel-Wörterbuch**.
6. **Messlatte und Benchmark-Werkzeug ab Meilenstein 0:** Positions-F1 (mit Zählung von Duplikaten), Summen-Treffer und „Bon ohne Korrektur korrekt“ in %. Die CI misst bei jeder Änderung.
7. **Oberfläche:** Designsystem ab Tag 1 (Material 3, Tokens, Komponentenkatalog, Golden-Tests in hell, dunkel und großer Schrift). Feste Layouts ohne Sprünge, Tippflächen ≥ 48 dp.
8. **Variante:** weiter **C, „lokal zuerst, Server oder Cloud lassen sich anschließen“**. Der Genauigkeitsgewinn kommt aber vor allem aus Punkt 1 bis 4 und gilt in jeder Variante.

---

## 2. Die Fehlerbilder des Besitzers und ihre Ursachen in den Vorgängern

| Fehlerbild | Gefundene Ursache in Code und Commits |
|---|---|
| **Artikel falsch zugeordnet** (Name zum falschen Preis) | ML Kit liefert zweispaltige Bons als getrennte Blöcke (erst alle Namen, dann alle Preise; v1 „scrambled dm“, BELEGE-RECHERCHE). Zeilen wurden mit einem festen Y-Korridor gebildet (v1: 20 px), der bei schrägen oder gewölbten Bons über die Zeilen rutscht. Opus und Fable mussten nachträglich „skew-aware row grouping“ und „Preis muss am rechten Rand stehen“ einbauen |
| **Falsche Angaben als Artikel** | Ausschluss über Schlüsselwörter: Substring-Treffer („Tageskarte“ passte auf „karte“), OCR-Varianten („DI CUI 1VA“, „TOIALE“), MwSt-Tabelle, Kartenbeleg mit wiederholtem Betrag, TSE-Zeitstempel, Payback-Zeilen, Rechnungsnummer als 1423,05. Jede Kette bekam eine neue Ausschlussregel, es gab keine Zonen |
| **Artikel mehrfach erkannt** | Mehrseitige Bons: Überlappung zwischen Foto 1 und 2 wird doppelt gelesen. Die Mengenzeile („2 x 1,29“) wird zusätzlich zur Artikelzeile zur Position. Der Summen-Echo-Betrag wird zum Artikel |
| **Zweimal gekaufter Artikel verschluckt** | Filter, die gleiche Beträge entfernen (Opus `_drop_total_echoes`: „drop every line equal to the total when two or more exist“). Zeilenbildung, die zwei gleich aussehende Zeilen in einem Korridor zusammenlegt. Daten nach Name gruppiert. Und VLMs fassen gleiche Zeilen gern zusammen |
| **Summe falsch** | Doppelt hohe Summenschrift („11,47“ als „1.47“, v3). Zwischensumme und Zahlbetrag nach Rabatt verwechselt (Müller 60,94 gegen 60,34, Opus). Größter Betrag als Notlösung (v1) |
| **Oberfläche** | Detailansicht als BottomSheet (v1), Abgleich am Rand, keine Kopplung zwischen Bildstelle und Position, Korrektur nur über Dialoge. In v3 verbessert, aber ohne Designsystem und ohne Bildmarkierung |

**Folgerung:** Die Fehler sind **strukturell** (Zeilen, Zonen, Identität). Mehr Schlüsselwörter oder ein stärkeres Text-LLM helfen nicht. Es braucht ein Modell des Bons und Regeln, die sich gegenseitig prüfen.

---

## 3. Positions-Pipeline (Kern des Konzepts)

Jede Stufe liefert nachvollziehbare Zwischendaten. Gespeichert werden sie pro Erkennungslauf, damit sich Diagnose, Korrektur-UI und Messlatte darauf stützen können.

### 3.1 Bild
- **ML Kit Document Scanner** (Kanten, Entzerren, Flecken entfernen) erzeugt das Arbeitsbild. **Das Original wird unverändert zusätzlich gespeichert.**
- Lange Bons haben mehrere Seiten. Die **Überlappung** zwischen zwei Seiten wird erkannt (gleiche Folge von OCR-Zeilen am Ende von Seite n und am Anfang von Seite n+1) und nur einmal gezählt. So entsteht keine doppelte Position.
- **Drehung:** Aus dem Winkel der Textzeilen werden 0°, 90°, 180° oder 270° bestimmt. Den Restwinkel rechnet die Zeilenbildung heraus.

### 3.2 OCR mit Geometrie
- ML Kit Text Recognition v2 auf **Element-Ebene** (Wörter mit Box, soweit verfügbar mit Konfidenz und Winkel), nicht nur auf Zeilentext.
- Normalisierung typischer Lesefehler **nur in Zahlenkontexten**: „45, 03“ → 45,03; O/0, l/1/I; `1,50-` → −1,50; `71,77A` wird zu Betrag plus Kennzeichen getrennt. Die Liste stammt aus auto-kosten-tracker und v3.

### 3.3 Zeilen bilden
- Wörter werden zu Zeilen über die **Grundlinie mit Schräglage**: Durch die Betragsspalte wird eine Gerade bzw. leichte Kurve gelegt, Wörter werden der nächsten Grundlinie zugeordnet. Kein fester Y-Korridor.
- **Zwei Zeilen werden nie verschmolzen, nur weil sie gleich aussehen.** Zeilen mit unterschiedlicher Grundlinie bleiben getrennt, auch bei identischem Text.

### 3.4 Spalten erkennen
- Rechtsbündige Beträge bilden die **Betragsspalte** (Häufung der rechten Kanten von Beträgen). Rechts davon steht oft die **Steuerkennzeichen-Spalte** (A/B, 1/2, `*`, Einzelbuchstaben). Links eventuell **Menge** oder **Artikelnummer**.
- Ein Betrag zählt nur dann als Positionsbetrag, wenn er in der Betragsspalte steht. Mengen- und Größenangaben im Namen („1,5L“, „500g“, „3er“) sind damit kein Preis mehr.

### 3.5 Zonen
- **Kopf:** von oben bis vor die erste Zeile mit Betrag in der Betragsspalte (Name, Anschrift, Öffnungszeiten, Begrüßung, Steuernummer).
- **Positionszone:** bis zur **letzten** Summenzeile vor der Zahlung (SUMME, ZU ZAHLEN, TOTAL, GESAMT, große Schrift). Zwischensummen sind Marker darin, keine Positionen. Rabatte und Coupons, die nach einer Zwischensumme stehen, gehören weiter dazu.
- **Zahlung:** Bar/Gegeben/Rückgeld, EC/Karte, Gutschein.
- **MwSt-Tabelle:** Kopfzeile oder Zeilen mit Satz in % und zwei bis drei Beträgen (Netto, Steuer, Brutto).
- **Fuß:** Kartenbeleg (Terminal-ID, maskierte PAN, Genehmigungsnummer), TSE-Block (Seriennummer, Signatur, ISO-Zeitstempel), Payback/Bonus, Werbetext, Barcode.
- **Alles außerhalb der Positionszone ist nie eine Position.** Das ersetzt die meisten Ausschlusslisten. Schlüsselwörter dienen nur noch als Hinweis für die Grenzen.

### 3.6 Zeilentyp je Zeile
Jede Zeile bekommt genau einen Typ, mit Begründung (Merkmale) und Konfidenz:

| Typ | Erkennungsmerkmale (Beispiele) | Wird zu |
|---|---|---|
| ARTIKEL | Text links, Betrag in der Betragsspalte, optional Steuerkennzeichen | Position (+) |
| MENGE_DETAIL | `2 x 1,29`, `2 Stk x 0,99`, `3 * 0,25` (eigene Zeile, über oder unter dem Artikel) | ergänzt Menge und Einzelpreis der Nachbarposition, keine eigene Position |
| GEWICHT_DETAIL | `0,456 kg x 2,99 EUR/kg` | ergänzt Menge (kg) und Einzelpreis |
| NAME_FORTSETZUNG | Text ohne Betrag direkt über oder unter einem Artikel, gleich eingerückt | wird an den Namen gehängt |
| RABATT / COUPON | negativer Betrag oder `-` am Ende, „Rabatt, Preisvorteil, Coupon, Aktion, Nachlass“ | eigene Position (−), mit Verweis auf den Bezugsartikel, wenn er direkt darüber steht |
| PFAND / LEERGUT | „Pfand, Einweg, Mehrweg, Leergut, Pfandbon“ | Position (+ oder −) |
| STORNO | „Storno“, oder Betrag = −(Betrag einer früheren Position) mit gleichem Namen | Position (−) mit Verweis auf die stornierte. Beide bleiben sichtbar, ihre Summe ist 0 |
| GEBÜHR | „Tüte“, „Servicegebühr“ | Position (+) |
| ZWISCHENSUMME / SUMME / ZAHLUNG / RÜCKGELD / MWST / KARTE / TSE / BONUS / KOPF / FUSS / RAUSCHEN | wie in den Zonen | Prüfwerte oder ignoriert |

Die Zuordnung ist zuerst regelbasiert, nach Zonen und Spalten. Später lässt sich ein kleines lernendes Modell aus den Korrekturen hinzunehmen (Merkmale: Zone, Spalte, Vorzeichen, Schlüsselwörter, Händler-Vorlage).

### 3.7 Gleiche Artikel zweimal: festgelegtes Verhalten
- **Identität einer Position = ihre Quellzeile(n) im Bild** (Seite, Zeilen-ID), nicht Name und Preis. Zwei gleiche Zeilen ergeben **zwei Positionen**. Es wird nirgends entdoppelt, gruppiert oder nach Name gesammelt.
- `2 x 1,29` / `2,58` ergibt **eine Position mit Menge 2**, so wie der Bon es druckt.
- Darstellung: Die Liste zeigt die Positionen **wie auf dem Bon**. Ein Schalter „gleiche zusammenfassen“ ist nur eine Ansicht, die Daten bleiben einzeln (siehe offene Frage 3).
- **Betragsspalten-Regel (die wichtigste Prüfung):** Jeder Betrag in der Betragsspalte der Positionszone ist genau einer Position zugeordnet. Ein Betrag ohne Position heißt „Position fehlt?“ und wird markiert. Ein Betrag, der zweimal verwendet wird, heißt „Position doppelt?“ und wird markiert.
- Wo der Bon „Anzahl Artikel: n“ oder „Positionen: n“ druckt, wird die Anzahl gegengeprüft.
- **Regressionstest:** Das Golden Set enthält absichtlich mindestens 10 Bons mit gleichen Artikeln untereinander, mit Mengenzeile und mit Storno.

### 3.8 Selbstprüfung (Prüfregeln)
| Prüfung | Formel | Wenn sie scheitert |
|---|---|---|
| Summe | Σ Positionen (mit Vorzeichen) = Bonsumme | Differenz in der Abgleich-Karte, Suche nach der Ursache (unten) |
| **MwSt je Satz** | Σ Positionen mit Kennzeichen A = Brutto 19 %, mit B = Brutto 7 % | **zeigt die fehlerhafte Gruppe** (z. B. „Fehler bei 7 %-Artikeln“) |
| MwSt rechnerisch | Netto + Steuer = Brutto, Steuer ≈ Netto × Satz | Prüft die gelesene MwSt-Tabelle selbst |
| Zeilenrechnung | Menge × Einzelpreis = Betrag | Warnsymbol an der Position |
| Zahlung | Zahlbetrag = Summe (− Gutschein); Gegeben − Rückgeld = Summe; Kartenbetrag = Summe | bestätigt bzw. widerlegt die Summe (wie in v3) |
| Betragsspalte | jeder Betrag genau einmal (3.7) | „fehlt?“ bzw. „doppelt?“ an der Bildstelle |
| Plausibilität | Datum nicht in der Zukunft, Preise in einem sinnvollen Bereich, Rabatt nicht größer als der Artikel | Feld gelb |

**Reparatur nur, wenn sie eindeutig ist** (wie in v3): Schließt genau eine Ziffernverwechslung (6↔8, 3↔8, 5↔6, 0↔8, 1↔7) die Differenz und bestätigen das andere Rechnungen, wird sie korrigiert und markiert. Ist das mehrdeutig, wird nichts geändert und das Problem sichtbar gemacht.

**Konfidenz je Feld** (Markt, Datum, Summe, je Position: Name, Menge, Betrag, Typ) setzt sich zusammen aus OCR-Konfidenz, Typ-Begründung und der Frage, ob das Feld in einer bestandenen Prüfung steckt. Es gibt drei Stufen: **sicher** (keine Markierung), **prüfen** (dezenter Punkt), **unsicher** (Feld hervorgehoben, Beleg im Filter „Braucht Blick“). **Ein Beleg mit gescheiterter Prüfung gilt nie als „fertig“.**

### 3.9 Lernen aus Korrekturen
- **Händler-Vorlage** pro Kette oder Filiale, automatisch aus bestätigten Belegen: Lage der Betragsspalte (relativ), verwendete Steuerkennzeichen, Mengenformat (über oder unter dem Artikel), Markierungen für Zonenanfang und -ende, kettentypische Nicht-Artikel-Zeilen („Lidl Plus Rabatt“ ist RABATT, „Payback Punkte“ ist BONUS). Die Vorlage gibt Ausgangswerte vor, keine harten Regeln. Ab etwa 3 bestätigten Bons ist sie aktiv.
- **Artikel-Wörterbuch** pro Händler: OCR-Rohname → bereinigter Name → Kategorie, mit unscharfer Suche, um OCR-Fehler zu korrigieren („S4T0RN“ → „SATURN“, „BALEA SH.VOL“ → „Balea Shampoo Volumen“). Wächst mit jeder Korrektur.
- **Zeilentyp-Korrekturen** („ist kein Artikel“, „ist Rabatt“) gehen als Beispiele in die Vorlage ein.
- Alles bleibt lokal und erscheint in Export und Import.

### 3.10 Stärkere Stufe (optional, Variante C): KI als Zeilen-Beschrifter
- **Eingabe:** Bildausschnitt der Positionszone plus **nummerierte OCR-Zeilen** (`L12: "MILCH 3,5% 1,19 A"`).
- **Ausgabe nach festem Schema:** Pro Position `{type, line_ids:[12,13], name, qty, unit_price, amount}`. **Jede Zeilen-ID darf höchstens einmal vorkommen.** Beträge müssen in den genannten Zeilen stehen (Grounding). Lesefehler korrigieren ist nur erlaubt, wenn das Bild es zeigt und die Rechnung danach stimmt.
- **Warum so:** Das Modell kann keine Positionen erfinden (jede braucht eine Quellzeile), keine gleichen Zeilen zusammenfassen (jede ID wird verbraucht) und nichts außerhalb der Zone hinzufügen. Danach laufen **dieselben Prüfregeln** wie bei der Pipeline vorher. Es gilt das Ergebnis mit mehr bestandenen Prüfungen.
- **Auslöser:** nur wenn die Prüfung lokal scheitert oder Konfidenzen niedrig sind. Die Cloud wird nur nach Freigabe gefragt.

---

## 4. Korrektur-UI (schnell und angenehm)

**Aufbau der Belegansicht**
- **Oben das Bild** (etwa 45 % Höhe, Zoom, verschiebbar), **unten die Positionen**. Die Trennlinie lässt sich ziehen, die gewählte Aufteilung bleibt gespeichert. Im Querformat und auf Tablets nebeneinander.
- **Kopplung beider Hälften:** Tippt man eine Position an, springt das Bild zur Quellzeile und rahmt sie ein. Beim Scrollen der Liste folgt das Bild. Tippt man eine Zeile im Bild an, wird die Position gewählt. Zeilen ohne Position („Betrag ohne Position“) sind im Bild gestrichelt markiert.
- **Abgleich-Leiste**, fest oben unter dem Bild, immer gleich hoch: `Bon 23,47 · Positionen 23,47 ✓` oder `Differenz −1,29`, dazu „nächstes Problem &gt;“. Bei Abweichung springt sie direkt zur verdächtigen Stelle (Betrag ohne Position, gescheiterte Zeilenrechnung, MwSt-Gruppe).

**Bedienung**
- Antippen einer Position öffnet eine **Bearbeitungszeile direkt in der Liste**, kein Dialog: Name, Menge mit Stepper, Einzelpreis, Betrag, Typ als Segmentauswahl (Artikel, Rabatt, Pfand, Storno, Gebühr), Kategorie. Zahlenfeld mit Komma, „Weiter“ geht zum nächsten Feld.
- **Zeile teilen:** Zwei Artikel stecken in einer Position, man teilt per Ziehen am Bildrahmen oder mit „Teilen“, bei vorgeschlagener Trennstelle. **Zusammenführen:** Mehrfachauswahl, dann „Zusammenführen“, z. B. für Name und Mengenzeile.
- **„Kein Artikel“** per Wischgeste mit Rückgängig. Die App fragt einmal: „Bei [Kette] solche Zeilen immer ausschließen?“
- **„Fehlt“:** Bereich im Bild markieren, OCR für den Ausschnitt, neue Position vorbelegt.
- **Vorzeichen** wechselt per Antippen (für Rabatt und Pfand).
- Bei jeder Änderung rechnen Abgleich und Markierungen sofort neu.
- **Fertig/Geprüft** speichert, lernt Vorlage und Wörterbuch und springt zum nächsten Beleg in „Braucht Blick“.
- Es wird automatisch gespeichert, mit Verlauf und Rückgängig (aus v3).

**Liste**
- Karten mit fester Höhe: Markt, Datum, Summe (gleich breite Ziffern), Status-Symbol. Die Höhe ändert sich nicht, wenn sich der Status ändert (wird gelesen → fertig).
- Filter oben: Alle · Braucht Blick (Zahl) · Diesen Monat. Volltextsuche über Markt, Artikel und OCR-Text.

---

## 5. Gestaltung und Qualität der Oberfläche

- **Designsystem ab Meilenstein 1:** Material 3 mit eigenem `ColorScheme` (neutral, ein Akzent, Statusfarben nur für Status), Typo-Skala mit **gleich breiten Ziffern** für Beträge, 4/8-dp-Raster, einheitliche Radien und Höhen, Komponentenbibliothek (Betrag, Statuschip, Abgleich-Leiste, Positionszeile, Bildbetrachter, Leerzustand, Fehlerzustand). Tokens zentral, keine Einzelwerte in Screens.
- **Ruhe und Stabilität:**
  - feste Höhen für Zeilen und Leisten
  - Platzhalter in Endgröße, nicht nur Spinner
  - keine Layoutsprünge, wenn Daten nachladen
  - Bedienelemente bleiben an ihrem Ort, die Tastatur verdeckt keine Eingabe
  - Animationen ≤ 200 ms, nur für Übergänge
  - Pop-ups nur für Löschen, sonst Snackbar mit Rückgängig
- **Tippflächen ≥ 48 dp**, Daumenzone unten für die Hauptaktionen (Scannen, Fertig, Nächstes Problem).
- **Gestaltungsregeln aus auto-kosten-tracker übernehmen:** zurückhaltend, keine KI-Klischees, nichts abgeschnitten, keine Einheiten-Umbrüche, kurze sachliche Texte.
- **Absicherung:** **Golden-Tests** jeder Komponente und jedes Screens in hell, dunkel und bei Schriftgröße 1,0, 1,3 und 2,0 auf Handybreite. Screenshot-Lauf im Emulator in der CI (wie in v3). Widgetbook bzw. Komponentenkatalog als Referenz. Ein Test für TalkBack-Beschriftungen.

---

## 6. Messlatte und Benchmark-Werkzeug

**Golden Set**
- 60 bis 80 echte Bons, anonymisiert (Kartennummer, TA-Nummer, Kundennummer, Payback-Nummer und Namen in Bild **und** OCR-JSON geschwärzt). Das Set liegt in einem **privaten** Repo.
- Pflichtanteile: je mindestens 10 Bons mit **gleichen Artikeln mehrfach**, Mengen- oder Gewichtszeilen, Rabatt oder Coupon, Pfand oder Leergut. Mindestens 5 mit Storno, 5 mehrseitige, 5 stark zerknitterte oder verblasste, 5 aus dem Ausland, 5 E-Bon-PDFs.
- Ketten: REWE, EDEKA, Aldi, Lidl, Kaufland, Penny, Netto, dm, Rossmann, Müller, Tankstellen, Gastronomie, Bau- und Möbelhaus, Apotheke.
- **Soll-Ergebnis** (`truth.json`): Markt, Datum, Summe, MwSt-Tabelle, Positionen (Typ, Name, Menge, Einzelpreis, Betrag, Quellzeile im Bild). Als Hilfe beim Erfassen dient die Korrektur-UI selbst („als Wahrheit exportieren“).
- **Holdout:** 20 % des Sets werden nie zum Optimieren von Regeln benutzt.

**Kennzahlen pro Engine und Version**

| Kennzahl | Definition |
|---|---|
| Positions-Präzision, -Recall, -F1 | Zuordnung Soll ↔ Ist als **Multimenge** (Hungarian-Matching; Betrag exakt, Typ gleich, Name unscharf ≥ 0,8). Doppelte Artikel zählen also doppelt |
| Verschluckte Duplikate | Soll hat n gleiche Positionen, Ist hat weniger |
| Phantom-Positionen | Ist-Positionen ohne Soll-Gegenstück, nach Zone (Kopf, Zahlung, MwSt, Fuß) |
| Summen-Treffer | Summe exakt |
| MwSt-Treffer | Tabelle exakt |
| Kopf-Treffer | Markt und Datum exakt |
| **Bon ohne Korrektur korrekt (%)** | alle Felder und Positionen stimmen; **Leitkennzahl** |
| Falsch-grün (%) | Prüfung bestanden, Ergebnis aber falsch; muss nahe 0 sein, sonst taugt die Selbstprüfung nichts |
| Markier-Treffer | Anteil echter Fehler, die als „prüfen“ oder „unsicher“ markiert waren |
| Laufzeit und Kosten | pro Bon |

**Werkzeug (Teil des MVP, Meilenstein 0)**
- `bench` als Befehlszeilenwerkzeug: Golden Set (Bilder plus aufgezeichnete ML-Kit-Ausgaben) gegen eine Engine laufen lassen. Ergebnis als JSON und HTML-Bericht mit Vergleich zur Vorversion und **Ansicht pro Bon** (Bild, Soll, Ist, Unterschiede markiert).
- **CI-Regel:** Parser- und Regeländerungen dürfen die Kennzahlen auf dem Trainingsteil nicht verschlechtern, der Holdout-Wert wird nur berichtet.
- ML-Kit-Ausgaben werden einmal im Emulator oder auf dem Gerät aufgezeichnet (Methode aus v3 und auto-kosten-tracker), damit die CI ohne Gerät messen kann. Gelegentlich läuft das Ganze im Emulator, um ML-Kit-Updates zu erkennen.
- **Feedback aus der App** („Erkennung melden“, aus v3) erzeugt einen neuen Golden-Fall.

**Zielwerte (Vorschlag, nach M0 kalibrieren):**
- Lokal: Positions-F1 ≥ 0,95, Summen-Treffer ≥ 98 %, Bon ohne Korrektur ≥ 70 %, falsch-grün ≤ 1 %.
- Mit stärkerer Stufe: Bon ohne Korrektur ≥ 90 %.

---

## 7. Varianten (kurz) und Empfehlung

Gemeinsam ist allen Varianten: Flutter, Drift (SQLite mit FTS5), WorkManager-Queue, Document Scanner, ML Kit, die **Pipeline aus Abschnitt 3**, die Korrektur-UI und die Messlatte.

| | A: rein auf dem Gerät | B: plus Heimserver | C: lokal zuerst, Stufe anschließbar (empfohlen) |
|---|---|---|---|
| Stärkere Stufe | eventuell Gemma 4 E2B mit Bild (LiteRT-LM, ~2,6 GB, ≥ 6 GB RAM, unerprobt) | VLM (Qwen2.5-VL/Qwen3-VL 3–8B) über llama.cpp/Ollama, dazu RapidOCR/PaddleOCR-VL; Pi 5 vermutlich 1–4 min pro Bon, Mini-PC mit GPU schneller | Adapter: Heimserver **oder** eigener **Cloudflare Worker** (Schlüssel im Worker, Token pro Gerät) vor Gemini Flash, Mistral OCR oder Workers AI |
| Genauigkeit (Bon ohne Korrektur, Schätzung) | 65–75 % (Pipeline) | 80–90 % | 85–95 % |
| Datenschutz | maximal | sehr gut | Standard lokal, Cloud nur nach Freigabe |
| Aufwand | mittel | hoch (Betrieb) | mittel bis hoch, stufenweise |
| Risiko | Long Tail bleibt | Server aus oder langsam | Anbieter wechseln (Adapter und Messlatte fangen das ab) |

**Empfehlung C.** Gebaut wird zuerst die Pipeline (sie bringt den größten Gewinn und gilt für alle Varianten), danach der Cloudflare Worker als kleine, gut messbare Stufe. Der Heimserver kommt nur, wenn die Cloud ausgeschlossen ist. **Option Rust-Kern:** Pipeline und Prüfregeln einmal in Rust, eingebunden über flutter_rust_bridge (App), WASM (Worker) und nativ (Server). Das ersetzt die Dreifachpflege Dart/Python/JS aus v3. Lohnt sich vor allem, wenn auch Worker oder Server die Prüfregeln brauchen.

**Recherche-Eckdaten (unverändert gegenüber v1 des Konzepts):**
- Gemini Nano taugt nicht für Positionen (Ausgabe ≤ ~256 Token, nur im Vordergrund, nur Pixel 10).
- PaddleOCR-VL-1.6 (0,9 Mrd. Parameter) führt OCR-Benchmarks an, liefert aber kein Positions-Schema.
- ReceiptBench (ACL 2026): feinjustierte Qwen3-VL-8B sind stark bei Positionen.
- Mistral OCR 3: 2 bis 3 $ pro 1000 Seiten. Gemini Flash: etwa 0,0005 bis 0,001 $ pro Bild (vor einer Entscheidung prüfen).
- Digitaler Kassenbon laut Kabinettsentwurf vom 23.09.2026 ab 01.01.2028 (QR, Link, E-Mail). Händler-PDFs mit Textebene brauchen keine OCR, das Datenmodell sieht `source` = pdf/ebon vor.

---

## 8. MVP

**Rein**
1. **Benchmark-Werkzeug und Golden Set** (M0, vor der App).
2. Erfassung: Document Scanner (Serie, mehrseitig mit Überlappungserkennung), Galerie mit Mehrfachauswahl, Teilen-Ziel. Original unverändert in einem **offenen Ordner** plus Arbeitsbild. SHA-256-Duplikatprüfung, Hinweis „ähnlicher Beleg“.
3. WorkManager-Queue ohne Blockade.
4. Pipeline 3.1 bis 3.9 (lokal), Konfidenz je Feld, Filter „Braucht Blick“.
5. Korrektur-UI aus Abschnitt 4 vollständig (Kopplung zwischen Bild und Position, teilen, zusammenführen, „kein Artikel“, „fehlt“), Lernen in Vorlagen und Wörterbuch.
6. Designsystem und Golden-Tests.
7. Suche (FTS5), Kategorien (hierarchisch, Regeln plus Lernen), Export und Import als ZIP (JSON mit Schema, CSV, Bilder), Feedback-Export.
8. Stufe `cloud` über den Worker (nur bei Freigabe) **oder** `heimserver`, je nach Antwort auf Frage 1.

**Nicht im MVP:** Reisen, Aufteilen, Ausgleich (aus v3, danach übernehmen), Dashboards über eine Monatsübersicht hinaus, Web-UI, Sync und Konten, Gemma auf dem Gerät, Live-OCR in der Kamera, E-Bon-Import per QR oder Link, DATEV, iOS, Umrechnung von Währungen, Play Store.

---

## 9. Datenmodell (Drift/SQLite, Geld in Cent)
- `receipt`: id, created_at, updated_at, deleted_at, source (photo/pdf/ebon), status (queued/processing/needs_review/ok_auto/ok_verified/failed), store_id, store_raw, purchased_at, currency, total_cents, paid_cents, payment_method, active_extraction_id, checks_summary, verified_at, comment, tags, warranty_until
- `receipt_file`: id, receipt_id, uri (offener Ordner), sha256, kind (original/work/photo/pdf), page_no, overlap_prev_lines, rotation, w, h
- `extraction` (pro Lauf, nie überschrieben): id, receipt_id, engine, engine_version, created_at, ocr_json (Wörter mit Box und Konfidenz), lines_json (Zeilen-IDs, Zone, Typ, Begründung), columns_json, checks_json (alle Prüfungen mit Werten), field_confidence_json, cost
- `item`: id, receipt_id, extraction_id, position, **type** (article/discount/coupon/deposit/deposit_return/storno/fee), **source_line_ids** (Identität!), refers_to_item_id (Rabatt/Storno → Artikel), name_raw, name, qty, unit (stk/kg/l), unit_price_cents, amount_cents, tax_code, category_id, category_source, confidence, user_edited
- `tax_line`: receipt_id, code, rate, net, tax, gross
- `store`: id, chain, name, address; `store_profile` (Händler-Vorlage): store_id or chain, price_col_rel_x, tax_codes, qty_layout, zone_markers, non_item_patterns, learned_from_count
- `item_dictionary`: store/chain, raw_norm, clean_name, category_id, hits
- `correction` (Ereignis je Korrektur: Art, vorher, nachher, Zeilen-IDs), dient dem Lernen und als Golden-Kandidat
- `category`, `rule`, `history`, `receipt_fts`

---

## 10. Meilensteine (grob)
*Token für agentische Claude-Code-Arbeit. Den Prozentwert vom Pro-Wochenlimit veröffentlicht Anthropic nicht. Annahme zur Eichung: eine Pro-Woche entspricht etwa 5 bis 10 Mio. Token in agentischen Sitzungen. Die Prozentwerte sind deshalb nur eine Größenordnung.*

| # | Inhalt | Token | ≈ % Pro-Woche |
|---|---|---|---|
| M0 | Golden Set erfassen (Besitzer plus Werkzeug), Schwärzen, truth-Format, **bench** mit HTML-Bericht, Grundmessung v3-Parser gegen 1 Cloud-VLM und 1 lokales VLM, **Entscheidung über die Variante** | 1,5–3 Mio. | 20–60 % |
| M1 | App-Gerüst, **Designsystem und Komponentenkatalog**, Golden-Tests, Erfassung, offene Ablage, Queue, CI (Signatur, R8, Screenshots aus v3) | 3–5 Mio. | 40–100 % |
| M2 | **Pipeline 3.1–3.8** (Zeilen, Spalten, Zonen, Typen, Duplikat-Regeln, Prüfregeln, Konfidenz), gegen bench optimiert | 4–7 Mio. | 50–140 % |
| M3 | **Korrektur-UI** (Kopplung zwischen Bild und Position, teilen, zusammenführen, kein Artikel, fehlt), Vorlagen und Wörterbuch lernen | 3–5 Mio. | 40–100 % |
| M4 | Suche, Kategorien, Export und Import, Feedback-Export | 2–3 Mio. | 25–60 % |
| M5 | Stärkere Stufe (Worker oder Server), KI als Zeilen-Beschrifter mit Prüfregeln, Nachverarbeitung, Engine-Vergleich | 2–4 Mio. | 25–80 % |
| | **Summe MVP** | **≈ 15–27 Mio.** | **mehrere Pro-Wochen** |
| danach | Reisen und Aufteilen aus v3, E-Bon/PDF-Import, Live-Kamera, Play Store | je 1–3 Mio. | |

---

## 11. Offene Fragen an den Besitzer (nach Priorität)
1. **Darf ein Bon das Handy verlassen?** (a) nie, (b) nur zum eigenen Heimserver, (c) auch in die Cloud über einen eigenen Cloudflare Worker, nach Freigabe oder automatisch, wenn die Prüfung scheitert. Davon hängt die Wahl zwischen A, B und C ab.
2. **Verwendungszweck:** Haushaltsbuch und Preisverlauf, Steuer (Werbungskosten, Handwerker, Bericht für den Steuerberater, DATEV), Garantie und Rückgabe, oder alles? Und gehören Reisen und Aufteilen aus v3 dazu? Davon hängen Datenmodell-Prioritäten, Export und das, was nach dem MVP kommt, ab.
3. **Gleiche Artikel:** Sollen sie **wie auf dem Bon** als einzelne Zeilen stehen (Vorschlag, mit Ansicht „zusammenfassen“), oder als eine Position mit Menge 2? Und wie wichtig sind die Positionen gegenüber Kopfdaten und Summe, also müssen auch Restaurant- und Tankbelege Positionen haben?
4. **Golden Set:** Bist du bereit, einmalig 60 bis 80 Bons zu fotografieren und die Soll-Werte in der App zu bestätigen (geschätzt 3 bis 5 Stunden)? Welche Märkte kaufst du überwiegend ein?
5. **Server-Hardware**, falls B oder C mit Server: Pi 5 (8 oder 16 GB) oder Mini-PC mit iGPU/GPU, läuft er dauerhaft, ist Tailscale vorhanden? Ist ein Ergebnis erst nach Minuten oder über Nacht in Ordnung?
6. **Nutzerkreis:** nur du auf einem Gerät, mehrere Geräte oder Familie (Sync), oder später der Play Store? Davon hängen Sync, Konten, Datenschutz-Texte und Limits im Cloud-Proxy ab.

**Quellen** wie in der ersten Fassung: [LiteRT-LM Gemma 4](https://ai.google.dev/edge/litert-lm/models/gemma-4) · [ML Kit Prompt API](https://developers.google.com/ml-kit/genai/prompt/android) · [ML Kit Document Scanner](https://developers.google.com/ml-kit/vision/doc-scanner) · [PaddleOCR-VL](https://arxiv.org/pdf/2510.14528) · [OCR-Modelle 2026](https://www.docsumo.com/blog/best-ocr-models) · [ReceiptBench](https://arxiv.org/abs/2605.22413) · [Gemma 3 auf Pi 5](https://www.kunalganglani.com/blog/gemma-3-raspberry-pi-5-benchmark.md) · [Mistral OCR 3](https://docs.mistral.ai/models/ocr-3-25-12) · [Gemini-Preise](https://ai.google.dev/gemini-api/docs/pricing) · [Workers-AI-Preise](https://developers.cloudflare.com/workers-ai/platform/pricing/) · [Digitaler Kassenbon 2028](https://www.sparkasse.de/aktuelles/digitaler-kassenbon.html) · [DATEV-Format](https://developer.datev.de/datev/platform/en/dtvf) · auto-kosten-tracker/docs/BELEGE-RECHERCHE.md (KassenSichV, typische Bon-Formen).

---

## 12. Entscheidungen des Besitzers (10.12.2026)

- **Variante C**, lokal zuerst. Die Cloud-Stufe (eigener Cloudflare Worker) wird von Anfang an als Schnittstelle eingeplant und später gebaut. Sie kann eine bezahlte Funktion werden (Abo oder Kontingent über Google Play, der Worker prüft den Kaufbeleg).
- **Technik:** Flutter für Oberfläche, ML Kit, Datenbank (Drift) und Queue. **Rust-Kern** für Positions-Pipeline, Prüfregeln und `bench`, eingebunden über flutter_rust_bridge. Die Schnittstelle bleibt schmal (OCR-Zeilen rein, Ergebnis mit Prüfungen raus). Der Kern wird als eigenes Paket (z. B. `receipt-core`) angelegt und soll später auch Tank- und Ladebelege für den Auto Tracker lesen können.
- **Veröffentlichung:** Die App soll potenziell im Play Store erscheinen. Daraus folgen eine Datenschutzerklärung, keine Schlüssel in der App und Cloud-Kosten pro Nutzer.
- **Alleinstellung:** Ausgaben **je Artikel und Artikelkategorie** sowie **Preisverlauf je Artikel**, nicht nur je Markt. Die Genauigkeit der Positionen hat oberste Priorität. Der Preisverlauf gehört ins MVP.
- **Verwendung:** Haushaltsbuch, Steuer, Garantie. Später möglich: Rückgabefristen, Budget je Kategorie, Haushalt teilen, Spesen, Pfand.
- **Gleiche Artikel:** In der Liste werden sie standardmäßig **zusammengefasst** angezeigt („2 × Milch“). Intern bleibt jede Quellzeile ein eigener Eintrag mit Verweis auf die Bildstelle, sodass die Prüfung „jeder Betrag genau einmal“ greift. Ein Antippen zeigt alle Stellen, ein Eintrag lässt sich abtrennen.
- **Golden Set:** Der Besitzer fotografiert 60 bis 80 Bons, sobald das Erfassungswerkzeug steht. **Echte Belege liegen nur im privaten Repo `belegscanner-testbons`**, nie in diesem öffentlichen Repo. Dieses Repo enthält nur künstliche Testbons. Eine CI-Prüfung verhindert, dass echte Bonbilder oder Soll-Dateien hier landen. Die Messung auf dem echten Set läuft in der CI des privaten Repos (GitHub-Runner).
