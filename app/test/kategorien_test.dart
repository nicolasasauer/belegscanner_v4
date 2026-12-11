// Kategorien (Konzept 8): Regeln plus Lernen, Reihenfolge und Gegenproben.

import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/kategorien/kategorien.dart';
import 'package:flutter_test/flutter_test.dart';

final _ids = {for (final (i, s) in standardKategorien.indexed) s.schluessel: i + 1};
String? _schluessel(int? id) => id == null ? null : standardKategorien[id - 1].schluessel;

void main() {
  final k = Kategorisierer(standardIds: _ids);
  String? kat(String name) => _schluessel(k.fuerArtikel(name)?.$1);

  test('Normierung: klein, Umlaute, Leerraum; Ziffern bleiben', () {
    expect(normiereArtikel('  Bio  Hähnchen-BRUST '), 'bio haehnchen-brust');
    expect(normiereArtikel('Süßkartoffel'), 'suesskartoffel');
    expect(normiereArtikel('MILCH 1,5%'), isNot(normiereArtikel('MILCH 3,5%')));
  });

  test('Stichworte treffen auch in zusammengesetzten Wörtern', () {
    expect(kat('VOLLMILCH 3,5%'), 'milch_eier');
    expect(kat('Bio-Hähnchenbrust'), 'fleisch_fisch');
    expect(kat('BANANEN'), 'obst_gemuese');
    expect(kat('Mineralwasser still'), 'getraenke');
    expect(kat('Toilettenpapier 8er'), 'haushalt');
    expect(kat('ZAHNPASTA'), 'drogerie');
  });

  test('längstes Stichwort gewinnt', () {
    expect(kat('Milchschokolade'), 'suesses_snacks'); // schoko vor milch
    expect(kat('Weintrauben hell'), 'obst_gemuese'); // traube vor wein
    expect(kat('Eistee Pfirsich'), 'getraenke'); // eistee vor eis und tee
  });

  test('Gegenprobe: kurze Stichworte nur am Wortanfang bzw. als Wort', () {
    expect(trifftStichwort('reis 1kg', 'reis'), isTrue);
    expect(trifftStichwort('preis', 'reis'), isFalse);
    expect(trifftStichwort('eis vanille', 'eis'), isTrue);
    expect(trifftStichwort('reis', 'eis'), isFalse);
    expect(trifftStichwort('eier 10er', 'ei'), isFalse);
    expect(trifftStichwort('bio ei', 'ei'), isTrue);
    expect(kat('Eintopf'), isNull);
    expect(kat('XYZ 123'), isNull);
  });

  test('Gelerntes geht vor eigener Regel, eigene Regel vor Stichwort', () {
    final mit = Kategorisierer(
      standardIds: _ids,
      gelernt: {'vollmilch 3,5%': _ids['getraenke']!},
      eigene: [EigeneRegel('milch', _ids['vorrat']!), EigeneRegel('hafermilch', _ids['getraenke']!)],
    );
    expect(mit.fuerArtikel('VOLLMILCH 3,5%'), (_ids['getraenke'], KategorieQuelle.gelernt));
    expect(mit.fuerArtikel('VOLLMILCH 1,5%'), (_ids['vorrat'], KategorieQuelle.nutzer));
    // Längstes eigenes Muster gewinnt.
    expect(mit.fuerArtikel('Hafermilch Barista'), (_ids['getraenke'], KategorieQuelle.nutzer));
    expect(mit.fuerArtikel('Bananen'), (_ids['obst_gemuese'], KategorieQuelle.standard));
  });

  test('Rabatt und Storno erben vom Artikel davor, Pfand hat eine eigene Kategorie', () {
    final r = k.fuerBeleg([
      (PositionsTyp.discount, 'RABATT'), // kein Artikel davor
      (PositionsTyp.article, 'BUTTER'),
      (PositionsTyp.discount, 'RABATT 20%'),
      (PositionsTyp.article, 'MINERALWASSER'),
      (PositionsTyp.deposit, 'PFAND 0,25'),
      (PositionsTyp.storno, 'STORNO'),
      (PositionsTyp.depositReturn, 'LEERGUT'),
      (PositionsTyp.fee, 'TÜTE'),
    ]);
    expect(r[0], isNull);
    expect(r[2], (_ids['milch_eier'], KategorieQuelle.bezug));
    expect(_schluessel(r[4]!.$1), 'pfand');
    // Storno bezieht sich auf den letzten Artikel, nicht auf das Pfand.
    expect(r[5], (_ids['getraenke'], KategorieQuelle.bezug));
    expect(_schluessel(r[6]!.$1), 'pfand');
    expect(_schluessel(r[7]!.$1), 'sonstiges');
  });

  test('jedes Stichwort gehört zu einer mitgelieferten Kategorie und ist normiert', () {
    for (final MapEntry(key: s, value: worte) in standardStichworte.entries) {
      expect(_ids, contains(s));
      for (final w in worte) {
        expect(normiereArtikel(w), w, reason: w);
      }
    }
  });
}
