// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v18 — a full theme from one photo.
///
/// [SukoonPhotoThemeEngine] takes a palette (or raw pixels, via the
/// v18 [SukoonPhotoAnalyzer]) and derives a complete calm preset:
/// seed, primary/secondary/tertiary (light + dark lifts), a gold-ish
/// accent harmonized toward the photo's hue, ivory/olive-night
/// surfaces, glass tints and v17 calm backdrop washes. Every text
/// colour passes through [SukoonContrastGuard], which walks HSL
/// lightness until WCAG contrast is met — a photo can suggest a
/// theme, it can never make it unreadable. No glow anywhere.
///
/// Presets export to every platform (Dart, CSS variables, Kotlin
/// Compose, SwiftUI, React Native TS, tokens JSON) through
/// [SukoonPhotoThemeExporter], reusing v17's [SukoonExportPlatform].
/// [SukoonPhotoThemeSamples] ships three ready palettes so demos work
/// without a photo, and [SukoonPhotoThemePreview] renders swatches
/// plus a mini glass UI in light and dark.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart' show Brightness, ColorScheme;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';
import '../sukoon_tokens.dart';
import '../v17/sukoon_photo_backdrop_v17.dart';
import '../v17/sukoon_theme_studio_v17.dart';
import 'sukoon_smart_backdrop_v18.dart';

/// WCAG contrast guard: adjusts a colour's lightness (hue and
/// saturation preserved) until it reads on its background.
abstract final class SukoonContrastGuard {
  /// WCAG contrast ratio between [a] and [b] (1–21).
  static double ratio(Color a, Color b) =>
      SukoonCalmWashExtractor.contrastRatio(a, b);

  /// Whether [foreground] already meets [minRatio] on [background].
  static bool passes(
    Color foreground,
    Color background, {
    double minRatio = 4.5,
  }) => ratio(foreground, background) >= minRatio;

  /// The better-reading of the two Sukoon inks on [background].
  static Color bestInkOn(Color background) =>
      ratio(SukoonGlassColors.ink, background) >=
          ratio(SukoonGlassColors.inkDark, background)
      ? SukoonGlassColors.ink
      : SukoonGlassColors.inkDark;

  /// Walk [foreground]'s HSL lightness away from [background] (both
  /// directions are tried, nearest passing colour wins) until the
  /// contrast reaches [minRatio]. Already-passing colours are
  /// returned unchanged; if no lightness can pass (mid-tone on
  /// mid-tone), the better of black/white is returned instead.
  static Color ensureContrast(
    Color foreground,
    Color background, {
    double minRatio = 4.5,
  }) {
    if (passes(foreground, background, minRatio: minRatio)) {
      return foreground;
    }
    final HSLColor hsl = HSLColor.fromColor(foreground);
    final bool darkenFirst =
        SukoonPhotoAnalyzer.relativeLuminance(background) >
        SukoonPhotoAnalyzer.relativeLuminance(foreground);
    for (int step = 1; step <= 60; step++) {
      final double delta = step * 0.016;
      final List<double> candidates = darkenFirst
          ? <double>[hsl.lightness - delta, hsl.lightness + delta]
          : <double>[hsl.lightness + delta, hsl.lightness - delta];
      for (final double lightness in candidates) {
        if (lightness < 0.02 || lightness > 0.98) continue;
        final Color candidate = hsl
            .withLightness(lightness)
            .toColor()
            .withValues(alpha: foreground.a);
        if (passes(candidate, background, minRatio: minRatio)) {
          return candidate;
        }
      }
    }
    const Color black = Color(0xFF000000);
    const Color white = Color(0xFFFFFFFF);
    return ratio(black, background) >= ratio(white, background) ? black : white;
  }
}

/// A complete calm theme preset derived from one photo/palette.
@immutable
class SukoonPhotoThemePreset {
  const SukoonPhotoThemePreset({
    required this.name,
    required this.seed,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.accent,
    required this.primaryDark,
    required this.secondaryDark,
    required this.tertiaryDark,
    required this.accentDark,
    required this.surfaceLight,
    required this.surfaceDark,
    required this.inkLight,
    required this.inkDark,
    required this.glassTintLight,
    required this.glassTintDark,
    required this.backdropWashLight,
    required this.backdropWashDark,
    required this.sourcePalette,
  });

