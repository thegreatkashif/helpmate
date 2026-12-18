import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/starter_model.dart';

void main() {
  test('starter download references an immutable revision and a SHA-256', () {
    final uri = Uri.parse(StarterModel.url);
    expect(uri.scheme, 'https');
    expect(uri.host, 'huggingface.co');
    expect(uri.pathSegments.last, StarterModel.name);
    expect(uri.pathSegments[3], matches(RegExp(r'^[a-f0-9]{40}$')));
    expect(StarterModel.digest, matches(RegExp(r'^[a-f0-9]{64}$')));
  });

  test('cancelling before opening the stream skips network access', () async {
    final source = StarterModel();
    final stream = source.download();
    source.cancel();
    expect(await stream.isEmpty, isTrue);
  });
}
