// v40-only golden capture (the full screenshots suite is heavy to
// compile; this renders the tactile-controls screens at 390x844 @3x,
// including mid-press and mid-drag states held by a live gesture).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v40_screens.dart';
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

/// Mid-press: hold the first tactile button down, let the press
/// animation reach full depth, capture while still held.
Future<void> _shootPress(WidgetTester tester, String name) async {
  await _settle(tester, const V40ButtonsScreen());
  final button = find.byType(SukoonTactileButtonV40).first;
  expect(button, findsOneWidget);
  final gesture = await tester.startGesture(tester.getCenter(button));
  await tester.pump(const Duration(milliseconds: 160));
  await tester.pump(const Duration(milliseconds: 160));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Mid-drag: grab the first seed slider, pull it sideways and hold,
/// so the enlarged thumb / value state is captured live.
Future<void> _shootDrag(WidgetTester tester, String name) async {
  await _settle(tester, const V40SlidersScreen());
  final slider = find.byType(SukoonSeedSliderV40).first;
  expect(slider, findsOneWidget);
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

void main() {
  setUpAll(_fonts);
  testWidgets('320 hub', (t) => _shoot(t, const V40HubScreen(), '320-v40-hub'));
  testWidgets('321 buttons', (t) => _shoot(t, const V40ButtonsScreen(), '321-buttons'));
  testWidgets('322 sliders', (t) => _shoot(t, const V40SlidersScreen(), '322-sliders'));
  testWidgets('323 dark controls', (t) => _shoot(t, const V40DarkControlsScreen(), '323-dark-controls'));
  testWidgets('324 music controls', (t) => _shoot(t, const V40MusicControlsScreen(), '324-music-controls'));
  testWidgets('325 settings controls', (t) => _shoot(t, const V40SettingsControlsScreen(), '325-settings-controls'));
  testWidgets('326 press state', (t) => _shootPress(t, '326-press-state'));
  testWidgets('327 drag state', (t) => _shootDrag(t, '327-drag-state'));
}
