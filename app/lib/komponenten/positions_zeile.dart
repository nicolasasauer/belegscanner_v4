// Komponente „Positionszeile“: eine Position oder eine Gruppe gleicher
// Positionen („2 × Milch“). Feste Höhe, Betrag rechtsbündig mit gleich
// breiten Ziffern, Konfidenz als Punkt („prüfen“) oder Hervorhebung
// („unsicher“).

import 'package:material_ui/material_ui.dart';

import '../design/farben.dart';
import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../domain/positionen.dart';
import '../l10n/generiert/texte.dart';
import 'betrag.dart';
import 'format.dart';

String typText(Texte t, PositionsTyp typ) => switch (typ) {
  PositionsTyp.article => t.typArticle,
  PositionsTyp.discount => t.typDiscount,
  PositionsTyp.coupon => t.typCoupon,
  PositionsTyp.deposit => t.typDeposit,
  PositionsTyp.depositReturn => t.typDepositReturn,
  PositionsTyp.storno => t.typStorno,
  PositionsTyp.fee => t.typFee,
};

class PositionsZeile extends StatelessWidget {
  const PositionsZeile({super.key, required this.gruppe, this.onTap, this.ausgewaehlt = false});

  final PositionsGruppe gruppe;
  final VoidCallback? onTap;
  final bool ausgewaehlt;

  String _detail(BuildContext context, Texte t) {
    final p = gruppe.erste;
    final teile = <String>[];
    if (p.typ != PositionsTyp.article) teile.add(typText(t, p.typ));
    final menge = p.menge;
    final ep = p.einzelpreisCents;
    final mitMenge = menge != null && menge != 1;
    if (mitMenge && ep != null) {
      teile.add('${t.positionMenge(mengeText(context, menge))} ${betragText(context, ep)}');
    } else if (mitMenge) {
      teile.add(t.positionMenge(mengeText(context, menge)));
    } else if (ep != null) {
      teile.add(t.positionEinzelpreis(betragText(context, ep)));
    }
    if (gruppe.istGruppe) teile.add(t.positionStellen(gruppe.anzahl));
    final st = p.steuerKennzeichen;
    if (st != null) teile.add(st);
    return teile.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final farben = StatusFarben.von(context);
    final k = gruppe.konfidenz;
    final name = gruppe.istGruppe
        ? '${t.positionMenge(gruppe.anzahl.toString())} ${gruppe.erste.name}'
        : gruppe.erste.name;
    final detail = _detail(context, t);
    final hintergrund = ausgewaehlt
        ? s.secondaryContainer
        : k == Konfidenz.unsicher
        ? farben.fehler.hinten
        : Colors.transparent;
    final negativ = gruppe.summeCents < 0;
    final konfidenzText = switch (k) {
      Konfidenz.pruefen => t.konfidenzPruefen,
      Konfidenz.unsicher => t.konfidenzUnsicher,
      _ => null,
    };
    return Semantics(
      button: onTap != null,
      selected: ausgewaehlt,
      label: [name, if (detail.isNotEmpty) detail, betragText(context, gruppe.summeCents), ?konfidenzText].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: hintergrund,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: Hoehen.positionszeile(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Abstand.x4, vertical: Abstand.x2),
              child: Row(
                children: [
                  // Platz für den Konfidenzpunkt ist immer reserviert.
                  SizedBox(
                    width: Abstand.x3,
                    child: k == Konfidenz.pruefen || k == Konfidenz.unsicher
                        ? Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Container(
                              width: Abstand.x2,
                              height: Abstand.x2,
                              decoration: BoxDecoration(
                                color: k == Konfidenz.unsicher ? farben.fehler.vorne : farben.pruefen.vorne,
                                shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: theme.textTheme.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(
                          detail,
                          style: theme.textTheme.bodySmall!.copyWith(color: s.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Abstand.x3),
                  Betrag(gruppe.summeCents, farbe: negativ ? farben.fertig.vorne : null),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
