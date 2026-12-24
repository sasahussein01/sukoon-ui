// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../ink_well.dart';
import '../../material.dart';
import '../../text_theme.dart';
import '../../theme.dart';
import '../sukoon_tokens.dart';

/// The four Sukoon surface materials. One coordinated family: every
/// material shares the petal corner, the specular rim and the tinted
/// shadow, so mixing them on one screen still reads as one design.
enum SukoonMaterial {
  /// Calm matte stone — the default content surface.
  matte('Matte', 'مطفي'),

  /// Translucent frosted glass with a real backdrop blur.
  frosted('Frosted', 'مصنفر'),

  /// Luminous pearl — warm iridescent sheen over a light stone.
  pearl('Pearl', 'لؤلؤي'),

  /// Saturated glossy jewel — for hero cards and primary moments.
  glossy('Glossy', 'لامع');

  const SukoonMaterial(this.label, this.arabicLabel);

  /// English display name.
  final String label;

  /// Arabic display name.
  final String arabicLabel;
}

/// Signature Sukoon gradients. Each factory derives its stops from the
/// active [ColorScheme] (blended with a fixed harmonious hue), so the
/// same gradient stays coordinated across all nine presets and both
/// brightnesses. Directions are [AlignmentDirectional], so gradients
/// mirror correctly in RTL.
abstract final class SukoonGradients {
  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  /// Soft three-stop mesh of primary → secondary → tertiary containers.
  /// The calm all-purpose hero / header wash.
  static LinearGradient mesh(ColorScheme scheme) {
    final bool dark = scheme.brightness == Brightness.dark;
    return LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: <Color>[
        _mix(scheme.primaryContainer, scheme.surface, dark ? 0.25 : 0.35),
        _mix(scheme.secondaryContainer, scheme.surface, dark ? 0.3 : 0.45),
        _mix(scheme.tertiaryContainer, scheme.surface, dark ? 0.2 : 0.3),
      ],
      stops: const <double>[0, 0.55, 1],
    );
  }

  /// Pale dawn: warm ivory rising into a blush of the tertiary seed.
  static LinearGradient dawn(ColorScheme scheme) {
    final bool dark = scheme.brightness == Brightness.dark;
    return LinearGradient(
      begin: AlignmentDirectional.bottomStart,
      end: AlignmentDirectional.topEnd,
      colors: <Color>[
        _mix(scheme.tertiaryContainer, scheme.surface, dark ? 0.35 : 0.25),
        _mix(const Color(0xFFF2C9A4), scheme.surface, dark ? 0.72 : 0.45),
        scheme.surfaceBright,
      ],
      stops: const <double>[0, 0.55, 1],
    );
  }

  /// Deep water: saturated primary sinking into a dark teal-navy.
  /// Pair with `onPrimary` / white foregrounds.
  static LinearGradient oceanDepth(ColorScheme scheme) {
    final Color deep = _mix(scheme.primary, const Color(0xFF06222E), 0.55);
    return LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: <Color>[
        _mix(scheme.primary, const Color(0xFF2E8FA3), 0.35),
        scheme.primary,
        deep,
      ],
      stops: const <double>[0, 0.5, 1],
    );
  }

  /// Golden hour: amber seed melting into coral warmth.
  static LinearGradient goldHour(ColorScheme scheme) {
    final bool dark = scheme.brightness == Brightness.dark;
    return LinearGradient(
      begin: AlignmentDirectional.topEnd,
      end: AlignmentDirectional.bottomStart,
      colors: <Color>[
        _mix(scheme.tertiary, const Color(0xFFF0C46A), dark ? 0.25 : 0.4),
        _mix(scheme.tertiary, const Color(0xFFE08A4C), 0.45),
        _mix(scheme.tertiary, const Color(0xFFB34A32), 0.5),
      ],
      stops: const <double>[0, 0.55, 1],
    );
  }

  /// Aurora: iridescent teal flowing into violet, tuned by the scheme.
  static LinearGradient aurora(ColorScheme scheme) {
    final bool dark = scheme.brightness == Brightness.dark;
    return LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: <Color>[
        _mix(const Color(0xFF0E7C86), scheme.primary, dark ? 0.2 : 0.35),
        _mix(const Color(0xFF2FA8A0), scheme.secondary, 0.3),
        _mix(const Color(0xFF7C5CD6), scheme.tertiary, 0.18),
      ],
      stops: const <double>[0, 0.52, 1],
    );
  }

  /// Midnight: deep navy night with a molten-gold horizon line.
  static LinearGradient midnight(ColorScheme scheme) {
    return LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: <Color>[
        _mix(const Color(0xFF1B3A6B), scheme.primary, 0.22),
        const Color(0xFF10264A),
        _mix(const Color(0xFF0A1830), const Color(0xFFD9A441), 0.16),
      ],
      stops: const <double>[0, 0.62, 1],
    );
  }

  /// The gradient that best matches a [SukoonMaterial] surface.
  static LinearGradient forMaterial(
    SukoonMaterial material,
    ColorScheme scheme,
  ) {
    return switch (material) {
      SukoonMaterial.matte => mesh(scheme),
      SukoonMaterial.frosted => dawn(scheme),
      SukoonMaterial.pearl => dawn(scheme),
      SukoonMaterial.glossy => oceanDepth(scheme),
    };
  }
}

