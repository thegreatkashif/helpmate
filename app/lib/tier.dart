import 'dart:convert';

enum Tier { free, plus, pro }

class Plan {
  const Plan(this.id, this.name, this.monthly, this.yearly, this.features);
  final Tier id;
  final String name;
  final int monthly;
  final int? yearly;
  final List<String> features;
}

/// A feature appears once, under the first plan that includes it.
class TierCatalog {
  TierCatalog._(this.plans, this.minimumTier, this._labels);
  final List<Plan> plans;
  final Map<String, Tier> minimumTier;
  final Map<String, List<String>> _labels;
  String label(String id, String locale) =>
      _labels[id]![locale == 'hi' ? 1 : 0];

  factory TierCatalog.parse(String source) {
    final root = jsonDecode(source);
    if (root
        case {
          'currency': 'INR',
          'placeholder': true,
          'tiers': List rows,
          'labels': Map labels,
        }
        when rows.length == Tier.values.length) {
      final plans = <Plan>[];
      final map = <String, Tier>{};
      final translations = <String, List<String>>{};
      for (final tier in Tier.values) {
        final row = rows[tier.index];
        if (row
            case {
              'id': String id,
              'name': String name,
              'monthly': int price,
              'features': List features,
            }
            when id == tier.name &&
                name.trim().isNotEmpty &&
                features.isNotEmpty) {
          final yearly = row['yearly'];
          if ((tier == Tier.free
                  ? price != 0 || row['forever'] != true
                  : price <= 0 || row.containsKey('forever')) ||
              (tier == Tier.plus
                  ? yearly is! int || yearly <= 0
                  : row.containsKey('yearly'))) {
            throw const FormatException('Invalid plan pricing');
          }
          for (final key in features) {
            if (key is! String ||
                !RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(key) ||
                map.containsKey(key)) {
              throw const FormatException('Invalid or duplicate feature');
            }
            if (labels[key] case [String en, String hi]
                when en.trim().isNotEmpty && hi.trim().isNotEmpty) {
              translations[key] = [en, hi];
            } else {
              throw const FormatException('Missing translation');
            }
            map[key] = tier;
          }
          plans.add(
            Plan(
              tier,
              name,
              price,
              yearly as int?,
              List<String>.unmodifiable(features),
            ),
          );
        } else {
          throw const FormatException('Invalid plan');
        }
      }
      if (map.length != labels.length) {
        throw const FormatException('Unassigned feature');
      }
      return TierCatalog._(
        List.unmodifiable(plans),
        Map.unmodifiable(map),
        translations,
      );
    }
    throw const FormatException('Invalid tier configuration');
  }
}

abstract class EntitlementService {
  EntitlementService(this.catalog);
  final TierCatalog catalog;
  Tier get tier;
  bool canUse(String feature) {
    final requiredTier = catalog.minimumTier[feature];
    return requiredTier != null && tier.index >= requiredTier.index;
  }
}

class LocalEntitlementService extends EntitlementService {
  LocalEntitlementService(super.catalog);
  @override
  Tier get tier => Tier.free;
}
