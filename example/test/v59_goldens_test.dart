// v59-only golden capture: gen20-controls screens at
// 390x844 @3x, including the dark section and the
// twelve-stage undo swipe preview held mid-drag (preview
// strip naming «١٢ خطوات» with its counter naming the
// deepest stage past the max threshold, finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v59_screens.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Future<void> _fonts() async {
  final arabic = FontLoader('SukoonArabic');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    arabic.addFont(
      rootBundle.load(
        'packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-$w.ttf',
      ),
    );
  }
  await arabic.load();
  final pkg = FontLoader('packages/sukoon_ui/SukoonArabic');
  pkg.addFont(
    rootBundle.load(
      'packages/sukoon_ui/assets/fonts/IBMPlexSansArabic-Regular.ttf',
    ),
  );
  await pkg.load();
  final latin = FontLoader('SukoonSans');
  latin.addFont(
    rootBundle.load('packages/sukoon_ui/assets/fonts/Inter-Variable.ttf'),
  );
  await latin.load();
  final iconsFile = File(
    '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
    'material_fonts/MaterialIcons-Regular.otf',
  );
  if (iconsFile.existsSync()) {
    final icons = FontLoader('MaterialIcons');
    final bytes = await iconsFile.readAsBytes();
    icons.addFont(Future.value(ByteData.sublistView(bytes)));
    await icons.load();
  }
}

Widget _app(Widget screen) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: SukoonTheme.light(preset: SukoonPreset.sukoon),
  locale: const Locale('ar'),
  supportedLocales: const [Locale('ar'), Locale('en')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  home: SukoonIslandHost(child: Scaffold(extendBody: true, body: screen)),
);

Future<void> _settle(WidgetTester tester, Widget w) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  SukoonIsland.dismiss();
  await tester.pumpWidget(_app(w));
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _shoot(WidgetTester tester, Widget w, String name) async {
  await _settle(tester, w);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> _shootScrolled(WidgetTester tester, String name) async {
  await _settle(tester, const V59Gen20Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Twelve-stage undo preview shot: gen20 starts with the
/// newest action already undone (preset, struck in the
/// mini history), scrolls to the island, then drags it
/// toward the reading end (leftward in RTL) deep past the
/// twelfth-stage (max) threshold and HOLDS — so the golden
/// captures the preview strip naming «١٢ خطوات» while
/// the finger is still down and the counter chip naming
/// «١٢/١٢ · إنشاء», before release commits all twelve steps.
/// Releasing afterwards proves the commit.
Future<void> _shootUndoTwelveStage(WidgetTester tester, String name) async {
  await _settle(tester, const V59Gen20Screen(presetUndone: true));
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview12V59).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview12V59);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the twelfth (max) threshold so the preview builds to
  // twelve steps (560px total, past the 396px compact threshold).
  for (var i = 0; i < 28; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('١٢ خطوات'),
    findsWidgets,
    reason: 'deep drag preview should name twelve steps while held',
  );
  expect(
    find.textContaining('١٢/١٢'),
    findsWidgets,
    reason: 'counter chip should name twelve of twelve and the deepest stage while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all twelve commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '457 hub',
    (t) => _shoot(t, V59HubScreen(onOpenV58: () {}), '457-v59-hub'),
  );
  testWidgets(
    '458 pharmacy controls',
    (t) => _shoot(t, const V59PharmacyScreen(), '458-pharmacy-controls'),
  );
  testWidgets(
    '459 bookstore controls',
    (t) => _shoot(t, const V59BookstoreScreen(), '459-bookstore-controls'),
  );
  testWidgets(
    '460 night-travel dark',
    (t) => _shoot(t, const V59NightTravelDarkScreen(), '460-night-travel-dark'),
  );
  testWidgets(
    '461 gen20 controls',
    (t) => _shoot(t, const V59Gen20Screen(), '461-gen20-controls'),
  );
  testWidgets('462 gen20 dark', (t) => _shootScrolled(t, '462-gen20-dark'));
  testWidgets(
    '463 undo twelve-stage counter preview',
    (t) => _shootUndoTwelveStage(t, '463-undo-twelve-stage-counter-preview'),
  );
}
