// Korrektur am Bild (Konzept 4): oben das Bild, darunter fest die
// Abgleich-Leiste, unten die Positionen. Antippen einer Position öffnet die
// Bearbeitungszeile und rahmt ihre Quellzeilen im Bild ein; Tippen ins Bild
// wählt die Position. Beträge ohne Position stehen gestrichelt im Bild und am
// Ende der Liste. Wischen entfernt („kein Artikel“) mit Rückgängig. „Fertig“
// speichert als geprüft, lernt und springt zum nächsten Beleg.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../design/farben.dart';
import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../domain/positionen.dart';
import '../komponenten/abgleich_leiste.dart';
import '../komponenten/betrag.dart';
import '../komponenten/bild_betrachter.dart';
import '../komponenten/positions_editor.dart';
import '../komponenten/positions_zeile.dart';
import '../komponenten/status_chip.dart';
import '../korrektur/bearbeitung.dart';
import '../l10n/generiert/texte.dart';
import 'detail_screen.dart' show bildAnteil;

/// Lage der OCR-Zeilen im Bild (aus `ocr_json` des Erkennungslaufs).
class BildLage {
  const BildLage({this.seiten = const [], this.zeilen = const {}});

  /// Größe je Seite in Pixeln.
  final List<Size> seiten;

  /// Zeilen-ID → (Seite, Rechteck).
  final Map<String, (int, Rect)> zeilen;

  factory BildLage.ausOcr(String? ocrJson) {
    if (ocrJson == null) return const BildLage();
    final j = jsonDecode(ocrJson) as Map<String, dynamic>;
    final seiten = <Size>[];
    final zeilen = <String, (int, Rect)>{};
    for (final p in (j['pages'] as List).cast<Map<String, dynamic>>()) {
      final i = (p['index'] as num).toInt();
      seiten.add(Size((p['width'] as num).toDouble(), (p['height'] as num).toDouble()));
      for (final b in (p['blocks'] as List).cast<Map<String, dynamic>>()) {
        for (final l in (b['lines'] as List).cast<Map<String, dynamic>>()) {
          final r = l['bbox'] as Map<String, dynamic>;
          double v(String k) => (r[k] as num).toDouble();
          zeilen[l['id'] as String] = (i, Rect.fromLTRB(v('left'), v('top'), v('right'), v('bottom')));
        }
      }
    }
    return BildLage(seiten: seiten, zeilen: zeilen);
  }

  List<BildMarke> marken(Iterable<String> ids, MarkenArt art) => [
    for (final id in ids)
      if (zeilen[id] case (final s, final r)) BildMarke(seite: s, rechteck: r, art: art),
  ];

  /// Zeile an einem Punkt der Seite.
  String? zeileAn(int seite, Offset punkt) {
    for (final e in zeilen.entries) {
      if (e.value.$1 == seite && e.value.$2.inflate(4).contains(punkt)) return e.key;
    }
    return null;
  }
}

class KorrekturAnsicht extends StatefulWidget {
  const KorrekturAnsicht({
    super.key,
    required this.bearbeitung,
    required this.bilder,
    this.lage = const BildLage(),
    this.onFertig,
    this.zusammenfassen = true,
    this.onMelden,
  });

  final Bearbeitung bearbeitung;
  final List<ImageProvider> bilder;
  final BildLage lage;
  final VoidCallback? onFertig;

  /// Gleiche Artikel zusammengefasst anzeigen (Konzept 12, Standard).
  final bool zusammenfassen;

  /// „Erkennung melden“ (Feedback-Export) im Menü; ohne: kein Menü.
  final VoidCallback? onMelden;

  @override
  State<KorrekturAnsicht> createState() => _KorrekturAnsichtState();
}

class _KorrekturAnsichtState extends State<KorrekturAnsicht> {
  int? _gewaehlt;
  final _auswahl = <int>{};
  late bool _zusammenfassen = widget.zusammenfassen;
  final _schluessel = <int, GlobalKey>{};

  Bearbeitung get b => widget.bearbeitung;

  GlobalKey _key(int i) => _schluessel.putIfAbsent(i, GlobalKey.new);

