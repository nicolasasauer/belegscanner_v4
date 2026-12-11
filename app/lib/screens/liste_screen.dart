// Liste der Belege (Konzept 4): Karten mit fester Höhe, Filter oben,
// Scannen in der Daumenzone unten.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../daten/datenbank.dart';
import '../design/tokens.dart';
import '../domain/modelle.dart';
import '../komponenten/beleg_karte.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';

enum ListenFilter { alle, brauchtBlick, diesenMonat }

/// Wendet den Filter an. [jetzt] bestimmt „diesen Monat“ (nach Kaufdatum).
List<BelegUebersicht> filtere(List<BelegUebersicht> belege, ListenFilter f, DateTime jetzt) => switch (f) {
  ListenFilter.alle => belege,
  ListenFilter.brauchtBlick => [
    for (final b in belege)
      if (b.status.brauchtBlick) b,
  ],
  ListenFilter.diesenMonat => [
    for (final b in belege)
      if (b.datum != null && b.datum!.year == jetzt.year && b.datum!.month == jetzt.month) b,
  ],
};

/// Reine Ansicht der Liste (ohne Datenbank), damit Golden-Tests sie mit
/// festen Daten zeigen können.
class ListeAnsicht extends StatelessWidget {
  const ListeAnsicht({
    super.key,
    required this.belege,
    required this.filter,
    required this.jetzt,
    this.fehler = false,
    this.onFilter,
    this.onBeleg,
    this.onScannen,
    this.onGalerie,
    this.onKatalog,
    this.onErneut,
    this.suche,
    this.onSuche,
    this.navigation,
    this.onExport,
    this.onImport,
  });

  /// `null`: lädt noch (Platzhalter-Karten).
  final List<BelegUebersicht>? belege;
  final ListenFilter filter;
  final DateTime jetzt;
  final bool fehler;
  final ValueChanged<ListenFilter>? onFilter;
  final ValueChanged<int>? onBeleg;
  final VoidCallback? onScannen;
  final VoidCallback? onGalerie;
  final VoidCallback? onKatalog;
  final VoidCallback? onErneut;

  /// Suchbegriff; `null`: Suche geschlossen. Die Treffer stehen schon in
  /// [belege].
  final String? suche;

  /// Neuer Suchbegriff, `null` schließt die Suche.
  final ValueChanged<String?>? onSuche;

  /// Hauptnavigation unten (in der App), in Tests meist ohne.
  final Widget? navigation;
  final VoidCallback? onExport;
  final VoidCallback? onImport;

  AppBar _kopf(Texte t) {
    final q = suche;
    if (q == null) {
      return AppBar(
        title: Text(t.listeTitel),
        actions: [
          IconButton(onPressed: () => onSuche?.call(''), tooltip: t.aktionSuchen, icon: const Icon(Icons.search)),
          IconButton(onPressed: onGalerie, tooltip: t.aktionGalerie, icon: const Icon(Icons.photo_library_outlined)),
          PopupMenuButton<VoidCallback?>(
            tooltip: t.aktionMehr,
            onSelected: (aktion) => aktion?.call(),
            itemBuilder: (context) => [
              PopupMenuItem(value: onExport, enabled: onExport != null, child: Text(t.aktionExport)),
              PopupMenuItem(value: onImport, enabled: onImport != null, child: Text(t.aktionImport)),
              PopupMenuItem(value: onKatalog, child: Text(t.aktionKatalog)),
            ],
          ),
        ],
      );
    }
    return AppBar(
      leading: IconButton(onPressed: () => onSuche?.call(null), tooltip: t.aktionZurueck, icon: const BackButtonIcon()),
      title: TextFormField(
        initialValue: q,
        autofocus: q.isEmpty,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(hintText: t.sucheHinweis, border: InputBorder.none),
        onChanged: onSuche,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    final alle = belege;
    final brauchtBlick = alle == null ? 0 : alle.where((b) => b.status.brauchtBlick).length;
    final sichtbar = alle == null ? null : filtere(alle, filter, jetzt);
    return Scaffold(
      appBar: _kopf(t),
      body: Column(
        children: [
          _FilterLeiste(filter: filter, brauchtBlick: brauchtBlick, onFilter: onFilter),
          Expanded(child: _inhalt(context, t, sichtbar)),
        ],
      ),
      bottomNavigationBar: navigation,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: onScannen,
        icon: const Icon(Icons.document_scanner_outlined),
        label: Text(t.aktionScannen),
      ),
    );
  }

  Widget _inhalt(BuildContext context, Texte t, List<BelegUebersicht>? sichtbar) {
    if (fehler) return FehlerZustand(onErneut: onErneut);
    if (sichtbar != null && sichtbar.isEmpty) {
      if ((suche ?? '').trim().isNotEmpty) {
        return LeerZustand(symbol: Icons.search_off, titel: t.leerSucheTitel, text: t.leerSucheText);
      }
      return filter == ListenFilter.alle
          ? LeerZustand(symbol: Icons.receipt_long_outlined, titel: t.leerListeTitel, text: t.leerListeText)
          : LeerZustand(symbol: Icons.task_alt, titel: t.leerFilterTitel, text: t.leerFilterText);
    }
    final anzahl = sichtbar?.length ?? 4;
    return ListView.separated(
      // Platz unten, damit die letzte Karte nicht unter dem Knopf liegt.
      padding: const EdgeInsets.fromLTRB(Abstand.seite, Abstand.x2, Abstand.seite, Abstand.x12 + Abstand.x12),
      itemCount: anzahl,
      separatorBuilder: (context, i) => const SizedBox(height: Abstand.x2),
      itemBuilder: (context, i) {
        final b = sichtbar?[i];
        return BelegKarte(
          key: b == null ? null : ValueKey(b.id),
          beleg: b,
          onTap: b == null ? null : () => onBeleg?.call(b.id),
        );
      },
    );
  }
}

class _FilterLeiste extends StatelessWidget {
  const _FilterLeiste({required this.filter, required this.brauchtBlick, this.onFilter});

