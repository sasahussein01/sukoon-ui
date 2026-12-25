// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v16 — core identity depth.
///
/// Four pieces deepen the v14/v15 Glass Island identity (calm frosted
/// glass, black island, petal + gold-seed signature, Arabic RTL first)
/// without adding glow, aurora or neon anywhere:
///
/// 1. [SukoonCalmBackdropV16] — a richer procedural backdrop: layered
///    ivory / sage / olive / gold-seed washes drifting very slowly
///    (static under reduced motion), with dawn / meadow / olive-night /
///    ivory presets.
/// 2. Seed-tinted glass — [SukoonSeedGlassTokensV16.derive] turns any
///    seed colour plus an estimated backdrop colour into frost tokens
///    whose ink is contrast-checked (WCAG AA) against what the eye
///    actually sees through the glass.
/// 3. [SukoonIslandScrollReactor] — the black island reacts to scroll:
///    expanded at the top, compact while scrolling down, a progress
///    ring tracking scroll fraction. State machine is the pure,
///    testable [SukoonIslandScrollLogicV16].
/// 4. [SukoonLightGlassAuto] — performance light-glass: sustained frame
///    jank steps blur down (full → reduced → solid) with hysteresis, so
///    weak GPUs get calm solid frost instead of stutter. The policy,
///    [SukoonLightGlassPolicyV16], is pure logic and unit-testable.
library;

import 'dart:math' as math;
import 'dart:ui' show FrameTiming, lerpDouble;

import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/widgets.dart';

import 'sukoon_glass_a11y_perf_v15.dart';
import 'sukoon_glass_refraction.dart';
import 'sukoon_glass_surface.dart';
import 'sukoon_glass_tokens.dart';
import 'sukoon_island_v5.dart';

// ---------------------------------------------------------------------------
// 1. Calm backdrop v16
// ---------------------------------------------------------------------------

/// The four v16 calm backdrop presets.
enum SukoonCalmBackdropPresetV16 {
  /// Warm ivory morning: pale gold seed wash over sage-ivory.
  dawn,

  /// Greenest light preset: sage and olive washes over ivory.
  meadow,

  /// Deep olive night for dark glass and the wallet-style stack.
  oliveNight,

  /// Near-plain ivory; washes barely there, for dense content.
  ivory;

  /// Arabic label for pickers/galleries.
  String get labelAr => switch (this) {
    SukoonCalmBackdropPresetV16.dawn => 'فجر هادئ',
    SukoonCalmBackdropPresetV16.meadow => 'مرج مريمية',
    SukoonCalmBackdropPresetV16.oliveNight => 'ليل زيتوني',
    SukoonCalmBackdropPresetV16.ivory => 'عاجي صافٍ',
  };

  /// English label.
  String get label => switch (this) {
    SukoonCalmBackdropPresetV16.dawn => 'Calm Dawn',
    SukoonCalmBackdropPresetV16.meadow => 'Sage Meadow',
    SukoonCalmBackdropPresetV16.oliveNight => 'Olive Night',
    SukoonCalmBackdropPresetV16.ivory => 'Pure Ivory',
  };

  /// Whether glass over this backdrop should use light ink.
  bool get isDark => this == SukoonCalmBackdropPresetV16.oliveNight;

  /// The layered wash palette for this preset.
  SukoonCalmBackdropPaletteV16 get palette => switch (this) {
    SukoonCalmBackdropPresetV16.dawn => const SukoonCalmBackdropPaletteV16(
      baseGradient: <Color>[
        Color(0xFFF6EEDD),
        Color(0xFFF1E9D3),
        Color(0xFFE6E3CB),
      ],
      sageWash: Color(0xFFA9BEA4),
      oliveWash: Color(0xFF8A9164),
      ivoryWash: Color(0xFFFFFBF0),
      seedTint: SukoonGlassColors.gold,
      dark: false,
    ),
    SukoonCalmBackdropPresetV16.meadow => const SukoonCalmBackdropPaletteV16(
      baseGradient: <Color>[
        Color(0xFFE3ECDA),
        Color(0xFFF2F0DF),
        Color(0xFFD8E4CB),
      ],
      sageWash: Color(0xFF8FAE8C),
      oliveWash: Color(0xFF77804F),
      ivoryWash: Color(0xFFF8F6EA),
      seedTint: SukoonGlassColors.gold,
      dark: false,
    ),
    SukoonCalmBackdropPresetV16.oliveNight =>
      const SukoonCalmBackdropPaletteV16(
        baseGradient: <Color>[
          Color(0xFF242B1B),
          Color(0xFF171C11),
          Color(0xFF0F120A),
        ],
        sageWash: Color(0xFF3E5C48),
        oliveWash: Color(0xFF4C552F),
        ivoryWash: Color(0xFF2E3624),
        seedTint: SukoonGlassColors.goldSoft,
        dark: true,
      ),
    SukoonCalmBackdropPresetV16.ivory => const SukoonCalmBackdropPaletteV16(
      baseGradient: <Color>[
        Color(0xFFF8F5EA),
        Color(0xFFF4F1E6),
        Color(0xFFECE8D8),
      ],
      sageWash: Color(0xFFC4D2BC),
      oliveWash: Color(0xFFB9BC9C),
      ivoryWash: Color(0xFFFFFFFF),
      seedTint: SukoonGlassColors.gold,
      dark: false,
    ),
  };

  /// Matching frost tokens for glass sitting on this backdrop.
  SukoonGlassTokens get glassTokens => switch (this) {
    SukoonCalmBackdropPresetV16.oliveNight => SukoonGlassTokens.onyxOlive,
    SukoonCalmBackdropPresetV16.meadow => SukoonGlassTokens.sage,
    _ => SukoonGlassTokens.ivory,
  };
}

/// Layered wash colours for one calm backdrop. All matte and
/// desaturated: depth comes from overlapping soft washes, never glow.
@immutable
class SukoonCalmBackdropPaletteV16 {
  const SukoonCalmBackdropPaletteV16({
    required this.baseGradient,
    required this.sageWash,
    required this.oliveWash,
    required this.ivoryWash,
    required this.seedTint,
    required this.dark,
  });

  /// Diagonal base gradient, top-start to bottom-end.
  final List<Color> baseGradient;
  final Color sageWash;
  final Color oliveWash;
  final Color ivoryWash;

  /// The gold-seed tint wash — the one warm note, kept faint.
  final Color seedTint;
  final bool dark;

