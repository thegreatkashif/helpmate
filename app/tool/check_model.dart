// Explicit opt-in network test. Run from app with dart run tool/check_model.dart.
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:helpmate/model_store.dart';
import 'package:helpmate/starter_model.dart';

Future<void> main() async {
  final dir = await Directory.systemTemp.createTemp('helpmate-test-');
  try {
    final db = ModelStore(dir);
    final item = await db.install(
      name: StarterModel.name,
      size: StarterModel.size,
      available: 1000000000,
      bytes: StarterModel().download(),
      progress: (_) {},
      cancelled: () => false,
      expectedHash: StarterModel.digest,
    );
    final reopened = ModelStore(dir);
    final file = File('${dir.path}/${item.digest}.gguf');
    final checksum = await sha256.bind(file.openRead()).first;
    if (await reopened.current() != item ||
        checksum.toString() != StarterModel.digest) {
      throw StateError('Corrupt import');
    }
    await reopened.remove(item);
    if (await db.current() != null || await file.exists()) {
      throw StateError('Removal failed');
    }
    stdout.writeln(
      '${Platform.operatingSystem}: verified ${item.size} bytes, SHA-256 $checksum, reopen and removal',
    );
  } finally {
    await dir.delete(recursive: true);
  }
}
