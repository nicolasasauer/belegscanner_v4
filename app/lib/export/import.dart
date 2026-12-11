// Import eines Exports (ZIP, `schemas/export.schema.json`).
//
// - Belege, deren Original (SHA-256) schon bekannt ist, werden übersprungen.
// - Der erkannte Lauf wird als neuer Erkennungslauf gespeichert, der
//   korrigierte Stand als Eintrag im Verlauf; Positionen, Kategorien und
//   Suchindex entstehen dabei wie bei einer Erkennung in der App.
// - Kategorien: mitgelieferte über ihren Schlüssel, eigene über Name und
//   Elternkategorie; fehlende werden angelegt. Regeln kommen dazu.
// - Gelerntes Wissen wird nur übernommen, wenn die App noch keines hat.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../daten/datenbank.dart';
import '../domain/modelle.dart';
import '../kern/kern_ergebnis.dart';
import 'export.dart';

/// Ergebnis eines Imports.
class ImportBericht {
  const ImportBericht({required this.neu, required this.bekannt});

  /// Neu angelegte Belege.
  final int neu;

  /// Übersprungen, weil schon vorhanden.
  final int bekannt;
}

/// Die Datei ist kein gültiger Export (oder eine neuere Version).
class ImportFehler implements Exception {
  const ImportFehler(this.grund);
  final String grund;

  @override
  String toString() => 'ImportFehler: $grund';
}

DateTime? _zeit(Object? v) => v == null ? null : DateTime.parse(v as String);

class ImportDienst {
  ImportDienst({required this.db, required this.arbeitsOrdner});

  final BelegDatenbank db;

  /// Ziel der Bilder (App-Ordner wie bei der Erfassung).
  final Directory arbeitsOrdner;

