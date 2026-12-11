// Ausgedachte Beispieldaten für den Komponentenkatalog und die
// Golden-Tests. Keine echten Belege: Märkte und Artikel sind erfunden.

import '../domain/auswertung.dart';
import '../domain/modelle.dart';
import '../kategorien/kategorien.dart';

final DateTime beispielHeute = DateTime(2026, 12, 10, 18, 30);

final List<BelegUebersicht> beispielBelege = [
  BelegUebersicht(id: 1, status: BelegStatus.processing, seiten: 2),
  const BelegUebersicht(id: 2, status: BelegStatus.queued),
  BelegUebersicht(
    id: 3,
    status: BelegStatus.needsReview,
    markt: 'Frischmarkt Nord',
    datum: DateTime(2026, 12, 9),
    summeCents: 2347,
  ),
  BelegUebersicht(
    id: 4,
    status: BelegStatus.okAuto,
    markt: 'Drogerie Am Platz',
    datum: DateTime(2026, 12, 8),
    summeCents: 1189,
  ),
  BelegUebersicht(
    id: 5,
    status: BelegStatus.okVerified,
    markt: 'Baumarkt Süd mit sehr langem Filialnamen',
    datum: DateTime(2026, 12, 2),
    summeCents: 12999,
    seiten: 3,
  ),
  BelegUebersicht(id: 6, status: BelegStatus.failed, datum: DateTime(2026, 11, 28)),
  BelegUebersicht(
    id: 7,
    status: BelegStatus.okAuto,
    markt: 'Bäckerei Korn',
    datum: DateTime(2026, 11, 20),
    summeCents: 435,
  ),
];

Position _p(
  int id,
  String name,
  int cents,
  List<String> zeilen, {
  PositionsTyp typ = PositionsTyp.article,
  double? menge,
  int? ep,
  String? st = 'A',
  Konfidenz? k,
}) => Position(
  id: id,
  typ: typ,
  name: name,
  betragCents: cents,
  quellZeilen: zeilen,
  menge: menge,
  einzelpreisCents: ep,
  steuerKennzeichen: st,
  konfidenz: k,
);

/// Positionen eines erfundenen Bons: zweimal Milch (zwei Quellzeilen),
/// Mengenzeile, Pfand, Rabatt und eine unsichere Position.
final List<Position> beispielPositionen = [
  _p(1, 'Milch 3,5 % 1 l', 119, ['L3'], st: 'B'),
  _p(2, 'Milch 3,5 % 1 l', 119, ['L4'], st: 'B'),
  _p(3, 'Äpfel Elstar', 258, ['L5', 'L6'], menge: 2, ep: 129, st: 'B'),
  _p(4, 'Spülmittel Zitrone', 189, ['L7'], k: Konfidenz.pruefen),
  _p(5, 'Pfand Einweg', 25, ['L8'], typ: PositionsTyp.deposit),
  _p(6, 'Preisvorteil', -30, ['L9'], typ: PositionsTyp.discount),
  _p(7, 'Brot Dinkel 500 g', 349, ['L10'], st: 'B', k: Konfidenz.unsicher),
  _p(8, 'Kaffee gemahlen', 649, ['L11']),
  _p(9, 'Tragetasche', 20, ['L12'], typ: PositionsTyp.fee),
];

/// Bonsumme; den Positionen fehlen 1,29 € (eine nicht erkannte Position),
/// damit die Abgleich-Leiste eine Differenz zeigt.
const int beispielBonsumme = 1827;

/// Mitgelieferte Kategorien mit festen ids (1, 2, …) wie in einer neuen
/// Datenbank.
final List<Kategorie> beispielKategorien = [
  for (final (i, k) in standardKategorien.indexed)
    Kategorie(
      id: i + 1,
      name: k.schluessel,
      standardSchluessel: k.schluessel,
      elternId: k.eltern == null ? null : standardKategorien.indexWhere((e) => e.schluessel == k.eltern) + 1,
    ),
];

