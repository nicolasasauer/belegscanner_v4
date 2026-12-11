// Korrektur eines Belegs (Konzept 4): jede Änderung am Ergebnis wird sofort
// mit denselben Prüfregeln neu gerechnet (Rust-Kern), automatisch
// gespeichert und als Korrektur protokolliert. Rückgängig und Wiederholen
// gelten für die ganze Sitzung.
//
// Die Identität einer Position bleibt immer ihre Quellzeile(n): Teilen
// trennt nach Bonzeilen, Zusammenführen vereint die Quellzeilen, „fehlt“
// legt eine Position aus einer Bonzeile ohne Position an.

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../domain/modelle.dart';
import '../kern/erkenner.dart';
import '../kern/kern_ergebnis.dart';

/// Speichert einen Stand (Datenbank) und protokolliert die Korrektur.
abstract interface class KorrekturSpeicher {
  Future<void> speichere(KernErgebnis stand, {required bool bestaetigt});
  Future<void> protokolliere(String art, {String? vorher, String? nachher, List<String> zeilen});
}

/// Eine Bonzeile aus der Erkennung (für Teilen und „fehlt“).
class BonZeile {
  const BonZeile({required this.lineIds, required this.text, this.betragCents, this.zone});
  final List<String> lineIds;
  final String text;
  final int? betragCents;
  final String? zone;

  static final _betragAmEnde = RegExp(r'\s*-?\s?\d{1,5}[.,]\d{2}\s?-?\s?([A-D]|[1-3]|\*)?\s*$');

  /// Text ohne Betrag am Ende (Name der Position).
  String get name {
    final m = _betragAmEnde.firstMatch(text);
    return (m == null ? text : text.substring(0, m.start)).trim();
  }

  /// Steuerkennzeichen hinter dem Betrag („1,19 B“ → „B“).
  String? get steuerKennzeichen => _betragAmEnde.firstMatch(text)?.group(1);
}

/// Bonzeilen aus `debug.zeilen` eines Ergebnisses der Pipeline.
List<BonZeile> bonZeilen(Map<String, dynamic> ergebnis) => [
  for (final z in ((ergebnis['debug'] as Map<String, dynamic>?)?['zeilen'] as List? ?? const []))
    BonZeile(
      lineIds: [for (final id in (z as Map)['line_ids'] as List) id as String],
      text: z['text'] as String,
      betragCents: (z['betrag'] as num?)?.toInt(),
      zone: z['zone'] as String?,
    ),
];

class Bearbeitung extends ChangeNotifier {
  Bearbeitung({required String ergebnisJson, required this.erkenner, required this.speicher, this.heute})
    : _stand = jsonDecode(ergebnisJson) as Map<String, dynamic>;

  final Erkenner erkenner;
  final KorrekturSpeicher speicher;
  final String? heute;

  Map<String, dynamic> _stand;
  final _zurueck = <String>[];
  final _vor = <String>[];
  bool _arbeitet = false;

  KernErgebnis get ergebnis => KernErgebnis.ausJson(jsonEncode(_stand));
  bool get kannZurueck => _zurueck.isNotEmpty && !_arbeitet;
  bool get kannVor => _vor.isNotEmpty && !_arbeitet;

  List<Map<String, dynamic>> get _positionen => (_stand['items'] as List).cast<Map<String, dynamic>>();

  /// Bonzeilen der Positionszone mit Betrag, die zu keiner Position gehören
  /// („Betrag ohne Position“).
  List<BonZeile> get offeneZeilen {
    final belegt = {for (final p in _positionen) ...(p['source_line_ids'] as List).cast<String>()};
    return [
      for (final z in bonZeilen(_stand))
        if (z.zone == 'positionen' && z.betragCents != null && !z.lineIds.any(belegt.contains)) z,
    ];
  }

  /// Positionen für die Anzeige (Index = Position im Ergebnis).
  List<Position> get positionen => [
    for (final (i, p) in ergebnis.positionen.indexed)
      Position(
        id: i,
        typ: p.typ,
        name: p.name,
        betragCents: p.betragCents,
        quellZeilen: p.quellZeilen,
        menge: p.menge,
        einzelpreisCents: p.einzelpreisCents,
        steuerKennzeichen: p.steuerKennzeichen,
        konfidenz: p.konfidenz,
      ),
  ];

