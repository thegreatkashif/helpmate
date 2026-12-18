import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:helpmate/l10n/app_localizations.dart';
import 'package:helpmate/model_store.dart';
import 'package:helpmate/model_page.dart';

class FakeStore extends ModelStore {
  FakeStore() : super(Directory('unused'));
  InstalledModel? installed = (digest: 'a' * 64, size: 2000000);
  @override
  Future<InstalledModel?> current() async => installed;
  @override
  Future<void> remove(InstalledModel model) async {
    installed = null;
  }
}

void main() {
  for (final lang in ['en', 'hi']) {
    testWidgets('confirm removal and validate checksum in $lang', (
      tester,
    ) async {
      final db = FakeStore();
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ModelPage(store: db),
        ),
      );
      await tester.pumpAndSettle();
      final t = AppLocalizations.of(tester.element(find.byType(ModelPage)))!;
      Future<void> tap(String text) async {
        await tester.ensureVisible(find.text(text).last);
        await tester.tap(find.text(text).last);
        await tester.pumpAndSettle();
      }

      await tap(t.removeCopy);
      await tap(t.cancel);
      expect(db.installed, isNotNull);
      await tap(t.removeCopy);
      await tap(t.removeCopy);
      expect(db.installed, isNull);
      expect(find.text(t.emptyModel), findsOneWidget);
      await tap(t.downloadModel);
      expect(find.text(t.downloadPrompt), findsOneWidget);
      await tap(t.cancel);
      expect(db.installed, isNull);
      await tester.enterText(find.byType(TextField), 'bad');
      await tap(t.chooseFile);
      expect(find.text(t.hashHint), findsNWidgets(2));
    });
  }
}