  /// Arabic display name (e.g. «ساحل الزيتون»).
  final String name;

  /// The photo colour the theme grew from (calmed).
  final Color seed;

  /// Light-mode roles (contrast-guarded on [surfaceLight]).
  final Color primary;
  final Color secondary;
  final Color tertiary;

  /// Gold-ish accent, hue-harmonized toward the photo.
  final Color accent;

  /// Dark-mode lifts of the same roles (guarded on [surfaceDark]).
  final Color primaryDark;
  final Color secondaryDark;
  final Color tertiaryDark;
  final Color accentDark;

  /// Ivory surface (light) and olive-night surface (dark).
  final Color surfaceLight;
  final Color surfaceDark;

  /// Body ink on [surfaceLight] / [surfaceDark] (guarded to ≥ 7:1
  /// where the surface allows).
  final Color inkLight;
  final Color inkDark;

  /// Frost tint for glass on light / dark backdrops.
  final Color glassTintLight;
  final Color glassTintDark;

  /// v17 calm backdrop washes for light / dark.
  final SukoonCalmWash backdropWashLight;
  final SukoonCalmWash backdropWashDark;

  /// The palette this preset was derived from.
  final List<Color> sourcePalette;

  /// Ink that reads on [primary] (button labels).
  Color get onPrimary => SukoonContrastGuard.bestInkOn(primary);

  /// Ink that reads on [primaryDark].
  Color get onPrimaryDark => SukoonContrastGuard.bestInkOn(primaryDark);

  /// Glass tokens tinted from this preset.
  SukoonGlassTokens glassTokens({bool dark = false}) => SukoonGlassTokens(
    blur: 22,
    tintOpacity: dark ? 0.30 : 0.46,
    tintColor: dark ? glassTintDark : glassTintLight,
    radius: 28,
    dark: dark,
  );

  /// Bridge to the v17 theme studio recipe (editable + exportable).
  SukoonThemeRecipe recipe({bool dark = false}) => SukoonThemeRecipe(
    name: name,
    seed: dark ? primaryDark : primary,
    accent: dark ? accentDark : accent,
    backdrop: dark ? surfaceDark : surfaceLight,
    island: SukoonGlassColors.island,
    dark: dark,
    blur: 22,
    tintOpacity: dark ? 0.30 : 0.46,
    petalRadius: 28,
  );

  /// Material [ColorScheme] built from the guarded roles.
  ColorScheme colorScheme({bool dark = false}) {
    final Color primaryRole = dark ? primaryDark : primary;
    final Color secondaryRole = dark ? secondaryDark : secondary;
    final Color tertiaryRole = dark ? tertiaryDark : tertiary;
    final Color surface = dark ? surfaceDark : surfaceLight;
    final Color ink = dark ? inkDark : inkLight;
    Color container(Color role) {
      final HSLColor hsl = HSLColor.fromColor(role);
      return hsl
          .withLightness(dark ? 0.24 : 0.88)
          .withSaturation(math.min(hsl.saturation, 0.34))
          .toColor();
    }

    return ColorScheme(
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: primaryRole,
      onPrimary: SukoonContrastGuard.bestInkOn(primaryRole),
      primaryContainer: container(primaryRole),
      onPrimaryContainer: SukoonContrastGuard.ensureContrast(
        ink,
        container(primaryRole),
      ),
      secondary: secondaryRole,
      onSecondary: SukoonContrastGuard.bestInkOn(secondaryRole),
      secondaryContainer: container(secondaryRole),
      onSecondaryContainer: SukoonContrastGuard.ensureContrast(
        ink,
        container(secondaryRole),
      ),
      tertiary: tertiaryRole,
      onTertiary: SukoonContrastGuard.bestInkOn(tertiaryRole),
      tertiaryContainer: container(tertiaryRole),
      onTertiaryContainer: SukoonContrastGuard.ensureContrast(
        ink,
        container(tertiaryRole),
      ),
      error: dark ? SukoonColors.darkError : SukoonColors.lightError,
      onError: SukoonContrastGuard.bestInkOn(
        dark ? SukoonColors.darkError : SukoonColors.lightError,
      ),
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: ink.withValues(alpha: 0.72),
      outline: ink.withValues(alpha: 0.32),
      outlineVariant: ink.withValues(alpha: 0.16),
    );
  }

