// v71 golden capture: living composition screens at 390x844 @3x —
// hub, parcel flow home/detail/confirm/success, travel dark hero
// frozen mid-animation, dialog v2 search and mid-drag multi-select.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v71_screens.dart';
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
  testWidgets('537 v71 hub', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, V71HubScreen(onOpenV70: () {}), '537-v71-hub');
  });
  testWidgets('538 parcel flow home', (t) async {
    await t.runAsync(_fonts);
    await _shoot(
        t, const V71ParcelFlowScreen(animationProgress: 0.85),
        '538-parcel-flow-home');
  });
  testWidgets('539 parcel detail ledger', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71ParcelDetailScreen(), '539-parcel-detail-ledger');
  });
  testWidgets('540 parcel confirm sheet', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71ParcelConfirmScreen(), '540-parcel-confirm-sheet');
  });
  testWidgets('541 success island', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71SuccessIslandScreen(), '541-success-island');
  });
  testWidgets('542 travel dark mid-animation', (t) async {
    await t.runAsync(_fonts);
    await _shoot(
        t, const V71TravelDarkScreen(), '542-travel-dark-mid-animation');
  });
  testWidgets('543 dialog v2 search', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71DialogSearchScreen(), '543-dialog-v2-search');
  });
  testWidgets('544 dialog v2 mid-drag multi-select', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71DialogMidDragScreen(),
        '544-dialog-v2-mid-drag-multi');
  });
}
