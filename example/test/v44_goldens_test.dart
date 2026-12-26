// v44-only golden capture: gen5-controls screens at 390x844 @3x,
// including the distribution sheet opened and undo stack after undo.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v44_screens.dart';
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


/// Distribution sheet open on the news screen.
Future<void> _shootSheetOpen(WidgetTester tester, String name) async {
  await _settle(tester, const V44NewsScreen());
  final edit = find.byKey(const ValueKey<String>('range-distribution-edit'));
  expect(edit, findsWidgets);
  await tester.ensureVisible(edit.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(edit.first);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Undo stack after one undo on the hub: island shows previous action.
Future<void> _shootUndo(WidgetTester tester, String name) async {
  await _settle(tester, V44HubScreen(onOpenV43: () {}));
  for (var i = 0; i < 6; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 300));
    if (find
        .byKey(const ValueKey<String>('seed-undo-stack-button'))
        .evaluate()
        .isNotEmpty) {
      break;
    }
  }
  final undo = find.byKey(const ValueKey<String>('seed-undo-stack-button'));
  expect(undo, findsWidgets);
  await tester.ensureVisible(undo.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(undo.first);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_fonts);
  testWidgets('352 hub', (t) => _shoot(t, V44HubScreen(onOpenV43: () {}), '352-v44-hub'));
  testWidgets('353 news controls', (t) => _shoot(t, const V44NewsScreen(), '353-news-controls'));
  testWidgets('354 sports controls', (t) => _shoot(t, const V44SportsScreen(), '354-sports-controls'));
  testWidgets('355 real estate dark', (t) => _shoot(t, const V44RealEstateScreen(), '355-real-estate-dark'));
  testWidgets('356 gen5 controls', (t) => _shoot(t, const V44Gen5Screen(), '356-gen5-controls'));
  testWidgets('357 distribution sheet open', (t) => _shootSheetOpen(t, '357-distribution-sheet-open'));
  testWidgets('358 undo stack', (t) => _shootUndo(t, '358-undo-stack'));
}
