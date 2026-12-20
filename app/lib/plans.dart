import 'play_test_store.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'theme.dart';
import 'tier.dart';

final _catalog = rootBundle
    .loadString('config/tiers.json')
    .then(TierCatalog.parse);

/// Informational only. Never prompts for an available or unknown feature.
class Upgrade extends StatelessWidget {
  const Upgrade({required this.feature, required this.access, super.key});
  final String feature;
  final EntitlementService access;
  @override
  Widget build(BuildContext context) {
    final id = access.catalog.minimumTier[feature];
    if (id == null || id == Tier.free || access.canUse(feature)) {
      return const SizedBox.shrink();
    }
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(t.upgrade(access.catalog.plans[id.index].name), style: strong),
        Text(id == Tier.plus ? t.plusNote : t.proNote, style: sub),
        Text(t.soon, style: const TextStyle(color: mint)),
      ],
    );
  }
}

class PlansPage extends StatelessWidget {
  const PlansPage({super.key, this.catalog});
  final TierCatalog? catalog;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
              child: Column(
                spacing: 20,
                children: [
                  BrandBar(back: () => Navigator.pop(context)),
                  Heading(t.plans),
                  if (PlayTestStore.enabled) const PlayTestControls(),
                  Text(t.freeNote, textAlign: TextAlign.center, style: strong),
                  Text(t.preview, style: sub, textAlign: TextAlign.center),
                  FutureBuilder(
                    future: catalog == null ? _catalog : null,
                    initialData: catalog,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return Text(t.fileError);
                      final config = snapshot.data;
                      if (config == null) {
                        return const LinearProgressIndicator();
                      }
                      final access = LocalEntitlementService(config);
                      return LayoutBuilder(
                        builder: (context, box) {
                          final wide =
                              box.maxWidth >=
                              940 *
                                  MediaQuery.textScalerOf(context).scale(16) /
                                  16;
                          final width = wide
                              ? (box.maxWidth - 32) / 3
                              : box.maxWidth.clamp(0.0, 580.0);
                          return Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              for (final plan in config.plans)
                                SizedBox(
                                  width: width,
                                  child: _PlanCard(plan, access),
                                ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan, this.access);
  final Plan plan;
  final EntitlementService access;
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final config = access.catalog;
    final active = plan.id == access.tier;
    final tint = [mint, lilac, const Color(0xffffcc89)][plan.id.index];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: active ? mint : line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    plan.name,
                    style: TextStyle(
                      color: tint,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (active)
                  Text(t.currentPlan, style: const TextStyle(color: mint)),
              ],
            ),
            Text(
              active
                  ? t.foreverPrice(plan.monthly)
                  : [
                      t.monthly(plan.monthly),
                      if (plan.yearly != null) t.yearly(plan.yearly!),
                    ].join('  ·  '),
              style: strong,
            ),
            if (!active) ...[
              Upgrade(feature: plan.features.first, access: access),
              Text(
                t.includes(config.plans[plan.id.index - 1].name),
                style: strong,
              ),
            ],
            const Divider(color: line),
            for (final id in plan.features)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    active ? Icons.check_rounded : Icons.add_rounded,
                    color: tint,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      config.label(id, t.localeName),
                      style: const TextStyle(fontSize: 16, height: 1.35),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
