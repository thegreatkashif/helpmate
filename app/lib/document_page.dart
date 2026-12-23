import 'studio.dart';

import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'device.dart';
import 'document.dart';
import 'document_source.dart';
import 'explanation.dart';
import 'l10n/app_localizations.dart';
import 'model_page.dart';
import 'model_store.dart';
import 'theme.dart';
import 'speech_page.dart';

class DocumentPage extends StatefulWidget {
  const DocumentPage({
    super.key,
    this.pick = selectDocument,
    this.read = readPage,
  });
  final Future<DocumentFile?> Function() pick;
  final Future<PageText> Function(DocumentFile, int, bool) read;
  @override
  State<DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends State<DocumentPage> {
  final editor = TextEditingController();
  final scroll = ScrollController();
  DocumentFile? pdf;
  final edits = <int, String>{};
  int page = 0, pages = 1;
  bool reading = false;
  String? error;
  Highlights? result;
  AppLocalizations get t => AppLocalizations.of(context)!;

  @override
  void dispose() {
    editor.dispose();
    scroll.dispose();
    super.dispose();
  }

  void show(Highlights? value) {
    FocusScope.of(context).unfocus();
    setState(() {
      result = value;
      error = null;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void replace(
    String text, {
    DocumentFile? source,
    int index = 0,
    int count = 1,
  }) {
    if (source == null || !identical(source, pdf)) edits.clear();
    editor.text = edits[index] ?? text;
    pdf = source;
    pages = count;
    page = index;
    show(null);
  }

  Future<void> load([int? index]) async {
    if (reading) return;
    FocusScope.of(context).unfocus();
    final hindi = t.localeName == 'hi';
    setState(() {
      reading = true;
      error = null;
    });
    try {
      final input = index == null ? await widget.pick() : pdf;
      if (input == null || !mounted) return;
      final data = edits.containsKey(index)
          ? (text: edits[index]!, pages: pages)
          : await widget.read(input, index ?? 0, hindi);
      if (!mounted) return;
      replace(
        data.text,
        source: input.pdf ? input : null,
        index: index ?? 0,
        count: data.pages,
      );
      if (editor.text.isEmpty) error = t.emptyDoc;
    } catch (e) {
      if (mounted) {
        error = switch (e) {
          DocumentIssue.size || DocumentIssue.tooLong => t.largeDoc,
          DocumentIssue.empty => t.emptyDoc,
          _ => t.readError,
        };
      }
    } finally {
      if (mounted) setState(() => reading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = result;
    final body = summary == null
        ? buildEditor()
        : _Results(summary, () => show(null));
    return PopScope(
      canPop: !reading && summary == null,
      onPopInvokedWithResult: (done, _) {
        if (!done && summary != null) show(null);
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            controller: scroll,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    BrandBar(
                      back: reading ? null : () => Navigator.maybePop(context),
                      trailing: const Icon(Icons.shield_outlined, color: mint),
                    ),
                    LayoutBuilder(
                      builder: (context, box) {
                        final wide =
                            box.maxWidth >= 800 &&
                            MediaQuery.textScalerOf(context).scale(16) <= 23;
                        final intro = Column(
                          spacing: 8,
                          children: [
                            if (wide) const Orbit(compact: true),
                            Heading(summary == null ? t.paper : t.highlights),
                            Text(
                              summary == null ? t.formats : t.sourceOnly,
                              style: sub,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                        return wide
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 2, child: intro),
                                  const SizedBox(width: 38),
                                  Expanded(flex: 3, child: body),
                                ],
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 20,
                                children: [intro, body],
                              );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildEditor() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (reading) ...[
        const LinearProgressIndicator(),
        Semantics(liveRegion: true, child: Text(t.reading, style: strong)),
      ] else ...[
        ValueListenableBuilder(
          valueListenable: editor,
          builder: (context, value, child) {
            if (value.text.isNotEmpty || pdf != null) {
              return Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (pages > 1)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: t.prevPage,
                          onPressed: page == 0 ? null : () => load(page - 1),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Flexible(child: Text(t.pageCount(page + 1, pages))),
                        IconButton(
                          tooltip: t.nextPage,
                          onPressed: page + 1 == pages
                              ? null
                              : () => load(page + 1),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                  TextButton.icon(
                    onPressed: () => replace(''),
                    icon: const Icon(Icons.close),
                    label: Text(t.clearDoc),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: load,
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(t.openDoc),
                ),
                TextButton(
                  onPressed: () => replace(t.sampleText),
                  child: Text(t.example),
                ),
              ],
            );
          },
        ),
        TextField(
          controller: editor,
          minLines: 6,
          maxLines: 12,
          maxLength: maxCharacters,
          enableSuggestions: false,
          autocorrect: false,
          keyboardType: TextInputType.multiline,
          style: const TextStyle(fontSize: 17, height: 1.55),
          onChanged: (value) {
            if (pdf != null) edits[page] = value;
            if (error != null) setState(() => error = null);
          },
          decoration: InputDecoration(
            hintText: t.pasteHint,
            hintMaxLines: 5,
            filled: true,
            fillColor: surface,
            contentPadding: const EdgeInsets.all(18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ValueListenableBuilder(
          valueListenable: editor,
          builder: (context, value, child) {
            if (value.text.trim().isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Studio(initial: value.text),
                    ),
                  ),
                  icon: const Icon(Icons.auto_fix_high_rounded),
                  label: Text(t.openStudio),
                ),
                Text(t.review, style: sub),
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => SpeechPage(initial: value.text),
                    ),
                  ),
                  icon: const Icon(Icons.volume_up),
                  label: Text(t.readAloud),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (value.text.length > maxCharacters) {
                      setState(() => error = t.largeDoc);
                      return;
                    }
                    show(Highlights.from(value.text));
                  },
                  icon: const Icon(Icons.auto_awesome),
                  label: Text(t.readNow),
                ),
              ],
            );
          },
        ),
      ],
    ],
  );
}

class _Results extends StatelessWidget {
  const _Results(this.data, this.edit);
  final Highlights data;
  final VoidCallback edit;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final actions = data.actions.toSet();
    final numbers = data.figures
        .where((line) => !actions.contains(line))
        .toList();
    final other = data.keyLines
        .where((line) => !actions.contains(line) && !numbers.contains(line))
        .toList();
    final sections = [
      (t.keyLines, other, Icons.notes_rounded, mint),
      (t.actionsFound, actions.toList(), Icons.task_alt_rounded, lilac),
      (
        t.figures,
        numbers,
        Icons.calendar_month_rounded,
        const Color(0xffffcc89),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        _LocalExplanation(data.keyLines.join('\n')),
        for (final (label, lines, icon, color) in sections)
          if (lines.isNotEmpty)
            _Panel(
              label,
              icon,
              color,
              SelectableText(
                lines.join('\n\n'),
                style: const TextStyle(fontSize: 17, height: 1.5),
              ),
            ),
        OutlinedButton.icon(
          onPressed: edit,
          icon: const Icon(Icons.edit_outlined),
          label: Text(t.editDoc),
        ),
        TextButton.icon(
          onPressed: () async {
            final text = sections
                .where((s) => s.$2.isNotEmpty)
                .map((s) => [s.$1, ...s.$2].join('\n'))
                .join('\n\n');
            await Clipboard.setData(ClipboardData(text: text));
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(t.copied)));
            }
          },
          icon: const Icon(Icons.copy_rounded),
          label: Text(t.copyResults),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel(this.label, this.icon, this.color, this.child);
  final String label;
  final IconData icon;
  final Color color;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: surface,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(label, style: strong.copyWith(color: color)),
              ),
            ),
          ],
        ),
        child,
      ],
    ),
  );
}

