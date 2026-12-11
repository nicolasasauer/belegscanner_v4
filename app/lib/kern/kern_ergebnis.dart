// Dart-Sicht auf das Ergebnis des Rust-Kerns (`schemas/result.schema.json`).
// Über die Brücke geht nur JSON; hier wird es gelesen.

import 'dart:convert';

import '../domain/modelle.dart';

/// Status, den die Engine selbst meldet (`status` im Ergebnis).
enum KernStatus { ok, needsReview, failed }

class KernPosition {
  const KernPosition({
    required this.typ,
    required this.name,
    required this.betragCents,
    required this.quellZeilen,
    this.menge,
    this.einheit,
    this.einzelpreisCents,
    this.steuerKennzeichen,
    this.konfidenz,
  });

  final PositionsTyp typ;
  final String name;
  final int betragCents;
  final List<String> quellZeilen;
  final double? menge;
  final String? einheit;
  final int? einzelpreisCents;
  final String? steuerKennzeichen;
  final Konfidenz? konfidenz;

  factory KernPosition.ausJson(Map<String, dynamic> j) => KernPosition(
    typ: PositionsTyp.ausDb(j['type'] as String),
    name: j['name'] as String,
    betragCents: (j['amount_cents'] as num).toInt(),
    quellZeilen: [for (final s in (j['source_line_ids'] as List? ?? const [])) s as String],
    menge: (j['qty'] as num?)?.toDouble(),
    einheit: j['unit'] as String?,
    einzelpreisCents: (j['unit_price_cents'] as num?)?.toInt(),
    steuerKennzeichen: j['tax_code'] as String?,
    konfidenz: Konfidenz.ausDb(j['confidence'] as String?),
  );
}

class KernSteuerZeile {
  const KernSteuerZeile({
    this.code,
    required this.satzPromille,
    this.nettoCents,
    this.steuerCents,
    required this.bruttoCents,
  });

  final String? code;
  final int satzPromille;
  final int? nettoCents;
  final int? steuerCents;
  final int bruttoCents;

  factory KernSteuerZeile.ausJson(Map<String, dynamic> j) => KernSteuerZeile(
    code: j['code'] as String?,
    satzPromille: (j['rate_permille'] as num).toInt(),
    nettoCents: (j['net_cents'] as num?)?.toInt(),
    steuerCents: (j['tax_cents'] as num?)?.toInt(),
    bruttoCents: (j['gross_cents'] as num).toInt(),
  );
}

class KernErgebnis {
  const KernErgebnis({
    required this.json,
    required this.engine,
    required this.engineVersion,
    required this.status,
    required this.positionen,
    required this.pruefungen,
    required this.steuer,
    this.markt,
    this.datum,
    this.uhrzeit,
    this.waehrung,
    this.summeCents,
    this.kostenMikroEur = 0,
    this.debug,
  });

  /// Zwischendaten der Engine (bei der Pipeline: Zeilen mit Zone, Typ und
  /// Begründung, Spalten, Überlappung).
  final Map<String, dynamic>? debug;

  /// Zeilen mit Zone, Typ und Begründung (für `extraction.lines_json`).
  String? get zeilenJson => debug?['zeilen'] == null ? null : jsonEncode(debug!['zeilen']);

  /// Betragsspalte je Seite (für `extraction.columns_json`).
  String? get spaltenJson => debug?['spalten'] == null ? null : jsonEncode(debug!['spalten']);

  /// Je Seite ab der zweiten: Zahl der Zeilen, die die Vorseite überlappen.
  List<int> get ueberlappung => [for (final n in (debug?['ueberlappung'] as List? ?? const [])) (n as num).toInt()];

  /// Konfidenz je Position (für `extraction.field_confidence_json`).
  String get feldKonfidenzJson => jsonEncode({
    'positionen': [for (final p in positionen) p.konfidenz?.dbWert],
  });

  /// Das unveränderte Ergebnis-JSON (wird so gespeichert).
  final String json;
  final String engine;
  final String engineVersion;
  final KernStatus status;
  final List<KernPosition> positionen;
  final List<Pruefung> pruefungen;
  final List<KernSteuerZeile> steuer;
  final String? markt;

