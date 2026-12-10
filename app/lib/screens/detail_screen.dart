// Belegansicht (Konzept 4): oben das Bild (etwa 45 % Höhe, Zoom), darunter
// fest die Abgleich-Leiste, unten die Positionen. Die Korrektur-UI (Kopplung
// Bild ↔ Position, teilen, zusammenführen) folgt in M3.

import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../daten/datenbank.dart';
import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../domain/positionen.dart';
import '../komponenten/abgleich_leiste.dart';
import '../komponenten/bild_betrachter.dart';
import '../komponenten/positions_zeile.dart';
import '../komponenten/status_chip.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';

/// Anteil des Bildes an der Höhe.
const double bildAnteil = 0.45;

class DetailAnsicht extends StatefulWidget {
  const DetailAnsicht({super.key, required this.detail, required this.bilder, this.zusammenfassen = true});

  final BelegDetail detail;

  /// Bilder je Seite (aus [BelegDetail.bilder] erzeugt).
  final List<ImageProvider> bilder;
  final bool zusammenfassen;

  @override
  State<DetailAnsicht> createState() => _DetailAnsichtState();
}

class _DetailAnsichtState extends State<DetailAnsicht> {
  final _liste = ScrollController();
  int? _gewaehlt;

  @override
  void dispose() {
    _liste.dispose();
    super.dispose();
  }

  List<int> _probleme(List<PositionsGruppe> gruppen) => [
    for (var i = 0; i < gruppen.length; i++)
      if (gruppen[i].konfidenz == Konfidenz.pruefen || gruppen[i].konfidenz == Konfidenz.unsicher) i,
  ];

  void _naechstesProblem(List<int> probleme, double zeile) {
    final aktuell = _gewaehlt ?? -1;
    final naechstes = probleme.firstWhere((i) => i > aktuell, orElse: () => probleme.first);
    setState(() => _gewaehlt = naechstes);
    if (_liste.hasClients) {
      _liste.animateTo(
        (naechstes * zeile).clamp(0, _liste.position.maxScrollExtent),
        duration: Dauer.mittel,
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final d = widget.detail;
    final gruppen = gruppiere(d.positionen, zusammenfassen: widget.zusammenfassen);
    final probleme = _probleme(gruppen);
    final zeile = Hoehen.positionszeile(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(d.uebersicht.markt ?? t.detailTitel, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Abstand.x4),
            child: Center(child: StatusChip(d.uebersicht.status)),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, c) => Column(
          children: [
            SizedBox(
              height: c.maxHeight * bildAnteil,
              child: BildBetrachter(bilder: widget.bilder),
            ),
            AbgleichLeiste(
              bonCents: d.uebersicht.summeCents,
              positionenCents: summeDerPositionen(d.positionen),
              onNaechstesProblem: probleme.isEmpty ? null : () => _naechstesProblem(probleme, zeile),
            ),
            Expanded(
              child: gruppen.isEmpty
                  ? LeerZustand(
                      symbol: Icons.format_list_bulleted,
                      titel: t.positionenLeerTitel,
                      text: t.positionenLeerText,
                    )
                  : ListView.builder(
                      controller: _liste,
                      itemExtent: zeile,
                      itemCount: gruppen.length,
                      itemBuilder: (context, i) => PositionsZeile(
                        gruppe: gruppen[i],
                        ausgewaehlt: _gewaehlt == i,
                        onTap: () => setState(() => _gewaehlt = i),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Belegansicht mit Datenbank.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.db, required this.belegId});

  final BelegDatenbank db;
  final int belegId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BelegDetail?>(
      stream: db.beobachteDetail(belegId),
      builder: (context, snap) {
        final d = snap.data;
        if (snap.hasError || (snap.connectionState == ConnectionState.done && d == null)) {
          return Scaffold(appBar: AppBar(), body: const FehlerZustand());
        }
        if (d == null) return Scaffold(appBar: AppBar());
        return DetailAnsicht(detail: d, bilder: [for (final b in d.bilder) FileImage(File(b))]);
      },
    );
  }
}
