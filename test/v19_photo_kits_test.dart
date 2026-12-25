// Sukoon UI v19 (child B) tests: photo-theme extensions (icon theme,
// widget theme, palette harmony, animated calm backdrop) and kits v4
// (bank / health / learning) rendering + interaction at 390x844 RTL.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_photo_theme_v18.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_smart_backdrop_v18.dart';
import 'package:sukoon_ui/src/sukoon/v19/sukoon_kits_v19.dart';
import 'package:sukoon_ui/src/sukoon/v19/sukoon_photo_theme_ext_v19.dart';

Widget _wrap(Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: child),
      ),
    ),
  );
}

/// Phone viewport required by the v19 brief: 390x844, DPR 1.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  group('icon theme derivation', () {
    test('every sample palette passes WCAG AA, light and dark', () {
      for (final SukoonSamplePalette sample in SukoonPhotoThemeSamples.all) {
        for (final bool dark in <bool>[false, true]) {
          final SukoonPhotoIconTheme theme = sample.preset.iconTheme(
            dark: dark,
          );
          expect(theme.passesWcagAA, isTrue, reason: '${sample.id} dark=$dark');
          expect(theme.minTintContrast, greaterThanOrEqualTo(4.5));
          expect(theme.minDuotoneContrast, greaterThanOrEqualTo(4.5));
          expect(theme.duotones.length, SukoonIconRole.values.length);
          expect(theme.seedTintScale.length, 5);
          for (final SukoonDuotonePair pair in theme.duotones) {
            expect(pair.passesWcagAA, isTrue, reason: pair.role.name);
            expect(theme.pairFor(pair.role), same(pair));
            expect(theme.tintFor(pair.role), isNotNull);
          }
        }
      }
    });

    test('hostile palettes still derive readable icons', () {
      const List<List<Color>> hostile = <List<Color>>[
        <Color>[Color(0xFFFFFF00)], // pure yellow
        <Color>[Color(0xFF808080)], // flat grey
        <Color>[Color(0xFFFF00FF), Color(0xFF00FFFF)], // neon pair
        <Color>[], // empty -> sage fallback
      ];
      for (final List<Color> palette in hostile) {
        for (final bool dark in <bool>[false, true]) {
          final SukoonPhotoIconTheme theme =
              SukoonPhotoIconThemeEngine.fromPalette(palette, dark: dark);
          expect(theme.passesWcagAA, isTrue, reason: '$palette dark=$dark');
        }
      }
    });

    test('seed tint scale is ordered deep to pale in light mode', () {
      final SukoonPhotoIconTheme theme = SukoonPhotoThemeSamples
          .oliveCoast
          .preset
          .iconTheme();
      final List<double> lightness = theme.seedTintScale
          .map((Color c) => HSLColor.fromColor(c).lightness)
          .toList();
      for (int i = 1; i < lightness.length; i++) {
        expect(lightness[i], greaterThan(lightness[i - 1]));
      }
      // JSON is encodable and carries the contrast report.
      final Map<String, Object?> json = (jsonDecode(
        jsonEncode(theme.toJson()),
      ) as Map).cast<String, Object?>();
      expect(json['minDuotoneContrast'], isA<num>());
    });
  });

  group('widget theme derivation', () {
    test('home and lock pass AA on the composited ground', () {
      for (final SukoonSamplePalette sample in SukoonPhotoThemeSamples.all) {
        for (final bool darkHome in <bool>[false, true]) {
          final SukoonPhotoWidgetThemes themes = sample.preset.widgetThemes(
            darkHome: darkHome,
          );
          expect(themes.passesWcagAA, isTrue, reason: sample.id);
          expect(themes.home.kind, SukoonWidgetSurfaceKind.home);
          expect(themes.lock.kind, SukoonWidgetSurfaceKind.lock);
          expect(themes.lock.dark, isTrue);
          expect(
            themes.forKind(SukoonWidgetSurfaceKind.lock),
            same(themes.lock),
          );
          // Lock glass is thinner than home glass (photo breathes).
          expect(
            themes.lock.glassOpacity,
            lessThanOrEqualTo(themes.home.glassOpacity + 0.05),
          );
          expect(themes.home.textPrimaryContrast, greaterThanOrEqualTo(4.5));
          expect(themes.lock.accentContrast, greaterThanOrEqualTo(3.2));
          expect(themes.home.glassTokens.dark, darkHome);
          final BoxDecoration decoration = themes.home.decoration(
            TextDirection.rtl,
          );
          expect(decoration.border, isNotNull);
          expect(decoration.borderRadius, isNotNull);
          jsonEncode(themes.lock.toJson()); // must not throw
        }
      }
    });

    test('fromPalette matches preset derivation', () {
      final SukoonPhotoWidgetThemes a =
          SukoonPhotoWidgetThemeEngine.fromPalette(
            SukoonPhotoThemeSamples.desertDusk.colors,
          );
      final SukoonPhotoWidgetThemes b = SukoonPhotoThemeSamples
          .desertDusk
          .preset
          .widgetThemes();
      expect(a.home.textPrimary, b.home.textPrimary);
      expect(a.lock.effectiveGround, b.lock.effectiveGround);
    });
  });

  group('palette harmony', () {
    test('all variants pass WCAG and keep seed geometry', () {
      for (final SukoonSamplePalette sample in SukoonPhotoThemeSamples.all) {
        final List<SukoonHarmonyVariant> variants = sample.preset
            .harmonyVariants();
        expect(variants.length, SukoonPaletteHarmonyKind.values.length);
        for (final SukoonHarmonyVariant variant in variants) {
          expect(variant.passesWcag, isTrue, reason: variant.kind.name);
          expect(variant.minContrastLight, greaterThanOrEqualTo(4.5));
          expect(variant.minContrastDark, greaterThanOrEqualTo(4.5));
          expect(variant.accentContrast, greaterThanOrEqualTo(3.2));
          expect(variant.colors.length, variant.hues.length);
          expect(variant.colorsDark.length, variant.hues.length);
          // Saturation stays muted under the harmony cap (+ guard walk
          // preserves saturation, so the cap survives derivation).
          for (final Color color in variant.colors) {
            expect(
              HSLColor.fromColor(color).saturation,
              lessThanOrEqualTo(variant.kind.saturationCap + 0.02),
              reason: '${variant.kind.name} $color',
            );
          }
          jsonEncode(variant.toJson());
        }
      }
    });

    test('hue offsets are the classic geometries', () {
      final SukoonPhotoThemePreset preset =
          SukoonPhotoThemeSamples.oliveCoast.preset;
      double distance(double a, double b) {
        final double d = (a - b).abs() % 360;
        return d > 180 ? 360 - d : d;
      }

      final SukoonHarmonyVariant analogous = preset.harmony(
        SukoonPaletteHarmonyKind.analogous,
      );
      expect(distance(analogous.hues[1], analogous.seedHue), closeTo(0, 0.01));
      expect(distance(analogous.hues[0], analogous.seedHue), closeTo(30, 0.01));
      expect(distance(analogous.hues[2], analogous.seedHue), closeTo(30, 0.01));

      final SukoonHarmonyVariant complementary = preset.harmony(
        SukoonPaletteHarmonyKind.complementaryMuted,
      );
      expect(
        distance(complementary.hues[1], complementary.seedHue),
        closeTo(180, 0.01),
      );

      final SukoonHarmonyVariant triadic = preset.harmony(
        SukoonPaletteHarmonyKind.triadicMuted,
      );
      expect(distance(triadic.hues[1], triadic.seedHue), closeTo(120, 0.01));
      // +240° wraps: shortest-arc distance back to the seed is 120°.
      expect(distance(triadic.hues[2], triadic.seedHue), closeTo(120, 0.01));
      expect(distance(triadic.hues[1], triadic.hues[2]), closeTo(120, 0.01));
    });
  });

  group('animated calm backdrop logic', () {
    test('quantize throttles phase to discrete steps', () {
      expect(SukoonCalmBackdropMotion.quantize(0.0, 288), 0);
      expect(SukoonCalmBackdropMotion.quantize(0.5, 288), 0.5);
      // Two phases inside one step quantize identically (no repaint).
      expect(
        SukoonCalmBackdropMotion.quantize(0.5001, 288),
        SukoonCalmBackdropMotion.quantize(0.5030, 288),
      );
      expect(SukoonCalmBackdropMotion.quantize(1.25, 4), 0.25);
      expect(SukoonCalmBackdropMotion.stepsPerSecond, lessThanOrEqualTo(12));
    });

    test('field centers drift slowly and stay in frame', () {
      final List<Offset> a = SukoonCalmBackdropMotion.fieldCenters(0);
      final List<Offset> b = SukoonCalmBackdropMotion.fieldCenters(0.5);
      expect(a.length, 5);
      for (int i = 0; i < a.length; i++) {
        expect(a[i].dx, inInclusiveRange(0, 1));
        expect(a[i].dy, inInclusiveRange(0, 1));
        // Slow: half a cycle moves a field well under a quarter frame.
        expect((a[i] - b[i]).distance, lessThan(0.25));
      }
      // RTL mirrors the drift.
      final List<Offset> ltr = SukoonCalmBackdropMotion.fieldCenters(
        0.2,
        rtl: false,
      );
      final List<Offset> rtl = SukoonCalmBackdropMotion.fieldCenters(0.2);
      expect(rtl.first.dx, closeTo(1 - ltr.first.dx, 0.0001));
    });

    test('calm fields cap saturation and lean with day phase', () {
      const List<Color> neon = <Color>[
        Color(0xFFFF00FF),
        Color(0xFF00FF00),
        Color(0xFF0000FF),
      ];
      final List<Color> fields = SukoonCalmBackdropMotion.calmFields(neon);
      expect(fields.length, 5);
      for (final Color field in fields) {
        expect(HSLColor.fromColor(field).saturation, lessThanOrEqualTo(0.35));
      }
      final SukoonDayWash night = SukoonDayPhase.washAt(
        DateTime(2026, 12, 25, 23),
      );
      final List<Color> nightFields = SukoonCalmBackdropMotion.calmFields(
        neon,
        dark: true,
        wash: night,
      );
      expect(nightFields, isNot(fields));
      for (final Color field in nightFields) {
        expect(HSLColor.fromColor(field).lightness, lessThanOrEqualTo(0.43));
      }
      // Empty palette still yields five calm fields.
      expect(SukoonCalmBackdropMotion.calmFields(const <Color>[]).length, 5);
    });

    testWidgets('backdrop paints static under reduced motion', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          SukoonAnimatedCalmBackdrop(
            preset: SukoonPhotoThemeSamples.oliveCoast.preset,
            child: const Center(child: Text('هدوء')),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();
      expect(find.text('هدوء'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // No ticker is running: pumping time changes nothing / settles.
      await tester.pump(const Duration(seconds: 5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('backdrop animates when allowed, then disposes cleanly', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          SukoonAnimatedCalmBackdrop(
            palette: SukoonPhotoThemeSamples.sageGarden.colors,
            period: const Duration(seconds: 12),
            phase: SukoonDayPhase.golden,
            child: const Center(child: Text('غروب هادئ')),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('غروب هادئ'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('previews', () {
    testWidgets('icon + widget previews render RTL without overflow', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonPhotoThemePreset preset =
          SukoonPhotoThemeSamples.oliveCoast.preset;
      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SukoonPhotoIconThemePreview(
                  theme: preset.iconTheme(),
                  icons: const <IconData>[
                    Icons.home_rounded,
                    Icons.favorite_rounded,
                    Icons.school_rounded,
                    Icons.star_rounded,
                    Icons.settings_rounded,
                  ],
                ),
                const SizedBox(height: 20),
                SukoonPhotoWidgetPreview(themes: preset.widgetThemes()),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('الشاشة الرئيسية'), findsOneWidget);
      expect(find.text('شاشة القفل'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('kits v4 at 390x844', () {
    testWidgets('bank kit renders, filters and taps progress', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> actions = <String>[];
      await tester.pumpWidget(
        _wrap(
          SukoonBankKitV19(
            animateBackdrop: false,
            now: DateTime(2026, 12, 25, 10),
            onAction: actions.add,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('أهلاً، أحمد'), findsOneWidget);
      expect(find.text('٨٤٬٢٦٠٫٥٠ ج.م'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Hide/show balance.
      await tester.tap(find.byIcon(Icons.visibility_rounded));
      await tester.pump();
      expect(find.text('•••••• ج.م'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_off_rounded));
      await tester.pump();
      expect(find.text('٨٤٬٢٦٠٫٥٠ ج.م'), findsOneWidget);

      // Savings progress tap adds the simulated 500.
      await tester.scrollUntilVisible(
        find.text('اضغط الشريط لإضافة ٥٠٠ ج.م (محاكاة)'),
        200,
      );
      await tester.pump();
      // The hint text sits below the bar; nudge back so the bar itself
      // is inside the viewport before tapping it.
      await tester.drag(find.byType(ListView), const Offset(0, 160));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('إضافة ٥٠٠ جنيه لهدف الادخار'));
      await tester.pump();
      expect(actions, contains('goal:+500'));
      expect(find.textContaining('18900'), findsOneWidget);

      // Category filter narrows the transaction list.
      await tester.scrollUntilVisible(find.text('فواتير'), 200);
      await tester.ensureVisible(find.text('فواتير'));
      await tester.pump();
      await tester.tap(find.text('فواتير'));
      await tester.pump();
      expect(find.text('فاتورة الكهرباء'), findsOneWidget);
      expect(find.text('سوبر ماركت النيل'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('health kit renders, water and meds toggle', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> actions = <String>[];
      await tester.pumpWidget(
        _wrap(
          SukoonHealthKitV19(
            animateBackdrop: false,
            now: DateTime(2026, 12, 25, 9),
            onAction: actions.add,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('صحتك اليوم'), findsOneWidget);
      expect(find.text('5 من 8 أكواب'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(find.bySemanticsLabel('كوب ماء 7'), 200);
      await tester.tap(find.bySemanticsLabel('كوب ماء 7'));
      await tester.pump();
      expect(find.text('7 من 8 أكواب'), findsOneWidget);
      expect(actions, contains('water:7'));

      await tester.scrollUntilVisible(find.text('أوميغا ٣'), 200);
      await tester.tap(find.text('أوميغا ٣'));
      await tester.pump();
      expect(actions, contains('med:أوميغا ٣'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('learning kit renders, course progress and quiz work', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> actions = <String>[];
      await tester.pumpWidget(
        _wrap(
          SukoonLearningKitV19(
            animateBackdrop: false,
            now: DateTime(2026, 12, 25, 17),
            onAction: actions.add,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('تعلّم بهدوء'), findsOneWidget);
      expect(find.text('درس اليوم'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Start the lesson of the day.
      await tester.scrollUntilVisible(find.text('ابدأ'), 200);
      await tester.tap(find.text('ابدأ'));
      await tester.pump();
      expect(actions, contains('lesson:start'));

      // Category filter + progress tap completes a simulated lesson.
      await tester.scrollUntilVisible(find.text('لغات'), 200);
      await tester.tap(find.text('لغات'));
      await tester.pump();
      expect(find.text('إنجليزية المحادثة'), findsOneWidget);
      expect(find.text('Flutter من الصفر'), findsNothing);
      await tester.tap(find.bySemanticsLabel('إكمال درس من إنجليزية المحادثة'));
      await tester.pump();
      expect(actions, contains('course:+1:إنجليزية المحادثة'));
      expect(find.text('10/30'), findsOneWidget);

      // Quiz: correct answer gives calm feedback.
      await tester.scrollUntilVisible(find.text('فهم المستخدم وهدفه'), 200);
      await tester.tap(find.text('فهم المستخدم وهدفه'));
      await tester.pump();
      expect(actions, contains('quiz:صح'));
      expect(find.textContaining('أحسنت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all kits render dark + reduced motion without overflow', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      for (final Widget kit in <Widget>[
        const SukoonBankKitV19(dark: true),
        const SukoonHealthKitV19(dark: true),
        const SukoonLearningKitV19(dark: true),
      ]) {
        await tester.pumpWidget(_wrap(kit, reduceMotion: true));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$kit');
        // Scroll to the end: every section lays out at 390 wide.
        await tester.drag(find.byType(ListView), const Offset(0, -2400));
        await tester.pump();
        await tester.drag(find.byType(ListView), const Offset(0, -2400));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$kit scrolled');
      }
    });
  });
}
