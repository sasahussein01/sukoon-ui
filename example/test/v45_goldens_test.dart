// v45-only golden capture: gen6-controls screens at 390x844 @3x,
// including the distribution sheet opened and undo stack after undo.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v45_screens.dart';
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



/// Undo history sheet open on gen6 screen, after one selective undo.
Future<void> _shootUndoSheet(WidgetTester tester, String name) async {
  await _settle(tester, const V45Gen6Screen());
  for (var i = 0; i < 8; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
    if (find.textContaining('فتح سجل الرجوع').evaluate().isNotEmpty) break;
  }
  final open = find.textContaining('فتح سجل الرجوع');
  expect(open, findsWidgets);
  await tester.ensureVisible(open.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(open.first);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  final undo = find.byKey(const ValueKey<String>('undo-history-undo-a'));
  if (undo.evaluate().isNotEmpty) {
    await tester.tap(undo.first);
    for (var i = 0; i < 4; i++) {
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
  testWidgets('359 hub', (t) => _shoot(t, V45HubScreen(onOpenV44: () {}), '359-v45-hub'));
  testWidgets('360 cinema controls', (t) => _shoot(t, const V45CinemaScreen(), '360-cinema-controls'));
  testWidgets('361 books controls', (t) => _shoot(t, const V45BooksScreen(), '361-books-controls'));
  testWidgets('362 museums dark', (t) => _shoot(t, const V45MuseumsDarkScreen(), '362-museums-dark'));
  testWidgets('363 gen6 controls', (t) => _shoot(t, const V45Gen6Screen(), '363-gen6-controls'));
  testWidgets('364 gen6 dark', (t) => _shoot(t, const V45Gen6Screen(dark: true), '364-gen6-dark'));
  testWidgets('365 undo history sheet', (t) => _shootUndoSheet(t, '365-undo-history-sheet'));
}
