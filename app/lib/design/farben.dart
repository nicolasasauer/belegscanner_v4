// Farben: eigenes ColorScheme (neutral, ein Akzent) und Statusfarben, die
// nur für Status verwendet werden (Konzept 5).

import 'package:material_ui/material_ui.dart';

/// Akzent: gedecktes Petrol.
abstract final class Palette {
  static const akzent = Color(0xFF1F5F6B);
  static const akzentHell = Color(0xFF8FCFDB);
}

/// Helles Farbschema.
const ColorScheme farbschemaHell = ColorScheme(
  brightness: Brightness.light,
  primary: Palette.akzent,
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFCDE7EC),
  onPrimaryContainer: Color(0xFF062A31),
  secondary: Color(0xFF4F5B62),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFDDE4E8),
  onSecondaryContainer: Color(0xFF1A2328),
  tertiary: Color(0xFF5A5C7E),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFE0E0FF),
  onTertiaryContainer: Color(0xFF171A37),
  error: Color(0xFFB3261E),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFF9DEDC),
  onErrorContainer: Color(0xFF410E0B),
  surface: Color(0xFFF8F9FA),
  onSurface: Color(0xFF191C1E),
  onSurfaceVariant: Color(0xFF41484D),
  surfaceDim: Color(0xFFD8DADC),
  surfaceBright: Color(0xFFF8F9FA),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF2F4F5),
  surfaceContainer: Color(0xFFECEEF0),
  surfaceContainerHigh: Color(0xFFE6E8EA),
  surfaceContainerHighest: Color(0xFFE0E3E5),
  outline: Color(0xFF71787D),
  outlineVariant: Color(0xFFC1C7CC),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFF2E3133),
  onInverseSurface: Color(0xFFEFF1F3),
  inversePrimary: Palette.akzentHell,
  surfaceTint: Palette.akzent,
);

/// Dunkles Farbschema.
const ColorScheme farbschemaDunkel = ColorScheme(
  brightness: Brightness.dark,
  primary: Palette.akzentHell,
  onPrimary: Color(0xFF00363F),
  primaryContainer: Color(0xFF004E5A),
  onPrimaryContainer: Color(0xFFCDE7EC),
  secondary: Color(0xFFBEC8CE),
  onSecondary: Color(0xFF29333A),
  secondaryContainer: Color(0xFF3F4A51),
  onSecondaryContainer: Color(0xFFDDE4E8),
  tertiary: Color(0xFFC3C3EB),
  onTertiary: Color(0xFF2C2F4D),
  tertiaryContainer: Color(0xFF424565),
  onTertiaryContainer: Color(0xFFE0E0FF),
  error: Color(0xFFF2B8B5),
  onError: Color(0xFF601410),
  errorContainer: Color(0xFF8C1D18),
  onErrorContainer: Color(0xFFF9DEDC),
  surface: Color(0xFF111416),
  onSurface: Color(0xFFE1E3E5),
  onSurfaceVariant: Color(0xFFC1C7CC),
  surfaceDim: Color(0xFF111416),
  surfaceBright: Color(0xFF373A3C),
  surfaceContainerLowest: Color(0xFF0C0F11),
  surfaceContainerLow: Color(0xFF191C1E),
  surfaceContainer: Color(0xFF1D2022),
  surfaceContainerHigh: Color(0xFF272A2C),
  surfaceContainerHighest: Color(0xFF323537),
  outline: Color(0xFF8B9297),
  outlineVariant: Color(0xFF41484D),
  shadow: Color(0xFF000000),
  scrim: Color(0xFF000000),
  inverseSurface: Color(0xFFE1E3E5),
  onInverseSurface: Color(0xFF2E3133),
  inversePrimary: Palette.akzent,
  surfaceTint: Palette.akzentHell,
);

/// Ein Statusfarbpaar: Vordergrund und Hintergrund (Container).
@immutable
class StatusFarbe {
  const StatusFarbe(this.vorne, this.hinten);
  final Color vorne;
  final Color hinten;

  static StatusFarbe lerp(StatusFarbe a, StatusFarbe b, double t) =>
      StatusFarbe(Color.lerp(a.vorne, b.vorne, t)!, Color.lerp(a.hinten, b.hinten, t)!);
}

/// Statusfarben als Theme-Erweiterung. Nur für Status, nie als Schmuck.
@immutable
class StatusFarben extends ThemeExtension<StatusFarben> {
  const StatusFarben({
    required this.fertig,
    required this.pruefen,
    required this.fehler,
    required this.laeuft,
    required this.wartet,
  });

  /// ok_auto, ok_verified.
  final StatusFarbe fertig;

  /// needs_review, Konfidenz „prüfen“.
  final StatusFarbe pruefen;

  /// failed, Konfidenz „unsicher“, Differenz.
  final StatusFarbe fehler;

  /// processing.
  final StatusFarbe laeuft;

  /// queued.
  final StatusFarbe wartet;

  static const hell = StatusFarben(
    fertig: StatusFarbe(Color(0xFF1C6A37), Color(0xFFD5EEDB)),
    pruefen: StatusFarbe(Color(0xFF6E5100), Color(0xFFFFE6A8)),
    fehler: StatusFarbe(Color(0xFFA4231B), Color(0xFFF9DEDC)),
    laeuft: StatusFarbe(Color(0xFF1F5F6B), Color(0xFFCDE7EC)),
    wartet: StatusFarbe(Color(0xFF41484D), Color(0xFFE0E3E5)),
  );

  static const dunkel = StatusFarben(
    fertig: StatusFarbe(Color(0xFF9AD8A9), Color(0xFF0E3A1D)),
    pruefen: StatusFarbe(Color(0xFFF5C95C), Color(0xFF3F2E00)),
    fehler: StatusFarbe(Color(0xFFF2B8B5), Color(0xFF5C1511)),
    laeuft: StatusFarbe(Color(0xFF8FCFDB), Color(0xFF003F49)),
    wartet: StatusFarbe(Color(0xFFC1C7CC), Color(0xFF323537)),
  );

  static StatusFarben von(BuildContext context) => Theme.of(context).extension<StatusFarben>()!;

  @override
  StatusFarben copyWith({
    StatusFarbe? fertig,
    StatusFarbe? pruefen,
    StatusFarbe? fehler,
    StatusFarbe? laeuft,
    StatusFarbe? wartet,
  }) => StatusFarben(
    fertig: fertig ?? this.fertig,
    pruefen: pruefen ?? this.pruefen,
    fehler: fehler ?? this.fehler,
    laeuft: laeuft ?? this.laeuft,
    wartet: wartet ?? this.wartet,
  );

  @override
  StatusFarben lerp(StatusFarben? other, double t) {
    if (other == null) return this;
    return StatusFarben(
      fertig: StatusFarbe.lerp(fertig, other.fertig, t),
      pruefen: StatusFarbe.lerp(pruefen, other.pruefen, t),
      fehler: StatusFarbe.lerp(fehler, other.fehler, t),
      laeuft: StatusFarbe.lerp(laeuft, other.laeuft, t),
      wartet: StatusFarbe.lerp(wartet, other.wartet, t),
    );
  }
}
