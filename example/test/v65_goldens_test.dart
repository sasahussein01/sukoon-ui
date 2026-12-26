// v65-only golden capture: gen26-controls screens at
// 390x844 @3x, including the dark section and the
// eighteen-stage undo swipe preview held mid-drag (preview
// strip naming «١٨ خطوات» with its counter naming the
// deepest stage past the max threshold, finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v65_screens.dart';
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
  await _settle(tester, const V65Gen26Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Eighteen-stage undo preview shot: the dedicated undo17
/// screen starts with the newest action already undone
/// (preset, struck in the mini history), then drags the
/// island toward the reading end (leftward in RTL) deep
/// past the eighteenth-stage (max) threshold and HOLDS — so
/// the golden captures the preview strip naming «١٨ خطوات»
/// while the finger is still down and the counter chip
/// naming «١٨/١٨», before release commits all seventeen
/// steps. Releasing afterwards proves the commit.
Future<void> _shootUndoEighteenStage(WidgetTester tester, String name) async {
  await _settle(tester, const V65Undo18Screen());
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview18V65).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview18V65);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the eighteenth (max) threshold so the preview builds
  // to eighteen steps (720px total, past the compact
  // threshold).
  for (var i = 0; i < 36; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('١٨ خطوات'),
    findsWidgets,
    reason: 'deep drag preview should name eighteen steps while held',
  );
  expect(
    find.textContaining('١٨/١٨'),
    findsWidgets,
    reason: 'counter chip should name eighteen of eighteen and the deepest stage while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all eighteen commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '499 hub',
    (t) => _shoot(t, V65HubScreen(onOpenV64: () {}), '499-v65-hub'),
  );
  testWidgets(
    '500 dental controls',
    (t) => _shoot(t, const V65DentalScreen(), '500-dental-controls'),
  );
  testWidgets(
    '501 toy-store controls',
    (t) => _shoot(t, const V65ToyStoreScreen(), '501-toy-store-controls'),
  );
  testWidgets(
    '502 zoo-night dark',
    (t) => _shoot(t, const V65ZooNightDarkScreen(), '502-zoo-night-dark'),
  );
  testWidgets(
    '503 gen26 controls',
    (t) => _shoot(t, const V65Gen26Screen(), '503-gen26-controls'),
  );
  testWidgets('504 gen26 dark', (t) => _shootScrolled(t, '504-gen26-dark'));
  testWidgets(
    '505 undo eighteen-stage counter preview',
    (t) => _shootUndoEighteenStage(t, '505-undo-eighteen-stage-counter-preview'),
  );
}
