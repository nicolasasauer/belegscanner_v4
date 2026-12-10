// Datenbank: Geld in Cent, Läufe nie überschrieben, Positionen mit
// Quellzeilen, Duplikatprüfung über SHA-256.

import 'dart:convert';

import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

BelegDatenbank neueDb() => BelegDatenbank(NativeDatabase.memory());

NeueSeite seite(String sha, {int nr = 0}) => NeueSeite(
  originalUri: 'content://media/$sha',
  arbeitsPfad: '/tmp/$sha.jpg',
  sha256: sha,
  breite: 100,
  hoehe: 200 + nr,
);

String ergebnisJson({
  String status = 'ok',
  int? summe = 238,
  List<Map<String, Object?>>? positionen,
  List<Map<String, Object?>>? pruefungen,
}) => jsonEncode({
  'schema_version': 1,
  'receipt_id': 'x',
  'engine': 'test',
  'engine_version': '1',
  'store': {'name': 'Frischmarkt'},
  'date': '2026-12-09',
  'time': '14:12',
  'total_cents': summe,
  'items':
      positionen ??
      [
        {
          'type': 'article',
          'name': 'MILCH',
          'amount_cents': 119,
          'source_line_ids': ['L1'],
          'tax_code': 'B',
        },
        {
          'type': 'article',
          'name': 'MILCH',
          'amount_cents': 119,
          'source_line_ids': ['L2'],
          'tax_code': 'B',
        },
      ],
  'tax': [
    {'code': 'B', 'rate_permille': 70, 'net_cents': 222, 'tax_cents': 16, 'gross_cents': 238},
  ],
  'checks':
      pruefungen ??
      [
        {'name': 'sum', 'outcome': 'passed', 'expected_cents': 238, 'actual_cents': 238},
      ],
  'status': status,
});

void main() {
  late BelegDatenbank db;
  setUp(() => db = neueDb());
  tearDown(() => db.close());

  test('Beleg anlegen: Status wartet, Original und Arbeitsbild je Seite', () async {
    final id = await db.legeBelegAn([seite('a'), seite('b', nr: 1)]);
    final liste = await db.beobachteBelege().first;
    expect(liste.single.id, id);
    expect(liste.single.status, BelegStatus.queued);
    expect(liste.single.seiten, 2);
    expect(await db.wartendeBelege(), [id]);
    final seiten = await db.ocrSeiten(id);
    expect(seiten.map((s) => s.hoehe), [200, 201]);
    // Der Status steht mit dem Wert aus dem Konzept in der Tabelle.
    final roh = await db.customSelect('SELECT status FROM receipt').getSingle();
    expect(roh.read<String>('status'), 'queued');
  });

  test('Duplikatprüfung über SHA-256 der Originale', () async {
    expect(await db.originalBekannt('a'), isFalse);
    await db.legeBelegAn([seite('a')]);
    expect(await db.originalBekannt('a'), isTrue);
    expect(await db.originalBekannt('b'), isFalse);
  });

  test('Lauf speichern: Positionen einzeln mit Quellzeilen, Geld in Cent', () async {
    final id = await db.legeBelegAn([seite('a')]);
    await db.speichereLauf(id, KernErgebnis.ausJson(ergebnisJson()));
    final d = (await db.beobachteDetail(id).first)!;
    // Zwei gleiche Bonzeilen bleiben zwei Positionen (nie entdoppeln).
    expect(d.positionen.length, 2);
    expect(d.positionen.map((p) => p.quellZeilen), [
      ['L1'],
      ['L2'],
    ]);
    expect(d.uebersicht.summeCents, 238);
    expect(d.uebersicht.markt, 'Frischmarkt');
    expect(d.uebersicht.datum, DateTime(2026, 12, 9, 14, 12));
    expect(d.uebersicht.status, BelegStatus.okAuto);
    final steuer = await db.select(db.taxLines).get();
    expect(steuer.single.ratePermille, 70);
    expect(steuer.single.grossCents, 238);
  });

  test('Ein Lauf wird nie überschrieben; ein neuer Lauf ist eine neue Zeile', () async {
    final id = await db.legeBelegAn([seite('a')]);
    final erster = await db.speichereLauf(id, KernErgebnis.ausJson(ergebnisJson()));
    // Gegenprobe: UPDATE auf extraction scheitert am Trigger.
    await expectLater(
      db.customUpdate("UPDATE extraction SET engine = 'anders' WHERE id = $erster"),
      throwsA(isA<SqliteException>()),
    );
    final zweiter = await db.speichereLauf(id, KernErgebnis.ausJson(ergebnisJson(summe: 300)));
    expect(zweiter, isNot(erster));
    final laeufe = await db.select(db.extractions).get();
    expect(laeufe.length, 2);
    expect(laeufe.first.engine, 'test');
    final beleg = await (db.select(db.receipts)..where((r) => r.id.equals(id))).getSingle();
    expect(beleg.activeExtractionId, zweiter);
    // Die Detailansicht zeigt nur die Positionen des aktiven Laufs.
    final d = (await db.beobachteDetail(id).first)!;
    expect(d.positionen.length, 2);
    expect(d.uebersicht.summeCents, 300);
  });

  test('Position ohne Quellzeilen wird abgewiesen (Identität fehlt)', () async {
    final id = await db.legeBelegAn([seite('a')]);
    final ohne = ergebnisJson(
      positionen: [
        {'type': 'article', 'name': 'X', 'amount_cents': 100, 'source_line_ids': <String>[]},
      ],
    );
    await expectLater(db.speichereLauf(id, KernErgebnis.ausJson(ohne)), throwsStateError);
    // Gegenprobe direkt in SQL: die CHECK-Regel greift auch ohne App-Code.
    final eid = await db
        .into(db.extractions)
        .insert(ExtractionsCompanion.insert(receiptId: id, engine: 'e', engineVersion: '1', createdAt: DateTime(2026)));
    await expectLater(
      db
          .into(db.items)
          .insert(
            ItemsCompanion.insert(
              receiptId: id,
              extractionId: eid,
              position: 0,
              type: PositionsTyp.article,
              sourceLineIds: '[]',
              nameRaw: 'X',
              name: 'X',
              amountCents: 1,
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('Hängen gebliebene Belege werden wieder eingereiht', () async {
    final id = await db.legeBelegAn([seite('a')]);
    await db.setzeStatus(id, BelegStatus.processing);
    expect(await db.wartendeBelege(), isEmpty);
    expect(await db.setzeHaengendeZurueck(), 1);
    expect(await db.wartendeBelege(), [id]);
  });

  test('Gelöschte Belege erscheinen nicht', () async {
    final id = await db.legeBelegAn([seite('a')]);
    await (db.update(
      db.receipts,
    )..where((r) => r.id.equals(id))).write(ReceiptsCompanion(deletedAt: Value(DateTime(2026))));
    expect(await db.beobachteBelege().first, isEmpty);
    expect(await db.wartendeBelege(), isEmpty);
  });
}
