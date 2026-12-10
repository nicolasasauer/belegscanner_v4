// Komponenten „Leerzustand“ und „Fehlerzustand“: ruhig, kurz, mit einer
// klaren Aktion. Scrollbar, damit bei großer Schrift nichts abgeschnitten
// wird.

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../l10n/generiert/texte.dart';

class _Zustand extends StatelessWidget {
  const _Zustand({required this.symbol, required this.titel, required this.text, this.aktion, this.farbe});

  final IconData symbol;
  final String titel;
  final String text;
  final Widget? aktion;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight.isFinite ? c.maxHeight : 0),
          child: Padding(
            padding: const EdgeInsets.all(Abstand.x6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(symbol, size: Hoehen.iconGross, color: farbe ?? theme.colorScheme.onSurfaceVariant),
                const SizedBox(height: Abstand.x4),
                Text(titel, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: Abstand.x2),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                if (aktion != null) ...[const SizedBox(height: Abstand.x6), aktion!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LeerZustand extends StatelessWidget {
  const LeerZustand({
    super.key,
    required this.symbol,
    required this.titel,
    required this.text,
    this.aktionText,
    this.onAktion,
  });

  final IconData symbol;
  final String titel;
  final String text;
  final String? aktionText;
  final VoidCallback? onAktion;

  @override
  Widget build(BuildContext context) => _Zustand(
    symbol: symbol,
    titel: titel,
    text: text,
    aktion: aktionText == null ? null : FilledButton(onPressed: onAktion, child: Text(aktionText!)),
  );
}

class FehlerZustand extends StatelessWidget {
  const FehlerZustand({super.key, this.text, this.onErneut});

  final String? text;
  final VoidCallback? onErneut;

  @override
  Widget build(BuildContext context) {
    final t = Texte.of(context);
    return _Zustand(
      symbol: Icons.cloud_off_outlined,
      titel: t.fehlerTitel,
      text: text ?? t.fehlerText,
      farbe: Theme.of(context).colorScheme.error,
      aktion: onErneut == null ? null : OutlinedButton(onPressed: onErneut, child: Text(t.fehlerErneut)),
    );
  }
}
