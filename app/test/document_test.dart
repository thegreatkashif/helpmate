import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/document.dart';
import 'package:helpmate/document_page.dart';
import 'package:helpmate/document_source.dart';
import 'package:helpmate/explanation.dart';
import 'package:helpmate/l10n/app_localizations.dart';
import 'package:helpmate/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('untrusted model output cannot add claims to the explanation', () {
    final data = Highlights.from(
      'Notice\nYou are required to pay ₹50 no later than 25 June.\nDo not send cash.',
    );
    for (final reply in ['2', '99', 'You received a refund.', '0', '']) {
      final answer = data.explain(reply);
      expect(answer, contains('You must pay ₹50 by 25 June.'));
      expect(answer, contains('Do not send cash.'));
      expect(answer, isNot(contains('refund')));
    }
    expect(data.explain('2'), startsWith('• You must'));
    expect(
      PlainLanguage.simplify('फ़ॉर्म १५ मई के पूर्व प्रस्तुत करें।'),
      'फ़ॉर्म १५ मई से पहले जमा करें।',
    );
  });
  test('keeps exact source wording, dates and amounts in both scripts', () {
    final data = Highlights.from(
      'Notice\nPay ₹1,250.50 by 12.09.2026. Pay ₹1,250.50 by 12.09.2026.\nफ़ॉर्म १५ मई तक जमा करें।',
    );
    expect(data.actions, [
      'Pay ₹1,250.50 by 12.09.2026.',
      'फ़ॉर्म १५ मई तक जमा करें।',
    ]);
    expect(data.figures, data.actions);
    expect(data.keyLines, ['Notice', ...data.actions]);
    expect(() => Highlights.from('  '), throwsA(DocumentIssue.empty));
    expect(
      () => Highlights.from('x' * (maxCharacters + 1)),
      throwsA(DocumentIssue.tooLong),
    );
  });
  test('prioritizes late actions and bounds summary', () {
    final data = Highlights.from(
      [...List.generate(90, (i) => 'Topic $i.'), 'Please sign.'].join(' '),
    );
    expect(data.keyLines, contains('Please sign.'));
    expect(data.keyLines.length, lessThanOrEqualTo(6));
    expect(data.figures, hasLength(4));
  });
  test(
    'bounded reads reject dishonest lengths, empty and unsupported files',
    () async {
      Future<DocumentFile> file(String name, int size, List<int> bytes) =>
          DocumentFile.read(name, size, Stream.value(bytes));
      await expectLater(
        file('x.pdf', maxFileBytes + 1, []),
        throwsA(DocumentIssue.size),
      );
      await expectLater(
        file('x.TXT', 1, Uint8List(maxCharacters * 4 + 1)),
        throwsA(DocumentIssue.size),
      );
      await expectLater(file('x.png', 0, []), throwsA(DocumentIssue.empty));
      await expectLater(
        file('x.exe', 1, [1]),
        throwsA(DocumentIssue.unsupported),
      );
      final text = await file('X.TXT', 0, utf8.encode('नमस्ते'));
      expect((await readPage(text, 0, true)).text, 'नमस्ते');
      expect((await file('a.txt', 1, [255])).decodeText, throwsFormatException);
    },
  );
  test('cancel before loading does not open a model', () async {
    final task = Explanation()..stop();
    expect(
      await task.generate('missing.gguf', 'test', hindi: false).toList(),
      isEmpty,
    );
  });
  for (final lang in ['en', 'hi']) {
    for (final width in [320.0, 1100.0]) {
      testWidgets('edit, review and clear two PDF pages in $lang at $width', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 660);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = width < 400
            ? 2
            : 1;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: DocumentPage(
              pick: () async => DocumentFile('pdf', Uint8List(1)),
              read: (file, index, hindi) async =>
                  (text: 'Page ${index + 1}', pages: 2),
            ),
          ),
        );
        final t = AppLocalizations.of(
          tester.element(find.byType(DocumentPage)),
        )!;
        Future<void> tap(Finder target) async {
          await tester.ensureVisible(target);
          await tester.pumpAndSettle();
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        await tap(find.text(t.openDoc));
        await tester.enterText(find.byType(TextField), 'Submit on Thursday.');
        await tester.pumpAndSettle();
        await tap(find.byTooltip(t.nextPage));
        expect(find.text('Page 2'), findsOneWidget);
        await tap(find.byTooltip(t.prevPage));
        expect(find.text('Submit on Thursday.'), findsOneWidget);
        await tap(find.text(t.readNow));
        expect(find.text(t.actionsFound), findsOneWidget);
        await tap(find.text(t.editDoc));
        await tap(find.text(t.clearDoc));
        await tap(find.text(t.example));
        await tap(find.text(t.readNow));
        expect(find.text(t.highlights), findsOneWidget);
        expect(find.text(t.explainNow), findsOneWidget);
      });
    }
  }
}
