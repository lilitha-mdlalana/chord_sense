// ignore_for_file: invalid_use_of_visible_for_testing_member
// Renders real screens to PNG for design review (not part of the test suite).
// Run: flutter test test_capture --update-goldens
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chord_sense/app_shell.dart';
import 'package:chord_sense/screens/find_screen.dart';
import 'package:chord_sense/screens/progressions_screen.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_sheet.dart';

const _flutterFonts = '/opt/homebrew/share/flutter/bin/cache/artifacts/material_fonts';

class Device {
  final String name;
  final Size physical;
  final double dpr;
  final EdgeInsets insets;
  final TargetPlatform platform;
  const Device(this.name, this.physical, this.dpr, this.insets, this.platform);
  Size get logical => physical / dpr;
}

const androidPhone = Device('phone-android', Size(1080, 2400), 2.75, EdgeInsets.only(top: 24, bottom: 16), TargetPlatform.android);
const iPhone = Device('phone-ios', Size(1179, 2556), 3, EdgeInsets.only(top: 59, bottom: 34), TargetPlatform.iOS);
const androidTablet = Device('tablet-android', Size(1600, 2560), 2, EdgeInsets.only(top: 24, bottom: 24), TargetPlatform.android);
const iPad = Device('tablet-ios', Size(1640, 2360), 2, EdgeInsets.only(top: 24, bottom: 20), TargetPlatform.iOS);
const iPadLandscape = Device('tablet-ios-landscape', Size(2360, 1640), 2, EdgeInsets.only(top: 24, bottom: 20), TargetPlatform.iOS);

Future<void> _font(String family, Future<ByteData> data) async {
  final l = FontLoader(family)..addFont(data);
  await l.load();
}

Future<ByteData> _file(String p) async => ByteData.view(File(p).readAsBytesSync().buffer);

Future<void> _shot(WidgetTester tester, Device d, String screen, Widget home,
    {Brightness b = Brightness.dark, double scale = 1, Future<void> Function()? act}) async {
  tester.view.physicalSize = d.physical;
  tester.view.devicePixelRatio = d.dpr;
  tester.view.padding = FakeViewPadding(top: d.insets.top * d.dpr, bottom: d.insets.bottom * d.dpr);
  tester.view.viewPadding = FakeViewPadding(top: d.insets.top * d.dpr, bottom: d.insets.bottom * d.dpr);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  debugDefaultTargetPlatformOverride = d.platform;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    debugDefaultTargetPlatformOverride = null;
  });
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildStageTheme(b).copyWith(platform: d.platform),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: DefaultTextStyle.merge(style: const TextStyle(fontFamilyFallback: ['Symbols']), child: child!),
    ),
    home: home,
  ));
  await tester.pumpAndSettle();
  if (act != null) {
    await act();
    await tester.pumpAndSettle();
  }
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('../.impeccable/review/${d.name}-$screen.png'));
}

Future<void> _openDetail(WidgetTester t) async {
  await t.tap(find.byType(ProgressionTile).at(1));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await _font('ShantellSans', rootBundle.load('assets/fonts/ShantellSans.ttf'));
    await _font('PermanentMarker', rootBundle.load('assets/fonts/PermanentMarker-Regular.ttf'));
    await _font('MaterialIcons', _file('$_flutterFonts/MaterialIcons-Regular.otf'));
    await _font('Symbols', _file('/System/Library/Fonts/Apple Symbols.ttf'));
    debugHandFallback = const ['Symbols']; // stand-in for the OS glyph fallback
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'streak_count': 12,
      'last_open_date': '2026-12-5',
      'saved_chords': ['Am7', 'Bbmaj7', 'Dmajor'],
      'saved_progressions': ['c1_2|G', 'se_12bar|E'],
    });
    await StorageService.init();
  });

  final progressions = const Scaffold(body: ProgressionsScreen());
  Widget sheetHost(String name) => Builder(builder: (c) => Scaffold(
      body: Center(child: TextButton(onPressed: () => showChordSheet(c, name), child: const Text('open')))));

  // Android phone
  for (final d in [androidPhone, iPhone]) {
    testWidgets('${d.name} today', (t) => _shot(t, d, 'today', const AppShell()));
    testWidgets('${d.name} today large text', (t) => _shot(t, d, 'today-large-text', const AppShell(), b: Brightness.light, scale: 1.3));
    testWidgets('${d.name} progression detail', (t) => _shot(t, d, 'progression-detail', progressions, act: () => _openDetail(t)));
    testWidgets('${d.name} sheet', (t) => _shot(t, d, 'sheet', sheetHost('Bbmaj7'), act: () async { await t.tap(find.text('open')); }));
  }
  testWidgets('android today light', (t) => _shot(t, androidPhone, 'today-light', const AppShell(), b: Brightness.light));
  testWidgets('android today scrolled', (t) => _shot(t, androidPhone, 'today-scrolled', const AppShell(), act: () async {
        await t.drag(find.byType(ListView).first, const Offset(0, -700));
      }));
  testWidgets('android find', (t) => _shot(t, androidPhone, 'find', const Scaffold(body: FindScreen()), act: () async {
        await t.tap(find.bySemanticsLabel('Root A'));
        await t.pumpAndSettle();
        await t.tap(find.bySemanticsLabel('minor seven').first);
      }));
  testWidgets('android progressions', (t) => _shot(t, androidPhone, 'progressions', const AppShell(), act: () async {
        await t.tap(find.text('Progressions').last);
      }));
  testWidgets('android progression grid', (t) => _shot(t, androidPhone, 'progression-grid', progressions, act: () async {
        await _openDetail(t);
        await t.drag(find.byType(ListView).last, const Offset(0, -560));
      }));
  testWidgets('android saved', (t) => _shot(t, androidPhone, 'saved', const AppShell(), act: () async {
        await t.tap(find.text('Saved').last);
      }));

  // Tablets
  for (final d in [androidTablet, iPad, iPadLandscape]) {
    testWidgets('${d.name} today', (t) => _shot(t, d, 'today', const AppShell()));
    testWidgets('${d.name} find', (t) => _shot(t, d, 'find', const AppShell(), act: () async {
          await t.tap(find.text('Find').last);
        }));
    testWidgets('${d.name} progression grid', (t) => _shot(t, d, 'progression-grid', progressions, act: () async {
          await _openDetail(t);
          await t.drag(find.byType(ListView).last, const Offset(0, -500));
        }));
  }
}
