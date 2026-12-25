// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass Island v15 — refraction & contrast strengthening.
///
/// v14 frosted glass was calm but could read flat: light glass washed out
/// over bright backdrops and dark glass (the wallet) had a single tone.
/// v15 adds *edge refraction simulation* without any glow, neon or aurora:
///
///  * an inner hairline of light along the top edge (light catching the
///    bevel of real glass) and a darker hairline along the bottom edge,
///  * a backdrop saturation + contrast boost (a [ColorFilter] matrix
///    composed under the blur) so colour behind the glass stays alive
///    instead of turning grey,
///  * tint depth layers — a top sheen layer and a bottom shade layer over
///    the frost tint — so dark glass has layered tones, not one flat fill,
///  * a calm specular sweep across the surface while pressed,
///  * stronger light-glass contrast tokens (darker ink, a defined edge).
///
/// Everything resolves through the existing [SukoonGlassTokens] and
/// [SukoonGlassAccessibility] APIs: reduce-transparency kills the blur,
/// the saturation boost and the sweep, leaving a solid readable surface.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../theme.dart';
import 'sukoon_glass_tokens.dart';

/// Refraction parameters layered on top of [SukoonGlassTokens].
///
/// [saturation] and [contrast] are multipliers applied to the backdrop
/// (1 = unchanged; the calm v15 defaults are 1.18 / 1.06 — alive, never
/// neon). [edgeLight] / [edgeShade] are the alphas of the inner top
/// hairline and inner bottom hairline. [tintDepth] (0–1) drives the
/// sheen/shade depth layers. [specular] (0–1) is the press-sweep strength.
@immutable
class SukoonGlassRefractionTokens {
  const SukoonGlassRefractionTokens({
    this.saturation = 1.18,
    this.contrast = 1.06,
    this.edgeLight = 0.85,
    this.edgeShade = 0.28,
    this.tintDepth = 0.6,
    this.specular = 0.5,
  });

  final double saturation;
  final double contrast;
  final double edgeLight;
  final double edgeShade;
  final double tintDepth;
  final double specular;

  /// Light glass: defined edge, gentle saturation lift.
  static const SukoonGlassRefractionTokens light =
      SukoonGlassRefractionTokens();

  /// Dark glass: stronger depth layers so panels are not one flat tone,
  /// slightly more saturation so olive/sage behind the glass survives.
  static const SukoonGlassRefractionTokens dark = SukoonGlassRefractionTokens(
    saturation: 1.24,
    contrast: 1.08,
    edgeLight: 0.5,
    edgeShade: 0.45,
    tintDepth: 0.85,
    specular: 0.4,
  );

  /// No refraction at all (accessibility / flat fallback).
  static const SukoonGlassRefractionTokens none = SukoonGlassRefractionTokens(
    saturation: 1,
    contrast: 1,
    edgeLight: 0,
    edgeShade: 0,
    tintDepth: 0,
    specular: 0,
  );

  /// Applies accessibility adjustments: reduced transparency removes the
  /// backdrop boost and the sweep; high contrast keeps a defined edge.
  SukoonGlassRefractionTokens resolve(SukoonGlassAccessibility a11y) {
    SukoonGlassRefractionTokens out = this;
    if (a11y.reduceBlur) {
      out = out.copyWith(
        saturation: math.min(out.saturation, 1.08),
        specular: out.specular * 0.5,
      );
    }
    if (a11y.highContrastOverBlur) {
      out = out.copyWith(edgeLight: math.max(out.edgeLight, 0.9));
    }
    if (a11y.reduceTransparency) {
      out = out.copyWith(saturation: 1, contrast: 1, specular: 0);
    }
    return out;
  }

  SukoonGlassRefractionTokens copyWith({
    double? saturation,
    double? contrast,
    double? edgeLight,
    double? edgeShade,
    double? tintDepth,
    double? specular,
  }) {
    return SukoonGlassRefractionTokens(
      saturation: saturation ?? this.saturation,
      contrast: contrast ?? this.contrast,
      edgeLight: edgeLight ?? this.edgeLight,
      edgeShade: edgeShade ?? this.edgeShade,
      tintDepth: tintDepth ?? this.tintDepth,
      specular: specular ?? this.specular,
    );
  }

