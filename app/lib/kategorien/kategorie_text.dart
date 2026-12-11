// Anzeigename einer Kategorie: mitgelieferte aus den ARB-Dateien, eigene
// mit ihrem Namen aus der Datenbank.

import '../domain/auswertung.dart';
import '../l10n/generiert/texte.dart';

String kategorieText(Texte t, Kategorie? k) {
  if (k == null) return t.kategorieOhne;
  return switch (k.standardSchluessel) {
    'lebensmittel' => t.katLebensmittel,
    'obst_gemuese' => t.katObstGemuese,
    'milch_eier' => t.katMilchEier,
    'fleisch_fisch' => t.katFleischFisch,
    'brot_backwaren' => t.katBrotBackwaren,
    'vorrat' => t.katVorrat,
    'tiefkuehl' => t.katTiefkuehl,
    'suesses_snacks' => t.katSuessesSnacks,
    'getraenke' => t.katGetraenke,
    'drogerie' => t.katDrogerie,
    'haushalt' => t.katHaushalt,
    'pfand' => t.katPfand,
    'sonstiges' => t.katSonstiges,
    _ => k.name,
  };
}
