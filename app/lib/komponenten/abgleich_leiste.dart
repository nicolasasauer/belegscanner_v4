// Komponente „Abgleich-Leiste“ (Konzept 4): fest unter dem Bild, immer gleich
// hoch. Zeigt, ob Σ Positionen = Bonsumme, und springt zum nächsten Problem.

import 'package:material_ui/material_ui.dart';

import '../design/farben.dart';
import '../design/tokens.dart';
import '../l10n/generiert/texte.dart';
import 'format.dart';

enum AbgleichZustand { stimmt, differenz, ohneSumme }

class AbgleichLeiste extends StatelessWidget {
  const AbgleichLeiste({super.key, required this.bonCents, required this.positionenCents, this.onNaechstesProblem});

  /// Gelesene Bonsumme; `null`, wenn keine gelesen wurde.
  final int? bonCents;

  /// Σ Positionen mit Vorzeichen.
  final int positionenCents;

  /// `null` blendet die Schaltfläche aus (Platz bleibt reserviert).
  final VoidCallback? onNaechstesProblem;

  AbgleichZustand get zustand {
    final bon = bonCents;
    if (bon == null) return AbgleichZustand.ohneSumme;
    return bon == positionenCents ? AbgleichZustand.stimmt : AbgleichZustand.differenz;
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final farben = StatusFarben.von(context);
    final theme = Theme.of(context);
    final (StatusFarbe f, IconData symbol, String haupt) = switch (zustand) {
      AbgleichZustand.stimmt => (farben.fertig, Icons.check_circle_outline, t.abgleichStimmt),
      AbgleichZustand.differenz => (
        farben.fehler,
        Icons.error_outline,
        t.abgleichDifferenz(betragText(context, positionenCents - bonCents!, vorzeichen: true)),
      ),
      AbgleichZustand.ohneSumme => (farben.pruefen, Icons.help_outline, t.abgleichOhneSumme),
    };
    final bon = bonCents == null ? t.betragUnbekannt : betragText(context, bonCents!);
    final detail = '${t.abgleichBon(bon)} · ${t.abgleichPositionen(betragText(context, positionenCents))}';
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        height: Hoehen.abgleichLeiste(context),
        color: f.hinten,
        padding: const EdgeInsets.only(left: Abstand.x4, right: Abstand.x1),
        child: Row(
          children: [
            Icon(symbol, color: f.vorne, size: Hoehen.icon),
            const SizedBox(width: Abstand.x3),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      haupt,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: f.vorne,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                  // Lieber verkleinern als abschneiden: Beträge bleiben ganz.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      detail,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: f.vorne,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox.square(
              dimension: Hoehen.tippflaeche,
              child: onNaechstesProblem == null
                  ? null
                  : IconButton(
                      onPressed: onNaechstesProblem,
                      tooltip: t.abgleichNaechstesProblem,
                      color: f.vorne,
                      icon: const Icon(Icons.skip_next),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
