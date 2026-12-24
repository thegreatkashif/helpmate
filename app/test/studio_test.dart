import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/l10n/app_localizations.dart';
import 'package:helpmate/pdf_export.dart';
import 'package:helpmate/studio.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('cleanup preserves numbers, words and paragraph breaks', () {
    const original = '  25  June \r\n\n\n  राशि\t50  ';
    expect(cleanScan(original), '25 June\n\nराशि 50');
    expect(wordCount(original), 4);
    expect(wordCount('   '), 0);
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
        lang == 'en' ? 'Undo cleanup' : 'बदलाव वापस लें',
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
