// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass Island (v14) — tokens, presets, accessibility, blur budget.
///
/// The v14 identity is calm frosted matte glass over a soft sage / olive /
/// ivory / gold backdrop, with a black island and one subtle petal + gold
/// seed signature. There is deliberately **no glow, aurora or neon** in any
/// default here: depth comes from blur, a hairline specular edge and a
/// quiet shadow, iPhone-style.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

/// Calm Glass Island palette. Matte and desaturated on purpose.
abstract final class SukoonGlassColors {
  /// Ink on light glass.
  static const Color ink = Color(0xFF1E241E);

  /// Ink on dark glass / island.
  static const Color inkDark = Color(0xFFF2F0E6);

  /// Primary sage.
  static const Color sage = Color(0xFF3E5C48);

  /// Soft sage for dark surfaces.
  static const Color sageSoft = Color(0xFF9DBE9F);

  /// Olive.
  static const Color olive = Color(0xFF6B7248);

  /// Muted gold — the seed colour. Never neon, never glowing.
  static const Color gold = Color(0xFFB9975B);

  /// Pale gold for dark surfaces.
  static const Color goldSoft = Color(0xFFD8BE8A);

  /// Ivory backdrop tone.
  static const Color ivory = Color(0xFFF4F1E6);

  /// Black island fill.
  static const Color island = Color(0xFF0B0C0B);

  /// Camera lens dot inside the compact island.
  static const Color islandLens = Color(0xFF23282A);
}

/// Ink colour for glass of the given brightness.
Color sukoonGlassInk(bool dark) =>
    dark ? SukoonGlassColors.inkDark : SukoonGlassColors.ink;

/// Muted ink colour for glass of the given brightness.
Color sukoonGlassMutedInk(bool dark) =>
    sukoonGlassInk(dark).withValues(alpha: 0.62);

/// The petal radius: three generous corners, one small seed corner at
/// bottom-start (bottom-right in RTL, bottom-left in LTR).
BorderRadius sukoonGlassPetalRadius(double radius, TextDirection direction) {
  final double seed = radius * 0.38;
  return direction == TextDirection.rtl
      ? BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
          bottomLeft: Radius.circular(radius),
          bottomRight: Radius.circular(seed),
        )
      : BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
          bottomRight: Radius.circular(radius),
          bottomLeft: Radius.circular(seed),
        );
}

/// The gold seed dot — Sukoon's one signature mark on glass. Subtle by
/// design: a small petal-cornered square, never a glowing orb.
class SukoonGlassSeed extends StatelessWidget {
  const SukoonGlassSeed({
    super.key,
    this.size = 7,
    this.color = SukoonGlassColors.gold,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(99),
          topRight: const Radius.circular(99),
          bottomLeft: Radius.circular(rtl ? 99 : 2),
          bottomRight: Radius.circular(rtl ? 2 : 99),
        ),
      ),
    );
  }
}

/// Immutable frosted-glass tokens.
///
/// [blur] is the backdrop blur sigma, [tintOpacity] the frost fill alpha,
/// [edgeOpacity] the hairline specular edge alpha, [depth] (0–1) the quiet
/// shadow strength and [radius] the corner radius. [tintColor] is the frost
/// colour and [dark] says whether ink on this glass should be light.
@immutable
class SukoonGlassTokens {
  const SukoonGlassTokens({
    this.blur = 22,
    this.tintOpacity = 0.46,
    this.edgeOpacity = 0.55,
    this.depth = 0.5,
    this.radius = 26,
    this.tintColor = const Color(0xFFFFFFFF),
    this.dark = false,
  });

  final double blur;
  final double tintOpacity;
  final double edgeOpacity;

  /// Quiet shadow strength, 0 (flat) to 1 (deepest calm shadow).
  final double depth;
  final double radius;
  final Color tintColor;
  final bool dark;

  /// Light ivory frost (concept D home/controls).
  static const SukoonGlassTokens ivory = SukoonGlassTokens(
    blur: 22,
    tintOpacity: 0.46,
    edgeOpacity: 0.6,
    depth: 0.45,
    radius: 26,
    tintColor: Color(0xFFFFFFFF),
  );

