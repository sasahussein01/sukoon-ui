// v71 finance golden capture at 390x844 @3x — dark finance home,
// owed+subscriptions, activity, insights+gauge, keypad, wallet
// home, pay sheet over blur. Font pattern copied from
// v71_goldens_test.dart.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v71_finance_screens.dart';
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
  testWidgets('545 finance home dark', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71FinanceHomeScreen(), '545-finance-home-dark');
  });
  testWidgets('546 owed and subscriptions', (t) async {
    await t.runAsync(_fonts);
    await _shoot(
      t,
      const V71FinanceOwedSubsScreen(),
      '546-finance-owed-subscriptions',
    );
  });
  testWidgets('547 activity ledger', (t) async {
    await t.runAsync(_fonts);
    await _shoot(
      t,
      const V71FinanceActivityScreen(),
      '547-finance-activity-ledger',
    );
  });
  testWidgets('548 insights and arc gauge', (t) async {
    await t.runAsync(_fonts);
    await _shoot(
      t,
      const V71FinanceInsightsScreen(),
      '548-finance-insights-gauge',
    );
  });
  testWidgets('549 keypad composer', (t) async {
    await t.runAsync(_fonts);
    await _shoot(
      t,
      const V71FinanceKeypadScreen(),
      '549-finance-keypad-composer',
    );
  });
  testWidgets('550 wallet home arabic', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71WalletHomeScreen(), '550-wallet-home-arabic');
  });
  testWidgets('551 pay sheet over blur', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V71PaySheetScreen(), '551-wallet-pay-sheet-blur');
  });
}
