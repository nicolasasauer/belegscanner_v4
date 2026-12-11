// Golden-Tests je Komponente: hell, dunkel, Schriftgröße 1,0/1,3/2,0, auf
// Handybreite. Überläufe (abgeschnittener Text) lassen den Test scheitern.
//
// Neu erzeugen: flutter test --update-goldens test/komponenten_golden_test.dart

import 'package:belegscanner/design/tokens.dart';
import 'package:belegscanner/screens/katalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'hilfen.dart';

/// Höhe der Testfläche je Komponente bei Schriftgröße 1,0.
const _hoehen = {
  'betrag': 220.0,
  'statuschip': 140.0,
  'abgleich': 220.0,
  'positionszeile': 400.0,
  'positionseditor': 400.0,
  'artikelzeile': 300.0,
  'preisdiagramm': 480.0,
  'belegkarte': 600.0,
  'bildbetrachter': 400.0,
  'leerzustand': 380.0,
  'fehlerzustand': 380.0,
};

void main() {
  final bild = testbonBild();
  for (final e in katalog) {
    group(e.id, () {
      for (final v in varianten) {
        testWidgets(v.name, (tester) async {
          // Textabhängige Komponenten brauchen bei großer Schrift mehr Platz.
          final hoehe = _hoehen[e.id]! * (e.id == 'bildbetrachter' ? 1 : v.schrift);
          setzeFlaeche(tester, Size(handyBreite, hoehe));
          setzeSchrift(tester, v.schrift);
          await tester.pumpWidget(
            imRahmen(
              Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(Abstand.seite),
                  child: Builder(builder: (context) => e.bauen(context, bild)),
                ),
              ),
              helligkeit: v.helligkeit,
            ),
          );
          await bilderLaden(tester, [bild]);
          await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/komponenten/${e.id}_${v.name}.png'));
        });
      }
    });
  }
}
