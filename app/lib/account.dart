import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'theme.dart';

class Registration {
  static const storage = FlutterSecureStorage();
  static const staging = bool.fromEnvironment('HELPMATE_STAGING');
  static const host = staging
      ? 'helpmate-staging-k19.netlify.app'
      : 'helpmate-accounts-k19.netlify.app';
  static const key = staging ? 'registration-staging-v1' : 'registration-v1';
  static bool validKey(String value) =>
      RegExp(r'^[a-f0-9]{64}$').hasMatch(value);
  static bool shouldReport(String state, String now) =>
      RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(state) && state != now;
  static bool busy = false;
  static String get today =>
      DateTime.now().toUtc().toIso8601String().split('T').first;
  static Future<void> request(
    String method,
    String secret, [
    String? activity,
  ]) async {
    if (!validKey(secret)) throw const FormatException();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.openUrl(method, Uri.https(host, '/account'));
      req.followRedirects = false;
      req.headers.set('Authorization', 'Bearer $secret');
      if (activity != null) req.headers.set('X-Activity', activity);
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 204) {
        throw const HttpException('Registration unavailable');
      }
    } finally {
      client.close(force: true);
    }
  }

  static Future<void> update(String action, [String? recovery]) async {
    if (busy) throw StateError('busy');
    busy = true;
    try {
      final record = await storage.read(key: key);
      final fields = record?.split(':');
      if (action == 'restore') {
        if (record != null || recovery == null || !validKey(recovery)) {
          throw const FormatException();
        }
        await request('POST', recovery, 'off');
        await storage.write(key: key, value: '$recovery:off');
        return;
      }
      if (action == 'join') {
        if (record != null) return;
        final rng = Random.secure();
        final token = List.generate(
          32,
          (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
        ).join();
        await storage.write(key: key, value: '$token:pending');
        await request('PUT', token);
        await storage.write(key: key, value: '$token:off');
        return;
      }
      if (fields == null) return;
      final token = fields.first;
      if (action == 'retry') {
        await request('PUT', token);
        await storage.write(key: key, value: '$token:off');
      } else if (action == 'delete') {
        await request('DELETE', token);
        await storage.delete(key: key);
      } else if (action == 'off') {
        await storage.write(key: key, value: '$token:clearing');
        await request('POST', token, 'off');
        await storage.write(key: key, value: '$token:off');
      } else if (action == 'on' ||
          (action == 'launch' && shouldReport(fields.last, today))) {
        if (action == 'on') {
          // A timeout can follow a committed write. Keep opt-out available.
          await storage.write(key: key, value: '$token:enabling');
        }
        await request('POST', token, 'on');
        await storage.write(key: key, value: '$token:$today');
      }
    } finally {
      busy = false;
    }
  }

  static Future<void> launch() async {
    try {
      await update('launch');
    } catch (_) {
      /* Offline launch must always work. */
    }
  }
}

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool loading = true, failed = false, unavailable = false;
  String? state;
  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh([String? action, String? recovery]) async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      if (action != null) await Registration.update(action, recovery);
    } catch (_) {
      failed = true;
    }
    try {
      state = (await Registration.storage.read(key: Registration.key))
          ?.split(':')
          .last;
      unavailable = false;
    } catch (_) {
      unavailable = true;
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> recoveryDialog(bool restore) async {
    final t = AppLocalizations.of(context)!;
    String? saved;
    if (!restore) {
      try {
        saved = (await Registration.storage.read(key: Registration.key))
            ?.split(':')
            .first;
        if (saved == null || !Registration.validKey(saved)) {
          throw const FormatException();
        }
      } catch (_) {
        if (mounted) setState(() => failed = true);
        return;
      }
    }
    if (!mounted) return;
    final form = GlobalKey<FormState>();
    var value = '';
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(restore ? t.restoreKey : t.showKey),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.keyWarning),
            const SizedBox(height: 16),
            if (restore)
              Form(
                key: form,
                child: TextFormField(
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  maxLength: 64,
                  decoration: InputDecoration(
                    labelText: t.keyLabel,
                    errorMaxLines: 3,
                  ),
                  validator: (s) =>
                      Registration.validKey(s ?? '') ? null : t.invalidKey,
                  onChanged: (s) => value = s,
                ),
              )
            else
              SelectableText(saved!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.cancel),
          ),
          if (restore)
            FilledButton(
              onPressed: () {
                if (form.currentState!.validate()) Navigator.pop(ctx, true);
              },
              child: Text(t.restoreKey),
            ),
        ],
      ),
    );
    if (mounted && submitted == true) await refresh('restore', value);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final enrolled = state != null && state != 'pending';
    return AdaptivePage(
      header: BrandBar(back: () => Navigator.pop(context)),
      intro: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const Icon(Icons.shield_outlined, color: mint, size: 58),
          Heading(t.account),
          Text(t.accountInfo, style: sub),
          SelectableText(
            '${t.privacyLink}\nhttps://${Registration.host}/',
            style: sub,
          ),
        ],
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (loading)
            const LinearProgressIndicator()
          else ...[
            if (failed || unavailable)
              Semantics(liveRegion: true, child: Text(t.accountError)),
            if (unavailable)
              OutlinedButton(onPressed: () => refresh(), child: Text(t.retry)),
            if (!unavailable && state == null)
              OutlinedButton(
                onPressed: () => recoveryDialog(true),
                child: Text(t.restoreKey),
              ),
            if (!unavailable) ...[
              if (!enrolled)
                FilledButton(
                  onPressed: () => refresh(state == null ? 'join' : 'retry'),
                  child: Text(t.registerDevice),
                )
              else ...[
                Text(t.registered, style: strong),
                OutlinedButton(
                  onPressed: () => recoveryDialog(false),
                  child: Text(t.showKey),
                ),
                SwitchListTile(
                  title: Text(t.report),
                  subtitle: Text(t.reportInfo),
                  value: state != 'off' && state != 'clearing',
                  onChanged: state == 'clearing'
                      ? null
                      : (value) => refresh(value ? 'on' : 'off'),
                ),
                if (state == 'clearing')
                  OutlinedButton(
                    onPressed: () => refresh('off'),
                    child: Text(t.retry),
                  ),
              ],
              if (state != null)
                OutlinedButton(
                  onPressed: () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(t.deleteDevice),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(t.cancel),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: Text(t.deleteDevice),
                          ),
                        ],
                      ),
                    );
                    if (yes == true && mounted) await refresh('delete');
                  },
                  child: Text(t.deleteDevice),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
