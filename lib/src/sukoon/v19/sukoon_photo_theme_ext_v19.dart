// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v19 — photo theme extensions.
///
/// v18 turned one photo into a complete calm preset
/// ([SukoonPhotoThemePreset]). v19 grows that preset into the surfaces
/// around the app, all derived from the same palette so everything
/// still feels like one quiet object:
///
///  * **Icon theme** ([SukoonPhotoIconTheme]) — a seed-icon tint set
///    plus duotone pairs per role. Every foreground is walked through
///    [SukoonContrastGuard] until it passes WCAG AA (4.5:1) on its
///    own soft duotone ground, so a photo can tint icons but can
///    never make them unreadable.
///  * **Widget theme** ([SukoonPhotoWidgetTheme]) — glass tint, edge
///    and text roles for home-screen and lock-screen widgets, with
///    the effective (composited) ground exposed so contrast claims
///    are checkable, not vibes.
///  * **Animated calm backdrop** ([SukoonAnimatedCalmBackdrop]) —
///    slow-drifting soft colour fields from the palette, tinted by
///    time of day ([SukoonDayPhase]), painted with one [CustomPaint]
///    whose repaint is throttled to a few steps per second. Reduced
///    motion (or `animate: false`) renders one static frame.
///  * **Palette harmony** ([SukoonPaletteHarmony]) — analogous,
///    complementary-muted and triadic-muted variants of the seed hue,
///    saturation-capped so complements stay calm, every role
///    WCAG-checked on the preset surfaces.
///
/// Calm frosted glass, petal corners, a gold seed, black island —
/// and no glow anywhere: matte fills and hairlines only.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_photo_theme_v18.dart';
import '../v18/sukoon_smart_backdrop_v18.dart';

// ---------------------------------------------------------------------------
// Shared colour helpers (pure, deterministic)
// ---------------------------------------------------------------------------

Color _hsl(double hue, double saturation, double lightness) =>
    HSLColor.fromAHSL(
      1,
      hue % 360,
      saturation.clamp(0, 1),
      lightness.clamp(0, 1),
    ).toColor();

/// Calm a colour toward Sukoon restraint: saturation capped, lightness
/// pulled into the band that reads as frosted glass over [dark] or
/// light grounds. Hue is never moved — the photo keeps its story.
Color sukoonCalmFieldColor(Color color, {bool dark = false}) {
  final HSLColor hsl = HSLColor.fromColor(color);
  final double saturation = hsl.saturation.clamp(0, 0.34);
  final double lightness = dark
      ? hsl.lightness.clamp(0.16, 0.42)
      : hsl.lightness.clamp(0.58, 0.88);
  return _hsl(hsl.hue, saturation, lightness);
}

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

// ---------------------------------------------------------------------------
// 1) Icon theme: seed-icon tint set + duotone pairs
// ---------------------------------------------------------------------------

/// Semantic icon roles a photo theme tints.
enum SukoonIconRole {
  primary('أساسي'),
  secondary('ثانوي'),
  tertiary('ثالث'),
  accent('ذهبي'),
  neutral('محايد');

  const SukoonIconRole(this.labelAr);

  /// Arabic label for studio / demo UI.
  final String labelAr;
}

/// One duotone pair: a guarded icon foreground on its own soft ground
/// (the classic tinted-icon-chip look, derived from the photo).
@immutable
class SukoonDuotonePair {
  const SukoonDuotonePair({
    required this.role,
    required this.foreground,
    required this.background,
  });

  final SukoonIconRole role;

  /// Icon glyph colour — WCAG AA on [background] by construction.
  final Color foreground;

  /// Soft matte ground (petal chip / circle behind the glyph).
  final Color background;

  /// WCAG contrast of [foreground] on [background] (1–21).
  double get contrastRatio => SukoonContrastGuard.ratio(foreground, background);

  /// Whether the pair meets WCAG AA for normal text (4.5:1) — stricter
  /// than the 3:1 graphical-objects bar, on purpose.
  bool get passesWcagAA => contrastRatio >= 4.5;

  Map<String, Object?> toJson() => <String, Object?>{
    'role': role.name,
    'foreground': _hex(foreground),
    'background': _hex(background),
    'contrastRatio': contrastRatio,
  };
}

/// Icon colours derived from a [SukoonPhotoThemePreset]: a five-step
/// seed tint scale for icon families, one guarded tint per
/// [SukoonIconRole], and a duotone pair per role for tinted chips.
@immutable
class SukoonPhotoIconTheme {
  const SukoonPhotoIconTheme({
    required this.dark,
    required this.surface,
    required this.seedTintScale,
    required this.tints,
    required this.duotones,
  });

  /// Whether this set targets dark surfaces.
  final bool dark;