  Future<void> _aendern(
    String art,
    List<String> zeilen,
    void Function(List<Map<String, dynamic>> pos) aenderung,
  ) async {
    if (_arbeitet) return;
    _arbeitet = true;
    final vorher = jsonEncode(_stand);
    try {
      final neu = jsonDecode(vorher) as Map<String, dynamic>;
      aenderung((neu['items'] as List).cast<Map<String, dynamic>>());
      final geprueft = await erkenner.pruefe(jsonEncode(neu), heute: heute);
      _zurueck.add(vorher);
      _vor.clear();
      _stand = jsonDecode(geprueft) as Map<String, dynamic>;
      await speicher.speichere(ergebnis, bestaetigt: false);
      await speicher.protokolliere(art, vorher: vorher, nachher: geprueft, zeilen: zeilen);
    } finally {
      _arbeitet = false;
      notifyListeners();
    }
  }

  List<String> _zeilen(Map<String, dynamic> p) => (p['source_line_ids'] as List).cast<String>();

  /// Felder einer Position ändern. Menge × Einzelpreis ergibt den Betrag,
  /// wenn der Betrag nicht selbst angegeben ist. Eine bearbeitete Position
  /// gilt als vom Nutzer bestätigt („sicher“).
  Future<void> aendere(
    int index, {
    String? name,
    double? menge,
    int? einzelpreisCents,
    int? betragCents,
    PositionsTyp? typ,
  }) => _aendern('aendern', _zeilen(_positionen[index]), (pos) {
    final p = pos[index];
    if (name != null) p['name'] = name.trim();
    if (typ != null) p['type'] = typ.dbWert;
    if (menge != null) p['qty'] = menge;
    if (einzelpreisCents != null) p['unit_price_cents'] = einzelpreisCents;
    if (betragCents != null) {
      p['amount_cents'] = betragCents;
    } else if (menge != null || einzelpreisCents != null) {
      final q = (p['qty'] as num?)?.toDouble();
      final e = (p['unit_price_cents'] as num?)?.toInt();
      if (q != null && e != null) {
        final b = (q * e).round();
        final alt = (p['amount_cents'] as num).toInt();
        p['amount_cents'] = alt < 0 ? -b : b;
      }
    }
    p['confidence'] = Konfidenz.sicher.dbWert;
  });

  /// Vorzeichen wechseln (Rabatt, Pfand, Leergut).
  Future<void> vorzeichen(int index) => _aendern('vorzeichen', _zeilen(_positionen[index]), (pos) {
    pos[index]['amount_cents'] = -(pos[index]['amount_cents'] as num).toInt();
    pos[index]['confidence'] = Konfidenz.sicher.dbWert;
  });

  /// „Kein Artikel“: Position entfernen (die Bonzeile bleibt im Bild).
  Future<void> keinArtikel(int index) =>
      _aendern('kein_artikel', _zeilen(_positionen[index]), (pos) => pos.removeAt(index));

  /// Mehrere Positionen zu einer zusammenführen (z. B. Name und Mengenzeile).
  /// Die Quellzeilen werden vereint, die Beträge addiert.
  Future<void> zusammenfuehren(List<int> indizes) {
    final sortiert = [...indizes.toSet()]..sort();
    if (sortiert.length < 2) return Future.value();
    final zeilen = [for (final i in sortiert) ..._zeilen(_positionen[i])];
    return _aendern('zusammenfuehren', zeilen, (pos) {
      final erste = pos[sortiert.first];
      erste['amount_cents'] = sortiert.fold<int>(0, (s, i) => s + (pos[i]['amount_cents'] as num).toInt());
      erste['source_line_ids'] = zeilen;
      erste['confidence'] = Konfidenz.sicher.dbWert;
      erste.remove('qty');
      erste.remove('unit_price_cents');
      erste.remove('unit');
      for (final i in sortiert.skip(1).toList().reversed) {
        pos.removeAt(i);
      }
    });
  }