  /// Rough average colour of the backdrop (base gradient + washes at
  /// their painted alphas). Feed this to seed-glass derivation when no
  /// better backdrop estimate exists.
  Color get averageColor {
    Color mix = baseGradient[baseGradient.length ~/ 2];
    mix = Color.alphaBlend(sageWash.withValues(alpha: 0.16), mix);
    mix = Color.alphaBlend(oliveWash.withValues(alpha: 0.12), mix);
    mix = Color.alphaBlend(seedTint.withValues(alpha: 0.08), mix);
    return mix;
  }

  /// WCAG relative luminance of [averageColor], 0–1.
  double get backdropLuminance =>
      SukoonGlassA11yContrast.luminance(averageColor);

  SukoonCalmBackdropPaletteV16 copyWith({Color? seedTint}) {
    return SukoonCalmBackdropPaletteV16(
      baseGradient: baseGradient,
      sageWash: sageWash,
      oliveWash: oliveWash,
      ivoryWash: ivoryWash,
      seedTint: seedTint ?? this.seedTint,
      dark: dark,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonCalmBackdropPaletteV16 &&
      other.sageWash == sageWash &&
      other.oliveWash == oliveWash &&
      other.ivoryWash == ivoryWash &&
      other.seedTint == seedTint &&
      other.dark == dark &&
      other.baseGradient.length == baseGradient.length &&
      List.generate(
        baseGradient.length,
        (int i) => other.baseGradient[i] == baseGradient[i],
      ).every((bool e) => e);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(baseGradient),
    sageWash,
    oliveWash,
    ivoryWash,
    seedTint,
    dark,
  );
}

/// Normalised (0–1) centres of the four backdrop washes at [phase]
/// (0–1, wraps), in paint order: sage, olive, ivory, seed.
///
/// Drift is deliberately tiny — a few percent of the screen over a full
/// cycle — so the backdrop feels alive without ever moving under text.
/// Pure and testable; [rtl] mirrors the composition horizontally.
List<Offset> sukoonCalmWashCentersV16(double phase, {bool rtl = true}) {
  final double t = phase * 2 * math.pi;
  Offset drift(double x, double y, double ax, double ay, double offset) {
    final double dx = math.sin(t + offset) * ax;
    final double dy = math.cos(t * 0.8 + offset) * ay;
    final double px = rtl ? 1 - (x + dx) : x + dx;
    return Offset(px.clamp(0.0, 1.0), (y + dy).clamp(0.0, 1.0));
  }

  return <Offset>[
    drift(0.82, 0.10, 0.045, 0.030, 0.0), // sage, top-end
    drift(0.12, 0.78, 0.040, 0.035, 2.1), // olive, bottom-start
    drift(0.30, 0.32, 0.035, 0.028, 4.0), // ivory, upper-middle
    drift(0.74, 0.62, 0.030, 0.040, 1.2), // seed tint, lower-end
  ];
}

/// Paints the v16 calm backdrop: base gradient, four soft radial
/// washes, and one faint petal arc as the signature. Wash alphas are
/// capped low (≤0.38 even at max intensity) — this is matte tonal
/// layering, not glow pools.
class SukoonCalmBackdropPainterV16 extends CustomPainter {
  const SukoonCalmBackdropPainterV16({
    required this.palette,
    this.phase = 0.35,
    this.intensity = 1,
    this.rtl = true,
  });

  final SukoonCalmBackdropPaletteV16 palette;

  /// Drift phase 0–1. Static painters should keep the default.
  final double phase;

  /// Wash strength multiplier, clamped 0–1.5.
  final double intensity;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double k = intensity.clamp(0.0, 1.5);
    double alpha(double base) => (base * k).clamp(0.0, 0.38);

    final Paint base = Paint()
      ..shader = LinearGradient(
        begin: rtl ? Alignment.topRight : Alignment.topLeft,
        end: rtl ? Alignment.bottomLeft : Alignment.bottomRight,
        colors: palette.baseGradient,
      ).createShader(rect);
    canvas.drawRect(rect, base);

    final List<Offset> centers = sukoonCalmWashCentersV16(phase, rtl: rtl);
    final List<(Color, double, double)> washes = <(Color, double, double)>[
      (palette.sageWash, alpha(palette.dark ? 0.34 : 0.30), 0.85),
      (palette.oliveWash, alpha(palette.dark ? 0.30 : 0.24), 0.95),
      (palette.ivoryWash, alpha(palette.dark ? 0.16 : 0.42), 0.75),
      (palette.seedTint, alpha(palette.dark ? 0.14 : 0.16), 0.55),
    ];
    final double diag = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    for (int i = 0; i < washes.length; i++) {
      final (Color color, double a, double radiusScale) = washes[i];
      if (a <= 0) continue;
      final Offset center = Offset(
        centers[i].dx * size.width,
        centers[i].dy * size.height,
      );
      final double radius = diag * 0.5 * radiusScale;
      final Paint wash = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: a),
            color.withValues(alpha: a * 0.45),
            color.withValues(alpha: 0),
          ],
          stops: const <double>[0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, wash);
    }

    // Signature: one faint petal arc sweeping from the seed corner
    // (bottom-start). A hairline, not a decoration competing with UI.
    final Color arcColor = palette.dark
        ? SukoonGlassColors.goldSoft
        : SukoonGlassColors.sage;
    final Paint arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = arcColor.withValues(alpha: alpha(0.10));
    final Offset arcCenter = Offset(
      rtl ? size.width * 1.02 : -size.width * 0.02,
      size.height * 1.04,
    );
    canvas.drawCircle(arcCenter, diag * 0.52, arc);
    canvas.drawCircle(
      arcCenter,
      diag * 0.52 - 26,
      arc..color = arcColor.withValues(alpha: alpha(0.06)),
    );
  }

  @override
  bool shouldRepaint(SukoonCalmBackdropPainterV16 oldDelegate) =>
      oldDelegate.palette != palette ||
      oldDelegate.phase != phase ||
      oldDelegate.intensity != intensity ||
      oldDelegate.rtl != rtl;
}

/// The v16 calm backdrop widget. Glass sits on this; the backdrop
/// itself never blurs.
///
/// The sage wash drifts over [period] (default 28s, there and back).
/// Animation stops entirely when [animate] is false or the platform
/// asks for reduced motion (`MediaQuery.disableAnimations`), settling
/// on a fixed pleasant phase instead of freezing mid-drift at 0.
class SukoonCalmBackdropV16 extends StatefulWidget {
  const SukoonCalmBackdropV16({
    super.key,
    required this.child,
    this.preset = SukoonCalmBackdropPresetV16.meadow,
    this.palette,
    this.animate = true,
    this.period = const Duration(seconds: 28),
    this.intensity = 1,
    this.seedColor,
  });

  final Widget child;
  final SukoonCalmBackdropPresetV16 preset;

  /// Full palette override; wins over [preset] and [seedColor].
  final SukoonCalmBackdropPaletteV16? palette;
  final bool animate;

