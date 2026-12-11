// Texterkennung → OCR-JSON (gleiches Format und gleiche IDs wie das
// Erfassungswerkzeug) und weiter durch die Pipeline im Rust-Kern.

import 'dart:convert';
import 'dart:io';
import 'dart:math' show Point;
import 'dart:ui' show Rect;

import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:belegscanner/kern/texterkennung.dart';
import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'kern_bruecke_test.dart' show bibliothek;

TextElement _wort(String t, Rect r, double c) => TextElement(
  text: t,
  symbols: const [],
  boundingBox: r,
  recognizedLanguages: const [],
  cornerPoints: [
    Point(r.left.toInt(), r.top.toInt()),
    Point(r.right.toInt(), r.top.toInt()),
    Point(r.right.toInt(), r.bottom.toInt()),
    Point(r.left.toInt(), r.bottom.toInt()),
  ],
  confidence: c,
  angle: 0,
);

TextLine _zeile(String t, Rect r, {double c = 0.95}) => TextLine(
  text: t,
  elements: [for (final w in t.split(' ')) _wort(w, r, c)],
  boundingBox: r,
  recognizedLanguages: const [],
  cornerPoints: const [],
  confidence: c,
  angle: 0,
);

/// Ein kleiner Bon, wie ML Kit ihn liefert: Namen und Preise in getrennten
/// Blöcken (zweispaltig).
RecognizedText _bon() {
  Rect l(double y, double w) => Rect.fromLTRB(20, y, 20 + w, y + 20);
  Rect r(double y) => Rect.fromLTRB(500, y, 580, y + 20);
  return RecognizedText(
    text: '',
    blocks: [
      TextBlock(
        text: '',
        lines: [
          _zeile('FRISCHMARKT', l(10, 200)),
          _zeile('MILCH', l(60, 80)),
          _zeile('MILCH', l(90, 80)),
          _zeile('SUMME', l(130, 90)),
        ],
        boundingBox: Rect.fromLTRB(20, 10, 220, 150),
        recognizedLanguages: const [],
        cornerPoints: const [],
      ),
      TextBlock(
        text: '',
        lines: [_zeile('1,19 B', r(60)), _zeile('1,19 B', r(90)), _zeile('2,38', r(130))],
        boundingBox: Rect.fromLTRB(500, 60, 580, 150),
        recognizedLanguages: const [],
        cornerPoints: const [],
      ),
    ],
  );
}

void main() {
  test('IDs und Felder wie im Erfassungswerkzeug', () {
    final j = jsonDecode(
      ocrDokument('b1', [(const OcrSeite(breite: 600, hoehe: 400, bild: 'x.jpg'), _bon())]),
    ) as Map<String, dynamic>;
    expect(j['schema_version'], 1);
    expect((j['source'] as Map)['engine'], mlKitEngine);
    final seite = (j['pages'] as List).single as Map<String, dynamic>;
    expect(seite['width'], 600);
    final zeile = ((seite['blocks'] as List)[1]['lines'] as List)[0] as Map<String, dynamic>;
    expect(zeile['id'], 'p0b1l0');
    expect((zeile['words'] as List).first['id'], 'p0b1l0w0');
    expect(zeile['bbox'], {'left': 500.0, 'top': 60.0, 'right': 580.0, 'bottom': 80.0});
    expect(zeile['confidence'], 0.95);
  });

  group('mit dem Rust-Kern', () {
    setUpAll(() => RustErkenner.init(bibliothek: ExternalLibrary.open(bibliothek())));

    test('Pipeline liest den ML-Kit-Bon: zwei gleiche Milch bleiben zwei Positionen', () async {
      final ocr = ocrDokument('b1', [(const OcrSeite(breite: 600, hoehe: 400), _bon())]);
      final e = KernErgebnis.ausJson(await const RustErkenner().erkenne(ocr, engine: pipelineEngine));
      expect(e.engine, pipelineEngine);
      expect(e.positionen.map((p) => p.name), ['MILCH', 'MILCH']);
      expect(e.positionen.map((p) => p.quellZeilen), [
        ['p0b0l1', 'p0b1l0'],
        ['p0b0l2', 'p0b1l1'],
      ]);
      expect(e.summeCents, 238);
      expect(e.markt, 'FRISCHMARKT');
      expect(e.belegStatus, BelegStatus.okAuto);
      // Zwischendaten für extraction.lines_json: Zone und Typ je Zeile.
      final zeilen = jsonDecode(e.zeilenJson!) as List;
      expect(zeilen.map((z) => (z as Map)['typ']), ['KOPF', 'ARTIKEL', 'ARTIKEL', 'SUMME']);
    });

    test('Gegenprobe: niedrige OCR-Konfidenz im Namen macht die Position unsicher', () async {
      final bon = _bon();
      final b0 = bon.blocks[0];
      final schlecht = RecognizedText(
        text: '',
        blocks: [
          TextBlock(
            text: '',
            lines: [b0.lines[0], _zeile('MILCH', b0.lines[1].boundingBox, c: 0.6), b0.lines[2], b0.lines[3]],
            boundingBox: b0.boundingBox,
            recognizedLanguages: const [],
            cornerPoints: const [],
          ),
          bon.blocks[1],
        ],
      );
      final ocr = ocrDokument('b1', [(const OcrSeite(breite: 600, hoehe: 400), schlecht)]);
      final e = KernErgebnis.ausJson(await const RustErkenner().erkenne(ocr, engine: pipelineEngine));
      expect(e.positionen.first.konfidenz, Konfidenz.unsicher);
      expect(e.belegStatus, BelegStatus.needsReview);
    });

    test('Pipeline auf einem künstlichen Foto-Testbon (mehrseitig, Schräglage)', () async {
      final ocr = File('../testbons/kuenstlich/K009-foto/ocr.json').readAsStringSync();
      final e = KernErgebnis.ausJson(await const RustErkenner().erkenne(ocr, engine: pipelineEngine));
      expect(e.positionen.length, 22);
      expect(e.ueberlappung, isNotEmpty);
      expect(e.positionen.every((p) => p.quellZeilen.isNotEmpty), isTrue);
    });
  });
}
