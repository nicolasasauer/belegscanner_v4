// Typen für Kategorien, Artikel-Auswertung und Preisverlauf (Konzept 12:
// Ausgaben je Artikel und Artikelkategorie, Preisverlauf je Artikel).
//
// Ein „Artikel“ ist hier der normierte Artikelname. Die Auswertung fasst
// Positionen nur für die Anzeige zusammen; in der Datenbank bleibt jede
// Position ein eigener Eintrag mit ihren Quellzeilen.

/// Eine Kategorie (`category`).
class Kategorie {
  const Kategorie({required this.id, required this.name, this.standardSchluessel, this.elternId});

  final int id;

  /// Name aus der Datenbank (bei mitgelieferten Kategorien nur Rückfall).
  final String name;
  final String? standardSchluessel;
  final int? elternId;
}

/// Ein Artikel in der Übersicht „Artikel“.
class ArtikelUebersicht {
  const ArtikelUebersicht({
    required this.schluessel,
    required this.name,
    required this.anzahl,
    required this.summeCents,
    this.kategorieId,
    this.letzterPreisCents,
    this.vorherigerPreisCents,
    this.letztesDatum,
    this.einheit,
  });

  /// Normierter Artikelname.
  final String schluessel;

  /// Name der jüngsten Position.
  final String name;
  final int? kategorieId;

  /// Anzahl der Positionen (Quellzeilen-Einträge), nicht der Menge.
  final int anzahl;
  final int summeCents;

  /// Jüngster und vorheriger Preis je Einheit (Stück, kg, l).
  final int? letzterPreisCents;
  final int? vorherigerPreisCents;
  final DateTime? letztesDatum;
  final String? einheit;

  /// Preisänderung gegenüber dem vorherigen Kauf in Cent.
  int? get aenderungCents =>
      letzterPreisCents == null || vorherigerPreisCents == null ? null : letzterPreisCents! - vorherigerPreisCents!;
}

/// Ein Kauf im Preisverlauf.
class PreisPunkt {
  const PreisPunkt({
    required this.belegId,
    required this.datum,
    required this.preisCents,
    required this.betragCents,
    this.markt,
    this.menge,
    this.einheit,
  });

  final int belegId;
  final DateTime datum;

  /// Preis je Einheit (Stück, kg, l).
  final int preisCents;

  /// Betrag der Position.
  final int betragCents;
  final String? markt;
  final double? menge;
  final String? einheit;
}

/// Preisverlauf eines Artikels, älteste Käufe zuerst.
class ArtikelVerlauf {
  const ArtikelVerlauf({required this.artikel, required this.punkte});

  final ArtikelUebersicht artikel;
  final List<PreisPunkt> punkte;
}

/// Ausgaben einer Kategorie in einem Monat (Rabatte abgezogen).
class KategorieSumme {
  const KategorieSumme({required this.kategorie, required this.summeCents, this.kinder = const []});

  /// `null`: ohne Kategorie.
  final Kategorie? kategorie;

  /// Einschließlich der Unterkategorien.
  final int summeCents;
  final List<KategorieSumme> kinder;
}

/// Monatsübersicht der Ausgaben je Kategorie.
class MonatsAusgaben {
  const MonatsAusgaben({required this.jahr, required this.monat, required this.summen});

  final int jahr;
  final int monat;

  /// Oberste Kategorien, größte zuerst.
  final List<KategorieSumme> summen;

  int get gesamtCents => summen.fold(0, (s, k) => s + k.summeCents);
}
