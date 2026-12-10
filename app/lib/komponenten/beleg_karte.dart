// Komponente „Belegkarte“ (Konzept 4, Liste): Markt, Datum, Summe mit
// gleich breiten Ziffern, Statuschip. Feste Höhe, unabhängig vom Status.
// Ohne Beleg zeigt sie einen Platzhalter in Endgröße.

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../l10n/generiert/texte.dart';
import 'betrag.dart';
import 'format.dart';
import 'status_chip.dart';

class BelegKarte extends StatelessWidget {
  const BelegKarte({super.key, required this.beleg, this.onTap});

  /// `null` zeigt den Platzhalter (lädt noch).
  final BelegUebersicht? beleg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = beleg;
    return SizedBox(
      height: Hoehen.karte(context),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: b == null ? const _Platzhalter() : _Inhalt(beleg: b, onTap: onTap),
      ),
    );
  }
}

class _Inhalt extends StatelessWidget {
  const _Inhalt({required this.beleg, this.onTap});

  final BelegUebersicht beleg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    final markt = beleg.markt ?? t.marktUnbekannt;
    final datum = beleg.datum == null ? t.datumUnbekannt : datumText(context, beleg.datum!);
    final unterzeile = beleg.seiten > 1 ? '$datum · ${t.seitenAnzahl(beleg.seiten)}' : datum;
    final betrag = beleg.summeCents == null ? t.betragUnbekannt : betragText(context, beleg.summeCents!);
    return Semantics(
      button: true,
      label: t.belegKarteSemantik(markt, unterzeile, betrag, statusText(t, beleg.status)),
      // Die Kinder sind ausgeblendet, also die Tipp-Aktion hier anbieten.
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Abstand.x4, vertical: Abstand.x3),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      markt,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: beleg.markt == null ? theme.colorScheme.onSurfaceVariant : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: Abstand.x3),
                  Betrag(beleg.summeCents),
                ],
              ),
              const SizedBox(height: Abstand.x1),
              Expanded(
                child: Row(
                  children: [
                    // Datum nie abschneiden: lieber etwas kleiner setzen.
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          unterzeile,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ),
                    const SizedBox(width: Abstand.x3),
                    StatusChip(beleg.status),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Platzhalter extends StatelessWidget {
  const _Platzhalter();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    Widget balken(double breite, double hoehe) => Container(
      width: breite,
      height: hoehe,
      decoration: BoxDecoration(color: s.surfaceContainerHighest, borderRadius: Radien.kleinRund),
    );
    return Semantics(
      label: Texte.of(context).wirdGeladen,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Abstand.x4, vertical: Abstand.x3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                balken(140, Hoehen.zeile(context, 16, 1.0)),
                const Spacer(),
                balken(64, Hoehen.zeile(context, 16, 1.0)),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                balken(96, Hoehen.zeile(context, 14, 1.0)),
                const Spacer(),
                balken(88, Hoehen.statusChip(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
