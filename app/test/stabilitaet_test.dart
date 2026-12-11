// Ruhe und Bedienbarkeit (Konzept 5): nichts springt, feste Höhen,
// Tippflächen ≥ 48 dp, Beschriftungen für TalkBack, Kontrast.

import 'package:belegscanner/design/tokens.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/domain/positionen.dart';
import 'package:belegscanner/kategorien/kategorie_text.dart';
import 'package:belegscanner/komponenten/abgleich_leiste.dart';
import 'package:belegscanner/komponenten/artikel_zeile.dart';
import 'package:belegscanner/komponenten/kategorie_auswahl.dart';
import 'package:belegscanner/komponenten/beleg_karte.dart';
import 'package:belegscanner/komponenten/positions_zeile.dart';
import 'package:belegscanner/komponenten/status_chip.dart';
import 'package:belegscanner/l10n/generiert/texte.dart';
import 'package:belegscanner/screens/artikel_screen.dart';
import 'package:belegscanner/screens/ausgaben_screen.dart';
import 'package:belegscanner/screens/beispieldaten.dart';
import 'package:belegscanner/screens/detail_screen.dart';
import 'package:belegscanner/screens/liste_screen.dart';
import 'package:belegscanner/screens/verlauf_screen.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'hilfen.dart';

Future<Size> _groesse(WidgetTester tester, Widget w, {double schrift = 1}) async {
  setzeFlaeche(tester, const Size(handyBreite, 800));
  setzeSchrift(tester, schrift);
  await tester.pumpWidget(
    imRahmen(
      Scaffold(
        body: Align(alignment: Alignment.topCenter, child: w),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getSize(find.byWidget(w));
}

void main() {
  for (final schrift in [1.0, 1.3, 2.0]) {
    group('Schrift $schrift', () {
      testWidgets('Belegkarte: gleiche Höhe für jeden Status und beim Laden', (tester) async {
        final hoehen = <double>{};
        for (final b in [null, ...beispielBelege]) {
          hoehen.add((await _groesse(tester, BelegKarte(beleg: b), schrift: schrift)).height);
        }
        expect(hoehen.length, 1, reason: 'Höhen: $hoehen');
        for (final s in BelegStatus.values) {
          final b = BelegUebersicht(id: 1, status: s, markt: 'M', datum: DateTime(2026), summeCents: 1);
          expect((await _groesse(tester, BelegKarte(beleg: b), schrift: schrift)).height, hoehen.single);
        }
      });

      testWidgets('Abgleich-Leiste: gleiche Höhe in jedem Zustand', (tester) async {
        final hoehen = {
          (await _groesse(
            tester,
            AbgleichLeiste(bonCents: 100, positionenCents: 100, onNaechstesProblem: () {}),
            schrift: schrift,
          )).height,
          (await _groesse(
            tester,
            AbgleichLeiste(bonCents: 100, positionenCents: 90, onNaechstesProblem: () {}),
            schrift: schrift,
          )).height,
          (await _groesse(tester, const AbgleichLeiste(bonCents: null, positionenCents: 90), schrift: schrift)).height,
        };
        expect(hoehen.length, 1, reason: 'Höhen: $hoehen');
        expect(hoehen.single, greaterThanOrEqualTo(Hoehen.tippflaeche));
      });

      testWidgets('Positionszeile: gleiche Höhe mit und ohne Menge, Gruppe, Konfidenz', (tester) async {
        final hoehen = <double>{};
        for (final g in gruppiere(beispielPositionen)) {
          hoehen.add(
            (await _groesse(
              tester,
              PositionsZeile(gruppe: g, onTap: () {}),
              schrift: schrift,
            )).height,
          );
        }
        expect(hoehen.length, 1, reason: 'Höhen: $hoehen');
        expect(hoehen.single, greaterThanOrEqualTo(Hoehen.tippflaeche));
      });

      testWidgets('Artikelzeile: gleiche Höhe mit und ohne Änderung, Einheit, Kategorie', (tester) async {
        final hoehen = <double>{};
        for (final a in beispielArtikel) {
          hoehen.add(
            (await _groesse(
              tester,
              ArtikelZeile(artikel: a, kategorie: 'K', onTap: () {}),
              schrift: schrift,
            )).height,
          );
        }
        expect(hoehen.length, 1, reason: 'Höhen: $hoehen');
        expect(hoehen.single, greaterThanOrEqualTo(Hoehen.tippflaeche));
      });

      testWidgets('Statuschip: gleiche Höhe für jeden Status', (tester) async {
        final hoehen = <double>{};
        for (final s in BelegStatus.values) {
          hoehen.add((await _groesse(tester, StatusChip(s), schrift: schrift)).height);
        }
        expect(hoehen.length, 1);
      });
    });
  }

  testWidgets('Gegenprobe: die Messung erkennt unterschiedliche Höhen', (tester) async {
    final a = await _groesse(tester, const SizedBox(height: 10, width: 10));
    final b = await _groesse(tester, const SizedBox(height: 12, width: 10));
    expect(a.height, isNot(b.height));
  });

  for (final helligkeit in Brightness.values) {
    group(helligkeit.name, () {
      Future<void> screen(WidgetTester tester, Widget w) async {
        setzeFlaeche(tester, const Size(handyBreite, 760));
        await tester.pumpWidget(imRahmen(w, helligkeit: helligkeit));
        await tester.pumpAndSettle();
      }

      final screens = <String, Widget Function()>{
        'Liste': () => ListeAnsicht(
          belege: beispielBelege,
          filter: ListenFilter.alle,
          jetzt: beispielHeute,
          onBeleg: (_) {},
          onScannen: () {},
          onGalerie: () {},
          onFilter: (_) {},
        ),
        'Liste leer': () =>
            ListeAnsicht(belege: const [], filter: ListenFilter.alle, jetzt: beispielHeute, onScannen: () {}),
        'Detail': () => DetailAnsicht(
          detail: BelegDetail(
            uebersicht: BelegUebersicht(
              id: 1,
              status: BelegStatus.needsReview,
              markt: 'M',
              summeCents: beispielBonsumme,
            ),
            bilder: const [],
            positionen: beispielPositionen,
            pruefungen: const [],
          ),
          bilder: const [],
        ),
        'Liste Suche': () => ListeAnsicht(
          belege: beispielBelege.take(2).toList(),
          filter: ListenFilter.alle,
          jetzt: beispielHeute,
          suche: 'frisch',
          onSuche: (_) {},
          onScannen: () {},
          onFilter: (_) {},
        ),
        'Artikel': () => ArtikelAnsicht(artikel: beispielArtikel, kategorien: beispielKategorien, onArtikel: (_) {}),
        'Preisverlauf': () => VerlaufAnsicht(
          verlauf: beispielVerlauf,
          kategorie: beispielKategorien.first,
          onKategorie: () {},
          onBeleg: (_) {},
        ),
        'Ausgaben': () =>
            AusgabenAnsicht(jahr: 2026, monat: 12, ausgaben: beispielAusgaben, onVorher: () {}, onNaechster: () {}),
        'Kategorie-Auswahl': () => Scaffold(
          body: KategorieAuswahl(kategorien: beispielKategorien, aktuell: 2, onWahl: (_) {}),
        ),
      };

      for (final e in screens.entries) {
        testWidgets('${e.key}: Tippflächen ≥ 48 dp, beschriftet, Kontrast', (tester) async {
          final semantik = tester.ensureSemantics();
          await screen(tester, e.value());
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          semantik.dispose();
        });
      }
    });
  }

  testWidgets('TalkBack: Belegkarte und Position werden vollständig vorgelesen', (tester) async {
    final semantik = tester.ensureSemantics();
    await _groesse(tester, BelegKarte(beleg: beispielBelege[2], onTap: () {}));
    final karte = find.bySemanticsLabel('Frischmarkt Nord, 9.12.2026, 23,47\u00A0€, Braucht Blick');
    expect(karte, findsOneWidget);
    expect(
      tester.getSemantics(karte),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        label: 'Frischmarkt Nord, 9.12.2026, 23,47\u00A0€, Braucht Blick',
      ),
    );
    await _groesse(tester, PositionsZeile(gruppe: gruppiere(beispielPositionen).first, onTap: () {}));
    final zeile = find.bySemanticsLabel(RegExp(r'^2 × Milch 3,5 % 1 l, .*2,38'));
    expect(zeile, findsOneWidget);
    final daten = tester.getSemantics(zeile).getSemanticsData();
    expect(daten.hasAction(SemanticsAction.tap), isTrue);
    expect(daten.flagsCollection.isButton, isTrue);
    semantik.dispose();
  });

  testWidgets('Gegenprobe: zu kleine Tippfläche fällt auf', (tester) async {
    setzeFlaeche(tester, const Size(handyBreite, 300));
    await tester.pumpWidget(
      imRahmen(
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: GestureDetector(
                onTap: () {},
                child: const ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      ),
    );
    final semantik = tester.ensureSemantics();
    final ergebnis = await androidTapTargetGuideline.evaluate(tester);
    expect(ergebnis.passed, isFalse);
    semantik.dispose();
  });

  testWidgets('„Nächstes Problem“ wählt die nächste unsichere Position', (tester) async {
    setzeFlaeche(tester, const Size(handyBreite, 760));
    await tester.pumpWidget(
      imRahmen(
        DetailAnsicht(
          detail: BelegDetail(
            uebersicht: const BelegUebersicht(id: 1, status: BelegStatus.needsReview, summeCents: beispielBonsumme),
            bilder: const [],
            positionen: beispielPositionen,
            pruefungen: const [],
          ),
          bilder: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Nächstes Problem'));
    await tester.pumpAndSettle();
    final gewaehlt = tester.widgetList<PositionsZeile>(find.byType(PositionsZeile)).where((z) => z.ausgewaehlt);
    expect(gewaehlt.single.gruppe.erste.name, 'Spülmittel Zitrone');
    await tester.tap(find.byTooltip('Nächstes Problem'));
    await tester.pumpAndSettle();
    final zweite = tester.widgetList<PositionsZeile>(find.byType(PositionsZeile)).where((z) => z.ausgewaehlt);
    expect(zweite.single.gruppe.erste.name, startsWith('Brot'));
  });

  test('Tokens liegen im 4/8-dp-Raster', () {
    for (final w in [
      Abstand.x1,
      Abstand.x2,
      Abstand.x3,
      Abstand.x4,
      Abstand.x5,
      Abstand.x6,
      Abstand.x8,
      Abstand.x12,
      Hoehen.tippflaeche,
      Hoehen.chip,
    ]) {
      expect(w % 4, 0, reason: '$w');
    }
    expect(Dauer.mittel.inMilliseconds, lessThanOrEqualTo(200));
  });

  testWidgets('TalkBack: Artikelzeile liest Name, Kategorie, Käufe, Preis und Änderung vor', (tester) async {
    final semantik = tester.ensureSemantics();
    final a = beispielArtikel[2];
    await _groesse(tester, ArtikelZeile(artikel: a, kategorie: 'Obst und Gemüse', onTap: () {}));
    final zeile = find.bySemanticsLabel(
      'Äpfel Elstar, Obst und Gemüse, 3 Käufe, zuletzt 2,29\u00A0€/kg, −0,30\u00A0€ seit letztem Kauf',
    );
    expect(zeile, findsOneWidget);
    expect(tester.getSemantics(zeile).getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantik.dispose();
  });

  testWidgets('Kategorie-Auswahl: Unterkategorien unter ihrer Hauptkategorie, Wahl wird gemeldet', (tester) async {
    final baum = kategorieBaum(beispielKategorien);
    expect(baum.length, beispielKategorien.length);
    expect(
      [for (final (k, t) in baum.take(3)) (k.standardSchluessel, t)],
      [('lebensmittel', 0), ('obst_gemuese', 1), ('milch_eier', 1)],
    );
    KategorieWahl? wahl;
    setzeFlaeche(tester, const Size(handyBreite, 1200));
    await tester.pumpWidget(
      imRahmen(
        Scaffold(
          body: Builder(
            builder: (context) =>
                KategorieAuswahl(kategorien: beispielKategorien, aktuell: null, onWahl: (w) => wahl = w),
          ),
        ),
      ),
    );
    final t = lookupTexte(const Locale('de'));
    await tester.tap(find.text(kategorieText(t, beispielKategorien[8])));
    expect(wahl!.kategorieId, beispielKategorien[8].id);
    await tester.tap(find.text(t.kategorieOhne));
    expect(wahl!.kategorieId, isNull);
  });
}