  /// Dark onyx-olive frost (concept D wallet).
  static const SukoonGlassTokens onyxOlive = SukoonGlassTokens(
    blur: 24,
    tintOpacity: 0.1,
    edgeOpacity: 0.16,
    depth: 0.6,
    radius: 28,
    tintColor: Color(0xFFFFFFFF),
    dark: true,
  );

  /// Sage-tinted frost, light or dark depending on [dark] via copyWith.
  static const SukoonGlassTokens sage = SukoonGlassTokens(
    blur: 20,
    tintOpacity: 0.38,
    edgeOpacity: 0.5,
    depth: 0.45,
    radius: 26,
    tintColor: Color(0xFFDCE8DA),
  );

  /// Deep midnight frost for lock-screen style surfaces.
  static const SukoonGlassTokens midnight = SukoonGlassTokens(
    blur: 26,
    tintOpacity: 0.12,
    edgeOpacity: 0.18,
    depth: 0.65,
    radius: 28,
    tintColor: Color(0xFFE8ECF2),
    dark: true,
  );

  SukoonGlassTokens copyWith({
    double? blur,
    double? tintOpacity,
    double? edgeOpacity,
    double? depth,
    double? radius,
    Color? tintColor,
    bool? dark,
  }) {
    return SukoonGlassTokens(
      blur: blur ?? this.blur,
      tintOpacity: tintOpacity ?? this.tintOpacity,
      edgeOpacity: edgeOpacity ?? this.edgeOpacity,
      depth: depth ?? this.depth,
      radius: radius ?? this.radius,
      tintColor: tintColor ?? this.tintColor,
      dark: dark ?? this.dark,
    );
  }

  /// Interpolates between two token sets (for animated theme changes).
  static SukoonGlassTokens lerp(
    SukoonGlassTokens a,
    SukoonGlassTokens b,
    double t,
  ) {
    return SukoonGlassTokens(
      blur: lerpDouble(a.blur, b.blur, t)!,
      tintOpacity: lerpDouble(a.tintOpacity, b.tintOpacity, t)!,
      edgeOpacity: lerpDouble(a.edgeOpacity, b.edgeOpacity, t)!,
      depth: lerpDouble(a.depth, b.depth, t)!,
      radius: lerpDouble(a.radius, b.radius, t)!,
      tintColor: Color.lerp(a.tintColor, b.tintColor, t)!,
      dark: t < 0.5 ? a.dark : b.dark,
    );
  }

  /// Dart source that recreates these tokens (used by the Glass Studio
  /// export).
  String toDartCode() {
    String n(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);
    final String hex = tintColor
        .toARGB32()
        .toRadixString(16)
        .padLeft(8, '0')
        .toUpperCase();
    return 'const SukoonGlassTokens(\n'
        '  blur: ${n(blur)},\n'
        '  tintOpacity: ${n(tintOpacity)},\n'
        '  edgeOpacity: ${n(edgeOpacity)},\n'
        '  depth: ${n(depth)},\n'
        '  radius: ${n(radius)},\n'
        '  tintColor: Color(0x$hex),\n'
        '  dark: $dark,\n'
        ')';
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonGlassTokens &&
      other.blur == blur &&
      other.tintOpacity == tintOpacity &&
      other.edgeOpacity == edgeOpacity &&
      other.depth == depth &&
      other.radius == radius &&
      other.tintColor == tintColor &&
      other.dark == dark;

  @override
  int get hashCode => Object.hash(
    blur,
    tintOpacity,
    edgeOpacity,
    depth,
    radius,
    tintColor,
    dark,
  );
}

/// The four calm Glass Island presets: a token set plus its procedural
/// backdrop colours.
enum SukoonGlassPreset {
  ivoryGlass,
  onyxOliveGlass,
  sageGlass,
  midnightGlass;

  /// Arabic label for pickers/galleries.
  String get labelAr => switch (this) {
    SukoonGlassPreset.ivoryGlass => 'زجاج عاجي',
    SukoonGlassPreset.onyxOliveGlass => 'زجاج زيتوني داكن',
    SukoonGlassPreset.sageGlass => 'زجاج مريمية',
    SukoonGlassPreset.midnightGlass => 'زجاج منتصف الليل',
  };

