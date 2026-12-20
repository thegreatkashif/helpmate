import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/word_export.dart';

void main() {
  test('Word export preserves Hindi and escapes markup', () {
    final zip = ZipDecoder().decodeBytes(wordLetter('नमस्ते\n<test> & \u0001'));
    expect(zip.length, 3);
    final body = utf8.decode(zip.findFile('word/document.xml')!.content);
    expect(body, contains('नमस्ते'));
    expect(body, contains('&lt;test&gt; &amp;'));
    expect(body, isNot(contains('\u0001')));
  });
}