  Future<ImportBericht> importiere(Uint8List zip) async {
    final Archive archiv;
    try {
      archiv = ZipDecoder().decodeBytes(zip);
    } catch (e) {
      throw ImportFehler('kein ZIP: $e');
    }
    final datei = archiv.findFile(ExportDateien.json);
    if (datei == null) throw const ImportFehler('belege.json fehlt');
    final Map<String, dynamic> export;
    try {
      export = jsonDecode(utf8.decode(datei.content)) as Map<String, dynamic>;
    } catch (e) {
      throw ImportFehler('belege.json ungültig: $e');
    }
    if (export['format'] != exportFormat) throw const ImportFehler('kein Export des Belegscanners');
    final version = export['schema_version'];
    if (version is! int || version > exportSchemaVersion) {
      throw ImportFehler('Version $version wird nicht unterstützt');
    }

    await arbeitsOrdner.create(recursive: true);
    final kategorien = await _kategorien((export['kategorien'] as List? ?? const []).cast<Map<String, dynamic>>());
    await _regeln((export['regeln'] as List? ?? const []).cast<Map<String, dynamic>>(), kategorien);
    final wissen = export['wissen'];
    if (wissen is Map<String, dynamic> && await _ohneWissen()) {
      await db.speichereWissen(jsonEncode(wissen));
    }

    var neu = 0;
    var bekannt = 0;
    for (final b in (export['belege'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      if (await _importiereBeleg(b, archiv)) {
        neu++;
      } else {
        bekannt++;
      }
    }
    return ImportBericht(neu: neu, bekannt: bekannt);
  }

  Future<bool> _ohneWissen() async {
    final w = jsonDecode(await db.ladeWissen()) as Map<String, dynamic>;
    return (w['woerterbuch'] as List).isEmpty && (w['vorlagen'] as List).isEmpty;
  }

  /// Kategorie-ids des Exports → lokale ids.
  Future<Map<int, int>> _kategorien(List<Map<String, dynamic>> liste) async {
    final lokal = await db.select(db.categories).get();
    final zuordnung = <int, int>{};
    var offen = [...liste];
    // Eltern vor Kindern; was keine bekannte Elternkategorie hat, wird oben angelegt.
    while (offen.isNotEmpty) {
      final rest = <Map<String, dynamic>>[];
      for (final k in offen) {
        final id = (k['id'] as num).toInt();
        final elternAlt = (k['parent_id'] as num?)?.toInt();
        if (elternAlt != null && !zuordnung.containsKey(elternAlt) && liste.any((x) => x['id'] == elternAlt)) {
          rest.add(k);
          continue;
        }
        final eltern = elternAlt == null ? null : zuordnung[elternAlt];
        final schluessel = k['standard_key'] as String?;
        final name = k['name'] as String;
        final vorhanden = lokal
            .where(
              (c) => schluessel != null
                  ? c.standardKey == schluessel
                  : c.standardKey == null && c.name == name && c.parentId == eltern,
            )
            .firstOrNull;
        if (vorhanden != null) {
          zuordnung[id] = vorhanden.id;
        } else {
          final neu = await db
              .into(db.categories)
              .insert(CategoriesCompanion.insert(name: name, standardKey: Value(schluessel), parentId: Value(eltern)));
          zuordnung[id] = neu;
          lokal.add(CategoryZeile(id: neu, name: name, standardKey: schluessel, parentId: eltern));
        }
      }
      if (rest.length == offen.length) throw const ImportFehler('Kategorien bilden einen Kreis');
      offen = rest;
    }
    return zuordnung;
  }

  Future<void> _regeln(List<Map<String, dynamic>> regeln, Map<int, int> kategorien) async {
    for (final r in regeln) {
      final k = kategorien[(r['category_id'] as num).toInt()];
      if (k == null) continue;
      await db
          .into(db.rules)
          .insert(
            RulesCompanion.insert(
              pattern: r['pattern'] as String,
              source: r['source'] as String,
              categoryId: k,
              createdAt: _zeit(r['created_at']) ?? db.jetzt(),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    await db.kategorisiereAlle();
  }

  /// Legt einen Beleg an; `false`, wenn er schon da ist.
  Future<bool> _importiereBeleg(Map<String, dynamic> b, Archive archiv) async {
    final seiten = (b['seiten'] as List? ?? const []).cast<Map<String, dynamic>>();
    for (final s in seiten) {
      if (await db.originalBekannt(s['sha256'] as String)) return false;
    }
    final neueSeiten = <NeueSeite>[];
    for (final (i, s) in seiten.indexed) {
      final name = s['datei'] as String?;
      final inhalt = name == null ? null : archiv.findFile(name)?.content;
      final sha = s['sha256'] as String;
      final ziel = File(p.join(arbeitsOrdner.path, 'import-$sha-${i + 1}${name == null ? '.jpg' : p.extension(name)}'));
      if (inhalt != null) await ziel.writeAsBytes(inhalt);
      neueSeiten.add(
        NeueSeite(
          // Das Original liegt nicht im Export; die importierte Kopie steht
          // an seiner Stelle, mit der SHA-256 des Originals.
          originalUri: ziel.path,
          arbeitsPfad: ziel.path,
          sha256: sha,
          breite: (s['w'] as num?)?.toInt(),
          hoehe: (s['h'] as num?)?.toInt(),
        ),
      );
    }
    if (neueSeiten.isEmpty) return false;
    final quelle = BelegQuelle.ausDb(b['source'] as String? ?? 'photo');
    final id = await db.legeBelegAn(neueSeiten, quelle: quelle);

    final erkannt = b['erkannt'] as Map<String, dynamic>?;
    if (erkannt != null && erkannt['ergebnis'] != null) {
      final ocr = erkannt['ocr'];
      await db.speichereLauf(
        id,
        KernErgebnis.ausJson(jsonEncode(erkannt['ergebnis'])),
        ocrJson: ocr == null ? null : jsonEncode(ocr),
      );
    }
    final stand = b['stand'] as Map<String, dynamic>?;
    if (stand != null && stand['ergebnis'] != null && erkannt != null) {
      await db.speichereStand(
        id,
        KernErgebnis.ausJson(jsonEncode(stand['ergebnis'])),
        bestaetigt: stand['bestaetigt'] == true,
      );
    }
    // Kopfdaten wie im Export (Status, Zeiten, Kommentar …).
    var status = BelegStatus.ausDb(b['status'] as String? ?? 'queued');
    if (status == BelegStatus.processing || erkannt == null) status = BelegStatus.queued;
    final tags = b['tags'] as List?;
    await (db.update(db.receipts)..where((r) => r.id.equals(id))).write(
      ReceiptsCompanion(
        status: Value(status),
        createdAt: Value(_zeit(b['created_at']) ?? db.jetzt()),
        purchasedAt: b.containsKey('purchased_at') ? Value(_zeit(b['purchased_at'])) : const Value.absent(),
        storeRaw: Value(b['store'] as String?),
        currency: Value(b['currency'] as String? ?? 'EUR'),
        totalCents: Value((b['total_cents'] as num?)?.toInt()),
        comment: Value(b['comment'] as String?),
        tags: Value(tags == null || tags.isEmpty ? null : jsonEncode(tags)),
        warrantyUntil: Value(_zeit(b['warranty_until'])),
        verifiedAt: Value(_zeit(b['verified_at'])),
      ),
    );
    await db.aktualisiereSuche(id);
    return true;
  }
}
