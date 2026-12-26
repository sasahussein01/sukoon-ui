// v57-only golden capture: gen18-controls screens at
// 390x844 @3x, including the dark section and the
// ten-stage undo swipe preview held mid-drag (preview
// strip naming «١٠ خطوات» with its counter naming the
// deepest stage past the max threshold, finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v57_screens.dart';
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
  await _settle(tester, const V57Gen18Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Ten-stage undo preview shot: gen18 starts with the
/// newest action already undone (preset, struck in the
/// mini history), scrolls to the island, then drags it
/// toward the reading end (leftward in RTL) deep past the
/// tenth-stage (max) threshold and HOLDS — so the golden
/// captures the preview strip naming «١٠ خطوات» while
/// the finger is still down and the counter chip naming
/// «١٠/١٠ · إغلاق», before release commits all ten steps.
/// Releasing afterwards proves the commit.
Future<void> _shootUndoTenStage(WidgetTester tester, String name) async {
  await _settle(tester, const V57Gen18Screen(presetUndone: true));
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview10V57).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview10V57);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the tenth (max) threshold so the preview builds to
  // ten steps (500px total, past the 400px compact threshold).
  for (var i = 0; i < 25; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('١٠ خطوات'),
    findsWidgets,
    reason: 'deep drag preview should name ten steps while held',
  );
  expect(
    find.textContaining('١٠/١٠ · إغلاق'),
    findsWidgets,
    reason:
        'counter chip should name ten of ten and the deepest stage while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all ten commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '443 hub',
    (t) => _shoot(t, V57HubScreen(onOpenV56: () {}), '443-v57-hub'),
  );
  testWidgets(
    '444 wallet controls',
    (t) => _shoot(t, const V57WalletScreen(), '444-wallet-controls'),
  );
  testWidgets(
    '445 transport controls',
    (t) => _shoot(t, const V57TransportScreen(), '445-transport-controls'),
  );
  testWidgets(
    '446 recipes dark',
    (t) => _shoot(t, const V57RecipesDarkScreen(), '446-recipes-dark'),
  );
  testWidgets(
    '447 gen18 controls',
    (t) => _shoot(t, const V57Gen18Screen(), '447-gen18-controls'),
  );
  testWidgets('448 gen18 dark', (t) => _shootScrolled(t, '448-gen18-dark'));
  testWidgets(
    '449 undo ten-stage counter preview',
    (t) => _shootUndoTenStage(t, '449-undo-ten-stage-counter-preview'),
  );
}
