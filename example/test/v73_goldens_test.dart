// v73 golden capture: NO fake system bars in these screens (the
// phone owns its bars; simulation is screenshot-only and these
// screens do not use it at all).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v73_screens.dart';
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
  testWidgets('564 v73 hub', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, V73HubScreen(onOpenV72: () {}), '564-v73-hub');
  });
  testWidgets('565 zakat prayer', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V73ZakatScreen(), '565-zakat-prayer');
  });
  testWidgets('566 poll leaderboard', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V73SocialScreen(), '566-poll-leaderboard');
  });
  testWidgets('567 receipt copy', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V73ReceiptScreen(), '567-receipt-copy');
  });
  testWidgets('568 inbox', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V73InboxScreen(), '568-notification-inbox');
  });
  testWidgets('569 forms dark', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V73FormsScreen(), '569-forms-dark');
  });
  testWidgets('570 arabic utilities', (t) async {
    await t.runAsync(_fonts);
    await _shoot(t, const V73ArabicScreen(), '570-arabic-utilities');
  });
}
