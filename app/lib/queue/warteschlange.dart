// Warteschlange über WorkManager: Belege werden im Hintergrund verarbeitet,
// auch wenn die App geschlossen wird. Die Oberfläche blockiert nie.

import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../daten/datenbank.dart';
import '../kern/erkenner.dart';
import '../kern/texterkennung.dart';
import 'verarbeitung.dart';

const String aufgabeVerarbeiten = 'belege-verarbeiten';

abstract interface class Warteschlange {
  /// Stößt die Verarbeitung aller wartenden Belege an.
  Future<void> anstossen();
}

/// Einstieg für WorkManager (eigener Isolate).
@pragma('vm:entry-point')
void hintergrundEinstieg() {
  Workmanager().executeTask((aufgabe, daten) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    await RustErkenner.init();
    final db = BelegDatenbank.oeffnen();
    try {
      await Verarbeitung(
        db: db,
        erkenner: const RustErkenner(),
        texterkennung: const MlKitTextErkennung(),
      ).verarbeiteWartende();
    } finally {
      await db.close();
    }
    // Fehler einzelner Belege stehen am Beleg; die Aufgabe selbst gelingt,
    // damit nachfolgende Aufgaben der Kette laufen.
    return true;
  });
}

class WorkManagerWarteschlange implements Warteschlange {
  WorkManagerWarteschlange._();

  static Future<WorkManagerWarteschlange> starten() async {
    await Workmanager().initialize(hintergrundEinstieg);
    return WorkManagerWarteschlange._();
  }

  @override
  Future<void> anstossen() => Workmanager().registerOneOffTask(
    aufgabeVerarbeiten,
    aufgabeVerarbeiten,
    // Läuft gerade eine Aufgabe, kommt die neue dahinter; so geht kein
    // Beleg verloren, der während eines Laufs dazukommt.
    existingWorkPolicy: ExistingWorkPolicy.append,
  );
}