  /// The surface the tints were contrast-checked against.
  final Color surface;

  /// Five calm steps of the seed hue, deep → pale (light mode) or
  /// pale → deep (dark mode). The middle step is the seed icon tint;
  /// steps are for icon families / states, not body text.
  final List<Color> seedTintScale;

  /// Guarded tint per role (each ≥ 4.5:1 on [surface]).
  final Map<SukoonIconRole, Color> tints;

  /// Duotone pair per role, in [SukoonIconRole] order.
  final List<SukoonDuotonePair> duotones;

  /// The headline seed icon tint (middle of [seedTintScale], guarded).
  Color get seedTint => tints[SukoonIconRole.primary]!;

  /// Guarded tint for [role].
  Color tintFor(SukoonIconRole role) => tints[role]!;

  /// Duotone pair for [role].
  SukoonDuotonePair pairFor(SukoonIconRole role) =>
      duotones.firstWhere((SukoonDuotonePair p) => p.role == role);

  /// Weakest contrast among role tints on [surface].
  double get minTintContrast => tints.values
      .map((Color c) => SukoonContrastGuard.ratio(c, surface))
      .reduce(math.min);

  /// Weakest duotone contrast across all pairs.
  double get minDuotoneContrast =>
      duotones.map((SukoonDuotonePair p) => p.contrastRatio).reduce(math.min);

  /// True when every tint and every duotone pair passes WCAG AA.
  bool get passesWcagAA => minTintContrast >= 4.5 && minDuotoneContrast >= 4.5;

  Map<String, Object?> toJson() => <String, Object?>{
    'dark': dark,
    'surface': _hex(surface),
    'seedTintScale': <String>[for (final Color c in seedTintScale) _hex(c)],
    'tints': <String, String>{
      for (final MapEntry<SukoonIconRole, Color> e in tints.entries)
        e.key.name: _hex(e.value),
    },
    'duotones': <Map<String, Object?>>[
      for (final SukoonDuotonePair p in duotones) p.toJson(),
    ],
    'minTintContrast': minTintContrast,
    'minDuotoneContrast': minDuotoneContrast,
  };
}

/// Derives [SukoonPhotoIconTheme]s from photo presets / palettes.
abstract final class SukoonPhotoIconThemeEngine {
  /// Icon theme for [preset] on its light or dark surface.
  static SukoonPhotoIconTheme derive(
    SukoonPhotoThemePreset preset, {
    bool dark = false,
  }) {
    final Color surface = dark ? preset.surfaceDark : preset.surfaceLight;
    final Map<SukoonIconRole, Color> roleSeeds = <SukoonIconRole, Color>{
      SukoonIconRole.primary: dark ? preset.primaryDark : preset.primary,
      SukoonIconRole.secondary: dark ? preset.secondaryDark : preset.secondary,
      SukoonIconRole.tertiary: dark ? preset.tertiaryDark : preset.tertiary,
      SukoonIconRole.accent: dark ? preset.accentDark : preset.accent,
      SukoonIconRole.neutral: dark ? preset.inkDark : preset.inkLight,
    };

    // Every tint guarded to AA on the surface — the preset accent is
    // only guarded to 3.2:1 (large/decorative), icons get the full bar.
    final Map<SukoonIconRole, Color> tints = <SukoonIconRole, Color>{
      for (final MapEntry<SukoonIconRole, Color> e in roleSeeds.entries)
        e.key: SukoonContrastGuard.ensureContrast(e.value, surface),
    };

    final List<SukoonDuotonePair> duotones = <SukoonDuotonePair>[
      for (final SukoonIconRole role in SukoonIconRole.values)
        _duotone(role, roleSeeds[role]!, dark: dark),
    ];

    final HSLColor seedHsl = HSLColor.fromColor(preset.seed);
    final List<double> steps = dark
        ? const <double>[0.86, 0.76, 0.66, 0.52, 0.38]
        : const <double>[0.24, 0.34, 0.44, 0.60, 0.78];
    final List<Color> scale = <Color>[
      for (final double lightness in steps)
        _hsl(seedHsl.hue, seedHsl.saturation.clamp(0.18, 0.40), lightness),
    ];

    return SukoonPhotoIconTheme(
      dark: dark,
      surface: surface,
      seedTintScale: List<Color>.unmodifiable(scale),
      tints: Map<SukoonIconRole, Color>.unmodifiable(tints),
      duotones: List<SukoonDuotonePair>.unmodifiable(duotones),
    );
  }

  /// Icon theme straight from a raw [palette].
  static SukoonPhotoIconTheme fromPalette(
    List<Color> palette, {
    bool dark = false,
    String name = 'ثيم من صورة',
  }) => derive(
    SukoonPhotoThemeEngine.fromPalette(palette, name: name),
    dark: dark,
  );

