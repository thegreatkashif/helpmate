import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

typedef ModelSource = ({String name, int size, Stream<List<int>> bytes});

const _channel = MethodChannel('helpmate/stream');

Stream<List<int>> _readAndroid() async* {
  while (true) {
    final bytes = await _channel.invokeMethod<Uint8List>('read');
    if (bytes == null) return;
    yield bytes;
  }
}

Future<void> closeSource() async {
  if (Platform.isAndroid) await _channel.invokeMethod<void>('close');
}

Future<ModelSource?> pickModel() async {
  if (Platform.isAndroid) {
    final info = await const MethodChannel('helpmate/picker')
        .invokeMapMethod<String, dynamic>('pick');
    if (info == null) return null;
    return (
      name: info['name'] as String,
      size: info['size'] as int,
      bytes: _readAndroid(),
    );
  }
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(label: 'GGUF', extensions: ['gguf']),
    ],
  );
  if (file == null) return null;
  return (name: file.name, size: await file.length(), bytes: file.openRead());
}