/// Tinted, layered shadows — Sukoon surfaces cast light in their own
/// hue instead of flat grey, which is what makes cards feel luminous.
abstract final class SukoonShadows {
  /// A two-layer shadow tinted by [color]. [elevation] is a multiplier:
  /// 0.5 for resting chips, 1 for cards, 2 for floating chrome.
  static List<BoxShadow> tinted(Color color, {double elevation = 1}) {
    final double e = elevation.clamp(0, 4);
    return <BoxShadow>[
      BoxShadow(
        color: color.withValues(alpha: 0.10 + 0.03 * e),
        blurRadius: 10 + 14 * e,
        offset: Offset(0, 4 + 6 * e),
        spreadRadius: -4,
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.06 + 0.02 * e),
        blurRadius: 4 + 4 * e,
        offset: Offset(0, 1 + 2 * e),
        spreadRadius: -2,
      ),
    ];
  }

  /// The default resting card shadow for [scheme].
  static List<BoxShadow> soft(ColorScheme scheme) =>
      tinted(scheme.shadow, elevation: 0.8);

  /// The lifted shadow for floating / pressed-up surfaces.
  static List<BoxShadow> lifted(ColorScheme scheme) =>
      tinted(scheme.primary, elevation: 1.8);
}

/// Paints the Sukoon specular rim: a hairline gradient stroke that is
/// bright where light catches the top edge and fades around the sides,
/// with a faint warm bounce along the bottom. This single detail is
/// what separates pearl/glossy/frosted from flat fills.
class SukoonSpecularBorder extends CustomPainter {
  const SukoonSpecularBorder({
    required this.radius,
    required this.highlight,
    this.strength = 0.55,
    this.strokeWidth = 1,
    this.textDirection = TextDirection.ltr,
  });

  /// Corner radius; the seed corner (bottom-start) is derived from it,
  /// matching [SukoonMaterialCard]'s petal shape.
  final double radius;

  /// The rim highlight color (usually white or `surfaceBright`).
  final Color highlight;

  /// 0–1 opacity scale for the rim.
  final double strength;

  /// Rim thickness in logical pixels.
  final double strokeWidth;

  /// Direction used to place the seed corner.
  final TextDirection textDirection;

  /// The petal [BorderRadius] for [radius] in [direction].
  static BorderRadius petalRadius(double radius, TextDirection direction) {
    return BorderRadiusDirectional.only(
      topStart: Radius.circular(radius),
      topEnd: Radius.circular(radius),
      bottomEnd: Radius.circular(radius),
      bottomStart: Radius.circular(radius * 0.36),
    ).resolve(direction);
  }

