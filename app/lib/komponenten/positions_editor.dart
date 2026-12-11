// Komponente „Bearbeitungszeile“ (Konzept 4): Position direkt in der Liste
// bearbeiten, kein Dialog. Name, Menge mit Stepper, Einzelpreis, Betrag,
// Typ als Auswahl; Teilen, Vorzeichen, „kein Artikel“. Zahlen mit Komma,
// „Weiter“ springt ins nächste Feld, übernommen wird beim Verlassen.

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../l10n/generiert/texte.dart';
import 'format.dart';
import 'positions_zeile.dart';

/// Geänderte Felder einer Position (nur gesetzte Felder ändern sich).
class PositionsAenderung {
  const PositionsAenderung({this.name, this.menge, this.einzelpreisCents, this.betragCents, this.typ});
  final String? name;
  final double? menge;
  final int? einzelpreisCents;
  final int? betragCents;
  final PositionsTyp? typ;
}

/// Betrag aus einer Eingabe wie „1,29“, „-0,30“ oder „2“ in Cent.
int? centsAusText(String text) {
  final t = text.trim().replaceAll('€', '').replaceAll('−', '-').replaceAll(' ', '').replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  return v == null ? null : (v * 100).round();
}

String _centsFeld(BuildContext context, int? cents) {
  if (cents == null) return '';
  final f = NumberFormat.decimalPatternDigits(locale: Localizations.localeOf(context).toLanguageTag(), decimalDigits: 2)
    ..turnOffGrouping();
  return f.format(cents / 100);
}

class PositionsEditor extends StatefulWidget {
  const PositionsEditor({
    super.key,
    required this.position,
    required this.onAendern,
    this.onTeilen,
    this.onVorzeichen,
    this.onKeinArtikel,
    this.onSchliessen,
  });

  final Position position;
  final ValueChanged<PositionsAenderung> onAendern;

  /// `null`: Teilen nicht möglich (nur eine Bonzeile).
  final VoidCallback? onTeilen;
  final VoidCallback? onVorzeichen;
  final VoidCallback? onKeinArtikel;
  final VoidCallback? onSchliessen;

  @override
  State<PositionsEditor> createState() => _PositionsEditorState();
}