  /// English label.
  String get label => switch (this) {
    SukoonGlassPreset.ivoryGlass => 'Ivory Glass',
    SukoonGlassPreset.onyxOliveGlass => 'Onyx Olive Glass',
    SukoonGlassPreset.sageGlass => 'Sage Glass',
    SukoonGlassPreset.midnightGlass => 'Midnight Glass',
  };

  /// Whether this preset is inherently a dark backdrop.
  bool get isDark =>
      this == SukoonGlassPreset.onyxOliveGlass ||
      this == SukoonGlassPreset.midnightGlass;

  /// Tokens for this preset, adapted to [dark] brightness.
  SukoonGlassTokens tokens(bool dark) {
    final SukoonGlassTokens base = switch (this) {
      SukoonGlassPreset.ivoryGlass => SukoonGlassTokens.ivory,
      SukoonGlassPreset.onyxOliveGlass => SukoonGlassTokens.onyxOlive,
      SukoonGlassPreset.sageGlass => SukoonGlassTokens.sage,
      SukoonGlassPreset.midnightGlass => SukoonGlassTokens.midnight,
    };
    if (base.dark == dark) return base;
    // Cross-brightness adaptation: keep the hue, swap frost strength.
    return base.copyWith(
      dark: dark,
      tintOpacity: dark ? 0.1 : 0.46,
      edgeOpacity: dark ? 0.16 : 0.6,
    );
  }

  /// Procedural backdrop gradient colours (calm, matte — no glow pools).
  List<Color> get backdropColors => backdropColorsFor(isDark);

  /// Backdrop gradient colours for an explicit brightness.
  List<Color> backdropColorsFor(bool dark) {
    if (dark) {
      return switch (this) {
        SukoonGlassPreset.onyxOliveGlass => const <Color>[
          Color(0xFF23281B),
          Color(0xFF171A12),
          Color(0xFF101208),
        ],
        SukoonGlassPreset.midnightGlass => const <Color>[
          Color(0xFF1C2129),
          Color(0xFF14181F),
          Color(0xFF0E1116),
        ],
        _ => const <Color>[
          Color(0xFF2A332A),
          Color(0xFF1B201B),
          Color(0xFF121512),
        ],
      };
    }
    return switch (this) {
      SukoonGlassPreset.sageGlass => const <Color>[
        Color(0xFFE2EBDD),
        Color(0xFFF1F0E2),
        Color(0xFFDCE6D2),
      ],
      _ => const <Color>[
        Color(0xFFE9EFE2),
        Color(0xFFF4F1E6),
        Color(0xFFE3E8D8),
      ],
    };
  }
}

/// Accessibility adjustments for glass. Resolve tokens through this before
/// painting so reduced-transparency / high-contrast users get solid,
/// readable surfaces instead of frost.
@immutable
class SukoonGlassAccessibility {
  const SukoonGlassAccessibility({
    this.reduceTransparency = false,
    this.reduceBlur = false,
    this.highContrastOverBlur = false,
  });

  /// Solid fill, no backdrop blur at all.
  final bool reduceTransparency;

  /// Cap blur sigma to a gentle 8.
  final bool reduceBlur;

  /// Stronger frost + edge so text over blur stays readable.
  final bool highContrastOverBlur;

  /// Reads what the platform exposes: high contrast implies reduced
  /// transparency over blur; accessible navigation implies reduced blur.
  factory SukoonGlassAccessibility.fromContext(BuildContext context) {
    final MediaQueryData? mq = MediaQuery.maybeOf(context);
    if (mq == null) return const SukoonGlassAccessibility();
    return SukoonGlassAccessibility(
      reduceTransparency: mq.highContrast,
      reduceBlur: mq.accessibleNavigation,
      highContrastOverBlur: mq.highContrast,
    );
  }