  /// A ready-made [BoxDecoration] carrying the specular-friendly fill
  /// for [material]: gradient, tinted shadow and hairline outline.
  /// Pair with a [SukoonSpecularBorder] foreground painter for the rim.
  static BoxDecoration decoration({
    required ColorScheme scheme,
    required SukoonMaterial material,
    required double radius,
    required TextDirection textDirection,
    Color? tint,
    double elevation = 1,
  }) {
    final bool dark = scheme.brightness == Brightness.dark;
    final BorderRadius borderRadius = petalRadius(radius, textDirection);
    switch (material) {
      case SukoonMaterial.matte:
        return BoxDecoration(
          color: tint ?? scheme.surfaceContainerLow,
          borderRadius: borderRadius,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: dark ? 0.7 : 1),
          ),
          boxShadow: SukoonShadows.tinted(scheme.shadow, elevation: elevation),
        );
      case SukoonMaterial.frosted:
        return BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              (tint ?? scheme.surfaceBright).withValues(
                alpha: dark ? 0.34 : 0.58,
              ),
              (tint ?? scheme.surface).withValues(alpha: dark ? 0.22 : 0.42),
            ],
          ),
          borderRadius: borderRadius,
          border: Border.all(
            color: Colors.white.withValues(alpha: dark ? 0.16 : 0.55),
          ),
          boxShadow: SukoonShadows.tinted(
            scheme.primary,
            elevation: elevation * 0.8,
          ),
        );
      case SukoonMaterial.pearl:
        return BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              Color.lerp(
                scheme.surfaceBright,
                scheme.tertiaryContainer,
                dark ? 0.35 : 0.45,
              )!,
              Color.lerp(
                scheme.surfaceBright,
                scheme.primaryContainer,
                dark ? 0.3 : 0.38,
              )!,
              Color.lerp(
                scheme.surface,
                tint ?? scheme.secondaryContainer,
                dark ? 0.35 : 0.45,
              )!,
            ],
            stops: const <double>[0, 0.52, 1],
          ),
          borderRadius: borderRadius,
          border: Border.all(
            color: Colors.white.withValues(alpha: dark ? 0.14 : 0.65),
          ),
          boxShadow: SukoonShadows.tinted(
            scheme.tertiary,
            elevation: elevation,
          ),
        );
      case SukoonMaterial.glossy:
        final Color base = tint ?? scheme.primary;
        return BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              Color.lerp(base, Colors.white, dark ? 0.10 : 0.16)!,
              base,
              Color.lerp(base, scheme.secondary, 0.35)!,
            ],
            stops: const <double>[0, 0.48, 1],
          ),
          borderRadius: borderRadius,
          border: Border.all(
            color: Colors.white.withValues(alpha: dark ? 0.18 : 0.28),
          ),
          boxShadow: SukoonShadows.tinted(base, elevation: elevation * 1.2),
        );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || strength <= 0) {
      return;
    }
    final Rect rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final RRect rrect = petalRadius(radius, textDirection).toRRect(rect);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          highlight.withValues(alpha: strength),
          highlight.withValues(alpha: strength * 0.18),
          highlight.withValues(alpha: strength * 0.05),
          highlight.withValues(alpha: strength * 0.30),
        ],
        stops: const <double>[0, 0.35, 0.75, 1],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(SukoonSpecularBorder oldDelegate) {
    return radius != oldDelegate.radius ||
        highlight != oldDelegate.highlight ||
        strength != oldDelegate.strength ||
        strokeWidth != oldDelegate.strokeWidth ||
        textDirection != oldDelegate.textDirection;
  }
}

/// A premium Sukoon surface in one of the four [SukoonMaterial]s.
///
/// ```dart
/// SukoonMaterialCard(
///   material: SukoonMaterial.pearl,
///   onTap: () {},
///   child: Text('مرحباً'),
/// )
/// ```
///
/// Frosted applies a real backdrop blur, glossy switches the default
/// text/icon color to `onPrimary`, and every material carries the
/// specular rim + tinted shadow. Pressing scales the card a touch —
/// unless the platform asks for reduced motion.
class SukoonMaterialCard extends StatefulWidget {
  const SukoonMaterialCard({
    super.key,
    required this.child,
    this.material = SukoonMaterial.matte,
    this.padding = const EdgeInsetsDirectional.all(SukoonSpacing.lg),
    this.onTap,
    this.radius = SukoonRadius.lg,
    this.margin,
    this.tint,
    this.elevation = 1,
    this.semanticLabel,
  });

  final Widget child;

  /// Which Sukoon material to render.
  final SukoonMaterial material;

  /// Inner padding (directional, RTL-safe).
  final EdgeInsetsGeometry padding;

  /// When non-null the card is tappable with ink + a gentle press scale.
  final VoidCallback? onTap;

  /// Petal corner radius (the seed corner is derived from it).
  final double radius;

  /// Outer margin (directional, RTL-safe).
  final EdgeInsetsGeometry? margin;

  /// Optional base-color override for the material fill.
  final Color? tint;

  /// Shadow elevation multiplier; see [SukoonShadows.tinted].
  final double elevation;