  static SukoonDuotonePair _duotone(
    SukoonIconRole role,
    Color seed, {
    required bool dark,
  }) {
    final HSLColor hsl = HSLColor.fromColor(seed);
    // Soft ground: same hue, quiet saturation, near the surface band.
    final Color background = _hsl(
      hsl.hue,
      math.min(hsl.saturation, 0.30),
      dark ? 0.20 : 0.90,
    );
    // Foreground starts from the role colour and is walked to AA on
    // that exact ground — never assumed, always checked.
    final Color foreground = SukoonContrastGuard.ensureContrast(
      seed,
      background,
    );
    return SukoonDuotonePair(
      role: role,
      foreground: foreground,
      background: background,
    );
  }
}

// ---------------------------------------------------------------------------
// 2) Widget theme: home / lock glass roles
// ---------------------------------------------------------------------------

/// Where a themed widget lives.
enum SukoonWidgetSurfaceKind {
  home('الشاشة الرئيسية'),
  lock('شاشة القفل');

  const SukoonWidgetSurfaceKind(this.labelAr);

  /// Arabic label for studio / demo UI.
  final String labelAr;
}

/// Glass roles for one home/lock widget surface, derived from a photo
/// preset. Contrast is computed against [effectiveGround] — the glass
/// tint composited over the assumed backdrop — so the numbers mean
/// what the eye will actually see.
@immutable
class SukoonPhotoWidgetTheme {
  const SukoonPhotoWidgetTheme({
    required this.kind,
    required this.dark,
    required this.glassTint,
    required this.glassOpacity,
    required this.edge,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.seed,
    required this.backdropBase,
    required this.blur,
    required this.radius,
  });

  final SukoonWidgetSurfaceKind kind;
  final bool dark;

  /// Frost tint colour (alpha applied via [glassOpacity]).
  final Color glassTint;

  /// Frost strength, 0–1.
  final double glassOpacity;

  /// Hairline edge colour (already alpha-composited intent; paint as-is).
  final Color edge;

  /// Primary text role — guarded to ≥ 7:1 on [effectiveGround] where
  /// the ground allows, never below AA.
  final Color textPrimary;

  /// Secondary text role — guarded to AA on [effectiveGround].
  final Color textSecondary;

  /// Gold accent role — guarded to at least 3.2:1 (large numerals /
  /// seed marks), usually far above it.
  final Color accent;

  /// The petal seed dot colour for this widget.
  final Color seed;

  /// Assumed backdrop behind the glass (preset surface for home,
  /// deepened photo tone for lock).
  final Color backdropBase;

  /// Backdrop blur sigma for the frost.
  final double blur;

  /// Petal corner radius.
  final double radius;

  /// Glass tint composited over [backdropBase]: the real ground text
  /// sits on, and the ground every contrast getter below uses.
  Color get effectiveGround =>
      Color.alphaBlend(glassTint.withValues(alpha: glassOpacity), backdropBase);

  double get textPrimaryContrast =>
      SukoonContrastGuard.ratio(textPrimary, effectiveGround);

  double get textSecondaryContrast =>
      SukoonContrastGuard.ratio(textSecondary, effectiveGround);

  double get accentContrast =>
      SukoonContrastGuard.ratio(accent, effectiveGround);

  /// AA for both text roles on the composited ground.
  bool get passesWcagAA =>
      textPrimaryContrast >= 4.5 && textSecondaryContrast >= 4.5;

  /// Glass tokens for Sukoon glass surfaces in this widget theme.
  SukoonGlassTokens get glassTokens => SukoonGlassTokens(
    blur: blur,
    tintOpacity: glassOpacity,
    tintColor: glassTint,
    radius: radius,
    dark: dark,
  );

  /// Ready petal decoration: frost fill + hairline edge, no shadow,
  /// no glow. [direction] picks the small seed corner.
  BoxDecoration decoration(TextDirection direction) => BoxDecoration(
    color: glassTint.withValues(alpha: glassOpacity),
    borderRadius: sukoonGlassPetalRadius(radius, direction),
    border: Border.all(color: edge, width: 1),
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'dark': dark,
    'glassTint': _hex(glassTint),
    'glassOpacity': glassOpacity,
    'edge': _hex(edge),
    'textPrimary': _hex(textPrimary),
    'textSecondary': _hex(textSecondary),
    'accent': _hex(accent),
    'seed': _hex(seed),
    'backdropBase': _hex(backdropBase),
    'effectiveGround': _hex(effectiveGround),
    'textPrimaryContrast': textPrimaryContrast,
    'textSecondaryContrast': textSecondaryContrast,
    'accentContrast': accentContrast,
    'blur': blur,
    'radius': radius,
  };
}

