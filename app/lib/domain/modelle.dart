// Fachliche Typen der App. Die Datenbankwerte (dbWert) entsprechen dem
// Datenmodell aus Konzept 9 und den Formaten in schemas/.

/// Status eines Belegs (Konzept 9, `receipt.status`).
enum BelegStatus {
  queued('queued'),
  processing('processing'),
  needsReview('needs_review'),
  okAuto('ok_auto'),
  okVerified('ok_verified'),
  failed('failed');

  const BelegStatus(this.dbWert);
  final String dbWert;

  static BelegStatus ausDb(String wert) => values.firstWhere((s) => s.dbWert == wert, orElse: () => BelegStatus.failed);

  /// Gehört in den Filter „Braucht Blick“. Ein Beleg mit gescheiterter
  /// Prüfung gilt nie als fertig (Konzept 3.8).
  bool get brauchtBlick => this == needsReview || this == failed;

  /// Wird noch bearbeitet (Warteschlange).
  bool get laeuft => this == queued || this == processing;
}

/// Herkunft eines Belegs (`receipt.source`).
enum BelegQuelle {
  photo('photo'),
  pdf('pdf'),
  ebon('ebon');

  const BelegQuelle(this.dbWert);
  final String dbWert;
  static BelegQuelle ausDb(String w) => values.firstWhere((s) => s.dbWert == w, orElse: () => photo);
}

/// Art einer Datei (`receipt_file.kind`).
enum DateiArt {
  original('original'),
  work('work'),
  photo('photo'),
  pdf('pdf');

  const DateiArt(this.dbWert);
  final String dbWert;
  static DateiArt ausDb(String w) => values.firstWhere((s) => s.dbWert == w, orElse: () => original);
}

/// Typ einer Position (Konzept 3.6, gleiche Werte wie `ItemType` im Kern).
enum PositionsTyp {
  article('article'),
  discount('discount'),
  coupon('coupon'),
  deposit('deposit'),
  depositReturn('deposit_return'),
  storno('storno'),
  fee('fee');

  const PositionsTyp(this.dbWert);
  final String dbWert;
  static PositionsTyp ausDb(String w) => values.firstWhere((s) => s.dbWert == w, orElse: () => article);
}

/// Konfidenzstufe eines Feldes (Konzept 3.8).
enum Konfidenz {
  sicher('sicher'),
  pruefen('pruefen'),
  unsicher('unsicher');

  const Konfidenz(this.dbWert);
  final String dbWert;
  static Konfidenz? ausDb(String? w) =>
      w == null ? null : values.firstWhere((s) => s.dbWert == w, orElse: () => unsicher);
}

/// Ein Beleg, wie die Liste ihn zeigt.
class BelegUebersicht {
  const BelegUebersicht({
    required this.id,
    required this.status,
    this.markt,
    this.datum,
    this.summeCents,
    this.seiten = 1,
  });

  final int id;
  final BelegStatus status;
  final String? markt;
  final DateTime? datum;
  final int? summeCents;
  final int seiten;
}

/// Eine Position, wie die Detailansicht sie zeigt.
class Position {
  const Position({
    required this.id,
    required this.typ,
    required this.name,
    required this.betragCents,
    required this.quellZeilen,
    this.menge,
    this.einzelpreisCents,
    this.steuerKennzeichen,
    this.konfidenz,
  });

  final int id;
  final PositionsTyp typ;
  final String name;
  final int betragCents;

  /// Identität der Position: ihre Quellzeile(n) im Bild.
  final List<String> quellZeilen;
  final double? menge;
  final int? einzelpreisCents;
  final String? steuerKennzeichen;
  final Konfidenz? konfidenz;
}

/// Ergebnis einer Prüfregel (aus `checks` im Ergebnis-JSON).
class Pruefung {
  const Pruefung({required this.name, required this.ausgang, this.erwartetCents, this.istCents, this.nachricht = ''});

  final String name;

  /// `passed`, `failed` oder `skipped`.
  final String ausgang;
  final int? erwartetCents;
  final int? istCents;
  final String nachricht;

  bool get bestanden => ausgang == 'passed';
  bool get gescheitert => ausgang == 'failed';

  factory Pruefung.ausJson(Map<String, dynamic> j) => Pruefung(
    name: j['name'] as String,
    ausgang: j['outcome'] as String,
    erwartetCents: (j['expected_cents'] as num?)?.toInt(),
    istCents: (j['actual_cents'] as num?)?.toInt(),
    nachricht: (j['message'] as String?) ?? '',
  );
}

/// Ein Beleg mit allem, was die Detailansicht braucht.
class BelegDetail {
  const BelegDetail({
    required this.uebersicht,
    required this.bilder,
    required this.positionen,
    required this.pruefungen,
  });

  final BelegUebersicht uebersicht;

  /// Arbeitsbilder je Seite (Dateipfade).
  final List<String> bilder;
  final List<Position> positionen;
  final List<Pruefung> pruefungen;
}
