import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'device.dart';
import 'l10n/app_localizations.dart';
import 'model_source.dart';
import 'model_store.dart';
import 'starter_model.dart';

class ModelPage extends StatefulWidget {
  const ModelPage({super.key, this.store});
  final ModelStore? store;
  @override
  State<ModelPage> createState() => _ModelPageState();
}

class _ModelPageState extends State<ModelPage> {
  final hash = TextEditingController();
  ModelStore? store;
  StarterModel? transfer;
  InstalledModel? model;
  bool busy = true, cancelled = false;
  double? progress;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    cancelled = true;
    transfer?.cancel();
    hash.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final db =
          widget.store ??
          ModelStore(
            Directory(
              '${(await getApplicationSupportDirectory()).path}/models',
            ),
          );
      model = await db.current();
      store = db;
    } on Exception {
      store = null;
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _change(AppLocalizations t, {bool download = false}) async {
    final current = model;
    final expected = download ? StarterModel.digest : hash.text.trim();
    if (current == null &&
        expected.isNotEmpty &&
        !RegExp(r'^[0-9a-fA-F]{64}$').hasMatch(expected)) {
      setState(() => error = t.hashHint);
      return;
    }
    if (current != null || download) {
      final action = download ? t.downloadAction : t.removeCopy;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(action),
          content: Text(download ? t.downloadPrompt : t.removePrompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() {
      busy = true;
      cancelled = false;
      error = null;
      progress = download ? 0 : null;
    });
    try {
      if (current != null) {
        await store!.remove(current);
        model = null;
      } else {
        if (download) transfer = StarterModel();
        final ModelSource? source = download
            ? (
                name: StarterModel.name,
                size: StarterModel.size,
                bytes: transfer!.download(),
              )
            : await pickModel();
        if (source == null) return;
        try {
          final device = await readDevice();
          model = await store!.install(
            name: source.name,
            size: source.size,
            available: (device.freeGB * 1e9).floor(),
            bytes: source.bytes,
            expectedHash: expected,
            cancelled: () => cancelled,
            progress: (value) {
              if (mounted &&
                  (progress == null ||
                      value - progress! >= .005 ||
                      value == 1)) {
                setState(() => progress = value);
              }
            },
          );
          if (mounted) hash.clear();
        } finally {
          if (!download) await closeSource();
        }
      }
    } on InstallIssue catch (e) {
      error = switch (e) {
        InstallIssue.storage => t.lowSpace,
        InstallIssue.invalid => t.badFile,
        InstallIssue.checksum => t.mismatch,
        InstallIssue.cancelled => null,
        InstallIssue.busy => t.fileError,
      };
    } on Exception {
      error = download ? t.downloadError : t.fileError;
    } finally {
      transfer = null;
      if (cancelled) error = null;
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(t.models)),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [
                    Icon(
                      Icons.storage_rounded,
                      size: 58,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Text(t.importHint, style: const TextStyle(fontSize: 18)),
                    if (busy) ...[
                      LinearProgressIndicator(value: progress),
                      if (progress != null) ...[
                        Text('${(progress! * 100).floor()}%'),
                        OutlinedButton(
                          onPressed: cancelled
                              ? null
                              : () {
                                  transfer?.cancel();
                                  setState(() => cancelled = true);
                                },
                          child: Text(t.cancel),
                        ),
                      ],
                    ] else if (store == null) ...[
                      Text(t.fileError),
                      FilledButton(
                        onPressed: () {
                          setState(() => busy = true);
                          _load();
                        },
                        child: Text(t.retry),
                      ),
                    ] else ...[
                      if (model case final m?) ...[
                        if (m.digest == StarterModel.digest)
                          const Text('SmolLM2 135M Instruct · Q4_K_M'),
                        Text(
                          '${t.installed} • ${(m.size / 1e6).toStringAsFixed(2)} MB',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        SelectableText('SHA-256\n${m.digest}'),
                      ] else ...[
                        Text(t.emptyModel),
                        FilledButton.icon(
                          onPressed: () => _change(t, download: true),
                          icon: const Icon(Icons.download),
                          label: Text(t.downloadModel),
                        ),
                        const Divider(),
                        Text(t.offlineFile),
                        TextField(
                          controller: hash,
                          autocorrect: false,
                          enableSuggestions: false,
                          decoration: InputDecoration(
                            border: const OutlineInputBorder(),
                            labelText: t.hashLabel,
                            helperText: t.hashHint,
                            helperMaxLines: 4,
                          ),
                        ),
                      ],
                      if (error != null)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      FilledButton(
                        onPressed: () => _change(t),
                        child: Text(
                          model == null ? t.chooseFile : t.removeCopy,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