  /// Export this preset as ready-to-paste code for [platform].
  String export(SukoonExportPlatform platform) =>
      SukoonPhotoThemeExporter.export(this, platform);

  Map<String, Object?> toJson() => <String, Object?>{
    'name': name,
    'seed': _hex(seed),
    'primary': _hex(primary),
    'secondary': _hex(secondary),
    'tertiary': _hex(tertiary),
    'accent': _hex(accent),
    'primaryDark': _hex(primaryDark),
    'secondaryDark': _hex(secondaryDark),
    'tertiaryDark': _hex(tertiaryDark),
    'accentDark': _hex(accentDark),
    'surfaceLight': _hex(surfaceLight),
    'surfaceDark': _hex(surfaceDark),
    'inkLight': _hex(inkLight),
    'inkDark': _hex(inkDark),
    'glassTintLight': _hex(glassTintLight),
    'glassTintDark': _hex(glassTintDark),
    'backdropLight': backdropWashLight.toJson(),
    'backdropDark': backdropWashDark.toJson(),
    'sourcePalette': <String>[for (final Color c in sourcePalette) _hex(c)],
  };

  static String _hex(Color c) =>
      '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}

/// Derives [SukoonPhotoThemePreset]s from palettes and photos.
abstract final class SukoonPhotoThemeEngine {
  /// Sukoon gold hue; the accent starts here and leans toward the
  /// photo by at most 14° so it always stays gold-ish.
  static const double goldHue = 42;

  /// Build a preset from a [palette] (dominant colours, any order).
  /// Empty palettes fall back to the sage family; a fully grey photo
  /// keeps its lightness story but borrows the sage hue.
  static SukoonPhotoThemePreset fromPalette(
    List<Color> palette, {
    String name = 'ثيم من صورة',
  }) {
    final List<Color> source = palette.isEmpty
        ? const <Color>[SukoonGlassColors.sage, SukoonGlassColors.gold]
        : palette;

    // Seed: saturated, near mid-lightness, and dominant. Palette
    // order is dominance order (analyzer output), so earlier colours
    // weigh more; very light colours (sand, ivory) are gated down so
    // a bright accent never hijacks the theme from its main hue.
    Color seedSource = source.first;
    double bestScore = -1;
    for (int i = 0; i < source.length; i++) {
      final HSLColor hsl = HSLColor.fromColor(source[i]);
      final double lightnessGate = hsl.lightness > 0.62
          ? math.max(0.25, 1 - (hsl.lightness - 0.62) * 2.2)
          : (hsl.lightness < 0.10 ? 0.5 : 1);
      final double score =
          hsl.saturation *
          (1 - (hsl.lightness - 0.45).abs()) *
          lightnessGate /
          (1 + i * 0.35);
      if (score > bestScore) {
        bestScore = score;
        seedSource = source[i];
      }
    }
    final HSLColor seedHsl = HSLColor.fromColor(seedSource);
    final double seedHue = seedHsl.saturation < 0.08 ? 130 : seedHsl.hue;

    // Secondary/tertiary hues: real distinct palette hues when the
    // photo offers them, calm rotations of the seed hue otherwise.
    final List<double> distinctHues = <double>[];
    for (final Color c in source) {
      final HSLColor hsl = HSLColor.fromColor(c);
      if (hsl.saturation < 0.12) continue;
      if (_hueDistance(hsl.hue, seedHue) < 25) continue;
      if (distinctHues.any((double h) => _hueDistance(h, hsl.hue) < 25)) {
        continue;
      }
      distinctHues.add(hsl.hue);
    }
    final double secondaryHue = distinctHues.isNotEmpty
        ? distinctHues.first
        : (seedHue + 30) % 360;
    final double tertiaryHue = distinctHues.length > 1
        ? distinctHues[1]
        : (seedHue - 34 + 360) % 360;

    final Color surfaceLight = _hsl(seedHue, 0.20, 0.945);
    final Color surfaceDark = _hsl(seedHue, 0.22, 0.09);

    Color role(double hue, double sat, double light, Color on) =>
        SukoonContrastGuard.ensureContrast(_hsl(hue, sat, light), on);

    final double accentHue =
        (goldHue + (_signedHueArc(goldHue, seedHue) * 0.22).clamp(-14, 14)) %
        360;

    return SukoonPhotoThemePreset(
      name: name,
      seed: _hsl(
        seedHue,
        seedHsl.saturation.clamp(0.18, 0.46),
        seedHsl.lightness.clamp(0.28, 0.52),
      ),
      primary: role(
        seedHue,
        seedHsl.saturation.clamp(0.24, 0.46),
        0.34,
        surfaceLight,
      ),
      secondary: role(secondaryHue, 0.30, 0.38, surfaceLight),
      tertiary: role(tertiaryHue, 0.26, 0.40, surfaceLight),
      accent: SukoonContrastGuard.ensureContrast(
        _hsl(accentHue, 0.42, 0.40),
        surfaceLight,
        minRatio: 3.2,
      ),
      primaryDark: role(seedHue, 0.38, 0.72, surfaceDark),
      secondaryDark: role(secondaryHue, 0.32, 0.74, surfaceDark),
      tertiaryDark: role(tertiaryHue, 0.30, 0.76, surfaceDark),
      accentDark: SukoonContrastGuard.ensureContrast(
        _hsl(accentHue, 0.45, 0.68),
        surfaceDark,
        minRatio: 3.2,
      ),
      surfaceLight: surfaceLight,
      surfaceDark: surfaceDark,
      inkLight: SukoonContrastGuard.ensureContrast(
        _hsl(seedHue, 0.28, 0.13),
        surfaceLight,
        minRatio: 7,
      ),
      inkDark: SukoonContrastGuard.ensureContrast(
        _hsl(seedHue, 0.18, 0.92),
        surfaceDark,
        minRatio: 7,
      ),
      glassTintLight: _hsl(seedHue, 0.30, 0.97),
      glassTintDark: _hsl(seedHue, 0.24, 0.15),
      backdropWashLight: SukoonCalmWashExtractor.fromSamples(source),
      backdropWashDark: SukoonCalmWashExtractor.fromSamples(source, dark: true),
      sourcePalette: List<Color>.unmodifiable(source),
    );
  }

