import "dart:io";

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpmate/main.dart';

void main() {
  final catalog = File("assets/models.json").readAsStringSync();
  for (final hindi in [false, true]) {
    for (final (width, height, scale) in [
      (320, 568, 2.0),
      (640, 360, 1.0),
      (1024, 768, 1.0),
      (1440, 900, 1.5),
    ]) {
      testWidgets(
        'onboarding, device estimate and home at $width in ${hindi ? "Hindi" : "English"}',
        (tester) async {
          tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            Helpmate(
              catalog: catalog,
              measure: () async => (
                ramGB: 4.0,
                freeGB: 10.0,
                abi: 'arm64',
                platform: 'android',
                cores: 8,
              ),
            ),
          );
          Future<void> tap(String text) async {
            final target = find.text(text);
            await tester.ensureVisible(target);
            await tester.pumpAndSettle();
            await tester.tap(target);
            await tester.pumpAndSettle();
          }

          expect(find.text('English'), findsOneWidget);
          if (hindi) await tap('हिन्दी');
          await tap(hindi ? 'आगे बढ़ें' : 'Continue');
          expect(
            find.text(hindi ? 'हार्डवेयर जाँच' : 'Hardware Doctor'),
            findsOneWidget,
          );
          expect(find.textContaining('1.5–3'), findsOneWidget);
          await tap(hindi ? 'होम पर जाएँ' : 'Go to home');
          expect(
            find.text(hindi ? 'जल्द आ रहा है' : 'Coming soon'),
            findsNWidgets(3),
          );
          for (final label
              in hindi
                  ? ['दस्तावेज़ समझें', 'बोलें', 'लिखें']
                  : ['Explain a paper', 'Speak', 'Write']) {
            expect(find.text(label), findsOneWidget);
          }
        },
      );
    }
  }
}
