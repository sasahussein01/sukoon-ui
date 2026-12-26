// v47-only golden capture: gen8-controls screens at 390x844 @3x,
// including the dark section and undo island history after undo.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v47_screens.dart';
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
  await _settle(tester, const V47Gen8Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Undo history shot: gen8 starts with the newest action
/// already undone (preset), scrolls to the island, then taps
/// its undo control if one is exposed so a second entry
/// strikes through — sequential undo, visible in the mini
/// history. The preset alone guarantees a struck entry.
Future<void> _shootUndo(WidgetTester tester, String name) async {
  await _settle(tester, const V47Gen8Screen(presetUndone: true));
  for (var i = 0; i < 12; i++) {
    if (find.byType(SukoonUndoIslandHistoryV47).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoIslandHistoryV47);
  if (island.evaluate().isNotEmpty) {
    await tester.ensureVisible(island.first);
    await tester.pump(const Duration(milliseconds: 300));
  }
  final undoIcon = find.descendant(
    of: island.first,
    matching: find.byIcon(Icons.undo_rounded),
  );
  final undoText = find.descendant(
    of: island.first,
    matching: find.text('تراجع'),
  );
  final undo = undoIcon.evaluate().isNotEmpty ? undoIcon : undoText;
  if (undo.evaluate().isNotEmpty) {
    await tester.tap(undo.first, warnIfMissed: false);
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
  testWidgets(
    '373 hub',
    (t) => _shoot(t, V47HubScreen(onOpenV46: () {}), '373-v47-hub'),
  );
  testWidgets(
    '374 gardens controls',
    (t) => _shoot(t, const V47GardensScreen(), '374-gardens-controls'),
  );
  testWidgets(
    '375 pets controls',
    (t) => _shoot(t, const V47PetsScreen(), '375-pets-controls'),
  );
  testWidgets(
    '376 volunteer dark',
    (t) => _shoot(t, const V47VolunteerDarkScreen(), '376-volunteer-dark'),
  );
  testWidgets(
    '377 gen8 controls',
    (t) => _shoot(t, const V47Gen8Screen(), '377-gen8-controls'),
  );
  testWidgets('378 gen8 dark', (t) => _shootScrolled(t, '378-gen8-dark'));
  testWidgets(
    '379 undo swipe history',
    (t) => _shootUndo(t, '379-undo-swipe-history'),
  );
}
