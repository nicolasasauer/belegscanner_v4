// Komponente „Bildbetrachter“: Belegbild mit Zoom (Ziehen, Zwei-Finger,
// Doppeltippen) und Seitenwechsel bei mehrseitigen Bons. Der Platz ist
// fest; solange das Bild lädt, steht ein Platzhalter in Endgröße da.
//
// Kopplung mit der Positionsliste (Konzept 4): Markierungen rahmen die
// Quellzeilen der gewählten Position ein, Beträge ohne Position sind
// gestrichelt. Tippen auf das Bild meldet die Stelle in Bildkoordinaten.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design/farben.dart';
import '../design/tokens.dart';
import '../l10n/generiert/texte.dart';

/// Art einer Markierung im Bild.
enum MarkenArt { gewaehlt, offen }

/// Eine Markierung: Rechteck in Bildkoordinaten (Pixel des Seitenbilds).
class BildMarke {
  const BildMarke({required this.seite, required this.rechteck, required this.art});
  final int seite;
  final Rect rechteck;
  final MarkenArt art;
}

/// Lage des Bildes im Feld bei `BoxFit.contain`.
({double faktor, Offset versatz}) _einpassen(Size bild, Size feld) {
  final f = math.min(feld.width / bild.width, feld.height / bild.height);
  return (faktor: f, versatz: Offset((feld.width - bild.width * f) / 2, (feld.height - bild.height * f) / 2));
}

class BildBetrachter extends StatefulWidget {
  const BildBetrachter({
    super.key,
    required this.bilder,
    this.maxZoom = 6,
    this.seitenGroessen = const [],
    this.marken = const [],
    this.seite,
    this.onTippen,
  });

  /// Ein Bild je Seite.
  final List<ImageProvider> bilder;
  final double maxZoom;

  /// Größe je Seitenbild in Pixeln (Koordinaten der OCR); ohne sie gibt es
  /// keine Markierungen.
  final List<Size> seitenGroessen;
  final List<BildMarke> marken;

  /// Seite, die angezeigt werden soll (z. B. die der gewählten Position).
  final int? seite;

  /// Tippen auf das Bild: Seite und Punkt in Bildkoordinaten.
  final void Function(int seite, Offset punkt)? onTippen;

  @override
  State<BildBetrachter> createState() => _BildBetrachterState();
}

class _BildBetrachterState extends State<BildBetrachter> {
  final _seiten = PageController();
  int _seite = 0;

