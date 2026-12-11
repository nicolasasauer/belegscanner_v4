// Suche (FTS5), Kategorien in der Datenbank, Artikel, Preisverlauf und
// Ausgaben je Kategorie (M4).

import 'dart:convert';

import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/domain/auswertung.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _pos(
  String name,
  int cents,
  String zeile, {
  String typ = 'article',
  double? menge,
  String? einheit,
  int? ep,
}) => {
  'type': typ,
  'name': name,
  'amount_cents': cents,
  'source_line_ids': [zeile],
  'qty': ?menge,
  'unit': ?einheit,
  'unit_price_cents': ?ep,
};

KernErgebnis _ergebnis(String markt, String datum, List<Map<String, Object?>> positionen) => KernErgebnis.ausJson(
  jsonEncode({
    'schema_version': 1,
    'receipt_id': 'x',
    'engine': 'test',
    'engine_version': '1',
    'store': {'name': markt},
    'date': datum,
    'total_cents': positionen.fold<int>(0, (s, p) => s + (p['amount_cents']! as int)),
    'items': positionen,
    'tax': const [],
    'checks': const [],
    'status': 'ok',
  }),
);

void main() {
  late BelegDatenbank db;
  var n = 0;
  setUp(() => db = BelegDatenbank(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> beleg(String markt, String datum, List<Map<String, Object?>> positionen) async {
    n++;
    final id = await db.legeBelegAn([
      NeueSeite(originalUri: 'content://x/$n', arbeitsPfad: '/tmp/$n.jpg', sha256: 'sha$n'),
    ]);
    await db.speichereLauf(id, _ergebnis(markt, datum, positionen));
    return id;
  }

  Future<List<int>> suche(String q) async => [for (final b in await db.beobachteBelege(suche: q).first) b.id];

  Future<Map<String, int>> kategorienNachSchluessel() async => {
    for (final k in await db.kategorien())
      if (k.standardSchluessel != null) k.standardSchluessel!: k.id,
  };

  test('mitgelieferte Kategorien sind angelegt, hierarchisch, ohne Doppel', () async {
    final alle = await db.kategorien();
    final ids = await kategorienNachSchluessel();
    expect(ids.keys, containsAll(['lebensmittel', 'obst_gemuese', 'getraenke', 'pfand', 'sonstiges']));
    final obst = alle.firstWhere((k) => k.standardSchluessel == 'obst_gemuese');
    expect(obst.elternId, ids['lebensmittel']);
    await db.richteKategorienEin();
    expect((await db.kategorien()).length, alle.length);
  });

  group('Suche', () {
    test('findet nach Markt, Artikel und Präfix, ohne Umlaute, alle Wörter müssen passen', () async {
      final a = await beleg('Frischmarkt Nord', '2026-12-01', [
        _pos('Hähnchenbrust', 499, 'L1'),
        _pos('BANANEN', 129, 'L2'),
      ]);
      final b = await beleg('Drogerie Am Platz', '2026-12-02', [_pos('Zahnpasta', 189, 'L1')]);
      expect(await suche('frisch'), [a]);
      expect(await suche('hahnchen'), [a]);
      expect(await suche('zahn'), [b]);
      expect(await suche('frisch zahn'), isEmpty);
      expect(await suche('   '), unorderedEquals([a, b]));
      expect(await suche('"'), unorderedEquals([a, b]));
      expect(await suche('kaffee'), isEmpty);
    });

    test('Korrektur aktualisiert den Suchindex', () async {
      final a = await beleg('Frischmarkt', '2026-12-01', [_pos('MlLCH', 119, 'L1')]);
      expect(await suche('milch'), isEmpty);
      await db.speichereStand(a, _ergebnis('Frischmarkt', '2026-12-01', [_pos('MILCH', 119, 'L1')]));
      expect(await suche('milch'), [a]);
    });

    test('Gegenprobe: gelöschte Belege werden nicht gefunden', () async {
      final a = await beleg('Frischmarkt', '2026-12-01', [_pos('MILCH', 119, 'L1')]);
      await (db.update(
        db.receipts,
      )..where((r) => r.id.equals(a))).write(ReceiptsCompanion(deletedAt: Value(DateTime(2026, 12, 3))));
      expect(await suche('milch'), isEmpty);
    });
  });

  group('Kategorien', () {
    test('Positionen werden beim Speichern eingeordnet, Rabatt erbt', () async {
      final ids = await kategorienNachSchluessel();
      final a = await beleg('Frischmarkt', '2026-12-01', [
        _pos('BUTTER', 199, 'L1'),
        _pos('RABATT', -50, 'L2', typ: 'discount'),
        _pos('PFAND', 25, 'L3', typ: 'deposit'),
        _pos('XY-ARTIKEL', 300, 'L4'),
      ]);
      final zeilen = await (db.select(db.items)..where((i) => i.receiptId.equals(a))).get();
      expect([for (final z in zeilen) z.categoryId], [ids['milch_eier'], ids['milch_eier'], ids['pfand'], null]);
      expect([for (final z in zeilen) z.categorySource], ['standard', 'bezug', 'standard', null]);
    });

    test('Lernen: Kategorie für einen Artikel gilt für alle gleichen und übersteht Korrekturen', () async {
      final ids = await kategorienNachSchluessel();
      final a = await beleg('Frischmarkt', '2026-12-01', [
        _pos('XY-ARTIKEL', 300, 'L1'),
        _pos('XY-ARTIKEL', 300, 'L2'),
      ]);
      final b = await beleg('Frischmarkt', '2026-12-05', [_pos('xy-artikel', 320, 'L1')]);
      await db.setzeKategorie('XY-Artikel', ids['haushalt']);
      Future<List<int?>> kats() async => [for (final z in await db.select(db.items).get()) z.categoryId];
      expect(await kats(), [ids['haushalt'], ids['haushalt'], ids['haushalt']]);
      // Positionen bleiben einzeln: drei Einträge, je eine Quellzeile.
      expect((await db.select(db.items).get()).length, 3);

      // Korrektur schreibt die Positionen neu; die Kategorie bleibt.
      await db.speichereStand(b, _ergebnis('Frischmarkt', '2026-12-05', [_pos('XY-ARTIKEL', 320, 'L1')]));
      final nachB = await (db.select(db.items)..where((i) => i.receiptId.equals(b))).getSingle();
      expect(nachB.categoryId, ids['haushalt']);
      expect(nachB.categorySource, 'gelernt');

      // Gelerntes entfernen: zurück auf Stichworte (hier keine).
      await db.setzeKategorie('xy-artikel', null);
      expect(await kats(), [null, null, null]);
      expect(a, isPositive);
    });

    test('eigene Regel „enthält“ ordnet neu ein', () async {
      final ids = await kategorienNachSchluessel();
      await beleg('Frischmarkt', '2026-12-01', [_pos('HAFERDRINK', 189, 'L1')]);
      await db.legeRegelAn('haferdrink', ids['getraenke']!);
      final z = await db.select(db.items).getSingle();
      expect((z.categoryId, z.categorySource), (ids['getraenke'], 'nutzer'));
    });
  });

  group('Artikel und Preisverlauf', () {
    test('Summe je Artikel, Preis je Einheit, Verlauf nach Kaufdatum', () async {
      await beleg('Frischmarkt', '2026-12-05', [
        _pos('MILCH 1,5%', 119, 'L1'),
        _pos('MILCH 1,5%', 119, 'L2'),
        _pos('BANANEN', 250, 'L3', menge: 1.25, einheit: 'kg', ep: 200),
      ]);
      // Älterer Kauf, später erfasst: der Verlauf ordnet nach Kaufdatum.
      await beleg('Markt Süd', '2026-11-20', [_pos('Milch 1,5%', 109, 'L1'), _pos('MILCH 3,5%', 129, 'L2')]);
      final artikel = await db.beobachteArtikel().first;
      final milch = artikel.firstWhere((a) => a.schluessel == 'milch 1,5%');
      expect(milch.anzahl, 3);
      expect(milch.summeCents, 347);
      expect(milch.letzterPreisCents, 119);
      expect(milch.vorherigerPreisCents, 119);
      expect(milch.name, 'MILCH 1,5%');
      // Andere Fettstufe ist ein anderer Artikel.
      expect(artikel.map((a) => a.schluessel), contains('milch 3,5%'));
      final bananen = artikel.firstWhere((a) => a.schluessel == 'bananen');
      expect((bananen.letzterPreisCents, bananen.einheit), (200, 'kg'));
      // Größte Summe zuerst.
      expect(artikel.first.schluessel, 'milch 1,5%');

      final v = (await db.beobachteVerlauf('milch 1,5%').first)!;
      expect([for (final p in v.punkte) p.preisCents], [109, 119, 119]);
      expect(v.punkte.first.markt, 'Markt Süd');
      expect(await db.beobachteVerlauf('gibt es nicht').first, isNull);
    });

    test('nur der aktive Stand zählt, ein neuer Lauf ersetzt den alten', () async {
      final a = await beleg('Frischmarkt', '2026-12-05', [_pos('MILCH', 119, 'L1')]);
      await db.speichereLauf(a, _ergebnis('Frischmarkt', '2026-12-05', [_pos('MILCH', 129, 'L1')]));
      final milch = (await db.beobachteArtikel().first).single;
      expect((milch.anzahl, milch.letzterPreisCents), (1, 129));
    });

    test('Menge ohne Einzelpreis: Preis je Einheit aus Betrag und Menge', () async {
      await beleg('Frischmarkt', '2026-12-05', [_pos('JOGHURT', 177, 'L1', menge: 3)]);
      expect((await db.beobachteArtikel().first).single.letzterPreisCents, 59);
    });
  });

  group('Ausgaben', () {
    test('je Kategorie im Monat, Unterkategorien in der Hauptkategorie, Rabatt abgezogen', () async {
      final ids = await kategorienNachSchluessel();
      await beleg('Frischmarkt', '2026-12-01', [
        _pos('BUTTER', 199, 'L1'),
        _pos('RABATT', -50, 'L2', typ: 'discount'),
        _pos('BANANEN', 129, 'L3'),
        _pos('MINERALWASSER', 49, 'L4'),
        _pos('XY', 100, 'L5'),
      ]);
      await beleg('Frischmarkt', '2026-11-30', [_pos('BUTTER', 999, 'L1')]);
      final m = await db.beobachteAusgaben(2026, 12).first;
      expect(m.gesamtCents, 199 - 50 + 129 + 49 + 100);
      final lebensmittel = m.summen.first;
      expect(lebensmittel.kategorie!.id, ids['lebensmittel']);
      expect(lebensmittel.summeCents, 278);
      expect(
        {for (final k in lebensmittel.kinder) k.kategorie!.standardSchluessel: k.summeCents},
        {'milch_eier': 149, 'obst_gemuese': 129},
      );
      expect(m.summen.where((s) => s.kategorie == null).single.summeCents, 100);
      expect((await db.beobachteAusgaben(2026, 10).first).summen, isEmpty);
    });
  });

  test('Typen: ArtikelUebersicht.aenderungCents', () {
    const a = ArtikelUebersicht(
      schluessel: 'x',
      name: 'X',
      anzahl: 2,
      summeCents: 1,
      letzterPreisCents: 129,
      vorherigerPreisCents: 119,
    );
    expect(a.aenderungCents, 10);
    const b = ArtikelUebersicht(schluessel: 'x', name: 'X', anzahl: 1, summeCents: 1, letzterPreisCents: 129);
    expect(b.aenderungCents, isNull);
  });
}
