// Gemeinsame Einrichtung aller Tests: echte Schriften laden (sonst zeigen
// Golden-Bilder nur Kästchen) und Golden-Vergleich mit kleiner Toleranz für
// Rundungsunterschiede zwischen Rechnern.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Erlaubter Anteil abweichender Pixel.
const double goldenToleranz = 0.002;

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _schriftenLaden();
  if (goldenFileComparator is LocalFileComparator) {
    final basis = (goldenFileComparator as LocalFileComparator).basedir;
    goldenFileComparator = _TolerantComparator(basis.resolve('golden_test.dart'));
  }
  await testMain();
}

Future<void> _schriftenLaden() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(f['family'] as String);
    for (final datei in (f['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(datei['asset'] as String));
    }
    await loader.load();
  }
}

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final ergebnis = await GoldenFileComparator.compareLists(imageBytes, await getGoldenBytes(golden));
    if (ergebnis.passed || ergebnis.diffPercent <= goldenToleranz) {
      ergebnis.dispose();
      return true;
    }
    final fehler = await generateFailureOutput(ergebnis, golden, basedir);
    ergebnis.dispose();
    throw FlutterError(fehler);
  }
}