int _kat(String schluessel) => beispielKategorien.firstWhere((k) => k.standardSchluessel == schluessel).id;

/// Artikel-Übersicht mit Preisänderungen in beide Richtungen.
final List<ArtikelUebersicht> beispielArtikel = [
  ArtikelUebersicht(
    schluessel: 'kaffee gemahlen',
    name: 'Kaffee gemahlen',
    kategorieId: _kat('getraenke'),
    anzahl: 4,
    summeCents: 2596,
    letzterPreisCents: 699,
    vorherigerPreisCents: 649,
    letztesDatum: DateTime(2026, 12, 9),
  ),
  ArtikelUebersicht(
    schluessel: 'milch 3,5 % 1 l',
    name: 'Milch 3,5 % 1 l',
    kategorieId: _kat('milch_eier'),
    anzahl: 12,
    summeCents: 1428,
    letzterPreisCents: 119,
    vorherigerPreisCents: 119,
    letztesDatum: DateTime(2026, 12, 9),
  ),
  ArtikelUebersicht(
    schluessel: 'aepfel elstar',
    name: 'Äpfel Elstar',
    kategorieId: _kat('obst_gemuese'),
    anzahl: 3,
    summeCents: 774,
    letzterPreisCents: 229,
    vorherigerPreisCents: 259,
    letztesDatum: DateTime(2026, 12, 9),
    einheit: 'kg',
  ),
  ArtikelUebersicht(
    schluessel: 'spuelmittel zitrone',
    name: 'Spülmittel Zitrone mit sehr langem Namen',
    kategorieId: _kat('haushalt'),
    anzahl: 1,
    summeCents: 189,
    letzterPreisCents: 189,
    letztesDatum: DateTime(2026, 12, 8),
  ),
  ArtikelUebersicht(
    schluessel: 'xy 123',
    name: 'XY 123',
    anzahl: 2,
    summeCents: 178,
    letzterPreisCents: 89,
    vorherigerPreisCents: 89,
    letztesDatum: DateTime(2026, 11, 20),
  ),
];

/// Preisverlauf zu „Kaffee gemahlen“.
final ArtikelVerlauf beispielVerlauf = ArtikelVerlauf(
  artikel: beispielArtikel.first,
  punkte: [
    PreisPunkt(belegId: 11, datum: DateTime(2026, 8, 14), preisCents: 599, betragCents: 599, markt: 'Frischmarkt Nord'),
    PreisPunkt(belegId: 12, datum: DateTime(2026, 9, 30), preisCents: 649, betragCents: 649, markt: 'Markt Süd'),
    PreisPunkt(
      belegId: 13,
      datum: DateTime(2026, 11, 2),
      preisCents: 649,
      betragCents: 1298,
      markt: 'Frischmarkt Nord',
      menge: 2,
    ),
    PreisPunkt(belegId: 3, datum: DateTime(2026, 12, 9), preisCents: 699, betragCents: 699, markt: 'Frischmarkt Nord'),
  ],
);

KategorieSumme _summe(String schluessel, int cents, [List<KategorieSumme> kinder = const []]) => KategorieSumme(
  kategorie: beispielKategorien.firstWhere((k) => k.standardSchluessel == schluessel),
  summeCents: cents,
  kinder: kinder,
);

/// Ausgaben im Dezember 2026.
final MonatsAusgaben beispielAusgaben = MonatsAusgaben(
  jahr: 2026,
  monat: 12,
  summen: [
    _summe('lebensmittel', 8735, [
      _summe('milch_eier', 2140),
      _summe('obst_gemuese', 1988),
      _summe('brot_backwaren', 1210),
      _summe('vorrat', 997),
    ]),
    _summe('getraenke', 2296),
    _summe('drogerie', 1189),
    const KategorieSumme(kategorie: null, summeCents: 349),
    _summe('pfand', 25),
  ],
);
