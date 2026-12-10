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

  test('Gegenprobe: ein abweichendes Schema fällt auf', () async {
    final schema = await verifier.schemaAt(GeneratedHelper.versions.last);
    final db = BelegDatenbank(schema.newConnection());
    addTearDown(db.close);
    await db.customStatement('ALTER TABLE receipt ADD COLUMN unerwartet INTEGER');
    await expectLater(verifier.migrateAndValidate(db, db.schemaVersion), throwsA(isA<SchemaMismatch>()));
  });
}
