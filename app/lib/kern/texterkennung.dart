// Texterkennung (Konzept 3.2): ML Kit Text Recognition v2 auf Wortebene,
// aufgezeichnet im Format `schemas/ocr.schema.json` mit denselben IDs wie
// das Erfassungswerkzeug (android/ocr-erfassung): p{Seite}b{Block}l{Zeile}
// und …w{Wort}. So misst bench genau das, was die App speichert.

import 'dart:convert';
import 'dart:math' show Point;

import 'dart:ui' show Rect;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'kern_ergebnis.dart';

/// Kurzname der Texterkennung in `source.engine`.
const String mlKitEngine = 'mlkit-text-recognition-v2';

abstract interface class TextErkennung {
  /// OCR-Dokument (JSON) für die Seiten eines Belegs.
  Future<String> erkenne(String belegId, List<OcrSeite> seiten);
}

Map<String, Object> _box(Rect r) => {'left': r.left, 'top': r.top, 'right': r.right, 'bottom': r.bottom};

List<Map<String, int>>? _ecken(List<Point<int>> p) => p.length == 4
    ? [
        for (final e in p) {'x': e.x, 'y': e.y},
      ]
    : null;

/// Eine Seite als JSON (rein, ohne Plattform; in Tests prüfbar).
Map<String, Object?> ocrSeite(int index, OcrSeite seite, RecognizedText text) => {
  'index': index,
  'width': seite.breite,
  'height': seite.hoehe,
  'image': ?seite.bild,
  'blocks': [
    for (final (bi, block) in text.blocks.indexed)
      {
        'id': 'p${index}b$bi',
        'bbox': _box(block.boundingBox),
        'lines': [
          for (final (li, line) in block.lines.indexed)
            {
              'id': 'p${index}b${bi}l$li',
              'text': line.text,
              'bbox': _box(line.boundingBox),
              'corners': ?_ecken(line.cornerPoints),
              'confidence': ?line.confidence,
              'angle': ?line.angle,
              'words': [
                for (final (wi, el) in line.elements.indexed)
                  {
                    'id': 'p${index}b${bi}l${li}w$wi',
                    'text': el.text,
                    'bbox': _box(el.boundingBox),
                    'corners': ?_ecken(el.cornerPoints),
                    'confidence': ?el.confidence,
                    'angle': ?el.angle,
                  },
              ],
            },
        ],
      },
  ],
};

/// Ganzes OCR-Dokument aus erkannten Seiten.
String ocrDokument(String belegId, List<(OcrSeite, RecognizedText)> seiten, {DateTime? zeitpunkt}) => jsonEncode({
  'schema_version': 1,
  'receipt_id': belegId,
  'source': {'engine': mlKitEngine, 'device': 'app', 'recorded_at': ?zeitpunkt?.toUtc().toIso8601String()},
  'pages': [for (final (i, (seite, text)) in seiten.indexed) ocrSeite(i, seite, text)],
});

/// ML Kit auf dem Gerät (lateinische Schrift, Modell gebündelt).
class MlKitTextErkennung implements TextErkennung {
  const MlKitTextErkennung();

  @override
  Future<String> erkenne(String belegId, List<OcrSeite> seiten) async {
    final erkenner = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final ergebnisse = <(OcrSeite, RecognizedText)>[];
      for (final s in seiten) {
        final pfad = s.bild;
        if (pfad == null) throw StateError('Seite ohne Bild');
        ergebnisse.add((s, await erkenner.processImage(InputImage.fromFilePath(pfad))));
      }
      return ocrDokument(belegId, ergebnisse, zeitpunkt: DateTime.now());
    } finally {
      await erkenner.close();
    }
  }
}
