// v27-only golden capture (the full screenshots suite is heavy to
// compile; this renders the same screens at 390x844 @3x).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v36_screens.dart';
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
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
  testWidgets(
    '291 v36 hub',
    (t) => _shoot(t, const V36HubScreen(), '291-v36-hub'),
  );
  testWidgets(
    '292 mental',
    (t) => _shoot(t, const V36MentalScreen(), '292-mental-health-kit'),
  );
  testWidgets(
    '293 habits',
    (t) => _shoot(t, const V36HabitsScreen(), '293-habits-kit'),
  );
  testWidgets(
    '294 journal dark',
    (t) => _shoot(t, const V36JournalScreen(), '294-journal-dark'),
  );
  testWidgets(
    '295 templates',
    (t) => _shoot(t, const V36TemplatesScreen(), '295-templates-v36'),
  );
  testWidgets(
    '296 smart',
    (t) => _shoot(t, const V36SmartScreen(), '296-voice-karaoke-pricing'),
  );
  testWidgets(
    '297 legacy lock',
    (t) =>
        _shoot(t, const V36LegacyScreen(), '297-legacy-lockscreen-recomposed'),
  );
  testWidgets(
    '298 legacy wallet',
    (t) => _shoot(
      t,
      const V36LegacyWalletScreen(),
      '298-legacy-wallet-recomposed',
    ),
  );
}