  static SukoonGlassRefractionTokens lerp(
    SukoonGlassRefractionTokens a,
    SukoonGlassRefractionTokens b,
    double t,
  ) {
    return SukoonGlassRefractionTokens(
      saturation: lerpDouble(a.saturation, b.saturation, t)!,
      contrast: lerpDouble(a.contrast, b.contrast, t)!,
      edgeLight: lerpDouble(a.edgeLight, b.edgeLight, t)!,
      edgeShade: lerpDouble(a.edgeShade, b.edgeShade, t)!,
      tintDepth: lerpDouble(a.tintDepth, b.tintDepth, t)!,
      specular: lerpDouble(a.specular, b.specular, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonGlassRefractionTokens &&
      other.saturation == saturation &&
      other.contrast == contrast &&
      other.edgeLight == edgeLight &&
      other.edgeShade == edgeShade &&
      other.tintDepth == tintDepth &&
      other.specular == specular;

  @override
  int get hashCode => Object.hash(
    saturation,
    contrast,
    edgeLight,
    edgeShade,
    tintDepth,
    specular,
  );
}

/// Stronger v15 contrast tokens. Light glass gets a darker ink and a
/// defined (ink-tinted, not just white) edge; dark glass gets layered
/// tones so stacked panels separate without borders or glow.
abstract final class SukoonGlassContrast {
  /// Darker ink for light glass (v14 ink was 0xFF1E241E).
  static const Color inkStrong = Color(0xFF131913);

  /// Muted-but-readable ink for light glass.
  static const Color inkMutedStrong = Color(0xFF46503F);

  /// Near-ivory ink for dark glass.
  static const Color inkStrongDark = Color(0xFFF7F4E8);

  /// Muted ink for dark glass.
  static const Color inkMutedStrongDark = Color(0xFFC9CDBB);

  /// Defined edge colour for light glass (sage-ink hairline).
  static const Color edgeDefinedLight = Color(0xFF3E5C48);

  /// Light glass tokens with stronger frost + edge than v14 ivory.
  static const SukoonGlassTokens tokensLight = SukoonGlassTokens(
    blur: 22,
    tintOpacity: 0.58,
    edgeOpacity: 0.85,
    depth: 0.5,
    radius: 26,
    tintColor: Color(0xFFFFFFFF),
  );

  /// Dark glass tokens with a stronger edge than v14 onyx-olive.
  static const SukoonGlassTokens tokensDark = SukoonGlassTokens(
    blur: 24,
    tintOpacity: 0.14,
    edgeOpacity: 0.28,
    depth: 0.65,
    radius: 28,
    tintColor: Color(0xFFFFFFFF),
    dark: true,
  );

  /// Layered dark tones, deepest first: page → panel → raised → overlay.
  /// Wallet-style screens stack these instead of one flat fill.
  static const List<Color> darkLayers = <Color>[
    Color(0xFF101208),
    Color(0xFF1B2014),
    Color(0xFF262D1C),
    Color(0xFF323B26),
  ];

  /// Layered light tones, deepest first: page → panel → raised → overlay.
  static const List<Color> lightLayers = <Color>[
    Color(0xFFE7EBDB),
    Color(0xFFF1EFE1),
    Color(0xFFF8F6EC),
    Color(0xFFFFFFFF),
  ];

  /// The layered tone at [level] (clamped) for the given brightness.
  static Color layer(bool dark, int level) {
    final List<Color> layers = dark ? darkLayers : lightLayers;
    return layers[level.clamp(0, layers.length - 1)];
  }
}

/// Strong ink for glass of the given brightness (v15 contrast).
Color sukoonGlassStrongInk(bool dark) =>
    dark ? SukoonGlassContrast.inkStrongDark : SukoonGlassContrast.inkStrong;

/// Strong muted ink for glass of the given brightness.
Color sukoonGlassStrongMutedInk(bool dark) => dark
    ? SukoonGlassContrast.inkMutedStrongDark
    : SukoonGlassContrast.inkMutedStrong;

/// A 4×5 colour matrix applying [saturation] then [contrast] (both
/// multipliers, 1 = identity). Pure and testable.
List<double> sukoonGlassSaturationContrastMatrix(
  double saturation,
  double contrast,
) {
  // Saturation around Rec.709 luminance.
  const double lr = 0.2126, lg = 0.7152, lb = 0.0722;
  final double s = saturation;
  final List<List<double>> sat = <List<double>>[
    <double>[lr + (1 - lr) * s, lg - lg * s, lb - lb * s],
    <double>[lr - lr * s, lg + (1 - lg) * s, lb - lb * s],
    <double>[lr - lr * s, lg - lg * s, lb + (1 - lb) * s],
  ];
  // Contrast scales around mid-grey: c' = (c - 0.5) * k + 0.5.
  final double offset = (1 - contrast) * 0.5 * 255;
  return <double>[
    for (int row = 0; row < 3; row++) ...<double>[
      sat[row][0] * contrast,
      sat[row][1] * contrast,
      sat[row][2] * contrast,
      0,
      offset,
    ],
    0,
    0,
    0,
    1,
    0,
  ];
}

/// The composed backdrop filter for refraction glass: blur first, then the
/// saturation/contrast matrix over the blurred backdrop.
ImageFilter sukoonGlassBackdropFilter(
  SukoonGlassTokens tokens,
  SukoonGlassRefractionTokens refraction,
) {
  final ImageFilter blur = ImageFilter.blur(
    sigmaX: tokens.blur,
    sigmaY: tokens.blur,
  );
  if (refraction.saturation == 1 && refraction.contrast == 1) return blur;
  return ImageFilter.compose(
    outer: ColorFilter.matrix(
      sukoonGlassSaturationContrastMatrix(
        refraction.saturation,
        refraction.contrast,
      ),
    ),
    inner: blur,
  );
}

/// A frosted glass surface with v15 edge refraction.
///
/// Drop-in stronger sibling of `SukoonGlassSurface`: same tokens, blur
/// budget and accessibility resolution, plus inner hairline light/shade,
/// backdrop saturation/contrast, tint depth layers and (when [onTap] is
/// set or [interactive] is true) a calm specular sweep on press.
///
/// [depthLevel] (0–3) picks a layered tone from [SukoonGlassContrast] for
/// the solid/depth base, so stacked dark panels separate tonally.
class SukoonGlassRefraction extends StatefulWidget {
  const SukoonGlassRefraction({
    super.key,
    required this.child,
    this.tokens,
    this.refraction,
    this.padding,
    this.radius,
    this.onTap,
    this.petal = false,
    this.seedDot = false,
    this.depthLevel = 1,
    this.interactive,
  });

  final Widget child;
  final SukoonGlassTokens? tokens;
  final SukoonGlassRefractionTokens? refraction;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final VoidCallback? onTap;
  final bool petal;
  final bool seedDot;

  /// Layered-tone level 0–3 (see [SukoonGlassContrast.layer]).
  final int depthLevel;

  /// Press specular sweep; defaults to true when [onTap] is provided.
  final bool? interactive;

  @override
  State<SukoonGlassRefraction> createState() => _SukoonGlassRefractionState();
}

class _SukoonGlassRefractionState extends State<SukoonGlassRefraction>
    with SingleTickerProviderStateMixin {
  final Object _budgetId = Object();
  bool _registered = false;
  bool _budgetAllowed = true;
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SukoonBlurScope? scope = SukoonBlurScope.maybeOf(context);
    if (scope != null) {
      if (_registered) {
        SukoonBlurBudget.shared.unregister(_budgetId);
        _registered = false;
      }
      _budgetAllowed = scope.allowed;
    } else if (!_registered) {
      _budgetAllowed = SukoonBlurBudget.shared.register(_budgetId);
      _registered = _budgetAllowed;
    }
  }

  @override
  void dispose() {
    if (_registered) SukoonBlurBudget.shared.unregister(_budgetId);
    _sweep.dispose();
    super.dispose();
  }

  void _press() {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!reduced) _sweep.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final bool themeDark = Theme.of(context).brightness == Brightness.dark;
    SukoonGlassTokens tokens =
        widget.tokens ??
        (themeDark
            ? SukoonGlassContrast.tokensDark
            : SukoonGlassContrast.tokensLight);
    if (widget.radius != null) tokens = tokens.copyWith(radius: widget.radius);
    final SukoonGlassAccessibility a11y = SukoonGlassAccessibilityScope.of(
      context,
    );
    tokens = a11y.resolve(tokens);
    final SukoonGlassRefractionTokens refraction =
        (widget.refraction ??
                (tokens.dark
                    ? SukoonGlassRefractionTokens.dark
                    : SukoonGlassRefractionTokens.light))
            .resolve(a11y);

    final TextDirection dir = Directionality.of(context);
    final BorderRadius br = widget.petal
        ? sukoonGlassPetalRadius(tokens.radius, dir)
        : BorderRadius.circular(tokens.radius);
    final bool solid = tokens.blur <= 0 || !_budgetAllowed;
    final double tintAlpha = solid
        ? math.max(tokens.tintOpacity, 0.88)
        : tokens.tintOpacity;
    final Color depthBase = SukoonGlassContrast.layer(
      tokens.dark,
      widget.depthLevel,
    );
    final double depth = refraction.tintDepth;

    Widget inner = Padding(
      padding: widget.padding ?? EdgeInsets.zero,
      child: widget.child,
    );
    if (widget.seedDot) {
      inner = Stack(
        children: <Widget>[
          inner,
          const PositionedDirectional(
            top: 12,
            end: 14,
            child: SukoonGlassSeed(size: 7),
          ),
        ],
      );
    }
    inner = DefaultTextStyle.merge(
      style: TextStyle(color: sukoonGlassStrongInk(tokens.dark)),
      child: inner,
    );

    // Tint depth layers: frost tint over the layered tone, then a top
    // sheen layer fading down and a bottom shade layer fading up. This is
    // what stops dark glass reading as one flat fill.
    final Widget layered = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        color: solid
            ? Color.alphaBlend(
                tokens.tintColor.withValues(alpha: tintAlpha * 0.5),
                depthBase,
              )
            : tokens.tintColor.withValues(alpha: tintAlpha),
        gradient: depth <= 0
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.white.withValues(
                    alpha: (tokens.dark ? 0.10 : 0.26) * depth,
                  ),
                  Colors.white.withValues(alpha: 0),
                  (tokens.dark ? Colors.black : SukoonGlassColors.sage)
                      .withValues(alpha: (tokens.dark ? 0.22 : 0.10) * depth),
                ],
                stops: const <double>[0, 0.45, 1],
              ),
        border: Border.all(
          // Light glass gets a defined sage-ink edge under the white
          // hairline; dark glass keeps a pale defined edge.
          color: tokens.dark
              ? Colors.white.withValues(alpha: tokens.edgeOpacity)
              : Color.alphaBlend(
                  Colors.white.withValues(alpha: tokens.edgeOpacity * 0.75),
                  SukoonGlassContrast.edgeDefinedLight.withValues(alpha: 0.35),
                ),
          width: 0.9,
        ),
      ),
      child: inner,
    );

    Widget surface = Stack(
      children: <Widget>[
        layered,
        // Inner refraction hairlines (top light, bottom shade).
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _RefractionEdgePainter(
                borderRadius: br,
                dark: tokens.dark,
                edgeLight: refraction.edgeLight,
                edgeShade: refraction.edgeShade,
              ),
            ),
          ),
        ),
        // Calm specular sweep on press — a soft diagonal band, low alpha.
        if (refraction.specular > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (BuildContext context, Widget? child) {
                  final double t = Curves.easeOutCubic.transform(_sweep.value);
                  if (t == 0 || t >= 1) return const SizedBox.shrink();
                  final double alpha =
                      math.sin(t * math.pi) * 0.14 * refraction.specular;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: br,
                      gradient: LinearGradient(
                        begin: Alignment(-1.6 + 3.2 * t, -0.6),
                        end: Alignment(-0.6 + 3.2 * t, 0.6),
                        colors: <Color>[
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: alpha),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );

    if (!solid) {
      surface = ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: sukoonGlassBackdropFilter(tokens, refraction),
          child: surface,
        ),
      );
    } else {
      surface = ClipRRect(borderRadius: br, child: surface);
    }

    surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: br,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF1E241E)
                .withValues(alpha: 0.10 * tokens.depth + 0.03),
            blurRadius: 18 * tokens.depth + 6,
            offset: Offset(0, 6 * tokens.depth + 2),
          ),
        ],
      ),
      child: RepaintBoundary(child: surface),
    );

    final bool interactive = widget.interactive ?? widget.onTap != null;
    if (interactive || widget.onTap != null) {
      surface = Semantics(
        button: widget.onTap != null,
        child: GestureDetector(
          onTap: widget.onTap,
          onTapDown: interactive ? (_) => _press() : null,
          behavior: HitTestBehavior.opaque,
          child: surface,
        ),
      );
    }
    return surface;
  }
}

