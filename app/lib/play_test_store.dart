import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';

import 'account.dart';
import 'l10n/app_localizations.dart';

/// Internal testing only. Never enable for production or for real cards.
class PlayTestStore {
  static const product = String.fromEnvironment('PLAY_PLUS_PRODUCT');
  static bool get enabled =>
      Registration.staging && product.isNotEmpty && Platform.isAndroid;
  static final status = ValueNotifier<String>('idle');
  static PurchaseDetails? receipt;

  static Future<String> account() async {
    final state = (await Registration.storage.read(key: Registration.key))
        ?.split(':');
    if (state == null ||
        state.last == 'pending' ||
        !Registration.validKey(state.first)) {
      throw StateError('Account required');
    }
    return state.first;
  }

  static Future<void> verify(PurchaseDetails item) async {
    final secret = await account();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.postUrl(
        Uri.https(Registration.host, '/play'),
      );
      final bytes = utf8.encode(item.verificationData.serverVerificationData);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      request.contentLength = bytes.length;
      request.add(bytes);
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode != 204) throw StateError('Verification failed');
    } finally {
      client.close(force: true);
    }
  }

  static void start() {
    if (!enabled) return;
    InAppPurchase.instance.purchaseStream.listen(
      (items) async {
        for (final item in items.where((i) => i.productID == product)) {
          if (item.status == PurchaseStatus.pending) {
            status.value = 'pending';
            continue;
          }
          if (item.status != PurchaseStatus.purchased &&
              item.status != PurchaseStatus.restored) {
            status.value = 'error';
            continue;
          }
          try {
            await verify(item);
            receipt = item;
            if (item.pendingCompletePurchase) {
              await InAppPurchase.instance.completePurchase(item);
            }
            status.value = 'ready';
          } catch (_) {
            status.value = 'error';
          }
        }
      },
      onError: (Object _) {
        status.value = 'error';
      },
    );
  }

  static Future<void> run(bool restore) async {
    status.value = 'loading';
    try {
      final secret = await account();
      final play = InAppPurchase.instance;
      if (!await play.isAvailable()) throw StateError('Unavailable');
      if (restore) {
        await play.restorePurchases();
      } else {
        final query = await play.queryProductDetails({product});
        final details = query.productDetails.single;
        final param = PurchaseParam(
          productDetails: details,
          applicationUserName: sha256.convert(utf8.encode(secret)).toString(),
        );
        if (!await play.buyNonConsumable(purchaseParam: param)) {
          throw StateError('Unavailable');
        }
      }
      if (status.value == 'loading') status.value = 'idle';
    } catch (_) {
      status.value = 'error';
    }
  }
}

class PlayTestControls extends StatelessWidget {
  const PlayTestControls({super.key});
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return ValueListenableBuilder(
      valueListenable: PlayTestStore.status,
      builder: (context, state, child) {
        final busy = state == 'loading' || state == 'pending';
        return Column(
          children: [
            Text(t.playWarning),
            if (busy) const LinearProgressIndicator(),
            if (state == 'error') Text(t.playError),
            if (state == 'ready') Text(t.wordExport),
            OutlinedButton(
              onPressed: busy ? null : () => PlayTestStore.run(false),
              child: Text(t.testPlus),
            ),
            TextButton(
              onPressed: busy ? null : () => PlayTestStore.run(true),
              child: Text(t.restorePlus),
            ),
          ],
        );
      },
    );
  }
}
