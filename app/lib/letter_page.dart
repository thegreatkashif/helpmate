import 'studio.dart';
import 'word_export.dart';
import 'play_test_store.dart';

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'letter.dart';
import 'theme.dart';

Future<bool> saveLetterText(String draft) async {
  final bytes = Uint8List.fromList(utf8.encode(draft));
  if (Platform.isAndroid) {
    return await const MethodChannel('helpmate/letter')
            .invokeMethod<bool>('saveText', bytes) ??
        false;
  }
  final location = await getSaveLocation(
    suggestedName: 'helpmate-letter.txt',
    acceptedTypeGroups: const [
      XTypeGroup(label: 'Text', extensions: ['txt']),
    ],
  );
  if (location == null) return false;
  await XFile.fromData(bytes, mimeType: 'text/plain').saveTo(location.path);
  return true;
}

class LetterPage extends StatefulWidget {
  const LetterPage({super.key, this.saveText = saveLetterText});

  final Future<bool> Function(String) saveText;

  @override
  State<LetterPage> createState() => _LetterPageState();
}

class _LetterPageState extends State<LetterPage> {
  final form = GlobalKey<FormState>();
  final recipient = TextEditingController();
  final sender = TextEditingController();
  final subject = TextEditingController();
  final details = TextEditingController();
  final draft = TextEditingController();
  LetterTemplate template = LetterTemplate.leave;
  LetterLanguage? draftLanguage;
  bool review = false;
  bool saving = false;

  AppLocalizations get t => AppLocalizations.of(context)!;
  LetterLanguage get language =>
      draftLanguage ??
      (t.localeName == 'hi' ? LetterLanguage.hindi : LetterLanguage.english);

  @override
  void dispose() {
    for (final controller in [recipient, sender, subject, details, draft]) {
      controller.dispose();
    }
    super.dispose();
  }

