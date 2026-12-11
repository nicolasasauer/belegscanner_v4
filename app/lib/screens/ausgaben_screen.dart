// Ausgaben (Konzept 8 und 12): Monatsübersicht je Kategorie mit
// Unterkategorien. Rabatte zählen bei der Kategorie ihres Artikels.

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../daten/datenbank.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../domain/auswertung.dart';
import '../kategorien/kategorie_text.dart';
import '../komponenten/betrag.dart';
import '../komponenten/format.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';

/// Reine Ansicht (für Golden-Tests ohne Datenbank).
class AusgabenAnsicht extends StatelessWidget {
  const AusgabenAnsicht({
    super.key,
    required this.jahr,
    required this.monat,
    required this.ausgaben,
    this.fehler = false,
    this.onVorher,
    this.onNaechster,
    this.navigation,
  });

  final int jahr;
  final int monat;

  /// `null`: lädt noch.
  final MonatsAusgaben? ausgaben;
  final bool fehler;
  final VoidCallback? onVorher;
  final VoidCallback? onNaechster;
  final Widget? navigation;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    final monatText = DateFormat.yMMMM(Localizations.localeOf(context).toLanguageTag()).format(DateTime(jahr, monat));
    return Scaffold(
      appBar: AppBar(title: Text(t.ausgabenTitel)),
      bottomNavigationBar: navigation,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Abstand.x1),
            child: Row(
              children: [
                IconButton(onPressed: onVorher, tooltip: t.monatVorher, icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: Text(
                    monatText,
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(onPressed: onNaechster, tooltip: t.monatNaechster, icon: const Icon(Icons.chevron_right)),
              ],
            ),
          ),
          Expanded(child: _inhalt(context, t)),
        ],
      ),
    );
  }

  Widget _inhalt(BuildContext context, Texte t) {
    if (fehler) return const FehlerZustand();
    final a = ausgaben;
    if (a == null) return const Center(child: CircularProgressIndicator());
    if (a.summen.isEmpty) {
      return LeerZustand(symbol: Icons.pie_chart_outline, titel: t.leerAusgabenTitel, text: t.leerAusgabenText);
    }
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final gesamt = a.gesamtCents;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Abstand.seite, Abstand.x2, Abstand.seite, Abstand.x6),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(child: Text(t.ausgabenGesamt, style: theme.textTheme.titleMedium)),
            Betrag(gesamt, groesse: BetragGroesse.gross),
          ],
        ),
        const SizedBox(height: Abstand.x4),
        for (final k in a.summen) ...[
          _Zeile(text: kategorieText(t, k.kategorie), cents: k.summeCents, stark: true),
          Padding(
            padding: const EdgeInsets.only(bottom: Abstand.x2),
            child: ClipRRect(
              borderRadius: Radien.kleinRund,
              child: LinearProgressIndicator(
                value: gesamt <= 0 ? 0 : (k.summeCents / gesamt).clamp(0.0, 1.0),
                minHeight: Hoehen.punkt,
                backgroundColor: s.surfaceContainerHighest,
              ),
            ),
          ),
          for (final u in k.kinder)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: Abstand.x4),
              child: _Zeile(text: kategorieText(t, u.kategorie), cents: u.summeCents),
            ),
          const SizedBox(height: Abstand.x3),
        ],
      ],
    );
  }
}

class _Zeile extends StatelessWidget {
  const _Zeile({required this.text, required this.cents, this.stark = false});

  final String text;
  final int cents;
  final bool stark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final z = ZahlenTypo.von(context);
    final stil = stark
        ? theme.textTheme.bodyLarge
        : theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Abstand.x1),
      child: Row(
        children: [
          Expanded(
            child: Text(text, style: stil, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: Abstand.x3),
          Text(
            betragText(context, cents),
            style: (stark ? z.normal : z.klein).copyWith(color: stil?.color),
            maxLines: 1,
            softWrap: false,
          ),
        ],
      ),
    );
  }
}

/// Ausgaben mit Datenbank; startet im Monat von [heute].
class AusgabenScreen extends StatefulWidget {
  const AusgabenScreen({super.key, required this.db, required this.heute, this.navigation});

  final BelegDatenbank db;
  final DateTime heute;
  final Widget? navigation;

  @override
  State<AusgabenScreen> createState() => _AusgabenScreenState();
}

class _AusgabenScreenState extends State<AusgabenScreen> {
  late var _monat = DateTime(widget.heute.year, widget.heute.month);
  late var _ausgaben = widget.db.beobachteAusgaben(_monat.year, _monat.month);

  void _gehe(int schritt) => setState(() {
    _monat = DateTime(_monat.year, _monat.month + schritt);
    _ausgaben = widget.db.beobachteAusgaben(_monat.year, _monat.month);
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<MonatsAusgaben>(
      key: ValueKey(_monat),
      stream: _ausgaben,
      builder: (context, snap) => AusgabenAnsicht(
        jahr: _monat.year,
        monat: _monat.month,
        ausgaben: snap.data,
        fehler: snap.hasError,
        onVorher: () => _gehe(-1),
        onNaechster: () => _gehe(1),
        navigation: widget.navigation,
      ),
    );
  }
}
