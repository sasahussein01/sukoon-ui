// v48-only golden capture: gen9-controls screens at 390x844 @3x,
// including the dark section and the undo swipe preview held
// mid-drag (preview strip naming the next undo, past the
// commit threshold, finger still down).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v48_screens.dart';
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
  await _settle(tester, const V48Gen9Screen());
  for (var i = 0; i < 12; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -800));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Undo swipe-preview shot: gen9 starts with the newest
/// action already undone (preset, struck in the mini
/// history), scrolls to the island, then drags it toward
/// the reading end (leftward in RTL) past the commit
/// threshold and HOLDS — so the golden captures the preview
/// strip naming the next undo («سيتراجع عن: …» /
/// «اترك للتأكيد») while the finger is still down, before
/// release commits it. Releasing afterwards proves the
/// commit lands on the previewed entry.
Future<void> _shootUndoPreview(WidgetTester tester, String name) async {
  await _settle(tester, const V48Gen9Screen(presetUndone: true));
  for (var i = 0; i < 14; i++) {
    if (find.byType(SukoonUndoSwipePreviewV48).evaluate().isNotEmpty &&
        find.textContaining('اترجع عنه').evaluate().isNotEmpty) {
      break;
    }
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
  }
  final island = find.byType(SukoonUndoSwipePreviewV48);
  expect(island, findsWidgets);
  await tester.ensureVisible(island.first);
  await tester.pump(const Duration(milliseconds: 300));

  final center = tester.getCenter(island.first);
  final gesture = await tester.startGesture(center);
  // Step leftward (toward the reading end in RTL) so the
  // horizontal drag recognizer wins and the preview builds.
  for (var i = 0; i < 6; i++) {
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(
    find.textContaining('سيتراجع عن'),
    findsWidgets,
    reason: 'drag preview should name the next undo while held',
  );
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
  // Release past the threshold: the previewed undo commits.
  await gesture.up();
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets(
    '380 hub',
    (t) => _shoot(t, V48HubScreen(onOpenV47: () {}), '380-v48-hub'),
  );
  testWidgets(
    '381 mental controls',
    (t) => _shoot(t, const V48MentalScreen(), '381-mental-controls'),
  );
  testWidgets(
    '382 habits controls',
    (t) => _shoot(t, const V48HabitsScreen(), '382-habits-controls'),
  );
  testWidgets(
    '383 journal dark',
    (t) => _shoot(t, const V48JournalDarkScreen(), '383-journal-dark'),
  );
  testWidgets(
    '384 gen9 controls',
    (t) => _shoot(t, const V48Gen9Screen(), '384-gen9-controls'),
  );
  testWidgets('385 gen9 dark', (t) => _shootScrolled(t, '385-gen9-dark'));
  testWidgets(
    '386 undo swipe preview',
    (t) => _shootUndoPreview(t, '386-undo-swipe-preview'),
  );
}
