// v54-only golden capture: gen15-controls screens at
// 390x844 @3x, including the dark section and the
// seven-stage undo swipe preview held mid-drag (preview
// strip naming «سبع خطوات» past the deepest threshold,
// finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v54_screens.dart';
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
  await _settle(tester, const V54Gen15Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Seven-stage undo preview shot: gen15 starts with the
/// newest action already undone (preset, struck in the
/// mini history), scrolls to the island, then drags it
/// toward the reading end (leftward in RTL) deep past the
/// seventh-stage threshold and HOLDS — so the golden
/// captures the preview strip naming «سبع خطوات» while
/// the finger is still down, before release commits all
/// seven steps. Releasing afterwards proves the commit.
Future<void> _shootUndoSevenStage(WidgetTester tester, String name) async {
  await _settle(tester, const V54Gen15Screen(presetUndone: true));
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview7V54).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview7V54);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the seventh threshold so the preview builds to
  // seven steps (360px total, past the 336px compact threshold).
  for (var i = 0; i < 18; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('٧ خطوات'),
    findsWidgets,
    reason: 'deep drag preview should name seven steps while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all seven commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '422 hub',
    (t) => _shoot(t, V54HubScreen(onOpenV53: () {}), '422-v54-hub'),
  );
  testWidgets(
    '423 notifications controls',
    (t) =>
        _shoot(t, const V54NotificationsScreen(), '423-notifications-controls'),
  );
  testWidgets(
    '424 calendar controls',
    (t) => _shoot(t, const V54CalendarScreen(), '424-calendar-controls'),
  );
  testWidgets(
    '425 files dark',
    (t) => _shoot(t, const V54FilesDarkScreen(), '425-files-dark'),
  );
  testWidgets(
    '426 gen15 controls',
    (t) => _shoot(t, const V54Gen15Screen(), '426-gen15-controls'),
  );
  testWidgets('427 gen15 dark', (t) => _shootScrolled(t, '427-gen15-dark'));
  testWidgets(
    '428 undo seven-stage preview',
    (t) => _shootUndoSevenStage(t, '428-undo-seven-stage-preview'),
  );
}