  /// One full drift cycle (there and back is two periods).
  final Duration period;

  /// Wash strength, clamped 0–1.5 by the painter.
  final double intensity;

  /// Recolours only the faint seed-tint wash (brand seed support).
  final Color? seedColor;

  @override
  State<SukoonCalmBackdropV16> createState() => _SukoonCalmBackdropV16State();
}

class _SukoonCalmBackdropV16State extends State<SukoonCalmBackdropV16>
    with SingleTickerProviderStateMixin {
  static const double _stillPhase = 0.35;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
    value: _stillPhase,
  );
  bool _running = false;

  SukoonCalmBackdropPaletteV16 get _palette =>
      widget.palette ??
      (widget.seedColor == null
          ? widget.preset.palette
          : widget.preset.palette.copyWith(seedTint: widget.seedColor));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(SukoonCalmBackdropV16 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _controller.duration = widget.period;
    }
    _syncAnimation();
  }

  void _syncAnimation() {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final bool shouldRun = widget.animate && !reduced;
    if (shouldRun && !_running) {
      _running = true;
      _controller.repeat(reverse: true);
    } else if (!shouldRun && _running) {
      _running = false;
      _controller.stop();
      _controller.value = _stillPhase;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? _) => CustomPaint(
              painter: SukoonCalmBackdropPainterV16(
                palette: _palette,
                phase: _controller.value,
                intensity: widget.intensity,
                rtl: rtl,
              ),
              size: Size.infinite,
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Seed-tinted glass
// ---------------------------------------------------------------------------

/// Weighted WCAG luminance estimate for a backdrop described by a few
/// representative [colors] (e.g. gradient stops). [weights] defaults to
/// equal; mismatched lengths fall back to equal weights.
double sukoonEstimateBackdropLuminanceV16(
  List<Color> colors, {
  List<double>? weights,
}) {
  if (colors.isEmpty) return 0;
  final bool useWeights = weights != null && weights.length == colors.length;
  double sum = 0;
  double total = 0;
  for (int i = 0; i < colors.length; i++) {
    final double w = useWeights ? weights[i].clamp(0.0, 1.0) : 1.0;
    sum += SukoonGlassA11yContrast.luminance(colors[i]) * w;
    total += w;
  }
  return total <= 0 ? 0 : sum / total;
}

/// The contrast-safe ink for text directly on [background].
///
/// Sukoon's tinted strong inks are preferred, but on mid-luminance
/// backgrounds neither clears WCAG AA 4.5 (their worst case measures
/// ≈4.0), so there — and only there — this falls back to pure black
/// or white, whose worst-case meeting point is √21 ≈ 4.58. The
/// result therefore always clears AA.
Color sukoonContrastSafeInkV16(Color background) {
  final double darkRatio = SukoonGlassA11yContrast.ratio(
    SukoonGlassContrast.inkStrong,
    background,
  );
  final double lightRatio = SukoonGlassA11yContrast.ratio(
    SukoonGlassContrast.inkStrongDark,
    background,
  );
  if (darkRatio >= 4.5 || lightRatio >= 4.5) {
    return darkRatio >= lightRatio
        ? SukoonGlassContrast.inkStrong
        : SukoonGlassContrast.inkStrongDark;
  }
  const Color black = Color(0xFF000000);
  const Color white = Color(0xFFFFFFFF);
  return SukoonGlassA11yContrast.ratio(black, background) >=
          SukoonGlassA11yContrast.ratio(white, background)
      ? black
      : white;
}

/// Glass tokens derived from a seed colour over an estimated backdrop.
///
/// Derivation keeps the seed's hue but calms it: saturation is capped
/// (matte, never neon), lightness is pushed toward ivory on light
/// backdrops or lifted olive-charcoal on dark ones, and frost alpha is
/// raised step by step until the chosen ink clears WCAG AA (4.5)
/// against the composited colour the eye actually sees. [contrastRatio]
/// reports the measured result so callers can verify, not trust.
@immutable
class SukoonSeedGlassTokensV16 {
  const SukoonSeedGlassTokensV16({
    required this.glass,
    required this.seed,
    required this.backdrop,
    required this.ink,
    required this.mutedInk,
    required this.edge,
    required this.seedDot,
    required this.backdropLuminance,
    required this.contrastRatio,
  });

  /// Frost tokens ready for [SukoonGlassSurface].
  final SukoonGlassTokens glass;

  /// The seed colour this was derived from (brand / user accent).
  final Color seed;

  /// The backdrop colour estimate used for derivation.
  final Color backdrop;

  /// Contrast-safe primary text colour on this glass.
  final Color ink;

  /// Secondary text colour; still ≥3.0 against [effectiveColor] for
  /// large/secondary text in all derived combinations we ship.
  final Color mutedInk;

  /// Hairline edge colour (seed-hued, defined — not plain white).
  final Color edge;

  /// Calmed seed colour for the petal seed dot.
  final Color seedDot;

  /// WCAG luminance of [backdrop], 0–1.
  final double backdropLuminance;

  /// Measured ink-vs-effective-glass contrast ratio (target ≥ 4.5).
  final double contrastRatio;

  bool get dark => glass.dark;

  /// What the eye sees: frost tint composited over the backdrop.
  Color get effectiveColor => SukoonGlassA11yContrast.composite(
    glass.tintColor,
    glass.tintOpacity,
    backdrop,
  );

  /// Derives seed glass for [seed] over [backdrop].
  ///
  /// [dark] forces ink polarity; by default it follows measured
  /// backdrop luminance (< 0.20 counts as dark — sage/olive surfaces
  /// land dark, ivory/gold land light).
  factory SukoonSeedGlassTokensV16.derive({
    required Color seed,
    required Color backdrop,
    bool? dark,
    double radius = 26,
    double blur = 22,
  }) {
    final double lum = SukoonGlassA11yContrast.luminance(backdrop);
    final bool isDark = dark ?? lum < 0.20;
    final HSLColor hsl = HSLColor.fromColor(seed);

    // Calm the seed: cap saturation, keep a whisper of hue identity.
    // Caps sit below the matte ceiling (0.40) with headroom for
    // 8-bit quantisation at extreme lightness, which can otherwise
    // push measured saturation back over the cap.
    double sat = math.min(hsl.saturation, isDark ? 0.30 : 0.34);
    if (hsl.saturation > 0.08 && sat < 0.12) sat = 0.12;
    final double lightness = isDark
        ? (0.20 + hsl.lightness * 0.10).clamp(0.20, 0.30)
        : (0.86 + hsl.lightness * 0.08).clamp(0.86, 0.94);
    final Color tint = hsl
        .withSaturation(sat)
        .withLightness(lightness)
        .toColor();

    // Raise frost alpha until the better ink clears AA. The loop is
    // bounded (≤13 steps) and deterministic — pure derivation.
    double alpha = isDark ? 0.34 : 0.52;
    Color ink = sukoonContrastSafeInkV16(
      SukoonGlassA11yContrast.composite(tint, alpha, backdrop),
    );
    double ratio = SukoonGlassA11yContrast.ratio(
      ink,
      SukoonGlassA11yContrast.composite(tint, alpha, backdrop),
    );
    while (ratio < 4.5 && alpha < 0.94) {
      alpha = math.min(alpha + 0.04, 0.94);
      final Color effective = SukoonGlassA11yContrast.composite(
        tint,
        alpha,
        backdrop,
      );
      ink = sukoonContrastSafeInkV16(effective);
      ratio = SukoonGlassA11yContrast.ratio(ink, effective);
    }

    final Color edge = hsl
        .withSaturation(math.min(hsl.saturation, 0.45))
        .withLightness(isDark ? 0.72 : 0.40)
        .toColor();
    final Color seedDot = hsl
        .withSaturation(hsl.saturation.clamp(0.25, 0.55))
        .withLightness(hsl.lightness.clamp(0.38, 0.62))
        .toColor();
    final Color muted = Color.lerp(
      ink,
      SukoonGlassA11yContrast.composite(tint, alpha, backdrop),
      0.38,
    )!;

    return SukoonSeedGlassTokensV16(
      glass: SukoonGlassTokens(
        blur: blur,
        tintOpacity: alpha,
        edgeOpacity: isDark ? 0.32 : 0.55,
        depth: isDark ? 0.6 : 0.5,
        radius: radius,
        tintColor: tint,
        dark: isDark,
      ),
      seed: seed,
      backdrop: backdrop,
      ink: ink,
      mutedInk: muted,
      edge: edge,
      seedDot: seedDot,
      backdropLuminance: lum,
      contrastRatio: ratio,
    );
  }

  /// Derives seed glass matched to a v16 backdrop [preset], using the
  /// palette's average colour as the backdrop estimate.
  factory SukoonSeedGlassTokensV16.fromPreset(
    SukoonCalmBackdropPresetV16 preset, {
    Color seed = SukoonGlassColors.gold,
    double radius = 26,
  }) {
    return SukoonSeedGlassTokensV16.derive(
      seed: seed,
      backdrop: preset.palette.averageColor,
      dark: preset.isDark,
      radius: radius,
      blur: preset.glassTokens.blur,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonSeedGlassTokensV16 &&
      other.glass == glass &&
      other.seed == seed &&
      other.backdrop == backdrop &&
      other.ink == ink &&
      other.edge == edge &&
      other.seedDot == seedDot;

  @override
  int get hashCode => Object.hash(glass, seed, backdrop, ink, edge, seedDot);
}

/// Contrast-safe text colour for seed glass of [seed] over [backdrop],
/// without building the full token set.
Color sukoonSeedGlassTextColorV16({
  required Color seed,
  required Color backdrop,
  bool? dark,
}) => SukoonSeedGlassTokensV16.derive(
  seed: seed,
  backdrop: backdrop,
  dark: dark,
).ink;

/// A frosted glass surface tinted from a seed colour.
///
/// Pass either [tokens] (pre-derived) or [seed] + [backdrop] and the
/// surface derives them. Text inside inherits the contrast-safe ink;
/// the petal corner and calmed seed dot are on by default — this is
/// the signature surface of v16.
class SukoonSeedGlassSurface extends StatelessWidget {
  const SukoonSeedGlassSurface({
    super.key,
    required this.child,
    this.tokens,
    this.seed = SukoonGlassColors.gold,
    this.backdrop,
    this.preset,
    this.padding,
    this.onTap,
    this.petal = true,
    this.seedDot = true,
  });

  final Widget child;
  final SukoonSeedGlassTokensV16? tokens;
  final Color seed;

  /// Backdrop estimate; defaults to [preset]'s average, else ivory.
  final Color? backdrop;
  final SukoonCalmBackdropPresetV16? preset;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool petal;
  final bool seedDot;

  SukoonSeedGlassTokensV16 get _tokens =>
      tokens ??
      SukoonSeedGlassTokensV16.derive(
        seed: seed,
        backdrop:
            backdrop ?? preset?.palette.averageColor ?? SukoonGlassColors.ivory,
        dark: preset?.isDark,
      );

  @override
  Widget build(BuildContext context) {
    final SukoonSeedGlassTokensV16 t = _tokens;
    Widget inner = DefaultTextStyle.merge(
      style: TextStyle(color: t.ink),
      child: child,
    );
    if (seedDot) {
      inner = Stack(
        children: <Widget>[
          inner,
          PositionedDirectional(
            top: 0,
            end: 0,
            child: SukoonGlassSeed(size: 7, color: t.seedDot),
          ),
        ],
      );
    }
    return SukoonGlassSurface(
      tokens: t.glass,
      padding: padding ?? const EdgeInsets.all(20),
      onTap: onTap,
      petal: petal,
      child: inner,
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Island reacts to scroll
// ---------------------------------------------------------------------------

/// How the island presents itself for the current scroll position.
enum SukoonIslandScrollStateV16 {
  /// At (or near) the top: full island, title visible.
  expandedAtTop,

  /// Scrolling down through content: smallest pill, ring only.
  compactScrolling,

  /// Deliberate scroll back up: half-revealed, title returns.
  peekRevealed;

  /// Arabic label for galleries/devtools.
  String get labelAr => switch (this) {
    SukoonIslandScrollStateV16.expandedAtTop => 'موسّعة في الأعلى',
    SukoonIslandScrollStateV16.compactScrolling => 'مضغوطة أثناء التمرير',
    SukoonIslandScrollStateV16.peekRevealed => 'تظهر عند الرجوع',
  };

  /// Morph target: 0 = fully expanded, 1 = fully compact.
  double get compactness => switch (this) {
    SukoonIslandScrollStateV16.expandedAtTop => 0,
    SukoonIslandScrollStateV16.peekRevealed => 0.45,
    SukoonIslandScrollStateV16.compactScrolling => 1,
  };
}

/// Immutable result of one scroll-logic update.
@immutable
class SukoonIslandScrollSnapshotV16 {
  const SukoonIslandScrollSnapshotV16({
    required this.state,
    required this.fraction,
    required this.offset,
  });

  static const SukoonIslandScrollSnapshotV16 initial =
      SukoonIslandScrollSnapshotV16(
        state: SukoonIslandScrollStateV16.expandedAtTop,
        fraction: 0,
        offset: 0,
      );

  final SukoonIslandScrollStateV16 state;

  /// Scroll fraction 0–1 (0 when content does not scroll).
  final double fraction;
  final double offset;

  bool get isAtTop => state == SukoonIslandScrollStateV16.expandedAtTop;
  double get compactness => state.compactness;

  /// Whole percent for semantics/labels, e.g. 42 for «٤٢٪» rendering
  /// by the caller.
  int get percent => (fraction * 100).round();

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandScrollSnapshotV16 &&
      other.state == state &&
      other.fraction == fraction &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(state, fraction, offset);

  @override
  String toString() =>
      'SukoonIslandScrollSnapshotV16($state, '
      'fraction: ${fraction.toStringAsFixed(3)}, offset: $offset)';
}

/// Pure scroll → island state machine. No widgets, no listeners:
/// feed it offsets, read snapshots. Hysteresis is built in — small
/// direction jitter inside [directionDeadZone] never flips the state,
/// and revealing takes a more deliberate upward scroll than compacting
/// takes downward, so the island does not flicker while reading.
class SukoonIslandScrollLogicV16 {
  SukoonIslandScrollLogicV16({
    this.topExtent = 24,
    this.compactAfter = 120,
    this.directionDeadZone = 8,
  }) : assert(topExtent >= 0),
       assert(compactAfter > topExtent),
       assert(directionDeadZone >= 0);

  /// Offsets at or below this count as "at the top" (expanded).
  final double topExtent;

  /// Downward scroll only compacts once past this offset, so short
  /// pages and pull-to-refresh never shrink the island.
  final double compactAfter;

  /// Accumulated same-direction pixels needed to change state.
  final double directionDeadZone;

  SukoonIslandScrollSnapshotV16 _snapshot =
      SukoonIslandScrollSnapshotV16.initial;
  double _accumulatedDelta = 0;

  SukoonIslandScrollSnapshotV16 get snapshot => _snapshot;

  /// Feeds one scroll observation. [delta] is pixels scrolled since
  /// the last update (positive = towards the end); when omitted it is
  /// derived from the previous offset.
  SukoonIslandScrollSnapshotV16 update({
    required double offset,
    required double maxExtent,
    double? delta,
  }) {
    final double d = delta ?? (offset - _snapshot.offset);
    final double fraction = maxExtent <= 0
        ? 0
        : (offset / maxExtent).clamp(0.0, 1.0);

    SukoonIslandScrollStateV16 next = _snapshot.state;
    if (offset <= topExtent) {
      next = SukoonIslandScrollStateV16.expandedAtTop;
      _accumulatedDelta = 0;
    } else {
      // Accumulate only same-direction movement; a reversal restarts.
      if ((_accumulatedDelta > 0 && d < 0) ||
          (_accumulatedDelta < 0 && d > 0)) {
        _accumulatedDelta = d;
      } else {
        _accumulatedDelta += d;
      }
      if (_accumulatedDelta > directionDeadZone && offset > compactAfter) {
        next = SukoonIslandScrollStateV16.compactScrolling;
        _accumulatedDelta = 0;
      } else if (_accumulatedDelta < -directionDeadZone * 2) {
        next = SukoonIslandScrollStateV16.peekRevealed;
        _accumulatedDelta = 0;
      } else if (offset < compactAfter * 0.5 &&
          next == SukoonIslandScrollStateV16.compactScrolling) {
        // Drifted back near the top without a deliberate reveal:
        // soften to peek rather than staying fully compact.
        next = SukoonIslandScrollStateV16.peekRevealed;
      }
    }

    _snapshot = SukoonIslandScrollSnapshotV16(
      state: next,
      fraction: fraction,
      offset: offset,
    );
    return _snapshot;
  }

  void reset() {
    _snapshot = SukoonIslandScrollSnapshotV16.initial;
    _accumulatedDelta = 0;
  }
}

/// ChangeNotifier bridge between a [ScrollController] (or raw scroll
/// notifications) and [SukoonIslandScrollLogicV16]. Optionally drives a
/// [SukoonIslandV5Controller] so the real v5 island compacts/expands
/// with scroll; content ownership stays with the caller.
class SukoonIslandScrollControllerV16 extends ChangeNotifier {
  SukoonIslandScrollControllerV16({
    SukoonIslandScrollLogicV16? logic,
    this.islandController,
    this.syncIsland = true,
  }) : _logic = logic ?? SukoonIslandScrollLogicV16();

  final SukoonIslandScrollLogicV16 _logic;

  /// Optional v5 island to compact/expand in sync with scroll state.
  final SukoonIslandV5Controller? islandController;

  /// When false, [islandController] is left untouched (caller syncs).
  final bool syncIsland;

  ScrollController? _attached;
  SukoonIslandScrollSnapshotV16 _snapshot =
      SukoonIslandScrollSnapshotV16.initial;

  SukoonIslandScrollSnapshotV16 get snapshot => _snapshot;
  SukoonIslandScrollStateV16 get state => _snapshot.state;
  double get fraction => _snapshot.fraction;

  /// Starts listening to [controller]. Re-attaching replaces the old
  /// subscription; the scroll controller itself is never disposed here.
  void attach(ScrollController controller) {
    if (identical(_attached, controller)) return;
    detach();
    _attached = controller;
    controller.addListener(_onScroll);
    if (controller.hasClients) _onScroll();
  }

  void detach() {
    _attached?.removeListener(_onScroll);
    _attached = null;
  }

  void _onScroll() {
    final ScrollController? c = _attached;
    if (c == null || !c.hasClients) return;
    updateFromMetrics(c.position);
  }

  /// Feeds scroll metrics directly (NotificationListener path).
  void updateFromMetrics(ScrollMetrics metrics) {
    update(offset: metrics.pixels, maxExtent: metrics.maxScrollExtent);
  }

  /// Feeds one observation; notifies only when something visible
  /// changed (state, or fraction moved by ≥0.001).
  void update({required double offset, required double maxExtent}) {
    final SukoonIslandScrollSnapshotV16 before = _snapshot;
    _snapshot = _logic.update(offset: offset, maxExtent: maxExtent);
    if (syncIsland &&
        islandController != null &&
        before.state != _snapshot.state) {
      switch (_snapshot.state) {
        case SukoonIslandScrollStateV16.compactScrolling:
          islandController!.compact();
        case SukoonIslandScrollStateV16.expandedAtTop:
        case SukoonIslandScrollStateV16.peekRevealed:
          if (islandController!.data != null) islandController!.expand();
      }
    }
    if (before.state != _snapshot.state ||
        (before.fraction - _snapshot.fraction).abs() >= 0.001) {
      notifyListeners();
    }
  }

  void reset() {
    _logic.reset();
    _snapshot = SukoonIslandScrollSnapshotV16.initial;
    notifyListeners();
  }

  @override
  void dispose() {
    detach();
    super.dispose();
  }
}

/// Progress ring painted around the island seed. Starts at the top;
/// sweep direction follows reading direction (RTL sweeps mirrored).
class SukoonIslandProgressRingPainterV16 extends CustomPainter {
  const SukoonIslandProgressRingPainterV16({
    required this.fraction,
    this.color = SukoonGlassColors.gold,
    this.trackColor = const Color(0x33FFFFFF),
    this.strokeWidth = 2.4,
    this.rtl = true,
  });

  final double fraction;
  final Color color;
  final Color trackColor;
  final double strokeWidth;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);
    final double f = fraction.clamp(0.0, 1.0);
    if (f <= 0) return;
    final Paint progress = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      (rtl ? -1 : 1) * 2 * math.pi * f,
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(SukoonIslandProgressRingPainterV16 oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.rtl != rtl;
}

/// Wraps a scrollable [child] and floats the black island above it,
/// reacting to scroll: expanded with title at the top, compact pill
/// with a gold progress ring while scrolling down, half-revealed on
/// the way back up.
///
/// Works three ways, in priority order: pass [controller] (yours),
/// pass [scrollController] (attached for you), or pass neither and
/// scroll notifications from [child] are observed. Pass
/// [islandController] to render the real [SukoonIslandV5] instead of
/// the built-in pill (the ring then rides as a small badge).
class SukoonIslandScrollReactor extends StatefulWidget {
  const SukoonIslandScrollReactor({
    super.key,
    required this.child,
    this.controller,
    this.scrollController,
    this.islandController,
    this.title = 'سكون',
    this.showProgressRing = true,
    this.topPadding = 12,
  });

  final Widget child;
  final SukoonIslandScrollControllerV16? controller;
  final ScrollController? scrollController;
  final SukoonIslandV5Controller? islandController;

  /// Title shown while expanded (built-in pill only).
  final String title;
  final bool showProgressRing;
  final double topPadding;

  @override
  State<SukoonIslandScrollReactor> createState() =>
      _SukoonIslandScrollReactorState();
}

class _SukoonIslandScrollReactorState extends State<SukoonIslandScrollReactor> {
  SukoonIslandScrollControllerV16? _own;

  SukoonIslandScrollControllerV16 get _controller =>
      widget.controller ??
      (_own ??= SukoonIslandScrollControllerV16(
        islandController: widget.islandController,
      ));

  @override
  void initState() {
    super.initState();
    if (widget.scrollController != null) {
      _controller.attach(widget.scrollController!);
    }
  }

  @override
  void didUpdateWidget(SukoonIslandScrollReactor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      if (widget.scrollController != null) {
        _controller.attach(widget.scrollController!);
      } else {
        _controller.detach();
      }
    }
  }

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  bool _onNotification(ScrollNotification notification) {
    // Only the outermost vertical scrollable drives the island.
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _controller.updateFromMetrics(notification.metrics);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Stack(
      children: <Widget>[
        NotificationListener<ScrollNotification>(
          onNotification: _onNotification,
          child: widget.child,
        ),
        Positioned(
          top: widget.topPadding,
          left: 16,
          right: 16,
          child: Center(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (BuildContext context, Widget? _) {
                final SukoonIslandScrollSnapshotV16 snap = _controller.snapshot;
                return Semantics(
                  label:
                      'جزيرة سكون، ${snap.state.labelAr}، '
                      'تقدّم التمرير ${snap.percent}٪',
                  child: widget.islandController != null
                      ? _v5Island(snap, rtl)
                      : _pill(snap, rtl, reduced),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _ring(SukoonIslandScrollSnapshotV16 snap, bool rtl, double size) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: SukoonIslandProgressRingPainterV16(
          fraction: snap.fraction,
          rtl: rtl,
        ),
        child: const Center(child: SukoonGlassSeed(size: 6)),
      ),
    );
  }

  Widget _v5Island(SukoonIslandScrollSnapshotV16 snap, bool rtl) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        SukoonIslandV5(controller: widget.islandController),
        if (widget.showProgressRing)
          PositionedDirectional(
            end: -10,
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: SukoonGlassColors.island,
                shape: BoxShape.circle,
              ),
              child: _ring(snap, rtl, 20),
            ),
          ),
      ],
    );
  }

  Widget _pill(SukoonIslandScrollSnapshotV16 snap, bool rtl, bool reduced) {
    final double c = snap.compactness;
    final double width = lerpDouble(196, 118, c)!;
    final double height = lerpDouble(46, 36, c)!;
    return AnimatedContainer(
      duration: reduced ? Duration.zero : const Duration(milliseconds: 460),
      curve: const SukoonIslandSpringCurve(),
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: sukoonGlassPetalRadius(
          height / 2,
          Directionality.of(context),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1E241E).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (widget.showProgressRing) ...<Widget>[
            _ring(snap, rtl, 24),
            const SizedBox(width: 10),
          ] else ...<Widget>[
            const SukoonGlassSeed(size: 7),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: AnimatedOpacity(
              duration: reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              opacity: c >= 1 ? 0 : 1,
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: SukoonGlassColors.inkDark,
                ),
              ),
            ),
          ),
          if (c < 1) ...<Widget>[
            const SizedBox(width: 10),
            Text(
              '${snap.percent}٪',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: SukoonGlassColors.goldSoft.withValues(alpha: 0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Performance light-glass auto mode
// ---------------------------------------------------------------------------

/// Blur tier the light-glass policy currently allows.
enum SukoonLightGlassTierV16 {
  /// Full frosted blur as designed.
  full,

  /// Blur sigma cut to 45%, frost slightly stronger to compensate.
  reduced,

  /// No backdrop blur at all: solid frost, cheapest possible frame.
  solid;

  /// Arabic label for galleries/devtools.
  String get labelAr => switch (this) {
    SukoonLightGlassTierV16.full => 'زجاج كامل',
    SukoonLightGlassTierV16.reduced => 'زجاج مخفّف',
    SukoonLightGlassTierV16.solid => 'زجاج مصمت خفيف',
  };

  String get label => switch (this) {
    SukoonLightGlassTierV16.full => 'Full glass',
    SukoonLightGlassTierV16.reduced => 'Reduced glass',
    SukoonLightGlassTierV16.solid => 'Solid light glass',
  };

  /// Multiplier applied to blur sigma at this tier.
  double get blurScale => switch (this) {
    SukoonLightGlassTierV16.full => 1,
    SukoonLightGlassTierV16.reduced => 0.45,
    SukoonLightGlassTierV16.solid => 0,
  };

  /// Adapts [tokens] to this tier. Reduced/solid raise frost alpha so
  /// text stays readable when the backdrop stops being blurred away.
  SukoonGlassTokens applyTo(SukoonGlassTokens tokens) {
    return switch (this) {
      SukoonLightGlassTierV16.full => tokens,
      SukoonLightGlassTierV16.reduced => tokens.copyWith(
        blur: tokens.blur * blurScale,
        tintOpacity: math.max(tokens.tintOpacity, 0.62),
      ),
      SukoonLightGlassTierV16.solid => tokens.copyWith(
        blur: 0,
        tintOpacity: math.max(tokens.tintOpacity, 0.92),
        edgeOpacity: math.max(tokens.edgeOpacity, 0.7),
      ),
    };
  }

  /// One step cheaper, or null when already solid.
  SukoonLightGlassTierV16? get downgraded => switch (this) {
    SukoonLightGlassTierV16.full => SukoonLightGlassTierV16.reduced,
    SukoonLightGlassTierV16.reduced => SukoonLightGlassTierV16.solid,
    SukoonLightGlassTierV16.solid => null,
  };

  /// One step richer, or null when already full.
  SukoonLightGlassTierV16? get upgraded => switch (this) {
    SukoonLightGlassTierV16.solid => SukoonLightGlassTierV16.reduced,
    SukoonLightGlassTierV16.reduced => SukoonLightGlassTierV16.full,
    SukoonLightGlassTierV16.full => null,
  };
}

/// Percentile of [samples] (0–1, nearest-rank). Pure helper so the
/// policy's math is directly testable. Empty input returns 0.
double sukoonFramePercentileV16(List<double> samples, double p) {
  if (samples.isEmpty) return 0;
  final List<double> sorted = List<double>.of(samples)..sort();
  final int rank = (p.clamp(0.0, 1.0) * sorted.length).ceil();
  return sorted[(rank - 1).clamp(0, sorted.length - 1)];
}

/// Frame-time → blur-tier policy with hysteresis.
///
/// Honest thresholds, based on the 60fps frame budget (16.7ms):
/// sustained p90 frame time above [degradeAboveMs] (20ms, i.e. the
/// frame is missing vsync by a fifth) steps blur down one tier at a
/// time; only p90 above [severeAboveMs] (33ms, two missed vsyncs)
/// drops straight to solid. Recovery is
/// deliberately harder than degradation: p90 must stay under
/// [recoverBelowMs] (13.5ms — real headroom, not just "not janking")
/// for [recoverStreak] consecutive evaluations, and a cooldown after
/// every change prevents tier flapping. A single spike cannot move
/// the tier: decisions use the p90 of a [windowSize]-frame window,
/// evaluated every [evaluateEvery] frames after [minSamples].
///
/// Caveat, stated plainly: frame time is build + raster for the whole
/// screen; blur is only one contributor. This policy reacts to
/// sustained jank whatever its cause, on the theory that solid frost
/// is the cheapest thing glass can give back.
class SukoonLightGlassPolicyV16 extends ChangeNotifier {
  SukoonLightGlassPolicyV16({
    this.budgetMs = 16.7,
    this.degradeAboveMs = 20,
    this.severeAboveMs = 33,
    this.recoverBelowMs = 13.5,
    this.windowSize = 30,
    this.minSamples = 12,
    this.evaluateEvery = 10,
    this.recoverStreak = 4,
    this.cooldownEvaluations = 3,
    SukoonLightGlassTierV16 initialTier = SukoonLightGlassTierV16.full,
  }) : assert(recoverBelowMs < budgetMs),
       assert(budgetMs < degradeAboveMs),
       assert(degradeAboveMs < severeAboveMs),
       assert(windowSize >= minSamples),
       _tier = initialTier;

  /// 60fps frame budget in milliseconds.
  final double budgetMs;

  /// p90 above this (with >25% jank) steps one tier down.
  final double degradeAboveMs;

  /// p90 above this drops straight to solid, skipping reduced.
  final double severeAboveMs;

  /// p90 must stay below this to count toward recovery.
  final double recoverBelowMs;

  /// Rolling frame window kept for statistics.
  final int windowSize;

  /// No decisions before this many frames.
  final int minSamples;

  /// Evaluate once per this many new frames.
  final int evaluateEvery;

  /// Consecutive healthy evaluations needed to step one tier up.
  final int recoverStreak;

  /// Evaluations to wait after any tier change before the next.
  final int cooldownEvaluations;

  final List<double> _samples = <double>[];
  SukoonLightGlassTierV16 _tier;
  int _sinceEvaluation = 0;
  int _cooldown = 0;
  int _healthyStreak = 0;
  int _evaluations = 0;
  bool _locked = false;
  String _lastChangeReason = 'initial tier';

  SukoonLightGlassTierV16 get tier => _tier;

  /// True after [forceTier] — automatic decisions are suspended.
  bool get isLocked => _locked;

  /// Why the tier last changed (devtools/logging, English).
  String get lastChangeReason => _lastChangeReason;

  int get sampleCount => _samples.length;
  int get evaluations => _evaluations;

  /// Mean frame time over the current window (ms).
  double get meanMs => _samples.isEmpty
      ? 0
      : _samples.fold<double>(0, (double a, double b) => a + b) /
            _samples.length;

  /// p90 frame time over the current window (ms).
  double get p90Ms => sukoonFramePercentileV16(_samples, 0.9);

  /// Fraction of window frames over [budgetMs], 0–1.
  double get jankRatio => _samples.isEmpty
      ? 0
      : _samples.where((double ms) => ms > budgetMs).length / _samples.length;

  /// Feeds one frame duration. Returns the (possibly new) tier.
  SukoonLightGlassTierV16 addFrame(Duration frameTime) =>
      addFrameMs(frameTime.inMicroseconds / 1000);

  /// Feeds one frame time in milliseconds. Returns the current tier.
  SukoonLightGlassTierV16 addFrameMs(double ms) {
    if (ms.isNaN || ms < 0) return _tier;
    _samples.add(ms);
    if (_samples.length > windowSize) _samples.removeAt(0);
    if (_locked) return _tier;
    _sinceEvaluation++;
    if (_samples.length >= minSamples && _sinceEvaluation >= evaluateEvery) {
      _sinceEvaluation = 0;
      _evaluate();
    }
    return _tier;
  }

  void _evaluate() {
    _evaluations++;
    if (_cooldown > 0) {
      _cooldown--;
      return;
    }
    final double p90 = p90Ms;
    final double jank = jankRatio;

    if (p90 > severeAboveMs) {
      _setTier(
        SukoonLightGlassTierV16.solid,
        'severe jank: p90 ${p90.toStringAsFixed(1)}ms, '
        'jank ${(jank * 100).round()}%',
      );
      return;
    }
    if (p90 > degradeAboveMs && jank > 0.25) {
      final SukoonLightGlassTierV16? down = _tier.downgraded;
      if (down != null) {
        _setTier(
          down,
          'sustained jank: p90 ${p90.toStringAsFixed(1)}ms, '
          'jank ${(jank * 100).round()}%',
        );
      }
      _healthyStreak = 0;
      return;
    }
    if (p90 < recoverBelowMs && jank < 0.05) {
      _healthyStreak++;
      if (_healthyStreak >= recoverStreak) {
        final SukoonLightGlassTierV16? up = _tier.upgraded;
        if (up != null) {
          _setTier(
            up,
            'recovered: p90 ${p90.toStringAsFixed(1)}ms for '
            '$recoverStreak evaluations',
          );
        }
        _healthyStreak = 0;
      }
    } else {
      _healthyStreak = 0;
    }
  }

  void _setTier(SukoonLightGlassTierV16 tier, String reason) {
    if (tier == _tier) return;
    _tier = tier;
    _lastChangeReason = reason;
    _cooldown = cooldownEvaluations;
    _healthyStreak = 0;
    notifyListeners();
  }

  /// Manually pins the tier (settings screen, low-power mode…).
  /// Automatic decisions resume after [unlock].
  void forceTier(SukoonLightGlassTierV16 tier, {String reason = 'manual'}) {
    _locked = true;
    _lastChangeReason = reason;
    if (tier != _tier) {
      _tier = tier;
      notifyListeners();
    }
  }

  void unlock() {
    _locked = false;
    _healthyStreak = 0;
    _cooldown = cooldownEvaluations;
  }

  /// Clears samples and statistics; tier is kept.
  void reset() {
    _samples.clear();
    _sinceEvaluation = 0;
    _cooldown = 0;
    _healthyStreak = 0;
    _evaluations = 0;
  }
}

/// Provides the current light-glass tier to a subtree.
class SukoonLightGlassScopeV16 extends InheritedWidget {
  const SukoonLightGlassScopeV16({
    super.key,
    required this.tier,
    required super.child,
  });

  final SukoonLightGlassTierV16 tier;

  static SukoonLightGlassTierV16 of(BuildContext context) {
    final SukoonLightGlassScopeV16? scope = context
        .dependOnInheritedWidgetOfExactType<SukoonLightGlassScopeV16>();
    return scope?.tier ?? SukoonLightGlassTierV16.full;
  }

  /// [tokens] adapted to the tier in scope (full when no scope).
  static SukoonGlassTokens adapt(
    BuildContext context,
    SukoonGlassTokens tokens,
  ) => of(context).applyTo(tokens);

  @override
  bool updateShouldNotify(SukoonLightGlassScopeV16 oldWidget) =>
      oldWidget.tier != tier;
}

/// Watches real frame timings and publishes the light-glass tier to
/// its subtree via [SukoonLightGlassScopeV16].
///
/// Drop it near the app root; glass below reads the tier through the
/// scope (or use [SukoonAdaptiveGlassSurfaceV16], which does it for
/// you). Inject [policy] to share one policy across screens or to
/// drive it manually in tests. With [enabled] false no timings are
/// collected and the tier stays wherever the policy left it.
class SukoonLightGlassAuto extends StatefulWidget {
  const SukoonLightGlassAuto({
    super.key,
    required this.child,
    this.policy,
    this.enabled = true,
    this.onTierChanged,
  });

  final Widget child;
  final SukoonLightGlassPolicyV16? policy;
  final bool enabled;
  final ValueChanged<SukoonLightGlassTierV16>? onTierChanged;

  /// Current tier in scope (full when no [SukoonLightGlassAuto] above).
  static SukoonLightGlassTierV16 of(BuildContext context) =>
      SukoonLightGlassScopeV16.of(context);

  @override
  State<SukoonLightGlassAuto> createState() => _SukoonLightGlassAutoState();
}

class _SukoonLightGlassAutoState extends State<SukoonLightGlassAuto> {
  SukoonLightGlassPolicyV16? _own;
  SukoonLightGlassTierV16 _tier = SukoonLightGlassTierV16.full;
  bool _timingsAttached = false;

  SukoonLightGlassPolicyV16 get _policy =>
      widget.policy ?? (_own ??= SukoonLightGlassPolicyV16());

  @override
  void initState() {
    super.initState();
    _tier = _policy.tier;
    _policy.addListener(_onPolicy);
    _syncTimings();
  }

  @override
  void didUpdateWidget(SukoonLightGlassAuto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.policy != widget.policy) {
      (oldWidget.policy ?? _own)?.removeListener(_onPolicy);
      _policy.addListener(_onPolicy);
      _tier = _policy.tier;
    }
    _syncTimings();
  }

  void _syncTimings() {
    if (widget.enabled && !_timingsAttached) {
      SchedulerBinding.instance.addTimingsCallback(_onTimings);
      _timingsAttached = true;
    } else if (!widget.enabled && _timingsAttached) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
      _timingsAttached = false;
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final FrameTiming timing in timings) {
      _policy.addFrame(timing.totalSpan);
    }
  }

  void _onPolicy() {
    if (!mounted) return;
    final SukoonLightGlassTierV16 next = _policy.tier;
    if (next == _tier) return;
    setState(() => _tier = next);
    widget.onTierChanged?.call(next);
  }

  @override
  void dispose() {
    if (_timingsAttached) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
    _policy.removeListener(_onPolicy);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SukoonLightGlassScopeV16(tier: _tier, child: widget.child);
  }
}

/// A [SukoonGlassSurface] whose tokens automatically follow the
/// light-glass tier in scope: full frost on healthy frames, reduced
/// blur under sustained jank, solid frost when frames are severe.
class SukoonAdaptiveGlassSurfaceV16 extends StatelessWidget {
  const SukoonAdaptiveGlassSurfaceV16({
    super.key,
    required this.child,
    this.tokens,
    this.padding,
    this.onTap,
    this.petal = true,
    this.seedDot = false,
  });

  final Widget child;

  /// Base tokens before tier adaptation; defaults to ivory frost.
  final SukoonGlassTokens? tokens;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool petal;
  final bool seedDot;

  @override
  Widget build(BuildContext context) {
    final SukoonGlassTokens base = tokens ?? SukoonGlassTokens.ivory;
    return SukoonGlassSurface(
      tokens: SukoonLightGlassScopeV16.adapt(context, base),
      padding: padding ?? const EdgeInsets.all(20),
      onTap: onTap,
      petal: petal,
      seedDot: seedDot,
      child: child,
    );
  }
}
