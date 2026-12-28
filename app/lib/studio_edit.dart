import 'document.dart' show maxCharacters;

/// Match literal text without trimming or interpreting regex characters.
class StudioReplacement {
  StudioReplacement(this.source, this.needle, this.replacement)
    : matches = needle.isEmpty ? 0 : needle.allMatches(source).length;

  final String source, needle, replacement;
  final int matches;

  bool get fits =>
      source.length + matches * (replacement.length - needle.length) <=
      maxCharacters;

  String? apply() =>
      matches > 0 && fits ? source.replaceAll(needle, replacement) : null;
}