  /// Accessibility label, applied when the card is tappable.
  final String? semanticLabel;

  @override
  State<SukoonMaterialCard> createState() => _SukoonMaterialCardState();
}

class _SukoonMaterialCardState extends State<SukoonMaterialCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final TextDirection direction = Directionality.of(context);
    final BorderRadius borderRadius = SukoonSpecularBorder.petalRadius(
      widget.radius,
      direction,
    );

    Widget content = Padding(padding: widget.padding, child: widget.child);
    if (widget.material == SukoonMaterial.glossy) {
      content = DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onPrimary),
        child: IconTheme.merge(
          data: IconThemeData(color: scheme.onPrimary),
          child: content,
        ),
      );
    }
    // Diagonal sheen for pearl & glossy: light pooling at the top-start.
    if (widget.material == SukoonMaterial.pearl ||
        widget.material == SukoonMaterial.glossy) {
      content = Stack(
        children: <Widget>[
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: const AlignmentDirectional(0.4, 0.9),
                    colors: <Color>[
                      Colors.white.withValues(
                        alpha: widget.material == SukoonMaterial.glossy
                            ? 0.22
                            : (dark ? 0.10 : 0.38),
                      ),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          content,
        ],
      );
    }
    if (widget.onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (bool value) {
            if (mounted && _pressed != value) {
              setState(() => _pressed = value);
            }
          },
          borderRadius: borderRadius,
          splashColor: scheme.primary.withValues(alpha: 0.08),
          highlightColor: scheme.primary.withValues(alpha: 0.04),
          child: content,
        ),
      );
    }

    Widget card = DecoratedBox(
      decoration: SukoonSpecularBorder.decoration(
        scheme: scheme,
        material: widget.material,
        radius: widget.radius,
        textDirection: direction,
        tint: widget.tint,
        elevation: widget.elevation,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: widget.material == SukoonMaterial.frosted
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: content,
              )
            : content,
      ),
    );
    card = CustomPaint(
      foregroundPainter: SukoonSpecularBorder(
        radius: widget.radius,
        highlight: Colors.white,
        strength: switch (widget.material) {
          SukoonMaterial.matte => dark ? 0.10 : 0.35,
          SukoonMaterial.frosted => dark ? 0.28 : 0.65,
          SukoonMaterial.pearl => dark ? 0.30 : 0.75,
          SukoonMaterial.glossy => 0.55,
        },
        textDirection: direction,
      ),
      child: card,
    );
    if (widget.onTap != null) {
      final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
      card = AnimatedScale(
        scale: _pressed && !reduceMotion ? 0.985 : 1,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: card,
      );
      if (widget.semanticLabel != null) {
        card = Semantics(
          button: true,
          label: widget.semanticLabel,
          child: card,
        );
      }
    }
    if (widget.margin != null) {
      card = Padding(padding: widget.margin!, child: card);
    }
    return card;
  }
}

/// How a [SukoonIconContainer] fills its petal tile.
enum SukoonIconContainerVariant {
  /// Iridescent primary → tertiary gradient, specular rim, tinted shadow.
  gradient,

  /// Flat saturated primary.
  solid,

  /// Quiet primary-container wash.
  soft,
}

/// The signature Sukoon icon tile: a petal-shaped container that gives
/// any icon (SukoonIcon, Material icon, glyph) a coordinated home and
/// sets its color automatically.
class SukoonIconContainer extends StatelessWidget {
  const SukoonIconContainer({
    super.key,
    required this.child,
    this.variant = SukoonIconContainerVariant.gradient,
    this.size = 48,
    this.radius,
    this.color,
  });

  /// The icon (or any small widget) to center in the tile.
  final Widget child;

  /// Fill style; see [SukoonIconContainerVariant].
  final SukoonIconContainerVariant variant;

  /// Tile edge length.
  final double size;

  /// Corner radius; defaults to a petal proportional to [size].
  final double? radius;

