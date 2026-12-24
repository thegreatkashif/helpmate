import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('returning users open the dashboard with their chosen language', (
    tester,
  ) async {
    await tester.pumpWidget(
      Helpmate(
        startLanguage: 'hi',
        catalog: File('assets/models.json').readAsStringSync(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('टेक्स्ट स्टूडियो'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.translate_rounded));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
  });
  testWidgets('unsupported preferences fall back to setup', (tester) async {
    await tester.pumpWidget(
      Helpmate(
        startLanguage: 'unknown',
        catalog: File('assets/models.json').readAsStringSync(),
      ),
    );
    expect(find.text('Choose your language'), findsOneWidget);
  });
}