  void _waehle(int? i) {
    setState(() {
      _gewaehlt = i;
      if (i != null) _zusammenfassen = false;
    });
    if (i != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _schluessel[i]?.currentContext;
        if (c != null && c.mounted) Scrollable.ensureVisible(c, duration: Dauer.mittel, alignment: 0.1);
      });
    }
  }

  void _bildGetippt(int seite, Offset punkt) {
    final id = widget.lage.zeileAn(seite, punkt);
    if (id == null) return;
    final i = b.positionen.indexWhere((p) => p.quellZeilen.contains(id));
    if (i >= 0) _waehle(i);
  }

  Future<void> _keinArtikel(int i) async {
    final t = Texte.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _gewaehlt = null);
    await b.keinArtikel(i);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.keinArtikelEntfernt),
          action: SnackBarAction(label: t.aktionRueckgaengig, onPressed: b.zurueck),
        ),
      );
  }

  void _naechstesProblem(List<Position> positionen) {
    final probleme = [
      for (final (i, p) in positionen.indexed)
        if (p.konfidenz == Konfidenz.pruefen || p.konfidenz == Konfidenz.unsicher) i,
    ];
    if (probleme.isEmpty) return;
    final aktuell = _gewaehlt ?? -1;
    _waehle(probleme.firstWhere((i) => i > aktuell, orElse: () => probleme.first));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: b, builder: (context, _) => _inhalt(context));
  }

  Widget _inhalt(BuildContext context) {
    final t = Texte.of(context);
    final e = b.ergebnis;
    final positionen = b.positionen;
    final offen = b.offeneZeilen;
    final gewaehlt = _gewaehlt != null && _gewaehlt! < positionen.length ? _gewaehlt : null;
    final marken = [
      if (gewaehlt != null) ...widget.lage.marken(positionen[gewaehlt].quellZeilen, MarkenArt.gewaehlt),
      for (final z in offen) ...widget.lage.marken(z.lineIds, MarkenArt.offen),
    ];
    final auswahlModus = _auswahl.isNotEmpty;
    final probleme = positionen.any((p) => p.konfidenz == Konfidenz.pruefen || p.konfidenz == Konfidenz.unsicher);

    return Scaffold(
      appBar: AppBar(
        leading: auswahlModus
            ? IconButton(
                onPressed: () => setState(_auswahl.clear),
                tooltip: t.aktionAuswahlBeenden,
                icon: const Icon(Icons.close),
              )
            : null,
        title: Text(
          auswahlModus ? t.auswahlAnzahl(_auswahl.length) : (e.markt ?? t.detailTitel),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: auswahlModus
            ? [
                IconButton(
                  onPressed: _auswahl.length >= 2
                      ? () async {
                          final ziel = (_auswahl.toList()..sort()).first;
                          await b.zusammenfuehren(_auswahl.toList());
                          setState(_auswahl.clear);
                          _waehle(ziel);
                        }
                      : null,
                  tooltip: t.aktionZusammenfuehren,
                  icon: const Icon(Icons.merge),
                ),
              ]
            : [
                IconButton(
                  onPressed: b.kannZurueck ? b.zurueck : null,
                  tooltip: t.aktionRueckgaengig,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  onPressed: b.kannVor ? b.vor : null,
                  tooltip: t.aktionWiederholen,
                  icon: const Icon(Icons.redo),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _zusammenfassen = !_zusammenfassen;
                    _gewaehlt = null;
                  }),
                  tooltip: _zusammenfassen ? t.aktionEinzeln : t.aktionZusammenfassen,
                  icon: Icon(_zusammenfassen ? Icons.unfold_more : Icons.unfold_less),
                ),
                if (widget.onMelden != null)
                  PopupMenuButton<int>(
                    tooltip: t.aktionMehr,
                    onSelected: (_) => widget.onMelden!(),
                    itemBuilder: (context) => [PopupMenuItem(value: 0, child: Text(t.aktionMelden))],
                  ),
              ],
      ),
      body: LayoutBuilder(
        builder: (context, c) => Column(
          children: [
            SizedBox(
              height: c.maxHeight * bildAnteil,
              child: BildBetrachter(
                bilder: widget.bilder,
                seitenGroessen: widget.lage.seiten,
                marken: marken,
                seite: gewaehlt == null ? null : marken.firstOrNull?.seite,
                onTippen: _bildGetippt,
              ),
            ),
            AbgleichLeiste(
              bonCents: e.summeCents,
              positionenCents: summeDerPositionen(positionen),
              onNaechstesProblem: probleme ? () => _naechstesProblem(positionen) : null,
            ),
            Expanded(child: _liste(context, t, positionen, offen, gewaehlt)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Abstand.seite, Abstand.x2, Abstand.seite, Abstand.x2),
          child: Row(
            children: [
              StatusChip(e.belegStatus),
              const Spacer(),
              FilledButton.icon(
                onPressed: widget.onFertig == null
                    ? null
                    : () async {
                        await b.fertig();
                        widget.onFertig!();
                      },
                icon: const Icon(Icons.check),
                label: Text(t.aktionFertig),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _liste(BuildContext context, Texte t, List<Position> positionen, List<BonZeile> offen, int? gewaehlt) {
    final kinder = <Widget>[];
    if (_zusammenfassen) {
      for (final g in gruppiere(positionen)) {
        kinder.add(PositionsZeile(gruppe: g, onTap: () => _waehle(positionen.indexOf(g.erste))));
      }
    } else {
      for (final (i, p) in positionen.indexed) {
        final zeile = PositionsZeile(
          gruppe: PositionsGruppe([p]),
          ausgewaehlt: gewaehlt == i || _auswahl.contains(i),
          onTap: () {
            if (_auswahl.isNotEmpty) {
              setState(() => _auswahl.contains(i) ? _auswahl.remove(i) : _auswahl.add(i));
            } else {
              _waehle(gewaehlt == i ? null : i);
            }
          },
        );
        kinder.add(
          KeyedSubtree(
            key: _key(i),
            child: GestureDetector(
              onLongPress: () => setState(() {
                _gewaehlt = null;
                _auswahl.add(i);
              }),
              child: Dismissible(
                key: ValueKey(('pos', p.quellZeilen.join('|'))),
                direction: _auswahl.isEmpty ? DismissDirection.endToStart : DismissDirection.none,
                background: _WischHintergrund(text: t.aktionKeinArtikel),
                onDismissed: (_) => _keinArtikel(i),
                child: zeile,
              ),
            ),
          ),
        );
        if (gewaehlt == i) {
          kinder.add(
            PositionsEditor(
              key: ValueKey(('editor', p.quellZeilen.join('|'))),
              position: p,
              onAendern: (a) => b.aendere(
                i,
                name: a.name,
                menge: a.menge,
                einzelpreisCents: a.einzelpreisCents,
                betragCents: a.betragCents,
                typ: a.typ,
              ),
              onTeilen: b.teilbar(i) ? () => b.teilen(i) : null,
              onVorzeichen: () => b.vorzeichen(i),
              onKeinArtikel: () => _keinArtikel(i),
              onSchliessen: () => _waehle(null),
            ),
          );
        }
      }
    }
    for (final z in offen) {
      kinder.add(_OffeneZeile(zeile: z, onUebernehmen: () => b.ausZeile(z)));
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: Abstand.x4),
      children: kinder,
    );
  }
}

class _WischHintergrund extends StatelessWidget {
  const _WischHintergrund({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final f = StatusFarben.von(context).fehler;
    return ColoredBox(
      color: f.hinten,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Abstand.x4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: f.vorne)),
              const SizedBox(width: Abstand.x2),
              Icon(Icons.remove_circle_outline, color: f.vorne),
            ],
          ),
        ),
      ),
    );
  }
}

/// „Betrag ohne Position“: gestrichelt im Bild, hier mit Übernehmen.
class _OffeneZeile extends StatelessWidget {
  const _OffeneZeile({required this.zeile, required this.onUebernehmen});
  final BonZeile zeile;
  final VoidCallback onUebernehmen;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    final f = StatusFarben.von(context).pruefen;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Abstand.seite, Abstand.x2, Abstand.seite, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: f.vorne),
          borderRadius: Radien.kleinRund,
          color: f.hinten,
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: Abstand.x3),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.fehltZeile, style: theme.textTheme.labelMedium!.copyWith(color: f.vorne)),
                    Text(zeile.name, style: theme.textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Betrag(zeile.betragCents),
              IconButton(
                onPressed: onUebernehmen,
                tooltip: t.fehltUebernehmen,
                color: f.vorne,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
