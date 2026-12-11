// Export als ZIP (JSON nach Schema, CSV, Bilder), Import und Feedback-Export
// „Erkennung melden“ mit dem echten Rust-Kern.
//
// Mit SCHEMA_AUSGABE=<ordner> schreibt der Test belege.json und den
// Fallordner des Feedback-Exports dorthin; die CI prüft sie mit
// tools/schemas/pruefe.py gegen die Schemas.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/export/export.dart';
import 'package:belegscanner/export/feedback.dart';
import 'package:belegscanner/export/import.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kern_bruecke_test.dart' show bibliothek;

const _kern = RustErkenner();
final _zeit = DateTime(2026, 12, 11, 10, 30);
final String? _ausgabe = Platform.environment['SCHEMA_AUSGABE'];

String _ocr(String fall) => File('../testbons/kuenstlich/$fall/ocr.json').readAsStringSync();

Map<String, List<int>> _entpacke(List<int> zip) => {
  for (final f in ZipDecoder().decodeBytes(zip).files)
    if (f.isFile) f.name: f.content,
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => RustErkenner.init(bibliothek: ExternalLibrary.open(bibliothek())));

  late Directory tmp;
  late BelegDatenbank db;
  late int erkannt;
  late int wartend;
  late KernErgebnis stand;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('export_test');
    db = BelegDatenbank(NativeDatabase.memory())..jetzt = () => _zeit;
    final bild1 = await File('../testbons/kuenstlich/K001-flach/seite-1.png').copy('${tmp.path}/a.png');
    final bild2 = await File('../testbons/kuenstlich/K023-foto/seite-1.jpg').copy('${tmp.path}/b.jpg');

    erkannt = await db.legeBelegAn([
      NeueSeite(originalUri: 'content://x/1', arbeitsPfad: bild1.path, sha256: 'sha1', breite: 700, hoehe: 1000),
    ]);
    final json = await _kern.erkenne(_ocr('K001-flach'), engine: pipelineEngine);
    await db.speichereLauf(erkannt, KernErgebnis.ausJson(json), ocrJson: _ocr('K001-flach'));
    // Korrektur: ersten Namen ändern und bestätigen.
    final r = jsonDecode(json) as Map<String, dynamic>;
    ((r['items'] as List).first as Map<String, dynamic>)['name'] = 'VOLLMILCH 3,5%';
    stand = KernErgebnis.ausJson(await _kern.pruefe(jsonEncode(r)));
    await db.speichereStand(erkannt, stand, bestaetigt: true);
    await (db.update(
      db.receipts,
    )..where((x) => x.id.equals(erkannt))).write(const ReceiptsCompanion(comment: Value('Wocheneinkauf; "groß"')));
    final getraenke = (await db.kategorien()).firstWhere((k) => k.standardSchluessel == 'getraenke');
    await db.setzeKategorie('VOLLMILCH 3,5%', getraenke.id);

    wartend = await db.legeBelegAn([
      NeueSeite(originalUri: 'content://x/2', arbeitsPfad: bild2.path, sha256: 'sha2', breite: 600, hoehe: 900),
    ]);
  });

  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  group('Export', () {
    test('ZIP mit belege.json, CSV und Bildern; Positionen einzeln mit Quellzeilen', () async {
      final dateien = _entpacke(await ExportDienst(db: db, appVersion: '0.1.0').erstelle(jetzt: _zeit));
      expect(
        dateien.keys,
        containsAll([
          'belege.json',
          'belege.csv',
          'positionen.csv',
          'bilder/$erkannt/seite-1.png',
          'bilder/$wartend/seite-1.jpg',
        ]),
      );
      expect(dateien['bilder/$erkannt/seite-1.png'], File('${tmp.path}/a.png').readAsBytesSync());

      final export = jsonDecode(utf8.decode(dateien['belege.json']!)) as Map<String, dynamic>;
      expect(export['schema_version'], 1);
      expect(export['format'], 'belegscanner-export');
      expect(export['erstellt'], '2026-12-11T10:30:00');
      final belege = (export['belege'] as List).cast<Map<String, dynamic>>();
      expect(belege.map((b) => b['id']), [erkannt, wartend]);
      final a = belege.first;
      expect(a['status'], 'ok_verified');
      expect(a['comment'], 'Wocheneinkauf; "groß"');
      expect((a['erkannt'] as Map)['engine'], pipelineEngine);
      expect((a['erkannt'] as Map)['ocr'], isNotNull);
      expect((a['stand'] as Map)['bestaetigt'], isTrue);
      final positionen = (a['positionen'] as List).cast<Map<String, dynamic>>();
      // Nie zusammengefasst: so viele Einträge wie Positionen im Stand.
      expect(positionen.length, stand.positionen.length);
      expect(positionen.every((p) => (p['source_line_ids'] as List).isNotEmpty), isTrue);
      expect(positionen.first['name'], 'VOLLMILCH 3,5%');
      expect(positionen.first['category_source'], 'gelernt');
      expect((export['regeln'] as List).single['pattern'], 'vollmilch 3,5%');
      final b = belege.last;
      expect((b['status'], b['erkannt'], b['stand']), ('queued', null, null));
      expect(b['positionen'], isEmpty);

      // UTF-8 mit BOM, damit Tabellenprogramme die Kodierung erkennen.
      expect(dateien['positionen.csv']!.take(3), [0xEF, 0xBB, 0xBF]);
      final positionenCsv = utf8.decode(dateien['positionen.csv']!).replaceFirst('\uFEFF', '');
      expect(positionenCsv.startsWith('beleg_id;datum;markt;position;typ;name;'), isTrue);
      final zeilen = positionenCsv.trim().split('\r\n');
      expect(zeilen.length, stand.positionen.length + 1);
      expect(zeilen[1], contains(';VOLLMILCH 3,5%;'));
      expect(zeilen[1], contains(';getraenke;'));
      final belegeCsv = utf8.decode(dateien['belege.csv']!);
      expect(belegeCsv, contains('"Wocheneinkauf; ""groß"""'));

      final ausgabe = _ausgabe;
      if (ausgabe != null) {
        await File('$ausgabe/export/belege.json')
            .create(recursive: true)
            .then((f) => f.writeAsBytes(dateien['belege.json']!));
      }
    });

    test('Beträge in CSV ohne Gleitkomma, Felder richtig maskiert', () {
      expect(
        [euroText(0), euroText(5), euroText(119), euroText(-105), euroText(123456)],
        ['0,00', '0,05', '1,19', '-1,05', '1234,56'],
      );
      expect(
        [csvFeld('a'), csvFeld('a;b'), csvFeld('x"y'), csvFeld(null), csvFeld('z\nw')],
        ['a', '"a;b"', '"x""y"', '', '"z\nw"'],
      );
      expect(exportDateiname(_zeit), 'belege-2026-12-11.zip');
    });
  });

  group('Import', () {
    test(
      'legt Belege mit Stand, Kategorien, Regeln und Bildern an; zweimal importieren legt nichts doppelt an',
      () async {
        final zip = await ExportDienst(db: db).erstelle(jetzt: _zeit);
        final ziel = BelegDatenbank(NativeDatabase.memory());
        addTearDown(ziel.close);
        final ordner = Directory('${tmp.path}/import');
        final dienst = ImportDienst(db: ziel, arbeitsOrdner: ordner);

        final bericht = await dienst.importiere(zip);
        expect((bericht.neu, bericht.bekannt), (2, 0));
        final belege = await (ziel.select(ziel.receipts)..orderBy([(r) => OrderingTerm.asc(r.id)])).get();
        expect(belege.map((b) => b.status), [BelegStatus.okVerified, BelegStatus.queued]);
        expect(belege.first.comment, 'Wocheneinkauf; "groß"');
        final id = belege.first.id;
        // Stand und Erkanntes getrennt wie im Original.
        expect(KernErgebnis.ausJson((await ziel.aktuellesErgebnis(id))!).positionen.first.name, 'VOLLMILCH 3,5%');
        expect(
          KernErgebnis.ausJson((await ziel.erkanntesErgebnis(id))!).positionen.first.name,
          KernErgebnis.ausJson((await db.erkanntesErgebnis(erkannt))!).positionen.first.name,
        );
        expect(await ziel.ocrDesLaufs(id), isNotNull);
        // Gelernte Kategorie kommt mit.
        final milch = (await ziel.beobachteArtikel().first).firstWhere((a) => a.schluessel == 'vollmilch 3,5%');
        final getraenke = (await ziel.kategorien()).firstWhere((k) => k.standardSchluessel == 'getraenke');
        expect(milch.kategorieId, getraenke.id);
        // Suche und Bilder.
        expect([for (final b in await ziel.beobachteBelege(suche: 'vollmilch').first) b.id], [id]);
        final seiten = await ziel.ocrSeiten(id);
        expect(File(seiten.single.bild!).readAsBytesSync(), File('${tmp.path}/a.png').readAsBytesSync());
        expect((await ziel.kategorien()).length, (await db.kategorien()).length);

        // Gegenprobe: derselbe Export noch einmal legt nichts doppelt an.
        final nochmal = await dienst.importiere(zip);
        expect((nochmal.neu, nochmal.bekannt), (0, 2));
        expect((await ziel.select(ziel.receipts).get()).length, 2);
      },
    );

    test('eigene Kategorien mit Elternkategorie werden angelegt und zugeordnet', () async {
      final lebensmittel = (await db.kategorien()).firstWhere((k) => k.standardSchluessel == 'lebensmittel');
      final eigene = await db
          .into(db.categories)
          .insert(CategoriesCompanion.insert(name: 'Bio', parentId: Value(lebensmittel.id)));
      await db.legeRegelAn('bio', eigene);
      final ziel = BelegDatenbank(NativeDatabase.memory());
      addTearDown(ziel.close);
      await ImportDienst(
        db: ziel,
        arbeitsOrdner: Directory('${tmp.path}/i2'),
      ).importiere(await ExportDienst(db: db).erstelle(jetzt: _zeit));
      final bio = (await ziel.kategorien()).firstWhere((k) => k.name == 'Bio');
      final elternZiel = (await ziel.kategorien()).firstWhere((k) => k.standardSchluessel == 'lebensmittel');
      expect(bio.elternId, elternZiel.id);
      final regel = (await ziel.select(ziel.rules).get()).firstWhere((r) => r.source == 'nutzer');
      expect((regel.pattern, regel.categoryId), ('bio', bio.id));
    });

    test('Gegenproben: kein ZIP, ohne belege.json, fremdes Format, neuere Version', () async {
      final ziel = BelegDatenbank(NativeDatabase.memory());
      addTearDown(ziel.close);
      final dienst = ImportDienst(db: ziel, arbeitsOrdner: Directory('${tmp.path}/i3'));
      Uint8List zip(Map<String, Object> json) =>
          ZipEncoder().encodeBytes(Archive()..addFile(ArchiveFile.bytes('belege.json', utf8.encode(jsonEncode(json)))));
      await expectLater(dienst.importiere(Uint8List.fromList([1, 2, 3])), throwsA(isA<ImportFehler>()));
      await expectLater(
        dienst.importiere(ZipEncoder().encodeBytes(Archive()..addFile(ArchiveFile.bytes('x.txt', [1])))),
        throwsA(isA<ImportFehler>()),
      );
      await expectLater(
        dienst.importiere(zip({'format': 'anders', 'schema_version': 1})),
        throwsA(isA<ImportFehler>()),
      );
      await expectLater(
        dienst.importiere(zip({'format': exportFormat, 'schema_version': exportSchemaVersion + 1})),
        throwsA(isA<ImportFehler>()),
      );
      expect(await ziel.select(ziel.receipts).get(), isEmpty);
    });
  });

  group('Feedback-Export', () {
    test('Fallordner mit Bild, OCR, Erkanntem und Soll aus dem korrigierten Stand', () async {
      final fall = (await FeedbackDienst(db: db, erkenner: _kern).erstelle(erkannt))!;
      final b = await (db.select(db.receipts)..where((r) => r.id.equals(erkannt))).getSingle();
      final id = feedbackFall(erkannt, b.purchasedAt);
      expect(fall.$1, '$id.zip');
      expect(RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$').hasMatch(id), isTrue);
      final dateien = _entpacke(fall.$2);
      expect(dateien.keys.toSet(), {'$id/seite-1.png', '$id/ocr.json', '$id/erkannt.json', '$id/truth.entwurf.json'});
      final ocr = jsonDecode(utf8.decode(dateien['$id/ocr.json']!)) as Map<String, dynamic>;
      expect(ocr['receipt_id'], id);
      expect(((ocr['pages'] as List).first as Map)['image'], 'seite-1.png');
      final soll = jsonDecode(utf8.decode(dateien['$id/truth.entwurf.json']!)) as Map<String, dynamic>;
      expect(soll['receipt_id'], id);
      final items = (soll['items'] as List).cast<Map<String, dynamic>>();
      // Soll aus dem Stand: korrigierter Name, jede Position einzeln, mit Bildstelle.
      expect(items.length, stand.positionen.length);
      expect(items.first['name'], 'VOLLMILCH 3,5%');
      expect(items.every((i) => i['source'] != null), isTrue);
      expect(soll['note'] as String, contains('bestätigt'));
      expect(soll['holdout'], isFalse);

      final ausgabe = _ausgabe;
      if (ausgabe != null) {
        for (final name in ['ocr.json', 'truth.entwurf.json']) {
          await File('$ausgabe/feedback/$id/$name')
              .create(recursive: true)
              .then((f) => f.writeAsBytes(dateien['$id/$name']!));
        }
        await File('$ausgabe/ergebnisse/$id.json')
            .create(recursive: true)
            .then((f) => f.writeAsBytes(dateien['$id/erkannt.json']!));
      }
    });

    test('Gegenprobe: ein Beleg ohne Erkennung lässt sich nicht melden', () async {
      expect(await FeedbackDienst(db: db, erkenner: _kern).erstelle(wartend), isNull);
      expect(await FeedbackDienst(db: db, erkenner: _kern).erstelle(999), isNull);
    });
  });
}
