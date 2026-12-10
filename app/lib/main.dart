// Einstieg der App.

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'daten/datenbank.dart';
import 'erfassung/ablage.dart';
import 'erfassung/erfassung.dart';
import 'erfassung/quellen.dart';
import 'kern/erkenner.dart';
import 'queue/warteschlange.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustErkenner.init();
  final db = BelegDatenbank.oeffnen();
  final warteschlange = await WorkManagerWarteschlange.starten();
  // Nach einem Absturz hängen gebliebene Belege wieder einreihen.
  await db.setzeHaengendeZurueck();
  if ((await db.wartendeBelege()).isNotEmpty) await warteschlange.anstossen();
  final ordner = await getApplicationSupportDirectory();
  final erfassung = ErfassungsDienst(
    db: db,
    ablage: const MediaStoreAblage(),
    arbeitsOrdner: Directory(p.join(ordner.path, 'arbeitsbilder')),
    warteschlange: warteschlange,
  );
  runApp(
    BelegApp(
      db: db,
      erfassung: erfassung,
      scanner: const ScannerQuelle(),
      galerie: GalerieQuelle(),
      teilen: TeilenZiel(),
    ),
  );
}
