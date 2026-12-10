// Verarbeitung der Warteschlange: Beleg für Beleg, ein Fehler hält die
// übrigen nicht auf.

import '../daten/datenbank.dart';
import '../domain/modelle.dart';
import '../kern/erkenner.dart';
import '../kern/kern_ergebnis.dart';

class VerarbeitungsBericht {
  const VerarbeitungsBericht({required this.verarbeitet, required this.fehlgeschlagen});
  final int verarbeitet;
  final int fehlgeschlagen;
}

class Verarbeitung {
  Verarbeitung({required this.db, required this.erkenner, this.engine = platzhalterEngine, DateTime Function()? jetzt})
    : jetzt = jetzt ?? DateTime.now;

  final BelegDatenbank db;
  final Erkenner erkenner;

  /// Engine des Kerns; in M1 der Platzhalter-Lauf.
  final String engine;
  final DateTime Function() jetzt;

  String get _heute {
    final d = jetzt();
    String zwei(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${zwei(d.month)}-${zwei(d.day)}';
  }

  /// Verarbeitet, bis keine wartenden Belege mehr da sind (auch solche, die
  /// während des Laufs dazukommen).
  Future<VerarbeitungsBericht> verarbeiteWartende() async {
    var ok = 0;
    var fehler = 0;
    final versucht = <int>{};
    while (true) {
      final ids = (await db.wartendeBelege()).where((id) => !versucht.contains(id)).toList();
      if (ids.isEmpty) break;
      for (final id in ids) {
        versucht.add(id);
        if (await verarbeite(id)) {
          ok++;
        } else {
          fehler++;
        }
      }
    }
    return VerarbeitungsBericht(verarbeitet: ok, fehlgeschlagen: fehler);
  }

  /// Ein Beleg: Status „wird gelesen“, Kern aufrufen, Lauf speichern.
  Future<bool> verarbeite(int id) async {
    await db.setzeStatus(id, BelegStatus.processing);
    try {
      final seiten = await db.ocrSeiten(id);
      final ocr = platzhalterOcr('beleg-$id', seiten);
      final json = await erkenner.erkenne(ocr, engine: engine, heute: _heute);
      await db.speichereLauf(id, KernErgebnis.ausJson(json), ocrJson: ocr);
      return true;
    } catch (e) {
      await db.setzeStatus(id, BelegStatus.failed, fehler: e.toString());
      return false;
    }
  }
}
