// Ganzer Ablauf in der App mit Attrappen für Scanner, Ablage, WorkManager und
// Kern: Scannen → Karte „Wartet“ → Verarbeitung → „Braucht Blick“ → Detail.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:belegscanner/app.dart';
import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/erfassung/ablage.dart';
import 'package:belegscanner/erfassung/erfassung.dart';
import 'package:belegscanner/erfassung/quellen.dart';
import 'package:belegscanner/export/austausch.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/queue/verarbeitung.dart';
import 'package:belegscanner/queue/warteschlange.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'datenbank_test.dart' show ergebnisJson;

class _Quelle implements BildQuelle {
  _Quelle(this.belege);
  final List<List<String>> belege;
  @override
  Future<List<List<String>>> hole() async => belege;
}

class _Ablage implements OriginalAblage {
  @override
  Future<String> speichere(String pfad, {required String name, required String mime}) async => 'content://test/$name';
}

class _Austausch implements DateiAustausch {
  final geteilt = <(String, Uint8List)>[];
  Uint8List? zumImport;

  @override
  Future<void> teile(Uint8List inhalt, String name) async => geteilt.add((name, inhalt));

  @override
  Future<Uint8List?> waehleZip() async => zumImport;
}

class _Schlange implements Warteschlange {
  int angestossen = 0;
  @override
  Future<void> anstossen() async => angestossen++;
}

class _Kern implements Erkenner {
  @override
  Future<String> erkenne(String ocrJson, {required String engine, String? heute}) async => ergebnisJson(
    status: 'needs_review',
    pruefungen: [
      {'name': 'sum', 'outcome': 'passed'},
      {'name': 'amount_column', 'outcome': 'failed'},
    ],
  );

  @override
  Future<String> erkenneMitWissen(String ocrJson, {required String engine, required String wissen, String? heute}) =>
      erkenne(ocrJson, engine: engine, heute: heute);

