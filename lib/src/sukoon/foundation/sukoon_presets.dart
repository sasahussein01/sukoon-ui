// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../sukoon_tokens.dart';

/// Built-in Sukoon color presets. Switch the whole app identity in one
/// line — every preset ships a complete, harmonious light + dark scheme:
///
/// ```dart
/// SukoonApp(preset: SukoonPreset.sunset, home: HomePage())
/// // or
/// MaterialApp(theme: SukoonTheme.light(preset: SukoonPreset.violet))
/// ```
enum SukoonPreset {
  /// Flagship: jewel sage-teal, luminous mint, golden seed, warm ivory.
  sukoon('Sukoon', 'سكون', Color(0xFF0B6552), Color(0xFFC98A2E)),

  /// Deep blue-teal ocean with a warm sand accent.
  ocean('Ocean', 'محيط', Color(0xFF0A6484), Color(0xFFE3A653)),

  /// Warm coral and amber, like golden hour.
  sunset('Sunset', 'غروب', Color(0xFFC8562B), Color(0xFFECB84E)),

  /// Royal violet with a soft gold accent.
  violet('Violet', 'بنفسجي', Color(0xFF6842B4), Color(0xFFDFA845)),

  /// Calm rose with a sage accent.
  rose('Rose', 'وردي', Color(0xFFB8365F), Color(0xFF7FA98C)),

  /// Graphite mono — near-neutral, for ultra-minimal apps.
  mono('Mono', 'أحادي', Color(0xFF363E47), Color(0xFFC98A2E)),

  /// Iridescent teal shifting into violet, like polar light on water.
  aurora('Aurora', 'أورورا', Color(0xFF0E7C86), Color(0xFF7C5CD6)),

  /// Luminous warm neutral with a champagne-gold accent.
  pearl('Pearl', 'لؤلؤي', Color(0xFF8A7B5C), Color(0xFFC9A86A)),

  /// Deep navy night sky with a molten-gold accent.
  midnight('Midnight', 'منتصف الليل', Color(0xFF1B3A6B), Color(0xFFD9A441));

  const SukoonPreset(this.label, this.arabicLabel, this.seed, this.accent);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;

  /// Primary seed color of the preset.
  final Color seed;

  /// Accent (seed-dot / tertiary) color of the preset.
  final Color accent;

  /// The full [ColorScheme] for this preset at [brightness].
  ColorScheme colorScheme(Brightness brightness) {
    if (this == SukoonPreset.sukoon) {
      return brightness == Brightness.light
          ? SukoonPresetScheme.flagshipLight
          : SukoonPresetScheme.flagshipDark;
    }
    return SukoonPresetScheme.fromSeed(seed, brightness, accent: accent);
  }
}

