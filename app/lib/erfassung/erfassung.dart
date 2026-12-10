// Erfassung: Bilder aus Scanner, Galerie oder Teilen-Ziel werden zu
// Belegen. Ablauf je Seite: SHA-256 bilden, Duplikat prüfen, Original
// unverändert in den offenen Ordner, Arbeitskopie in den App-Ordner. Danach
// kommt der Beleg in die Warteschlange.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../daten/datenbank.dart';
import '../domain/modelle.dart';
import '../queue/warteschlange.dart';
import 'ablage.dart';

/// Ergebnis einer Übernahme.
class ErfassungsBericht {
  const ErfassungsBericht({required this.neueBelege, required this.duplikate, required this.fehler});

  /// IDs der neu angelegten Belege.
  final List<int> neueBelege;

  /// Seiten, die schon vorhanden waren (gleicher SHA-256).
  final int duplikate;

  /// Seiten, die nicht gelesen werden konnten.
  final int fehler;
}

/// Liest Breite und Höhe aus dem Bildkopf, ohne das Bild zu dekodieren.
Future<(int, int)?> bildGroesse(Uint8List bytes) async {
  try {
    final puffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final d = await ui.ImageDescriptor.encoded(puffer);
    final g = (d.width, d.height);
    d.dispose();
    puffer.dispose();
    return g;
  } catch (_) {
    return null;
  }
}

String _mime(String pfad) => switch (p.extension(pfad).toLowerCase()) {
  '.png' => 'image/png',
  '.webp' => 'image/webp',
  '.heic' || '.heif' => 'image/heic',
  _ => 'image/jpeg',
};

class ErfassungsDienst {
  ErfassungsDienst({
    required this.db,
    required this.ablage,
    required this.arbeitsOrdner,
    required this.warteschlange,
    this.groesse = bildGroesse,
  });

  final BelegDatenbank db;
  final OriginalAblage ablage;

  /// Ordner der Arbeitskopien (App-Speicher).
  final Directory arbeitsOrdner;
  final Warteschlange warteschlange;
  final Future<(int, int)?> Function(Uint8List) groesse;

  /// Übernimmt Belege. Jeder Eintrag von [belege] ist ein Beleg mit seinen
  /// Seiten (Bildpfade in Reihenfolge).
  Future<ErfassungsBericht> uebernimm(List<List<String>> belege, {BelegQuelle quelle = BelegQuelle.photo}) async {
    final neu = <int>[];
    var duplikate = 0;
    var fehler = 0;
    final gesehen = <String>{};
    await arbeitsOrdner.create(recursive: true);
    for (final seiten in belege) {
      final neueSeiten = <NeueSeite>[];
      for (final pfad in seiten) {
        final Uint8List bytes;
        try {
          bytes = await File(pfad).readAsBytes();
        } on FileSystemException {
          fehler++;
          continue;
        }
        final hash = sha256.convert(bytes).toString();
        if (gesehen.contains(hash) || await db.originalBekannt(hash)) {
          duplikate++;
          continue;
        }
        gesehen.add(hash);
        final endung = p.extension(pfad).isEmpty ? '.jpg' : p.extension(pfad).toLowerCase();
        final name = 'beleg-${hash.substring(0, 16)}$endung';
        final uri = await ablage.speichere(pfad, name: name, mime: _mime(pfad));
        final arbeit = File(p.join(arbeitsOrdner.path, name));
        await arbeit.writeAsBytes(bytes, flush: true);
        final g = await groesse(bytes);
        neueSeiten.add(
          NeueSeite(originalUri: uri, arbeitsPfad: arbeit.path, sha256: hash, breite: g?.$1, hoehe: g?.$2),
        );
      }
      if (neueSeiten.isNotEmpty) neu.add(await db.legeBelegAn(neueSeiten, quelle: quelle));
    }
    if (neu.isNotEmpty) await warteschlange.anstossen();
    return ErfassungsBericht(neueBelege: neu, duplikate: duplikate, fehler: fehler);
  }
}
