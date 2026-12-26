// v26-only golden capture (the full screenshots suite is heavy to
// compile; this renders the same screens at 390x844 @3x).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v26_antislop_screens.dart';
import 'package:sukoon_demo/v26_bundle_screens.dart';
import 'package:sukoon_demo/v26_screens.dart';
import 'package:sukoon_demo/v26_smart_screens.dart';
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

Future<void> _shoot(WidgetTester tester, Widget w, String name) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  SukoonIsland.dismiss();
  await tester.pumpWidget(_app(w));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_fonts);
  testWidgets('206 v26 hub', (t) => _shoot(t, const V26HubScreen(), '206-v26-hub'));
  testWidgets('207 anti slop', (t) => _shoot(t, const V26AntiSlopScreen(), '207-anti-slop-before-after'));
  testWidgets('208 audit', (t) => _shoot(t, const V26AuditScreen(), '208-slop-audit'));
  testWidgets('209 what if', (t) => _shoot(t, const V26WhatIfScreen(), '209-rejection-whatif'));
  testWidgets('210 sleep debt', (t) => _shoot(t, const V26SleepDebtScreen(), '210-sleep-debt'));
  testWidgets('211 duet room', (t) => _shoot(t, const V26DuetRoomScreen(), '211-duet-room'));
  testWidgets('212 live v26', (t) => _shoot(t, const V26LiveV26Screen(), '212-live-v26'));
  testWidgets('213 project gen', (t) => _shoot(t, const V26ProjectGenScreen(), '213-project-gen'));
}
