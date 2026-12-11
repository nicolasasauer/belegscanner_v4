// Export als ZIP (Konzept 8): `belege.json` nach
// `schemas/export.schema.json`, CSV für Tabellenprogramme, Bilder.
//
// Bilder sind die Arbeitskopien aus dem App-Ordner. Die unveränderten
// Originale liegen ohnehin im offenen Ordner (Pictures/Belegscanner); ihre
// SHA-256 steht im Export, damit ein Import Duplikate erkennt.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../daten/datenbank.dart';
import '../domain/modelle.dart';

/// Version des Exportformats (`schemas/export.schema.json`).
const int exportSchemaVersion = 1;

/// Kennung des Formats in `belege.json`.
const String exportFormat = 'belegscanner-export';

/// Dateinamen im ZIP.
abstract final class ExportDateien {
  static const json = 'belege.json';
  static const belegeCsv = 'belege.csv';
  static const positionenCsv = 'positionen.csv';
  static const bilder = 'bilder';
}

/// Liest eine Datei (Arbeitsbild); `null`, wenn es sie nicht mehr gibt.
typedef DateiLeser = Future<Uint8List?> Function(String pfad);

Future<Uint8List?> dateiLesen(String pfad) async {
  final f = File(pfad);
  return await f.exists() ? f.readAsBytes() : null;
}

/// Zeitpunkt ohne Zeitzone, wie Drift ihn speichert (`JJJJ-MM-TTTHH:MM:SS`).
String zeitText(DateTime t) => t.toIso8601String().split('.').first;

/// Cent als Euro mit Komma, ohne Gleitkomma („-1,05“).
String euroText(int cents) {
  final betrag = cents.abs();
  return '${cents < 0 ? '-' : ''}${betrag ~/ 100},${(betrag % 100).toString().padLeft(2, '0')}';
}

/// Ein Feld für CSV mit Semikolon (Excel in Deutschland): in Anführungszeichen,
/// wenn nötig.
String csvFeld(Object? wert) {
  final s = wert?.toString() ?? '';
  if (s.contains(RegExp('[;"\r\n]'))) return '"${s.replaceAll('"', '""')}"';
  return s;
}

String _csv(List<List<Object?>> zeilen) =>
    // BOM, damit Tabellenprogramme UTF-8 erkennen; Zeilenende CRLF.
    '\uFEFF${zeilen.map((z) => z.map(csvFeld).join(';')).join('\r\n')}\r\n';

class ExportDienst {
  ExportDienst({required this.db, this.lesen = dateiLesen, this.appVersion = ''});

  final BelegDatenbank db;
  final DateiLeser lesen;
  final String appVersion;