/// The home + lock pair derived together from one preset.
@immutable
class SukoonPhotoWidgetThemes {
  const SukoonPhotoWidgetThemes({required this.home, required this.lock});

  final SukoonPhotoWidgetTheme home;
  final SukoonPhotoWidgetTheme lock;

  SukoonPhotoWidgetTheme forKind(SukoonWidgetSurfaceKind kind) =>
      kind == SukoonWidgetSurfaceKind.home ? home : lock;

  bool get passesWcagAA => home.passesWcagAA && lock.passesWcagAA;
}

/// Derives [SukoonPhotoWidgetThemes] from photo presets / palettes.
abstract final class SukoonPhotoWidgetThemeEngine {
  /// Home (light or [darkHome]) + lock (always deep glass over the
  /// photo, ivory ink) themes for [preset].
  static SukoonPhotoWidgetThemes derive(
    SukoonPhotoThemePreset preset, {
    bool darkHome = false,
  }) {
    return SukoonPhotoWidgetThemes(
      home: _deriveOne(
        preset,
        kind: SukoonWidgetSurfaceKind.home,
        dark: darkHome,
      ),
      lock: _deriveOne(preset, kind: SukoonWidgetSurfaceKind.lock, dark: true),
    );
  }

  /// Widget themes straight from a raw [palette].
  static SukoonPhotoWidgetThemes fromPalette(
    List<Color> palette, {
    bool darkHome = false,
    String name = 'ثيم من صورة',
  }) => derive(
    SukoonPhotoThemeEngine.fromPalette(palette, name: name),
    darkHome: darkHome,
  );

  static SukoonPhotoWidgetTheme _deriveOne(
    SukoonPhotoThemePreset preset, {
    required SukoonWidgetSurfaceKind kind,
    required bool dark,
  }) {
    final bool lock = kind == SukoonWidgetSurfaceKind.lock;
    final Color glassTint = dark ? preset.glassTintDark : preset.glassTintLight;
    // Lock glass is thinner so the photo breathes; home glass is a
    // firmer frost so widgets read over busy wallpapers.
    final double glassOpacity = lock ? 0.34 : (dark ? 0.30 : 0.46);
    final Color backdropBase = dark ? preset.surfaceDark : preset.surfaceLight;
    final Color ground = Color.alphaBlend(
      glassTint.withValues(alpha: glassOpacity),
      backdropBase,
    );

    final Color ink = dark ? preset.inkDark : preset.inkLight;
    final Color textPrimary = SukoonContrastGuard.ensureContrast(
      ink,
      ground,
      minRatio: 7,
    );
    // Secondary starts as a softened ink, then is guarded back up to
    // AA — quieter than primary, never unreadable.
    final Color textSecondary = SukoonContrastGuard.ensureContrast(
      Color.lerp(textPrimary, ground, 0.34)!,
      ground,
    );
    final Color accent = SukoonContrastGuard.ensureContrast(
      dark ? preset.accentDark : preset.accent,
      ground,
      minRatio: 3.2,
    );
    // Edge: ivory hairline on deep glass, ink hairline on light glass,
    // alpha kept low — a drawn line, never a glow.
    final Color edge = dark
        ? SukoonGlassColors.inkDark.withValues(alpha: lock ? 0.28 : 0.20)
        : SukoonGlassColors.ink.withValues(alpha: 0.14);

    return SukoonPhotoWidgetTheme(
      kind: kind,
      dark: dark,
      glassTint: glassTint,
      glassOpacity: glassOpacity,
      edge: edge,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      accent: accent,
      seed: accent,
      backdropBase: backdropBase,
      blur: lock ? 18 : 22,
      radius: lock ? 24 : 28,
    );
  }
}

// ---------------------------------------------------------------------------
// 3) Palette harmony variants (muted, WCAG-checked)
// ---------------------------------------------------------------------------

/// Classic hue harmonies, Sukoon-muted: complements and triads keep
/// their geometry but lose their shout (saturation capped).
enum SukoonPaletteHarmonyKind {
  analogous('متناغم متجاور', <double>[-30, 0, 30]),
  complementaryMuted('مكمّل هادئ', <double>[0, 180, 150]),
  triadicMuted('ثلاثي هادئ', <double>[0, 120, 240]);

  const SukoonPaletteHarmonyKind(this.labelAr, this.hueOffsets);

  /// Arabic label for studio / demo UI.
  final String labelAr;

  /// Hue offsets from the seed hue, degrees. The seed itself (0) is
  /// always present so every variant still belongs to the photo.
  final List<double> hueOffsets;

