// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Studio Pro v2 (v13) — أدوات تصميم إضافية داخل التطبيق:
// مولّد تناسق ألوان (مكمّل/متناظر/ثلاثي…)، استوديو تدرّجات، استوديو
// ظلال، استوديو زوايا/أشكال، مدقّق إيقاع المسافات، وتوكنز محاذاة
// بصرية. كل أداة ويدجت مستقلة + نموذج نقي قابل للاختبار وتوليد كود.
//
// Studio Pro v2 additions: color-harmony generator, gradient studio,
// shadow studio, radius/shape studio, spacing-rhythm validator and
// optical-alignment tokens. Every tool is a standalone widget plus a
// pure, testable model with Dart code generation.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../icons.dart';
import '../../icon_button.dart';
import '../../color_scheme.dart';
import '../../selectable_text.dart';
import '../../slider.dart';
import '../../switch.dart';
import '../../theme.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Color harmony
// ---------------------------------------------------------------------------

/// أنواع تناسق الألوان — color-harmony kinds (hue-wheel relations).
enum SukoonHarmonyKind {
  complementary('مكمّل', 'Complementary', <double>[0, 180]),
  analogous('متناظر', 'Analogous', <double>[-30, 0, 30]),
  triadic('ثلاثي', 'Triadic', <double>[0, 120, 240]),
  splitComplementary('مكمّل منقسم', 'Split complementary', <double>[
    0,
    150,
    210,
  ]),
  tetradic('رباعي', 'Tetradic', <double>[0, 90, 180, 270]),
  monochromatic('أحادي', 'Monochromatic', <double>[0, 0, 0, 0]);

  const SukoonHarmonyKind(this.nameAr, this.nameEn, this.hueOffsets);

  /// الاسم بالعربية.
  final String nameAr;

  /// English name.
  final String nameEn;

  /// Hue offsets in degrees from the seed.
  final List<double> hueOffsets;
}

/// لوحة متناسقة مولّدة — a generated harmony palette.
@immutable
class SukoonHarmony {
  const SukoonHarmony({
    required this.seed,
    required this.kind,
    required this.colors,
  });

  /// Seed color the palette was generated from.
  final Color seed;

  /// Harmony relation used.
  final SukoonHarmonyKind kind;

  /// Palette colors, seed first (monochromatic: light→dark steps).
  final List<Color> colors;

  /// Hex strings (`#0B6552`) for design-tool handoff.
  List<String> get hexes => colors.map(SukoonColorHarmony.hex).toList();

  /// Copy-paste Dart list literal.
  String toCode() =>
      'const List<Color> palette = <Color>[${colors.map(SukoonColorHarmony.dartColor).join(', ')}];';
}

/// مولّد التناسق — pure harmony math on the HSL hue wheel.
///
/// ```dart
/// final SukoonHarmony h =
///     SukoonColorHarmony.generate(SukoonColors.lightPrimary,
///         SukoonHarmonyKind.triadic);
/// ```
abstract final class SukoonColorHarmony {
  /// Rotate [color]'s hue by [degrees] (wraps around the wheel),
  /// keeping saturation and lightness.
  static Color rotateHue(Color color, double degrees) {
    final HSLColor hsl = HSLColor.fromColor(color);
    return hsl.withHue((hsl.hue + degrees) % 360).toColor();
  }

  /// Generate the [kind] palette for [seed].
  static SukoonHarmony generate(Color seed, SukoonHarmonyKind kind) {
    if (kind == SukoonHarmonyKind.monochromatic) {
      final HSLColor hsl = HSLColor.fromColor(seed);
      final List<Color> colors = <Color>[
        for (final double l in <double>[0.82, 0.62, hsl.lightness, 0.24])
          hsl.withLightness(l.clamp(0.05, 0.95)).toColor(),
      ];
      return SukoonHarmony(seed: seed, kind: kind, colors: colors);
    }
    return SukoonHarmony(
      seed: seed,
      kind: kind,
      colors: <Color>[
        for (final double offset in kind.hueOffsets) rotateHue(seed, offset),
      ],
    );
  }

