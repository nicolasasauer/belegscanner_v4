// Belegansicht (Konzept 4): oben das Bild (etwa 45 % Höhe, Zoom), darunter
// fest die Abgleich-Leiste, unten die Positionen. Die Korrektur-UI (Kopplung
// Bild ↔ Position, teilen, zusammenführen) folgt in M3.

import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../daten/datenbank.dart';
import '../kern/erkenner.dart';
import '../korrektur/bearbeitung.dart';
import '../korrektur/speicher.dart';
import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../domain/positionen.dart';
import '../komponenten/abgleich_leiste.dart';
import '../komponenten/bild_betrachter.dart';
import '../komponenten/positions_zeile.dart';
import '../komponenten/status_chip.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';
import 'korrektur_screen.dart';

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

/// Belegansicht mit Datenbank: solange der Beleg noch gelesen wird, die
/// Ansicht ohne Bearbeitung; danach die Korrektur am Bild.
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.db,
    required this.belegId,
    required this.erkenner,
    this.onFertig,
    this.onMelden,
  });

  final BelegDatenbank db;
  final int belegId;
  final Erkenner erkenner;

  /// Nach „Fertig“ (z. B. zum nächsten Beleg in „Braucht Blick“).
  final ValueChanged<int>? onFertig;

  /// „Erkennung melden“ für diesen Beleg.
  final ValueChanged<int>? onMelden;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  Future<(Bearbeitung, BildLage)?>? _laden;

  Future<(Bearbeitung, BildLage)?> _ladeBearbeitung() async {
    final ergebnis = await widget.db.aktuellesErgebnis(widget.belegId);
    if (ergebnis == null) return null;
    final ocr = await widget.db.ocrDesLaufs(widget.belegId);
    final b = Bearbeitung(
      ergebnisJson: ergebnis,
      erkenner: widget.erkenner,
      speicher: DbKorrekturSpeicher(db: widget.db, belegId: widget.belegId, erkenner: widget.erkenner),
    );
    return (b, BildLage.ausOcr(ocr));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BelegDetail?>(
      stream: widget.db.beobachteDetail(widget.belegId),
      builder: (context, snap) {
        final d = snap.data;
        if (snap.hasError || (snap.connectionState == ConnectionState.done && d == null)) {
          return Scaffold(appBar: AppBar(), body: const FehlerZustand());
        }
        if (d == null) return Scaffold(appBar: AppBar());
        final bilder = [for (final b in d.bilder) FileImage(File(b))];
        if (d.uebersicht.status.laeuft) return DetailAnsicht(detail: d, bilder: bilder);
        _laden ??= _ladeBearbeitung();
        return FutureBuilder<(Bearbeitung, BildLage)?>(
          future: _laden,
          builder: (context, f) {
            final geladen = f.data;
            if (geladen == null) return DetailAnsicht(detail: d, bilder: bilder);
            return KorrekturAnsicht(
              bearbeitung: geladen.$1,
              lage: geladen.$2,
              bilder: bilder,
              onFertig: widget.onFertig == null ? null : () => widget.onFertig!(widget.belegId),
              onMelden: widget.onMelden == null ? null : () => widget.onMelden!(widget.belegId),
            );
          },
        );
      },
    );
  }
}
