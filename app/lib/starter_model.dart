import 'dart:async';
import 'dart:io';

/// Only contacted when a user explicitly requests this model.
class StarterModel {
  static const name = 'SmolLM2-135M-Instruct-Q4_K_M.gguf';
  static const size = 105454432;
  static const digest =
      '2e8040ceae7815abe0dcb3540b9995eaa1fa0d2ca9e797d0a635ae4433c68c2d';
  static const url =
      'https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF/'
      'resolve/09816acd5d99df7be770d85ea30822623dab342c/$name';
  HttpClient? _client;
  bool _stopped = false;
  void cancel() {
    _stopped = true;
    _client?.close(force: true);
  }

  Stream<List<int>> download() async* {
    if (_stopped) return;
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 25);
    _client = client;
    const timeout = Duration(seconds: 45);
    try {
      var target = Uri.parse(url);
      for (var redirects = 0; redirects <= 4; redirects++) {
        final request = await client.getUrl(target).timeout(timeout);
        request.followRedirects = false;
        final response = await request.close().timeout(timeout);
        if (response.isRedirect) {
          final location = response.headers.value(HttpHeaders.locationHeader);
          if (location == null) break;
          target = target.resolve(location);
          if (target.scheme != 'https' ||
              target.userInfo.isNotEmpty ||
              target.port != 443 ||
              !(target.host == 'huggingface.co' ||
                  target.host.endsWith('.huggingface.co') ||
                  target.host.endsWith('.hf.co'))) {
            break;
          }
          continue;
        }
        if (response.statusCode != 200 ||
            (response.contentLength != -1 && response.contentLength != size)) {
          throw HttpException('Model unavailable (${response.statusCode})');
        }
        yield* response.timeout(timeout);
        return;
      }
      throw const HttpException('Unexpected model redirect');
    } finally {
      client.close(force: true);
      _client = null;
    }
  }
}
