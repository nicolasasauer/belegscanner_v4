// Komponente „Artikelzeile“: ein Artikel in der Übersicht mit Kategorie,
// Anzahl der Käufe, letztem Preis je Einheit und Änderung zum Kauf davor.
// Feste Höhe wie die Positionszeile.

import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../design/tokens.dart';
import '../domain/auswertung.dart';
import '../l10n/generiert/texte.dart';
import 'format.dart';

/// Preis je Einheit, z. B. „1,99 €“, „2,49 €/kg“.
String preisText(BuildContext context, int cents, String? einheit) {
  final t = Texte.of(context);
  final b = betragText(context, cents);
  return switch (einheit) {
    'kg' => t.preisJeKg(b),
    'l' => t.preisJeL(b),
    _ => b,
  };
}

/// Änderung zum Kauf davor als Text, `null` ohne Vergleich.
String? aenderungText(BuildContext context, int? aenderung) {
  if (aenderung == null) return null;
  final t = Texte.of(context);
  if (aenderung == 0) return t.preisGleich;
  final b = betragText(context, aenderung.abs());
  return aenderung > 0 ? t.preisTeurer(b) : t.preisGuenstiger(b);
}

class ArtikelZeile extends StatelessWidget {
  const ArtikelZeile({super.key, required this.artikel, required this.kategorie, this.onTap});

  final ArtikelUebersicht artikel;

  /// Anzeigename der Kategorie.
  final String kategorie;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final z = ZahlenTypo.von(context);
    final kaeufe = t.artikelKaeufe(artikel.anzahl);
    final preis = artikel.letzterPreisCents == null
        ? t.betragUnbekannt
        : preisText(context, artikel.letzterPreisCents!, artikel.einheit);
    final aenderung = artikel.aenderungCents;
    final klein = theme.textTheme.bodySmall!.copyWith(color: s.onSurfaceVariant);
    return Semantics(
      button: onTap != null,
      label: [t.artikelSemantik(artikel.name, kategorie, kaeufe, preis), ?aenderungText(context, aenderung)].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: Hoehen.positionszeile(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Abstand.x4, vertical: Abstand.x2),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        artikel.name,
                        style: theme.textTheme.bodyLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text([kategorie, kaeufe].join(' · '), style: klein, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: Abstand.x3),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(preis, style: z.normal, maxLines: 1, softWrap: false),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (aenderung != null && aenderung != 0)
                          Icon(
                            aenderung > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                            size: Hoehen.iconKlein,
                            color: s.onSurfaceVariant,
                          ),
                        Text(
                          aenderung == null || aenderung == 0 ? '' : betragText(context, aenderung.abs()),
                          style: z.klein.copyWith(color: s.onSurfaceVariant),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
