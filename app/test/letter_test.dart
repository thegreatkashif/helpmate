import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/letter.dart';

void main() {
  String make({
    LetterLanguage language = LetterLanguage.english,
    LetterTemplate template = LetterTemplate.leave,
    String recipient = 'The Principal',
    String sender = ' A. Khan ',
    String subject = '',
    String details =
        'I request leave for 23 and 24 December.\nMy roll number is 25.',
  }) => draftLetter(
    language: language,
    template: template,
    recipient: recipient,
    sender: sender,
    subject: subject,
    details: details,
  );
  test('leave letter preserves exact dates, details and signature', () {
    expect(
      make(),
      [
        'To: The Principal',
        'Subject: Leave request',
        'Dear The Principal,\n\nI request leave for 23 and 24 December.\nMy roll number is 25.',
        'Please consider my leave request.',
        'Sincerely,\nA. Khan',
      ].join('\n\n'),
    );
  });
  test('Hindi complaint inserts Hindi framing without changing the input', () {
    final draft = make(
      language: LetterLanguage.hindi,
      template: LetterTemplate.complaint,
      recipient: 'कार्यालय प्रभारी',
      sender: 'आफ़रीन',
      details: 'रसीद संख्या 45 पर ₹500 की जगह ₹550 लिखे हैं।',
    );
    expect(draft, contains('विषय: औपचारिक शिकायत'));
    expect(draft, contains('रसीद संख्या 45 पर ₹500 की जगह ₹550 लिखे हैं।'));
    expect(draft, endsWith('सादर,\nआफ़रीन'));
  });
  test('custom subject takes priority and adds no request or assumptions', () {
    final draft = make(template: LetterTemplate.custom, subject: ' Update ');
    expect(draft, contains('Subject: Update'));
    expect(draft, isNot(contains('Please consider')));
  });
  test('required fields and custom subject fail on whitespace', () {
    expect(() => make(recipient: ' '), throwsArgumentError);
    expect(() => make(sender: ' '), throwsArgumentError);
    expect(() => make(details: '\n\t'), throwsArgumentError);
    expect(() => make(template: LetterTemplate.custom), throwsArgumentError);
  });
}