  @override
  void dispose() {
    _seiten.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant BildBetrachter alt) {
    super.didUpdateWidget(alt);
    final ziel = widget.seite;
    if (ziel != null && ziel != alt.seite && ziel != _seite && _seiten.hasClients) {
      _seiten.animateToPage(ziel, duration: Dauer.mittel, curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final s = Theme.of(context).colorScheme;
    final anzahl = widget.bilder.length;
    return ColoredBox(
      color: s.surfaceContainerHighest,
      child: anzahl == 0
          ? _Fehlt(text: t.bildFehlt)
          : Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _seiten,
                  itemCount: anzahl,
                  onPageChanged: (i) => setState(() => _seite = i),
                  itemBuilder: (context, i) => Semantics(
                    image: true,
                    label: t.bildSemantik(i + 1, anzahl),
                    child: _ZoomSeite(
                      bild: widget.bilder[i],
                      maxZoom: widget.maxZoom,
                      groesse: i < widget.seitenGroessen.length ? widget.seitenGroessen[i] : null,
                      marken: [
                        for (final m in widget.marken)
                          if (m.seite == i) m,
                      ],
                      onTippen: widget.onTippen == null ? null : (p) => widget.onTippen!(i, p),
                    ),
                  ),
                ),
                if (anzahl > 1)
                  PositionedDirectional(
                    top: Abstand.x2,
                    end: Abstand.x2,
                    child: ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: Abstand.x2, vertical: Abstand.x1),
                        decoration: BoxDecoration(color: s.inverseSurface, borderRadius: Radien.kleinRund),
                        child: Text(
                          t.bildSeite(_seite + 1, anzahl),
                          style: Theme.of(context).textTheme.labelMedium!
                              .copyWith(color: s.onInverseSurface, fontFeatures: const [FontFeature.tabularFigures()]),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ZoomSeite extends StatefulWidget {
  const _ZoomSeite({required this.bild, required this.maxZoom, this.groesse, this.marken = const [], this.onTippen});

  final ImageProvider bild;
  final double maxZoom;
  final Size? groesse;
  final List<BildMarke> marken;
  final ValueChanged<Offset>? onTippen;

  @override
  State<_ZoomSeite> createState() => _ZoomSeiteState();
}

class _ZoomSeiteState extends State<_ZoomSeite> {
  final _transformation = TransformationController();
  TapDownDetails? _doppel;

  @override
  void dispose() {
    _transformation.dispose();
    super.dispose();
  }

  void _doppeltippen() {
    final gezoomt = _transformation.value.getMaxScaleOnAxis() > 1.01;
    final punkt = _doppel?.localPosition ?? Offset.zero;
    const faktor = 2.5;
    _transformation.value = gezoomt
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translateByDouble(-punkt.dx * (faktor - 1), -punkt.dy * (faktor - 1), 0, 1)
            ..scaleByDouble(faktor, faktor, 1, 1));
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final groesse = widget.groesse;
    final bild = Image(
      image: widget.bild,
      fit: BoxFit.contain,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, synchron) => frame == null && !synchron ? const SizedBox.expand() : child,
      errorBuilder: (context, fehler, stack) => _Fehlt(text: t.bildFehlt),
    );
    return GestureDetector(
      onDoubleTapDown: (d) => _doppel = d,
      onDoubleTap: _doppeltippen,
      child: InteractiveViewer(
        transformationController: _transformation,
        minScale: 1,
        maxScale: widget.maxZoom,
        child: groesse == null
            ? bild
            : LayoutBuilder(
                builder: (context, c) {
                  final lage = _einpassen(groesse, c.biggest);
                  return GestureDetector(
                    // Tippen ins Bild ist eine Abkürzung; über TalkBack führt
                    // der Weg über die Positionsliste.
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTapUp: widget.onTippen == null
                        ? null
                        : (d) => widget.onTippen!((d.localPosition - lage.versatz) / lage.faktor),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        bild,
                        CustomPaint(
                          painter: _MarkenMaler(
                            marken: widget.marken,
                            faktor: lage.faktor,
                            versatz: lage.versatz,
                            farben: StatusFarben.von(context),
                            akzent: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _Fehlt extends StatelessWidget {
  const _Fehlt({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_not_supported_outlined, color: s.onSurfaceVariant, size: Hoehen.iconGross),
          const SizedBox(height: Abstand.x2),
          Text(text, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: s.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _MarkenMaler extends CustomPainter {
  _MarkenMaler({
    required this.marken,
    required this.faktor,
    required this.versatz,
    required this.farben,
    required this.akzent,
  });

  final List<BildMarke> marken;
  final double faktor;
  final Offset versatz;
  final StatusFarben farben;
  final Color akzent;

  @override
  void paint(Canvas canvas, Size size) {
    for (final m in marken) {
      final r = Rect.fromLTRB(
        m.rechteck.left * faktor + versatz.dx - 2,
        m.rechteck.top * faktor + versatz.dy - 2,
        m.rechteck.right * faktor + versatz.dx + 2,
        m.rechteck.bottom * faktor + versatz.dy + 2,
      );
      final stift = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      if (m.art == MarkenArt.gewaehlt) {
        canvas.drawRect(r, Paint()..color = akzent.withValues(alpha: 0.15));
        canvas.drawRect(r, stift..color = akzent);
      } else {
        _gestrichelt(canvas, r, stift..color = farben.pruefen.vorne);
      }
    }
  }

  void _gestrichelt(Canvas canvas, Rect r, Paint p) {
    const strich = 6.0, luecke = 4.0;
    void linie(Offset a, Offset b) {
      final laenge = (b - a).distance;
      final richtung = (b - a) / laenge;
      for (var d = 0.0; d < laenge; d += strich + luecke) {
        canvas.drawLine(a + richtung * d, a + richtung * math.min(d + strich, laenge), p);
      }
    }

    linie(r.topLeft, r.topRight);
    linie(r.topRight, r.bottomRight);
    linie(r.bottomRight, r.bottomLeft);
    linie(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(_MarkenMaler alt) => alt.marken != marken || alt.faktor != faktor || alt.versatz != versatz;
}