  /// Saturation ceiling for this harmony — complements/triads are
  /// muted harder than neighbours so they stay calm.
  double get saturationCap => switch (this) {
    SukoonPaletteHarmonyKind.analogous => 0.38,
    SukoonPaletteHarmonyKind.complementaryMuted => 0.30,
    SukoonPaletteHarmonyKind.triadicMuted => 0.28,
  };
}

/// One harmony variant: guarded role colours for light and dark, the
/// gold accent re-harmonized to the variant, and its WCAG report.
@immutable
class SukoonHarmonyVariant {
  const SukoonHarmonyVariant({
    required this.kind,
    required this.seedHue,
    required this.hues,
    required this.colors,
    required this.colorsDark,
    required this.accent,
    required this.accentDark,
    required this.surfaceLight,
    required this.surfaceDark,
  });

  final SukoonPaletteHarmonyKind kind;

  /// Seed hue the variant grew from (degrees).
  final double seedHue;

  /// Resolved hues (seed + offsets, wrapped to 0–360).
  final List<double> hues;

  /// Role colours guarded to AA on [surfaceLight].
  final List<Color> colors;

  /// Role colours guarded to AA on [surfaceDark].
  final List<Color> colorsDark;

  /// Gold accent leaning toward this variant (≥ 3.2:1 on light).
  final Color accent;

  /// Gold accent lift for dark (≥ 3.2:1 on [surfaceDark]).
  final Color accentDark;

  final Color surfaceLight;
  final Color surfaceDark;

  String get labelAr => kind.labelAr;

  /// Weakest AA ratio among light roles (+ accent at its 3.2 bar is
  /// reported separately via [accentContrast]).
  double get minContrastLight => colors
      .map((Color c) => SukoonContrastGuard.ratio(c, surfaceLight))
      .reduce(math.min);

  double get minContrastDark => colorsDark
      .map((Color c) => SukoonContrastGuard.ratio(c, surfaceDark))
      .reduce(math.min);

  double get accentContrast => SukoonContrastGuard.ratio(accent, surfaceLight);

  /// Every role AA on both surfaces and the accent at its large-mark
  /// bar — the variant is safe to ship as a theme.
  bool get passesWcag =>
      minContrastLight >= 4.5 &&
      minContrastDark >= 4.5 &&
      accentContrast >= 3.2;

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'labelAr': labelAr,
    'seedHue': seedHue,
    'hues': hues,
    'colors': <String>[for (final Color c in colors) _hex(c)],
    'colorsDark': <String>[for (final Color c in colorsDark) _hex(c)],
    'accent': _hex(accent),
    'accentDark': _hex(accentDark),
    'minContrastLight': minContrastLight,
    'minContrastDark': minContrastDark,
    'accentContrast': accentContrast,
    'passesWcag': passesWcag,
  };
}

/// Builds harmony variants from a preset's seed hue.
abstract final class SukoonPaletteHarmony {
  /// All three variants for [preset], in [SukoonPaletteHarmonyKind] order.
  static List<SukoonHarmonyVariant> variants(SukoonPhotoThemePreset preset) =>
      <SukoonHarmonyVariant>[
        for (final SukoonPaletteHarmonyKind kind in SukoonPaletteHarmonyKind.values)
          variant(preset, kind),
      ];

  /// One [kind] variant for [preset].
  static SukoonHarmonyVariant variant(
    SukoonPhotoThemePreset preset,
    SukoonPaletteHarmonyKind kind,
  ) {
    final HSLColor seedHsl = HSLColor.fromColor(preset.seed);
    final double seedHue = seedHsl.hue;
    final double saturation = seedHsl.saturation
        .clamp(0.20, kind.saturationCap)
        .toDouble();
    final List<double> hues = <double>[
      for (final double offset in kind.hueOffsets) (seedHue + offset) % 360,
    ];

    Color role(double hue, double sat, double light, Color on) =>
        SukoonContrastGuard.ensureContrast(_hsl(hue, sat, light), on);

    // Gold leans toward the variant's mean hue by at most 14°, the
    // same restraint the v18 engine applies to the photo itself.
    final double meanHue =
        hues.reduce((double a, double b) => a + b) / hues.length;
    double arc = (meanHue - SukoonPhotoThemeEngine.goldHue) % 360;
    if (arc > 180) arc -= 360;
    if (arc < -180) arc += 360;
    final double accentHue =
        (SukoonPhotoThemeEngine.goldHue + (arc * 0.22).clamp(-14, 14)) % 360;

    return SukoonHarmonyVariant(
      kind: kind,
      seedHue: seedHue,
      hues: List<double>.unmodifiable(hues),
      colors: List<Color>.unmodifiable(<Color>[
        for (final double hue in hues)
          role(hue, saturation, 0.36, preset.surfaceLight),
      ]),
      colorsDark: List<Color>.unmodifiable(<Color>[
        for (final double hue in hues)
          role(
            hue,
            math.min(saturation + 0.04, 0.40),
            0.74,
            preset.surfaceDark,
          ),
      ]),
      accent: SukoonContrastGuard.ensureContrast(
        _hsl(accentHue, 0.42, 0.40),
        preset.surfaceLight,
        minRatio: 3.2,
      ),
      accentDark: SukoonContrastGuard.ensureContrast(
        _hsl(accentHue, 0.45, 0.68),
        preset.surfaceDark,
        minRatio: 3.2,
      ),
      surfaceLight: preset.surfaceLight,
      surfaceDark: preset.surfaceDark,
    );
  }

