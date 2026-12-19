import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

import 'document.dart';
import 'model_source.dart';

Future<DocumentFile?> selectDocument() async {
  if (Platform.isAndroid) {
    final file = await pickModel();
    if (file == null) return null;
    try {
      return await DocumentFile.read(file.name, file.size, file.bytes);
    } finally {
      await closeSource();
    }
  }
  final file = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(extensions: ['txt', 'jpg', 'jpeg', 'png', 'pdf']),
    ],
  );
  if (file == null) return null;
  return DocumentFile.read(file.name, await file.length(), file.openRead());
}

typedef PageText = ({String text, int pages});

Future<PageText> readPage(DocumentFile file, int index, bool hindi) async {
  if (file.extension == 'txt') return (text: file.decodeText(), pages: 1);
  final response = await const MethodChannel('helpmate/document')
      .invokeMapMethod<String, dynamic>('read', {
        'bytes': file.bytes,
        'pdf': file.pdf,
        'index': index,
        'hindi': hindi,
      });
  final text = (response!['text'] as String).trim();
  if (text.length > maxCharacters) throw DocumentIssue.tooLong;
  return (text: text, pages: response['pages'] as int);
}
