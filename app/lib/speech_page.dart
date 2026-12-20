import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'l10n/app_localizations.dart';
import 'theme.dart';

List<String> speechParts(String text) {
  final parts = <String>[];
  var rest = text.trim();
  while (rest.length > 1800) {
    var end = rest.lastIndexOf(RegExp(r'\s'), 1800);
    if (end <= 0) end = 1800;
    if (rest.codeUnitAt(end - 1) >> 10 == 54) end--;
    parts.add(rest.substring(0, end));
    rest = rest.substring(end).trimLeft();
  }
  if (rest.isNotEmpty) parts.add(rest);
  return parts;
}

class SpeechPage extends StatefulWidget {
  const SpeechPage({super.key, this.initial = ''});
  final String initial;
  @override
  State<SpeechPage> createState() => _SpeechPageState();
}

class _SpeechPageState extends State<SpeechPage> {
  late final text = TextEditingController(text: widget.initial);
  final voice = FlutterTts();
  final mic = SpeechToText();
  double rate = 1;
  String mode = '';
  String? error;
  int generation = 0;
  bool get busy => mode.isNotEmpty;
  AppLocalizations get t => AppLocalizations.of(context)!;
  void finish([String? message]) {
    if (mounted) {
      setState(() {
        mode = '';
        error = message;
      });
    }
  }

  Future<void> stop() async {
    generation++;
    final previous = mode;
    finish();
    if (previous == 'mic') {
      await mic.cancel();
    } else {
      await voice.stop();
    }
  }

  @override
  void dispose() {
    generation++;
    if (mode == 'mic') mic.cancel();
    if (mode == 'play') voice.stop();
    text.dispose();
    super.dispose();
  }

  Future<void> play() async {
    final id = ++generation;
    final language = t.localeName;
    final message = t.voiceError;
    setState(() {
      mode = 'play';
      error = null;
    });
    try {
      final voices = await voice.getVoices as List;
      final selected = voices.firstWhere(
        (v) =>
            v['locale'].toString().toLowerCase().startsWith(language) &&
            (!Platform.isAndroid || v['network_required'] == '0'),
      );
      if (id != generation) return;
      final ok = await voice.setVoice({
        'name': selected['name'] as String,
        'locale': selected['locale'] as String,
      });
      if (ok == 0 || ok == false) throw StateError('voice');
      await voice.setSpeechRate(rate * .5);
      await voice.awaitSpeakCompletion(true);
      if (id != generation) return;
      for (final part in speechParts(text.text)) {
        if (id != generation) return;
        final result = await voice.speak(part);
        if (result == 0) throw StateError('speech');
      }
      if (id == generation) finish();
    } catch (_) {
      if (id == generation) finish(message);
    }
  }

  Future<void> listen() async {
    final id = ++generation;
    final message = t.micError;
    final locale = t.localeName == 'hi' ? 'hi_IN' : 'en_US';
    final prefix = text.text.trim();
    setState(() {
      mode = 'mic';
      error = null;
    });
    try {
      if (Platform.isAndroid &&
          await const MethodChannel('helpmate/device')
                  .invokeMethod<bool>('offlineSpeech') !=
              true) {
        throw StateError('offline');
      }
      if (!mounted || generation != id) return;
      final ready = await mic.initialize(
        onError: (_) {
          if (mode == 'mic') finish(message);
        },
        onStatus: (status) {
          if (status == 'done' && mode == 'mic') finish();
        },
      );
      if (!ready) throw StateError('microphone');
      if (!mounted || generation != id) return;
      await mic.listen(
        listenOptions: SpeechListenOptions(
          localeId: locale,
          onDevice: true,
          cancelOnError: true,
        ),
        onResult: (r) {
          if (generation != id || !mounted) return;
          text.text = [
            if (prefix.isNotEmpty) prefix,
            r.recognizedWords,
          ].join(' ');
          if (r.finalResult) finish();
        },
      );
    } catch (_) {
      if (id == generation) finish(message);
    }
  }

  @override
  Widget build(BuildContext context) => AdaptivePage(
    header: BrandBar(back: () => Navigator.pop(context)),
    intro: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        const Orbit(compact: true),
        Heading(t.speak),
        Text(t.speechHint, style: sub, textAlign: TextAlign.center),
      ],
    ),
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        TextField(
          controller: text,
          minLines: 4,
          maxLines: 9,
          readOnly: busy,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            hintText: t.speechText,
            hintMaxLines: 4,
            filled: true,
            fillColor: surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        if (busy) ...[
          const LinearProgressIndicator(),
          Semantics(
            liveRegion: true,
            child: Text(mode == 'mic' ? t.listening : t.playing, style: strong),
          ),
          FilledButton.icon(
            onPressed: stop,
            icon: const Icon(Icons.stop_rounded),
            label: Text(t.stopAI),
          ),
        ] else ...[
          Row(
            children: [
              Text('${rate.toStringAsFixed(1)}×', style: strong),
              Expanded(
                child: Slider(
                  value: rate,
                  min: .6,
                  max: 1.6,
                  divisions: 10,
                  label: '${rate.toStringAsFixed(1)}×',
                  onChanged: (v) => setState(() => rate = v),
                ),
              ),
            ],
          ),
          ValueListenableBuilder(
            valueListenable: text,
            builder: (_, v, child) => FilledButton.icon(
              onPressed: v.text.trim().isEmpty ? null : play,
              icon: const Icon(Icons.volume_up_rounded),
              label: Text(t.readAloud),
            ),
          ),
          OutlinedButton.icon(
            onPressed: listen,
            icon: const Icon(Icons.mic_rounded),
            label: Text(t.dictate),
          ),
          if (error != null)
            Semantics(liveRegion: true, child: Text(error!, style: sub)),
        ],
      ],
    ),
  );
}