  /// Build a preset from a finished [SukoonPhotoAnalysis].
  static SukoonPhotoThemePreset fromAnalysis(
    SukoonPhotoAnalysis analysis, {
    String name = 'ثيم من صورة',
  }) => fromPalette(analysis.palette, name: name);

  /// Build a preset straight from raw RGBA [pixels].
  static SukoonPhotoThemePreset fromPixels(
    Uint8List pixels,
    int width,
    int height, {
    String name = 'ثيم من صورة',
  }) => fromAnalysis(
    SukoonPhotoAnalyzer.analyze(pixels, width, height),
    name: name,
  );

  static Color _hsl(double hue, double saturation, double lightness) =>
      HSLColor.fromAHSL(
        1,
        hue % 360,
        saturation.clamp(0, 1),
        lightness.clamp(0, 1),
      ).toColor();

  static double _hueDistance(double a, double b) {
    final double d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }

  /// Shortest signed arc from [from] to [to] in degrees (−180..180).
  static double _signedHueArc(double from, double to) {
    double d = (to - from) % 360;
    if (d > 180) d -= 360;
    if (d < -180) d += 360;
    return d;
  }
}

/// Pure exporters: preset → ready-to-paste code per platform, with
/// the full role set (not just seed/accent) on every platform.
abstract final class SukoonPhotoThemeExporter {
  static String export(
    SukoonPhotoThemePreset p,
    SukoonExportPlatform platform,
  ) {
    return switch (platform) {
      SukoonExportPlatform.dart => _dart(p),
      SukoonExportPlatform.css => _css(p),
      SukoonExportPlatform.kotlin => _kotlin(p),
      SukoonExportPlatform.swift => _swift(p),
      SukoonExportPlatform.typescript => _typescript(p),
      SukoonExportPlatform.json => const JsonEncoder.withIndent(
        '  ',
      ).convert(p.toJson()),
    };
  }

