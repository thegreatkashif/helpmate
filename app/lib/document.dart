import 'dart:convert';
import 'dart:typed_data';

const maxCharacters = 16000;
const maxFileBytes = 12 * 1024 * 1024;

enum DocumentIssue { size, unsupported, empty, tooLong }

/// Keep source sentences intact, including decimal amounts and date separators.
class Highlights {
  Highlights._(this.keyLines, this.actions, this.figures);
  final List<String> keyLines, actions, figures;

  static final _split = RegExp(r'(?<=[.!?।])\s+|[\r\n]+');
  static final _action = RegExp(
    r'\b(must|required|submit|bring|pay|return|apply|please|due|deadline|attend|before|by|send|complete|renew|sign|provide)\b|करें|करना|होगा|जमा|अनिवार्य|अंतिम|तक |भेजें|भुगतान',
    caseSensitive: false,
  );
  static final _number = RegExp(r'[0-9०-९₹$€£]');
  factory Highlights.from(String original) {
    if (original.length > maxCharacters) throw DocumentIssue.tooLong;
    final lines = original
        .split(_split)
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet();
    if (lines.isEmpty) throw DocumentIssue.empty;
    final actions = lines.where(_action.hasMatch).take(4).toList();
    final figures = lines.where(_number.hasMatch).take(4).toList();
    final picks = {
      lines.first,
      ...actions.take(2),
      ...figures.take(2),
      ...lines.take(3),
    };
    return Highlights._(
      lines.where(picks.contains).take(6).toList(),
      actions,
      figures,
    );
  }
}

class DocumentFile {
  DocumentFile(this.extension, this.bytes);
  final String extension;
  final Uint8List bytes;
  bool get pdf => extension == 'pdf';
  static Future<DocumentFile> read(
    String name,
    int size,
    Stream<List<int>> source,
  ) async {
    final ext = name.split('.').last.toLowerCase();
    if (!{'txt', 'jpg', 'jpeg', 'png', 'pdf'}.contains(ext)) {
      throw DocumentIssue.unsupported;
    }
    final limit = ext == 'txt' ? maxCharacters * 4 : maxFileBytes;
    if (size > limit) throw DocumentIssue.size;
    final data = BytesBuilder(copy: false);
    await for (final chunk in source) {
      if (data.length + chunk.length > limit) throw DocumentIssue.size;
      data.add(chunk);
    }
    if (data.isEmpty) throw DocumentIssue.empty;
    return DocumentFile(ext, data.takeBytes());
  }

  String decodeText() {
    final text = utf8.decode(bytes);
    if (text.length > maxCharacters) throw DocumentIssue.tooLong;
    if (text.trim().isEmpty) throw DocumentIssue.empty;
    if (text.contains('\u0000')) throw DocumentIssue.unsupported;
    return text;
  }
}

/// The model may select a sentence, never supply text or alter amounts.
/// A small controlled vocabulary handles common administrative phrases.
extension PlainLanguage on Highlights {
  String explain(String choice) {
    final index = int.tryParse(choice.trim());
    final selected = index != null && index > 0 && index <= keyLines.length
        ? keyLines[index - 1]
        : keyLines.first;
    final lines = {selected, ...actions, ...figures, ...keyLines}.take(4);
    return lines.map((line) => '• ${simplify(line)}').join('\n\n');
  }

  static final _phrases = {
    'prior to': 'before',
    'subsequent to': 'after',
    'in the event that': 'if',
    'in order to': 'to',
    'no later than': 'by',
    'are required to': 'must',
    'is required to': 'must',
    'please be advised that': '',
    'at no cost': 'for free',
    'due to the fact that': 'because',
    'in the amount of': 'of',
    'on or before': 'by',
    'कृपया ध्यान दें कि': '',
    'के उपरांत': 'के बाद',
    'के पूर्व': 'से पहले',
    'आवश्यक है': 'ज़रूरी है',
    'उपर्युक्त': 'ऊपर बताए गए',
    'प्रस्तुत करें': 'जमा करें',
  };
  static final _pattern = RegExp(
    '(?<![\\p{L}\\p{M}])(${_phrases.keys.join("|")})(?![\\p{L}\\p{M}])',
    unicode: true,
    caseSensitive: false,
  );
  static String simplify(String text) {
    final plain = text
        .replaceAllMapped(
          _pattern,
          (m) => _phrases[m[0]!.toLowerCase()] ?? m[0]!,
        )
        .trim();
    if (plain.isEmpty || plain == text) return text;
    return plain[0].toUpperCase() + plain.substring(1);
  }
}
