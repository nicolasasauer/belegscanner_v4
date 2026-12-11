// Datenbank (Drift/SQLite) nach Konzept 9 und die Zugriffe der App.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/modelle.dart';
import '../kern/kern_ergebnis.dart';
import 'datenbank.steps.dart';
import 'tabellen.dart';

part 'datenbank.g.dart';

/// Eine neue Seite eines Belegs bei der Erfassung.
class NeueSeite {
  const NeueSeite({
    required this.originalUri,
    required this.arbeitsPfad,
    required this.sha256,
    this.breite,
    this.hoehe,
  });

  /// content-URI des unveränderten Originals im offenen Ordner.
  final String originalUri;

  /// Arbeitskopie im App-Ordner (Anzeige, Verarbeitung).
  final String arbeitsPfad;
  final String sha256;
  final int? breite;
  final int? hoehe;
}

@DriftDatabase(
  tables: [
    Stores,
    Categories,
    Receipts,
    ReceiptFiles,
    Extractions,
    Items,
    TaxLines,
    StoreProfiles,
    ItemDictionary,
    Corrections,
    Histories,
  ],
  include: {'schutz.drift'},
)
class BelegDatenbank extends _$BelegDatenbank {
  BelegDatenbank(super.e);

  /// Datenbank der App; im Hintergrund-Isolate der Warteschlange teilen
  /// sich beide Seiten dieselbe Verbindung.
  factory BelegDatenbank.oeffnen() =>
      BelegDatenbank(driftDatabase(name: 'belege', native: const DriftNativeOptions(shareAcrossIsolates: true)));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Je Version ein Schritt (Schemata aus drift_schemas/, erzeugt mit
    // dart run drift_dev make-migrations; Test in test/drift/).
    onUpgrade: stepByStep(
      // v2 (M3): Verlauf der Korrekturen.
      from1To2: (m, schema) async => m.createTable(schema.history),
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  DateTime Function() jetzt = DateTime.now;

  // ---------------------------------------------------------------- Liste

  Expression<bool> _sichtbar($ReceiptsTable r) => r.deletedAt.isNull();

  /// Alle Belege, neueste zuerst, mit Seitenzahl.
  Stream<List<BelegUebersicht>> beobachteBelege() {
    final seiten = receiptFiles.id.count();
    final q =
        select(receipts).join([
            leftOuterJoin(
              receiptFiles,
              receiptFiles.receiptId.equalsExp(receipts.id) & receiptFiles.kind.equalsValue(DateiArt.original),
            ),
          ])
          ..where(_sichtbar(receipts))
          ..groupBy([receipts.id])
          ..orderBy([OrderingTerm.desc(receipts.createdAt), OrderingTerm.desc(receipts.id)])
          ..addColumns([seiten]);
    return q.watch().map((zeilen) => [for (final z in zeilen) _uebersicht(z.readTable(receipts), z.read(seiten) ?? 0)]);
  }

  BelegUebersicht _uebersicht(ReceiptZeile r, int seiten) => BelegUebersicht(
    id: r.id,
    status: r.status,
    markt: r.storeRaw,
    datum: r.purchasedAt,
    summeCents: r.totalCents,
    seiten: seiten < 1 ? 1 : seiten,
  );

  // ---------------------------------------------------------------- Detail

  Stream<BelegDetail?> beobachteDetail(int id) {
    final r = (select(receipts)..where((r) => r.id.equals(id))).watchSingleOrNull();
    return r.asyncMap((beleg) async {
      if (beleg == null) return null;
      final bilder =
          await (select(receiptFiles)
                ..where((f) => f.receiptId.equals(id) & f.kind.equalsValue(DateiArt.work))
                ..orderBy([(f) => OrderingTerm.asc(f.pageNo)]))
              .get();
      final eid = beleg.activeExtractionId;
      var positionen = <Position>[];
      var pruefungen = <Pruefung>[];
      if (eid != null) {
        final zeilen =
            await (select(items)
                  ..where((i) => i.extractionId.equals(eid))
                  ..orderBy([(i) => OrderingTerm.asc(i.position)]))
                .get();
        positionen = [for (final z in zeilen) _position(z)];
        final stand = await _letzterStand(id);
        if (stand != null) {
          pruefungen = KernErgebnis.ausJson(stand.resultJson).pruefungen;
        } else {
          final lauf = await (select(extractions)..where((e) => e.id.equals(eid))).getSingle();
          final cj = lauf.checksJson;
          if (cj != null) {
            pruefungen = [for (final p in jsonDecode(cj) as List) Pruefung.ausJson(p as Map<String, dynamic>)];
          }
        }
      }
      return BelegDetail(
        uebersicht: _uebersicht(beleg, bilder.length),
        bilder: [for (final b in bilder) b.uri],
        positionen: positionen,
        pruefungen: pruefungen,
      );
    });
  }

  Position _position(ItemZeile z) => Position(
    id: z.id,
    typ: z.type,
    name: z.name,
    betragCents: z.amountCents,
    quellZeilen: [for (final s in jsonDecode(z.sourceLineIds) as List) s as String],
    menge: z.qty,
    einzelpreisCents: z.unitPriceCents,
    steuerKennzeichen: z.taxCode,
    konfidenz: Konfidenz.ausDb(z.confidence),
  );

  // ---------------------------------------------------------------- Erfassung

  /// Gibt es dieses Original (SHA-256) schon?
  Future<bool> originalBekannt(String sha256) async {
    final q = select(receiptFiles)
      ..where((f) => f.sha256.equals(sha256) & f.kind.equalsValue(DateiArt.original))
      ..limit(1);
    return (await q.getSingleOrNull()) != null;
  }

  /// Legt einen Beleg mit seinen Seiten an (Status `queued`).
  Future<int> legeBelegAn(List<NeueSeite> seiten, {BelegQuelle quelle = BelegQuelle.photo}) {
    if (seiten.isEmpty) throw ArgumentError('Beleg ohne Seiten');
    return transaction(() async {
      final t = jetzt();
      final id = await into(receipts).insert(
        ReceiptsCompanion.insert(
          createdAt: t,
          updatedAt: t,
          source: Value(quelle),
          status: const Value(BelegStatus.queued),
        ),
      );
      for (var i = 0; i < seiten.length; i++) {
        final s = seiten[i];
        for (final (art, uri) in [(DateiArt.original, s.originalUri), (DateiArt.work, s.arbeitsPfad)]) {
          await into(receiptFiles).insert(
            ReceiptFilesCompanion.insert(
              receiptId: id,
              uri: uri,
              sha256: s.sha256,
              kind: art,
              pageNo: Value(i + 1),
              w: Value(s.breite),
              h: Value(s.hoehe),
            ),
          );
        }
      }
      return id;
    });
  }

  // ---------------------------------------------------------------- Warteschlange

  /// Belege mit Status `queued`, älteste zuerst.
  Future<List<int>> wartendeBelege() async {
    final q = select(receipts)
      ..where((r) => r.status.equalsValue(BelegStatus.queued) & _sichtbar(r))
      ..orderBy([(r) => OrderingTerm.asc(r.createdAt), (r) => OrderingTerm.asc(r.id)]);
    return [for (final r in await q.get()) r.id];
  }

  Future<void> setzeStatus(int id, BelegStatus status, {String? fehler}) async {
    await (update(receipts)..where((r) => r.id.equals(id))).write(
      ReceiptsCompanion(status: Value(status), updatedAt: Value(jetzt()), lastError: Value(fehler)),
    );
  }

  /// Nach einem Absturz hängen gebliebene Belege wieder einreihen.
  Future<int> setzeHaengendeZurueck() => (update(receipts)..where((r) => r.status.equalsValue(BelegStatus.processing)))
      .write(ReceiptsCompanion(status: const Value(BelegStatus.queued), updatedAt: Value(jetzt())));

  /// Seiten eines Belegs für die OCR (Arbeitsbilder).
  Future<List<OcrSeite>> ocrSeiten(int id) async {
    final q = select(receiptFiles)
      ..where((f) => f.receiptId.equals(id) & f.kind.equalsValue(DateiArt.work))
      ..orderBy([(f) => OrderingTerm.asc(f.pageNo)]);
    return [for (final f in await q.get()) OcrSeite(breite: f.w ?? 1, hoehe: f.h ?? 1, bild: f.uri)];
  }

  /// Speichert einen Erkennungslauf als neue `extraction`, seine Positionen
  /// und die MwSt-Tabelle, und macht ihn zum aktiven Lauf des Belegs.
  /// Frühere Läufe bleiben unverändert.
  Future<int> speichereLauf(int belegId, KernErgebnis e, {String? ocrJson}) {
    return transaction(() async {
      final t = jetzt();
      final eid = await into(extractions).insert(
        ExtractionsCompanion.insert(
          receiptId: belegId,
          engine: e.engine,
          engineVersion: e.engineVersion,
          createdAt: t,
          ocrJson: Value(ocrJson),
          linesJson: Value(e.zeilenJson),
          columnsJson: Value(e.spaltenJson),
          fieldConfidenceJson: Value(e.feldKonfidenzJson),
          checksJson: Value(e.pruefungenJson),
          resultJson: Value(e.json),
          costMicroEur: Value(e.kostenMikroEur),
        ),
      );
      await _schreibePositionen(belegId, eid, e.positionen);
      // Überlappung mehrseitiger Bons an den Seiten vermerken (3.1).
      for (final (i, n) in e.ueberlappung.indexed) {
        await (update(receiptFiles)..where((f) => f.receiptId.equals(belegId) & f.pageNo.equals(i + 2))).write(
          ReceiptFilesCompanion(overlapPrevLines: Value(n)),
        );
      }
      await (delete(taxLines)..where((x) => x.receiptId.equals(belegId))).go();
      for (final s in e.steuer) {
        await into(taxLines).insert(
          TaxLinesCompanion.insert(
            receiptId: belegId,
            code: Value(s.code),
            ratePermille: s.satzPromille,
            netCents: Value(s.nettoCents),
            taxCents: Value(s.steuerCents),
            grossCents: s.bruttoCents,
          ),
        );
      }
      await (update(receipts)..where((r) => r.id.equals(belegId))).write(
        ReceiptsCompanion(
          status: Value(e.belegStatus),
          updatedAt: Value(t),
          activeExtractionId: Value(eid),
          storeRaw: Value(e.markt),
          purchasedAt: Value(e.kaufzeitpunkt),
          totalCents: Value(e.summeCents),
          currency: Value(e.waehrung ?? 'EUR'),
          checksSummary: Value(e.pruefungenKurz),
          lastError: const Value(null),
        ),
      );
      return eid;
    });
  }

  Future<void> _schreibePositionen(
    int belegId,
    int eid,
    List<KernPosition> positionen, {
    bool bearbeitet = false,
  }) async {
    for (var i = 0; i < positionen.length; i++) {
      final p = positionen[i];
      if (p.quellZeilen.isEmpty) {
        throw StateError('Position $i ohne Quellzeilen: Identität fehlt');
      }
      await into(items).insert(
        ItemsCompanion.insert(
          receiptId: belegId,
          extractionId: eid,
          position: i,
          type: p.typ,
          sourceLineIds: jsonEncode(p.quellZeilen),
          nameRaw: p.name,
          name: p.name,
          qty: Value(p.menge),
          unit: Value(p.einheit),
          unitPriceCents: Value(p.einzelpreisCents),
          amountCents: p.betragCents,
          taxCode: Value(p.steuerKennzeichen),
          confidence: Value(p.konfidenz?.dbWert),
          userEdited: Value(bearbeitet),
        ),
      );
    }
  }

  // ---------------------------------------------------------------- Korrektur (M3)

  Future<HistoryZeile?> _letzterStand(int belegId) =>
      (select(histories)
            ..where((h) => h.receiptId.equals(belegId))
            ..orderBy([(h) => OrderingTerm.desc(h.id)])
            ..limit(1))
          .getSingleOrNull();

  Future<ExtractionZeile?> _aktiverLauf(int belegId) async {
    final b = await (select(receipts)..where((r) => r.id.equals(belegId))).getSingleOrNull();
    final eid = b?.activeExtractionId;
    if (eid == null) return null;
    return (select(extractions)..where((e) => e.id.equals(eid))).getSingleOrNull();
  }

  /// Ergebnis der Erkennung (unverändert, aus `extraction`).
  Future<String?> erkanntesErgebnis(int belegId) async => (await _aktiverLauf(belegId))?.resultJson;

  /// OCR des aktiven Laufs (für Bildmarkierung und Teilen).
  Future<String?> ocrDesLaufs(int belegId) async => (await _aktiverLauf(belegId))?.ocrJson;

  /// Aktueller Stand: neuester Eintrag im Verlauf, sonst das Ergebnis der
  /// Erkennung.
  Future<String?> aktuellesErgebnis(int belegId) async =>
      (await _letzterStand(belegId))?.resultJson ?? await erkanntesErgebnis(belegId);

  /// Speichert einen korrigierten Stand: neuer Eintrag im Verlauf, Positionen
  /// des aktiven Laufs ersetzt (als bearbeitet markiert), Beleg aktualisiert.
  /// Der Erkennungslauf selbst bleibt unverändert.
  Future<void> speichereStand(int belegId, KernErgebnis e, {bool bestaetigt = false}) {
    return transaction(() async {
      final lauf = await _aktiverLauf(belegId);
      if (lauf == null) throw StateError('Beleg $belegId hat keinen Erkennungslauf');
      final t = jetzt();
      await into(histories).insert(
        HistoriesCompanion.insert(receiptId: belegId, createdAt: t, resultJson: e.json, verified: Value(bestaetigt)),
      );
      await (delete(items)..where((i) => i.receiptId.equals(belegId) & i.extractionId.equals(lauf.id))).go();
      await _schreibePositionen(belegId, lauf.id, e.positionen, bearbeitet: true);
      await (update(receipts)..where((r) => r.id.equals(belegId))).write(
        ReceiptsCompanion(
          status: Value(bestaetigt ? BelegStatus.okVerified : e.belegStatus),
          updatedAt: Value(t),
          verifiedAt: Value(bestaetigt ? t : null),
          storeRaw: Value(e.markt),
          totalCents: Value(e.summeCents),
          checksSummary: Value(e.pruefungenKurz),
        ),
      );
    });
  }

  /// Protokolliert eine Korrektur (Lernen, Golden-Kandidat).
  Future<void> protokolliere(
    int belegId,
    String art, {
    String? vorher,
    String? nachher,
    List<String> zeilen = const [],
  }) => into(corrections).insert(
    CorrectionsCompanion.insert(
      receiptId: belegId,
      kind: art,
      beforeJson: Value(vorher),
      afterJson: Value(nachher),
      lineIds: Value(jsonEncode(zeilen)),
      createdAt: jetzt(),
    ),
  );

  /// Nächster Beleg in „Braucht Blick“ nach [nach] (älteste zuerst, dann von vorn).
  Future<int?> naechsterBrauchtBlick({int? nach}) async {
    final q = select(receipts)
      ..where((r) => r.status.isIn([BelegStatus.needsReview.dbWert, BelegStatus.failed.dbWert]) & _sichtbar(r))
      ..orderBy([(r) => OrderingTerm.asc(r.id)]);
    final ids = [for (final r in await q.get()) r.id];
    final danach = ids.where((i) => nach == null || i > nach);
    if (danach.isNotEmpty) return danach.first;
    final andere = ids.where((i) => i != nach);
    return andere.isEmpty ? null : andere.first;
  }

  // ---------------------------------------------------------------- Wissen (3.9)

  /// Gelerntes Wissen als JSON (Format `receipt_core::lernen::Wissen`).
  Future<String> ladeWissen() async {
    final woerter = await select(itemDictionary).get();
    final vorlagen = await select(storeProfiles).get();
    return jsonEncode({
      'woerterbuch': [
        for (final w in woerter) {'kette': w.chain ?? '', 'roh': w.rawNorm, 'name': w.cleanName, 'treffer': w.hits},
      ],
      'vorlagen': [
        for (final v in vorlagen)
          {
            'kette': v.chain ?? '',
            'bestaetigt': v.learnedFromCount,
            'kein_artikel': v.nonItemPatterns == null ? const [] : jsonDecode(v.nonItemPatterns!),
            'menge_oben': int.tryParse(v.qtyLayout ?? '') ?? 0,
          },
      ],
    });
  }

  /// Speichert das gesamte Wissen (ersetzt den alten Stand).
  Future<void> speichereWissen(String json) {
    final w = jsonDecode(json) as Map<String, dynamic>;
    return transaction(() async {
      await delete(itemDictionary).go();
      await delete(storeProfiles).go();
      for (final e in (w['woerterbuch'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        await into(itemDictionary).insert(
          ItemDictionaryCompanion.insert(
            chain: Value(e['kette'] as String),
            rawNorm: e['roh'] as String,
            cleanName: e['name'] as String,
            hits: Value((e['treffer'] as num).toInt()),
          ),
        );
      }
      for (final v in (w['vorlagen'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        await into(storeProfiles).insert(
          StoreProfilesCompanion.insert(
            chain: Value(v['kette'] as String),
            learnedFromCount: Value((v['bestaetigt'] as num).toInt()),
            nonItemPatterns: Value(jsonEncode(v['kein_artikel'] ?? const [])),
            qtyLayout: Value('${(v['menge_oben'] as num?)?.toInt() ?? 0}'),
          ),
        );
      }
    });
  }
}
