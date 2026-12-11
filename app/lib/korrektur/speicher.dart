// Speicher der Korrektur in der Datenbank. „Fertig“ lernt: aus dem, was die
// Erkennung lieferte, und dem, was der Nutzer bestätigt hat, wachsen
// Artikel-Wörterbuch und Händler-Vorlage (Konzept 3.9).

import 'dart:convert';

import '../daten/datenbank.dart';
import '../kern/erkenner.dart';
import '../kern/kern_ergebnis.dart';
import 'bearbeitung.dart';

class DbKorrekturSpeicher implements KorrekturSpeicher {
  DbKorrekturSpeicher({required this.db, required this.belegId, required this.erkenner});

  final BelegDatenbank db;
  final int belegId;
  final Erkenner erkenner;

  @override
  Future<void> speichere(KernErgebnis stand, {required bool bestaetigt}) async {
    await db.speichereStand(belegId, stand, bestaetigt: bestaetigt);
    if (bestaetigt) await _lerne(stand);
  }

  Future<void> _lerne(KernErgebnis stand) async {
    final markt = stand.markt;
    final erkannt = await db.erkanntesErgebnis(belegId);
    if (markt == null || erkannt == null) return;
    String positionen(String ergebnisJson) => jsonEncode((jsonDecode(ergebnisJson) as Map<String, dynamic>)['items']);
    final wissen = await erkenner.lerne(
      await db.ladeWissen(),
      markt: markt,
      erkannt: positionen(erkannt),
      bestaetigt: positionen(stand.json),
    );
    await db.speichereWissen(wissen);
  }

  @override
  Future<void> protokolliere(String art, {String? vorher, String? nachher, List<String> zeilen = const []}) =>
      db.protokolliere(belegId, art, vorher: vorher, nachher: nachher, zeilen: zeilen);
}