  /// All variants straight from a raw [palette].
  static List<SukoonHarmonyVariant> fromPalette(List<Color> palette) =>
      variants(SukoonPhotoThemeEngine.fromPalette(palette));
}

// ---------------------------------------------------------------------------
// 4) Animated calm backdrop (slow fields, day-phase aware, throttled)
// ---------------------------------------------------------------------------

/// Pure motion/colour logic behind [SukoonAnimatedCalmBackdrop], kept
/// separate so drift, throttling and calming are unit-testable.
abstract final class SukoonCalmBackdropMotion {
  /// Repaint steps per second while drifting. The fields move so
  /// slowly that 6 steps/s is indistinguishable from 60 — and costs
  /// a tenth of the battery.
  static const int stepsPerSecond = 6;

  /// Quantize a 0–1 [phase] to [steps] discrete repaint steps.
  static double quantize(double phase, int steps) {
    if (steps <= 0) return phase % 1;
    final double wrapped = phase % 1;
    return (wrapped * steps).floorToDouble() / steps;
  }

  /// Deterministic soft-field centres (normalized 0–1) for [phase]:
  /// four large fields on slow Lissajous paths plus one small gold
  /// seed field low in the frame. [rtl] mirrors the drift so the
  /// motion reads start→end in Arabic layouts too.
  static List<Offset> fieldCenters(double phase, {bool rtl = true}) {
    final double t = phase * math.pi * 2;
    Offset drift(
      double x,
      double y,
      double ax,
      double ay,
      double speed,
      double offset,
    ) {
      final double dx = x + math.sin(t * speed + offset) * ax;
      final double dy = y + math.cos(t * speed * 0.83 + offset) * ay;
      return Offset(rtl ? 1 - dx : dx, dy);
    }

    return <Offset>[
      drift(0.20, 0.18, 0.07, 0.05, 1, 0),
      drift(0.84, 0.34, 0.06, 0.08, 0.7, 1.7),
      drift(0.30, 0.86, 0.08, 0.05, 0.55, 3.4),
      drift(0.72, 0.74, 0.05, 0.06, 0.85, 5.1),
      // Gold seed field: barely moves, low and small.
      drift(0.82, 0.90, 0.02, 0.015, 0.4, 2.2),
    ];
  }

  /// Radius fractions (of the longest side) matching [fieldCenters].
  static const List<double> fieldRadii = <double>[0.78, 0.66, 0.88, 0.60, 0.34];

  /// Alpha per field — matte washes, strongest first, seed quietest.
  static List<double> fieldAlphas({bool dark = false}) => dark
      ? const <double>[0.34, 0.28, 0.30, 0.24, 0.20]
      : const <double>[0.40, 0.34, 0.36, 0.28, 0.22];

  /// Calm [colors] into paintable fields: saturation capped, lightness
  /// banded, then leaned toward the day-phase [wash] colour so dawn
  /// warms and night deepens the same photo palette. Always returns
  /// exactly five fields (cycling the palette; gold seed last).
  static List<Color> calmFields(
    List<Color> colors, {
    bool dark = false,
    SukoonDayWash? wash,
    Color seed = SukoonGlassColors.gold,
  }) {
    final List<Color> source = colors.isEmpty
        ? const <Color>[SukoonGlassColors.sage, SukoonGlassColors.ivory]
        : colors;
    final List<Color> fields = <Color>[
      for (int i = 0; i < 4; i++)
        sukoonCalmFieldColor(source[i % source.length], dark: dark),
      sukoonCalmFieldColor(seed, dark: dark),
    ];
    if (wash == null) return List<Color>.unmodifiable(fields);
    // Lean each field toward the phase wash; strength follows the
    // phase's own opacity so noon barely touches the palette.
    final double lean = (wash.opacity * 0.55).clamp(0, 0.30);
    return List<Color>.unmodifiable(<Color>[
      for (final Color field in fields)
        Color.lerp(field, sukoonCalmFieldColor(wash.color, dark: dark), lean)!,
    ]);
  }
}

