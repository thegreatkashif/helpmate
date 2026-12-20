import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/l10n/app_localizations.dart';
import 'package:helpmate/letter_page.dart';
import 'package:helpmate/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const recipient = ValueKey('letter-recipient');
  const sender = ValueKey('letter-sender');
  const details = ValueKey('letter-details');
  const draft = ValueKey('letter-draft');

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> fill(WidgetTester tester, Key key, String value) async {
    final field = find.byKey(key);
    await tester.ensureVisible(field);
    await tester.enterText(field, value);
    await tester.pumpAndSettle();
  }

  Future<void> fillRequired(WidgetTester tester) async {
    await fill(tester, recipient, 'The Principal');
    await fill(tester, sender, 'Kashif');
    await fill(tester, details, 'I request leave for 23 December.');
  }

  testWidgets('home Write opens the generator on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Helpmate(
        catalog: File('assets/models.json').readAsStringSync(),
        measure: () async => (
          ramGB: 4.0,
          freeGB: 10.0,
          abi: 'arm64',
          platform: 'android',
          cores: 8,
        ),
      ),
    );
    for (final label in ['Continue', 'Go to home', 'Write']) {
      await tap(tester, find.text(label));
    }
    await tap(tester, find.text('Create draft'));
    expect(find.text('This field is required.'), findsNWidgets(3));
    await fillRequired(tester);
    await tap(tester, find.text('Create draft'));
    expect(find.byKey(draft), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(draft)).controller!.text,
      contains('I request leave for 23 December.'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('edited Hindi draft is what gets copied and exported', (
    tester,
  ) async {
    String? copied;
    String? saved;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('hi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: LetterPage(
          saveText: (value) async {
            saved = value;
            return true;
          },
        ),
      ),
    );
    await fill(tester, recipient, 'प्रधानाचार्य');
    await fill(tester, sender, 'काशिफ़');
    await fill(tester, details, 'मुझे 23 दिसंबर को अवकाश चाहिए।');
    await tap(tester, find.text('मसौदा बनाएँ'));
    final output = tester.widget<TextField>(find.byKey(draft)).controller!.text;
    expect(output, contains('विषय: अवकाश के लिए आवेदन'));
    final edited = '$output\nधन्यवाद।';
    await fill(tester, draft, edited);
    await tap(tester, find.text('पत्र कॉपी करें'));
    await tap(tester, find.text('टेक्स्ट (.txt) के रूप में सेव करें'));
    expect(copied, edited);
    expect(saved, edited);
    expect(find.text('टेक्स्ट फ़ाइल सेव हो गई।'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, find.text('विवरण बदलें'));
    await tap(tester, find.text('मसौदा बनाएँ'));
    expect(find.text('यह मसौदा बदलें?'), findsOneWidget);
    await tap(tester, find.widgetWithText(TextButton, 'रद्द करें'));
    await tap(tester, find.text('मौजूदा मसौदे पर लौटें'));
    expect(
      tester.widget<TextField>(find.byKey(draft)).controller!.text,
      edited,
    );
  });
}
