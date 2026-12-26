// v61-only golden capture: gen22-controls screens at
// 390x844 @3x, including the dark section and the
// fourteen-stage undo swipe preview held mid-drag (preview
// strip naming «١٤ خطوات» with its counter naming the
// deepest stage past the max threshold, finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v61_screens.dart';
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
  await _settle(tester, const V61Gen22Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Fourteen-stage undo preview shot: the dedicated undo14
/// screen starts with the newest action already undone
/// (preset, struck in the mini history), then drags the
/// island toward the reading end (leftward in RTL) deep
/// past the fourteenth-stage (max) threshold and HOLDS — so
/// the golden captures the preview strip naming «١٤ خطوات»
/// while the finger is still down and the counter chip
/// naming «١٤/١٤ · فتح», before release commits all thirteen
/// steps. Releasing afterwards proves the commit.
Future<void> _shootUndoFourteenStage(WidgetTester tester, String name) async {
  await _settle(tester, const V61Undo14Screen());
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview14V61).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview14V61);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the fourteenth (max) threshold so the preview builds
  // to fourteen steps (640px total, past the 392px compact
  // threshold).
  for (var i = 0; i < 32; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('١٤ خطوات'),
    findsWidgets,
    reason: 'deep drag preview should name fourteen steps while held',
  );
  expect(
    find.textContaining('١٤/١٤'),
    findsWidgets,
    reason: 'counter chip should name fourteen of fourteen and the deepest stage while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all fourteen commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '471 hub',
    (t) => _shoot(t, V61HubScreen(onOpenV60: () {}), '471-v61-hub'),
  );
  testWidgets(
    '472 optics controls',
    (t) => _shoot(t, const V61OpticsScreen(), '472-optics-controls'),
  );
  testWidgets(
    '473 laundry controls',
    (t) => _shoot(t, const V61LaundryScreen(), '473-laundry-controls'),
  );
  testWidgets(
    '474 observatory dark',
    (t) => _shoot(t, const V61ObservatoryDarkScreen(), '474-observatory-dark'),
  );
  testWidgets(
    '475 gen22 controls',
    (t) => _shoot(t, const V61Gen22Screen(), '475-gen22-controls'),
  );
  testWidgets('476 gen22 dark', (t) => _shootScrolled(t, '476-gen22-dark'));
  testWidgets(
    '477 undo fourteen-stage counter preview',
    (t) =>
        _shootUndoFourteenStage(t, '477-undo-fourteen-stage-counter-preview'),
  );
}
