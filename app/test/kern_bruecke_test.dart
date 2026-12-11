// Brücke zum Rust-Kern (flutter_rust_bridge) mit der echten Bibliothek aus
// crates/receipt-bridge. Vorher bauen:
//   cargo build -p receipt-bridge

import 'dart:convert';
import 'dart:io';

import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pfad der Rust-Bibliothek aus `target/` (vorher `cargo build -p receipt-bridge`).
String bibliothek() {
  final name = Platform.isMacOS ? 'libreceipt_bridge.dylib' : 'libreceipt_bridge.so';
  for (final profil in ['debug', 'release']) {
    final pfad = '../target/$profil/$name';
    if (File(pfad).existsSync()) return pfad;
  }
  throw StateError('Rust-Brücke fehlt: erst `cargo build -p receipt-bridge` im Wurzelordner ausführen');
}

void main() {
  setUpAll(() async {
    await RustErkenner.init(bibliothek: ExternalLibrary.open(bibliothek()));
  });

  test('Kernversion kommt aus Rust', () {
    expect(RustErkenner.kernVersion, matches(RegExp(r'^\d+\.\d+\.\d+$')));
  });

  test('Platzhalter-Lauf: Prüfungen raus, Beleg braucht Blick', () async {
    final ocr = platzhalterOcr('b1', const [OcrSeite(breite: 800, hoehe: 2000)]);
    final json = await const RustErkenner().erkenne(ocr, engine: platzhalterEngine, heute: '2026-12-10');
    final e = KernErgebnis.ausJson(json);
    expect(e.engine, platzhalterEngine);
    expect(e.positionen, isEmpty);
    expect(e.pruefungen.map((p) => p.name), contains('sum'));
    expect(e.belegStatus, BelegStatus.needsReview);
  });

  test('baseline-akt über die Brücke: Positionen mit Quellzeilen', () async {
    final ocr = File('../testbons/kuenstlich/K001-flach/ocr.json').readAsStringSync();
    final e = KernErgebnis.ausJson(await const RustErkenner().erkenne(ocr, engine: 'baseline-akt'));
    expect(e.positionen, isNotEmpty);
    expect(e.positionen.every((p) => p.quellZeilen.isNotEmpty), isTrue);
    // Gleiches Format wie bench: das Ergebnis enthält die Prüfungen.
    expect((jsonDecode(e.json) as Map)['checks'], isNotEmpty);
  });

  test('Gegenprobe: Fehler kommen als Ausnahme, nicht als Absturz', () async {
    await expectLater(
      const RustErkenner().erkenne('kein json', engine: platzhalterEngine),
      throwsA(predicate((e) => e.toString().contains('OCR-JSON'))),
    );
    await expectLater(
      const RustErkenner().erkenne(platzhalterOcr('b', const []), engine: 'gibt-es-nicht'),
      throwsA(predicate((e) => e.toString().contains('unbekannte Engine'))),
    );
  });
}
