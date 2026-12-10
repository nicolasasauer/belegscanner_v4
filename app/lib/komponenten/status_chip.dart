// Komponente „Statuschip“: Status eines Belegs mit Symbol und Text. Feste
// Höhe, damit sich nichts verschiebt, wenn der Status wechselt.

import 'package:material_ui/material_ui.dart';

import '../design/farben.dart';
import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../l10n/generiert/texte.dart';

String statusText(Texte t, BelegStatus s) => switch (s) {
  BelegStatus.queued => t.statusQueued,
  BelegStatus.processing => t.statusProcessing,
  BelegStatus.needsReview => t.statusNeedsReview,
  BelegStatus.okAuto => t.statusOkAuto,
  BelegStatus.okVerified => t.statusOkVerified,
  BelegStatus.failed => t.statusFailed,
};

StatusFarbe statusFarbe(StatusFarben f, BelegStatus s) => switch (s) {
  BelegStatus.queued => f.wartet,
  BelegStatus.processing => f.laeuft,
  BelegStatus.needsReview => f.pruefen,
  BelegStatus.okAuto || BelegStatus.okVerified => f.fertig,
  BelegStatus.failed => f.fehler,
};

IconData statusSymbol(BelegStatus s) => switch (s) {
  BelegStatus.queued => Icons.schedule,
  BelegStatus.processing => Icons.autorenew,
  BelegStatus.needsReview => Icons.visibility_outlined,
  BelegStatus.okAuto => Icons.check,
  BelegStatus.okVerified => Icons.verified_outlined,
  BelegStatus.failed => Icons.error_outline,
};

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final BelegStatus status;

  @override
  Widget build(BuildContext context) {
    final f = statusFarbe(StatusFarben.von(context), status);
    final stil = Theme.of(context).textTheme.labelMedium!.copyWith(color: f.vorne);
    return Semantics(
      container: true,
      label: statusText(Texte.of(context), status),
      excludeSemantics: true,
      child: Container(
        height: Hoehen.statusChip(context),
        padding: const EdgeInsets.symmetric(horizontal: Abstand.x2),
        decoration: BoxDecoration(color: f.hinten, borderRadius: Radien.kleinRund),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(statusSymbol(status), size: Hoehen.iconKlein, color: f.vorne),
            const SizedBox(width: Abstand.x1),
            Text(statusText(Texte.of(context), status), style: stil, maxLines: 1, softWrap: false),
          ],
        ),
      ),
    );
  }
}