  /// Ordered (key, colour) roles shared by every exporter.
  static List<(String, Color)> _roles(SukoonPhotoThemePreset p) =>
      <(String, Color)>[
        ('seed', p.seed),
        ('primary', p.primary),
        ('secondary', p.secondary),
        ('tertiary', p.tertiary),
        ('accent', p.accent),
        ('primaryDark', p.primaryDark),
        ('secondaryDark', p.secondaryDark),
        ('tertiaryDark', p.tertiaryDark),
        ('accentDark', p.accentDark),
        ('surfaceLight', p.surfaceLight),
        ('surfaceDark', p.surfaceDark),
        ('inkLight', p.inkLight),
        ('inkDark', p.inkDark),
        ('glassTintLight', p.glassTintLight),
        ('glassTintDark', p.glassTintDark),
        ('backdropLightTop', p.backdropWashLight.top),
        ('backdropLightMiddle', p.backdropWashLight.middle),
        ('backdropLightBottom', p.backdropWashLight.bottom),
        ('backdropDarkTop', p.backdropWashDark.top),
        ('backdropDarkMiddle', p.backdropWashDark.middle),
        ('backdropDarkBottom', p.backdropWashDark.bottom),
      ];

  static String _hex(Color c) => SukoonPhotoThemePreset._hex(c);

  static String _argb(Color c) =>
      '0x${c.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

  static String _kebab(String key) => key.replaceAllMapped(
    RegExp(r'[A-Z]'),
    (Match m) => '-${m[0]!.toLowerCase()}',
  );

  static String _pascal(String key) => key[0].toUpperCase() + key.substring(1);

  static String _dart(SukoonPhotoThemePreset p) {
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v18 photo theme — ${p.name}')
      ..writeln('// Derived from one photo; contrast-guarded, no glow.')
      ..writeln('abstract final class SukoonPhotoThemeColors {');
    for (final (String key, Color c) in _roles(p)) {
      b.writeln('  static const Color $key = Color(${_argb(c)});');
    }
    b
      ..writeln('}')
      ..writeln()
      ..writeln('final sukoonPhotoRecipe = SukoonThemeRecipe(')
      ..writeln("  name: '${p.name}',")
      ..writeln('  seed: SukoonPhotoThemeColors.primary,')
      ..writeln('  accent: SukoonPhotoThemeColors.accent,')
      ..writeln('  backdrop: SukoonPhotoThemeColors.surfaceLight,')
      ..writeln(');');
    return b.toString();
  }

  static String _css(SukoonPhotoThemePreset p) {
    final StringBuffer b = StringBuffer()
      ..writeln('/* Sukoon UI v18 photo theme — ${p.name} */')
      ..writeln(':root {');
    for (final (String key, Color c) in _roles(p)) {
      b.writeln('  --sukoon-${_kebab(key)}: ${_hex(c)};');
    }
    b
      ..writeln('  --sukoon-glass-blur: 22px;')
      ..writeln('  --sukoon-glass-tint-opacity: 0.46;')
      ..writeln('  --sukoon-petal-radius: 28px;')
      ..writeln('  color-scheme: light;')
      ..writeln('}')
      ..writeln('@media (prefers-color-scheme: dark) {')
      ..writeln('  :root {')
      ..writeln('    --sukoon-primary: ${_hex(p.primaryDark)};')
      ..writeln('    --sukoon-secondary: ${_hex(p.secondaryDark)};')
      ..writeln('    --sukoon-tertiary: ${_hex(p.tertiaryDark)};')
      ..writeln('    --sukoon-accent: ${_hex(p.accentDark)};')
      ..writeln('    --sukoon-surface: ${_hex(p.surfaceDark)};')
      ..writeln('    --sukoon-ink: ${_hex(p.inkDark)};')
      ..writeln('    --sukoon-glass-tint-opacity: 0.30;')
      ..writeln('    color-scheme: dark;')
      ..writeln('  }')
      ..writeln('}');
    return b.toString();
  }

  static String _kotlin(SukoonPhotoThemePreset p) {
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v18 photo theme — ${p.name} (Jetpack Compose)');
    for (final (String key, Color c) in _roles(p)) {
      b.writeln('val Sukoon${_pascal(key)} = Color(${_argb(c)})');
    }
    b
      ..writeln('const val SukoonGlassBlurDp = 22')
      ..writeln('const val SukoonGlassTintAlpha = 0.46f')
      ..writeln('const val SukoonPetalRadiusDp = 28');
    return b.toString();
  }

