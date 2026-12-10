// Ausgedachte Beispieldaten für den Komponentenkatalog und die
// Golden-Tests. Keine echten Belege: Märkte und Artikel sind erfunden.

import '../domain/modelle.dart';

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