  final ListenFilter filter;
  final int brauchtBlick;
  final ValueChanged<ListenFilter>? onFilter;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    Widget chip(ListenFilter f, String text) => Padding(
      padding: const EdgeInsetsDirectional.only(end: Abstand.x2),
      child: ChoiceChip(
        label: Text(text),
        selected: filter == f,
        showCheckmark: false,
        onSelected: onFilter == null ? null : (_) => onFilter!(f),
      ),
    );
    return Semantics(
      container: true,
      label: t.filterLabel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Abstand.seite),
        child: Row(
          children: [
            chip(ListenFilter.alle, t.filterAlle),
            chip(ListenFilter.brauchtBlick, t.filterBrauchtBlick(brauchtBlick)),
            chip(ListenFilter.diesenMonat, t.filterDiesenMonat),
          ],
        ),
      ),
    );
  }
}

/// Liste mit Datenbank.
class ListeScreen extends StatefulWidget {
  const ListeScreen({
    super.key,
    required this.db,
    this.onScannen,
    this.onGalerie,
    this.onBeleg,
    this.onKatalog,
    this.navigation,
    this.onExport,
    this.onImport,
  });

  final BelegDatenbank db;
  final VoidCallback? onScannen;
  final VoidCallback? onGalerie;
  final ValueChanged<int>? onBeleg;
  final VoidCallback? onKatalog;
  final Widget? navigation;
  final VoidCallback? onExport;
  final VoidCallback? onImport;

  @override
  State<ListeScreen> createState() => _ListeScreenState();
}

class _ListeScreenState extends State<ListeScreen> {
  var _filter = ListenFilter.alle;
  String? _suche;
  late Stream<List<BelegUebersicht>> _belege = widget.db.beobachteBelege();

  void _sucheAendern(String? q) => setState(() {
    _suche = q;
    _belege = widget.db.beobachteBelege(suche: q ?? '');
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<BelegUebersicht>>(
      stream: _belege,
      builder: (context, snap) => ListeAnsicht(
        belege: snap.data,
        fehler: snap.hasError,
        filter: _filter,
        jetzt: DateTime.now(),
        onFilter: (f) => setState(() => _filter = f),
        onBeleg: widget.onBeleg,
        onScannen: widget.onScannen,
        onGalerie: widget.onGalerie,
        onKatalog: widget.onKatalog,
        onErneut: () => setState(() => _belege = widget.db.beobachteBelege(suche: _suche ?? '')),
        suche: _suche,
        onSuche: _sucheAendern,
        navigation: widget.navigation,
        onExport: widget.onExport,
        onImport: widget.onImport,
      ),
    );
  }
}
