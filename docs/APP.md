# App (M1)

Flutter-App für Android unter [`app/`](../app). Stand M1: Gerüst,
Designsystem, Erfassung, offene Ablage, Warteschlange, Datenbank und die
Schnittstelle zum Rust-Kern. Die Positions-Pipeline selbst kommt in M2,
die Korrektur-UI in M3.

## Aufbau

| Ordner | Inhalt |
|---|---|
| `lib/design/` | Tokens (Abstände im 4/8-dp-Raster, Radien, Höhen, Dauern), Farbschema hell/dunkel mit Statusfarben, Theme mit gleich breiten Ziffern |
| `lib/komponenten/` | Komponentenkatalog: Betrag, Statuschip, Abgleich-Leiste, Positionszeile, Bildbetrachter, Belegkarte, Leer- und Fehlerzustand |
| `lib/screens/` | Liste (Filter „Braucht Blick“, Suche), Belegansicht (Bild mit Zoom, Abgleich-Leiste, Positionen), Korrektur, Artikel, Preisverlauf, Ausgaben, Komponentenkatalog; erfundene Beispieldaten |
| `lib/kategorien/` | Kategorien: mitgelieferte Hierarchie, Stichworte, Einordnung nach Regeln plus Lernen |
| `lib/daten/` | Drift-Datenbank nach Konzept 9 (`tabellen.dart`, Schutzregeln in `schutz.drift`) |
| `lib/erfassung/` | Document Scanner (Serie, mehrseitig), Galerie (Mehrfachauswahl), Teilen-Ziel, Ablage im offenen Ordner, SHA-256-Duplikatprüfung |
| `lib/queue/` | Warteschlange über WorkManager, Verarbeitung Beleg für Beleg |
| `lib/kern/` | Schnittstelle zum Rust-Kern (`Erkenner`), Lesen des Ergebnis-JSON; `rust/` ist von flutter_rust_bridge erzeugt |
| `lib/l10n/` | ARB-Dateien (de Standard, en); `generiert/` von `flutter gen-l10n` |
| `rust_builder/` | baut `crates/receipt-bridge` beim Android-Build (cargokit) |
| `drift_schemas/` | Schema-Abzüge je Datenbankversion (Migrationstest) |
| `test/` | Unit-, Widget-, Golden-, Migrations- und Brückentests |

## Designsystem

- **Material 3 mit eigenem `ColorScheme`** (neutral, Akzent Petrol), Statusfarben
  nur für Status (`StatusFarben`: fertig, prüfen, Fehler, läuft, wartet).
- **Typo** Roboto (mitgeliefert, Apache-2.0); Beträge, Daten und Mengen mit
  gleich breiten Ziffern (`ZahlenTypo`, `FontFeature.tabularFigures`).
- **Tokens** in `lib/design/tokens.dart`, keine Einzelwerte in Screens.
- **Nichts springt:** Karten, Positionszeilen, Abgleich-Leiste und Statuschip
  haben feste Höhen, die nur mit der Systemschrift wachsen, nie mit den Daten
  oder dem Status. Platzhalter beim Laden haben Endgröße.
- **Nichts abgeschnitten:** Beträge und Daten werden notfalls verkleinert
  (FittedBox), nie mit „…“ gekürzt; Namen dürfen gekürzt werden.
- **Tippflächen ≥ 48 dp**, Scannen in der Daumenzone unten.

## Datenbank (Drift)

Tabellen nach Konzept 9: `receipt`, `receipt_file`, `extraction`, `item`,
`tax_line`, `store`, `store_profile`, `item_dictionary`, `correction`,
`category`; per Migration `history` (v2, M3) sowie `rule`, `receipt_fts` und
`category.standard_key` (v3, M4).

- Geld in Cent (`INTEGER`), Steuersätze in Promille.
- `extraction` wird **nie überschrieben**: ein Trigger bricht jedes `UPDATE`
  ab; ein neuer Lauf ist eine neue Zeile, `receipt.active_extraction_id`
  zeigt auf den gültigen.