  static String _swift(SukoonPhotoThemePreset p) {
    String rgb(Color c) =>
        'Color(red: ${c.r.toStringAsFixed(3)}, green: ${c.g.toStringAsFixed(3)}, blue: ${c.b.toStringAsFixed(3)})';
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v18 photo theme — ${p.name} (SwiftUI)')
      ..writeln('extension Color {');
    for (final (String key, Color c) in _roles(p)) {
      b.writeln('    static let sukoon${_pascal(key)} = ${rgb(c)}');
    }
    b
      ..writeln('}')
      ..writeln('let sukoonGlassBlur: CGFloat = 22')
      ..writeln('let sukoonGlassTintAlpha: Double = 0.46')
      ..writeln('let sukoonPetalRadius: CGFloat = 28');
    return b.toString();
  }

  static String _typescript(SukoonPhotoThemePreset p) {
    final StringBuffer b = StringBuffer()
      ..writeln('// Sukoon UI v18 photo theme — ${p.name} (React Native)')
      ..writeln('export const sukoonPhotoTheme = {')
      ..writeln("  name: '${p.name}',");
    for (final (String key, Color c) in _roles(p)) {
      b.writeln("  $key: '${_hex(c)}',");
    }
    b
      ..writeln('  glassBlur: 22,')
      ..writeln('  glassTintOpacity: 0.46,')
      ..writeln('  petalRadius: 28,')
      ..writeln('} as const;');
    return b.toString();
  }
}

/// One ready-made sample palette (demo without a photo).
@immutable
class SukoonSamplePalette {
  const SukoonSamplePalette({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.colors,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final List<Color> colors;

  /// The full preset derived from this palette.
  SukoonPhotoThemePreset get preset =>
      SukoonPhotoThemeEngine.fromPalette(colors, name: nameAr);
}

/// Sample palettes so the demo/studio works before a photo is picked.
abstract final class SukoonPhotoThemeSamples {
  /// Olive grove meets a calm sea: olive, sage, muted teal, sand.
  static const SukoonSamplePalette oliveCoast = SukoonSamplePalette(
    id: 'olive-coast',
    nameAr: 'ساحل الزيتون',
    nameEn: 'Olive Coast',
    colors: <Color>[
      Color(0xFF5B6B3F),
      Color(0xFF3E5C48),
      Color(0xFF4A6B6B),
      Color(0xFFD8C9A3),
      Color(0xFFF4F1E6),
    ],
  );

  /// Desert at dusk: terracotta, sand gold, muted plum, deep brown.
  static const SukoonSamplePalette desertDusk = SukoonSamplePalette(
    id: 'desert-dusk',
    nameAr: 'غسق الصحراء',
    nameEn: 'Desert Dusk',
    colors: <Color>[
      Color(0xFF9A5B43),
      Color(0xFFC89B6A),
      Color(0xFF6B4A52),
      Color(0xFF3A2E2A),
      Color(0xFFE8D5B5),
    ],
  );

  /// A sage garden after rain: sage, deep green, eucalyptus, cream.
  static const SukoonSamplePalette sageGarden = SukoonSamplePalette(
    id: 'sage-garden',
    nameAr: 'حديقة المريمية',
    nameEn: 'Sage Garden',
    colors: <Color>[
      Color(0xFF7A9B76),
      Color(0xFF3E5C48),
      Color(0xFFB7C9A8),
      Color(0xFFF1EBD8),
      Color(0xFFB9975B),
    ],
  );

  static const List<SukoonSamplePalette> all = <SukoonSamplePalette>[
    oliveCoast,
    desertDusk,
    sageGarden,
  ];
}

/// Preview of a photo theme: named swatches plus a mini glass UI
/// (island pill, frosted card, primary button, slider) rendered on
/// the preset's own backdrop wash in light and dark. RTL-first.
class SukoonPhotoThemePreview extends StatelessWidget {
  const SukoonPhotoThemePreview({
    super.key,
    required this.preset,
    this.showHex = true,
  });

  final SukoonPhotoThemePreset preset;
  final bool showHex;

  @override
  Widget build(BuildContext context) {
    final List<(String, Color)> swatches = <(String, Color)>[
      ('أساسي', preset.primary),
      ('ثانوي', preset.secondary),
      ('ثالثي', preset.tertiary),
      ('ذهبي', preset.accent),
      ('سطح فاتح', preset.surfaceLight),
      ('سطح داكن', preset.surfaceDark),
      ('حبر', preset.inkLight),
      ('زجاج', preset.glassTintLight),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonGlassSeed(size: 10, color: preset.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                preset.name,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: preset.inkLight,
                  height: 1.3,
                ),
              ),
            ),
            SukoonCalmWashSwatches(wash: preset.backdropWashLight),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final (String label, Color color) in swatches)
              _Swatch(label: label, color: color, showHex: showHex),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: _MiniGlassUi(preset: preset, dark: false)),
            const SizedBox(width: 12),
            Expanded(child: _MiniGlassUi(preset: preset, dark: true)),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.showHex,
  });

  final String label;
  final Color color;
  final bool showHex;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: color,
              borderRadius: sukoonGlassPetalRadius(
                14,
                Directionality.of(context),
              ),
              border: Border.all(
                color: const Color(0xFF000000).withValues(alpha: 0.08),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          if (showHex)
            Text(
              SukoonPhotoThemePreset._hex(color),
              style: TextStyle(
                fontSize: 10.5,
                color: const Color(0xFF000000).withValues(alpha: 0.55),
              ),
            ),
        ],
      ),
    );
  }
}

