import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'document.dart' show maxCharacters;
import 'l10n/app_localizations.dart';
import 'pdf_export.dart';
import 'speech_page.dart';
import 'studio_edit.dart';
import 'theme.dart';

String cleanScan(String text) => text
    .trim()
    .replaceAll(RegExp(r'\r\n?'), '\n')
    .replaceAll(RegExp(r'[ \t]+'), ' ')
    .replaceAll(RegExp(r' *\n *'), '\n')
    .replaceAll(RegExp(r'\n{3,}'), '\n\n');

int wordCount(String text) => RegExp(r'\S+').allMatches(text).length;

class Studio extends StatefulWidget {
  const Studio({super.key, this.initial = ''});
  final String initial;
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  late final editor = TextEditingController(text: widget.initial);
  String? previous;
  bool saving = false;
  @override
  void dispose() {
    editor.dispose();
    super.dispose();
  }

  void change(String text) {
    if (text == editor.text) return;
    setState(() {
      previous = editor.text;
      editor.text = text;
    });
  }

  Future<void> findReplace() async {
    final source = editor.text;
    final t = AppLocalizations.of(context)!;
    var needle = '', replacement = '';
    final updated = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final preview = StudioReplacement(source, needle, replacement);
          return AlertDialog(
            scrollable: true,
            title: Text(t.studioFindReplace),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                TextField(
                  autofocus: true,
                  maxLength: maxCharacters,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(labelText: t.studioFind),
                  onChanged: (value) => setDialogState(() => needle = value),
                ),
                TextField(
                  maxLength: maxCharacters,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(labelText: t.studioReplace),
                  onChanged: (value) =>
                      setDialogState(() => replacement = value),
                ),
                Semantics(
                  liveRegion: true,
                  child: Text(t.studioMatches(preview.matches)),
                ),
                if (!preview.fits)
                  Semantics(
                    liveRegion: true,
                    child: Text(t.studioReplaceLimit),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(t.cancel),
              ),
              FilledButton(
                onPressed: preview.matches > 0 && preview.fits
                    ? () => Navigator.pop(context, preview.apply())
                    : null,
                child: Text(t.studioApplyReplace),
              ),
            ],
          );
        },
      ),
    );
    if (mounted && updated != null) change(updated);
  }

  Future<void> export(bool pdf) async {
    final t = AppLocalizations.of(context)!;
    final message = pdf ? t.pdfDone : t.copiedText;
    final value = editor.text;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => saving = true);
    try {
      if (pdf) {
        if (!await savePdf(value)) return;
      } else {
        await Clipboard.setData(ClipboardData(text: value));
      }
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text(t.exportFailed)));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AdaptivePage(
      header: BrandBar(back: () => Navigator.pop(context)),
      intro: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: mint.withValues(alpha: .11),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_fix_high_rounded,
              color: mint,
              size: 32,
            ),
          ),
          Heading(t.studio),
          Text(t.studioInfo, textAlign: TextAlign.center, style: sub),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: editor,
            readOnly: saving,
            maxLength: maxCharacters,
            style: const TextStyle(fontSize: 18, height: 1.55),
            minLines: 6,
            maxLines: 12,
            enableSuggestions: false,
            autocorrect: false,
            onChanged: (_) {
              if (previous != null) setState(() => previous = null);
            },
            decoration: InputDecoration(
              labelText: t.studioLabel,
              alignLabelWithHint: true,
              filled: true,
              fillColor: surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: editor,
            builder: (_, value, child) {
              final active = !saving && value.text.trim().isNotEmpty;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Text(
                    '${t.words}  ${wordCount(value.text)}',
                    style: strong.copyWith(color: mint, fontSize: 16),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        avatar: const Icon(
                          Icons.auto_fix_high_rounded,
                          size: 17,
                        ),
                        label: Text(t.clean),
                        onPressed: active
                            ? () => change(cleanScan(value.text))
                            : null,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.find_replace, size: 17),
                        label: Text(t.studioFindReplace),
                        onPressed: !saving && value.text.isNotEmpty
                            ? findReplace
                            : null,
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.undo_rounded, size: 17),
                        label: Text(t.undoClean),
                        onPressed: previous == null || saving
                            ? null
                            : () {
                                setState(() {
                                  editor.text = previous!;
                                  previous = null;
                                });
                              },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.copy_rounded, size: 17),
                        label: Text(t.copyText),
                        onPressed: active ? () => export(false) : null,
                      ),
                    ],
                  ),
                  if (saving) const LinearProgressIndicator(),
                  OutlinedButton.icon(
                    onPressed: active
                        ? () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => SpeechPage(initial: value.text),
                            ),
                          )
                        : null,
                    icon: const Icon(Icons.volume_up),
                    label: Text(t.readAloud),
                  ),
                  FilledButton.icon(
                    onPressed: active ? () => export(true) : null,
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(t.pdfSave),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
