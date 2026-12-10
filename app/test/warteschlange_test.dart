// Erfassung und Warteschlange mit Attrappen für Kern, Ablage und
// WorkManager: Duplikate, unveränderte Originale, Verarbeitung ohne
// Blockade.

import 'dart:io';

import 'package:belegscanner/daten/datenbank.dart';
import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/erfassung/ablage.dart';
import 'package:belegscanner/erfassung/erfassung.dart';
import 'package:belegscanner/kern/erkenner.dart';
import 'package:belegscanner/queue/verarbeitung.dart';
import 'package:belegscanner/queue/warteschlange.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'datenbank_test.dart' show ergebnisJson;

class _Ablage implements OriginalAblage {
  _Ablage(this.ordner);
  final Directory ordner;
  final gespeichert = <String>[];

  @override
  Future<String> speichere(String pfad, {required String name, required String mime}) async {
    final ziel = File('${ordner.path}/$name');
    await File(pfad).copy(ziel.path);
    gespeichert.add(ziel.path);
    return 'content://media/external/images/${gespeichert.length}';
  }
}

class _Schlange implements Warteschlange {
  int angestossen = 0;
  @override
  Future<void> anstossen() async => angestossen++;
}

class _Kern implements Erkenner {
  _Kern({this.scheitertBei = const {}});
  final Set<String> scheitertBei;
  final aufrufe = <String>[];

  @override
  Future<String> erkenne(String ocrJson, {required String engine, String? heute}) async {
    final id = RegExp(r'"receipt_id":"([^"]+)"').firstMatch(ocrJson)!.group(1)!;
    aufrufe.add(id);
    if (scheitertBei.contains(id)) throw 'Kern meldet Fehler';
    return ergebnisJson(
      pruefungen: [
        {'name': 'sum', 'outcome': 'skipped'},
      ],
    );
  }
}

void main() {
  late Directory tmp;
  late BelegDatenbank db;
  late _Ablage ablage;
  late _Schlange schlange;
  late ErfassungsDienst dienst;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('beleg_test');
    await Directory('${tmp.path}/ablage').create();
    db = BelegDatenbank(NativeDatabase.memory());
    ablage = _Ablage(Directory('${tmp.path}/ablage'));
    schlange = _Schlange();
    dienst = ErfassungsDienst(
      db: db,
      ablage: ablage,
      arbeitsOrdner: Directory('${tmp.path}/arbeit'),
      warteschlange: schlange,
      groesse: (b) async => (100, 200),
    );
  });
  tearDown(() async {
    await db.close();
    await tmp.delete(recursive: true);
  });

  Future<String> bild(String name, List<int> bytes) async {
    final f = File('${tmp.path}/$name');
    await f.writeAsBytes(bytes);
    return f.path;
  }

  test('Original wird unverändert abgelegt, Beleg wartet, Warteschlange angestoßen', () async {
    final bytes = List<int>.generate(1000, (i) => i % 251);
    final b = await dienst.uebernimm([
      [await bild('a.jpg', bytes), await bild('b.jpg', bytes.reversed.toList())],
    ]);
    expect(b.neueBelege.length, 1);
    expect(b.duplikate, 0);
    expect(await File(ablage.gespeichert.first).readAsBytes(), bytes);
    expect(schlange.angestossen, 1);
    final liste = await db.beobachteBelege().first;
    expect(liste.single.seiten, 2);
    expect(liste.single.status, BelegStatus.queued);
  });

  test('Gleiches Bild ein zweites Mal wird als Duplikat erkannt', () async {
    final p = await bild('a.jpg', [1, 2, 3]);
    final erste = await dienst.uebernimm([
      [p],
    ]);
    expect(erste.neueBelege.length, 1);
    // Gegenprobe: gleiche Bytes unter anderem Namen sind trotzdem ein Duplikat.
    final kopie = await bild('kopie.png', [1, 2, 3]);
    final zweite = await dienst.uebernimm([
      [kopie],
      [
        await bild('neu.jpg', [4, 5, 6]),
      ],
    ]);
    expect(zweite.duplikate, 1);
    expect(zweite.neueBelege.length, 1);
    expect(ablage.gespeichert.length, 2);
    // Auch innerhalb einer Auswahl zählt dasselbe Bild nur einmal.
    final dritte = await dienst.uebernimm([
      [
        await bild('x.jpg', [7]),
      ],
      [
        await bild('y.jpg', [7]),
      ],
    ]);
    expect(dritte.neueBelege.length, 1);
    expect(dritte.duplikate, 1);
  });

  test('Nur Duplikate: kein Beleg, kein Anstoß', () async {
    final p = await bild('a.jpg', [9]);
    await dienst.uebernimm([
      [p],
    ]);
    final vorher = schlange.angestossen;
    final b = await dienst.uebernimm([
      [p],
    ]);
    expect(b.neueBelege, isEmpty);
    expect(schlange.angestossen, vorher);
  });

  test('Verarbeitung: ein Fehler blockiert die übrigen Belege nicht', () async {
    final ids = <int>[];
    for (var i = 0; i < 3; i++) {
      ids.add(
        (await dienst.uebernimm([
          [
            await bild('$i.jpg', [i, 42]),
          ],
        ])).neueBelege.single,
      );
    }
    final kern = _Kern(scheitertBei: {'beleg-${ids[1]}'});
    final bericht = await Verarbeitung(
      db: db,
      erkenner: kern,
      jetzt: () => DateTime(2026, 12, 10),
    ).verarbeiteWartende();
    expect(bericht.verarbeitet, 2);
    expect(bericht.fehlgeschlagen, 1);
    expect(kern.aufrufe, ['beleg-${ids[0]}', 'beleg-${ids[1]}', 'beleg-${ids[2]}']);
    final status = {for (final b in await db.beobachteBelege().first) b.id: b.status};
    expect(status[ids[0]], BelegStatus.needsReview);
    expect(status[ids[1]], BelegStatus.failed);
    expect(status[ids[2]], BelegStatus.needsReview);
    expect(await db.wartendeBelege(), isEmpty);
    // Ein gescheiterter Beleg wird nicht endlos wiederholt.
    final nochmal = await Verarbeitung(db: db, erkenner: kern).verarbeiteWartende();
    expect(nochmal.verarbeitet + nochmal.fehlgeschlagen, 0);
  });

  test('Platzhalter-Lauf ist die Standard-Engine in M1', () {
    expect(Verarbeitung(db: db, erkenner: _Kern()).engine, platzhalterEngine);
  });
}