  /// `#RRGGBB` hex for [color].
  static String hex(Color color) {
    final int v = color.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  /// `Color(0xFFRRGGBB)` Dart literal for [color].
  static String dartColor(Color color) {
    final int v = color.toARGB32();
    return 'Color(0x${v.toRadixString(16).padLeft(8, '0').toUpperCase()})';
  }
}

/// استوديو التناسق — harmony studio widget: seed swatches, kind
/// picker, live palette with hex labels and copyable Dart.
class SukoonHarmonyStudio extends StatefulWidget {
  const SukoonHarmonyStudio({
    super.key,
    this.initialSeed = SukoonColors.lightPrimary,
    this.onChanged,
  });

  /// Seed color shown first.
  final Color initialSeed;

  /// Called whenever the palette changes.
  final ValueChanged<SukoonHarmony>? onChanged;

  @override
  State<SukoonHarmonyStudio> createState() => _SukoonHarmonyStudioState();
}

class _SukoonHarmonyStudioState extends State<SukoonHarmonyStudio> {
  late Color _seed = widget.initialSeed;
  SukoonHarmonyKind _kind = SukoonHarmonyKind.triadic;

  static const List<Color> _seeds = <Color>[
    SukoonColors.lightPrimary,
    SukoonColors.lightSeed,
    Color(0xFF7C4DFF),
    Color(0xFF1565C0),
    Color(0xFFAD1457),
    Color(0xFF2E7D32),
    Color(0xFFEF6C00),
    Color(0xFF37474F),
  ];

  SukoonHarmony get _harmony => SukoonColorHarmony.generate(_seed, _kind);