  /// Teilbar, wenn die Position über mindestens zwei Bonzeilen mit Betrag geht.
  bool teilbar(int index) => _teile(index).length >= 2;

  List<BonZeile> _teile(int index) {
    final ids = _zeilen(_positionen[index]).toSet();
    final zeilen = [
      for (final z in bonZeilen(_stand))
        if (z.lineIds.any(ids.contains)) z,
    ];
    return [
      for (final z in zeilen)
        if (z.betragCents != null) z,
    ];
  }

  /// Teilt eine Position in je eine Position pro Bonzeile mit Betrag. Zeilen
  /// ohne Betrag bleiben bei der ersten.
  Future<void> teilen(int index) {
    final teile = _teile(index);
    if (teile.length < 2) return Future.value();
    final alle = _zeilen(_positionen[index]);
    return _aendern('teilen', alle, (pos) {
      final alt = pos[index];
      final andere = {for (final t in teile.skip(1)) ...t.lineIds};
      final neu = <Map<String, dynamic>>[
        {
          ...alt,
          'name': teile.first.name.isEmpty ? alt['name'] : teile.first.name,
          'amount_cents': teile.first.betragCents,
          'source_line_ids': [
            for (final id in alle)
              if (!andere.contains(id)) id,
          ],
          'confidence': Konfidenz.sicher.dbWert,
        }..removeWhere((k, _) => k == 'qty' || k == 'unit_price_cents' || k == 'unit'),
        for (final t in teile.skip(1))
          {
            'type': alt['type'],
            'name': t.name,
            'amount_cents': t.betragCents,
            'tax_code': ?(t.steuerKennzeichen ?? alt['tax_code']),
            'source_line_ids': t.lineIds,
            'confidence': Konfidenz.sicher.dbWert,
          },
      ];
      pos
        ..removeAt(index)
        ..insertAll(index, neu);
    });
  }

  /// „Fehlt“: Position aus einer Bonzeile ohne Position anlegen, an der
  /// Stelle, die der Reihenfolge auf dem Bon entspricht.
  Future<void> ausZeile(BonZeile z) => _aendern('fehlt', z.lineIds, (pos) {
    final reihenfolge = [for (final b in bonZeilen(_stand)) b.lineIds.first];
    final rang = reihenfolge.indexOf(z.lineIds.first);
    var ziel = pos.length;
    for (var i = 0; i < pos.length; i++) {
      final ids = (pos[i]['source_line_ids'] as List).cast<String>();
      final r = ids.map(reihenfolge.indexOf).where((x) => x >= 0).fold<int>(1 << 30, (a, b) => a < b ? a : b);
      if (r > rang) {
        ziel = i;
        break;
      }
    }
    pos.insert(ziel, {
      'type': (z.betragCents ?? 0) < 0 ? PositionsTyp.discount.dbWert : PositionsTyp.article.dbWert,
      'name': z.name,
      'amount_cents': z.betragCents,
      'tax_code': ?z.steuerKennzeichen,
      'source_line_ids': z.lineIds,
      'confidence': Konfidenz.sicher.dbWert,
    });
  });

  Future<void> zurueck() async {
    if (!kannZurueck) return;
    _vor.add(jsonEncode(_stand));
    _stand = jsonDecode(_zurueck.removeLast()) as Map<String, dynamic>;
    await speicher.speichere(ergebnis, bestaetigt: false);
    await speicher.protokolliere('rueckgaengig');
    notifyListeners();
  }

  Future<void> vor() async {
    if (!kannVor) return;
    _zurueck.add(jsonEncode(_stand));
    _stand = jsonDecode(_vor.removeLast()) as Map<String, dynamic>;
    await speicher.speichere(ergebnis, bestaetigt: false);
    await speicher.protokolliere('wiederholen');
    notifyListeners();
  }

  /// „Fertig“: als geprüft speichern.
  Future<void> fertig() async {
    await speicher.speichere(ergebnis, bestaetigt: true);
    await speicher.protokolliere('fertig');
    notifyListeners();
  }
}
