import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/tier.dart';

void main() {
  test('offline access is permanent and hosted features are inactive', () {
    final service = LocalEntitlementService();
    expect(service.tier, Tier.free);
    expect(minimumTier.keys, unorderedEquals(Feature.values));
    expect(Feature.values.where(service.allows), [
      Feature.localAI,
      Feature.languagePacks,
    ]);
    expect(minimumTier[Feature.sync], Tier.plus);
    expect(minimumTier[Feature.support], Tier.pro);
  });
}
