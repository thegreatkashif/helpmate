import 'dart:io';

import 'package:llamadart/llamadart.dart';

import 'document.dart';

/// One short, stateless request. Never resolves a network model source.
class Explanation {
  LlamaEngine? _engine;
  bool _stopped = false;

  void stop() {
    _stopped = true;
    _engine?.cancelGeneration();
  }

  Stream<String> generate(
    String path,
    String excerpts, {
    required bool hindi,
  }) async* {
    if (_stopped) return;
    final threads = (Platform.numberOfProcessors - 1).clamp(1, 4);
    final engine = await LlamaEngine.load(
      LlamaModel(ModelSource.path(path)),
      params: ModelParams(
        contextSize: 2048,
        device: ComputeDevice.cpu,
        numberOfThreads: threads,
        numberOfThreadsBatch: threads,
      ),
    );
    _engine = engine;
    try {
      if (_stopped) return;
      final data = Highlights.from(excerpts);
      final choices = data.keyLines;
      // Keep the prompt bounded, even for pages with no sentence breaks.
      final input = [
        for (final (i, line) in choices.indexed)
          '${i + 1}. ${String.fromCharCodes(line.runes.take(160))}',
      ].join('\n').replaceAll(RegExp(r'[<>]'), ' ');
      final tokens = await engine.tokenize(input);
      final limited = tokens.length > 1400
          ? await engine.detokenize(tokens.take(1400).toList())
          : input;
      if (_stopped) return;
      final messages = [
        LlamaChatMessage.fromText(
          role: LlamaChatRole.user,
          text: hindi
              ? 'सबसे अहम बात या आखिरी तारीख किस पंक्ति में है? केवल पंक्ति का अंक दें।\n$limited'
              : 'Which line gives the main information or deadline? '
                    'Return only its number.\n$limited',
        ),
      ];
      final choice = await engine
          .create(
            messages,
            enableThinking: false,
            params: GenerationParams(
              maxTokens: 4,
              temp: 0,
              grammar: 'root ::= [1-${choices.length}]',
            ),
          )
          .text();
      if (!_stopped) yield data.explain(choice);
    } finally {
      _engine = null;
      await engine.dispose();
    }
  }
}
