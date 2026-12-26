// v27-only golden capture (the full screenshots suite is heavy to
// compile; this renders the same screens at 390x844 @3x).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v31_screens.dart';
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
    '250 v31 hub',
    (t) => _shoot(t, const V31HubScreen(), '250-v31-hub'),
  );
  testWidgets(
    '251 education kit',
    (t) => _shoot(t, const V31EducationScreen(), '251-education-kit'),
  );
  testWidgets(
    '252 finance kit',
    (t) => _shoot(t, const V31FinanceScreen(), '252-finance-kit'),
  );
  testWidgets(
    '253 productivity dark',
    (t) => _shoot(
      t,
      const V31ProductivityScreen(dark: true),
      '253-productivity-dark',
    ),
  );
  testWidgets(
    '254 morning personal',
    (t) => _shoot(t, const V31MorningScreen(), '254-morning-personal'),
  );
  testWidgets(
    '255 duet segments',
    (t) => _shoot(t, const V31DuetScreen(), '255-duet-segments'),
  );
  testWidgets(
    '256 audience ticket',
    (t) => _shoot(t, const V31AudienceScreen(), '256-audience-ticket'),
  );
  testWidgets(
    '257 templates v31',
    (t) => _shoot(t, const V31TemplatesScreen(), '257-templates-v31'),
  );
}
