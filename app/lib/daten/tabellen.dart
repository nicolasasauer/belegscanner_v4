// Tabellen nach Konzept 9. Geld immer in Cent (ganze Zahlen), Steuersätze in
// Promille. Aufzählungen werden mit den Werten aus dem Konzept gespeichert
// (z. B. `needs_review`), nicht mit Dart-Namen.
//
// Version 2 (M3): `history`. Version 3 (M4): `category.standard_key`,
// `rule` und die Volltextsuche `receipt_fts` (in `suche.drift`).

import 'package:drift/drift.dart';

import '../domain/modelle.dart';

/// Speichert eine Aufzählung über ihren Datenbankwert.
class DbWertKonverter<T extends Enum> extends TypeConverter<T, String> {
  const DbWertKonverter(this._werte, this._wert);
  final List<T> _werte;
  final String Function(T) _wert;

  @override
  T fromSql(String fromDb) => _werte.firstWhere((e) => _wert(e) == fromDb);

  @override
  String toSql(T value) => _wert(value);
}

const statusKonverter = DbWertKonverter<BelegStatus>(BelegStatus.values, _statusWert);
const quelleKonverter = DbWertKonverter<BelegQuelle>(BelegQuelle.values, _quelleWert);
const dateiArtKonverter = DbWertKonverter<DateiArt>(DateiArt.values, _dateiWert);
const typKonverter = DbWertKonverter<PositionsTyp>(PositionsTyp.values, _typWert);

String _statusWert(BelegStatus s) => s.dbWert;
String _quelleWert(BelegQuelle s) => s.dbWert;
String _dateiWert(DateiArt s) => s.dbWert;
String _typWert(PositionsTyp s) => s.dbWert;

/// `store`: Händler.
@DataClassName('StoreZeile')
class Stores extends Table {
  @override
  String get tableName => 'store';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get chain => text().nullable()();
  TextColumn get name => text()();
  TextColumn get address => text().nullable()();
}

/// `category`: hierarchische Kategorien.
@DataClassName('CategoryZeile')
class Categories extends Table {
  @override
  String get tableName => 'category';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get parentId => integer().nullable().references(Categories, #id)();

  /// Schlüssel der mitgelieferten Kategorien (z. B. `obst_gemuese`); der
  /// Anzeigename kommt dann aus den ARB-Dateien. `null` bei eigenen.
  TextColumn get standardKey => text().nullable()();
}

/// `rule`: Regel für Kategorien (Konzept 8, „Regeln plus Lernen“).
/// `gelernt`: der Nutzer hat einem Artikel eine Kategorie gegeben, die Regel
/// gilt für den gleichen Artikelnamen (`pattern` = normierter Name).
/// `nutzer`: eigene Regel „Name enthält `pattern`“.
@DataClassName('RuleZeile')
class Rules extends Table {
  @override
  String get tableName => 'rule';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get pattern => text()();

