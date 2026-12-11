// Verarbeitung der Warteschlange: Beleg für Beleg, ein Fehler hält die
// übrigen nicht auf.

import '../daten/datenbank.dart';
import '../domain/modelle.dart';
import '../kern/erkenner.dart';
import '../kern/kern_ergebnis.dart';
import '../kern/texterkennung.dart';
import '../stufe/stufe.dart';

class VerarbeitungsBericht {
  const VerarbeitungsBericht({required this.verarbeitet, required this.fehlgeschlagen});
  final int verarbeitet;
  final int fehlgeschlagen;
}

class Verarbeitung {
  Verarbeitung({
    required this.db,
    required this.erkenner,
    this.texterkennung,
    this.stufe,
    String? engine,
    DateTime Function()? jetzt,
  }) : engine = engine ?? (texterkennung == null ? platzhalterEngine : pipelineEngine),
       jetzt = jetzt ?? DateTime.now;

  final BelegDatenbank db;
  final Erkenner erkenner;

  /// Texterkennung auf dem Gerät. Ohne sie gibt es nur Seitengrößen und den
  /// Platzhalter-Lauf (für Tests ohne ML Kit).
  final TextErkennung? texterkennung;

  /// Stärkere Stufe (M5); ohne sie bleibt es bei der lokalen Erkennung.
  final StufenDienst? stufe;

  /// Engine des Kerns: mit Texterkennung die Pipeline, sonst der Platzhalter.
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
      final te = texterkennung;
      final ocr = te == null ? platzhalterOcr('beleg-$id', seiten) : await te.erkenne('beleg-$id', seiten);
      // Mit Texterkennung: gelerntes Wissen (Wörterbuch, Vorlage) anwenden.
      final lokal = te == null
          ? await erkenner.erkenne(ocr, engine: engine, heute: _heute)
          : await erkenner.erkenneMitWissen(ocr, engine: engine, heute: _heute, wissen: await db.ladeWissen());
      final st = stufe;
      final json = st == null
          ? lokal
          : await st.verbessere(
              ocrJson: ocr,
              ergebnisJson: lokal,
              bilder: [for (final s in seiten) ?s.bild],
              heute: _heute,
            );
      await db.speichereLauf(id, KernErgebnis.ausJson(json), ocrJson: ocr);
      return true;
    } catch (e) {
      await db.setzeStatus(id, BelegStatus.failed, fehler: e.toString());
      return false;
    }
  }
}
