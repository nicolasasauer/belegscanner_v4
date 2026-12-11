// Die App: Theme, Lokalisierung, Navigation.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'daten/datenbank.dart';
import 'design/theme.dart';
import 'design/tokens.dart';
import 'erfassung/erfassung.dart';
import 'erfassung/quellen.dart';
import 'export/austausch.dart';
import 'export/export.dart';
import 'export/feedback.dart';
import 'export/import.dart';
import 'kern/erkenner.dart';
import 'l10n/generiert/texte.dart';
import 'screens/artikel_screen.dart';
import 'screens/ausgaben_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/katalog_screen.dart';
import 'screens/liste_screen.dart';
import 'screens/verlauf_screen.dart';

/// Lokalisierung und Theme für die App und für Tests.
class BelegRahmen extends StatelessWidget {
  const BelegRahmen({
    super.key,
    required this.home,
    this.themeMode = ThemeMode.system,
    this.locale,
    this.navigatorKey,
    this.messengerKey,
  });

  final Widget home;
  final ThemeMode themeMode;
  final Locale? locale;
  final GlobalKey<NavigatorState>? navigatorKey;
  final GlobalKey<ScaffoldMessengerState>? messengerKey;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      onGenerateTitle: (context) => Texte.of(context).appTitel,
      debugShowCheckedModeBanner: false,
      theme: belegTheme(Brightness.light),
      darkTheme: belegTheme(Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: Texte.supportedLocales,
      localizationsDelegates: const [Texte.delegate, ...GlobalMaterialLocalizations.delegates],
      // Systemschrift bis 200 % mitgehen, darüber begrenzen.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final skala = math.min(mq.textScaler.scale(1), maxSchriftSkalierung);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(skala)),
          child: child!,
        );
      },
      home: home,
    );
  }
}

class BelegApp extends StatefulWidget {
  const BelegApp({
    super.key,
    required this.db,
    required this.erfassung,
    required this.scanner,
    required this.galerie,
    this.erkenner = const RustErkenner(),
    this.teilen,
    this.austausch = const SystemAustausch(),
  });

  /// Teilen (Export, Feedback) und Datei wählen (Import).
  final DateiAustausch austausch;

  /// Rust-Kern für Neuprüfung und Lernen in der Korrektur.
  final Erkenner erkenner;

  final BelegDatenbank db;
  final ErfassungsDienst erfassung;
  final BildQuelle scanner;
  final BildQuelle galerie;
  final TeilenZiel? teilen;

  @override
  State<BelegApp> createState() => _BelegAppState();
}

class _BelegAppState extends State<BelegApp> {
  final _nav = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<List<List<String>>>? _teilen;

  @override
  void initState() {
    super.initState();
    final teilen = widget.teilen;
    if (teilen != null) {
      teilen.beimStart().then(_uebernimm);
      _teilen = teilen.laufend().listen(_uebernimm);
    }
  }

  @override
  void dispose() {
    _teilen?.cancel();
    super.dispose();
  }

  Future<void> _hole(BildQuelle q) async {
    try {
      await _uebernimm(await q.hole(), leerMelden: true);
    } catch (_) {
      _melde((t) => t.erfassungFehler);
    }
  }

  Future<void> _uebernimm(List<List<String>> belege, {bool leerMelden = false}) async {
    if (belege.isEmpty) {
      if (leerMelden) _melde((t) => t.erfassungAbgebrochen);
      return;
    }
    final b = await widget.erfassung.uebernimm(belege);
    _melde(
      (t) => [
        if (b.neueBelege.isNotEmpty || b.duplikate == 0) t.erfassungHinzugefuegt(b.neueBelege.length),
        if (b.duplikate > 0) t.erfassungDuplikate(b.duplikate),
      ].join(' · '),
    );
  }

