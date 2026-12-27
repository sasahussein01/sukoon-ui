// v72 golden capture: edge-to-edge bars + calm motion mid-frames.
// hub, parcel flow home/detail/confirm/success, travel dark hero
// frozen mid-animation, dialog v2 search and mid-drag multi-select.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v72_screens.dart';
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
  for (var i = 0; i < 15; i++) {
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

void main() {
  testWidgets('555 v72 hub', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, V72HubScreen(onOpenV71: () {}), '555-v72-hub');
  });
  testWidgets('556 before after bars', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72BeforeAfterScreen(), '556-before-after-bars');
  });
  testWidgets('557 edge home transparent bars', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72EdgeHomeScreen(), '557-edge-home-bars');
  });
  testWidgets('558 edge finance dark bars', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72EdgeFinanceScreen(), '558-edge-finance-dark');
  });
  testWidgets('559 page transition mid', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72PageMidScreen(), '559-page-transition-mid');
  });
  testWidgets('560 sheet mid exit', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72SheetMidExitScreen(), '560-sheet-mid-exit');
  });
  testWidgets('561 island dock morph mid', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72IslandMorphScreen(), '561-island-dock-morph');
  });
  testWidgets('562 predictive back mid', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72PredictiveBackScreen(), '562-predictive-back-mid');
  });
  testWidgets('563 motion gallery', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V72MotionGalleryScreen(), '563-motion-gallery');
  });
}