- `item.source_line_ids` ist die Identität der Position (JSON-Liste, darf
  nicht leer sein, CHECK-Regel). Es wird nie nach Name oder Preis entdoppelt;
  die Ansicht „2 × Milch“ fasst nur in der Anzeige zusammen.
- Status mit den Werten aus dem Konzept (`needs_review` usw.). Ein Beleg mit
  gescheiterter Prüfung wird nie `ok_auto`.

**Neue Schemaversion:** `schemaVersion` erhöhen, Schritt in `onUpgrade`,
dann `dart run drift_dev make-migrations` (legt den Abzug in
`drift_schemas/` und die Testhilfen an). `test/drift/belege/migration_test.dart`
migriert jede ältere Version und prüft, dass das Schema dem Abzug entspricht.

## Erfassung und Ablage

1. Quelle: Document Scanner (Serienmodus: öffnet sich nach jedem Beleg
   erneut, bis abgebrochen wird; bis zu 10 Seiten je Beleg), Galerie
   (Mehrfachauswahl, ein Bild = ein Beleg) oder Teilen-Ziel (`SEND`,
   `SEND_MULTIPLE`, `image/*`).
2. Je Seite SHA-256 der Bytes; bekannte Originale werden übersprungen
   („schon vorhanden“), auch innerhalb einer Auswahl.
3. Das **Original unverändert** nach `Pictures/Belegscanner` (MediaStore,
   `MainActivity.kt`, ab Android 10 ohne Speicherberechtigung). Beim Scanner
   ist das Original die vom Scanner gelieferte Seite; die Kamerarohdaten gibt
   ML Kit nicht heraus.
4. Arbeitskopie im App-Ordner, Beleg mit Status `queued`, Warteschlange
   anstoßen.

## Warteschlange und Kern

- WorkManager-Aufgabe `belege-verarbeiten` (Kette mit `append`, damit kein
  Beleg verloren geht, der während eines Laufs dazukommt). Sie öffnet dieselbe
  Datenbank (`shareAcrossIsolates`) und verarbeitet alle wartenden Belege;
  ein Fehler steht am Beleg (`failed`, `last_error`) und hält die anderen
  nicht auf. Hängen gebliebene Belege (`processing`) werden beim Start wieder
  eingereiht.
- **Brücke zum Rust-Kern** (`crates/receipt-bridge`, flutter_rust_bridge
  2.13): schmal, nur JSON in den Formaten aus `schemas/`:
  `erkenne(ocr_json, engine, heute) → result_json` (mit Prüfungen).
- **Erkennung (M2):** Die Verarbeitung liest jede Seite mit ML Kit Text
  Recognition v2 (`lib/kern/texterkennung.dart`, Wortebene mit Box,
  Konfidenz und Winkel). Format und IDs sind dieselben wie beim
  Erfassungswerkzeug. Damit ruft sie die Engine `pipeline` auf (siehe
  [PIPELINE.md](PIPELINE.md)). OCR, Zeilen mit Zone und Typ, Spalten,
  Konfidenzen und Prüfungen landen in `extraction`. Ohne Texterkennung, also
  in Tests, bleibt der Platzhalter-Lauf `platzhalter`.

## Korrektur am Bild (M3)

`lib/screens/korrektur_screen.dart`, `lib/korrektur/`, `lib/komponenten/positions_editor.dart`:

- **Kopplung von Bild und Liste:** Eine angetippte Position rahmt ihre
  Quellzeilen im Bild ein, das Bild wechselt auf die passende Seite. Tippt
  man eine Zeile im Bild an, wird ihre Position gewählt. Beträge ohne Position
  sind im Bild gestrichelt markiert und stehen am Ende der Liste, mit
  „Als Position übernehmen“ (fehlt).
- **Bearbeitungszeile direkt in der Liste, ohne Dialog:** Name; Menge mit
  Stepper; Einzelpreis und Betrag mit Komma; Typ als Auswahl. Dazu die Knöpfe
  Vorzeichen, Teilen (nach Bonzeilen) und „kein Artikel“. Menge ×
  Einzelpreis ergibt den Betrag.
