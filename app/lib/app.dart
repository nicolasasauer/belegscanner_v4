// Die App: Theme, Lokalisierung, Navigation.

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'daten/datenbank.dart';
import 'design/theme.dart';
import 'design/tokens.dart';
import 'erfassung/erfassung.dart';
import 'erfassung/quellen.dart';
import 'kern/erkenner.dart';
import 'l10n/generiert/texte.dart';
import 'screens/detail_screen.dart';
import 'screens/katalog_screen.dart';
import 'screens/liste_screen.dart';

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
  });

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
    builder: (_) => DetailScreen(db: widget.db, belegId: id, erkenner: widget.erkenner, onFertig: _naechster),
  );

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

  @override
  Widget build(BuildContext context) {
    return BelegRahmen(
      navigatorKey: _nav,
      messengerKey: _messenger,
      home: ListeScreen(
        db: widget.db,
        onScannen: () => _hole(widget.scanner),
        onGalerie: () => _hole(widget.galerie),
        onBeleg: (id) => _nav.currentState!.push(_belegSeite(id)),
        onKatalog: () => _nav.currentState!.push(MaterialPageRoute<void>(builder: (_) => const KatalogScreen())),
      ),
    );
  }
}
