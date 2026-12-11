// Komponentenkatalog: alle Bausteine des Designsystems mit ihren Zuständen,
// als Referenz in der App und als Grundlage der Golden-Tests.

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../domain/positionen.dart';
import '../kategorien/kategorie_text.dart';
import '../komponenten/abgleich_leiste.dart';
import '../komponenten/artikel_zeile.dart';
import '../komponenten/beleg_karte.dart';
import '../komponenten/betrag.dart';
import '../komponenten/bild_betrachter.dart';
import '../komponenten/positions_editor.dart';
import '../komponenten/positions_zeile.dart';
import '../komponenten/preis_diagramm.dart';
import '../komponenten/status_chip.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';
import 'beispieldaten.dart';

/// Ein Abschnitt des Katalogs.
class KatalogEintrag {
  const KatalogEintrag(this.id, this.titel, this.bauen);

  /// Kurzname (Dateiname der Golden-Bilder).
  final String id;
  final String Function(Texte) titel;
  final Widget Function(BuildContext, ImageProvider? bild) bauen;
}

final List<KatalogEintrag> katalog = [
  KatalogEintrag('betrag', (t) => t.katalogBetrag, (context, _) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Betrag(2347, groesse: BetragGroesse.gross),
        Betrag(111111),
        Betrag(-129),
        Betrag(25, vorzeichen: true),
        Betrag(null),
        Betrag(1189, groesse: BetragGroesse.klein),
      ],
    );
  }),
  KatalogEintrag('statuschip', (t) => t.katalogStatus, (context, _) {
    return Wrap(
      spacing: Abstand.x2,
      runSpacing: Abstand.x2,
      children: [for (final s in BelegStatus.values) StatusChip(s)],
    );
  }),
  KatalogEintrag('abgleich', (t) => t.katalogAbgleich, (context, _) {
    return Column(
      children: [
        AbgleichLeiste(bonCents: 2347, positionenCents: 2347, onNaechstesProblem: () {}),
        const SizedBox(height: Abstand.x2),
        AbgleichLeiste(bonCents: 2347, positionenCents: 2218, onNaechstesProblem: () {}),
        const SizedBox(height: Abstand.x2),
        const AbgleichLeiste(bonCents: null, positionenCents: 2347),
      ],
    );
  }),
  KatalogEintrag('positionszeile', (t) => t.katalogPosition, (context, _) {
    final gruppen = gruppiere(beispielPositionen);
    return Column(
      children: [for (final g in gruppen.take(6)) PositionsZeile(gruppe: g, onTap: () {})],
    );
  }),
  KatalogEintrag('artikelzeile', (t) => t.katalogArtikel, (context, _) {
    final t = Texte.of(context);
    final nachId = {for (final k in beispielKategorien) k.id: k};
    return Column(
      children: [
        for (final a in beispielArtikel.take(4))
          ArtikelZeile(
            artikel: a,
            kategorie: kategorieText(t, a.kategorieId == null ? null : nachId[a.kategorieId]),
            onTap: () {},
          ),
      ],
    );
  }),
  KatalogEintrag('preisdiagramm', (t) => t.katalogDiagramm, (context, _) {
    return Column(
      children: [
        PreisDiagramm(punkte: beispielVerlauf.punkte),
        const SizedBox(height: Abstand.x4),
        PreisDiagramm(punkte: beispielVerlauf.punkte.take(1).toList()),
      ],
    );
  }),
  KatalogEintrag('positionseditor', (t) => t.katalogEditor, (context, _) {
    return PositionsEditor(
      position: beispielPositionen[2],
      onAendern: (_) {},
      onTeilen: () {},
      onVorzeichen: () {},
      onKeinArtikel: () {},
      onSchliessen: () {},
    );
  }),
  KatalogEintrag('belegkarte', (t) => t.katalogKarte, (context, _) {
    return Column(
      children: [
        for (final b in [null, ...beispielBelege.take(5)]) ...[
          BelegKarte(beleg: b, onTap: () {}),
          const SizedBox(height: Abstand.x2),
        ],
      ],
    );
  }),
  KatalogEintrag('bildbetrachter', (t) => t.katalogBild, (context, bild) {
    return Column(
      children: [
        SizedBox(height: 240, child: BildBetrachter(bilder: [?bild, ?bild])),
        const SizedBox(height: Abstand.x2),
        const SizedBox(height: 120, child: BildBetrachter(bilder: [])),
      ],
    );
  }),
  KatalogEintrag('leerzustand', (t) => t.katalogLeer, (context, _) {
    final t = Texte.of(context);
    return SizedBox(
      height: 360,
      child: LeerZustand(
        symbol: Icons.receipt_long_outlined,
        titel: t.leerListeTitel,
        text: t.leerListeText,
        aktionText: t.aktionScannen,
        onAktion: () {},
      ),
    );
  }),
  KatalogEintrag('fehlerzustand', (t) => t.katalogFehler, (context, _) {
    return SizedBox(height: 360, child: FehlerZustand(onErneut: () {}));
  }),
];

/// Erzeugt ein künstliches Bonbild (für den Katalog in der App).
Future<ImageProvider> erzeugeBeispielBild() async {
  const breite = 360.0, hoehe = 640.0;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  c.drawRect(const Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0xFFFAFAF5));
  final strich = Paint()..color = const Color(0xFF555555);
  for (var i = 0; i < 22; i++) {
    final y = 40.0 + i * 26;
    c.drawRect(Rect.fromLTWH(32, y, 120 + (i * 37) % 110, 8), strich);
    if (i > 3 && i < 18) c.drawRect(Rect.fromLTWH(280, y, 48, 8), strich);
  }
  final bild = await rec.endRecording().toImage(breite.toInt(), hoehe.toInt());
  final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
  return MemoryImage(Uint8List.view(daten!.buffer));
}

class KatalogScreen extends StatefulWidget {
  const KatalogScreen({super.key, this.beispielBild});

  final ImageProvider? beispielBild;

  @override
  State<KatalogScreen> createState() => _KatalogScreenState();
}

class _KatalogScreenState extends State<KatalogScreen> {
  ImageProvider? _bild;

  @override
  void initState() {
    super.initState();
    _bild = widget.beispielBild;
    if (_bild == null) {
      erzeugeBeispielBild().then((b) {
        if (mounted) setState(() => _bild = b);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.katalogTitel)),
      body: ListView(
        padding: const EdgeInsets.all(Abstand.seite),
        children: [
          for (final e in katalog) ...[
            Padding(
              padding: const EdgeInsets.only(top: Abstand.x4, bottom: Abstand.x2),
              child: Text(e.titel(t), style: theme.textTheme.titleSmall!.copyWith(color: theme.colorScheme.primary)),
            ),
            e.bauen(context, _bild),
          ],
        ],
      ),
    );
  }
}
