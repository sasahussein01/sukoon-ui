// Sukoon UI v18 tests: smart photo backdrop analysis, day-phase wash,
// photo theme engine, contrast guard, platform exports, preview widget.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v17/sukoon_theme_studio_v17.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_photo_theme_v18.dart';
import 'package:sukoon_ui/src/sukoon/v18/sukoon_smart_backdrop_v18.dart';

/// Build an RGBA buffer; [paint] returns the colour at (x, y).
Uint8List _pixels(int width, int height, Color Function(int x, int y) paint) {
  final Uint8List bytes = Uint8List(width * height * 4);
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final Color c = paint(x, y);
      final int i = (y * width + x) * 4;
      bytes[i] = (c.r * 255).round();
      bytes[i + 1] = (c.g * 255).round();
      bytes[i + 2] = (c.b * 255).round();
      bytes[i + 3] = 255;
    }
  }
  return bytes;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  );
}

void main() {
  group('SukoonPhotoAnalyzer', () {
    test('dominant colour is the majority colour with its share', () {
      const Color sage = Color(0xFF3E5C48);
      const Color gold = Color(0xFFB9975B);
      final SukoonPhotoAnalysis a = SukoonPhotoAnalyzer.analyze(
        _pixels(40, 40, (int x, int y) => x < 30 ? sage : gold),
        40,
        40,
      );
      expect(a.dominantColors.first.color, sage);
      expect(a.dominantColors.first.share, closeTo(0.75, 0.02));
      expect(a.palette.length, greaterThanOrEqualTo(2));
      expect(a.sampleCount, 1600);
    });

    test('calm region picks the flat quadrant over noisy saturated area', () {
      const Color flat = Color(0xFF9DBE9F);
      final SukoonPhotoAnalysis a = SukoonPhotoAnalyzer.analyze(
        _pixels(64, 64, (int x, int y) {
          if (x < 32 && y < 32) return flat; // calm top-left quadrant
          // Busy saturated checkerboard everywhere else.
          return (x + y).isEven
              ? const Color(0xFFFF0000)
              : const Color(0xFF0000FF);
        }),
        64,
        64,
      );
      expect(a.calmRegion.center.dx, lessThan(0.5));
      expect(a.calmRegion.center.dy, lessThan(0.5));
      expect(a.calmRegion.width, 0.25);
      expect(a.calmScore, lessThan(0.2));
      expect(a.calmAverageColor, flat);
      expect(a.calmAlignment.x, lessThan(0));
      expect(a.calmAlignment.y, lessThan(0));
    });

    test('flat saturated area loses to flat desaturated area', () {
      final SukoonPhotoAnalysis a = SukoonPhotoAnalyzer.analyze(
        _pixels(
          64,
          32,
          (int x, int y) =>
              x < 32 ? const Color(0xFFFF0000) : const Color(0xFFB8B4A6),
        ),
        64,
        32,
      );
      expect(a.calmRegion.center.dx, greaterThan(0.5));
    });

    test('luminance and suggested text tone follow brightness', () {
      final SukoonPhotoAnalysis white = SukoonPhotoAnalyzer.analyze(
        _pixels(8, 8, (int x, int y) => const Color(0xFFFFFFFF)),
        8,
        8,
      );
      expect(white.averageLuminance, closeTo(1, 0.01));
      expect(white.suggestedTextTone, SukoonTextTone.darkInk);
      expect(white.isDarkBackdrop, isFalse);

      final SukoonPhotoAnalysis black = SukoonPhotoAnalyzer.analyze(
        _pixels(8, 8, (int x, int y) => const Color(0xFF000000)),
        8,
        8,
      );
      expect(black.averageLuminance, closeTo(0, 0.01));
      expect(black.suggestedTextTone, SukoonTextTone.lightInk);
      expect(black.isDarkBackdrop, isTrue);
    });

    test('mid-tone photo gets a firmer scrim than a clear one', () {
      final SukoonPhotoAnalysis grey = SukoonPhotoAnalyzer.analyze(
        _pixels(8, 8, (int x, int y) => const Color(0xFF8A8A8A)),
        8,
        8,
      );
      final SukoonPhotoAnalysis white = SukoonPhotoAnalyzer.analyze(
        _pixels(8, 8, (int x, int y) => const Color(0xFFFFFFFF)),
        8,
        8,
      );
      expect(grey.scrimOpacity, greaterThan(white.scrimOpacity));
      expect(grey.scrimOpacity, inInclusiveRange(0.06, 0.45));
    });

    test('invalid buffers throw', () {
      expect(
        () => SukoonPhotoAnalyzer.analyze(Uint8List(10), 8, 8),
        throwsArgumentError,
      );
      expect(
        () => SukoonPhotoAnalyzer.analyze(Uint8List(0), 0, 8),
        throwsArgumentError,
      );
      expect(
        () => SukoonPhotoAnalyzer.analyze(Uint8List(8 * 8 * 4), 8, 8),
        throwsArgumentError, // fully transparent
      );
    });

    test('analysis JSON round-trips through jsonEncode', () {
      final SukoonPhotoAnalysis a = SukoonPhotoAnalyzer.analyze(
        _pixels(16, 16, (int x, int y) => const Color(0xFF5B6B3F)),
        16,
        16,
      );
      final Map<String, Object?> json =
          jsonDecode(jsonEncode(a.toJson())) as Map<String, Object?>;
      expect(json['suggestedTextTone'], isNotNull);
      expect(json['calmRegion'], isA<Map<String, Object?>>());
    });
  });

  group('SukoonDayPhase', () {
    test('hour mapping covers all six phases', () {
      expect(SukoonDayPhase.fromHour(6), SukoonDayPhase.dawn);
      expect(SukoonDayPhase.fromHour(9), SukoonDayPhase.morning);
      expect(SukoonDayPhase.fromHour(13), SukoonDayPhase.noon);
      expect(SukoonDayPhase.fromHour(17), SukoonDayPhase.golden);
      expect(SukoonDayPhase.fromHour(19), SukoonDayPhase.dusk);
      expect(SukoonDayPhase.fromHour(23), SukoonDayPhase.night);
      expect(SukoonDayPhase.fromHour(2), SukoonDayPhase.night);
      expect(
        SukoonDayPhase.fromDateTime(DateTime(2026, 12, 25, 17, 30)),
        SukoonDayPhase.golden,
      );
    });

    test('wash interpolates smoothly and night is deepest', () {
      final SukoonDayWash noon = SukoonDayPhase.washAt(
        DateTime(2026, 12, 25, 13),
      );
      final SukoonDayWash night = SukoonDayPhase.washAt(
        DateTime(2026, 12, 25, 23),
      );
      expect(night.opacity, greaterThan(noon.opacity));
      // Ten minutes apart never jumps.
      final SukoonDayWash a = SukoonDayPhase.washAt(
        DateTime(2026, 12, 25, 17, 55),
      );
      final SukoonDayWash b = SukoonDayPhase.washAt(
        DateTime(2026, 12, 25, 18, 5),
      );
      expect((a.opacity - b.opacity).abs(), lessThan(0.05));
      // Across midnight stays smooth too.
      final SukoonDayWash late = SukoonDayPhase.washAt(
        DateTime(2026, 12, 25, 23, 55),
      );
      final SukoonDayWash early = SukoonDayPhase.washAt(
        DateTime(2026, 12, 26, 0, 5),
      );
      expect((late.opacity - early.opacity).abs(), lessThan(0.05));
    });
  });

  group('SukoonContrastGuard', () {
    test('light on light is darkened to WCAG AA', () {
      const Color bg = Color(0xFFF4F1E6);
      final Color fixed = SukoonContrastGuard.ensureContrast(
        const Color(0xFFE8D98A),
        bg,
      );
      expect(SukoonContrastGuard.ratio(fixed, bg), greaterThanOrEqualTo(4.5));
      // Hue family preserved (still yellow-ish, just deeper).
      expect(HSLColor.fromColor(fixed).hue, inInclusiveRange(35, 65));
    });

    test('dark on dark is lightened to WCAG AA', () {
      const Color bg = Color(0xFF10160F);
      final Color fixed = SukoonContrastGuard.ensureContrast(
        const Color(0xFF24382A),
        bg,
      );
      expect(SukoonContrastGuard.ratio(fixed, bg), greaterThanOrEqualTo(4.5));
    });

    test('already-passing colour is unchanged', () {
      const Color ink = Color(0xFF1E241E);
      expect(
        SukoonContrastGuard.ensureContrast(ink, const Color(0xFFF4F1E6)),
        ink,
      );
    });
  });

  group('SukoonPhotoThemeEngine', () {
    final SukoonPhotoThemePreset preset =
        SukoonPhotoThemeSamples.oliveCoast.preset;

    test('preset roles are contrast-guarded on their surfaces', () {
      for (final Color role in <Color>[
        preset.primary,
        preset.secondary,
        preset.tertiary,
      ]) {
        expect(
          SukoonContrastGuard.ratio(role, preset.surfaceLight),
          greaterThanOrEqualTo(4.5),
        );
      }
      for (final Color role in <Color>[
        preset.primaryDark,
        preset.secondaryDark,
        preset.tertiaryDark,
      ]) {
        expect(
          SukoonContrastGuard.ratio(role, preset.surfaceDark),
          greaterThanOrEqualTo(4.5),
        );
      }
      expect(
        SukoonContrastGuard.ratio(preset.inkLight, preset.surfaceLight),
        greaterThanOrEqualTo(7),
      );
      expect(
        SukoonContrastGuard.ratio(preset.inkDark, preset.surfaceDark),
        greaterThanOrEqualTo(7),
      );
      expect(
        SukoonContrastGuard.ratio(preset.onPrimary, preset.primary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test(
      'surfaces sit in ivory / olive-night bands, accent stays gold-ish',
      () {
        expect(
          HSLColor.fromColor(preset.surfaceLight).lightness,
          greaterThan(0.85),
        );
        expect(HSLColor.fromColor(preset.surfaceDark).lightness, lessThan(0.2));
        expect(HSLColor.fromColor(preset.accent).hue, inInclusiveRange(25, 60));
        expect(
          HSLColor.fromColor(preset.accentDark).hue,
          inInclusiveRange(25, 60),
        );
        // Primary keeps the olive/sage hue family of the source photo.
        expect(
          HSLColor.fromColor(preset.primary).hue,
          inInclusiveRange(70, 170),
        );
      },
    );

    test('fromPixels derives a preset from synthetic photo', () {
      final SukoonPhotoThemePreset p = SukoonPhotoThemeEngine.fromPixels(
        _pixels(
          48,
          48,
          (int x, int y) =>
              y < 24 ? const Color(0xFF9A5B43) : const Color(0xFF3A2E2A),
        ),
        48,
        48,
        name: 'غسق تجريبي',
      );
      expect(p.name, 'غسق تجريبي');
      expect(p.sourcePalette, isNotEmpty);
      expect(p.recipe().seed, p.primary);
      expect(p.recipe(dark: true).dark, isTrue);
      expect(p.glassTokens(dark: true).dark, isTrue);
      expect(p.colorScheme().primary, p.primary);
      expect(p.colorScheme(dark: true).surface, p.surfaceDark);
      expect(p.backdropWashDark.dark, isTrue);
    });

    test('grey photo still yields a calm readable preset', () {
      final SukoonPhotoThemePreset p = SukoonPhotoThemeEngine.fromPalette(
        const <Color>[Color(0xFF8A8A8A), Color(0xFF555555)],
      );
      expect(
        SukoonContrastGuard.ratio(p.primary, p.surfaceLight),
        greaterThanOrEqualTo(4.5),
      );
      expect(HSLColor.fromColor(p.accent).hue, inInclusiveRange(25, 60));
    });

    test('samples are three distinct named presets', () {
      expect(SukoonPhotoThemeSamples.all.length, 3);
      final Set<String> names = <String>{
        for (final SukoonSamplePalette s in SukoonPhotoThemeSamples.all)
          s.nameAr,
      };
      expect(names.length, 3);
      final Set<int> seeds = <int>{
        for (final SukoonSamplePalette s in SukoonPhotoThemeSamples.all)
          s.preset.seed.toARGB32(),
      };
      expect(seeds.length, 3);
    });
  });

  group('SukoonPhotoThemeExporter', () {
    final SukoonPhotoThemePreset preset =
        SukoonPhotoThemeSamples.desertDusk.preset;

    test('every platform export carries the full role set', () {
      final String dart = preset.export(SukoonExportPlatform.dart);
      expect(dart, contains('static const Color primary'));
      expect(dart, contains('surfaceDark'));
      expect(dart, contains('backdropDarkBottom'));
      expect(dart, contains('SukoonThemeRecipe'));

      final String css = preset.export(SukoonExportPlatform.css);
      expect(css, contains('--sukoon-primary:'));
      expect(css, contains('--sukoon-surface-dark:'));
      expect(css, contains('--sukoon-glass-tint-light:'));
      expect(css, contains('prefers-color-scheme: dark'));

      final String kotlin = preset.export(SukoonExportPlatform.kotlin);
      expect(kotlin, contains('val SukoonPrimary = Color(0x'));
      expect(kotlin, contains('SukoonSurfaceDark'));
      expect(kotlin, contains('SukoonAccentDark'));

      final String swift = preset.export(SukoonExportPlatform.swift);
      expect(swift, contains('static let sukoonPrimary'));
      expect(swift, contains('sukoonSurfaceDark'));
      expect(swift, contains('sukoonGlassTintDark'));

      final String ts = preset.export(SukoonExportPlatform.typescript);
      expect(ts, contains('sukoonPhotoTheme'));
      expect(ts, contains('primary:'));
      expect(ts, contains('surfaceDark:'));
      expect(ts, contains('backdropLightTop:'));
    });

    test('JSON export parses and contains keys', () {
      final Map<String, Object?> json = jsonDecode(
        preset.export(SukoonExportPlatform.json),
      ) as Map<String, Object?>;
      for (final String key in <String>[
        'seed',
        'primary',
        'secondary',
        'tertiary',
        'accent',
        'surfaceLight',
        'surfaceDark',
        'inkLight',
        'inkDark',
        'glassTintLight',
        'glassTintDark',
        'backdropLight',
        'backdropDark',
        'sourcePalette',
      ]) {
        expect(json.containsKey(key), isTrue, reason: 'missing $key');
      }
      expect(json['name'], 'غسق الصحراء');
    });
  });

  group('widgets', () {
    testWidgets('smart backdrop procedural fallback renders child RTL', (
      WidgetTester tester,
    ) async {
      final SukoonPhotoAnalysis analysis = SukoonPhotoAnalyzer.analyze(
        _pixels(32, 32, (int x, int y) => const Color(0xFF3E5C48)),
        32,
        32,
      );
      await tester.pumpWidget(
        _wrap(
          SukoonSmartBackdrop(
            analysis: analysis,
            palette: SukoonPhotoThemeSamples.sageGarden.colors,
            now: DateTime(2026, 12, 25, 17, 30),
            child: Center(
              child: Text(
                'خلفية ذكية',
                style: TextStyle(color: analysis.suggestedInk),
              ),
            ),
          ),
        ),
      );
      expect(find.text('خلفية ذكية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('photo theme preview shows swatches and light/dark UI', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SukoonPhotoThemePreview(
                preset: SukoonPhotoThemeSamples.oliveCoast.preset,
              ),
            ),
          ),
        ),
      );
      expect(find.text('ساحل الزيتون'), findsOneWidget);
      expect(find.text('أساسي'), findsOneWidget);
      expect(find.text('فاتح'), findsOneWidget);
      expect(find.text('داكن'), findsOneWidget);
      expect(find.text('صباح السكون'), findsNWidgets(2));
      expect(find.text('ابدأ'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });
}
