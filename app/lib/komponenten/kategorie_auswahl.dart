// Auswahl einer Kategorie (unten eingeblendet): Hauptkategorien mit ihren
// Unterkategorien eingerückt, dazu „Ohne Kategorie“.

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../domain/auswertung.dart';
import '../kategorien/kategorie_text.dart';
import '../l10n/generiert/texte.dart';

/// Ergebnis der Auswahl; `kategorieId == null` heißt „Ohne Kategorie“.
class KategorieWahl {
  const KategorieWahl(this.kategorieId);
  final int? kategorieId;
}

/// Kategorien in Anzeigereihenfolge: jede Hauptkategorie, direkt gefolgt
/// von ihren Unterkategorien. Liefert (Kategorie, Tiefe).
List<(Kategorie, int)> kategorieBaum(List<Kategorie> alle) {
  final ids = {for (final k in alle) k.id};
  final ergebnis = <(Kategorie, int)>[];
  void fuege(int? eltern, int tiefe) {
    for (final k in alle) {
      final e = k.elternId != null && ids.contains(k.elternId) ? k.elternId : null;
      if (e != eltern) continue;
      ergebnis.add((k, tiefe));
      fuege(k.id, tiefe + 1);
    }
  }

  fuege(null, 0);
  return ergebnis;
}

class KategorieAuswahl extends StatelessWidget {
  const KategorieAuswahl({super.key, required this.kategorien, required this.aktuell, required this.onWahl});

  final List<Kategorie> kategorien;
  final int? aktuell;
  final ValueChanged<KategorieWahl> onWahl;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    Widget eintrag(String text, int? id, int tiefe) => ListTile(
      contentPadding: EdgeInsetsDirectional.only(start: Abstand.x4 + tiefe * Abstand.x6, end: Abstand.x4),
      title: Text(text),
      selected: aktuell == id,
      trailing: aktuell == id ? const Icon(Icons.check) : null,
      onTap: () => onWahl(KategorieWahl(id)),
    );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Abstand.x4, Abstand.x4, Abstand.x4, Abstand.x2),
            child: Text(t.kategorieWaehlen, style: theme.textTheme.titleMedium),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final (k, tiefe) in kategorieBaum(kategorien)) eintrag(kategorieText(t, k), k.id, tiefe),
                eintrag(t.kategorieOhne, null, 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Zeigt die Auswahl; `null`, wenn sie ohne Wahl geschlossen wurde.
Future<KategorieWahl?> waehleKategorie(BuildContext context, List<Kategorie> kategorien, int? aktuell) =>
    showModalBottomSheet<KategorieWahl>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) =>
          KategorieAuswahl(kategorien: kategorien, aktuell: aktuell, onWahl: (w) => Navigator.of(context).pop(w)),
    );