  /// `JJJJ-MM-TT`.
  final String? datum;

  /// `HH:MM`.
  final String? uhrzeit;
  final String? waehrung;
  final int? summeCents;
  final int kostenMikroEur;

  /// Kaufzeitpunkt aus Datum und Uhrzeit (lokale Zeit), sonst `null`.
  DateTime? get kaufzeitpunkt {
    final d = datum;
    if (d == null) return null;
    return DateTime.tryParse(uhrzeit == null ? d : '${d}T$uhrzeit');
  }

  /// Status für den Beleg. Ein Ergebnis mit gescheiterter Prüfung gilt nie
  /// als fertig, auch wenn die Engine „ok“ meldet (Konzept 3.8).
  BelegStatus get belegStatus {
    if (status == KernStatus.failed) return BelegStatus.failed;
    final gruen =
        status == KernStatus.ok &&
        pruefungen.any((p) => p.name == 'sum' && p.bestanden) &&
        !pruefungen.any((p) => p.gescheitert);
    return gruen ? BelegStatus.okAuto : BelegStatus.needsReview;
  }

  /// Kurzfassung für `receipt.checks_summary`.
  String get pruefungenKurz => jsonEncode({
    'passed': pruefungen.where((p) => p.bestanden).length,
    'failed': pruefungen.where((p) => p.gescheitert).length,
    'skipped': pruefungen.where((p) => !p.bestanden && !p.gescheitert).length,
  });

  /// Nur die Prüfungen als JSON (für `extraction.checks_json`).
  String get pruefungenJson => jsonEncode((jsonDecode(json) as Map<String, dynamic>)['checks'] ?? const []);

  factory KernErgebnis.ausJson(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    final store = (j['store'] as Map<String, dynamic>?) ?? const {};
    return KernErgebnis(
      json: text,
      engine: j['engine'] as String,
      engineVersion: j['engine_version'] as String,
      status: switch (j['status'] as String) {
        'ok' => KernStatus.ok,
        'needs_review' => KernStatus.needsReview,
        _ => KernStatus.failed,
      },
      positionen: [for (final p in (j['items'] as List? ?? const [])) KernPosition.ausJson(p as Map<String, dynamic>)],
      pruefungen: [for (final p in (j['checks'] as List? ?? const [])) Pruefung.ausJson(p as Map<String, dynamic>)],
      steuer: [for (final t in (j['tax'] as List? ?? const [])) KernSteuerZeile.ausJson(t as Map<String, dynamic>)],
      markt: (store['name'] ?? store['chain']) as String?,
      datum: j['date'] as String?,
      uhrzeit: j['time'] as String?,
      waehrung: j['currency'] as String?,
      summeCents: (j['total_cents'] as num?)?.toInt(),
      kostenMikroEur: (j['cost_micro_eur'] as num?)?.toInt() ?? 0,
      debug: j['debug'] is Map<String, dynamic> ? j['debug'] as Map<String, dynamic> : null,
    );
  }
}

/// Eine Seite für die Platzhalter-OCR.
class OcrSeite {
  const OcrSeite({required this.breite, required this.hoehe, this.bild});
  final int breite;
  final int hoehe;
  final String? bild;
}

/// OCR-Dokument ohne Text (`schemas/ocr.schema.json`). In M1 gibt es noch
/// keine Texterkennung in der App; der Platzhalter-Lauf bekommt nur die
/// Seiten. Ab M2 kommt hier die Aufzeichnung von ML Kit hinein.
String platzhalterOcr(String belegId, List<OcrSeite> seiten) => jsonEncode({
  'schema_version': 1,
  'receipt_id': belegId,
  'source': {'engine': 'keine'},
  'pages': [
    for (var i = 0; i < seiten.length; i++)
      {'index': i, 'width': seiten[i].breite, 'height': seiten[i].hoehe, 'image': ?seiten[i].bild, 'blocks': const []},
  ],
});
