// v43-only golden capture (the full screenshots suite is heavy to
// compile; this renders the gen4-controls screens at 390x844 @3x,
// including the range sheet opened, a quad scene re-picked by tap,
// and the seed-undo window held open after confirming).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_demo/v43_screens.dart';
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

/// Range sheet open: tap the education screen's range row so the
/// sheet slides up, let it land, then capture it open.
Future<void> _shootRangeSheetOpen(WidgetTester tester, String name) async {
  await _settle(tester, const V43EducationScreen());
  final sheet = find.byType(SukoonRangeSheetV43).first;
  expect(sheet, findsOneWidget);
  await tester.ensureVisible(sheet);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(find.byKey(const ValueKey<String>('range-value-row')));
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Quad preview re-picked: tap a different scene quadrant on the
/// hub (bottom-start quadrant, away from the initial pick) and
/// capture the preview with the new scene selected.
Future<void> _shootQuadPreview(WidgetTester tester, String name) async {
  await _settle(tester, const V43HubScreen());
  final preview = find.byType(SukoonQuadScenePreviewV43).first;
  expect(preview, findsOneWidget);
  await tester.ensureVisible(preview);
  await tester.pump(const Duration(milliseconds: 300));
  final rect = tester.getRect(preview);
  await tester.tapAt(
    Offset(rect.left + rect.width * 0.25, rect.bottom - rect.height * 0.25),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

/// Seed undo window: tap the hub's seed confirm and capture while
/// the undo affordance is showing — confirmed, but still reversible.
Future<void> _shootSeedUndo(WidgetTester tester, String name) async {
  await _settle(tester, const V43HubScreen());
  final undo = find.byType(SukoonSeedUndoV43).first;
  expect(undo, findsOneWidget);
  await tester.ensureVisible(undo);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(undo);
  for (var i = 0; i < 18; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

void main() {
  setUpAll(_fonts);
  testWidgets('344 hub', (t) => _shoot(t, const V43HubScreen(), '344-v43-hub'));
  testWidgets(
    '345 education controls',
    (t) => _shoot(t, const V43EducationScreen(), '345-education-controls'),
  );
  testWidgets(
    '346 finance dark controls',
    (t) => _shoot(t, const V43FinanceScreen(), '346-finance-dark-controls'),
  );
  testWidgets(
    '347 social controls',
    (t) => _shoot(t, const V43SocialScreen(), '347-social-controls'),
  );
  testWidgets(
    '348 gen4 controls',
    (t) => _shoot(t, const V43Gen4Screen(), '348-gen4-controls'),
  );
  testWidgets(
    '349 range sheet open',
    (t) => _shootRangeSheetOpen(t, '349-range-sheet-open'),
  );
  testWidgets(
    '350 quad preview',
    (t) => _shootQuadPreview(t, '350-quad-preview'),
  );
  testWidgets('351 seed undo', (t) => _shootSeedUndo(t, '351-seed-undo'));
}
