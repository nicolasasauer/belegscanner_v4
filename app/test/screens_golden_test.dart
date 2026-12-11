// Golden-Tests je Screen (hell, dunkel, Schriftgröße 1,0/1,3/2,0,
// Handybreite). Dazu die Screenshots der Hauptansichten in docs/bilder/ui/
// (2-fache Auflösung, hell und dunkel); auch sie werden geprüft, bleiben also
// aktuell.
//
// Neu erzeugen: flutter test --update-goldens test/screens_golden_test.dart

import 'package:belegscanner/domain/auswertung.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/l10n/generiert/texte.dart';
import 'package:belegscanner/screens/artikel_screen.dart';
import 'package:belegscanner/screens/ausgaben_screen.dart';
import 'package:belegscanner/screens/beispieldaten.dart';
import 'package:belegscanner/screens/detail_screen.dart';
import 'package:belegscanner/screens/katalog_screen.dart';
import 'package:belegscanner/screens/liste_screen.dart';
import 'package:belegscanner/screens/verlauf_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'hilfen.dart';

const _handy = Size(handyBreite, 760);

Future<void> _golden(
  WidgetTester tester,
  String name,
  Variante v,
  Widget screen, {
  List<ImageProvider> bilder = const [],
  String? pfad,
  double dpr = 1,
}) async {
  setzeFlaeche(tester, _handy, dpr: dpr);
  setzeSchrift(tester, v.schrift);
  await tester.pumpWidget(imRahmen(screen, helligkeit: v.helligkeit));
  await bilderLaden(tester, bilder);
  await expectLater(find.byType(MaterialApp), matchesGoldenFile(pfad ?? 'goldens/screens/${name}_${v.name}.png'));
}

BelegDetail _detail({List<Position>? positionen, int? summe = beispielBonsumme, int seiten = 2}) => BelegDetail(
  uebersicht: BelegUebersicht(
    id: 3,
    status: BelegStatus.needsReview,
    markt: 'Frischmarkt Nord',
    datum: DateTime(2026, 12, 9),
    summeCents: summe,
    seiten: seiten,
  ),
  bilder: const [],
  positionen: positionen ?? beispielPositionen,
  pruefungen: const [],
);

/// Hauptnavigation wie in der App, Bereich [i] gewählt.
Widget _nav(int i) => Builder(
  builder: (context) {
    final t = Texte.of(context);
    return NavigationBar(
      selectedIndex: i,
      destinations: [
        NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), label: t.navBelege),
        NavigationDestination(icon: const Icon(Icons.shopping_basket_outlined), label: t.navArtikel),
        NavigationDestination(icon: const Icon(Icons.pie_chart_outline), label: t.navAusgaben),
      ],
    );
  },
);

Widget _artikel() => ArtikelAnsicht(artikel: beispielArtikel, kategorien: beispielKategorien, navigation: _nav(1));
Widget _verlauf() => VerlaufAnsicht(
  verlauf: beispielVerlauf,
  kategorie: beispielKategorien.firstWhere((k) => k.standardSchluessel == 'getraenke'),
  onKategorie: () {},
  onBeleg: (_) {},
);
Widget _ausgaben() => AusgabenAnsicht(
  jahr: 2026,
  monat: 12,
  ausgaben: beispielAusgaben,
  navigation: _nav(2),
  onVorher: () {},
  onNaechster: () {},
);

