// Migrationstest (drift_dev): Jede Schema-Version liegt als Abzug in
// drift_schemas/belege/. Der Test prüft
//  - dass das Schema der App genau dem Abzug der aktuellen Version entspricht
//    (wer Tabellen ändert, ohne die Version zu erhöhen und einen Abzug zu
//    erzeugen, fällt hier auf),
//  - dass jede ältere Version auf die aktuelle migriert werden kann.
//
// Neue Version: schemaVersion erhöhen, Schritt in onUpgrade ergänzen, dann
//   dart run drift_dev make-migrations

import 'package:belegscanner/daten/datenbank.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('aktuelle Version hat einen Schema-Abzug', () {
    final db = BelegDatenbank(NativeDatabase.memory());
    addTearDown(db.close);
    expect(GeneratedHelper.versions, contains(db.schemaVersion));
    expect(GeneratedHelper.versions.last, db.schemaVersion);
  });

  for (final von in GeneratedHelper.versions) {
    test('Migration von v$von auf die aktuelle Version', () async {
      final schema = await verifier.schemaAt(von);
      final db = BelegDatenbank(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, db.schemaVersion);
    });
  }

  test('Daten überstehen die Migration v1 → v2', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      'INSERT INTO receipt (created_at, updated_at, status, source, currency) '
      "VALUES ('2026-12-01T10:00:00', '2026-12-01T10:00:00', 'needs_review', 'photo', 'EUR')",
    );
    final db = BelegDatenbank(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);
    final belege = await db.select(db.receipts).get();
    expect(belege.single.status.dbWert, 'needs_review');
    expect(await db.select(db.histories).get(), isEmpty);
  });

  test('Migration v2 → v3: Positionen werden eingeordnet, Suchindex aufgebaut', () async {
    final schema = await verifier.schemaAt(2);
    final roh = schema.rawDatabase;
    roh.execute(
      'INSERT INTO receipt (id, created_at, updated_at, status, source, currency, store_raw, active_extraction_id) '
      "VALUES (1, '2026-12-01T10:00:00', '2026-12-01T10:00:00', 'ok_auto', 'photo', 'EUR', 'Frischmarkt', 1)",
    );
    roh.execute(
      'INSERT INTO extraction (id, receipt_id, engine, engine_version, created_at, cost_micro_eur) '
      "VALUES (1, 1, 'pipeline', '1', '2026-12-01T10:00:00', 0)",
    );
    roh.execute(
      'INSERT INTO item (receipt_id, extraction_id, position, type, source_line_ids, name_raw, name, amount_cents, user_edited) '
      "VALUES (1, 1, 0, 'article', '[\"L1\"]', 'BANANEN', 'BANANEN', 129, 0)",
    );
    final db = BelegDatenbank(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
    final item = await db.select(db.items).getSingle();
    final obst = (await db.kategorien()).firstWhere((k) => k.standardSchluessel == 'obst_gemuese');
    expect(item.categoryId, obst.id);
    expect([for (final b in await db.beobachteBelege(suche: 'banan').first) b.id], [1]);
  });

  test('Gegenprobe: ein abweichendes Schema fällt auf', () async {
    final schema = await verifier.schemaAt(GeneratedHelper.versions.last);
    final db = BelegDatenbank(schema.newConnection());
    addTearDown(db.close);
    await db.customStatement('ALTER TABLE receipt ADD COLUMN unerwartet INTEGER');
    await expectLater(verifier.migrateAndValidate(db, db.schemaVersion), throwsA(isA<SchemaMismatch>()));
  });
}
