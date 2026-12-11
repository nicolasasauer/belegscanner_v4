// Kategorien (Konzept 8): hierarchisch, Regeln plus Lernen.
//
// Reihenfolge je Artikel: gelernte Regel (gleicher Artikelname) → eigene
// Regel („Name enthält …“, längstes Muster gewinnt) → mitgelieferte
// Stichworte (längstes Stichwort gewinnt) → ohne Kategorie. Rabatt, Coupon
// und Storno erben die Kategorie des Artikels davor; Pfand hat eine eigene.
//
// Die Kategorie wird aus den Regeln abgeleitet und bei jedem Schreiben der
// Positionen neu bestimmt. Dadurch bleibt sie nach Korrekturen erhalten,
// ohne dass Positionen nach Namen zusammengelegt werden: jede Position
// bleibt ein eigener Eintrag mit ihren Quellzeilen.

import '../domain/modelle.dart';

/// Eine mitgelieferte Kategorie. Der Anzeigename steht in den ARB-Dateien.
class StandardKategorie {
  const StandardKategorie(this.schluessel, {this.eltern});
  final String schluessel;
  final String? eltern;
}

/// Mitgelieferte Kategorien in Anzeigereihenfolge (Eltern vor Kindern).
const standardKategorien = [
  StandardKategorie('lebensmittel'),
  StandardKategorie('obst_gemuese', eltern: 'lebensmittel'),
  StandardKategorie('milch_eier', eltern: 'lebensmittel'),
  StandardKategorie('fleisch_fisch', eltern: 'lebensmittel'),
  StandardKategorie('brot_backwaren', eltern: 'lebensmittel'),
  StandardKategorie('vorrat', eltern: 'lebensmittel'),
  StandardKategorie('tiefkuehl', eltern: 'lebensmittel'),
  StandardKategorie('suesses_snacks', eltern: 'lebensmittel'),
  StandardKategorie('getraenke'),
  StandardKategorie('drogerie'),
  StandardKategorie('haushalt'),
  StandardKategorie('pfand'),
  StandardKategorie('sonstiges'),
];

/// Stichworte je mitgelieferter Kategorie, in normierter Form (siehe
/// [normiereArtikel]). Stichworte ab 5 Zeichen treffen auch mitten im Wort
/// („vollmilch“), kürzere nur am Wortanfang („eis“ trifft nicht „reis“),
/// solche mit 2 Zeichen nur als ganzes Wort („ei“, nicht „eintopf“).
const standardStichworte = <String, List<String>>{
  'obst_gemuese': [
    'apfel', 'aepfel', 'banane', 'birne', 'tomate', 'gurke', 'paprika', 'zwiebel', 'kartoffel', 'salat', //
    'moehre', 'karotte', 'zitrone', 'orange', 'mandarine', 'traube', 'erdbeer', 'himbeer', 'heidelbeer', //
    'pilz', 'champignon', 'avocado', 'brokkoli', 'zucchini', 'knoblauch', 'lauch', 'spinat', 'kiwi', //
    'mango', 'ananas', 'melone', 'radieschen', 'kohl', 'obst', 'gemuese',
  ],
  'milch_eier': [
    'milch', 'joghurt', 'jogurt', 'quark', 'kaese', 'butter', 'sahne', 'schmand', 'mozzarella', 'gouda', //
    'feta', 'skyr', 'kefir', 'eier', 'ei', 'margarine', 'frischkaese',
  ],
  'fleisch_fisch': [
    'haehnchen', 'huhn', 'pute', 'rind', 'schwein', 'hack', 'wurst', 'schinken', 'salami', 'lachs', //
    'fisch', 'thunfisch', 'steak', 'schnitzel', 'garnele', 'speck', 'gulasch', 'filet',
  ],
  'brot_backwaren': [
    'brot', 'broetchen', 'toast', 'croissant', 'brezel', 'laugen', 'baguette', 'kuchen', 'semmel', //
    'ciabatta', 'wrap',
  ],
  'vorrat': [
    'nudel', 'spaghetti', 'penne', 'fusilli', 'reis', 'mehl', 'zucker', 'oel', 'olivenoel', 'essig', //
    'salz', 'pfeffer', 'ketchup', 'senf', 'mayo', 'konserve', 'tomatenmark', 'passata', 'muesli', //
    'haferflocken', 'honig', 'marmelade', 'konfituere', 'linsen', 'bohnen', 'mais', 'bruehe', 'gewuerz', //
    'cornflakes', 'nuss', 'nuesse', 'mandel',
  ],
  'tiefkuehl': ['tk', 'tiefkuehl', 'pizza', 'pommes', 'fischstaebchen'],
  'suesses_snacks': [
    'schoko', 'keks', 'chips', 'gummib', 'bonbon', 'eis', 'riegel', 'praline', 'waffel', 'lakritz', //
    'popcorn', 'cracker', 'salzstangen', 'nougat',
  ],
  'getraenke': [
    'wasser', 'saft', 'cola', 'bier', 'wein', 'limo', 'kaffee', 'tee', 'sprudel', 'schorle', 'sekt', //
    'eistee', 'mineral', 'pils', 'radler', 'energy', 'smoothie', 'espresso',
  ],
  'drogerie': [
    'shampoo', 'duschgel', 'zahnpasta', 'zahncreme', 'zahnbuerste', 'seife', 'deo', 'windel', //
    'rasier', 'pflaster', 'taschentuch', 'taschentuecher', 'wattepad', 'spuelung', 'lotion', 'tampon', //
    'binden', 'sonnenschutz',
  ],
  'haushalt': [
    'spuelmittel', 'waschmittel', 'muellbeutel', 'kuechenrolle', 'toilettenpapier', 'klopapier', //
    'schwamm', 'folie', 'batterie', 'kerze', 'reiniger', 'tabs', 'weichspueler', 'gluehbirne',
  ],
};

