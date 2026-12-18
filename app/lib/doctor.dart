import 'dart:convert';

typedef DeviceProfile = ({
  double ramGB,
  double freeGB,
  int cores,
  String abi,
  String platform,
});

class ModelRecommender {
  final List<Map<String, dynamic>> _rules;
  ModelRecommender(String json)
    : _rules = (jsonDecode(json) as List).cast<Map<String, dynamic>>() {
    _rules.sort((a, b) => (b['ram'] as num).compareTo(a['ram']));
  }
  String explain(
    DeviceProfile profile,
    String language, {
    required String unknown,
    required String space,
    required String Function(String) fit,
  }) {
    if (!profile.ramGB.isFinite ||
        !profile.freeGB.isFinite ||
        profile.ramGB <= 0 ||
        profile.freeGB < 0) {
      return unknown;
    }
    for (final rule in _rules) {
      if (profile.ramGB >= rule['ram'] && profile.freeGB >= rule['disk']) {
        return fit(rule[language] ?? rule['en']);
      }
    }
    return space;
  }
}
