// Design-Tokens: die einzigen Stellen mit festen Zahlenwerten für Abstände,
// Radien, Höhen und Dauern. Screens und Komponenten nutzen nur diese Werte
// (Konzept 5: „Tokens zentral, keine Einzelwerte in Screens“).

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Abstände im 4/8-dp-Raster.
abstract final class Abstand {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x12 = 48;

  /// Seitenrand der Screens.
  static const double seite = x4;
}

/// Eckenradien.
abstract final class Radien {
  static const double klein = 8;
  static const double mittel = 12;
  static const double gross = 16;
  static const double voll = 999;

  static const BorderRadius kleinRund = BorderRadius.all(Radius.circular(klein));
  static const BorderRadius mittelRund = BorderRadius.all(Radius.circular(mittel));
  static const BorderRadius grossRund = BorderRadius.all(Radius.circular(gross));
}

/// Höhen von Elementen. Feste Höhen sorgen dafür, dass nichts springt,
/// wenn Daten nachladen oder sich ein Status ändert.
///
/// Textabhängige Höhen wachsen mit der Schriftgröße des Systems (sonst
/// würde bei 200 % Text abgeschnitten), hängen aber nie von den Daten ab.
abstract final class Hoehen {
  /// Mindestgröße jeder Tippfläche (Material/Android-Richtlinie).
  static const double tippflaeche = 48;

  /// Sichtbare Höhe eines Statuschips (Tippfläche bleibt 48).
  static const double chip = 32;

  /// Zeichenfläche des Preisdiagramms (ohne Beschriftung).
  static const double diagramm = 160;

  /// Punkte im Preisdiagramm und Balken der Ausgaben.
  static const double punkt = 4;

  /// Icons.
  static const double iconKlein = 16;
  static const double icon = 24;
  static const double iconGross = 48;

  /// Höhe einer Textzeile mit Schriftgröße [schrift] und Zeilenhöhe
  /// [zeilenhoehe] bei der aktuellen Systemschrift.
  /// Aufgerundet auf ganze dp, damit Rundung beim Textsatz nie überläuft.
  static double zeile(BuildContext context, double schrift, double zeilenhoehe) =>
      (MediaQuery.textScalerOf(context).scale(schrift) * zeilenhoehe).ceilToDouble();

  /// Statuschip: eine Zeile Label (12/1,33) plus Rand, mindestens 32.
  static double statusChip(BuildContext context) => math.max(chip, zeile(context, 12, 1.33) + 2 * Abstand.x1);

  /// Belegkarte in der Liste: oben Markt und Betrag, unten Datum und
  /// Statuschip, plus Rand. Gleich hoch, egal welcher Status.
  static double karte(BuildContext context) =>
      2 * Abstand.x3 + zeile(context, 16, 1.5) + Abstand.x1 + math.max(statusChip(context), zeile(context, 14, 1.43));

  /// Positionszeile: eine Zeile Name plus eine Zeile Details.
  static double positionszeile(BuildContext context) =>
      math.max(56, 2 * Abstand.x2 + zeile(context, 16, 1.5) + zeile(context, 12, 1.33));

  /// Abgleich-Leiste unter dem Bild.
  static double abgleichLeiste(BuildContext context) =>
      math.max(tippflaeche + Abstand.x2, 2 * Abstand.x2 + zeile(context, 16, 1.5) + zeile(context, 12, 1.33));
}

/// Dauern für Übergänge (Konzept 5: Animationen ≤ 200 ms).
abstract final class Dauer {
  static const Duration kurz = Duration(milliseconds: 120);
  static const Duration mittel = Duration(milliseconds: 200);
}

/// Größte Schriftskalierung, die die App annimmt.
const double maxSchriftSkalierung = 2.0;