  void _melde(String Function(Texte) text) {
    final ctx = _nav.currentContext;
    if (ctx == null) return;
    _messenger.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text(Texte.of(ctx)))));
  }

  Route<void> _belegSeite(int id) => MaterialPageRoute<void>(
    builder: (_) =>
        DetailScreen(db: widget.db, belegId: id, erkenner: widget.erkenner, onFertig: _naechster, onMelden: _melden),
  );

  Future<void> _exportiere() async {
    _melde((t) => t.exportLaeuft);
    try {
      final jetzt = DateTime.now();
      final zip = await ExportDienst(db: widget.db).erstelle(jetzt: jetzt);
      await widget.austausch.teile(zip, exportDateiname(jetzt));
    } catch (_) {
      _melde((t) => t.exportFehler);
    }
  }

  Future<void> _importiere() async {
    final zip = await widget.austausch.waehleZip();
    if (zip == null) return;
    try {
      final b = await ImportDienst(db: widget.db, arbeitsOrdner: widget.erfassung.arbeitsOrdner).importiere(zip);
      _melde((t) => [t.importNeu(b.neu), if (b.bekannt > 0) t.importBekannt(b.bekannt)].join(' · '));
      // Importierte Belege ohne Erkennung stehen in der Warteschlange.
      if (b.neu > 0) await widget.erfassung.warteschlange.anstossen();
    } on ImportFehler {
      _melde((t) => t.importFehler);
    }
  }

  /// „Erkennung melden“: nach Rückfrage den Fallordner als ZIP teilen.
  Future<void> _melden(int belegId) async {
    final ctx = _nav.currentContext;
    if (ctx == null) return;
    final t = Texte.of(ctx);
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (context) => AlertDialog(
        title: Text(t.meldenTitel),
        content: Text(t.meldenText),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(t.aktionAbbrechen)),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(t.meldenOk)),
        ],
      ),
    );
    if (ok != true) return;
    final fall = await FeedbackDienst(db: widget.db, erkenner: widget.erkenner).erstelle(belegId);
    if (fall == null) {
      _melde((t) => t.meldenNichtMoeglich);
      return;
    }
    await widget.austausch.teile(fall.$2, fall.$1);
  }

  /// Nach „Fertig“: nächster Beleg in „Braucht Blick“, sonst zurück zur Liste.
  Future<void> _naechster(int fertig) async {
    final naechster = await widget.db.naechsterBrauchtBlick(nach: fertig);
    if (naechster != null) {
      await _nav.currentState!.pushReplacement(_belegSeite(naechster));
    } else {
      _nav.currentState!.pop();
      _melde((t) => t.alleGeprueft);
    }
  }

  Route<void> _verlaufSeite(String schluessel) => MaterialPageRoute<void>(
    builder: (_) => VerlaufScreen(
      db: widget.db,
      schluessel: schluessel,
      onBeleg: (id) => _nav.currentState!.push(_belegSeite(id)),
      onGemerkt: (name) => _melde((t) => t.kategorieGemerkt(name)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BelegRahmen(
      navigatorKey: _nav,
      messengerKey: _messenger,
      home: HauptScreen(
        bereiche: [
          (nav) => ListeScreen(
            db: widget.db,
            onScannen: () => _hole(widget.scanner),
            onGalerie: () => _hole(widget.galerie),
            onBeleg: (id) => _nav.currentState!.push(_belegSeite(id)),
            onKatalog: () => _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const KatalogScreen())),
            onExport: _exportiere,
            onImport: _importiere,
            navigation: nav,
          ),
          (nav) => ArtikelScreen(
            db: widget.db,
            onArtikel: (s) => _nav.currentState!.push(_verlaufSeite(s)),
            navigation: nav,
          ),
          (nav) => AusgabenScreen(db: widget.db, heute: DateTime.now(), navigation: nav),
        ],
      ),
    );
  }
}

/// Hauptnavigation unten: Belege, Artikel, Ausgaben. Die Bereiche bleiben
/// erhalten (Suche, Scrollstand), wenn man wechselt.
class HauptScreen extends StatefulWidget {
  const HauptScreen({super.key, required this.bereiche});

  /// Belege, Artikel, Ausgaben; jeder Bereich bekommt die Navigationsleiste
  /// für sein eigenes Scaffold (so weichen Knöpfe Hinweisen unten aus).
  final List<Widget Function(Widget navigation)> bereiche;

  @override
  State<HauptScreen> createState() => _HauptScreenState();
}

class _HauptScreenState extends State<HauptScreen> {
  var _bereich = 0;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final nav = NavigationBar(
      selectedIndex: _bereich,
      onDestinationSelected: (i) => setState(() => _bereich = i),
      destinations: [
        NavigationDestination(icon: const Icon(Icons.receipt_long_outlined), label: t.navBelege),
        NavigationDestination(icon: const Icon(Icons.shopping_basket_outlined), label: t.navArtikel),
        NavigationDestination(icon: const Icon(Icons.pie_chart_outline), label: t.navAusgaben),
      ],
    );
    // Hinweise erscheinen in jedem Bereich; Heldenanimationen nur im
    // sichtbaren, sonst stoßen gleiche Hinweise beim Seitenwechsel zusammen.
    return IndexedStack(
      index: _bereich,
      children: [for (final (i, b) in widget.bereiche.indexed) HeroMode(enabled: i == _bereich, child: b(nav))],
    );
  }
}
