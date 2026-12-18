enum Tier { free, plus, pro }

enum Feature {
  localAI,
  languagePacks,
  sync,
  cloudExports,
  hostedVoices,
  cloudAI,
  batch,
  workspace,
  invoices,
  support,
}

const minimumTier = {
  Feature.localAI: Tier.free,
  Feature.languagePacks: Tier.free,
  Feature.sync: Tier.plus,
  Feature.cloudExports: Tier.plus,
  Feature.hostedVoices: Tier.plus,
  Feature.cloudAI: Tier.pro,
  Feature.batch: Tier.pro,
  Feature.workspace: Tier.pro,
  Feature.invoices: Tier.pro,
  Feature.support: Tier.pro,
};

abstract class EntitlementService {
  Tier get tier;
  bool allows(Feature feature) => tier.index >= minimumTier[feature]!.index;
}

class LocalEntitlementService extends EntitlementService {
  @override
  Tier get tier => Tier.free;
}
