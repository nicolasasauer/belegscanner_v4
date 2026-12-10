// Fachlogik ohne Oberfläche: Ansicht „gleiche zusammenfassen“, Ergebnis des
// Kerns lesen, Statusregel, Filter.

import 'package:belegscanner/domain/modelle.dart';
import 'package:belegscanner/domain/positionen.dart';
import 'package:belegscanner/kern/kern_ergebnis.dart';
import 'package:belegscanner/screens/beispieldaten.dart';
import 'package:belegscanner/screens/liste_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import 'datenbank_test.dart' show ergebnisJson;

Position _p(int id, String name, int cents, String zeile) =>
    Position(id: id, typ: PositionsTyp.article, name: name, betragCents: cents, quellZeilen: [zeile]);

void main() {
  group('zusammenfassen', () {
    test('gleiche Artikel werden eine Zeile, jede Quellzeile bleibt erhalten', () {
      final g = gruppiere([_p(1, 'Milch', 119, 'L1'), _p(2, 'Brot', 249, 'L2'), _p(3, 'Milch', 119, 'L3')]);
      expect(g.length, 2);
      expect(g.first.anzahl, 2);
      expect(g.first.quellZeilen, ['L1', 'L3']);
      expect(g.first.summeCents, 238);
      expect(g.map((x) => x.erste.name), ['Milch', 'Brot']);
    });

    test('Gegenprobe: anderer Preis oder Typ wird nicht zusammengefasst', () {
      final rabatt = Position(
        id: 4,
        typ: PositionsTyp.discount,
        name: 'Milch',
        betragCents: 119,
        quellZeilen: const ['L4'],
      );
      final g = gruppiere([_p(1, 'Milch', 119, 'L1'), _p(2, 'Milch', 129, 'L2'), rabatt]);
      expect(g.length, 3);
    });

    test('Ansicht „wie auf dem Bon“ fasst nichts zusammen', () {
      final g = gruppiere([_p(1, 'Milch', 119, 'L1'), _p(2, 'Milch', 119, 'L2')], zusammenfassen: false);
      expect(g.length, 2);
    });

    test('Summe bleibt beim Zusammenfassen gleich', () {
      final g = gruppiere(beispielPositionen);
      expect(g.fold<int>(0, (s, x) => s + x.summeCents), summeDerPositionen(beispielPositionen));
    });
  });

  group('Ergebnis des Kerns', () {
    test('ok mit bestandener Summenprüfung ist fertig', () {
      final e = KernErgebnis.ausJson(ergebnisJson());
      expect(e.belegStatus, BelegStatus.okAuto);
      expect(e.positionen.length, 2);
      expect(e.positionen.first.quellZeilen, ['L1']);
      expect(e.kaufzeitpunkt, DateTime(2026, 12, 9, 14, 12));
    });

    test('Gegenprobe: gescheiterte Prüfung ist nie fertig, auch wenn die Engine ok meldet', () {
      final e = KernErgebnis.ausJson(
        ergebnisJson(
          pruefungen: [
            {'name': 'sum', 'outcome': 'passed'},
            {'name': 'line_math', 'outcome': 'failed'},
          ],
        ),
      );
      expect(e.status, KernStatus.ok);
      expect(e.belegStatus, BelegStatus.needsReview);
    });

    test('ohne bestandene Summenprüfung braucht der Beleg einen Blick', () {
      final e = KernErgebnis.ausJson(
        ergebnisJson(
          pruefungen: [
            {'name': 'sum', 'outcome': 'skipped'},
          ],
        ),
      );
      expect(e.belegStatus, BelegStatus.needsReview);
    });

    test('failed bleibt failed', () {
      expect(KernErgebnis.ausJson(ergebnisJson(status: 'failed')).belegStatus, BelegStatus.failed);
    });

    test('Platzhalter-OCR entspricht dem OCR-Format', () {
      final ocr = platzhalterOcr('b1', const [OcrSeite(breite: 10, hoehe: 20)]);
      expect(ocr, contains('"schema_version":1'));
      expect(ocr, contains('"width":10'));
      expect(ocr, isNot(contains('"image"')));
    });
  });

  test('Filter „Braucht Blick“ und „Diesen Monat“', () {
    final bb = filtere(beispielBelege, ListenFilter.brauchtBlick, beispielHeute);
    expect(bb.map((b) => b.status), everyElement(anyOf(BelegStatus.needsReview, BelegStatus.failed)));
    expect(bb.length, 2);
    final monat = filtere(beispielBelege, ListenFilter.diesenMonat, beispielHeute);
    expect(monat.every((b) => b.datum!.month == 12 && b.datum!.year == 2026), isTrue);
    expect(filtere(beispielBelege, ListenFilter.alle, beispielHeute).length, beispielBelege.length);
  });
}
