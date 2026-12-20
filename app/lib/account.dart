import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'theme.dart';

class Registration {
  static const storage = FlutterSecureStorage();
  static const key = 'registration-v1';
  static bool busy = false;
  static String get today =>
      DateTime.now().toUtc().toIso8601String().split('T').first;
  static Future<void> request(
    String method,
    String secret, [
    String? activity,
  ]) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.openUrl(
        method,
        Uri.https('helpmate-accounts-k19.netlify.app', '/account'),
      );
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

  static Future<void> update(String action) async {
    if (busy) throw StateError('busy');
    busy = true;
    try {
      final record = await storage.read(key: key);
      final fields = record?.split(':');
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
          (action == 'launch' &&
              fields.last != 'off' &&
              fields.last != 'pending' &&
              fields.last != 'clearing' &&
              fields.last != today)) {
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

  Future<void> refresh([String? action]) async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      if (action != null) await Registration.update(action);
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
            if (failed || unavailable) Text(t.accountError),
            if (!unavailable) ...[
              if (!enrolled)
                FilledButton(
                  onPressed: () => refresh(state == null ? 'join' : 'retry'),
                  child: Text(t.registerDevice),
                )
              else ...[
                Text(t.registered, style: strong),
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
