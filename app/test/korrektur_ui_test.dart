// Korrektur-Oberfläche: Bearbeitungszeile, Wischen mit Rückgängig, Kopplung
// Bild ↔ Position, Goldens (hell, dunkel, Schrift 1,0/1,3/2,0) und
// Bedienbarkeit. Der Kern ist hier eine Attrappe; die Regeln selbst prüft
// test/korrektur_test.dart mit dem echten Rust-Kern.

import 'dart:io';

import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:belegscanner/komponenten/bild_betrachter.dart';
import 'package:belegscanner/komponenten/positions_editor.dart';
import 'package:belegscanner/komponenten/positions_zeile.dart';
import 'package:belegscanner/korrektur/bearbeitung.dart';
import 'package:belegscanner/screens/korrektur_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'hilfen.dart';

class _Kern implements Erkenner {
  int geprueft = 0;
  @override
  Future<String> erkenne(String ocrJson, {required String engine, String? heute}) async => throw UnimplementedError();
  @override
  Future<String> erkenneMitWissen(String ocrJson, {required String engine, required String wissen, String? heute}) =>
      throw UnimplementedError();
  @override
  Future<String> pruefe(String ergebnisJson, {String? heute}) async {
    geprueft++;
    return ergebnisJson;
  }

  @override
  Future<String> lerne(
    String wissen, {
    required String markt,
    required String erkannt,
    required String bestaetigt,
  }) async => wissen;

  @override
  Future<String> sollAusErgebnis(String ergebnisJson, {String? ocr, String? hinweis}) async => '{}';
}

class _Speicher implements KorrekturSpeicher {
  final arten = <String>[];
  @override
  Future<void> speichere(KernErgebnis stand, {required bool bestaetigt}) async {}
  @override
  Future<void> protokolliere(String art, {String? vorher, String? nachher, List<String> zeilen = const []}) async =>
      arten.add(art);
}

final _ergebnis = File('test/fixtures/korrektur_k001_foto.json').readAsStringSync();
final _lage = BildLage.ausOcr(File('../testbons/kuenstlich/K001-foto/ocr.json').readAsStringSync());

