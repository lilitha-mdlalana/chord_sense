import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chord_sense/app_shell.dart';
import 'package:chord_sense/screens/progression_detail_screen.dart';
import 'package:chord_sense/services/progression_service.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';

Future<void> _pump(WidgetTester tester, Widget home, {double textScale = 1, Brightness b = Brightness.dark}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75; // ~393 x 873 dp phone
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MediaQuery(
    data: MediaQueryData(size: const Size(393, 873), textScaler: TextScaler.linear(textScale)),
    child: MaterialApp(theme: buildStageTheme(b), home: home),
  ));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();
  });

  for (final scale in [1.0, 1.3]) {
    for (final b in Brightness.values) {
      testWidgets('every tab lays out without overflow (text x$scale, $b)', (tester) async {
        await _pump(tester, const AppShell(), textScale: scale, b: b);
        for (final label in ['Find', 'Progressions', 'Saved', 'Today']) {
          await tester.tap(find.text(label).last);
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull, reason: '$label tab');
        }
      });

      testWidgets('progression detail lays out (text x$scale, $b)', (tester) async {
        for (final def in progressionCatalog) {
          await _pump(tester, ProgressionDetailScreen(def: def, initialKey: 'B'), textScale: scale, b: b);
          expect(tester.takeException(), isNull, reason: def.id);
        }
      });
    }
  }
}