class _LocalExplanation extends StatefulWidget {
  const _LocalExplanation(this.excerpts);
  final String excerpts;
  @override
  State<_LocalExplanation> createState() => _LocalExplanationState();
}

class _LocalExplanationState extends State<_LocalExplanation> {
  Explanation? task;
  String answer = '';
  bool missing = false, failed = false;
  @override
  void dispose() {
    task?.stop();
    super.dispose();
  }

  Future<void> run() async {
    if (task != null) return;
    final job = Explanation();
    final hindi = AppLocalizations.of(context)!.localeName == 'hi';
    setState(() {
      task = job;
      missing = false;
      failed = false;
      answer = '';
    });
    try {
      final root = await getApplicationSupportDirectory();
      final store = ModelStore(Directory('${root.path}/models'));
      final model = await store.current();
      if (!mounted) return;
      if (model == null) {
        missing = true;
        return;
      }
      final profile = await readDevice();
      if (Abi.current() == Abi.androidArm ||
          model.size > profile.ramGB * 600000000) {
        throw UnsupportedError('Model exceeds local device budget');
      }
      if (!mounted || stopped) return;
      final path = '${store.directory.path}/${model.digest}.gguf';
      final text = await job
          .generate(path, widget.excerpts, hindi: hindi)
          .join();
      if (!stopped) answer = text;
      if (answer.trim().isEmpty && !stopped) failed = true;
    } catch (_) {
      failed = !stopped;
    } finally {
      if (mounted) {
        if (missing || failed) {
          answer = Highlights.from(widget.excerpts).explain('');
        }
        setState(() {
          task = null;
          stopped = false;
        });
      }
    }
  }

  bool stopped = false;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return _Panel(
      t.aiTitle,
      Icons.auto_awesome_rounded,
      mint,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (answer.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => SpeechPage(initial: answer),
                ),
              ),
              icon: const Icon(Icons.volume_up),
              label: Text(t.readAloud),
            ),
          if (answer.isNotEmpty)
            SelectableText(
              answer,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),
          if (task != null && answer.isEmpty) ...[
            const LinearProgressIndicator(),
            Text(t.thinking),
          ],
          Text(
            missing
                ? t.noAI
                : failed
                ? t.aiError
                : t.aiHint,
            style: sub,
          ),
          if (task != null)
            OutlinedButton(
              onPressed: stopped
                  ? null
                  : () {
                      setState(() => stopped = true);
                      task?.stop();
                    },
              child: Text(t.stopAI),
            )
          else if (missing)
            FilledButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const ModelPage()),
                );
                if (mounted) {
                  setState(() {
                    missing = false;
                    answer = '';
                  });
                }
              },
              child: Text(t.manage),
            )
          else if (answer.isEmpty || failed)
            FilledButton(onPressed: run, child: Text(t.explainNow)),
        ],
      ),
    );
  }
}