/// Paints the refraction bevel: a bright hairline just inside the top
/// edge and a darker hairline just inside the bottom edge, following the
/// (possibly petal) corner radius. No blur, no glow — two 1px strokes.
class _RefractionEdgePainter extends CustomPainter {
  const _RefractionEdgePainter({
    required this.borderRadius,
    required this.dark,
    required this.edgeLight,
    required this.edgeShade,
  });

  final BorderRadius borderRadius;
  final bool dark;
  final double edgeLight;
  final double edgeShade;

  @override
  void paint(Canvas canvas, Size size) {
    if (edgeLight <= 0 && edgeShade <= 0) return;
    final Rect rect = Offset.zero & size;
    final RRect outer = borderRadius.resolve(TextDirection.ltr).toRRect(rect);
    final RRect inner = outer.deflate(1.2);
    canvas.save();
    canvas.clipRRect(outer);
    if (edgeLight > 0) {
      final Paint light = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = Colors.white.withValues(
          alpha: (dark ? 0.55 : 0.95) * edgeLight,
        );
      // Top half only: clip to the upper 55% so the light dies mid-edge.
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, 0, size.width, size.height * 0.55));
      canvas.drawRRect(inner, light);
      canvas.restore();
    }
    if (edgeShade > 0) {
      final Paint shade = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = (dark ? Colors.black : SukoonGlassColors.sage).withValues(
          alpha: (dark ? 0.8 : 0.55) * edgeShade,
        );
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(0, size.height * 0.45, size.width, size.height),
      );
      canvas.drawRRect(inner, shade);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RefractionEdgePainter old) =>
      old.borderRadius != borderRadius ||
      old.dark != dark ||
      old.edgeLight != edgeLight ||
      old.edgeShade != edgeShade;
}