/// Mini glass UI on the preset wash: island, frosted card, button,
/// slider track — matte, hairline edge, no glow.
class _MiniGlassUi extends StatelessWidget {
  const _MiniGlassUi({required this.preset, required this.dark});

  final SukoonPhotoThemePreset preset;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonCalmWash wash = dark
        ? preset.backdropWashDark
        : preset.backdropWashLight;
    final Color ink = dark ? preset.inkDark : preset.inkLight;
    final Color primary = dark ? preset.primaryDark : preset.primary;
    final Color accent = dark ? preset.accentDark : preset.accent;
    final Color tint = dark ? preset.glassTintDark : preset.glassTintLight;
    final BorderRadius petal = sukoonGlassPetalRadius(
      24,
      Directionality.of(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          dark ? 'داكن' : 'فاتح',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: ink.withValues(alpha: 0.75),
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: petal,
          child: Container(
            height: 208,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: wash.stops,
              ),
            ),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Island pill.
                Center(
                  child: Container(
                    width: 84,
                    height: 26,
                    decoration: BoxDecoration(
                      color: SukoonGlassColors.island,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        SukoonGlassSeed(size: 6, color: accent),
                        const SizedBox(width: 7),
                        Container(
                          width: 30,
                          height: 5,
                          decoration: BoxDecoration(
                            color: SukoonGlassColors.inkDark.withValues(
                              alpha: 0.55,
                            ),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Frosted glass card.
                ClipRRect(
                  borderRadius: sukoonGlassPetalRadius(
                    20,
                    Directionality.of(context),
                  ),
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: dark ? 0.30 : 0.46),
                        borderRadius: sukoonGlassPetalRadius(
                          20,
                          Directionality.of(context),
                        ),
                        border: Border.all(
                          color:
                              (dark
                                      ? SukoonGlassColors.inkDark
                                      : const Color(0xFFFFFFFF))
                                  .withValues(alpha: dark ? 0.16 : 0.55),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              SukoonGlassSeed(size: 7, color: accent),
                              const SizedBox(width: 8),
                              Text(
                                'صباح السكون',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: ink,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'زجاج هادئ من صورتك',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: ink.withValues(alpha: 0.62),
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: primary,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  'ابدأ',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: SukoonContrastGuard.bestInkOn(
                                      primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Stack(
                                  alignment: Alignment.centerRight,
                                  children: <Widget>[
                                    Container(
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: ink.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                    ),
                                    FractionallySizedBox(
                                      widthFactor: 0.62,
                                      child: Container(
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: primary,
                                          borderRadius: BorderRadius.circular(
                                            99,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Align(
                                      alignment: const Alignment(-0.24, 0),
                                      child: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: accent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: dark
                                                ? preset.surfaceDark
                                                : preset.surfaceLight,
                                            width: 2.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // Bottom glass dots.
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < 3; i++)
                        Container(
                          width: i == 0 ? 18 : 7,
                          height: 7,
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          decoration: BoxDecoration(
                            color: i == 0
                                ? accent
                                : ink.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
