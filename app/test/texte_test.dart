// Lokalisierung: UI-Texte stehen nur in den ARB-Dateien (de Standard, en),
// nie fest im Code.

import 'dart:convert';
import 'dart:io';

import 'package:belegscanner/l10n/generiert/texte.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Feste Texte an typischen UI-Stellen: Text('…'), tooltip: '…' usw. mit
/// mindestens einem Buchstaben.
final _festerText = RegExp(
  r'''(Text\(|tooltip:|label:|semanticsLabel:|hintText:|labelText:|title:|message:)\s*(['"])[^'"]*[A-Za-zÄÖÜäöüß][^'"]*\2''',
);

/// Dateien ohne UI-Texte im Sinne der Regel (erzeugt oder Beispieldaten).
bool _ausgenommen(String pfad) =>
    pfad.contains('/l10n/generiert/') ||
    pfad.contains('/kern/rust/') ||
    pfad.endsWith('.g.dart') ||
    pfad.endsWith('beispieldaten.dart');

List<String> festeTexte(Iterable<File> dateien) => [
  for (final f in dateien)
    for (final (i, zeile) in f.readAsLinesSync().indexed)
      if (!zeile.trimLeft().startsWith('//') && _festerText.hasMatch(zeile)) '${f.path}:${i + 1}: ${zeile.trim()}',
];

Map<String, dynamic> _arb(String sprache) =>
    jsonDecode(File('lib/l10n/app_$sprache.arb').readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('keine festen UI-Texte in lib/', () {
    final dateien = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !_ausgenommen(f.path));
    expect(festeTexte(dateien), isEmpty);
  });

  test('Gegenprobe: ein fester Text wird gefunden', () {
    final tmp = File('${Directory.systemTemp.createTempSync('texte').path}/x.dart')
      ..writeAsStringSync("final a = Text('Speichern');\nfinal b = Text(t.ok);\n");
    expect(festeTexte([tmp]).length, 1);
  });

  test('de und en haben dieselben Schlüssel', () {
    final de = _arb('de').keys.where((k) => !k.startsWith('@')).toSet();
    final en = _arb('en').keys.where((k) => !k.startsWith('@')).toSet();
    expect(en.difference(de), isEmpty);
    expect(de.difference(en), isEmpty);
  });

  test('Deutsch ist Standard, Englisch vorhanden', () {
    expect(Texte.supportedLocales, containsAll(const [Locale('de'), Locale('en')]));
    expect(lookupTexte(const Locale('de')).listeTitel, 'Belege');
    expect(lookupTexte(const Locale('en')).listeTitel, 'Receipts');
  });
}