/// Animated calm backdrop: slow-drifting soft colour fields from a
/// photo palette/preset, tinted by time of day, under [child].
///
/// Performance contract: one [CustomPaint] in a [RepaintBoundary],
/// repaint throttled to [SukoonCalmBackdropMotion.stepsPerSecond]
/// steps/s via a quantized phase notifier — the [AnimationController]
/// ticks but the canvas only repaints when the quantized step flips.
/// Reduced motion (`MediaQuery.disableAnimations`) or `animate: false`
/// paints a single static frame and never starts the ticker. Matte
/// radial washes only — no blur, no glow, no neon.
class SukoonAnimatedCalmBackdrop extends StatefulWidget {
  const SukoonAnimatedCalmBackdrop({
    super.key,
    this.preset,
    this.palette,
    this.dark = false,
    this.animate = true,
    this.period = const Duration(seconds: 48),
    this.phase,
    this.now,
    this.useDayWash = true,
    this.staticPhase = 0.35,
    required this.child,
  });

  /// Photo preset to take palette/surface/seed from.
  final SukoonPhotoThemePreset? preset;

  /// Raw palette (wins over [preset]'s source palette when given).
  final List<Color>? palette;

  final bool dark;

  /// Master switch; reduced-motion settings override it to static.
  final bool animate;

  /// One full drift cycle. Slow on purpose — calm is the feature.
  final Duration period;

  /// Fixed day phase; null resolves from [now] / the clock.
  final SukoonDayPhase? phase;

  /// Clock override for demos/tests.
  final DateTime? now;

  /// Tint fields + overlay by time of day.
  final bool useDayWash;

  /// Drift phase (0–1) used for the static/reduced-motion frame.
  final double staticPhase;

  final Widget child;

  @override
  State<SukoonAnimatedCalmBackdrop> createState() =>
      _SukoonAnimatedCalmBackdropState();
}

