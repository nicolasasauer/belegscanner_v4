// Schnittstelle zur Erkennung. Die App kennt nur diese Klasse; dahinter
// steht der Rust-Kern (flutter_rust_bridge) oder in Tests eine Attrappe.

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';

import 'rust/api.dart' as rust;
import 'rust/frb_generated.dart';

/// Engine des Platzhalter-Laufs aus M1 (siehe crates/receipt-bridge).
const String platzhalterEngine = 'platzhalter';

/// Positions-Pipeline aus Konzept 3 (Rust, `receipt_core::pipeline`).
const String pipelineEngine = 'pipeline';

abstract interface class Erkenner {
  /// OCR-JSON rein, Ergebnis-JSON mit Prüfungen raus.
  Future<String> erkenne(String ocrJson, {required String engine, String? heute});

  /// Wie [erkenne], mit gelerntem Wissen (Wörterbuch, Händler-Vorlage).
  Future<String> erkenneMitWissen(String ocrJson, {required String engine, required String wissen, String? heute});

  /// Prüft ein korrigiertes Ergebnis neu (alle Prüfregeln, Status).
  Future<String> pruefe(String ergebnisJson, {String? heute});

  /// Lernt aus einem bestätigten Beleg; liefert das neue Wissen.
  Future<String> lerne(String wissen, {required String markt, required String erkannt, required String bestaetigt});

  /// Soll (`schemas/truth.schema.json`) aus einem Ergebnis, mit Bildstellen,
  /// wenn [ocr] dabei ist (Feedback-Export).
  Future<String> sollAusErgebnis(String ergebnisJson, {String? ocr, String? hinweis});
}

/// Erkennung über den Rust-Kern.
class RustErkenner implements Erkenner {
  const RustErkenner();

  static bool _bereit = false;

  /// Lädt die Rust-Bibliothek einmal je Isolate. In Tests auf dem Rechner
  /// wird [bibliothek] aus `target/` übergeben.
  static Future<void> init({ExternalLibrary? bibliothek}) async {
    if (_bereit) return;
    await RustLib.init(externalLibrary: bibliothek);
    _bereit = true;
  }

  static String get kernVersion => rust.kernVersion();

  @override
  Future<String> erkenne(String ocrJson, {required String engine, String? heute}) =>
      rust.erkenne(ocrJson: ocrJson, engine: engine, heute: heute);

  @override
  Future<String> erkenneMitWissen(String ocrJson, {required String engine, required String wissen, String? heute}) =>
      rust.erkenneMitWissen(ocrJson: ocrJson, engine: engine, heute: heute, wissenJson: wissen);

  @override
  Future<String> pruefe(String ergebnisJson, {String? heute}) => rust.pruefe(resultJson: ergebnisJson, heute: heute);

  @override
  Future<String> lerne(String wissen, {required String markt, required String erkannt, required String bestaetigt}) =>
      rust.lerne(wissenJson: wissen, markt: markt, erkanntJson: erkannt, bestaetigtJson: bestaetigt);

  @override
  Future<String> sollAusErgebnis(String ergebnisJson, {String? ocr, String? hinweis}) =>
      rust.sollAusErgebnis(resultJson: ergebnisJson, ocrJson: ocr, hinweis: hinweis);
}
