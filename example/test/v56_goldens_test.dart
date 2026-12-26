// v56-only golden capture: gen17-controls screens at
// 390x844 @3x, including the dark section and the
// nine-stage undo swipe preview held mid-drag (preview
// strip naming «٩ خطوات» with its counter past the
// deepest threshold, finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v56_screens.dart';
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
  await _settle(tester, const V56Gen17Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Nine-stage undo preview shot: gen17 starts with the
/// newest action already undone (preset, struck in the
/// mini history), scrolls to the island, then drags it
/// toward the reading end (leftward in RTL) deep past the
/// nineh-stage threshold and HOLDS — so the golden
/// captures the preview strip naming «٩ خطوات» while
/// the finger is still down, before release commits all
/// nine steps. Releasing afterwards proves the commit.
Future<void> _shootUndoNineStage(WidgetTester tester, String name) async {
  await _settle(tester, const V56Gen17Screen(presetUndone: true));
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreview9V56).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreview9V56);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) deep
  // past the nineh threshold so the preview builds to
  // nine steps (440px total, past the 384px compact threshold).
  for (var i = 0; i < 25; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('٩ خطوات'),
    findsWidgets,
    reason: 'deep drag preview should name nine steps while held',
  );
  expect(
    find.textContaining('٩/٩'),
    findsWidgets,
    reason: 'counter chip should read nine of nine while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the deepest threshold: all nine commit.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '436 hub',
    (t) => _shoot(t, V56HubScreen(onOpenV55: () {}), '436-v56-hub'),
  );
  testWidgets(
    '437 notes controls',
    (t) => _shoot(t, const V56NotesScreen(), '437-notes-controls'),
  );
  testWidgets(
    '438 study controls',
    (t) => _shoot(t, const V56StudyScreen(), '438-study-controls'),
  );
  testWidgets(
    '439 adhkar dark',
    (t) => _shoot(t, const V56AdhkarDarkScreen(), '439-adhkar-dark'),
  );
  testWidgets(
    '440 gen17 controls',
    (t) => _shoot(t, const V56Gen17Screen(), '440-gen17-controls'),
  );
  testWidgets('441 gen17 dark', (t) => _shootScrolled(t, '441-gen17-dark'));
  testWidgets(
    '442 undo nine-stage counter preview',
    (t) => _shootUndoNineStage(t, '442-undo-nine-stage-counter-preview'),
  );
}
