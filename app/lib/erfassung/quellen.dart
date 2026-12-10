// Bildquellen: ML Kit Document Scanner (Serie, mehrseitig), Galerie mit
// Mehrfachauswahl und das Teilen-Ziel.

import 'dart:async';

import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Liefert Belege als Listen von Seiten (Bildpfade).
abstract interface class BildQuelle {
  Future<List<List<String>>> hole();
}

/// Document Scanner von ML Kit (Kanten, Entzerren, Flecken entfernen). Ein
/// Scan ist ein Beleg mit bis zu [seitenGrenze] Seiten. Im Serienmodus öffnet
/// sich der Scanner nach jedem Beleg erneut, bis abgebrochen wird.
class ScannerQuelle implements BildQuelle {
  const ScannerQuelle({this.serie = true, this.seitenGrenze = 10, this.maxBelege = 50});

  final bool serie;
  final int seitenGrenze;
  final int maxBelege;

  @override
  Future<List<List<String>>> hole() async {
    final belege = <List<String>>[];
    final scanner = DocumentScanner(
      options: DocumentScannerOptions(
        documentFormats: const {DocumentFormat.jpeg},
        mode: ScannerMode.full,
        pageLimit: seitenGrenze,
        isGalleryImport: true,
      ),
    );
    try {
      while (belege.length < maxBelege) {
        final DocumentScanningResult ergebnis;
        try {
          ergebnis = await scanner.scanDocument();
        } catch (_) {
          // Abbruch durch den Nutzer beendet die Serie.
          break;
        }
        final bilder = ergebnis.images ?? const <String>[];
        if (bilder.isEmpty) break;
        belege.add(bilder);
        if (!serie) break;
      }
    } finally {
      await scanner.close();
    }
    return belege;
  }
}

/// Galerie mit Mehrfachauswahl: jedes Bild ist ein Beleg mit einer Seite.
class GalerieQuelle implements BildQuelle {
  GalerieQuelle({ImagePicker? picker}) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;

  @override
  Future<List<List<String>>> hole() async {
    final bilder = await _picker.pickMultiImage(requestFullMetadata: false);
    return [
      for (final b in bilder) [b.path],
    ];
  }
}

/// Teilen-Ziel: Bilder, die andere Apps an den Belegscanner schicken. Jedes
/// Bild ist ein Beleg.
class TeilenZiel {
  TeilenZiel({ReceiveSharingIntent? intent}) : _intent = intent ?? ReceiveSharingIntent.instance;
  final ReceiveSharingIntent _intent;

  List<List<String>> _belege(List<SharedMediaFile> dateien) => [
    for (final d in dateien)
      if (d.type == SharedMediaType.image) [d.path],
  ];

  /// Bilder, mit denen die App gestartet wurde.
  Future<List<List<String>>> beimStart() async {
    final dateien = await _intent.getInitialMedia();
    await _intent.reset();
    return _belege(dateien);
  }

  /// Bilder, die geteilt werden, während die App läuft.
  Stream<List<List<String>>> laufend() => _intent.getMediaStream().map(_belege).where((b) => b.isNotEmpty);
}