/// Scheme construction for presets and [SukoonTheme.fromSeed]-style
/// dynamic color. Generated schemes keep Sukoon's calm surfaces: warm
/// tinted backgrounds, luminous cards, and the golden-seed accent role.
abstract final class SukoonPresetScheme {
  /// Hand-tuned flagship light scheme. Main pairs meet WCAG AA:
  /// ink on ivory ≈ 13:1, white on jewel-teal primary ≈ 6.5:1,
  /// muted on ivory ≈ 5.2:1.
  static const ColorScheme flagshipLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0B6552),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFC9EAD9),
    onPrimaryContainer: Color(0xFF06382C),
    secondary: Color(0xFF4E6E60),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDDE8DC),
    onSecondaryContainer: Color(0xFF1C2E26),
    tertiary: Color(0xFFB57E24),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF6E3BC),
    onTertiaryContainer: Color(0xFF45300A),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFF6F3EC),
    onSurface: Color(0xFF15211C),
    surfaceDim: Color(0xFFECE6D8),
    surfaceBright: Color(0xFFFFFEFA),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFBF8F1),
    surfaceContainer: Color(0xFFF0EBDD),
    surfaceContainerHigh: Color(0xFFE7DFCC),
    surfaceContainerHighest: Color(0xFFDDD3BA),
    onSurfaceVariant: Color(0xFF55665C),
    outline: Color(0xFFB9AF97),
    outlineVariant: Color(0xFFE3DAC6),
    shadow: Color(0xFF16302A),
    scrim: Color(0xFF0C1712),
    inverseSurface: Color(0xFF1E2E27),
    onInverseSurface: Color(0xFFF2F5F0),
    inversePrimary: Color(0xFF7FD1B9),
    surfaceTint: Colors.transparent,
  );

  /// Hand-tuned flagship dark scheme: deep forest stone, luminous mint
  /// primary, warm gold seed. Ink on background ≈ 14:1.
  static const ColorScheme flagshipDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF82D8BC),
    onPrimary: Color(0xFF06382C),
    primaryContainer: Color(0xFF14503F),
    onPrimaryContainer: Color(0xFFC9EAD9),
    secondary: Color(0xFFB4CDBE),
    onSecondary: Color(0xFF22362C),
    secondaryContainer: Color(0xFF2A3D33),
    onSecondaryContainer: Color(0xFFDDE8DC),
    tertiary: Color(0xFFE4B96E),
    onTertiary: Color(0xFF3A2A0E),
    tertiaryContainer: Color(0xFF4A3A1C),
    onTertiaryContainer: Color(0xFFF6E3BC),
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
    errorContainer: Color(0xFF8C1D18),
    onErrorContainer: Color(0xFFF9DEDC),
    surface: Color(0xFF0C130F),
    onSurface: Color(0xFFEDF3EE),
    surfaceDim: Color(0xFF090F0C),
    surfaceBright: Color(0xFF1C2921),
    surfaceContainerLowest: Color(0xFF070C09),
    surfaceContainerLow: Color(0xFF111A14),
    surfaceContainer: Color(0xFF1A2820),
    surfaceContainerHigh: Color(0xFF24352B),
    surfaceContainerHighest: Color(0xFF2F4438),
    onSurfaceVariant: Color(0xFFA3B4AA),
    outline: Color(0xFF42564A),
    outlineVariant: Color(0xFF2A3830),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE6EDE8),
    onInverseSurface: Color(0xFF1B2821),
    inversePrimary: Color(0xFF0B6552),
    surfaceTint: Colors.transparent,
  );

  /// Builds a Sukoon-flavored scheme from any [seed] color.
  ///
  /// Surfaces stay calm and warm-tinted instead of fully saturated, the
  /// [accent] (golden seed by default) fills the tertiary role, and card
  /// surfaces stay luminous so content always reads first.
  static ColorScheme fromSeed(
    Color seed,
    Brightness brightness, {
    Color? accent,
  }) {
    final bool dark = brightness == Brightness.dark;
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    final Color seedAccent = accent ?? SukoonColors.lightSeed;
    // Warm-tinted calm surfaces derived from the seed at low saturation.
    Color tint(double alpha, Color over) =>
        Color.alphaBlend(seed.withValues(alpha: alpha), over);
    if (!dark) {
      const Color ivory = Color(0xFFF7F4EE);
      return base.copyWith(
        tertiary: Color.alphaBlend(
          const Color(0xFF000000).withValues(alpha: 0.08),
          seedAccent,
        ),
        onTertiary: Colors.white,
        tertiaryContainer: tint(0.10, const Color(0xFFF6E3BC)),
        onTertiaryContainer: const Color(0xFF45300A),
        surface: tint(0.035, ivory),
        surfaceDim: tint(0.07, const Color(0xFFECE6D8)),
        surfaceBright: const Color(0xFFFFFEFA),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: tint(0.025, const Color(0xFFFBF8F1)),
        surfaceContainer: tint(0.055, const Color(0xFFF0EBDD)),
        surfaceContainerHigh: tint(0.08, const Color(0xFFE7DFCC)),
        surfaceContainerHighest: tint(0.10, const Color(0xFFDDD3BA)),
        onSurface: const Color(0xFF181D1B),
        onSurfaceVariant: const Color(0xFF59625D),
        outlineVariant: tint(0.06, const Color(0xFFE3DAC6)),
        surfaceTint: Colors.transparent,
      );
    }
    const Color deep = Color(0xFF0C1114);
    return base.copyWith(
      tertiary: seedAccent,
      onTertiary: const Color(0xFF33260C),
      tertiaryContainer: const Color(0xFF4A3A1C),
      onTertiaryContainer: const Color(0xFFF6E3BC),
      surface: tint(0.10, deep),
      surfaceDim: tint(0.06, const Color(0xFF090D0F)),
      surfaceBright: tint(0.16, const Color(0xFF1A2226)),
      surfaceContainerLowest: const Color(0xFF070A0C),
      surfaceContainerLow: tint(0.10, const Color(0xFF10161A)),
      surfaceContainer: tint(0.14, const Color(0xFF182126)),
      surfaceContainerHigh: tint(0.18, const Color(0xFF212D33)),
      surfaceContainerHighest: tint(0.22, const Color(0xFF2B3A41)),
      onSurface: const Color(0xFFEDF1F0),
      onSurfaceVariant: const Color(0xFFA7B2AE),
      outlineVariant: tint(0.14, const Color(0xFF28333A)),
      surfaceTint: Colors.transparent,
    );
  }
}