  void _emit() => widget.onChanged?.call(_harmony);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    final SukoonHarmony harmony = _harmony;
    return _StudioCard(
      title: arabic ? 'تناسق الألوان' : 'Color harmony',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              for (final Color seed in _seeds)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: SukoonSpacing.sm,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _seed = seed);
                      _emit();
                    },
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: seed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _seed == seed
                              ? scheme.primary
                              : scheme.outlineVariant,
                          width: _seed == seed ? 3 : 1,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonHarmonyKind kind in SukoonHarmonyKind.values)
                GestureDetector(
                  onTap: () {
                    setState(() => _kind = kind);
                    _emit();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: _kind == kind
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    ),
                    child: Text(
                      arabic ? kind.nameAr : kind.nameEn,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: _kind == kind
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _kind == kind
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              for (final Color color in harmony.colors)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: SukoonSpacing.xs,
                    ),
                    child: Column(
                      children: <Widget>[
                        Container(
                          height: 64,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.md,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          SukoonColorHarmony.hex(color),
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          _CodeRow(code: harmony.toCode()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Gradient studio
// ---------------------------------------------------------------------------

/// مواصفة تدرّج — gradient specification (pure model).
@immutable
class SukoonGradientSpec {
  const SukoonGradientSpec({required this.colors, this.angleDegrees = 135});

  /// Color stops, evenly spaced.
  final List<Color> colors;

  /// Direction angle in degrees (0 = to the end edge, 90 = down).
  final double angleDegrees;

  /// The Flutter gradient (directional, RTL-mirroring).
  LinearGradient toGradient() {
    final double rad = angleDegrees * math.pi / 180;
    double snap(double v) => v.abs() < 1e-9 ? 0 : v;
    final Alignment end = Alignment(snap(math.cos(rad)), snap(math.sin(rad)));
    return LinearGradient(
      begin: Alignment(-end.x, -end.y),
      end: end,
      colors: colors,
    );
  }

  /// Copy-paste Dart.
  String toCode() {
    final String stops = colors.map(SukoonColorHarmony.dartColor).join(', ');
    return 'SukoonGradientSpec(colors: <Color>[$stops], '
        'angleDegrees: ${angleDegrees.round()}).toGradient()';
  }

  SukoonGradientSpec copyWith({List<Color>? colors, double? angleDegrees}) {
    return SukoonGradientSpec(
      colors: colors ?? this.colors,
      angleDegrees: angleDegrees ?? this.angleDegrees,
    );
  }
}

/// استوديو التدرّجات — gradient studio: harmony-fed stops, angle
/// slider, live preview, generated Dart.
class SukoonGradientStudio extends StatefulWidget {
  const SukoonGradientStudio({super.key, this.onChanged});

  /// Called whenever the gradient changes.
  final ValueChanged<SukoonGradientSpec>? onChanged;

  @override
  State<SukoonGradientStudio> createState() => _SukoonGradientStudioState();
}

class _SukoonGradientStudioState extends State<SukoonGradientStudio> {
  SukoonGradientSpec _spec = const SukoonGradientSpec(
    colors: <Color>[
      SukoonColors.lightPrimary,
      SukoonColors.lightSecondary,
      SukoonColors.lightSeed,
    ],
  );

  void _update(SukoonGradientSpec next) {
    setState(() => _spec = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return _StudioCard(
      title: arabic ? 'استوديو التدرّجات' : 'Gradient studio',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 110,
            decoration: BoxDecoration(
              gradient: _spec.toGradient(),
              borderRadius: SukoonRadius.petal.resolve(
                Directionality.of(context),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          _SliderRow(
            label: arabic ? 'الزاوية' : 'Angle',
            value: '${_spec.angleDegrees.round()}°',
            slider: Slider(
              value: _spec.angleDegrees,
              min: 0,
              max: 360,
              divisions: 72,
              onChanged: (double v) => _update(_spec.copyWith(angleDegrees: v)),
            ),
          ),
          Row(
            children: <Widget>[
              for (int i = 0; i < _spec.colors.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: SukoonSpacing.sm,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      final List<Color> next = List<Color>.of(_spec.colors);
                      next[i] = SukoonColorHarmony.rotateHue(next[i], 30);
                      _update(_spec.copyWith(colors: next));
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _spec.colors[i],
                        borderRadius: BorderRadius.circular(SukoonRadius.sm),
                      ),
                      child: const Icon(
                        Icons.rotate_right_rounded,
                        size: 16,
                        color: Color(0xFFFFFFFF),
                      ),
                    ),
                  ),
                ),
              Text(
                arabic
                    ? 'المس لونًا لتدوير درجته'
                    : 'Tap a stop to rotate its hue',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          _CodeRow(code: _spec.toCode()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shadow studio
// ---------------------------------------------------------------------------

/// مواصفة ظل — shadow specification (pure model).
@immutable
class SukoonShadowSpec {
  const SukoonShadowSpec({
    this.color = SukoonColors.lightPrimaryDeep,
    this.blur = 24,
    this.offsetY = 10,
    this.spread = -4,
    this.opacity = 0.18,
  });

  /// Shadow tint color (Sukoon shadows are tinted, never pure black).
  final Color color;

  /// Blur radius.
  final double blur;

  /// Vertical offset.
  final double offsetY;

  /// Spread radius (negative = tighter, Sukoon style).
  final double spread;

  /// Shadow opacity 0..1.
  final double opacity;

  /// The Flutter shadow list (soft two-layer Sukoon shadow).
  List<BoxShadow> toBoxShadows() {
    return <BoxShadow>[
      BoxShadow(
        color: color.withValues(alpha: opacity),
        blurRadius: blur,
        offset: Offset(0, offsetY),
        spreadRadius: spread,
      ),
      BoxShadow(
        color: color.withValues(alpha: opacity * 0.55),
        blurRadius: blur * 0.4,
        offset: Offset(0, offsetY * 0.35),
        spreadRadius: spread * 0.5,
      ),
    ];
  }

  /// Copy-paste Dart.
  String toCode() {
    return 'SukoonShadowSpec(color: ${SukoonColorHarmony.dartColor(color)}, '
        'blur: ${blur.round()}, offsetY: ${offsetY.round()}, '
        'spread: ${spread.round()}, opacity: ${opacity.toStringAsFixed(2)})'
        '.toBoxShadows()';
  }

  SukoonShadowSpec copyWith({
    Color? color,
    double? blur,
    double? offsetY,
    double? spread,
    double? opacity,
  }) {
    return SukoonShadowSpec(
      color: color ?? this.color,
      blur: blur ?? this.blur,
      offsetY: offsetY ?? this.offsetY,
      spread: spread ?? this.spread,
      opacity: opacity ?? this.opacity,
    );
  }
}

/// استوديو الظلال — shadow studio with live card preview.
class SukoonShadowStudio extends StatefulWidget {
  const SukoonShadowStudio({super.key, this.onChanged});

  /// Called whenever the shadow changes.
  final ValueChanged<SukoonShadowSpec>? onChanged;

  @override
  State<SukoonShadowStudio> createState() => _SukoonShadowStudioState();
}

class _SukoonShadowStudioState extends State<SukoonShadowStudio> {
  SukoonShadowSpec _spec = const SukoonShadowSpec();

  void _update(SukoonShadowSpec next) {
    setState(() => _spec = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return _StudioCard(
      title: arabic ? 'استوديو الظلال' : 'Shadow studio',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 110,
            margin: const EdgeInsets.all(SukoonSpacing.lg),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: SukoonRadius.petal.resolve(
                Directionality.of(context),
              ),
              boxShadow: _spec.toBoxShadows(),
            ),
            alignment: Alignment.center,
            child: Text(
              arabic ? 'بطاقة سكون' : 'Sukoon card',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ),
          _SliderRow(
            label: arabic ? 'الضبابية' : 'Blur',
            value: '${_spec.blur.round()}',
            slider: Slider(
              value: _spec.blur,
              min: 0,
              max: 64,
              onChanged: (double v) => _update(_spec.copyWith(blur: v)),
            ),
          ),
          _SliderRow(
            label: arabic ? 'الإزاحة' : 'Offset Y',
            value: '${_spec.offsetY.round()}',
            slider: Slider(
              value: _spec.offsetY,
              min: 0,
              max: 40,
              onChanged: (double v) => _update(_spec.copyWith(offsetY: v)),
            ),
          ),
          _SliderRow(
            label: arabic ? 'الشفافية' : 'Opacity',
            value: _spec.opacity.toStringAsFixed(2),
            slider: Slider(
              value: _spec.opacity,
              min: 0,
              max: 0.5,
              onChanged: (double v) => _update(_spec.copyWith(opacity: v)),
            ),
          ),
          _CodeRow(code: _spec.toCode()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Radius / shape studio
// ---------------------------------------------------------------------------

/// مواصفة شكل — corner/shape specification (pure model).
@immutable
class SukoonShapeSpec {
  const SukoonShapeSpec({
    this.radius = SukoonRadius.lg,
    this.petal = true,
    this.seedCorner = SukoonRadius.xs,
  });

  /// Main corner radius.
  final double radius;

  /// Petal shape: three generous corners + one small seed corner.
  final bool petal;

  /// Seed-corner radius when [petal] is true.
  final double seedCorner;

  /// Directional border radius (mirrors in RTL).
  BorderRadiusDirectional get borderRadius => petal
      ? BorderRadiusDirectional.only(
          topStart: Radius.circular(radius),
          topEnd: Radius.circular(radius),
          bottomEnd: Radius.circular(radius),
          bottomStart: Radius.circular(seedCorner),
        )
      : BorderRadiusDirectional.all(Radius.circular(radius));

  /// Copy-paste Dart.
  String toCode() {
    return 'SukoonShapeSpec(radius: ${radius.round()}, petal: $petal, '
        'seedCorner: ${seedCorner.round()}).borderRadius';
  }

  SukoonShapeSpec copyWith({double? radius, bool? petal, double? seedCorner}) {
    return SukoonShapeSpec(
      radius: radius ?? this.radius,
      petal: petal ?? this.petal,
      seedCorner: seedCorner ?? this.seedCorner,
    );
  }
}

/// استوديو الأشكال — radius/shape studio with petal preview.
class SukoonShapeStudio extends StatefulWidget {
  const SukoonShapeStudio({super.key, this.onChanged});

  /// Called whenever the shape changes.
  final ValueChanged<SukoonShapeSpec>? onChanged;

  @override
  State<SukoonShapeStudio> createState() => _SukoonShapeStudioState();
}

class _SukoonShapeStudioState extends State<SukoonShapeStudio> {
  SukoonShapeSpec _spec = const SukoonShapeSpec();

  void _update(SukoonShapeSpec next) {
    setState(() => _spec = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
    return _StudioCard(
      title: arabic ? 'استوديو الأشكال' : 'Shape studio',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: _spec.borderRadius.resolve(
                Directionality.of(context),
              ),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
            ),
            alignment: Alignment.center,
            child: Text(
              arabic ? 'زاوية البتلة' : 'Petal corner',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          _SliderRow(
            label: arabic ? 'نصف القطر' : 'Radius',
            value: '${_spec.radius.round()}',
            slider: Slider(
              value: _spec.radius,
              min: 0,
              max: 48,
              divisions: 48,
              onChanged: (double v) => _update(_spec.copyWith(radius: v)),
            ),
          ),
          _SliderRow(
            label: arabic ? 'زاوية البذرة' : 'Seed corner',
            value: '${_spec.seedCorner.round()}',
            slider: Slider(
              value: _spec.seedCorner,
              min: 0,
              max: 32,
              divisions: 32,
              onChanged: _spec.petal
                  ? (double v) => _update(_spec.copyWith(seedCorner: v))
                  : null,
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  arabic ? 'شكل البتلة' : 'Petal shape',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              Switch(
                value: _spec.petal,
                onChanged: (bool v) => _update(_spec.copyWith(petal: v)),
              ),
            ],
          ),
          _CodeRow(code: _spec.toCode()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Spacing rhythm validator
// ---------------------------------------------------------------------------

/// تقرير إيقاع المسافات — spacing-rhythm validation report.
@immutable
class SukoonSpacingReport {
  const SukoonSpacingReport({
    required this.values,
    required this.base,
    required this.issues,
    required this.score,
  });

  /// Values that were checked.
  final List<double> values;

  /// Rhythm base unit (usually 4).
  final double base;

  /// Human-readable problems (Arabic + English).
  final List<String> issues;

  /// 0..1 rhythm score (1 = perfectly on-rhythm).
  final double score;

  /// True when there are no issues.
  bool get isValid => issues.isEmpty;
}

/// مدقّق إيقاع المسافات — validates a spacing scale against the
/// Sukoon 4pt rhythm: every value a multiple of the base, strictly
/// increasing, no near-duplicate steps.
///
/// ```dart
/// final SukoonSpacingReport r =
///     SukoonSpacingRhythm.validate(<double>[4, 8, 12, 16, 24, 32]);
/// assert(r.isValid);
/// ```
abstract final class SukoonSpacingRhythm {
  /// The canonical Sukoon spacing scale.
  static const List<double> scale = <double>[
    SukoonSpacing.xxs,
    SukoonSpacing.xs,
    SukoonSpacing.sm,
    SukoonSpacing.md,
    SukoonSpacing.lg,
    SukoonSpacing.xl,
    SukoonSpacing.xxl,
  ];

  /// Validate [values] against a [base]-point rhythm.
  static SukoonSpacingReport validate(List<double> values, {double base = 4}) {
    final List<String> issues = <String>[];
    if (values.isEmpty) {
      issues.add('لا توجد قيم — no values to validate');
      return SukoonSpacingReport(
        values: values,
        base: base,
        issues: issues,
        score: 0,
      );
    }
    int checks = 0;
    int passed = 0;
    for (int i = 0; i < values.length; i++) {
      final double v = values[i];
      checks++;
      if (v <= 0) {
        issues.add('قيمة غير موجبة $v — non-positive value $v');
      } else if ((v / base) != (v / base).roundToDouble()) {
        issues.add('$v ليست من مضاعفات $base — $v is off the ${base}pt rhythm');
      } else {
        passed++;
      }
      if (i > 0) {
        checks++;
        if (v <= values[i - 1]) {
          issues.add('السلّم غير متصاعد عند $v — scale not increasing at $v');
        } else if (v - values[i - 1] < base) {
          issues.add(
            'خطوتان متقاربتان جدًا قبل $v — steps too close before $v',
          );
        } else {
          passed++;
        }
      }
    }
    return SukoonSpacingReport(
      values: List<double>.unmodifiable(values),
      base: base,
      issues: List<String>.unmodifiable(issues),
      score: checks == 0 ? 1 : passed / checks,
    );
  }

  /// Snap [value] to the nearest rhythm step.
  static double snap(double value, {double base = 4}) =>
      (value / base).round() * base;
}

// ---------------------------------------------------------------------------
// Optical alignment tokens
// ---------------------------------------------------------------------------

/// توكنز المحاذاة البصرية — optical-alignment nudges. Geometry lies:
/// icons, avatars and Arabic text need small visual corrections to
/// *look* aligned. Values in logical pixels; positive = down/end.
abstract final class SukoonOptical {
  /// Nudge an icon down to sit on the text baseline.
  static const double iconBaselineNudge = 1;

  /// Gap between a leading icon and its label.
  static const double iconTextGap = 10;

  /// Gap between avatar and name (avatars read heavier than icons).
  static const double avatarTextGap = 12;

  /// Extra start padding so chip icons don't crowd the pill edge.
  static const double chipIconInset = 2;

  /// Button icon nudge toward the label (optical centering).
  static const double buttonIconNudge = -1;

  /// Arabic text sits higher than Latin: nudge mixed rows down.
  static const double arabicMixedRowNudge = 1.5;

  /// Play/triangle glyphs: shift toward the point to look centered.
  static const double playGlyphNudge = 2;

  /// Badge overlap on an icon corner.
  static const double badgeOverlap = 4;
}

/// أيقونة بمحاذاة بصرية — an icon with optical nudging applied.
class SukoonOpticalIcon extends StatelessWidget {
  const SukoonOpticalIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.nudge = const Offset(0, SukoonOptical.iconBaselineNudge),
  });

  /// Icon to show.
  final IconData icon;

  /// Icon size.
  final double size;

  /// Icon color.
  final Color? color;

  /// Optical offset applied on top of geometric centering.
  final Offset nudge;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: nudge,
      child: Icon(icon, size: size, color: color),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared studio chrome
// ---------------------------------------------------------------------------

class _StudioCard extends StatelessWidget {
  const _StudioCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petal.resolve(Directionality.of(context)),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.slider,
  });

  final String label;
  final String value;
  final Widget slider;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
            Text(
              value,
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        slider,
      ],
    );
  }
}

class _CodeRow extends StatefulWidget {
  const _CodeRow({required this.code});

  final String code;

  @override
  State<_CodeRow> createState() => _CodeRowState();
}

class _CodeRowState extends State<_CodeRow> {
  bool _copied = false;

  @override
  void didUpdateWidget(_CodeRow old) {
    super.didUpdateWidget(old);
    if (old.code != widget.code) _copied = false;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(SukoonRadius.md),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: SelectableText(
              widget.code,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontFamily: 'SukoonJetBrainsMono',
                fontSize: 11,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              _copied ? Icons.check_rounded : Icons.content_copy_rounded,
              size: 18,
            ),
            tooltip: 'Copy',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: widget.code));
              if (mounted) setState(() => _copied = true);
            },
          ),
        ],
      ),
    );
  }
}

/// لوحة الاستوديو v2 الكاملة — all Studio Pro v2 tools in one column.
///
/// ```dart
/// SingleChildScrollView(child: SukoonStudioV2())
/// ```
class SukoonStudioV2 extends StatelessWidget {
  const SukoonStudioV2({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SukoonHarmonyStudio(),
        SizedBox(height: SukoonSpacing.lg),
        SukoonGradientStudio(),
        SizedBox(height: SukoonSpacing.lg),
        SukoonShadowStudio(),
        SizedBox(height: SukoonSpacing.lg),
        SukoonShapeStudio(),
      ],
    );
  }
}