  /// Alle nicht gelöschten Belege mit Stand, Positionen, Kategorien,
  /// Regeln, gelerntem Wissen und Bildern als ZIP.
  Future<Uint8List> erstelle({required DateTime jetzt}) async {
    final archiv = Archive();
    void datei(String name, List<int> inhalt) => archiv.addFile(ArchiveFile.bytes(name, inhalt));

    final kategorien = await (db.select(db.categories)..orderBy([(c) => OrderingTerm.asc(c.id)])).get();
    final katName = {for (final k in await db.kategorien()) k.id: k};
    final regeln = await (db.select(db.rules)..orderBy([(r) => OrderingTerm.asc(r.id)])).get();
    final belege =
        await (db.select(db.receipts)
              ..where((r) => r.deletedAt.isNull())
              ..orderBy([(r) => OrderingTerm.asc(r.id)]))
            .get();

    final belegeJson = <Map<String, Object?>>[];
    final belegeCsv = <List<Object?>>[
      ['beleg_id', 'datum', 'markt', 'summe', 'waehrung', 'status', 'positionen', 'kommentar'],
    ];
    final positionenCsv = <List<Object?>>[
      [
        'beleg_id',
        'datum',
        'markt',
        'position',
        'typ',
        'name',
        'menge',
        'einheit',
        'einzelpreis',
        'betrag',
        'steuer',
        'kategorie',
        'quellzeilen',
      ],
    ];

    for (final b in belege) {
      final seiten =
          await (db.select(db.receiptFiles)
                ..where((f) => f.receiptId.equals(b.id) & f.kind.equalsValue(DateiArt.work))
                ..orderBy([(f) => OrderingTerm.asc(f.pageNo)]))
              .get();
      final seitenJson = <Map<String, Object?>>[];
      for (final s in seiten) {
        final bytes = await lesen(s.uri);
        final endung = p.extension(s.uri).isEmpty ? '.jpg' : p.extension(s.uri).toLowerCase();
        final name = '${ExportDateien.bilder}/${b.id}/seite-${s.pageNo}$endung';
        if (bytes != null) datei(name, bytes);
        seitenJson.add({
          'datei': bytes == null ? null : name,
          'sha256': s.sha256,
          'w': s.w,
          'h': s.h,
          'overlap_prev_lines': s.overlapPrevLines,
        });
      }

      final eid = b.activeExtractionId;
      final lauf = eid == null
          ? null
          : await (db.select(db.extractions)..where((e) => e.id.equals(eid))).getSingleOrNull();
      final stand =
          await (db.select(db.histories)
                ..where((h) => h.receiptId.equals(b.id))
                ..orderBy([(h) => OrderingTerm.desc(h.id)])
                ..limit(1))
              .getSingleOrNull();
      final positionen = eid == null
          ? const <ItemZeile>[]
          : await (db.select(db.items)
                  ..where((i) => i.extractionId.equals(eid))
                  ..orderBy([(i) => OrderingTerm.asc(i.position)]))
                .get();

      Object? json(String? text) => text == null ? null : jsonDecode(text);
      belegeJson.add({
        'id': b.id,
        'status': b.status.dbWert,
        'source': b.source.dbWert,
        'created_at': zeitText(b.createdAt),
        'purchased_at': b.purchasedAt == null ? null : zeitText(b.purchasedAt!),
        'store': b.storeRaw,
        'currency': b.currency,
        'total_cents': b.totalCents,
        'comment': b.comment,
        'tags': b.tags == null ? const <String>[] : jsonDecode(b.tags!),
        'warranty_until': b.warrantyUntil == null ? null : zeitText(b.warrantyUntil!),
        'verified_at': b.verifiedAt == null ? null : zeitText(b.verifiedAt!),
        'seiten': seitenJson,
        'erkannt': lauf == null || lauf.resultJson == null
            ? null
            : {
                'engine': lauf.engine,
                'engine_version': lauf.engineVersion,
                'created_at': zeitText(lauf.createdAt),
                'ergebnis': json(lauf.resultJson),
                'ocr': json(lauf.ocrJson),
              },
        'stand': stand == null
            ? null
            : {
                'created_at': zeitText(stand.createdAt),
                'bestaetigt': stand.verified,
                'ergebnis': json(stand.resultJson),
              },
        'positionen': [
          for (final i in positionen)
            {
              'position': i.position,
              'type': i.type.dbWert,
              'name': i.name,
              'source_line_ids': jsonDecode(i.sourceLineIds),
              'qty': i.qty,
              'unit': i.unit,
              'unit_price_cents': i.unitPriceCents,
              'amount_cents': i.amountCents,
              'tax_code': i.taxCode,
              'category_id': i.categoryId,
              'category_source': i.categorySource,
              'confidence': i.confidence,
              'user_edited': i.userEdited,
            },
        ],
      });

      final datum = b.purchasedAt == null ? '' : zeitText(b.purchasedAt!).substring(0, 10);
      belegeCsv.add([
        b.id,
        datum,
        b.storeRaw,
        b.totalCents == null ? null : euroText(b.totalCents!),
        b.currency,
        b.status.dbWert,
        positionen.length,
        b.comment,
      ]);
      for (final i in positionen) {
        final k = katName[i.categoryId];
        positionenCsv.add([
          b.id,
          datum,
          b.storeRaw,
          i.position + 1,
          i.type.dbWert,
          i.name,
          i.qty?.toString().replaceAll('.', ','),
          i.unit,
          i.unitPriceCents == null ? null : euroText(i.unitPriceCents!),
          euroText(i.amountCents),
          i.taxCode,
          // Mitgelieferte Kategorien mit ihrem Schlüssel (sprachunabhängig).
          k?.standardSchluessel ?? k?.name,
          (jsonDecode(i.sourceLineIds) as List).join(' '),
        ]);
      }
    }

    final export = {
      'schema_version': exportSchemaVersion,
      'format': exportFormat,
      'erstellt': zeitText(jetzt),
      'app_version': appVersion,
      'kategorien': [
        for (final k in kategorien)
          {'id': k.id, 'name': k.name, 'standard_key': k.standardKey, 'parent_id': k.parentId},
      ],
      'regeln': [
        for (final r in regeln)
          {'pattern': r.pattern, 'source': r.source, 'category_id': r.categoryId, 'created_at': zeitText(r.createdAt)},
      ],
      'wissen': jsonDecode(await db.ladeWissen()),
      'belege': belegeJson,
    };
    datei(ExportDateien.json, utf8.encode(const JsonEncoder.withIndent('  ').convert(export)));
    datei(ExportDateien.belegeCsv, utf8.encode(_csv(belegeCsv)));
    datei(ExportDateien.positionenCsv, utf8.encode(_csv(positionenCsv)));
    return Uint8List.fromList(ZipEncoder().encode(archiv));
  }
}

/// Dateiname eines Exports, z. B. `belege-2026-12-11.zip`.
String exportDateiname(DateTime jetzt) => 'belege-${zeitText(jetzt).substring(0, 10)}.zip';
