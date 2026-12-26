// v46-only golden capture: gen7-controls screens at 390x844 @3x,
// including the distribution sheet opened and undo stack after undo.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v46_screens.dart';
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  for (var i = 0; i < 40; i++) {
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




Future<void> _shootScrolled(WidgetTester tester, String name) async {
  await _settle(tester, const V46Gen7Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> _shootUndo(WidgetTester tester, String name) async {
  await _settle(tester, const V46Gen7Screen());
  for (var i = 0; i < 10; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
    if (find.textContaining('إجراء جديد').evaluate().isNotEmpty) break;
  }
  final add = find.textContaining('إجراء جديد');
  if (add.evaluate().isNotEmpty) {
    await tester.ensureVisible(add.first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(add.first);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_fonts);
  testWidgets('366 hub', (t) => _shoot(t, V46HubScreen(onOpenV45: () {}), '366-v46-hub'));
  testWidgets('367 games controls', (t) => _shoot(t, const V46GamesScreen(), '367-games-controls'));
  testWidgets('368 podcast controls', (t) => _shoot(t, const V46PodcastScreen(), '368-podcast-controls'));
  testWidgets('369 social maps dark', (t) => _shoot(t, const V46SocialMapsDarkScreen(), '369-social-maps-dark'));
  testWidgets('370 gen7 controls', (t) => _shoot(t, const V46Gen7Screen(), '370-gen7-controls'));
  testWidgets('371 gen7 dark section', (t) => _shootScrolled(t, '371-gen7-dark-section'));
  testWidgets('372 undo island sync', (t) => _shootUndo(t, '372-undo-island-sync'));
}
