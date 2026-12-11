// Stärkere Stufe (M5a): Schnittstelle und Attrappe mit dem echten Rust-Kern.
// Kein Netz: Beschrifter sind Attrappen.

import 'dart:convert';
import 'dart:io';

import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:belegscanner/queue/verarbeitung.dart';
import 'package:belegscanner/stufe/stufe.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kern_bruecke_test.dart' show bibliothek;

const _kern = RustErkenner();
const _stufe = RustStufenKern();

/// Zählt Aufrufe und antwortet mit [antwort] (oder wirft).
class _Beschrifter implements Beschrifter {
  _Beschrifter(this.antwort);
  final Future<String> Function(BeschriftAuftrag) antwort;
  final auftraege = <BeschriftAuftrag>[];

  @override
  Future<String> beschrifte(BeschriftAuftrag auftrag) {
    auftraege.add(auftrag);
    return antwort(auftrag);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => RustErkenner.init(bibliothek: ExternalLibrary.open(bibliothek())));

  final ocr = File('../testbons/kuenstlich/K001-flach/ocr.json').readAsStringSync();
  late String gut;
  late String schwach;

  setUpAll(() async {
    gut = await _kern.erkenne(ocr, engine: pipelineEngine);
    final r = jsonDecode(gut) as Map<String, dynamic>;
    (r['items'] as List).removeAt(0);
    schwach = await _kern.pruefe(jsonEncode(r));
  });

  Map<String, dynamic> stufeInfo(String json) =>
      ((jsonDecode(json) as Map<String, dynamic>)['debug'] as Map<String, dynamic>)['stufe'] as Map<String, dynamic>;

  test('grüner Beleg: kein Auftrag, Ergebnis unverändert', () async {
    final b = _Beschrifter((_) async => throw StateError('darf nicht gefragt werden'));
    final d = StufenDienst(beschrifter: b, freigegeben: () async => true);
    expect(await d.verbessere(ocrJson: ocr, ergebnisJson: gut), gut);
    expect(b.auftraege, isEmpty);
  });

  test('nicht grün und freigegeben: Antwort wird geprüft, die bessere gilt', () async {
    // Der Beschrifter „findet“ alle Positionen (Attrappe des vollständigen Ergebnisses).
    final b = _Beschrifter((a) => _stufe.attrappe(a.anfrageJson, gut));
    final d = StufenDienst(beschrifter: b, freigegeben: () async => true);
    final neu = await d.verbessere(ocrJson: ocr, ergebnisJson: schwach, bilder: const ['/x.png']);
    expect(b.auftraege.single.bilder, ['/x.png']);
    final anfrage = jsonDecode(b.auftraege.single.anfrageJson) as Map<String, dynamic>;
    expect((anfrage['zeilen'] as List).first['id'], 'Z1');
    expect(KernErgebnis.ausJson(neu).belegStatus, BelegStatus.okAuto);
    expect(stufeInfo(neu)['wahl'], 'stufe');
  });

  test('Gegenprobe: ohne Freigabe verlässt nichts das Gerät', () async {
    final b = _Beschrifter((a) => _stufe.attrappe(a.anfrageJson, gut));
    final d = StufenDienst(beschrifter: b, freigegeben: () async => false);
    expect(await d.verbessere(ocrJson: ocr, ergebnisJson: schwach), schwach);
    expect(b.auftraege, isEmpty);
  });

  test('Gegenproben: Netzfehler, unlesbare und erfundene Antwort lassen das lokale Ergebnis stehen', () async {
    Future<String> mit(Future<String> Function(BeschriftAuftrag) a) => StufenDienst(
      beschrifter: _Beschrifter(a),
      freigegeben: () async => true,
    ).verbessere(ocrJson: ocr, ergebnisJson: schwach);
    expect(await mit((_) async => throw const SocketException('offline')), schwach);
    expect(await mit((_) async => 'kein json'), schwach);
    final erfunden = await mit(
      (_) async => jsonEncode({
        'schema_version': 1,
        'modell': 'test',
        'positionen': [
          {
            'type': 'article',
            'line_ids': ['Z1'],
            'name': 'ERFUNDEN',
            'amount_cents': 4711,
          },
        ],
      }),
    );
    expect(KernErgebnis.ausJson(erfunden).positionen.map((p) => p.name), isNot(contains('ERFUNDEN')));
    expect(stufeInfo(erfunden)['wahl'], 'lokal');
    expect(stufeInfo(erfunden)['verstoesse'], isNotEmpty);
  });

  test('Attrappe allein verbessert nie (gleiche Positionen, lokal gilt)', () async {
    final d = StufenDienst(beschrifter: const AttrappeBeschrifter(), freigegeben: () async => true);
    final neu = await d.verbessere(ocrJson: ocr, ergebnisJson: schwach);
    expect(KernErgebnis.ausJson(neu).positionen.length, KernErgebnis.ausJson(schwach).positionen.length);
    expect(stufeInfo(neu)['wahl'], 'lokal');
  });

  test('Verarbeitung fragt die Stufe nur mit Freigabe; Lauf wird gespeichert', () async {
    for (final frei in [false, true]) {
      final db = BelegDatenbank(NativeDatabase.memory());
      addTearDown(db.close);
      final id = await db.legeBelegAn([
        const NeueSeite(originalUri: 'content://x', arbeitsPfad: '/x.jpg', sha256: 'a', breite: 100, hoehe: 200),
      ]);
      final b = _Beschrifter((a) => _stufe.attrappe(a.anfrageJson, a.lokalJson));
      final v = Verarbeitung(
        db: db,
        erkenner: _kern,
        stufe: StufenDienst(beschrifter: b, freigegeben: () async => frei),
      );
      expect(await v.verarbeite(id), isTrue);
      // Der Platzhalter-Lauf ist nie grün: mit Freigabe wird gefragt.
      expect(b.auftraege.length, frei ? 1 : 0);
      expect(await db.erkanntesErgebnis(id), isNotNull);
    }
  });
}
