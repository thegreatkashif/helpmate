import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/doctor.dart';

void main() {
  final catalog = ModelRecommender(
    File('assets/models.json').readAsStringSync(),
  );
  String check(double ram, [double free = 10, String lang = 'en']) =>
      catalog.explain(
        (ramGB: ram, freeGB: free, cores: 4, abi: 'arm64', platform: 'android'),
        lang,
        unknown: '?',
        space: 'full',
        fit: (s) => s,
      );
  for (final (ram, size) in [
    (0.0, '?'),
    (2.99, 'Lite'),
    (3.0, '~1B'),
    (3.99, '~1B'),
    (4.0, '1.5–3B'),
    (5.99, '1.5–3B'),
    (6.0, '3–4B'),
    (7.99, '3–4B'),
    (8.0, 'up to 7B'),
    (32.0, 'up to 7B'),
  ]) {
    test('RAM $ram', () => expect(check(ram), size));
  }
  test('disk boundaries and fallback', () {
    expect(check(8, 0), 'full');
    expect(check(8, 1, 'hi'), 'लाइट');
    expect(check(8, 2), '~1B');
    expect(check(8, 3), '1.5–3B');
    expect(check(8, 4), '3–4B');
    expect(check(8, 6), 'up to 7B');
    expect(check(8, -1), '?');
    expect(check(double.nan), '?');
    expect(check(8, double.infinity), '?');
  });
}