void main() {
  final seite1 = testbonBild('K023-foto', 1);
  final seite2 = testbonBild('K023-foto', 2);

  for (final v in varianten) {
    group(v.name, () {
      testWidgets('liste', (tester) async {
        await _golden(
          tester,
          'liste',
          v,
          ListeAnsicht(belege: beispielBelege, filter: ListenFilter.alle, jetzt: beispielHeute),
        );
      });
      testWidgets('liste_braucht_blick', (tester) async {
        await _golden(
          tester,
          'liste_braucht_blick',
          v,
          ListeAnsicht(belege: beispielBelege, filter: ListenFilter.brauchtBlick, jetzt: beispielHeute),
        );
      });
      testWidgets('liste_laedt', (tester) async {
        await _golden(
          tester,
          'liste_laedt',
          v,
          ListeAnsicht(belege: null, filter: ListenFilter.alle, jetzt: beispielHeute),
        );
      });
      testWidgets('liste_leer', (tester) async {
        await _golden(
          tester,
          'liste_leer',
          v,
          ListeAnsicht(belege: const [], filter: ListenFilter.alle, jetzt: beispielHeute),
        );
      });
      testWidgets('detail', (tester) async {
        await _golden(
          tester,
          'detail',
          v,
          DetailAnsicht(detail: _detail(), bilder: [seite1, seite2]),
          bilder: [seite1, seite2],
        );
      });
      testWidgets('detail_ohne_positionen', (tester) async {
        await _golden(
          tester,
          'detail_ohne_positionen',
          v,
          DetailAnsicht(
            detail: _detail(positionen: const [], summe: null, seiten: 1),
            bilder: [seite1],
          ),
          bilder: [seite1],
        );
      });
      testWidgets('katalog', (tester) async {
        final bild = testbonBild();
        await _golden(tester, 'katalog', v, KatalogScreen(beispielBild: bild), bilder: [bild]);
      });
      testWidgets('liste_suche', (tester) async {
        await _golden(
          tester,
          'liste_suche',
          v,
          ListeAnsicht(
            belege: [
              for (final b in beispielBelege)
                if (b.markt?.contains('Frisch') ?? false) b,
            ],
            filter: ListenFilter.alle,
            jetzt: beispielHeute,
            suche: 'frisch',
          ),
        );
      });
      testWidgets('liste_suche_leer', (tester) async {
        await _golden(
          tester,
          'liste_suche_leer',
          v,
          ListeAnsicht(belege: const [], filter: ListenFilter.alle, jetzt: beispielHeute, suche: 'kaffee'),
        );
      });
      testWidgets('artikel', (tester) async {
        await _golden(tester, 'artikel', v, _artikel());
      });
      testWidgets('artikel_leer', (tester) async {
        await _golden(tester, 'artikel_leer', v, ArtikelAnsicht(artikel: const [], kategorien: beispielKategorien));
      });
      testWidgets('verlauf', (tester) async {
        await _golden(tester, 'verlauf', v, _verlauf());
      });
      testWidgets('ausgaben', (tester) async {
        await _golden(tester, 'ausgaben', v, _ausgaben());
      });
      testWidgets('ausgaben_leer', (tester) async {
        await _golden(
          tester,
          'ausgaben_leer',
          v,
          const AusgabenAnsicht(jahr: 2026, monat: 10, ausgaben: MonatsAusgaben(jahr: 2026, monat: 10, summen: [])),
        );
      });
    });
  }

  group('Screenshots docs/bilder/ui', () {
    for (final v in varianten.where((v) => v.schrift == 1.0)) {
      final modus = v.helligkeit == Brightness.light ? 'hell' : 'dunkel';
      String pfad(String name) => '../../docs/bilder/ui/${name}_$modus.png';
      testWidgets('liste $modus', (tester) async {
        await _golden(
          tester,
          'liste',
          v,
          ListeAnsicht(belege: beispielBelege, filter: ListenFilter.alle, jetzt: beispielHeute),
          pfad: pfad('liste'),
          dpr: 2,
        );
      });
      testWidgets('detail $modus', (tester) async {
        await _golden(
          tester,
          'detail',
          v,
          DetailAnsicht(detail: _detail(), bilder: [seite1, seite2]),
          bilder: [seite1, seite2],
          pfad: pfad('detail'),
          dpr: 2,
        );
      });
      testWidgets('katalog $modus', (tester) async {
        final bild = testbonBild();
        await _golden(
          tester,
          'katalog',
          v,
          KatalogScreen(beispielBild: bild),
          bilder: [bild],
          pfad: pfad('katalog'),
          dpr: 2,
        );
      });
      for (final (name, screen) in [('artikel', _artikel), ('verlauf', _verlauf), ('ausgaben', _ausgaben)]) {
        testWidgets('$name $modus', (tester) async {
          await _golden(tester, name, v, screen(), pfad: pfad(name), dpr: 2);
        });
      }
    }
  });
}