/// Normiert einen Artikelnamen für Regeln und Auswertungen: klein, Umlaute
/// ausgeschrieben, Leerraum zusammengefasst. Ziffern bleiben erhalten
/// („milch 1,5%“ und „milch 3,5%“ sind verschiedene Artikel).
String normiereArtikel(String name) {
  final klein = name
      .toLowerCase()
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss');
  return klein.replaceAll(RegExp(r'\s+'), ' ').trim();
}

final _wortGrenze = RegExp(r'[^a-z0-9]');

/// Trifft [stichwort] den normierten Namen [norm]?
bool trifftStichwort(String norm, String stichwort) {
  if (stichwort.length >= 5) return norm.contains(stichwort);
  var i = norm.indexOf(stichwort);
  while (i >= 0) {
    final ende = i + stichwort.length;
    final vorn = i == 0 || _wortGrenze.hasMatch(norm[i - 1]);
    final hinten = stichwort.length > 2 || ende == norm.length || _wortGrenze.hasMatch(norm[ende]);
    if (vorn && hinten) return true;
    i = norm.indexOf(stichwort, i + 1);
  }
  return false;
}

/// Herkunft einer Kategorie an einer Position (`item.category_source`).
enum KategorieQuelle {
  gelernt('gelernt'),
  nutzer('nutzer'),
  standard('standard'),
  bezug('bezug');

  const KategorieQuelle(this.dbWert);
  final String dbWert;
}

/// Eine eigene Regel „Name enthält [muster]“.
class EigeneRegel {
  const EigeneRegel(this.muster, this.kategorieId);
  final String muster;
  final int kategorieId;
}

/// Bestimmt die Kategorie je Position aus Regeln und Gelerntem.
class Kategorisierer {
  Kategorisierer({required this.standardIds, this.gelernt = const {}, List<EigeneRegel> eigene = const []})
    : _eigene = [...eigene]..sort((a, b) => b.muster.length.compareTo(a.muster.length));

  /// Schlüssel der mitgelieferten Kategorie → id in der Datenbank.
  final Map<String, int> standardIds;

  /// Normierter Artikelname → Kategorie (vom Nutzer gelernt).
  final Map<String, int> gelernt;
  final List<EigeneRegel> _eigene;

  /// Kategorie eines Artikels nach Name, ohne Bezug auf andere Positionen.
  (int, KategorieQuelle)? fuerArtikel(String name) {
    final norm = normiereArtikel(name);
    final g = gelernt[norm];
    if (g != null) return (g, KategorieQuelle.gelernt);
    for (final r in _eigene) {
      if (norm.contains(r.muster)) return (r.kategorieId, KategorieQuelle.nutzer);
    }
    String? bester;
    var laenge = 0;
    for (final MapEntry(key: schluessel, value: worte) in standardStichworte.entries) {
      for (final w in worte) {
        if (w.length > laenge && trifftStichwort(norm, w)) {
          bester = schluessel;
          laenge = w.length;
        }
      }
    }
    final id = bester == null ? null : standardIds[bester];
    return id == null ? null : (id, KategorieQuelle.standard);
  }

  /// Kategorien für alle Positionen eines Belegs in Bon-Reihenfolge.
  List<(int, KategorieQuelle)?> fuerBeleg(List<(PositionsTyp, String)> positionen) {
    final ergebnis = <(int, KategorieQuelle)?>[];
    int? letzterArtikel;
    for (final (typ, name) in positionen) {
      final k = switch (typ) {
        PositionsTyp.article => fuerArtikel(name),
        PositionsTyp.deposit || PositionsTyp.depositReturn => _standard('pfand'),
        PositionsTyp.fee => _standard('sonstiges'),
        PositionsTyp.discount ||
        PositionsTyp.coupon ||
        PositionsTyp.storno => letzterArtikel == null ? null : (letzterArtikel, KategorieQuelle.bezug),
      };
      if (typ == PositionsTyp.article) letzterArtikel = k?.$1;
      ergebnis.add(k);
    }
    return ergebnis;
  }

  (int, KategorieQuelle)? _standard(String schluessel) {
    final id = standardIds[schluessel];
    return id == null ? null : (id, KategorieQuelle.standard);
  }
}
