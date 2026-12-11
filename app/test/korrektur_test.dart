// Korrektur mit dem echten Rust-Kern: jede Änderung wird neu geprüft,
// gespeichert und protokolliert; „Fertig“ lernt, und das Gelernte wirkt
// bei der nächsten Erkennung.

import 'dart:convert';
import 'dart:io';

import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:belegscanner/korrektur/bearbeitung.dart';
import 'package:belegscanner/korrektur/speicher.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

import 'kern_bruecke_test.dart' show bibliothek;

const _kern = RustErkenner();

String _ocr(String fall) => File('../testbons/kuenstlich/$fall/ocr.json').readAsStringSync();

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(() => RustErkenner.init(bibliothek: ExternalLibrary.open(bibliothek())));

  late BelegDatenbank db;
  late int id;
  late Bearbeitung b;

  Future<void> anlegen(String fall) async {
    db = BelegDatenbank(NativeDatabase.memory());
    id = await db.legeBelegAn([
      const NeueSeite(originalUri: 'content://x', arbeitsPfad: '/x.jpg', sha256: 'a', breite: 700, hoehe: 1000),
    ]);
    final json = await _kern.erkenneMitWissen(_ocr(fall), engine: pipelineEngine, wissen: await db.ladeWissen());
    await db.speichereLauf(id, KernErgebnis.ausJson(json), ocrJson: _ocr(fall));
    b = Bearbeitung(
      ergebnisJson: (await db.aktuellesErgebnis(id))!,
      erkenner: _kern,
      speicher: DbKorrekturSpeicher(db: db, belegId: id, erkenner: _kern),
    );
  }

  tearDown(() => db.close());

  test('Betrag ändern: Summe scheitert, rückgängig: wieder grün', () async {
    await anlegen('K001-flach');
    expect(b.ergebnis.belegStatus, BelegStatus.okAuto);
    await b.aendere(0, betragCents: 999);
    expect(b.ergebnis.pruefungen.firstWhere((p) => p.name == 'sum').gescheitert, isTrue);
    expect(b.ergebnis.belegStatus, BelegStatus.needsReview);
    // Gespeichert und protokolliert; der Erkennungslauf bleibt unverändert.
    expect(KernErgebnis.ausJson((await db.aktuellesErgebnis(id))!).positionen.first.betragCents, 999);
    expect(KernErgebnis.ausJson((await db.erkanntesErgebnis(id))!).positionen.first.betragCents, 119);
    expect((await db.select(db.corrections).get()).single.kind, 'aendern');
    await b.zurueck();
    expect(b.ergebnis.positionen.first.betragCents, 119);
    expect(b.ergebnis.belegStatus, BelegStatus.okAuto);
    await b.vor();
    expect(b.ergebnis.positionen.first.betragCents, 999);
  });

  test('Menge × Einzelpreis ergibt den Betrag', () async {
    await anlegen('K001-flach');
    await b.aendere(0, menge: 3, einzelpreisCents: 119);
    expect(b.ergebnis.positionen.first.betragCents, 357);
    expect(b.ergebnis.positionen.first.konfidenz, Konfidenz.sicher);
  });

  test('Kein Artikel, dann fehlt: die Zeile wird wieder zur Position', () async {
    await anlegen('K001-flach');
    final vorher = b.ergebnis.positionen.length;
    final zeilen = b.ergebnis.positionen[1].quellZeilen;
    await b.keinArtikel(1);
    expect(b.ergebnis.positionen.length, vorher - 1);
    // Die Zeile hat jetzt einen Betrag ohne Position.
    final offen = b.offeneZeilen.single;
    expect(offen.lineIds, zeilen);
    await b.ausZeile(offen);
    expect(b.ergebnis.positionen.length, vorher);
    expect(b.ergebnis.positionen[1].quellZeilen, zeilen, reason: 'an der Stelle wie auf dem Bon');
    expect(b.offeneZeilen, isEmpty);
    expect(b.ergebnis.belegStatus, BelegStatus.okAuto);
  });

  test('Zusammenführen und wieder teilen; Identität bleibt bei den Quellzeilen', () async {
    await anlegen('K001-flach');
    final a = b.ergebnis.positionen[0];
    final c = b.ergebnis.positionen[1];
    await b.zusammenfuehren([0, 1]);
    final z = b.ergebnis.positionen[0];
    expect(z.betragCents, a.betragCents + c.betragCents);
    expect(z.quellZeilen, [...a.quellZeilen, ...c.quellZeilen]);
    expect(b.teilbar(0), isTrue);
    await b.teilen(0);
    expect(b.ergebnis.positionen[0].quellZeilen, a.quellZeilen);
    expect(b.ergebnis.positionen[1].quellZeilen, c.quellZeilen);
    expect(b.ergebnis.positionen[1].betragCents, c.betragCents);
    // Gegenprobe: eine Position aus einer einzigen Bonzeile ist nicht teilbar.
    expect(b.teilbar(0), isFalse);
  });

  test('Vorzeichen wechseln', () async {
    await anlegen('K001-flach');
    final betrag = b.ergebnis.positionen.first.betragCents;
    await b.vorzeichen(0);
    expect(b.ergebnis.positionen.first.betragCents, -betrag);
  });

  test('Fertig lernt: korrigierter Name wird beim nächsten Bon desselben Markts übernommen', () async {
    await anlegen('K001-flach');
    await b.aendere(3, name: 'Butter, mild gesalzen');
    await b.fertig();
    final beleg = await (db.select(db.receipts)..where((r) => r.id.equals(id))).getSingle();
    expect(beleg.status, BelegStatus.okVerified);
    final wissen = jsonDecode(await db.ladeWissen()) as Map<String, dynamic>;
    expect((wissen['woerterbuch'] as List).any((e) => e['name'] == 'Butter, mild gesalzen'), isTrue);
    // Nächster Bon desselben Markts (Foto-Variante): BUTTER wird umbenannt.
    final json = await _kern.erkenneMitWissen(_ocr('K001-foto'), engine: pipelineEngine, wissen: await db.ladeWissen());
    final namen = KernErgebnis.ausJson(json).positionen.map((p) => p.name);
    expect(namen, contains('Butter, mild gesalzen'));
    // Gegenprobe: ohne Wissen bleibt der Rohname.
    final ohne = await _kern.erkenneMitWissen(_ocr('K001-foto'), engine: pipelineEngine, wissen: '{}');
    expect(KernErgebnis.ausJson(ohne).positionen.map((p) => p.name), isNot(contains('Butter, mild gesalzen')));
  });
}
