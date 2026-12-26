// v42-only golden capture (the full screenshots suite is heavy to
// compile; this renders the gen3-controls screens at 390x844 @3x,
// including mid-drag, mid-hold and seed-to-island states held by a
// live gesture).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v42_screens.dart';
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

/// Mid-drag: grab the first gen3 range slider, pull it sideways
/// and hold, so the unified bubble over both thumbs is captured
/// while the gesture is still down.
Future<void> _shootRangeDrag(WidgetTester tester, String name) async {
  await _settle(tester, const V42Gen3Screen());
  final slider = find.byType(SukoonRangeSliderV42).first;
  expect(slider, findsOneWidget);
  await tester.ensureVisible(slider);
  await tester.pump(const Duration(milliseconds: 300));
  final gesture = await tester.startGesture(tester.getCenter(slider));
  await tester.pump(const Duration(milliseconds: 120));
  await gesture.moveBy(const Offset(-72, 0));
  await tester.pump(const Duration(milliseconds: 120));
  await gesture.moveBy(const Offset(-36, 0));
  await tester.pump(const Duration(milliseconds: 160));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Mid-hold: press the first two-stage long press and hold into
/// its first stage, so the stage fill/label is captured partial —
/// visibly started, not complete — then release before stage two.
Future<void> _shootTwoStageHold(WidgetTester tester, String name) async {
  await _settle(tester, const V42Gen3Screen());
  final button = find.byType(SukoonTwoStageLongPressV42).first;
  expect(button, findsOneWidget);
  await tester.ensureVisible(button);
  await tester.pump(const Duration(milliseconds: 300));
  final gesture = await tester.startGesture(tester.getCenter(button));
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pump(const Duration(milliseconds: 350));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Seed to island: tap the hub's seed confirm and capture while
/// the seed is flying / the island carries the confirmed message.
Future<void> _shootSeedIsland(WidgetTester tester, String name) async {
  await _settle(tester, const V42HubScreen());
  final confirm = find.byType(SukoonSeedConfirmV42).first;
  expect(confirm, findsOneWidget);
  await tester.ensureVisible(confirm);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(confirm);
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_fonts);
  testWidgets('336 hub', (t) => _shoot(t, const V42HubScreen(), '336-v42-hub'));
  testWidgets(
    '337 health controls',
    (t) => _shoot(t, const V42HealthScreen(), '337-health-controls'),
  );
  testWidgets(
    '338 travel controls',
    (t) => _shoot(t, const V42TravelScreen(), '338-travel-controls'),
  );
  testWidgets(
    '339 food dark controls',
    (t) => _shoot(t, const V42FoodScreen(), '339-food-dark-controls'),
  );
  testWidgets(
    '340 gen3 controls',
    (t) => _shoot(t, const V42Gen3Screen(), '340-gen3-controls'),
  );
  testWidgets(
    '341 range unified drag',
    (t) => _shootRangeDrag(t, '341-range-unified-drag'),
  );
  testWidgets(
    '342 two-stage hold',
    (t) => _shootTwoStageHold(t, '342-two-stage-hold'),
  );
  testWidgets('343 seed island', (t) => _shootSeedIsland(t, '343-seed-island'));
}
