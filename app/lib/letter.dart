/// Deterministic drafting: no account, storage, model or network.
enum LetterTemplate { leave, request, complaint, custom }

enum LetterLanguage { english, hindi }

extension LetterSubject on LetterTemplate {
  String defaultSubject(LetterLanguage language) => switch ((this, language)) {
    (LetterTemplate.leave, LetterLanguage.english) => 'Leave request',
    (LetterTemplate.request, LetterLanguage.english) => 'Formal request',
    (LetterTemplate.complaint, LetterLanguage.english) => 'Formal complaint',
    (LetterTemplate.leave, LetterLanguage.hindi) => 'अवकाश के लिए आवेदन',
    (LetterTemplate.request, LetterLanguage.hindi) => 'औपचारिक अनुरोध',
    (LetterTemplate.complaint, LetterLanguage.hindi) => 'औपचारिक शिकायत',
    (LetterTemplate.custom, _) => '',
  };
}

String draftLetter({
  required LetterLanguage language,
  required LetterTemplate template,
  required String recipient,
  required String sender,
  required String details,
  String subject = '',
}) {
  final to = recipient.trim();
  final from = sender.trim();
  final body = details.trim();
  final title = subject.trim().isEmpty
      ? template.defaultSubject(language)
      : subject.trim();
  if ([to, from, body, title].any((field) => field.isEmpty)) {
    throw ArgumentError('Required letter field is blank.');
  }

  if (language == LetterLanguage.hindi) {
    final closing = switch (template) {
      LetterTemplate.leave => 'कृपया मेरे अवकाश के अनुरोध पर विचार करें।',
      LetterTemplate.request => 'कृपया मेरे अनुरोध पर विचार करें।',
      LetterTemplate.complaint =>
        'कृपया इस मामले की जाँच करें और अपनी प्रतिक्रिया दें।',
      LetterTemplate.custom => '',
    };
    return [
      'सेवा में,\n$to',
      'विषय: $title',
      'नमस्कार,\n\n$body',
      if (closing.isNotEmpty) closing,
      'सादर,\n$from',
    ].join('\n\n');
  }

  final closing = switch (template) {
    LetterTemplate.leave => 'Please consider my leave request.',
    LetterTemplate.request => 'Thank you for considering my request.',
    LetterTemplate.complaint =>
      'Please look into this matter and let me know your response.',
    LetterTemplate.custom => '',
  };
  final greeting = to.replaceFirst(
    RegExp(r'^the\s+', caseSensitive: false),
    '',
  );
  return [
    'To: $to',
    'Subject: $title',
    'Dear $greeting,\n\n$body',
    if (closing.isNotEmpty) closing,
    'Sincerely,\n$from',
  ].join('\n\n');
}
