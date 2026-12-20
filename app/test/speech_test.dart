import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/speech_page.dart';

void main() {
  test('Speech preserves supplementary characters at the engine limit', () {
    final source = '${"क" * 1799}🙂done';
    final parts = speechParts(source);
    expect(parts.first.length, 1799);
    expect(parts.join(), source);
    expect(speechParts('   '), isEmpty);
  });
  test('Long speech prefers word boundaries', () {
    final parts = speechParts('hello ' * 301);
    expect(parts.first.endsWith('hello'), isTrue);
    expect(parts.last, 'hello');
  });
}
