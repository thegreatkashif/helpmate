import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/l10n/app_localizations.dart';
import 'package:helpmate/plans.dart';
import 'package:helpmate/theme.dart';
import 'package:helpmate/tier.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final source = File('config/tiers.json').readAsStringSync();
  final catalog = TierCatalog.parse(source);
  final access = LocalEntitlementService(catalog);
  const expected = {
    Tier.free: [
      'on_device_chat',
      'explain_paper',
      'voice_in',
      'voice_out',
      'writing',
      'languages',
      'knowledge_packs',
      'basic_export',
      'community_support',
      'local_models',
    ],
    Tier.plus: [
      'backup_sync',
      'full_export',
      'premium_voices',
      'early_models',
      'email_support',
    ],
    Tier.pro: [
      'cloud_ai',
      'batch_processing',
      'team_workspace',
      'invoices',
      'gst_helpers',
      'priority_support',
    ],
  };
  test(
    'every feature has its agreed minimum tier and Free stays unlimited',
    () {
      expect(access.tier, Tier.free);
      expect(catalog.minimumTier, {
        for (final row in expected.entries)
          for (final id in row.value) id: row.key,
      });
      for (final row in expected.entries) {
        for (final id in row.value) {
          expect(access.canUse(id), row.key == Tier.free, reason: id);
        }
      }
      for (final id in ['', 'unknown', 'CLOUD_AI']) {
        expect(access.canUse(id), isFalse);
      }
    },
  );
  test('rejects malformed, incomplete and ambiguous catalogs', () {
    expect(() => TierCatalog.parse('{'), throwsFormatException);
    for (final mutate in <void Function(dynamic)>[
      (r) => r['tiers'].removeLast(),
      (r) => r['tiers'][0]['monthly'] = 1,
      (r) => r['tiers'][1]['yearly'] = null,
      (r) => r['tiers'][2]['id'] = 'free',
      (r) => r['tiers'][1]['features'].add('writing'),
      (r) => r['labels']['writing'][1] = '',
      (r) => r['tiers'][1]['features'].removeLast(),
      (r) => r['placeholder'] = false,
    ]) {
      final root = jsonDecode(source);
      mutate(root);
      expect(() => TierCatalog.parse(jsonEncode(root)), throwsFormatException);
    }
  });
  testWidgets('no prompt for free or unknown features', (tester) async {
    await tester.pumpWidget(
      Column(
        children: [
          for (final id in [...expected[Tier.free]!, 'unknown'])
            Upgrade(feature: id, access: access),
        ],
      ),
    );
    expect(find.byType(Text), findsNothing);
  });
  for (final lang in ['en', 'hi']) {
    for (final width in [320.0, 1200.0]) {
      testWidgets('plans and prices in $lang at $width', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 600);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = width < 400
            ? 2
            : 1;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PlansPage(catalog: catalog),
          ),
        );
        final t = AppLocalizations.of(tester.element(find.byType(PlansPage)))!;
        for (final p in catalog.plans) {
          expect(find.text(p.name), findsOneWidget);
          expect(
            find.textContaining(
              p.id == Tier.free
                  ? t.foreverPrice(p.monthly)
                  : t.monthly(p.monthly),
            ),
            findsOneWidget,
          );
          if (p.yearly != null) {
            expect(find.textContaining(t.yearly(p.yearly!)), findsOneWidget);
          }
          for (final id in p.features) {
            expect(find.text(catalog.label(id, lang)), findsOneWidget);
          }
        }
        expect(find.text(t.plusNote), findsOneWidget);
        expect(find.text(t.proNote), findsOneWidget);
        expect(find.text(t.soon), findsNWidgets(2));
      });
    }
  }
}