  void notify(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> generate() async {
    if (!form.currentState!.validate()) return;
    if (draft.text.trim().isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.letterReplace),
          content: Text(t.letterReplaceNote),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.letterGenerate),
            ),
          ],
        ),
      );
      if (!mounted || replace != true) return;
    }
    draft.text = draftLetter(
      language: language,
      template: template,
      recipient: recipient.text,
      sender: sender.text,
      subject: subject.text,
      details: details.text,
    );
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => review = true);
  }

  Future<void> copy() async {
    final success = t.letterCopied;
    final failure = t.letterCopyError;
    try {
      await Clipboard.setData(ClipboardData(text: draft.text));
      notify(success);
    } catch (_) {
      notify(failure);
    }
  }

  Future<void> save({bool word = false}) async {
    final success = t.letterSaved;
    final failure = t.letterSaveError;
    final text = draft.text;
    setState(() => saving = true);
    try {
      if (word) {
        await PlayTestStore.verify(PlayTestStore.receipt!);
        final saved = await const MethodChannel('helpmate/letter')
            .invokeMethod<bool>('saveWord', wordLetter(text));
        if (saved == true) notify(success);
      } else if (await widget.saveText(text)) {
        notify(success);
      }
    } catch (_) {
      notify(failure);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  TextFormField input(
    String key,
    String label,
    TextEditingController controller, {
    required int limit,
    bool mandatory = true,
    int lines = 1,
    String? hint,
  }) => TextFormField(
    key: ValueKey(key),
    controller: controller,
    decoration: InputDecoration(labelText: label, hintText: hint),
    minLines: lines,
    maxLines: lines == 1 ? 1 : 6,
    maxLength: limit,
    autocorrect: false,
    enableSuggestions: false,
    textInputAction: lines == 1
        ? TextInputAction.next
        : TextInputAction.newline,
    validator: mandatory
        ? (value) =>
              value == null || value.trim().isEmpty ? t.letterRequired : null
        : null,
  );

  String get detailsHint => switch (template) {
    LetterTemplate.leave => t.letterLeaveHint,
    LetterTemplate.request => t.letterRequestHint,
    LetterTemplate.complaint => t.letterComplaintHint,
    LetterTemplate.custom => t.letterCustomHint,
  };

  Widget fields() => Form(
    key: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        DropdownButtonFormField<LetterLanguage>(
          key: const ValueKey('letter-language'),
          decoration: InputDecoration(labelText: t.letterLanguage),
          initialValue: language,
          isExpanded: true,
          items: const [
            DropdownMenuItem(
              value: LetterLanguage.english,
              child: Text('English'),
            ),
            DropdownMenuItem(
              value: LetterLanguage.hindi,
              child: Text('हिन्दी'),
            ),
          ],
          onChanged: (value) => setState(() => draftLanguage = value),
        ),
        DropdownButtonFormField<LetterTemplate>(
          key: const ValueKey('letter-template'),
          decoration: InputDecoration(labelText: t.letterTemplate),
          initialValue: template,
          isExpanded: true,
          items: [
            DropdownMenuItem(
              value: LetterTemplate.leave,
              child: Text(t.letterLeave),
            ),
            DropdownMenuItem(
              value: LetterTemplate.request,
              child: Text(t.letterRequest),
            ),
            DropdownMenuItem(
              value: LetterTemplate.complaint,
              child: Text(t.letterComplaint),
            ),
            DropdownMenuItem(
              value: LetterTemplate.custom,
              child: Text(t.letterCustom),
            ),
          ],
          onChanged: (value) {
            if (value != null) setState(() => template = value);
          },
        ),
        input('letter-recipient', t.letterRecipient, recipient, limit: 100),
        input('letter-sender', t.letterSender, sender, limit: 100),
        input(
          'letter-subject',
          t.letterSubject,
          subject,
          limit: 150,
          mandatory: template == LetterTemplate.custom,
          hint: template == LetterTemplate.custom
              ? null
              : template.defaultSubject(language),
        ),
        input(
          'letter-details',
          t.letterDetails,
          details,
          limit: 3000,
          lines: 3,
          hint: detailsHint,
        ),
        FilledButton(onPressed: generate, child: Text(t.letterGenerate)),
        if (draft.text.isNotEmpty)
          OutlinedButton(
            onPressed: () => setState(() => review = true),
            child: Text(t.letterKeep),
          ),
      ],
    ),
  );

  Widget editor() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      TextField(
        key: const ValueKey('letter-draft'),
        controller: draft,
        minLines: 6,
        maxLines: 12,
        maxLength: 5000,
        autocorrect: false,
        enableSuggestions: false,
        readOnly: saving,
        decoration: InputDecoration(labelText: t.letterDraft),
      ),
      ValueListenableBuilder(
        valueListenable: draft,
        builder: (context, value, _) {
          final enabled = !saving && value.text.trim().isNotEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              FilledButton.icon(
                onPressed: enabled ? copy : null,
                icon: const Icon(Icons.copy_outlined),
                label: Text(t.letterCopy),
              ),
              OutlinedButton.icon(
                onPressed: enabled ? save : null,
                icon: const Icon(Icons.save_alt_outlined),
                label: Text(t.letterSave),
              ),
              OutlinedButton.icon(
                onPressed: enabled
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => Studio(initial: value.text),
                        ),
                      )
                    : null,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(t.openStudio),
              ),
              if (PlayTestStore.enabled && PlayTestStore.receipt != null)
                OutlinedButton(
                  onPressed: enabled ? () => save(word: true) : null,
                  child: Text(t.wordExport),
                ),
            ],
          );
        },
      ),
      TextButton(
        onPressed: saving ? null : () => setState(() => review = false),
        child: Text(t.letterEditDetails),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !review && !saving,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && review && !saving) setState(() => review = false);
    },
    child: AdaptivePage(
      key: ValueKey(review),
      header: BrandBar(
        back: () {
          if (!saving) Navigator.maybePop(context);
        },
      ),
      intro: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          const Orbit(compact: true),
          Heading(t.write),
          Text(
            review ? t.letterReview : t.letterHint,
            style: sub,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      body: review ? editor() : fields(),
    ),
  );
}
