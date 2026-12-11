// Stärkere Stufe (Konzept 3.10, M5): KI als Zeilen-Beschrifter.
//
// Stand M5a: nur Schnittstelle und Attrappe, kein Netz, keine Schlüssel.
// Protokoll und Prüfung liegen im Rust-Kern (`receipt_core::stufe`), die App
// verbindet nur: Ist der Beleg lokal nicht grün und hat der Nutzer die Stufe
// freigegeben, geht eine Anfrage an einen [Beschrifter]; seine Antwort prüft
// der Kern (Grounding, alle Prüfregeln) und nimmt das Ergebnis mit mehr
// bestandenen Prüfungen. Ein Fehler des Beschrifters (Netz, Zeitüberschreitung)
// lässt das lokale Ergebnis stehen. Siehe docs/STUFE.md.

import '../kern/rust/api.dart' as rust;

/// Funktionen des Kerns für die Stufe (in Tests der echte Kern).
abstract interface class StufenKern {
  Future<bool> noetig(String ergebnisJson);
  Future<String> anfrage(String ocrJson, String ergebnisJson);
  Future<String> anwenden({
    required String ocrJson,
    required String anfrageJson,
    required String antwortJson,
    required String ergebnisJson,
    String? heute,
  });
  Future<String> attrappe(String anfrageJson, String ergebnisJson);
}

class RustStufenKern implements StufenKern {
  const RustStufenKern();

  @override
  Future<bool> noetig(String ergebnisJson) => rust.stufeNoetig(resultJson: ergebnisJson);

  @override
  Future<String> anfrage(String ocrJson, String ergebnisJson) =>
      rust.stufeAnfrage(ocrJson: ocrJson, resultJson: ergebnisJson);

  @override
  Future<String> anwenden({
    required String ocrJson,
    required String anfrageJson,
    required String antwortJson,
    required String ergebnisJson,
    String? heute,
  }) => rust.stufeAnwenden(
    ocrJson: ocrJson,
    anfrageJson: anfrageJson,
    antwortJson: antwortJson,
    resultJson: ergebnisJson,
    heute: heute,
  );

  @override
  Future<String> attrappe(String anfrageJson, String ergebnisJson) =>
      rust.stufeAttrappe(anfrageJson: anfrageJson, resultJson: ergebnisJson);
}

/// Was ein Beschrifter bekommt.
class BeschriftAuftrag {
  const BeschriftAuftrag({required this.anfrageJson, required this.lokalJson, this.bilder = const []});

  /// Anfrage nach `schemas/stufe-anfrage.schema.json`.
  final String anfrageJson;

  /// Lokales Ergebnis (nur für die Attrappe; ein echter Beschrifter bekommt
  /// es nicht).
  final String lokalJson;

  /// Arbeitsbilder je Seite (für die Bildausschnitte).
  final List<String> bilder;
}

/// Ein Zeilen-Beschrifter: Cloudflare Worker, Heimserver oder Attrappe.
abstract interface class Beschrifter {
  /// Antwort nach `schemas/stufe-antwort.schema.json`.
  Future<String> beschrifte(BeschriftAuftrag auftrag);
}

/// Attrappe ohne Netz und ohne Modell: beschriftet die Zeilen wie die lokale
/// Erkennung. Für Schnittstelle und Tests; verbessert nie ein Ergebnis.
class AttrappeBeschrifter implements Beschrifter {
  const AttrappeBeschrifter({this.kern = const RustStufenKern()});
  final StufenKern kern;

  @override
  Future<String> beschrifte(BeschriftAuftrag auftrag) => kern.attrappe(auftrag.anfrageJson, auftrag.lokalJson);
}

/// Verbindet lokale Erkennung, Freigabe, Beschrifter und Prüfung im Kern.
class StufenDienst {
  StufenDienst({required this.beschrifter, required this.freigegeben, this.kern = const RustStufenKern()});

  final Beschrifter beschrifter;
  final StufenKern kern;

  /// Hat der Nutzer die Stufe freigegeben? Ohne Freigabe verlässt nichts
  /// das Gerät (Konzept 3.10, 12).
  final Future<bool> Function() freigegeben;

  /// Liefert das gewählte Ergebnis-JSON: das lokale, wenn die Stufe nicht
  /// nötig, nicht freigegeben oder nicht erreichbar ist.
  Future<String> verbessere({
    required String ocrJson,
    required String ergebnisJson,
    List<String> bilder = const [],
    String? heute,
  }) async {
    if (!await kern.noetig(ergebnisJson)) return ergebnisJson;
    if (!await freigegeben()) return ergebnisJson;
    final anfrage = await kern.anfrage(ocrJson, ergebnisJson);
    final String antwort;
    try {
      antwort = await beschrifter.beschrifte(
        BeschriftAuftrag(anfrageJson: anfrage, lokalJson: ergebnisJson, bilder: bilder),
      );
    } catch (_) {
      return ergebnisJson;
    }
    try {
      return await kern.anwenden(
        ocrJson: ocrJson,
        anfrageJson: anfrage,
        antwortJson: antwort,
        ergebnisJson: ergebnisJson,
        heute: heute,
      );
    } catch (_) {
      // Unlesbare Antwort: lokal bleibt.
      return ergebnisJson;
    }
  }
}
