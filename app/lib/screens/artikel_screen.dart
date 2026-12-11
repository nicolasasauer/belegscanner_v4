// Artikel (Konzept 12): Ausgaben je Artikel, größte Summe zuerst, mit
// letztem Preis und Änderung. Antippen öffnet den Preisverlauf.

import 'package:material_ui/material_ui.dart';

import '../daten/datenbank.dart';
import '../design/tokens.dart';
import '../domain/auswertung.dart';
import '../kategorien/kategorie_text.dart';
import '../komponenten/artikel_zeile.dart';
import '../komponenten/zustaende.dart';
import '../l10n/generiert/texte.dart';

/// Reine Ansicht (für Golden-Tests ohne Datenbank).
class ArtikelAnsicht extends StatelessWidget {
  const ArtikelAnsicht({
    super.key,
    required this.artikel,
    required this.kategorien,
    this.fehler = false,
    this.onArtikel,
    this.onErneut,
    this.navigation,
  });

  /// `null`: lädt noch.
  final List<ArtikelUebersicht>? artikel;
  final List<Kategorie> kategorien;
  final bool fehler;
  final ValueChanged<String>? onArtikel;
  final VoidCallback? onErneut;
  final Widget? navigation;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.artikelTitel)),
      bottomNavigationBar: navigation,
      body: _inhalt(context, t),
    );
  }

  Widget _inhalt(BuildContext context, Texte t) {
    if (fehler) return FehlerZustand(onErneut: onErneut);
    final liste = artikel;
    if (liste == null) return const Center(child: CircularProgressIndicator());
    if (liste.isEmpty) {
      return LeerZustand(symbol: Icons.shopping_basket_outlined, titel: t.leerArtikelTitel, text: t.leerArtikelText);
    }
    final nachId = {for (final k in kategorien) k.id: k};
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: Abstand.x2),
      itemCount: liste.length,
      separatorBuilder: (context, i) => const Divider(height: 1, indent: Abstand.x4, endIndent: Abstand.x4),
      itemBuilder: (context, i) {
        final a = liste[i];
        return ArtikelZeile(
          key: ValueKey(a.schluessel),
          artikel: a,
          kategorie: kategorieText(t, a.kategorieId == null ? null : nachId[a.kategorieId]),
          onTap: onArtikel == null ? null : () => onArtikel!(a.schluessel),
        );
      },
    );
  }
}

/// Artikel mit Datenbank.
class ArtikelScreen extends StatefulWidget {
  const ArtikelScreen({super.key, required this.db, this.onArtikel, this.navigation});

  final BelegDatenbank db;
  final ValueChanged<String>? onArtikel;
  final Widget? navigation;

  @override
  State<ArtikelScreen> createState() => _ArtikelScreenState();
}

class _ArtikelScreenState extends State<ArtikelScreen> {
  late Stream<List<ArtikelUebersicht>> _artikel = widget.db.beobachteArtikel();
  late final Future<List<Kategorie>> _kategorien = widget.db.kategorien();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Kategorie>>(
      future: _kategorien,
      builder: (context, kat) => StreamBuilder<List<ArtikelUebersicht>>(
        stream: _artikel,
        builder: (context, snap) => ArtikelAnsicht(
          artikel: kat.hasData ? snap.data : null,
          kategorien: kat.data ?? const [],
          fehler: snap.hasError || kat.hasError,
          onArtikel: widget.onArtikel,
          navigation: widget.navigation,
          onErneut: () => setState(() => _artikel = widget.db.beobachteArtikel()),
        ),
      ),
    );
  }
}