void main() {
  final bild = testbonBild('K001-foto');

  Future<(Bearbeitung, _Speicher)> zeige(
    WidgetTester tester, {
    Variante v = const Variante(Brightness.light, 1.0),
    double dpr = 1,
  }) async {
    final speicher = _Speicher();
    final b = Bearbeitung(ergebnisJson: _ergebnis, erkenner: _Kern(), speicher: speicher);
    setzeFlaeche(tester, const Size(handyBreite, 760), dpr: dpr);
    setzeSchrift(tester, v.schrift);
    await tester.pumpWidget(
      imRahmen(
        KorrekturAnsicht(bearbeitung: b, bilder: [bild], lage: _lage, onFertig: () {}),
        helligkeit: v.helligkeit,
      ),
    );
    await bilderLaden(tester, [bild]);
    return (b, speicher);
  }

  testWidgets('Antippen öffnet die Bearbeitungszeile und rahmt die Quellzeilen im Bild ein', (tester) async {
    await zeige(tester);
    expect(find.byType(PositionsEditor), findsNothing);
    await tester.tap(find.text('BUTTER'));
    await tester.pumpAndSettle();
    expect(find.byType(PositionsEditor), findsOneWidget);
    final betrachter = tester.widget<BildBetrachter>(find.byType(BildBetrachter));
    final gewaehlt = betrachter.marken.where((m) => m.art == MarkenArt.gewaehlt).toList();
    expect(gewaehlt, isNotEmpty);
    // Die Quellzeilen von BUTTER sind eingerahmt.
    expect(gewaehlt.map((m) => m.rechteck), contains(_lage.zeilen['p0b3l4']!.$2));
    // Der Betrag ohne Position (Pfand) ist gestrichelt markiert.
    expect(betrachter.marken.where((m) => m.art == MarkenArt.offen), isNotEmpty);
  });

  testWidgets('Betrag ändern läuft über den Kern und wird protokolliert', (tester) async {
    final (b, speicher) = await zeige(tester);
    await tester.tap(find.text('BUTTER'));
    await tester.pumpAndSettle();
    final betrag = find.widgetWithText(TextField, 'Betrag');
    await tester.enterText(betrag, '2,09');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(b.ergebnis.positionen[3].betragCents, 209);
    expect(speicher.arten, contains('aendern'));
  });

  testWidgets('Wischen entfernt als „kein Artikel“, Rückgängig holt die Position zurück', (tester) async {
    final (b, _) = await zeige(tester);
    final vorher = b.positionen.length;
    // In die Einzelansicht wechseln, damit jede Zeile wischbar ist.
    await tester.tap(find.byTooltip('Einzeln anzeigen'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('BUTTER'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(b.positionen.length, vorher - 1);
    expect(find.text('Als „kein Artikel“ entfernt'), findsOneWidget);
    await tester.tap(find.text('Rückgängig').last);
    await tester.pumpAndSettle();
    expect(b.positionen.length, vorher);
  });

  testWidgets('Tippen ins Bild wählt die Position dieser Zeile', (tester) async {
    await zeige(tester);
    final betrachter = tester.widget<BildBetrachter>(find.byType(BildBetrachter));
    final (seite, rechteck) = _lage.zeilen['p0b3l4']!; // BUTTER
    betrachter.onTippen!(seite, rechteck.center);
    await tester.pumpAndSettle();
    final editor = tester.widget<PositionsEditor>(find.byType(PositionsEditor));
    expect(editor.position.name, 'BUTTER');
    // Gegenprobe: Tippen neben jede Zeile wählt nichts anderes.
    betrachter.onTippen!(seite, const Offset(1, 1));
    await tester.pumpAndSettle();
    expect(tester.widget<PositionsEditor>(find.byType(PositionsEditor)).position.name, 'BUTTER');
  });

  testWidgets('Betrag ohne Position übernehmen', (tester) async {
    final (b, _) = await zeige(tester);
    final vorher = b.positionen.length;
    await tester.scrollUntilVisible(
      find.byTooltip('Als Position übernehmen'),
      200,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.byTooltip('Als Position übernehmen'));
    await tester.pumpAndSettle();
    expect(b.positionen.length, vorher + 1);
    expect(b.offeneZeilen, isEmpty);
  });

  testWidgets('Lange drücken wählt mehrere aus, Zusammenführen vereint sie', (tester) async {
    final (b, _) = await zeige(tester);
    await tester.tap(find.byTooltip('Einzeln anzeigen'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('BUTTER'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BROETCHEN'));
    await tester.pumpAndSettle();
    expect(find.text('2 ausgewählt'), findsOneWidget);
    final vorher = b.positionen.length;
    await tester.tap(find.byTooltip('Zusammenführen'));
    await tester.pumpAndSettle();
    expect(b.positionen.length, vorher - 1);
  });

  for (final helligkeit in Brightness.values) {
    testWidgets('Bedienbarkeit (${helligkeit.name}): Tippflächen, Beschriftungen, Kontrast', (tester) async {
      final semantik = tester.ensureSemantics();
      await zeige(tester, v: Variante(helligkeit, 1));
      await tester.tap(find.text('BUTTER'));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantik.dispose();
    });
  }

  group('Goldens', () {
    for (final v in varianten) {
      testWidgets('korrektur ${v.name}', (tester) async {
        await zeige(tester, v: v);
        await tester.tap(find.byType(PositionsZeile).at(2));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/screens/korrektur_${v.name}.png'));
      });
    }
    for (final v in varianten.where((v) => v.schrift == 1.0)) {
      final modus = v.helligkeit == Brightness.light ? 'hell' : 'dunkel';
      testWidgets('Screenshot korrektur $modus', (tester) async {
        await zeige(tester, v: v, dpr: 2);
        await tester.tap(find.byType(PositionsZeile).at(2));
        await tester.pumpAndSettle();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('../../docs/bilder/ui/korrektur_$modus.png'));
      });
    }
  });
}
