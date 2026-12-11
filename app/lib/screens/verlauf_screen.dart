// Preisverlauf je Artikel (Konzept 12): letzter Preis, Diagramm, Kennzahlen,
// Kategorie (änderbar, wird gelernt) und alle Käufe.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../daten/datenbank.dart';
import '../design/theme.dart';
import '../design/tokens.dart';
import '../domain/auswertung.dart';
import '../kategorien/kategorie_text.dart';
import '../komponenten/artikel_zeile.dart';
import '../komponenten/betrag.dart';
import '../komponenten/format.dart';
import '../komponenten/kategorie_auswahl.dart';
import '../komponenten/preis_diagramm.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';

/// Reine Ansicht (für Golden-Tests ohne Datenbank).
class VerlaufAnsicht extends StatelessWidget {
  const VerlaufAnsicht({
    super.key,
    required this.verlauf,
    required this.kategorie,
    this.fehler = false,
    this.onKategorie,
    this.onBeleg,
  });

  /// `null`: lädt noch.
  final ArtikelVerlauf? verlauf;
  final Kategorie? kategorie;
  final bool fehler;
  final VoidCallback? onKategorie;
  final ValueChanged<int>? onBeleg;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final v = verlauf;
    return Scaffold(
      appBar: AppBar(title: Text(v?.artikel.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis)),
      body: fehler
          ? const FehlerZustand()
          : v == null
          ? const Center(child: CircularProgressIndicator())
          : _inhalt(context, t, v),
    );
  }

  Widget _inhalt(BuildContext context, Texte t, ArtikelVerlauf v) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final z = ZahlenTypo.von(context);
    final a = v.artikel;
    final preise = [for (final p in v.punkte) p.preisCents];
    final einheit = a.einheit;
    final aenderung = aenderungText(context, a.aenderungCents);
    final klein = theme.textTheme.bodySmall!.copyWith(color: s.onSurfaceVariant);
    Widget kennzahl(String titel, String wert) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titel, style: klein),
          Text(wert, style: z.normal, maxLines: 1, softWrap: false, overflow: TextOverflow.fade),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: Abstand.x6),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Abstand.seite, Abstand.x4, Abstand.seite, Abstand.x2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.letzterPreisCents == null ? t.betragUnbekannt : preisText(context, a.letzterPreisCents!, einheit),
                style: z.gross,
              ),
              if (aenderung != null) Text(aenderung, style: klein),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Abstand.seite, vertical: Abstand.x2),
          child: PreisDiagramm(punkte: v.punkte),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Abstand.seite, vertical: Abstand.x2),
          child: Column(
            children: [
              Row(
                children: [
                  kennzahl(t.verlaufKaeufe, '${a.anzahl}'),
                  kennzahl(t.verlaufSumme, betragText(context, a.summeCents)),
                ],
              ),
              const SizedBox(height: Abstand.x3),
              Row(
                children: [
                  kennzahl(t.verlaufGuenstigster, preisText(context, preise.reduce(math.min), einheit)),
                  kennzahl(t.verlaufTeuerster, preisText(context, preise.reduce(math.max), einheit)),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.sell_outlined),
          title: Text(t.kategorieLabel),
          subtitle: Text(kategorieText(t, kategorie)),
          trailing: const Icon(Icons.edit_outlined),
          onTap: onKategorie,
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(Abstand.seite, Abstand.x2, Abstand.seite, Abstand.x1),
          child: Text(t.verlaufListe, style: theme.textTheme.titleSmall),
        ),
        for (final p in v.punkte.reversed)
          ListTile(
            title: Text(p.markt ?? t.marktUnbekannt, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              [
                datumText(context, p.datum),
                if (p.menge != null && p.menge != 1) t.positionMenge(mengeText(context, p.menge!)),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Betrag(p.betragCents),
            onTap: onBeleg == null ? null : () => onBeleg!(p.belegId),
          ),
      ],
    );
  }
}

/// Preisverlauf mit Datenbank.
class VerlaufScreen extends StatefulWidget {
  const VerlaufScreen({super.key, required this.db, required this.schluessel, this.onBeleg, this.onGemerkt});

  final BelegDatenbank db;

  /// Normierter Artikelname.
  final String schluessel;
  final ValueChanged<int>? onBeleg;

  /// Nach dem Ändern der Kategorie (Hinweis „gemerkt“).
  final ValueChanged<String>? onGemerkt;

  @override
  State<VerlaufScreen> createState() => _VerlaufScreenState();
}

class _VerlaufScreenState extends State<VerlaufScreen> {
  late final Stream<ArtikelVerlauf?> _verlauf = widget.db.beobachteVerlauf(widget.schluessel);
  List<Kategorie> _kategorien = const [];

  @override
  void initState() {
    super.initState();
    widget.db.kategorien().then((k) {
      if (mounted) setState(() => _kategorien = k);
    });
  }

  Future<void> _aendere(ArtikelVerlauf v) async {
    final wahl = await waehleKategorie(context, _kategorien, v.artikel.kategorieId);
    if (wahl == null) return;
    await widget.db.setzeKategorie(v.artikel.name, wahl.kategorieId);
    widget.onGemerkt?.call(v.artikel.name);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ArtikelVerlauf?>(
      stream: _verlauf,
      builder: (context, snap) {
        final v = snap.data;
        final kid = v?.artikel.kategorieId;
        return VerlaufAnsicht(
          verlauf: v,
          kategorie: [
            for (final k in _kategorien)
              if (k.id == kid) k,
          ].firstOrNull,
          fehler: snap.hasError,
          onKategorie: v == null ? null : () => _aendere(v),
          onBeleg: widget.onBeleg,
        );
      },
    );
  }
}
