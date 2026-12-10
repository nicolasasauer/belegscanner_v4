// Komponente „Betrag“: Geld immer mit gleich breiten Ziffern, nie umbrochen,
// nie abgeschnitten.

import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../l10n/generiert/texte.dart';
import 'format.dart';

enum BetragGroesse { klein, normal, gross }

class Betrag extends StatelessWidget {
  const Betrag(this.cents, {super.key, this.groesse = BetragGroesse.normal, this.farbe, this.vorzeichen = false});

  /// Betrag in Cent; `null` zeigt einen Strich (unbekannt).
  final int? cents;
  final BetragGroesse groesse;
  final Color? farbe;
  final bool vorzeichen;

  @override
  Widget build(BuildContext context) {
    final z = ZahlenTypo.von(context);
    final stil = switch (groesse) {
      BetragGroesse.klein => z.klein,
      BetragGroesse.normal => z.normal,
      BetragGroesse.gross => z.gross,
    };
    final c = cents;
    final text = c == null ? Texte.of(context).betragUnbekannt : betragText(context, c, vorzeichen: vorzeichen);
    return Text(
      text,
      style: stil.copyWith(color: farbe),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      textAlign: TextAlign.end,
    );
  }
}
