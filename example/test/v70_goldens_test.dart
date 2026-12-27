// v68-only golden capture: gen29-controls screens at
// 390x844 @3x, including the dark section and the
// twenty-one-stage undo swipe preview held mid-drag
// (preview strip naming «٢١ خطوات» with its counter naming
// the deepest stage past the 441px max threshold, finger
// still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v69_screens.dart';
import 'package:sukoon_demo/v70_screens.dart';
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
  testWidgets('527 v69 hub', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, V69HubScreen(onOpenV68: () {}), '527-v69-hub');
  });
  testWidgets('528 skills catalog', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V69SkillsScreen(), '528-skills-catalog');
  });
  testWidgets('529 skills catalog dark', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V69SkillsScreen(dark: true), '529-skills-dark');
  });
  testWidgets('530 v70 hub', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, V70HubScreen(onOpenV69: () {}), '530-v70-hub');
  });
  testWidgets('531 parcel hero', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V70ParcelScreen(), '531-parcel-hero');
  });
  testWidgets('532 finance hero', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V70FinanceScreen(), '532-finance-hero');
  });
  testWidgets('533 health hero', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V70HealthScreen(), '533-health-hero');
  });
  testWidgets('534 travel hero dark', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V70TravelScreen(), '534-travel-hero-dark');
  });
  testWidgets('535 logo dialog blurred', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V70DialogScreen(), '535-logo-dialog-blurred');
  });
  testWidgets('536 logo dialog dark grid', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V70DialogDarkScreen(), '536-logo-dialog-dark-grid');
  });
}