  /// `gelernt` oder `nutzer`.
  TextColumn get source => text()();
  IntColumn get categoryId => integer().references(Categories, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {pattern, source},
  ];
}

/// `receipt`: ein Beleg.
@DataClassName('ReceiptZeile')
class Receipts extends Table {
  @override
  String get tableName => 'receipt';

  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get source => text().map(quelleKonverter).withDefault(const Constant('photo'))();
  TextColumn get status => text().map(statusKonverter).withDefault(const Constant('queued'))();
  IntColumn get storeId => integer().nullable().references(Stores, #id)();
  TextColumn get storeRaw => text().nullable()();
  DateTimeColumn get purchasedAt => dateTime().nullable()();
  TextColumn get currency => text().withDefault(const Constant('EUR'))();
  IntColumn get totalCents => integer().nullable()();
  IntColumn get paidCents => integer().nullable()();
  TextColumn get paymentMethod => text().nullable()();

  /// Gilt als aktuelles Ergebnis. Ältere Läufe bleiben erhalten.
  IntColumn get activeExtractionId => integer().nullable()();

  /// Kurzfassung der Prüfungen, z. B. `{"passed":3,"failed":1,"skipped":5}`.
  TextColumn get checksSummary => text().nullable()();
  DateTimeColumn get verifiedAt => dateTime().nullable()();
  TextColumn get comment => text().nullable()();

  /// JSON-Liste von Schlagworten.
  TextColumn get tags => text().nullable()();
  DateTimeColumn get warrantyUntil => dateTime().nullable()();

  /// Letzte Fehlermeldung der Verarbeitung (für Status `failed`).
  TextColumn get lastError => text().nullable()();
}

/// `receipt_file`: Bilder und PDFs eines Belegs.
@DataClassName('ReceiptFileZeile')
class ReceiptFiles extends Table {
  @override
  String get tableName => 'receipt_file';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(Receipts, #id, onDelete: KeyAction.cascade)();

  /// Originale: content-URI im offenen Ordner (Pictures/Belegscanner).
  /// Arbeitsbilder: Pfad im App-Ordner.
  TextColumn get uri => text()();
  TextColumn get sha256 => text()();
  TextColumn get kind => text().map(dateiArtKonverter)();

  /// 1-basiert.
  IntColumn get pageNo => integer().withDefault(const Constant(1))();
  IntColumn get overlapPrevLines => integer().nullable()();
  IntColumn get rotation => integer().withDefault(const Constant(0))();
  IntColumn get w => integer().nullable()();
  IntColumn get h => integer().nullable()();
}

/// `extraction`: ein Erkennungslauf. Wird nie überschrieben (Trigger in
/// `datenbank.dart`), jeder neue Lauf ist eine neue Zeile.
@DataClassName('ExtractionZeile')
class Extractions extends Table {
  @override
  String get tableName => 'extraction';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(Receipts, #id, onDelete: KeyAction.cascade)();
  TextColumn get engine => text()();
  TextColumn get engineVersion => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// OCR mit Wörtern, Boxen und Konfidenz (`schemas/ocr.schema.json`).
  TextColumn get ocrJson => text().nullable()();

  /// Gebildete Zeilen mit Zone, Typ und Begründung.
  TextColumn get linesJson => text().nullable()();
  TextColumn get columnsJson => text().nullable()();

  /// Alle Prüfungen mit Werten.
  TextColumn get checksJson => text().nullable()();
  TextColumn get fieldConfidenceJson => text().nullable()();

  /// Vollständiges Ergebnis (`schemas/result.schema.json`).
  TextColumn get resultJson => text().nullable()();

  /// Kosten in Mikro-Euro (Cloud-Stufe), lokal 0.
  IntColumn get costMicroEur => integer().withDefault(const Constant(0))();
}

/// `item`: eine Position. Identität = `source_line_ids`; es wird nie nach
/// Name oder Preis entdoppelt.
@DataClassName('ItemZeile')
class Items extends Table {
  @override
  String get tableName => 'item';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(Receipts, #id, onDelete: KeyAction.cascade)();
  IntColumn get extractionId => integer().references(Extractions, #id)();

  /// Reihenfolge auf dem Bon (0-basiert).
  IntColumn get position => integer()();
  TextColumn get type => text().map(typKonverter)();

  /// JSON-Liste der OCR-Zeilen-IDs, nie leer.
  // ignore: recursive_getters
  TextColumn get sourceLineIds => text().check(sourceLineIds.isNotValue('[]'))();
  IntColumn get refersToItemId => integer().nullable().references(Items, #id)();
  TextColumn get nameRaw => text()();
  TextColumn get name => text()();
  RealColumn get qty => real().nullable()();

  /// `stk`, `kg` oder `l`.
  TextColumn get unit => text().nullable()();
  IntColumn get unitPriceCents => integer().nullable()();
  IntColumn get amountCents => integer()();
  TextColumn get taxCode => text().nullable()();
  IntColumn get categoryId => integer().nullable().references(Categories, #id)();

  /// `gelernt`, `nutzer`, `standard` (Stichworte) oder `bezug` (Rabatt,
  /// Storno: Kategorie des Artikels davor).
  TextColumn get categorySource => text().nullable()();

  /// `sicher`, `pruefen` oder `unsicher`.
  TextColumn get confidence => text().nullable()();
  BoolColumn get userEdited => boolean().withDefault(const Constant(false))();
}

/// `tax_line`: Zeile der MwSt-Tabelle.
@DataClassName('TaxLineZeile')
class TaxLines extends Table {
  @override
  String get tableName => 'tax_line';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(Receipts, #id, onDelete: KeyAction.cascade)();
  TextColumn get code => text().nullable()();

  /// Promille: 19 % = 190.
  IntColumn get ratePermille => integer()();
  IntColumn get netCents => integer().nullable()();
  IntColumn get taxCents => integer().nullable()();
  IntColumn get grossCents => integer()();
}

/// `store_profile`: Händler-Vorlage (Konzept 3.9).
@DataClassName('StoreProfileZeile')
class StoreProfiles extends Table {
  @override
  String get tableName => 'store_profile';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get storeId => integer().nullable().references(Stores, #id)();
  TextColumn get chain => text().nullable()();
  RealColumn get priceColRelX => real().nullable()();
  TextColumn get taxCodes => text().nullable()();
  TextColumn get qtyLayout => text().nullable()();
  TextColumn get zoneMarkers => text().nullable()();
  TextColumn get nonItemPatterns => text().nullable()();
  IntColumn get learnedFromCount => integer().withDefault(const Constant(0))();
}

/// `item_dictionary`: Artikel-Wörterbuch je Händler (Konzept 3.9).
@DataClassName('ItemDictionaryZeile')
class ItemDictionary extends Table {
  @override
  String get tableName => 'item_dictionary';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get storeId => integer().nullable().references(Stores, #id)();
  TextColumn get chain => text().nullable()();
  TextColumn get rawNorm => text()();
  TextColumn get cleanName => text()();
  IntColumn get categoryId => integer().nullable().references(Categories, #id)();
  IntColumn get hits => integer().withDefault(const Constant(0))();
}

/// `correction`: ein Korrektur-Ereignis (Lernen, Golden-Kandidat).
@DataClassName('CorrectionZeile')
class Corrections extends Table {
  @override
  String get tableName => 'correction';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(Receipts, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemId => integer().nullable()();
  TextColumn get kind => text()();
  TextColumn get beforeJson => text().nullable()();
  TextColumn get afterJson => text().nullable()();
  TextColumn get lineIds => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// `history`: gespeicherte Stände eines Belegs nach Korrekturen (Verlauf).
/// Der neueste Stand gilt; fehlt einer, gilt das Ergebnis des aktiven
/// Erkennungslaufs. So bleibt `extraction` unverändert.
@DataClassName('HistoryZeile')
class Histories extends Table {
  @override
  String get tableName => 'history';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(Receipts, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime()();

  /// Ergebnis nach der Korrektur (`schemas/result.schema.json`).
  TextColumn get resultJson => text()();

  /// Vom Nutzer als fertig bestätigt.
  BoolColumn get verified => boolean().withDefault(const Constant(false))();
}