  /// Applies these adjustments to [tokens].
  SukoonGlassTokens resolve(SukoonGlassTokens tokens) {
    SukoonGlassTokens out = tokens;
    if (reduceBlur) {
      out = out.copyWith(blur: math.min(out.blur, 8));
    }
    if (highContrastOverBlur) {
      out = out.copyWith(
        tintOpacity: math.max(out.tintOpacity, 0.72),
        edgeOpacity: math.max(out.edgeOpacity, 0.9),
      );
    }
    if (reduceTransparency) {
      out = out.copyWith(
        blur: 0,
        tintOpacity: math.max(out.tintOpacity, 0.94),
        edgeOpacity: math.max(out.edgeOpacity, 0.85),
      );
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonGlassAccessibility &&
      other.reduceTransparency == reduceTransparency &&
      other.reduceBlur == reduceBlur &&
      other.highContrastOverBlur == highContrastOverBlur;

  @override
  int get hashCode =>
      Object.hash(reduceTransparency, reduceBlur, highContrastOverBlur);
}

/// Provides [SukoonGlassAccessibility] to a subtree. Glass surfaces read it
/// (falling back to [SukoonGlassAccessibility.fromContext]).
class SukoonGlassAccessibilityScope extends InheritedWidget {
  const SukoonGlassAccessibilityScope({
    super.key,
    required this.accessibility,
    required super.child,
  });

  final SukoonGlassAccessibility accessibility;

  static SukoonGlassAccessibility of(BuildContext context) {
    final SukoonGlassAccessibilityScope? scope = context
        .dependOnInheritedWidgetOfExactType<SukoonGlassAccessibilityScope>();
    return scope?.accessibility ??
        SukoonGlassAccessibility.fromContext(context);
  }

  @override
  bool updateShouldNotify(SukoonGlassAccessibilityScope oldWidget) =>
      oldWidget.accessibility != accessibility;
}

/// A budget for simultaneous backdrop-blur areas. Backdrop blur is the one
/// expensive thing glass does; past [maxBlurAreas] live areas, new surfaces
/// fall back to solid frost instead of janking.
class SukoonBlurBudget {
  SukoonBlurBudget({this.maxBlurAreas = 8});

  /// Process-wide budget glass surfaces register with by default.
  static final SukoonBlurBudget shared = SukoonBlurBudget();

  final int maxBlurAreas;
  final Set<Object> _active = <Object>{};

  /// Live registered blur areas.
  int get activeCount => _active.length;

  /// Whether one more blur area fits in the budget.
  bool get canBlur => _active.length < maxBlurAreas;

  /// Registers a blur area under [id] (a fresh token if omitted).
  /// Returns true when blur is allowed for it.
  bool register([Object? id]) {
    final Object key = id ?? Object();
    if (_active.contains(key)) return true;
    if (!canBlur) return false;
    _active.add(key);
    return true;
  }

  /// Releases a previously registered blur area.
  void unregister([Object? id]) {
    if (id != null) _active.remove(id);
  }

  /// Clears all registrations (tests / app restart).
  void reset() => _active.clear();
}

/// Whether blur is allowed in this subtree, set by [SukoonBlurGuard].
/// Surfaces inside a guard share the guard's single budget slot.
class SukoonBlurScope extends InheritedWidget {
  const SukoonBlurScope({
    super.key,
    required this.allowed,
    required super.child,
  });

  final bool allowed;

  static SukoonBlurScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SukoonBlurScope>();

  @override
  bool updateShouldNotify(SukoonBlurScope oldWidget) =>
      oldWidget.allowed != allowed;
}

/// Reserves one blur-budget slot for its subtree. When the budget is full,
/// glass inside renders solid frost (or [fallback] when provided).
class SukoonBlurGuard extends StatefulWidget {
  const SukoonBlurGuard({
    super.key,
    required this.child,
    this.budget,
    this.fallback,
  });

  final Widget child;
  final SukoonBlurBudget? budget;

  /// Shown instead of [child] when no blur slot is available.
  final Widget? fallback;

  @override
  State<SukoonBlurGuard> createState() => _SukoonBlurGuardState();
}

class _SukoonBlurGuardState extends State<SukoonBlurGuard> {
  final Object _id = Object();
  bool _allowed = false;

  SukoonBlurBudget get _budget => widget.budget ?? SukoonBlurBudget.shared;

  @override
  void initState() {
    super.initState();
    _allowed = _budget.register(_id);
  }

  @override
  void dispose() {
    _budget.unregister(_id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_allowed && widget.fallback != null) return widget.fallback!;
    return SukoonBlurScope(allowed: _allowed, child: widget.child);
  }
}