class _PositionsEditorState extends State<PositionsEditor> {
  late final _name = TextEditingController(text: widget.position.name);
  final _menge = TextEditingController();
  final _preis = TextEditingController();
  final _betrag = TextEditingController();
  bool _initialisiert = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialisiert) {
      _setzeZahlen();
      _initialisiert = true;
    }
  }

  @override
  void didUpdateWidget(covariant PositionsEditor alt) {
    super.didUpdateWidget(alt);
    final p = widget.position;
    if (alt.position.name != p.name) _name.text = p.name;
    if (alt.position.betragCents != p.betragCents ||
        alt.position.menge != p.menge ||
        alt.position.einzelpreisCents != p.einzelpreisCents) {
      _setzeZahlen();
    }
  }

  void _setzeZahlen() {
    final p = widget.position;
    _menge.text = mengeText(context, p.menge ?? 1);
    _preis.text = _centsFeld(context, p.einzelpreisCents);
    _betrag.text = _centsFeld(context, p.betragCents);
  }

  @override
  void dispose() {
    _name.dispose();
    _menge.dispose();
    _preis.dispose();
    _betrag.dispose();
    super.dispose();
  }

  double? get _mengeWert => double.tryParse(_menge.text.trim().replaceAll(',', '.'));

  void _mengeSchritt(int d) {
    final neu = ((_mengeWert ?? 1).round() + d).clamp(1, 999);
    final preis = centsAusText(_preis.text) ?? (widget.position.betragCents.abs() ~/ (_mengeWert ?? 1).round());
    widget.onAendern(PositionsAenderung(menge: neu.toDouble(), einzelpreisCents: preis));
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final zahl = theme.textTheme.bodyLarge!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    const tastatur = TextInputType.numberWithOptions(decimal: true, signed: true);
    final nurZahlen = [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.\-−]'))];

    Widget feld(
      TextEditingController c,
      String label,
      void Function(String) uebernehmen, {
      double breite = 128,
      TextInputAction aktion = TextInputAction.next,
    }) => SizedBox(
      // Mit der Systemschrift wachsen, damit Label und Zahl nie abgeschnitten werden.
      width: breite * MediaQuery.textScalerOf(context).scale(1),
      child: Focus(
        onFocusChange: (f) {
          if (!f) uebernehmen(c.text);
        },
        child: TextField(
          controller: c,
          keyboardType: tastatur,
          inputFormatters: nurZahlen,
          textInputAction: aktion,
          textAlign: TextAlign.end,
          style: zahl,
          decoration: InputDecoration(labelText: label, isDense: true, border: const OutlineInputBorder()),
          onSubmitted: uebernehmen,
        ),
      ),
    );

    return Material(
      color: s.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Abstand.x4, Abstand.x3, Abstand.x4, Abstand.x2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Focus(
              onFocusChange: (f) {
                if (!f && _name.text.trim() != widget.position.name) {
                  widget.onAendern(PositionsAenderung(name: _name.text));
                }
              },
              child: TextField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: t.korrekturName,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (v) => widget.onAendern(PositionsAenderung(name: v)),
              ),
            ),
            const SizedBox(height: Abstand.x3),
            Wrap(
              spacing: Abstand.x2,
              runSpacing: Abstand.x3,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: (_mengeWert ?? 1) > 1 ? () => _mengeSchritt(-1) : null,
                      tooltip: t.mengeWeniger,
                      icon: const Icon(Icons.remove),
                    ),
                    feld(_menge, t.korrekturMenge, (v) {
                      final m = double.tryParse(v.trim().replaceAll(',', '.'));
                      if (m != null && m > 0 && m != (widget.position.menge ?? 1)) {
                        widget.onAendern(
                          PositionsAenderung(
                            menge: m,
                            einzelpreisCents:
                                centsAusText(_preis.text) ??
                                (widget.position.betragCents.abs() / (widget.position.menge ?? 1)).round(),
                          ),
                        );
                      }
                    }, breite: 96),
                    IconButton(onPressed: () => _mengeSchritt(1), tooltip: t.mengeMehr, icon: const Icon(Icons.add)),
                  ],
                ),
                feld(_preis, t.korrekturEinzelpreis, (v) {
                  final c = centsAusText(v);
                  if (c != null && c != widget.position.einzelpreisCents) {
                    widget.onAendern(PositionsAenderung(einzelpreisCents: c, menge: _mengeWert ?? 1));
                  }
                }),
                feld(_betrag, t.korrekturBetrag, (v) {
                  final c = centsAusText(v);
                  if (c != null && c != widget.position.betragCents) {
                    widget.onAendern(PositionsAenderung(betragCents: c));
                  }
                }, aktion: TextInputAction.done),
              ],
            ),
            const SizedBox(height: Abstand.x3),
            Semantics(
              container: true,
              label: t.korrekturTyp,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final typ in const [
                      PositionsTyp.article,
                      PositionsTyp.discount,
                      PositionsTyp.deposit,
                      PositionsTyp.storno,
                      PositionsTyp.fee,
                    ])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: Abstand.x2),
                        child: ChoiceChip(
                          label: Text(typText(t, typ)),
                          selected: widget.position.typ == typ,
                          showCheckmark: false,
                          onSelected: (_) => widget.onAendern(PositionsAenderung(typ: typ)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Abstand.x1),
            Wrap(
              spacing: Abstand.x1,
              children: [
                TextButton.icon(
                  onPressed: widget.onVorzeichen,
                  icon: const Icon(Icons.exposure),
                  label: Text(t.aktionVorzeichen),
                ),
                TextButton.icon(
                  onPressed: widget.onTeilen,
                  icon: const Icon(Icons.call_split),
                  label: Text(t.aktionTeilen),
                ),
                TextButton.icon(
                  onPressed: widget.onKeinArtikel,
                  icon: const Icon(Icons.remove_circle_outline),
                  label: Text(t.aktionKeinArtikel),
                ),
                TextButton.icon(
                  onPressed: widget.onSchliessen,
                  icon: const Icon(Icons.expand_less),
                  label: Text(t.aktionSchliessen),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