  @override
  Future<String> pruefe(String ergebnisJson, {String? heute}) async => ergebnisJson;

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

/// Drift arbeitet mit echter Zeit; kurz warten und neu zeichnen.
Future<void> _warte(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Wartet auf [arbeit], die im Testzonen-Takt läuft (Drift-Abfragen der
/// Oberfläche teilen sich die Datenbank mit ihr).
Future<T> _bis<T>(WidgetTester tester, Future<T> arbeit) async {
  T? ergebnis;
  var fertig = false;
  unawaited(
    arbeit.then((e) {
      ergebnis = e;
      fertig = true;
    }),
  );
  for (var i = 0; i < 500 && !fertig; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 5));
  }
  expect(fertig, isTrue, reason: 'Arbeit nicht fertig geworden');
  return ergebnis as T;
}

/// Wartet, bis [bedingung] gilt (Arbeit mit echter Zeit und Dateien).
Future<void> _bisGilt(WidgetTester tester, bool Function() bedingung) async {
  for (var i = 0; i < 400 && !bedingung(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(bedingung(), isTrue, reason: 'Bedingung nicht erfüllt');
  await tester.pumpAndSettle();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Scannen, verarbeiten, Detail öffnen', timeout: const Timeout(Duration(minutes: 2)), (tester) async {
    tester.view.physicalSize = const Size(360, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.localesTestValue = const [Locale('de', 'DE')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    final db = BelegDatenbank(NativeDatabase.memory());
    final schlange = _Schlange();
    final austausch = _Austausch();
    late Directory tmp;
    late String bild;
    await tester.runAsync(() async {
      tmp = await Directory.systemTemp.createTemp('app_test');
      bild = '${tmp.path}/seite.png';
      await File('../testbons/kuenstlich/K001-flach/seite-1.png').copy(bild);
    });
    final dienst = ErfassungsDienst(
      db: db,
      ablage: _Ablage(),
      arbeitsOrdner: Directory('${tmp.path}/arbeit'),
      warteschlange: schlange,
      groesse: (b) async => (400, 900),
    );
    await tester.pumpWidget(
      BelegApp(
        db: db,
        erfassung: dienst,
        scanner: _Quelle([
          [bild],
        ]),
        galerie: _Quelle(const []),
        erkenner: _Kern(),
        austausch: austausch,
      ),
    );
    await _warte(tester);
    expect(find.text('Noch keine Belege'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('Scannen'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await _warte(tester);
    expect(find.text('Wartet'), findsOneWidget);
    expect(find.text('1 Beleg hinzugefügt'), findsOneWidget);
    expect(schlange.angestossen, 1);

    // Was der WorkManager im Hintergrund tut, hier direkt.
    await _bis(tester, Verarbeitung(db: db, erkenner: _Kern()).verarbeiteWartende());
    await _warte(tester);
    expect(find.text('Frischmarkt'), findsOneWidget);
    expect(find.text('Braucht Blick'), findsOneWidget);
    expect(find.text('Braucht Blick (1)'), findsOneWidget);

    // Gleiches Bild noch einmal: Duplikat, kein neuer Beleg.
    await tester.runAsync(() async {
      await tester.tap(find.text('Scannen'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await _warte(tester);
    expect(find.text('1 Bild war schon vorhanden'), findsOneWidget);
    expect(find.text('Frischmarkt'), findsOneWidget);

    await tester.tap(find.text('Frischmarkt'));
    await _warte(tester);
    expect(find.text('2 × MILCH'), findsOneWidget);
    expect(find.text('Summe stimmt'), findsOneWidget);

    // M4: Suche in der Liste.
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await _warte(tester);
    await tester.tap(find.byTooltip('Suchen'));
    await _warte(tester);
    await tester.enterText(find.byType(TextFormField), 'milc');
    await _warte(tester);
    expect(find.text('Frischmarkt'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'kaffee');
    await _warte(tester);
    expect(find.text('Nichts gefunden'), findsOneWidget);
    await tester.tap(find.byTooltip('Zurück'));
    await _warte(tester);
    expect(find.text('Frischmarkt'), findsOneWidget);

    // Artikel → Preisverlauf → Kategorie ändern (wird gelernt).
    await tester.tap(find.text('Artikel'));
    await _warte(tester);
    expect(find.text('Milchprodukte und Eier · 2 Käufe'), findsOneWidget);
    await tester.tap(find.text('MILCH'));
    await _warte(tester);
    expect(find.text('Milchprodukte und Eier'), findsOneWidget);
    await tester.tap(find.text('Kategorie'));
    await _warte(tester);
    await tester.tap(find.text('Getränke'));
    await _warte(tester);
    expect(find.text('Gemerkt: gilt für alle „MILCH“.'), findsOneWidget);
    expect(find.text('Getränke'), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await _warte(tester);
    expect(find.text('Getränke · 2 Käufe'), findsOneWidget);

    // Ausgaben: der Monat des Kaufs (9.12.2026) zeigt die Summe.
    await tester.tap(find.text('Ausgaben'));
    await _warte(tester);
    expect(find.byTooltip('Vorheriger Monat'), findsOneWidget);

    // Export teilt ein ZIP; derselbe Export importiert legt nichts doppelt an.
    await tester.tap(find.text('Belege'));
    await _warte(tester);
    await tester.tap(find.byTooltip('Mehr'));
    await _warte(tester);
    await tester.tap(find.text('Exportieren (ZIP)'));
    await _bisGilt(tester, () => austausch.geteilt.isNotEmpty);
    expect(austausch.geteilt.single.$1, startsWith('belege-'));
    austausch.zumImport = austausch.geteilt.single.$2;
    await tester.tap(find.byTooltip('Mehr'));
    await _warte(tester);
    await tester.tap(find.text('Importieren'));
    await _bisGilt(tester, () => find.text('Keine neuen Belege · 1 war schon vorhanden').evaluate().isNotEmpty);
    expect(find.text('Keine neuen Belege · 1 war schon vorhanden'), findsOneWidget);

    // Erkennung melden: erst nach Rückfrage, dann wird der Fall geteilt.
    await tester.tap(find.text('Frischmarkt'));
    await _warte(tester);
    await tester.tap(find.byTooltip('Mehr'));
    await _warte(tester);
    await tester.tap(find.text('Erkennung melden'));
    await _warte(tester);
    expect(find.text('Erkennung melden?'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await _warte(tester);
    expect(austausch.geteilt.length, 1);
    await tester.tap(find.byTooltip('Mehr'));
    await _warte(tester);
    await tester.tap(find.text('Erkennung melden'));
    await _warte(tester);
    await tester.tap(find.text('Datei erstellen'));
    await _bisGilt(tester, () => austausch.geteilt.length == 2);
    expect(austausch.geteilt.length, 2);
    expect(austausch.geteilt.last.$1, matches(RegExp(r'^app-\d{8}-\d+\.zip$')));

    await tester.pumpWidget(const SizedBox());
    await _bis(tester, db.close());
    await tester.runAsync(() => tmp.delete(recursive: true));
  });
}
