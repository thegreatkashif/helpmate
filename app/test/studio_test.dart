import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/l10n/app_localizations.dart';
import 'package:helpmate/pdf_export.dart';
import 'package:helpmate/studio.dart';
import 'package:helpmate/studio_edit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('cleanup preserves numbers, words and paragraph breaks', () {
    const original = '  25  June \r\n\n\n  राशि\t50  ';
    expect(cleanScan(original), '25 June\n\nराशि 50');
    expect(wordCount(original), 4);
    expect(wordCount('   '), 0);
  });
  test('replacement is literal, preserves Unicode, and counts matches', () {
    final preview = StudioReplacement('राशि 50.0 + 50.0', '50.0', r'$1');
    expect(preview.matches, 2);
    expect(preview.apply(), r'राशि $1 + $1');
    expect(StudioReplacement('a.b', '.', '').apply(), 'ab');
    expect(StudioReplacement('A a', 'a', 'X').apply(), 'A X');
    expect(StudioReplacement('abc', '', 'X').apply(), isNull);
    expect(StudioReplacement('abc', 'z', 'X').apply(), isNull);
  });
  test('replacement rejects text over the editor limit before allocation', () {
    final oversized = StudioReplacement('a' * 16000, 'a', 'aa');
    expect(oversized.matches, 16000);
    expect(oversized.fits, isFalse);
    expect(oversized.apply(), isNull);
    expect(StudioReplacement('a' * 16000, 'a', 'b').fits, isTrue);
  });
  test('empty and oversize PDF input is rejected', () async {
    for (final value in ['  ', 'X' * 16001]) {
      await expectLater(makePdf(value), throwsFormatException);
    }
  });
  test('export builds a multipage PDF', () async {
    final bytes = await makePdf('Line of text.\n' * 150);
    final content = latin1.decode(bytes);
    expect(content, startsWith('%PDF'));
    expect(
      RegExp(r'/Type\s*/Page\b').allMatches(content).length,
      greaterThan(1),
    );
  });
  testWidgets('Indic PDF renders with the platform text engine', (
    tester,
  ) async {
    final bytes = await tester.runAsync(() => makePdf('नमस्ते दुनिया'));
    expect(bytes, isNotNull);
    expect(bytes!.length, greaterThan(500));
  });
  for (final lang in ['en', 'hi']) {
    testWidgets('find, replace all and undo in narrow layout $lang', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 570);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Studio(initial: 'Pay 50, then 50.'),
        ),
      );
      final findButton = find.text(
        lang == 'en' ? 'Find & replace' : 'खोजें और बदलें',
      );
      await tester.ensureVisible(findButton);
      await tester.tap(findButton);
      await tester.pumpAndSettle();
      final fields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      final apply = find.widgetWithText(
        FilledButton,
        lang == 'en' ? 'Replace all' : 'सभी बदलें',
      );
      expect(tester.widget<FilledButton>(apply).onPressed, isNull);
      await tester.enterText(fields.at(0), '50');
      await tester.enterText(fields.at(1), '75');
      await tester.pumpAndSettle();
      expect(
        find.text(lang == 'en' ? 'Matches: 2' : 'मिले: 2'),
        findsOneWidget,
      );
      await tester.ensureVisible(apply);
      await tester.tap(apply);
      await tester.pumpAndSettle();
      final editor = tester
          .widget<TextField>(find.byType(TextField))
          .controller!;
      expect(editor.text, 'Pay 75, then 75.');
      final undo = find.text(lang == 'en' ? 'Undo change' : 'बदलाव वापस लें');
      await tester.ensureVisible(undo);
      await tester.tap(undo);
      await tester.pumpAndSettle();
      expect(editor.text, 'Pay 50, then 50.');
      expect(tester.takeException(), isNull);
    });

    testWidgets('cleanup and undo in narrow layout $lang', (tester) async {
      tester.view.physicalSize = const Size(320, 570);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Studio(initial: 'One   two'),
        ),
      );
      for (final label in [
        lang == 'en' ? 'Clean spacing' : 'खाली जगह सुधारें',
        lang == 'en' ? 'Undo change' : 'बदलाव वापस लें',
      ]) {
        final target = find.text(label);
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          label.startsWith('Undo') || label.startsWith('बदलाव')
              ? 'One   two'
              : 'One two',
        );
      }
    });
  }
}