  /// Optional seed color override (defaults to the scheme primary).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextDirection direction = Directionality.of(context);
    final double r = radius ?? size * 0.34;
    final Color base = color ?? scheme.primary;
    final (BoxDecoration decoration, Color foreground) = switch (variant) {
      SukoonIconContainerVariant.gradient => (
        BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[
              Color.lerp(base, Colors.white, 0.14)!,
              base,
              Color.lerp(base, scheme.tertiary, 0.45)!,
            ],
            stops: const <double>[0, 0.52, 1],
          ),
          borderRadius: SukoonSpecularBorder.petalRadius(r, direction),
          boxShadow: SukoonShadows.tinted(base, elevation: 0.9),
        ),
        scheme.onPrimary,
      ),
      SukoonIconContainerVariant.solid => (
        BoxDecoration(
          color: base,
          borderRadius: SukoonSpecularBorder.petalRadius(r, direction),
          boxShadow: SukoonShadows.tinted(base, elevation: 0.7),
        ),
        scheme.onPrimary,
      ),
      SukoonIconContainerVariant.soft => (
        BoxDecoration(
          color: color == null
              ? scheme.primaryContainer
              : base.withValues(alpha: 0.14),
          borderRadius: SukoonSpecularBorder.petalRadius(r, direction),
        ),
        color == null ? scheme.onPrimaryContainer : base,
      ),
    };
    return CustomPaint(
      foregroundPainter: SukoonSpecularBorder(
        radius: r,
        highlight: Colors.white,
        strength: variant == SukoonIconContainerVariant.soft ? 0.25 : 0.55,
        textDirection: direction,
      ),
      child: Container(
        width: size,
        height: size,
        decoration: decoration,
        alignment: Alignment.center,
        child: IconTheme.merge(
          data: IconThemeData(color: foreground, size: size * 0.5),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: foreground),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Sukoon typography tuning: tight display tracking, calm body rhythm
/// and tabular figures wherever numbers must align (timers, prices,
/// balances). Tracking helpers are meant for Latin display text;
/// Arabic script should keep its natural joining (no letter-spacing).
abstract final class SukoonTypeScale {
  /// Letter-spacing for large display headlines.
  static const double displayTracking = -1.1;

  /// Letter-spacing for headlines.
  static const double headlineTracking = -0.6;

  /// Letter-spacing for titles.
  static const double titleTracking = -0.25;

  /// Letter-spacing for small caps-style labels.
  static const double labelTracking = 0.6;

  /// Display style: tight tracking, tight leading, confident weight.
  static TextStyle display(TextStyle base) => base.copyWith(
    letterSpacing: displayTracking,
    height: 1.05,
    fontWeight: FontWeight.w700,
  );

  /// Headline style.
  static TextStyle headline(TextStyle base) => base.copyWith(
    letterSpacing: headlineTracking,
    height: 1.12,
    fontWeight: FontWeight.w700,
  );

  /// Title style.
  static TextStyle title(TextStyle base) => base.copyWith(
    letterSpacing: titleTracking,
    height: 1.2,
    fontWeight: FontWeight.w600,
  );

  /// Small label style with open tracking.
  static TextStyle label(TextStyle base) => base.copyWith(
    letterSpacing: labelTracking,
    height: 1.25,
    fontWeight: FontWeight.w600,
  );

  /// Numeric style with tabular (monospaced-width) figures.
  static TextStyle numeric(TextStyle base) => base.tabular;

  /// Applies the Sukoon scale to a whole [TextTheme].
  static TextTheme apply(TextTheme theme) {
    TextStyle? map(TextStyle? style, TextStyle Function(TextStyle) f) =>
        style == null ? null : f(style);
    return theme.copyWith(
      displayLarge: map(theme.displayLarge, display),
      displayMedium: map(theme.displayMedium, display),
      displaySmall: map(theme.displaySmall, display),
      headlineLarge: map(theme.headlineLarge, headline),
      headlineMedium: map(theme.headlineMedium, headline),
      headlineSmall: map(theme.headlineSmall, headline),
      titleLarge: map(theme.titleLarge, title),
      titleMedium: map(theme.titleMedium, title),
      titleSmall: map(theme.titleSmall, title),
      labelLarge: map(theme.labelLarge, label),
      labelMedium: map(theme.labelMedium, label),
      labelSmall: map(theme.labelSmall, label),
    );
  }
}

/// Sukoon text-style conveniences.
extension SukoonTextStyleX on TextStyle {
  /// Tabular figures: every digit the same width, so timers, prices and
  /// counters never jitter as they change.
  TextStyle get tabular => copyWith(
    fontFeatures: <FontFeature>[
      ...?fontFeatures,
      const FontFeature.tabularFigures(),
    ],
  );

  /// Tight display tracking (see [SukoonTypeScale.display]).
  TextStyle get displayTracked => SukoonTypeScale.display(this);
}
