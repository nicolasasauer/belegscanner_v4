// Hilfen für Widget- und Golden-Tests.

import 'dart:io';

import 'package:belegscanner/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Handybreite in dp (typisches Android-Gerät).
const double handyBreite = 360;

/// Varianten der Golden-Tests: hell/dunkel × Schriftgröße 1,0/1,3/2,0.
class Variante {
  const Variante(this.helligkeit, this.schrift);
  final Brightness helligkeit;
  final double schrift;

  String get name => '${helligkeit == Brightness.light ? 'hell' : 'dunkel'}_${schrift.toStringAsFixed(1)}';
}

const varianten = [
  Variante(Brightness.light, 1.0),
  Variante(Brightness.light, 1.3),
  Variante(Brightness.light, 2.0),
  Variante(Brightness.dark, 1.0),
  Variante(Brightness.dark, 1.3),
  Variante(Brightness.dark, 2.0),
];

/// Setzt die Fläche des Testgeräts.
void setzeFlaeche(WidgetTester tester, Size groesse, {double dpr = 1}) {
  tester.view.physicalSize = groesse * dpr;
  tester.view.devicePixelRatio = dpr;
  addTearDown(tester.view.reset);
}

/// Setzt die Schriftgröße des Systems.
void setzeSchrift(WidgetTester tester, double schrift) {
  tester.platformDispatcher.textScaleFactorTestValue = schrift;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Baut [kind] im Rahmen der App (Theme, Lokalisierung).
Widget imRahmen(Widget kind, {Brightness helligkeit = Brightness.light, Locale locale = const Locale('de')}) {
  return BelegRahmen(
    home: kind,
    locale: locale,
    themeMode: helligkeit == Brightness.light ? ThemeMode.light : ThemeMode.dark,
  );
}

/// Künstlicher Testbon aus testbons/kuenstlich (kein echter Beleg).
MemoryImage testbonBild([String fall = 'K001-foto', int seite = 1]) {
  final datei = File('../testbons/kuenstlich/$fall/seite-$seite.${fall.endsWith('flach') ? 'png' : 'jpg'}');
  return MemoryImage(datei.readAsBytesSync());
}

/// Lädt Bilder vorab, damit Golden-Bilder nicht den Ladezustand zeigen.
Future<void> bilderLaden(WidgetTester tester, List<ImageProvider> bilder) async {
  await tester.runAsync(() async {
    for (final b in bilder) {
      final element = tester.element(find.byType(Navigator).first);
      await precacheImage(b, element);
    }
  });
  await tester.pumpAndSettle();
}
