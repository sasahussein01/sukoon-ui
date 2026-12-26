// v41-only golden capture (the full screenshots suite is heavy to
// compile; this renders the gen2-controls screens at 390x844 @3x,
// including mid-drag and mid-hold states held by a live gesture).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v41_screens.dart';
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

/// Mid-drag: grab the first dual range slider on the gen2 screen,
/// pull it sideways and hold, so the enlarged seed thumb / live
/// value state is captured while the gesture is still down.
Future<void> _shootRangeDrag(WidgetTester tester, String name) async {
  await _settle(tester, const V41Gen2Screen());
  final slider = find.byType(SukoonRangeSliderV41).first;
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

/// Mid-hold: press the first long-press button on the gen2 screen
/// and hold for ~500ms of its default 1200ms duration, so the
/// progress fill is captured partial — visibly started, not
/// complete — then release before it can fire.
Future<void> _shootLongPressHold(WidgetTester tester, String name) async {
  await _settle(tester, const V41Gen2Screen());
  final button = find.byType(SukoonLongPressButtonV41).first;
  expect(button, findsOneWidget);
  final gesture = await tester.startGesture(tester.getCenter(button));
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pump(const Duration(milliseconds: 250));
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  await gesture.up();
  await tester.pump(const Duration(milliseconds: 300));
}

/// Island expanded: the music hub carries the seed island in its
/// expanded now-playing state, so capture that screen full-frame
/// (no tap needed; the coordinator inspects the shot and adjusts
/// if the island starts collapsed there).
Future<void> _shootIslandExpanded(WidgetTester tester, String name) async {
  await _settle(tester, const V41HubScreen());
  expect(find.byType(SukoonSeedIslandV41), findsWidgets);
  await tester.tap(find.byType(SukoonSeedIslandV41).first);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_fonts);
  testWidgets('328 hub', (t) => _shoot(t, const V41HubScreen(), '328-v41-hub'));
  testWidgets('329 wallet controls', (t) => _shoot(t, const V41WalletControlsScreen(), '329-wallet-controls'));
  testWidgets('330 music controls', (t) => _shoot(t, const V41MusicControlsScreen(), '330-music-controls-v41'));
  testWidgets('331 settings controls', (t) => _shoot(t, const V41SettingsControlsScreen(), '331-settings-controls-v41'));
  testWidgets('332 gen2 controls', (t) => _shoot(t, const V41Gen2Screen(), '332-gen2-controls'));
  testWidgets('333 range mid-drag', (t) => _shootRangeDrag(t, '333-range-mid-drag'));
  testWidgets('334 longpress mid-hold', (t) => _shootLongPressHold(t, '334-longpress-mid-hold'));
  testWidgets('335 island expanded', (t) => _shootIslandExpanded(t, '335-island-expanded'));
}
