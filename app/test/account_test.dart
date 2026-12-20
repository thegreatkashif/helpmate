import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/account.dart';

void main() {
  test('only saved opt-in dates trigger a new daily report', () {
    const date = '2026-12-20';
    for (final state in [
      'off',
      'pending',
      'clearing',
      'enabling',
      '',
      date,
      'unknown',
    ]) {
      expect(Registration.shouldReport(state, date), isFalse);
    }
    expect(Registration.shouldReport('2026-12-19', date), isTrue);
  });
  test('reject malformed keys before sending any requests', () async {
    expect(Registration.validKey('a' * 64), isTrue);
    for (final key in ['x' * 64, 'a' * 63, 'A' * 64, 'a' * 65, 'abc\n']) {
      expect(Registration.validKey(key), isFalse);
      await expectLater(
        Registration.request('POST', key, 'verify'),
        throwsFormatException,
      );
    }
  });
}
