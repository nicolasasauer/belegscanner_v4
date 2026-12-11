// Datenbank (Drift/SQLite) nach Konzept 9 und die Zugriffe der App.

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../domain/auswertung.dart';
import '../domain/modelle.dart';
import '../kategorien/kategorien.dart';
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
    Rules,
  ],
  include: {'schutz.drift', 'suche.drift'},
)
class BelegDatenbank extends _$BelegDatenbank {
  BelegDatenbank(super.e);

  /// Datenbank der App; im Hintergrund-Isolate der Warteschlange teilen
  /// sich beide Seiten dieselbe Verbindung.
  factory BelegDatenbank.oeffnen() =>
      BelegDatenbank(driftDatabase(name: 'belege', native: const DriftNativeOptions(shareAcrossIsolates: true)));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Je Version ein Schritt (Schemata aus drift_schemas/, erzeugt mit
    // dart run drift_dev make-migrations; Test in test/drift/).
    onUpgrade: stepByStep(
      // v2 (M3): Verlauf der Korrekturen.
      from1To2: (m, schema) async => m.createTable(schema.history),
      // v3 (M4): Kategorien mit Schlüssel, Regeln, Volltextsuche.
      from2To3: (m, schema) async {
        await m.addColumn(schema.category, schema.category.standardKey);
        await m.createIndex(schema.categoryStandardKey);
        await m.createTable(schema.rule);
        await m.create(schema.receiptFts);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Mitgelieferte Kategorien anlegen; nach dem Umstieg auf v3 auch
      // vorhandene Positionen einordnen und den Suchindex aufbauen.
      // (versionNow < 3 nur in Migrationstests auf ältere Stände.)
      if (details.versionNow >= 3 && (details.wasCreated || (details.versionBefore ?? 3) < 3)) {
        await richteKategorienEin();
        await kategorisiereAlle();
        await baueSucheNeu();
      }
    },
  );

  DateTime Function() jetzt = DateTime.now;

  // ---------------------------------------------------------------- Liste

  Expression<bool> _sichtbar($ReceiptsTable r) => r.deletedAt.isNull();

  /// Alle Belege, neueste zuerst, mit Seitenzahl. Mit [suche] nur die
  /// Treffer der Volltextsuche (Markt, Positionen, Kommentar).
  Stream<List<BelegUebersicht>> beobachteBelege({String suche = ''}) {
    final ausdruck = suchAusdruck(suche);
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
    return q.watch().asyncMap((zeilen) async {
      final treffer = ausdruck == null ? null : await _suchTreffer(ausdruck);
      return [
        for (final z in zeilen)
          if (treffer == null || treffer.contains(z.readTable(receipts).id))
            _uebersicht(z.readTable(receipts), z.read(seiten) ?? 0),
      ];
    });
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
      await _aktualisiereSuche(belegId);
      return eid;
    });
  }

  Future<void> _schreibePositionen(
    int belegId,
    int eid,
    List<KernPosition> positionen, {
    bool bearbeitet = false,
  }) async {
    final kategorien = (await kategorisierer()).fuerBeleg([for (final p in positionen) (p.typ, p.name)]);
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
          categoryId: Value(kategorien[i]?.$1),
          categorySource: Value(kategorien[i]?.$2.dbWert),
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
      await _aktualisiereSuche(belegId);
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

  // ---------------------------------------------------------------- Suche (M4)

  /// Ausdruck für FTS5 aus einer Eingabe: jedes Wort als Präfix, alle müssen
  /// vorkommen. `null` bei leerer Eingabe.
  static String? suchAusdruck(String eingabe) {
    final worte = [
      for (final w in eingabe.split(RegExp(r'\s+')))
        if (w.replaceAll('"', '').isNotEmpty) '"${w.replaceAll('"', '')}"*',
    ];
    return worte.isEmpty ? null : worte.join(' ');
  }

  Future<Set<int>> _suchTreffer(String ausdruck) async {
    final zeilen = await customSelect(
      'SELECT rowid AS id FROM receipt_fts WHERE receipt_fts MATCH ?',
      variables: [Variable.withString(ausdruck)],
      readsFrom: {receiptFts},
    ).get();
    return {for (final z in zeilen) z.read<int>('id')};
  }

  /// Schreibt den Suchindex eines Belegs neu (Markt, Positionen des aktiven
  /// Laufs, Kommentar).
  Future<void> _aktualisiereSuche(int belegId) async {
    await customStatement('DELETE FROM receipt_fts WHERE rowid = ?', [belegId]);
    final b = await (select(receipts)..where((r) => r.id.equals(belegId))).getSingleOrNull();
    if (b == null) return;
    final eid = b.activeExtractionId;
    final namen = eid == null
        ? const <String>[]
        : [
            for (final i
                in await (select(items)
                      ..where((i) => i.extractionId.equals(eid))
                      ..orderBy([(i) => OrderingTerm.asc(i.position)]))
                    .get())
              i.name,
          ];
    await customStatement('INSERT INTO receipt_fts (rowid, markt, positionen, kommentar) VALUES (?, ?, ?, ?)', [
      belegId,
      b.storeRaw ?? '',
      namen.join('\n'),
      b.comment ?? '',
    ]);
  }

  /// Baut den Suchindex aller Belege neu auf.
  Future<void> baueSucheNeu() => transaction(() async {
    await customStatement('DELETE FROM receipt_fts');
    for (final r in await select(receipts).get()) {
      await _aktualisiereSuche(r.id);
    }
  });

  // ---------------------------------------------------------------- Kategorien (M4)

  /// Legt die mitgelieferten Kategorien an, soweit sie fehlen.
  Future<void> richteKategorienEin() => transaction(() async {
    final vorhanden = {
      for (final k in await (select(categories)..where((c) => c.standardKey.isNotNull())).get()) k.standardKey!: k.id,
    };
    for (final s in standardKategorien) {
      if (vorhanden.containsKey(s.schluessel)) continue;
      vorhanden[s.schluessel] = await into(categories).insert(
        CategoriesCompanion.insert(
          name: s.schluessel,
          standardKey: Value(s.schluessel),
          parentId: Value(s.eltern == null ? null : vorhanden[s.eltern]),
        ),
      );
    }
  });

  /// Alle Kategorien, mitgelieferte in fester Reihenfolge, eigene danach.
  Future<List<Kategorie>> kategorien() async {
    final reihenfolge = {for (final (i, s) in standardKategorien.indexed) s.schluessel: i};
    final alle = await (select(categories)..orderBy([(c) => OrderingTerm.asc(c.id)])).get();
    alle.sort((a, b) => (reihenfolge[a.standardKey] ?? 1 << 20).compareTo(reihenfolge[b.standardKey] ?? 1 << 20));
    return [
      for (final k in alle) Kategorie(id: k.id, name: k.name, standardSchluessel: k.standardKey, elternId: k.parentId),
    ];
  }

  /// Regeln und Gelerntes für die Einordnung.
  Future<Kategorisierer> kategorisierer() async {
    final standard = {
      for (final k in await (select(categories)..where((c) => c.standardKey.isNotNull())).get()) k.standardKey!: k.id,
    };
    final regeln = await select(rules).get();
    return Kategorisierer(
      standardIds: standard,
      gelernt: {
        for (final r in regeln)
          if (r.source == KategorieQuelle.gelernt.dbWert) r.pattern: r.categoryId,
      },
      eigene: [
        for (final r in regeln)
          if (r.source == KategorieQuelle.nutzer.dbWert) EigeneRegel(r.pattern, r.categoryId),
      ],
    );
  }

  /// Lernen: Der Artikel [name] gehört künftig in [kategorieId] (`null`:
  /// gelernte Zuordnung entfernen). Alle Positionen werden neu eingeordnet.
  Future<void> setzeKategorie(String name, int? kategorieId) => transaction(() async {
    final norm = normiereArtikel(name);
    await (delete(rules)..where((r) => r.pattern.equals(norm) & r.source.equals(KategorieQuelle.gelernt.dbWert))).go();
    if (kategorieId != null) {
      await into(rules).insert(
        RulesCompanion.insert(
          pattern: norm,
          source: KategorieQuelle.gelernt.dbWert,
          categoryId: kategorieId,
          createdAt: jetzt(),
        ),
      );
    }
    await kategorisiereAlle();
  });

  /// Eigene Regel „Name enthält [muster]“ → [kategorieId].
  Future<void> legeRegelAn(String muster, int kategorieId) => transaction(() async {
    final norm = normiereArtikel(muster);
    if (norm.isEmpty) return;
    await into(rules).insert(
      RulesCompanion.insert(
        pattern: norm,
        source: KategorieQuelle.nutzer.dbWert,
        categoryId: kategorieId,
        createdAt: jetzt(),
      ),
      mode: InsertMode.insertOrReplace,
    );
    await kategorisiereAlle();
  });

  /// Ordnet alle Positionen der aktiven Läufe neu ein (nach Regeländerungen).
  Future<void> kategorisiereAlle() => transaction(() async {
    final k = await kategorisierer();
    for (final b in await (select(receipts)..where((r) => r.activeExtractionId.isNotNull())).get()) {
      final zeilen =
          await (select(items)
                ..where((i) => i.extractionId.equals(b.activeExtractionId!))
                ..orderBy([(i) => OrderingTerm.asc(i.position)]))
              .get();
      final neu = k.fuerBeleg([for (final z in zeilen) (z.type, z.name)]);
      for (final (i, z) in zeilen.indexed) {
        final id = neu[i]?.$1;
        final quelle = neu[i]?.$2.dbWert;
        if (z.categoryId == id && z.categorySource == quelle) continue;
        await (update(
          items,
        )..where((x) => x.id.equals(z.id))).write(ItemsCompanion(categoryId: Value(id), categorySource: Value(quelle)));
      }
    }
  });

  // ---------------------------------------------------------------- Auswertung (M4)

  /// Positionen der aktiven Läufe sichtbarer Belege mit Kaufdatum.
  Stream<List<(ItemZeile, ReceiptZeile)>> _beobachtePositionen({bool nurArtikel = false}) {
    final q = select(items).join([innerJoin(receipts, receipts.activeExtractionId.equalsExp(items.extractionId))])
      ..where(_sichtbar(receipts) & (nurArtikel ? items.type.equalsValue(PositionsTyp.article) : const Constant(true)))
      ..orderBy([OrderingTerm.asc(items.id)]);
    return q.watch().map((zeilen) => [for (final z in zeilen) (z.readTable(items), z.readTable(receipts))]);
  }

  static DateTime _datum(ReceiptZeile r) => r.purchasedAt ?? r.createdAt;

  static int _preisJeEinheit(ItemZeile i) {
    if (i.unitPriceCents != null) return i.unitPriceCents!;
    final m = i.qty;
    return m != null && m > 0 ? (i.amountCents / m).round() : i.amountCents;
  }

  static Map<String, List<PreisPunkt>> _verlaeufe(List<(ItemZeile, ReceiptZeile)> zeilen) {
    final sortiert = [...zeilen]
      ..sort((a, b) {
        final d = _datum(a.$2).compareTo(_datum(b.$2));
        return d != 0 ? d : a.$1.id.compareTo(b.$1.id);
      });
    final verlaeufe = <String, List<PreisPunkt>>{};
    for (final (i, r) in sortiert) {
      final norm = normiereArtikel(i.name);
      (verlaeufe[norm] ??= []).add(
        PreisPunkt(
          belegId: r.id,
          datum: _datum(r),
          preisCents: _preisJeEinheit(i),
          betragCents: i.amountCents,
          markt: r.storeRaw,
          menge: i.qty,
          einheit: i.unit,
        ),
      );
    }
    return verlaeufe;
  }

  static ArtikelUebersicht _artikel(String norm, List<PreisPunkt> punkte, ItemZeile juengste) {
    final n = punkte.length;
    return ArtikelUebersicht(
      schluessel: norm,
      name: juengste.name,
      kategorieId: juengste.categoryId,
      anzahl: n,
      summeCents: punkte.fold(0, (s, p) => s + p.betragCents),
      letzterPreisCents: punkte.last.preisCents,
      vorherigerPreisCents: n > 1 ? punkte[n - 2].preisCents : null,
      letztesDatum: punkte.last.datum,
      einheit: punkte.last.einheit,
    );
  }

  /// Ausgaben je Artikel, größte Summe zuerst.
  Stream<List<ArtikelUebersicht>> beobachteArtikel() => _beobachtePositionen(nurArtikel: true).map((zeilen) {
    final juengste = _juengste(zeilen);
    final liste = [
      for (final MapEntry(key: norm, value: punkte) in _verlaeufe(zeilen).entries)
        _artikel(norm, punkte, juengste[norm]!),
    ]..sort((a, b) => b.summeCents != a.summeCents ? b.summeCents.compareTo(a.summeCents) : a.name.compareTo(b.name));
    return liste;
  });

  /// Preisverlauf eines Artikels (normierter Name).
  Stream<ArtikelVerlauf?> beobachteVerlauf(String schluessel) => _beobachtePositionen(nurArtikel: true).map((zeilen) {
    final eigene = [
      for (final z in zeilen)
        if (normiereArtikel(z.$1.name) == schluessel) z,
    ];
    if (eigene.isEmpty) return null;
    final punkte = _verlaeufe(eigene)[schluessel]!;
    return ArtikelVerlauf(artikel: _artikel(schluessel, punkte, _juengste(eigene)[schluessel]!), punkte: punkte);
  });

  /// Jüngste Position je Artikel (nach Kaufdatum, dann id).
  static Map<String, ItemZeile> _juengste(List<(ItemZeile, ReceiptZeile)> zeilen) {
    final ergebnis = <String, (ItemZeile, ReceiptZeile)>{};
    for (final z in zeilen) {
      final norm = normiereArtikel(z.$1.name);
      final bisher = ergebnis[norm];
      if (bisher == null) {
        ergebnis[norm] = z;
        continue;
      }
      final d = _datum(z.$2).compareTo(_datum(bisher.$2));
      if (d > 0 || (d == 0 && z.$1.id > bisher.$1.id)) ergebnis[norm] = z;
    }
    return {for (final e in ergebnis.entries) e.key: e.value.$1};
  }

  /// Ausgaben je Kategorie in einem Monat (nach Kaufdatum). Rabatte und
  /// Storno zählen bei der Kategorie ihres Artikels, Pfand bei „Pfand“.
  Stream<MonatsAusgaben> beobachteAusgaben(int jahr, int monat) => _beobachtePositionen().asyncMap((zeilen) async {
    final alle = await kategorien();
    final nachId = {for (final k in alle) k.id: k};
    final jeKategorie = <int?, int>{};
    for (final (i, r) in zeilen) {
      final d = _datum(r);
      if (d.year != jahr || d.month != monat) continue;
      jeKategorie[i.categoryId] = (jeKategorie[i.categoryId] ?? 0) + i.amountCents;
    }
    Kategorie? oberste(int? id) {
      var k = id == null ? null : nachId[id];
      while (k != null && k.elternId != null && nachId[k.elternId] != null) {
        k = nachId[k.elternId];
      }
      return k;
    }

    final oben = <int?, int>{};
    final kinder = <int, Map<int, int>>{};
    for (final MapEntry(key: id, value: cents) in jeKategorie.entries) {
      final o = oberste(id);
      oben[o?.id] = (oben[o?.id] ?? 0) + cents;
      if (o != null && id != null && id != o.id) {
        final m = kinder[o.id] ??= {};
        m[id] = (m[id] ?? 0) + cents;
      }
    }
    int absteigend(KategorieSumme a, KategorieSumme b) => b.summeCents.compareTo(a.summeCents);
    final summen = [
      for (final MapEntry(key: id, value: cents) in oben.entries)
        if (cents != 0)
          KategorieSumme(
            kategorie: id == null ? null : nachId[id],
            summeCents: cents,
            kinder: [
              for (final MapEntry(key: k, value: c) in (kinder[id] ?? const <int, int>{}).entries)
                if (c != 0) KategorieSumme(kategorie: nachId[k], summeCents: c),
            ]..sort(absteigend),
          ),
    ]..sort(absteigend);
    return MonatsAusgaben(jahr: jahr, monat: monat, summen: summen);
  });
}
