// Dateien mit anderen Apps austauschen: Teilen (Export, Feedback) und eine
// ZIP-Datei wählen (Import). In Tests eine Attrappe.

import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

abstract interface class DateiAustausch {
  /// Bietet [inhalt] als Datei [name] zum Teilen an (Android-Teilen-Menü).
  Future<void> teile(Uint8List inhalt, String name);

  /// Lässt eine ZIP-Datei wählen; `null`, wenn abgebrochen.
  Future<Uint8List?> waehleZip();
}

class SystemAustausch implements DateiAustausch {
  const SystemAustausch();

  @override
  Future<void> teile(Uint8List inhalt, String name) async {
    final ordner = Directory(p.join((await getTemporaryDirectory()).path, 'teilen'));
    await ordner.create(recursive: true);
    final datei = File(p.join(ordner.path, name));
    await datei.writeAsBytes(inhalt, flush: true);
    await SharePlus.instance.share(ShareParams(files: [XFile(datei.path, mimeType: 'application/zip')]));
  }

  @override
  Future<Uint8List?> waehleZip() async {
    final dateien = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['zip']);
    if (dateien.isEmpty) return null;
    return dateien.first.xFile.readAsBytes();
  }
}