class _SukoonAnimatedCalmBackdropState extends State<SukoonAnimatedCalmBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  final ValueNotifier<double> _phase = ValueNotifier<double>(0);
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _phase.value = widget.staticPhase;
    _controller.addListener(_onTick);
  }

  @override
  void didUpdateWidget(SukoonAnimatedCalmBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    _phase.dispose();
    super.dispose();
  }

  void _onTick() {
    // Throttle: only publish (and thus repaint) when the quantized
    // step changes — a few times per second, not every frame.
    final int steps = math.max(
      1,
      widget.period.inSeconds * SukoonCalmBackdropMotion.stepsPerSecond,
    );
    final double quantized = SukoonCalmBackdropMotion.quantize(
      _controller.value,
      steps,
    );
    if (quantized != _phase.value) _phase.value = quantized;
  }

  void _syncTicker(bool shouldRun) {
    if (shouldRun == _running) return;
    _running = shouldRun;
    if (shouldRun) {
      _controller.repeat();
    } else {
      _controller.stop();
      _phase.value = widget.staticPhase;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _syncTicker(widget.animate && !reduceMotion);

    final SukoonPhotoThemePreset? preset = widget.preset;
    final List<Color> palette =
        widget.palette ??
        preset?.sourcePalette ??
        const <Color>[SukoonGlassColors.sage, SukoonGlassColors.gold];
    final Color base = preset == null
        ? (widget.dark ? const Color(0xFF141A16) : SukoonGlassColors.ivory)
        : (widget.dark ? preset.surfaceDark : preset.surfaceLight);
    final SukoonDayWash? wash = widget.useDayWash
        ? (widget.phase == null
              ? SukoonDayPhase.washAt(widget.now ?? DateTime.now())
              : SukoonDayWash(
                  phase: widget.phase!,
                  color: widget.phase!.washColor,
                  opacity: widget.phase!.washOpacity,
                ))
        : null;
    final List<Color> fields = SukoonCalmBackdropMotion.calmFields(
      palette,
      dark: widget.dark,
      wash: wash,
      seed: preset?.accent ?? SukoonGlassColors.gold,
    );
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ExcludeSemantics(
          child: RepaintBoundary(
            child: ValueListenableBuilder<double>(
              valueListenable: _phase,
              builder: (BuildContext context, double phase, Widget? _) {
                return CustomPaint(
                  painter: _CalmFieldsPainter(
                    phase: phase,
                    fields: fields,
                    base: base,
                    dark: widget.dark,
                    rtl: rtl,
                    wash: wash,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// Matte soft fields: radial alpha washes drifting on
/// [SukoonCalmBackdropMotion.fieldCenters], a whisper of day wash on
/// top. No blur filter, no shadow — nothing that could read as glow.
class _CalmFieldsPainter extends CustomPainter {
  const _CalmFieldsPainter({
    required this.phase,
    required this.fields,
    required this.base,
    required this.dark,
    required this.rtl,
    required this.wash,
  });

  final double phase;
  final List<Color> fields;
  final Color base;
  final bool dark;
  final bool rtl;
  final SukoonDayWash? wash;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final List<Offset> centers = SukoonCalmBackdropMotion.fieldCenters(
      phase,
      rtl: rtl,
    );
    final List<double> alphas = SukoonCalmBackdropMotion.fieldAlphas(
      dark: dark,
    );
    final double longest = math.max(size.width, size.height);
    for (int i = 0; i < centers.length; i++) {
      final Color color = fields[i % fields.length];
      final Offset at = Offset(
        centers[i].dx * size.width,
        centers[i].dy * size.height,
      );
      final double radius = SukoonCalmBackdropMotion.fieldRadii[i] * longest;
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              color.withValues(alpha: alphas[i]),
              color.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: at, radius: radius)),
      );
    }
    final SukoonDayWash? dayWash = wash;
    if (dayWash != null) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..color = dayWash.color.withValues(
            alpha: (dayWash.opacity * 0.45).clamp(0, 0.30),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_CalmFieldsPainter old) =>
      old.phase != phase ||
      old.fields != fields ||
      old.base != base ||
      old.dark != dark ||
      old.rtl != rtl ||
      old.wash?.color != wash?.color ||
      old.wash?.opacity != wash?.opacity;
}

// ---------------------------------------------------------------------------
// Previews (studio/demo surfaces, RTL-first)
// ---------------------------------------------------------------------------

/// Duotone icon chips + seed tint scale for one [SukoonPhotoIconTheme].
class SukoonPhotoIconThemePreview extends StatelessWidget {
  const SukoonPhotoIconThemePreview({
    super.key,
    required this.theme,
    this.icons = const <IconData>[
      // Placeholder glyphs are supplied by the caller in real use;
      // the preview only needs shapes to tint.
    ],
  });

  final SukoonPhotoIconTheme theme;

  /// Optional glyphs, one per role; falls back to seed dots.
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (int i = 0; i < theme.duotones.length; i++)
              _duotoneChip(theme.duotones[i], i),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            for (final Color step in theme.seedTintScale) ...<Widget>[
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: step,
                  borderRadius: sukoonGlassPetalRadius(
                    9,
                    Directionality.of(context),
                  ),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }

  Widget _duotoneChip(SukoonDuotonePair pair, int index) {
    return Semantics(
      label: 'أيقونة ${pair.role.labelAr}',
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: pair.background,
          borderRadius: BorderRadius.circular(18),
        ),
        child: index < icons.length
            ? Icon(icons[index], size: 24, color: pair.foreground)
            : Center(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: pair.foreground,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
      ),
    );
  }
}

/// Home + lock widget miniatures in one [SukoonPhotoWidgetThemes] pair:
/// a calm clock/balance card each, petal glass, gold seed, Arabic.
class SukoonPhotoWidgetPreview extends StatelessWidget {
  const SukoonPhotoWidgetPreview({
    super.key,
    required this.themes,
    this.title = 'يومك بهدوء',
    this.value = '٢٤° مشمس',
    this.subtitle = 'القاهرة • نسيم خفيف',
  });

  final SukoonPhotoWidgetThemes themes;
  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: _mini(context, themes.home)),
        const SizedBox(width: 12),
        Expanded(child: _mini(context, themes.lock)),
      ],
    );
  }

  Widget _mini(BuildContext context, SukoonPhotoWidgetTheme theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: theme.decoration(Directionality.of(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  theme.kind.labelAr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: theme.textSecondary,
                    height: 1.3,
                  ),
                ),
              ),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: theme.seed,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
              height: 1.3,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: theme.accent,
              height: 1.3,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: theme.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Preset extension sugar
// ---------------------------------------------------------------------------

/// v19 derivations hanging directly off the v18 preset.
extension SukoonPhotoThemeExtV19 on SukoonPhotoThemePreset {
  /// Icon theme (seed tints + duotones) for this preset.
  SukoonPhotoIconTheme iconTheme({bool dark = false}) =>
      SukoonPhotoIconThemeEngine.derive(this, dark: dark);

  /// Home + lock widget themes for this preset.
  SukoonPhotoWidgetThemes widgetThemes({bool darkHome = false}) =>
      SukoonPhotoWidgetThemeEngine.derive(this, darkHome: darkHome);

  /// Analogous / complementary-muted / triadic-muted variants.
  List<SukoonHarmonyVariant> harmonyVariants() =>
      SukoonPaletteHarmony.variants(this);

  /// One harmony variant by [kind].
  SukoonHarmonyVariant harmony(SukoonPaletteHarmonyKind kind) =>
      SukoonPaletteHarmony.variant(this, kind);
}
