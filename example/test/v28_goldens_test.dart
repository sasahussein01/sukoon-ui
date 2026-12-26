// v27-only golden capture (the full screenshots suite is heavy to
// compile; this renders the same screens at 390x844 @3x).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v28_screens.dart';
import 'package:sukoon_demo/v28_smart_screens.dart';
import 'package:sukoon_demo/v28_subscreens.dart';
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
  testWidgets('226 v28 hub', (t) => _shoot(t, const V28HubScreen(), '226-v28-hub'));
  testWidgets('227 subscreens index', (t) => _shoot(t, const SukoonV28SubHubScreen(), '227-subscreens-index'));
  testWidgets('228 wallet send recomposed', (t) => _shoot(t, SukoonLegacySubScreenV28(data: SukoonLegacySubScreensV28.byId('wallet-send')!), '228-wallet-send-recomposed'));
  testWidgets('229 wallet send dark', (t) => _shoot(t, SukoonLegacySubScreenV28(data: SukoonLegacySubScreensV28.byId('wallet-send')!, dark: true), '229-wallet-send-dark'));
  testWidgets('230 agent thread recomposed', (t) => _shoot(t, SukoonLegacySubScreenV28(data: SukoonLegacySubScreensV28.byId('agent-thread')!), '230-agent-thread-recomposed'));
  testWidgets('231 music kit recomposed', (t) => _shoot(t, SukoonLegacySubScreenV28(data: SukoonLegacySubScreensV28.byId('kit-music')!), '231-music-kit-recomposed'));
  testWidgets('232 dark archive', (t) => _shoot(t, const SukoonArchiveDarkScreenV28(), '232-dark-archive'));
  testWidgets('233 smart hub', (t) => _shoot(t, const SukoonV28SmartHubScreen(), '233-smart-hub'));
}
