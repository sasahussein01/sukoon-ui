// v27-only golden capture (the full screenshots suite is heavy to
// compile; this renders the same screens at 390x844 @3x).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v27_screens.dart';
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
    '214 v27 hub',
    (t) => _shoot(t, const V27HubScreen(), '214-v27-hub'),
  );
  testWidgets(
    '215 archive index',
    (t) => _shoot(t, const V27ArchiveScreen(), '215-archive-index'),
  );
  testWidgets(
    '216 archive v14 rebuilt',
    (t) => _shoot(
      t,
      SukoonArchiveHubScreenV27(data: sukoonArchiveHubV27(14)!),
      '216-archive-v14-rebuilt',
    ),
  );
  testWidgets(
    '217 archive v25 rebuilt',
    (t) => _shoot(
      t,
      SukoonArchiveHubScreenV27(data: sukoonArchiveHubV27(25)!),
      '217-archive-v25-rebuilt',
    ),
  );
  testWidgets(
    '218 archive v22 rebuilt',
    (t) => _shoot(
      t,
      SukoonArchiveHubScreenV27(data: sukoonArchiveHubV27(22)!),
      '218-archive-v22-rebuilt',
    ),
  );
  testWidgets(
    '219 rejection voice',
    (t) => _shoot(t, const V27RejectionScreen(), '219-rejection-voice'),
  );
  testWidgets(
    '220 sleep morning',
    (t) => _shoot(t, const V27SleepMorningScreen(), '220-sleep-morning-island'),
  );
  testWidgets(
    '221 duet schedule',
    (t) => _shoot(t, const V27DuetScreen(), '221-duet-schedule'),
  );
  testWidgets(
    '222 playlist deeplink',
    (t) => _shoot(t, const V27PlaylistScreen(), '222-playlist-deeplink'),
  );
  testWidgets(
    '223 project zip',
    (t) => _shoot(t, const V27ProjectScreen(), '223-project-zip-png'),
  );
  testWidgets(
    '224 archive v11 rebuilt',
    (t) => _shoot(
      t,
      SukoonArchiveHubScreenV27(data: sukoonArchiveHubV27(11)!),
      '224-archive-v11-rebuilt',
    ),
  );
  testWidgets(
    '225 archive v18 rebuilt',
    (t) => _shoot(
      t,
      SukoonArchiveHubScreenV27(data: sukoonArchiveHubV27(18)!),
      '225-archive-v18-rebuilt',
    ),
  );
}
