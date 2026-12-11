// Komponente „Preisdiagramm“: Preis je Einheit über die Käufe eines Artikels
// (gleiche Abstände je Kauf, älteste links). Feste Höhe der Zeichenfläche,
// Beschriftung als Text daneben und darunter, damit sie mit der
// Systemschrift wächst.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../design/tokens.dart';
import '../domain/auswertung.dart';
import '../l10n/generiert/texte.dart';
import 'artikel_zeile.dart';
import 'format.dart';

class PreisDiagramm extends StatelessWidget {
  const PreisDiagramm({super.key, required this.punkte});

  /// Käufe, älteste zuerst; nicht leer.
  final List<PreisPunkt> punkte;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final s = Theme.of(context).colorScheme;
    final z = ZahlenTypo.von(context);
    final preise = [for (final p in punkte) p.preisCents];
    final min = preise.reduce(math.min);
    final max = preise.reduce(math.max);
    final einheit = punkte.last.einheit;
    final klein = z.klein.copyWith(color: s.onSurfaceVariant);
    final datumStil = Theme.of(context).textTheme.bodySmall!.copyWith(color: s.onSurfaceVariant);
    return Semantics(
      label: t.verlaufDiagramm(punkte.length, preisText(context, min, einheit), preisText(context, max, einheit)),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: Hoehen.diagramm,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(betragText(context, max), style: klein, maxLines: 1, softWrap: false),
                    Text(betragText(context, min), style: klein, maxLines: 1, softWrap: false),
                  ],
                ),
                const SizedBox(width: Abstand.x2),
                Expanded(
                  child: CustomPaint(
                    painter: _Maler(preise: preise, linie: s.primary, raster: s.outlineVariant),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Abstand.x1),
          Row(
            children: [
              Expanded(
                child: Text(
                  datumText(context, punkte.first.datum),
                  style: datumStil,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (punkte.length > 1)
                Text(datumText(context, punkte.last.datum), style: datumStil, maxLines: 1, softWrap: false),
            ],
          ),
        ],
      ),
    );
  }
}

class _Maler extends CustomPainter {
  _Maler({required this.preise, required this.linie, required this.raster});

  final List<int> preise;
  final Color linie;
  final Color raster;

  @override
  void paint(Canvas canvas, Size size) {
    final rand = Hoehen.punkt * 2;
    final hoehe = size.height - 2 * rand;
    final breite = size.width - 2 * rand;
    final rasterStift = Paint()
      ..color = raster
      ..strokeWidth = 1;
    for (final y in [rand, rand + hoehe]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rasterStift);
    }
    final min = preise.reduce(math.min);
    final max = preise.reduce(math.max);
    Offset ort(int i) {
      final x = preise.length == 1 ? rand + breite / 2 : rand + breite * i / (preise.length - 1);
      final y = max == min ? rand + hoehe / 2 : rand + hoehe * (max - preise[i]) / (max - min);
      return Offset(x, y);
    }

    final stift = Paint()
      ..color = linie
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final pfad = Path()..moveTo(ort(0).dx, ort(0).dy);
    for (var i = 1; i < preise.length; i++) {
      pfad.lineTo(ort(i).dx, ort(i).dy);
    }
    canvas.drawPath(pfad, stift);
    final fuellung = Paint()..color = linie;
    for (var i = 0; i < preise.length; i++) {
      canvas.drawCircle(ort(i), Hoehen.punkt, fuellung);
    }
  }

  @override
  bool shouldRepaint(_Maler alt) => alt.preise != preise || alt.linie != linie || alt.raster != raster;
}
