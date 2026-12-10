// Theme der App: Material 3 mit eigenem ColorScheme, Typo mit gleich
// breiten Ziffern für Beträge und Tokens für Formen und Größen.

import 'package:material_ui/material_ui.dart';

import 'farben.dart';
import 'tokens.dart';

/// Schriftfamilie (in assets/fonts mitgeliefert, Apache-2.0).
const String schriftfamilie = 'Roboto';

/// Gleich breite Ziffern: Beträge stehen untereinander sauber in einer Spalte.
const List<FontFeature> gleichBreiteZiffern = [FontFeature.tabularFigures()];

/// Zusätzliche Textstile für Zahlen.
@immutable
class ZahlenTypo extends ThemeExtension<ZahlenTypo> {
  const ZahlenTypo({required this.gross, required this.normal, required this.klein});

  /// Summe im Kopf der Detailansicht.
  final TextStyle gross;

  /// Beträge in Karten und Positionen.
  final TextStyle normal;

  /// Einzelpreise, Mengen.
  final TextStyle klein;

  static ZahlenTypo von(BuildContext context) => Theme.of(context).extension<ZahlenTypo>()!;

  @override
  ZahlenTypo copyWith({TextStyle? gross, TextStyle? normal, TextStyle? klein}) =>
      ZahlenTypo(gross: gross ?? this.gross, normal: normal ?? this.normal, klein: klein ?? this.klein);

  @override
  ZahlenTypo lerp(ZahlenTypo? other, double t) {
    if (other == null) return this;
    return ZahlenTypo(
      gross: TextStyle.lerp(gross, other.gross, t)!,
      normal: TextStyle.lerp(normal, other.normal, t)!,
      klein: TextStyle.lerp(klein, other.klein, t)!,
    );
  }
}

TextTheme _textTheme(ColorScheme s) {
  TextStyle st(double size, double height, FontWeight w, [double spacing = 0]) => TextStyle(
    fontFamily: schriftfamilie,
    fontSize: size,
    height: height,
    fontWeight: w,
    letterSpacing: spacing,
    color: s.onSurface,
  );
  return TextTheme(
    displaySmall: st(36, 1.22, FontWeight.w400),
    headlineMedium: st(28, 1.29, FontWeight.w400),
    headlineSmall: st(24, 1.33, FontWeight.w400),
    titleLarge: st(22, 1.27, FontWeight.w400),
    titleMedium: st(16, 1.5, FontWeight.w500, 0.15),
    titleSmall: st(14, 1.43, FontWeight.w500, 0.1),
    bodyLarge: st(16, 1.5, FontWeight.w400, 0.15),
    bodyMedium: st(14, 1.43, FontWeight.w400, 0.25),
    bodySmall: st(12, 1.33, FontWeight.w400, 0.4),
    labelLarge: st(14, 1.43, FontWeight.w500, 0.1),
    labelMedium: st(12, 1.33, FontWeight.w500, 0.5),
    labelSmall: st(11, 1.45, FontWeight.w500, 0.5),
  );
}

ZahlenTypo _zahlen(ColorScheme s) {
  TextStyle z(double size, double height, FontWeight w) => TextStyle(
    fontFamily: schriftfamilie,
    fontSize: size,
    height: height,
    fontWeight: w,
    color: s.onSurface,
    fontFeatures: gleichBreiteZiffern,
  );
  return ZahlenTypo(
    gross: z(22, 1.27, FontWeight.w500),
    normal: z(16, 1.5, FontWeight.w500),
    klein: z(12, 1.33, FontWeight.w400),
  );
}

/// Theme für hell oder dunkel.
ThemeData belegTheme(Brightness helligkeit) {
  final s = helligkeit == Brightness.light ? farbschemaHell : farbschemaDunkel;
  final text = _textTheme(s);
  return ThemeData(
    useMaterial3: true,
    colorScheme: s,
    fontFamily: schriftfamilie,
    textTheme: text,
    scaffoldBackgroundColor: s.surface,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    splashFactory: InkRipple.splashFactory,
    extensions: [helligkeit == Brightness.light ? StatusFarben.hell : StatusFarben.dunkel, _zahlen(s)],
    appBarTheme: AppBarTheme(
      backgroundColor: s.surface,
      foregroundColor: s.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: s.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: Radien.mittelRund,
        side: BorderSide(color: s.outlineVariant),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const RoundedRectangleBorder(borderRadius: Radien.kleinRund),
      labelStyle: text.labelLarge,
      side: BorderSide(color: s.outlineVariant),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(Hoehen.tippflaeche, Hoehen.tippflaeche),
        shape: const RoundedRectangleBorder(borderRadius: Radien.mittelRund),
        textStyle: text.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(Hoehen.tippflaeche, Hoehen.tippflaeche),
        shape: const RoundedRectangleBorder(borderRadius: Radien.mittelRund),
        textStyle: text.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(Hoehen.tippflaeche, Hoehen.tippflaeche),
        shape: const RoundedRectangleBorder(borderRadius: Radien.mittelRund),
        textStyle: text.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(Hoehen.tippflaeche, Hoehen.tippflaeche)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: s.primary,
      foregroundColor: s.onPrimary,
      shape: const RoundedRectangleBorder(borderRadius: Radien.grossRund),
      elevation: 1,
    ),
    dividerTheme: DividerThemeData(color: s.outlineVariant, thickness: 1, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: Radien.kleinRund),
      backgroundColor: s.inverseSurface,
      contentTextStyle: text.bodyMedium?.copyWith(color: s.onInverseSurface),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}
