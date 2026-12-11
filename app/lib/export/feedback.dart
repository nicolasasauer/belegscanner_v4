// Feedback-Export „Erkennung melden“ (Konzept 8): ein Beleg als Fallordner
// im Format des Testsets (docs/ERFASSUNG.md), damit daraus ein Golden-Fall
// im privaten Repo `belegscanner-testbons` werden kann:
//
//   <fall>/seite-N.jpg          Arbeitsbilder
//   <fall>/ocr.json             OCR des Erkennungslaufs (Fall-ID gesetzt)
//   <fall>/erkannt.json         was die App erkannt hat
//   <fall>/truth.entwurf.json   Soll aus dem aktuellen (korrigierten) Stand
//
// Die Datei enthält einen echten Beleg. Die App verschickt nichts selbst; sie
// bietet die Datei nur zum Teilen an. Geschwärzt wird im privaten Repo
// (`tools/erfassung/schwaerzen.py`), das Soll prüft der Besitzer im
// truth-Editor.

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../daten/datenbank.dart';
import '../domain/modelle.dart';
import '../kern/erkenner.dart';
import 'export.dart';

/// Fall-ID für einen Beleg, z. B. `app-20261209-3` (Muster der Fall-IDs in
/// `schemas/ocr.schema.json`).
String feedbackFall(int belegId, DateTime? datum) {
  final d = datum == null ? 'ohne-datum' : zeitText(datum).substring(0, 10).replaceAll('-', '');
  return 'app-$d-$belegId';
}

class FeedbackDienst {
  FeedbackDienst({required this.db, required this.erkenner, this.lesen = dateiLesen});

  final BelegDatenbank db;
  final Erkenner erkenner;
  final DateiLeser lesen;

  /// ZIP mit dem Fallordner; `null`, wenn der Beleg noch nicht erkannt ist.
  Future<(String, Uint8List)?> erstelle(int belegId) async {
    final b = await (db.select(db.receipts)..where((r) => r.id.equals(belegId))).getSingleOrNull();
    if (b == null) return null;
    final ocrText = await db.ocrDesLaufs(belegId);
    final erkannt = await db.erkanntesErgebnis(belegId);
    final stand = await db.aktuellesErgebnis(belegId);
    if (ocrText == null || erkannt == null || stand == null) return null;

    final fall = feedbackFall(belegId, b.purchasedAt);
    final ocr = jsonDecode(ocrText) as Map<String, dynamic>..['receipt_id'] = fall;
    final seiten =
        await (db.select(db.receiptFiles)
              ..where((f) => f.receiptId.equals(belegId) & f.kind.equalsValue(DateiArt.work))
              ..orderBy([(f) => OrderingTerm.asc(f.pageNo)]))
            .get();
    final archiv = Archive();
    void datei(String name, List<int> inhalt) => archiv.addFile(ArchiveFile.bytes('$fall/$name', inhalt));
    String schoen(Object j) => const JsonEncoder.withIndent('  ').convert(j);

    for (final s in seiten) {
      final bytes = await lesen(s.uri);
      if (bytes == null) continue;
      final endung = p.extension(s.uri).isEmpty ? '.jpg' : p.extension(s.uri).toLowerCase();
      datei('seite-${s.pageNo}$endung', bytes);
      // Bilddatei im OCR-JSON auf den Namen im Fallordner setzen.
      final pages = (ocr['pages'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
      if (s.pageNo - 1 < pages.length) pages[s.pageNo - 1]['image'] = 'seite-${s.pageNo}$endung';
    }
    final ocrNeu = jsonEncode(ocr);
    final verified = b.status == BelegStatus.okVerified;
    final soll = await erkenner.sollAusErgebnis(
      stand,
      ocr: ocrNeu,
      hinweis: verified
          ? 'ENTWURF aus der App: vom Nutzer bestätigter Stand. Prüfen, dann als truth.json speichern.'
          : 'ENTWURF aus der App: Stand ohne Bestätigung. Prüfen, dann als truth.json speichern.',
    );
    datei('ocr.json', utf8.encode(schoen(ocr)));
    datei('erkannt.json', utf8.encode(schoen(jsonDecode(erkannt) as Object)));
    datei('truth.entwurf.json', utf8.encode(schoen(jsonDecode(soll) as Object)));
    return ('$fall.zip', Uint8List.fromList(ZipEncoder().encode(archiv)));
  }
}
