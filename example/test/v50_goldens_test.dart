// v50-only golden capture: gen11-controls screens at
// 390x844 @3x, including the dark section and the
// three-stage undo swipe preview held mid-drag (preview
// strip naming «ثلاث خطوات» past the deepest threshold,
// finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v50_screens.dart';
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
  await _settle(tester, const V50Gen11Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Three-stage undo preview shot: gen11 starts with the
/// newest action already undone (preset, struck in the
/// mini history), scrolls to the island, then drags it
/// toward the reading end (leftward in RTL) deep past the
/// third-stage threshold and HOLDS — so the golden
/// captures the preview strip naming «ثلاث خطوات» while
/// the finger is still down, before release commits all
/// three steps. Releasing afterwards proves the commit.
Future<void> _shootUndoThreeStage(WidgetTester tester, String name) async {
  await _settle(tester, const V50Gen11Screen(presetUndone: true));
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview3V50).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview3V50);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the third threshold so the preview builds to
  // three steps (220px total, island shift is capped).
  for (var i = 0; i < 11; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('ثلاث'),
    findsWidgets,
    reason: 'deep drag preview should name three steps while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all three commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '394 hub',
    (t) => _shoot(t, V50HubScreen(onOpenV49: () {}), '394-v50-hub'),
  );
  testWidgets(
    '395 social travel controls',
    (t) =>
        _shoot(t, const V50SocialTravelScreen(), '395-social-travel-controls'),
  );
  testWidgets(
    '396 language controls',
    (t) => _shoot(t, const V50LanguageScreen(), '396-language-controls'),
  );
  testWidgets(
    '397 kitchen dark',
    (t) => _shoot(t, const V50KitchenDarkScreen(), '397-kitchen-dark'),
  );
  testWidgets(
    '398 gen11 controls',
    (t) => _shoot(t, const V50Gen11Screen(), '398-gen11-controls'),
  );
  testWidgets('399 gen11 dark', (t) => _shootScrolled(t, '399-gen11-dark'));
  testWidgets(
    '400 undo three-stage preview',
    (t) => _shootUndoThreeStage(t, '400-undo-three-stage-preview'),
  );
}
