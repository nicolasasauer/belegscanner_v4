// Komponente „Bildbetrachter“: Belegbild mit Zoom (Ziehen, Zwei-Finger,
// Doppeltippen) und Seitenwechsel bei mehrseitigen Bons. Der Platz ist
// fest; solange das Bild lädt, steht ein Platzhalter in Endgröße da.

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../l10n/generiert/texte.dart';

class BildBetrachter extends StatefulWidget {
  const BildBetrachter({super.key, required this.bilder, this.maxZoom = 6});

  /// Ein Bild je Seite.
  final List<ImageProvider> bilder;
  final double maxZoom;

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
                    child: _ZoomSeite(bild: widget.bilder[i], maxZoom: widget.maxZoom),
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
  const _ZoomSeite({required this.bild, required this.maxZoom});

  final ImageProvider bild;
  final double maxZoom;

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
    return GestureDetector(
      onDoubleTapDown: (d) => _doppel = d,
      onDoubleTap: _doppeltippen,
      child: InteractiveViewer(
        transformationController: _transformation,
        minScale: 1,
        maxScale: widget.maxZoom,
        child: Image(
          image: widget.bild,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          gaplessPlayback: true,
          frameBuilder: (context, child, frame, synchron) =>
              frame == null && !synchron ? const SizedBox.expand() : child,
          errorBuilder: (context, fehler, stack) => _Fehlt(text: t.bildFehlt),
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