- **Wischen nach links:** „kein Artikel“, die Snackbar bietet „Rückgängig“.
  **Lange drücken:** Mehrfachauswahl, danach „Zusammenführen“.
- **Neu rechnen:** Jede Änderung geht über den Rust-Kern (`pruefe`) und
  durchläuft dieselben Prüfregeln wie die Erkennung. Abgleich-Leiste,
  Markierungen und Status passen sich sofort an.
- **Speichern und Verlauf:** Gespeichert wird automatisch, jeder Stand landet
  als neue Zeile in `history`. Das ist Schema **v2**, mit Migration und Abzug
  in `drift_schemas/`; `extraction` bleibt unverändert. Jede Änderung wird als
  `correction` protokolliert. Rückgängig und Wiederholen gelten für die ganze
  Sitzung.
- **„Fertig“:** Der Beleg wird als geprüft gespeichert (`ok_verified`).
  Wörterbuch und Händler-Vorlage lernen aus Erkanntem und Bestätigtem
  (Tabellen `item_dictionary` und `store_profile`, siehe
  [PIPELINE.md](PIPELINE.md#lernen-aus-korrekturen-m3-konzept-39)). Danach
  geht es zum nächsten Beleg in „Braucht Blick“. Die nächste Erkennung
  verwendet das gelernte Wissen.
- Gleiche Artikel stehen standardmäßig zusammengefasst („2 × Milch“).
  Antippen öffnet die Einzelansicht mit allen Stellen; ein Knopf schaltet
  zwischen beiden Ansichten um.

## Suche, Kategorien, Artikel und Preisverlauf (M4)

Unten wechselt eine Navigationsleiste zwischen **Belege**, **Artikel** und
**Ausgaben**. Jeder Bereich behält seinen Stand (Suche, Scrollposition).

- **Suche (FTS5):** Die Lupe in der Liste öffnet ein Suchfeld. Gesucht wird in
  Markt, Positionen des aktuellen Stands und Kommentar, jedes Wort als
  Präfix, alle Wörter müssen vorkommen. Umlaute sind egal: „hahnchen“ findet
  „Hähnchen“. Den Index `receipt_fts` (in `lib/daten/suche.drift`, rowid =
  Beleg) schreibt die App nach jedem Erkennungslauf und jeder Korrektur neu.
- **Kategorien, hierarchisch:** Mitgeliefert sind Lebensmittel (mit Obst und
  Gemüse, Milchprodukte und Eier, Fleisch und Fisch, Brot und Backwaren,
  Vorrat, Tiefkühl, Süßes und Snacks), Getränke, Drogerie, Haushalt, Pfand
  und Sonstiges. Ihre Namen kommen aus den ARB-Dateien (`standard_key`).
- **Regeln plus Lernen** (`lib/kategorien/kategorien.dart`): Für jeden Artikel
  gilt zuerst eine gelernte Zuordnung für denselben normierten Namen, dann
  eine eigene Regel „Name enthält …“ (das längste Muster gewinnt), dann die
  mitgelieferten Stichworte (das längste Stichwort gewinnt; kurze nur am
  Wortanfang, damit „eis“ nicht „Reis“ trifft). Rabatt, Coupon und Storno
  erben die Kategorie des Artikels davor, Pfand hat eine eigene. Gelernt
  wird im Preisverlauf: Ändert man dort die Kategorie, gilt sie für alle
  Positionen mit diesem Namen (Tabelle `rule`). Die Kategorie wird bei jedem
  Schreiben der Positionen aus den Regeln bestimmt, daher übersteht sie
  Korrekturen.
- **Artikel:** Ausgaben je Artikel, größte Summe zuerst, mit Kategorie,
  Anzahl der Käufe, letztem Preis je Einheit (Stück, kg, l) und Änderung zum
  Kauf davor. „Artikel“ heißt hier: gleicher normierter Name (klein, Umlaute
  ausgeschrieben, Ziffern bleiben, also „Milch 1,5 %“ ≠ „Milch 3,5 %“). Die
  Zusammenfassung gibt es nur in der Anzeige; in der Datenbank bleibt jede
  Position ein eigener Eintrag mit ihren Quellzeilen.
- **Preisverlauf:** Letzter Preis, Diagramm über alle Käufe (nach Kaufdatum),
  Käufe, Summe, günstigster und teuerster Preis, Kategorie (änderbar) und die
  Liste der Käufe; ein Kauf öffnet seinen Beleg.
- **Ausgaben:** Monatsübersicht je Hauptkategorie mit Anteil und den
  Unterkategorien, Rabatte abgezogen; Wechsel mit „vorheriger/nächster
  Monat“. Es zählen nur der aktuelle Stand jedes Belegs und nicht gelöschte
  Belege, Monat nach Kaufdatum (sonst Erfassungsdatum).
- Schema **v3** mit Migration und Abzug in `drift_schemas/`; beim Umstieg
  werden die Kategorien angelegt, vorhandene Positionen eingeordnet und der
  Suchindex aufgebaut (`migration_test.dart` prüft das mit Daten aus v2).

## Export, Import und Feedback (M4b)

`lib/export/`; im Menü der Liste „Exportieren (ZIP)“ und „Importieren“, im
Menü der Belegansicht „Erkennung melden“. Die App verschickt nie selbst
etwas: Sie bietet Dateien nur über das Teilen-Menü von Android an
(`share_plus`) und lässt Importdateien über die Dateiauswahl wählen
(`file_picker`).

**Export** `belege-JJJJ-MM-TT.zip`:

| Datei | Inhalt |
|---|---|
| `belege.json` | nach [`schemas/export.schema.json`](../schemas/export.schema.json): alle nicht gelöschten Belege mit Kopfdaten, Seiten (SHA-256 des Originals), erkanntem Lauf (Ergebnis und OCR), korrigiertem Stand (mit „bestätigt“), Positionen des aktuellen Stands (jede einzeln mit Quellzeilen und Kategorie), dazu Kategorien, Regeln und das gelernte Wissen |
| `belege.csv` | ein Beleg je Zeile (Datum, Markt, Summe, Status, Anzahl Positionen, Kommentar) |
| `positionen.csv` | eine Position je Zeile (Beleg, Datum, Markt, Typ, Name, Menge, Einheit, Einzelpreis, Betrag, Steuer, Kategorie, Quellzeilen) |
| `bilder/<id>/seite-N.*` | Arbeitskopien der Seiten |

CSV: UTF-8 mit BOM, Semikolon, Beträge als Euro mit Komma (aus Cent ohne
Gleitkomma gerechnet), mitgelieferte Kategorien mit ihrem Schlüssel. Die
unveränderten Originale liegen ohnehin im offenen Ordner und sind nicht im
ZIP.

**Import:** Belege, deren Original (SHA-256) schon bekannt ist, werden
übersprungen; zweimal importieren legt nichts doppelt an. Der erkannte Lauf
wird als neuer Erkennungslauf gespeichert und der Stand als Eintrag im
Verlauf. Positionen, Kategorien und Suchindex entstehen dabei wie bei einer
Erkennung in der App. Kategorien werden über ihren Schlüssel zugeordnet,
eigene über Name und Elternkategorie, Regeln kommen dazu. Gelerntes Wissen
wird nur übernommen, wenn die App noch keines hat. Belege ohne Erkennung
landen in der Warteschlange. Eine fremde Datei oder eine neuere
Formatversion wird mit einer Meldung abgewiesen.

**Feedback-Export „Erkennung melden“:** Nach einer Rückfrage, die erklärt,
dass die Datei den echten Beleg enthält, entsteht `app-JJJJMMTT-<id>.zip`
mit einem Fallordner im Format des Testsets
([ERFASSUNG.md](ERFASSUNG.md)): `seite-N.*`, `ocr.json` (Fall-ID gesetzt),
`erkannt.json` (Ergebnis der App) und `truth.entwurf.json`. Das Soll
berechnet der Rust-Kern (`soll_aus_ergebnis`, dieselbe Umwandlung wie
`bench draft`) aus dem aktuellen, korrigierten Stand, mit Bildstelle je
Position. Im privaten Repo wird der Ordner geschwärzt und das Soll im
truth-Editor geprüft. Danach ist er ein Golden-Fall.

Die CI prüft `belege.json` und den Feedback-Fall aus `export_test.dart`
gegen die Schemas (`SCHEMA_AUSGABE`, `tools/schemas/pruefe.py --export`).

## Befehle

```sh
cd app
flutter pub get
flutter gen-l10n                                    # nach Änderungen an lib/l10n/*.arb
dart run build_runner build -d                      # nach Änderungen an lib/daten/
flutter_rust_bridge_codegen generate                # nach Änderungen an crates/receipt-bridge/src/api.rs
(cd .. && cargo build -p receipt-bridge)            # Rust-Bibliothek für den Brückentest
tool/format.sh && flutter analyze                  # erzeugte Dateien bleiben unformatiert
flutter test                                        # alle Tests inkl. Goldens
flutter test --update-goldens                       # Goldens neu erzeugen (Unterschiede ansehen!)
flutter build apk --debug                           # braucht Android-SDK, NDK und Rust-Ziele
```

Flutter-Version: **3.50.1** (in `pubspec.yaml` und der CI fest; die
Golden-Bilder sind damit auf Linux erzeugt).

## Golden-Tests

- Je Komponente (`test/komponenten_golden_test.dart`) und Screen
  (`test/screens_golden_test.dart`) in **hell und dunkel** bei Schriftgröße
  **1,0 / 1,3 / 2,0** auf Handybreite (360 dp). Bilder in `test/goldens/`.
- Überläufe lassen den Test scheitern, so fällt abgeschnittener Text auf.
- `test/stabilitaet_test.dart`: gleiche Höhen über alle Zustände, Tippflächen
  ≥ 48 dp, Beschriftungen für TalkBack, Textkontrast, jeweils mit Gegenprobe.
- Die Screenshots in `docs/bilder/ui/` sind ebenfalls Goldens (2-fache
  Auflösung) und bleiben dadurch aktuell.
- Toleranz 0,2 % abweichende Pixel (Rundung zwischen Rechnern). Bei
  Abweichungen lädt die CI `test/failures/` als Artefakt hoch.

## Release-Signatur (vorbereitet)

Die CI baut nur die **Debug-APK** (Artefakt `belegscanner-debug-apk`).
Release-Builds signiert Gradle nur mit eigenem Schlüssel aus
`app/android/key.properties` (nie einchecken, steht in `.gitignore`):

```properties
storeFile=/pfad/zu/release.jks
storePassword=…
keyAlias=…
keyPassword=…
```

Ohne diese Datei bleibt die Release-APK unsigniert; mit dem Debug-Schlüssel
wird nie signiert. Release ist mit R8 (`minify`, `shrinkResources`) gebaut.
Der Workflow „App-Release (manuell)“ (`.github/workflows/app-release.yml`)
erwartet die Secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` und bricht ohne sie ab.

## Screenshots

| | hell | dunkel |
|---|---|---|
| Liste | ![](bilder/ui/liste_hell.png) | ![](bilder/ui/liste_dunkel.png) |
| Korrektur | ![](bilder/ui/korrektur_hell.png) | ![](bilder/ui/korrektur_dunkel.png) |
| Beleg | ![](bilder/ui/detail_hell.png) | ![](bilder/ui/detail_dunkel.png) |
| Artikel | ![](bilder/ui/artikel_hell.png) | ![](bilder/ui/artikel_dunkel.png) |
| Preisverlauf | ![](bilder/ui/verlauf_hell.png) | ![](bilder/ui/verlauf_dunkel.png) |
| Ausgaben | ![](bilder/ui/ausgaben_hell.png) | ![](bilder/ui/ausgaben_dunkel.png) |
| Katalog | ![](bilder/ui/katalog_hell.png) | ![](bilder/ui/katalog_dunkel.png) |
