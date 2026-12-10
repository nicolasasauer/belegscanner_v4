// Ablage der Originale im offenen Ordner (MediaStore, Pictures/Belegscanner).
// Die Bytes werden unverändert kopiert; die App liest nur ihre Arbeitskopie.

import 'package:flutter/services.dart';

abstract interface class OriginalAblage {
  /// Legt die Datei [pfad] unverändert unter [name] ab und liefert die URI.
  Future<String> speichere(String pfad, {required String name, required String mime});
}

/// Android: MediaStore über den Kanal `de.belegscanner/ablage`
/// (MainActivity.kt).
class MediaStoreAblage implements OriginalAblage {
  const MediaStoreAblage();

  static const _kanal = MethodChannel('de.belegscanner/ablage');

  @override
  Future<String> speichere(String pfad, {required String name, required String mime}) async {
    final uri = await _kanal.invokeMethod<String>('speichereOriginal', {'pfad': pfad, 'name': name, 'mime': mime});
    if (uri == null) throw StateError('MediaStore lieferte keine URI');
    return uri;
  }
}
