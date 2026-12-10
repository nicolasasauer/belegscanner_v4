// Ansicht „gleiche zusammenfassen“ (Konzept 12): In der Liste stehen gleiche
// Artikel als „2 × Milch“. Die Daten bleiben einzeln, jede Quellzeile ist
// ein eigener Eintrag. Das hier ist nur eine Ansicht, gespeichert wird nie
// gruppiert.

import 'modelle.dart';

/// Eine Zeile der Positionsliste: eine oder mehrere gleiche Positionen.
class PositionsGruppe {
  PositionsGruppe(this.positionen) : assert(positionen.isNotEmpty);

  /// Die einzelnen Positionen, jede mit eigenen Quellzeilen.
  final List<Position> positionen;

  Position get erste => positionen.first;
  int get anzahl => positionen.length;
  bool get istGruppe => positionen.length > 1;
  int get summeCents => positionen.fold(0, (s, p) => s + p.betragCents);

  /// Schlechteste Konfidenz der enthaltenen Positionen.
  Konfidenz? get konfidenz {
    Konfidenz? k;
    for (final p in positionen) {
      final pk = p.konfidenz;
      if (pk != null && (k == null || pk.index > k.index)) k = pk;
    }
    return k;
  }

  /// Alle Quellzeilen in Reihenfolge (für die Bildmarkierung).
  List<String> get quellZeilen => [for (final p in positionen) ...p.quellZeilen];
}

/// Fasst gleiche Positionen zusammen: gleicher Typ, Name, Betrag,
/// Einzelpreis, Menge und Steuerkennzeichen. Die Reihenfolge folgt dem ersten
/// Auftreten auf dem Bon. Mit [zusammenfassen] = false bleibt jede Position
/// eine eigene Zeile (Ansicht „wie auf dem Bon“).
List<PositionsGruppe> gruppiere(List<Position> positionen, {bool zusammenfassen = true}) {
  if (!zusammenfassen) {
    return [
      for (final p in positionen) PositionsGruppe([p]),
    ];
  }
  final gruppen = <String, List<Position>>{};
  for (final p in positionen) {
    final schluessel = [
      p.typ.dbWert,
      p.name.trim().toLowerCase(),
      p.betragCents,
      p.einzelpreisCents,
      p.menge,
      p.steuerKennzeichen,
    ].join('\u0000');
    gruppen.putIfAbsent(schluessel, () => []).add(p);
  }
  return [for (final g in gruppen.values) PositionsGruppe(g)];
}

/// Summe aller Positionen mit Vorzeichen.
int summeDerPositionen(List<Position> positionen) => positionen.fold(0, (s, p) => s + p.betragCents);
