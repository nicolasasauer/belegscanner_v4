// Formatierung von Beträgen und Daten nach Sprache der App.

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String _locale(BuildContext context) => Localizations.localeOf(context).toLanguageTag();

/// Betrag aus Cent, z. B. „23,47 €“ (de) oder „€23.47“ (en). Zwischen Zahl
/// und Währung steht ein geschütztes Leerzeichen, das Minus ist ein echtes
/// Minuszeichen. [vorzeichen] zeigt auch das Plus.
String betragText(BuildContext context, int cents, {bool vorzeichen = false}) {
  final f = NumberFormat.currency(locale: _locale(context), symbol: '€', decimalDigits: 2);
  final text = f.format(cents.abs() / 100).replaceAll(' ', ' ');
  if (cents < 0) return '−$text';
  if (vorzeichen && cents > 0) return '+$text';
  return text;
}

/// Datum kurz, z. B. „10.12.2026“ (de) oder „12/10/2026“ (en).
String datumText(BuildContext context, DateTime datum) => DateFormat.yMd(_locale(context)).format(datum);

/// Menge ohne überflüssige Nachkommastellen, z. B. „2“ oder „0,456“.
String mengeText(BuildContext context, double menge) {
  final f = NumberFormat.decimalPattern(_locale(context))..maximumFractionDigits = 3;
  return f.format(menge);
}
