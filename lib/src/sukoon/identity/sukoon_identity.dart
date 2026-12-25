// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file. Sukoon UI is a modified fork of the Flutter
// Material UI library (material_ui 1.14.0); see UPSTREAM.md.

/// Sukoon Identity V2 — the anti-generic layer.
///
/// V1 shipped calm surfaces that could be mistaken for Material 3 or iOS:
/// symmetric rounded rectangles, flat fills, grey shadows, stock icons.
/// V2 makes three marks impossible to miss on every surface:
///
/// 1. **Petal asymmetry** — three generous 34dp corners and one small 8dp
///    "seed corner" at bottom-start. The seed corner mirrors in RTL, so the
///    shape always leans into the reading direction. Hero surfaces also get
///    a concave **seed-notch** bite cut out of the top edge.
/// 2. **Living Stone material** — deterministic procedural grain, a calm
///    sage → gold → olive edge (opt-in since v14; matte by default),
///    quiet tinted shadows instead of black, and a faint top sheen.
///    v14 demoted the v13 glow/aurora defaults: no neon, no glow overload.
/// 3. **The seed is functional** — the golden seed dot is never decoration:
///    it is the selection mark, the progress head, the FAB core, the nav
///    indicator and the point every press blooms from.
///
/// If a screen can be described as "white rounded cards on grey", it is not
/// Sukoon. See docs/IDENTITY_V2.md for the anti-generic checklist.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../theme.dart';

/// Identity palette. Deliberately narrower and more saturated than the
/// generic scheme roles: deep onyx-olive stone, jewel teal, luminous mint,
/// molten gold. These four hues, in this order, are the brand.
abstract final class SukoonIdentityColors {
  /// Near-black olive stone (dark background). Never pure black/grey.
  static const Color onyx = Color(0xFF0B110D);
  static const Color onyxStone = Color(0xFF16211A);
  static const Color onyxStoneHigh = Color(0xFF1E2E24);

  /// Warm ivory stone (light background). Never white/grey.
  static const Color ivory = Color(0xFFF3EDDD);
  static const Color ivoryStone = Color(0xFFFBF6E9);
  static const Color ivoryStoneLow = Color(0xFFEDE4CC);

  static const Color teal = Color(0xFF3E5C48); // v14: calm sage
  static const Color tealDeep = Color(0xFF2C4234);
  static const Color mint = Color(0xFF9DBE9F); // v14: matte, not neon
  static const Color gold = Color(0xFFB9975B); // v14: muted gold
  static const Color goldDeep = Color(0xFF8F7340);
  static const Color inkOnOnyx = Color(0xFFF2EFE3);
  static const Color inkOnIvory = Color(0xFF14201A);
  static const Color mutedOnOnyx = Color(0xFF9DB4A6);
  static const Color mutedOnIvory = Color(0xFF5E6E62);

  /// Calm edge gradient: sage → muted gold → olive. (Named `aurora` for
  /// API compatibility; v14 removed the neon aurora look.) Opt-in only —
  /// surfaces are matte by default.
  static const List<Color> aurora = <Color>[
    Color(0xFF3E5C48),
    Color(0xFFB9975B),
    Color(0xFF6B7248),
  ];

  static LinearGradient auroraGradient({
    Alignment begin = Alignment.topRight,
  }) => LinearGradient(
    begin: begin,
    end: Alignment(-begin.x, -begin.y),
    colors: aurora,
    stops: const <double>[0, 0.55, 1],
  );
}

/// The petal shape system. One rule everywhere:
///
/// * three corners are generous ([big] = 34 at hero scale),
/// * the bottom-start corner is the small seed corner ([seed] = 8),
/// * in RTL the seed corner flips to bottom-right automatically.
///
/// The asymmetry must be *visible at a glance*: 34 vs 8, not 28 vs 20.
abstract final class SukoonPetal {
  static const double big = 34;
  static const double seed = 8;

  /// Directional radius at [scale] (1 = hero/card, ~0.62 = control,
  /// ~0.45 = chip). Seed corner stays proportionally small.
  static BorderRadiusDirectional radius([double scale = 1]) =>
      BorderRadiusDirectional.only(
        topStart: Radius.circular(big * scale),
        topEnd: Radius.circular(big * scale),
        bottomEnd: Radius.circular(big * scale),
        bottomStart: Radius.circular(seed * scale),
      );

  /// Resolved (physical) radius for [direction]. In RTL the seed corner
  /// moves from bottom-left to bottom-right — this flip is the identity.
  static BorderRadius resolved(TextDirection direction, [double scale = 1]) =>
      radius(scale).resolve(direction);

  /// Physical petal path for [rect]. With [notch] > 0 a concave circular
  /// bite (the seed-notch) is cut out of the top edge near the end side,
  /// where a seed dot usually sits inside it.
  static Path path(
    Rect rect,
    TextDirection direction, {
    double scale = 1,
    double notch = 0,
  }) {
    final rrect = resolved(direction, scale).toRRect(rect);
    var path = Path()..addRRect(rrect);
    if (notch > 0) {
      final rtl = direction == TextDirection.rtl;
      final cx = rtl ? rect.left + notch * 3.4 : rect.right - notch * 3.4;
      final bite = Path()
        ..addOval(Rect.fromCircle(center: Offset(cx, rect.top), radius: notch));
      path = Path.combine(PathOperation.difference, path, bite);
    }
    return path;
  }

  /// Where the seed-notch centre sits on the top edge of [rect].
  static Offset notchCenter(Rect rect, TextDirection direction, double notch) {
    final rtl = direction == TextDirection.rtl;
    return Offset(
      rtl ? rect.left + notch * 3.4 : rect.right - notch * 3.4,
      rect.top,
    );
  }
}

/// [ShapeBorder] form of the petal, for buttons/dialogs/sheets that take a
/// shape. Carries the seed-notch too.
class SukoonSigPetalBorder extends ShapeBorder {
  const SukoonSigPetalBorder({
    this.petalScale = 1,
    this.notch = 0,
    this.side = BorderSide.none,
  });

  final double petalScale;
  final double notch;
  final BorderSide side;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      SukoonPetal.path(
        rect,
        textDirection ?? TextDirection.ltr,
        scale: petalScale,
        notch: notch,
      );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = side.width
      ..color = side.color;
    canvas.drawPath(getOuterPath(rect, textDirection: textDirection), paint);
  }

  @override
  ShapeBorder scale(double t) => SukoonSigPetalBorder(
    petalScale: petalScale * t,
    notch: notch * t,
    side: side.scale(t),
  );
}

/// Deterministic procedural grain — the "living" in Living Stone.
/// Same seed → same stone, every frame, every device. No image assets.
class SukoonSigGrainPainter extends CustomPainter {
  const SukoonSigGrainPainter({
    this.density = 0.55,
    this.light = true,
    this.seedValue = 7,
    this.clipPath,
  });

  /// Dots per 100dp², roughly. 0.4–0.8 reads as stone, not noise TV.
  final double density;

  /// Light specks (on dark stone) vs dark specks (on ivory stone).
  final bool light;
  final int seedValue;
  final Path? clipPath;

  @override
  void paint(Canvas canvas, Size size) {
    if (clipPath != null) canvas.clipPath(clipPath!);
    paintGrain(
      canvas,
      Offset.zero & size,
      density: density,
      light: light,
      seedValue: seedValue,
    );
  }

  /// Shared grain routine so every stone surface grains identically.
  static void paintGrain(
    Canvas canvas,
    Rect rect, {
    double density = 0.55,
    bool light = true,
    int seedValue = 7,
  }) {
    var state = seedValue * 2654435761 & 0x7fffffff;
    double next() {
      // xorshift-ish LCG: deterministic across platforms/runs.
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      return state / 0x7fffffff;
    }

    final count = (rect.width * rect.height / 100 * density).round();
    final paint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < count; i++) {
      final x = rect.left + next() * rect.width;
      final y = rect.top + next() * rect.height;
      final r = 0.4 + next() * 0.7;
      final warm = next() > 0.82; // occasional gold fleck in the stone
      final a = 0.025 + next() * 0.055;
      paint.color = warm
          ? SukoonIdentityColors.gold.withValues(alpha: a + 0.05)
          : (light ? Colors.white : SukoonIdentityColors.tealDeep).withValues(
              alpha: a,
            );
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(SukoonSigGrainPainter old) =>
      old.density != density ||
      old.light != light ||
      old.seedValue != seedValue;
}

/// The golden seed: a teardrop, not a circle. Pointed toward top-start,
/// round at the base — a seed about to sprout. This exact silhouette is
/// the selection mark, progress head, FAB core and nav indicator.
class SukoonSigSeed extends StatelessWidget {
  const SukoonSigSeed({
    super.key,
    this.size = 12,
    this.color = SukoonIdentityColors.gold,
    this.coreColor,
    this.ring = false,
  });

  final double size;
  final Color color;

  /// Inner mint core; defaults to a lighter tint of [color].
  final Color? coreColor;

  /// Draw the aurora ring around the seed (selected/active states).
  final bool ring;

  /// Teardrop path inside [rect], tip toward top-start for [direction].
  static Path path(Rect rect, TextDirection direction) {
    final rtl = direction == TextDirection.rtl;
    final tip = Offset(rtl ? rect.right : rect.left, rect.top);
    final base = Offset(rect.center.dx, rect.bottom);
    final p = Path()..moveTo(tip.dx, tip.dy);
    p.quadraticBezierTo(
      rect.right,
      rect.top + rect.height * 0.55,
      base.dx,
      base.dy,
    );
    p.quadraticBezierTo(
      rect.left,
      rect.top + rect.height * 0.55,
      tip.dx,
      tip.dy,
    );
    return p..close();
  }

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SeedPainter(color, coreColor, ring, dir)),
    );
  }
}

class _SeedPainter extends CustomPainter {
  _SeedPainter(this.color, this.core, this.ring, this.dir);
  final Color color;
  final Color? core;
  final bool ring;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (ring) {
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..shader = SukoonIdentityColors.auroraGradient().createShader(
          rect.inflate(3),
        );
      canvas.drawCircle(rect.center, size.width * 0.72, ringPaint);
    }
    final seedRect = rect.deflate(size.width * 0.08);
    canvas.drawPath(
      SukoonSigSeed.path(seedRect, dir),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.35)!, color],
        ).createShader(seedRect),
    );
    canvas.drawCircle(
      Offset(rect.center.dx, rect.center.dy + size.height * 0.14),
      size.width * 0.16,
      Paint()..color = core ?? SukoonIdentityColors.mint,
    );
  }

  @override
  bool shouldRepaint(_SeedPainter old) =>
      old.color != color || old.ring != ring || old.dir != dir;
}

/// Living Stone surface: petal silhouette + seed-notch + grain + optional
/// calm edge + quiet tinted shadows + faint top sheen. Every hero/card
/// surface in Identity V2 is built on this — never a flat Container with
/// `BorderRadius.circular(16)` and a grey shadow.
class SukoonSigStone extends StatelessWidget {
  const SukoonSigStone({
    super.key,
    required this.child,
    this.dark,
    this.scale = 1,
    this.notch = 0,
    this.auroraEdge = false, // v14: matte by default, edge is opt-in
    this.grain = true,
    this.gradient,
    this.padding,
    this.seedInNotch = true,
  });

  final Widget child;

  /// Defaults to theme brightness.
  final bool? dark;
  final double scale;

  /// Seed-notch bite radius on the top edge (0 = none, 11 = hero).
  final double notch;
  final bool auroraEdge;
  final bool grain;

  /// Override fill; defaults to onyx/ivory stone gradient.
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;

  /// Sit a seed dot inside the notch bite.
  final bool seedInNotch;

  @override
  Widget build(BuildContext context) {
    final isDark = dark ?? Theme.of(context).brightness == Brightness.dark;
    final dir = Directionality.of(context);
    return CustomPaint(
      painter: _StonePainter(
        dark: isDark,
        dir: dir,
        scale: scale,
        notch: notch,
        auroraEdge: auroraEdge,
        grain: grain,
        gradient: gradient,
      ),
      child: Stack(
        children: [
          Padding(padding: padding ?? EdgeInsets.zero, child: child),
          if (notch > 0 && seedInNotch)
            PositionedDirectional(
              top: -notch * 0.55,
              end: notch * 2.55,
              child: SukoonSigSeed(size: notch * 1.5, ring: true),
            ),
        ],
      ),
    );
  }
}

class _StonePainter extends CustomPainter {
  _StonePainter({
    required this.dark,
    required this.dir,
    required this.scale,
    required this.notch,
    required this.auroraEdge,
    required this.grain,
    required this.gradient,
  });

  final bool dark;
  final TextDirection dir;
  final double scale;
  final double notch;
  final bool auroraEdge;
  final bool grain;
  final Gradient? gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = SukoonPetal.path(rect, dir, scale: scale, notch: notch);

    // Tinted layered shadows: teal depth + a whisper of gold. Never black.
    canvas.drawPath(
      path.shift(const Offset(0, 12)),
      Paint()
        ..color = SukoonIdentityColors.tealDeep.withValues(
          alpha: dark ? 0.22 : 0.12,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawPath(
      path.shift(const Offset(-5, 18)),
      Paint()
        ..color = SukoonIdentityColors.gold.withValues(
          alpha: dark ? 0.06 : 0.08,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );

    final fill =
        gradient ??
        LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: dark
              ? const [
                  SukoonIdentityColors.onyxStoneHigh,
                  SukoonIdentityColors.onyxStone,
                  Color(0xFF101A13),
                ]
              : const [
                  SukoonIdentityColors.ivoryStone,
                  Color(0xFFF6EFDB),
                  SukoonIdentityColors.ivoryStoneLow,
                ],
        );
    canvas.drawPath(path, Paint()..shader = fill.createShader(rect));

    canvas.save();
    canvas.clipPath(path);
    // Faint top sheen: light catching the stone's upper edge (v14: no glow).
    final glowRect = Rect.fromLTWH(
      rect.left,
      rect.top - rect.height * 0.45,
      rect.width,
      rect.height * 0.9,
    );
    canvas.drawRect(
      glowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            (dark ? SukoonIdentityColors.mint : Colors.white).withValues(
              alpha: dark ? 0.03 : 0.10,
            ),
            Colors.transparent,
          ],
        ).createShader(glowRect),
    );
    if (grain) {
      SukoonSigGrainPainter.paintGrain(
        canvas,
        rect,
        density: 0.16,
        light: dark,
        seedValue: 11,
      );
    }
    canvas.restore();

    if (auroraEdge) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..shader = SukoonIdentityColors.auroraGradient().createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_StonePainter old) =>
      old.dark != dark ||
      old.dir != dir ||
      old.scale != scale ||
      old.notch != notch ||
      old.auroraEdge != auroraEdge ||
      old.grain != grain;
}

/// Full-screen Living Stone backdrop: onyx/ivory gradient, grain, and two
/// matte tonal pools (sage top-start, gold bottom-end). Screens sit on
/// this instead of a flat scaffold colour.
class SukoonSigBackdrop extends StatelessWidget {
  const SukoonSigBackdrop({super.key, required this.child, this.dark});
  final Widget child;
  final bool? dark;

  @override
  Widget build(BuildContext context) {
    final isDark = dark ?? Theme.of(context).brightness == Brightness.dark;
    return CustomPaint(painter: _BackdropPainter(isDark), child: child);
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.dark);
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF101A13), SukoonIdentityColors.onyx]
              : const [Color(0xFFF7F1DF), SukoonIdentityColors.ivory],
        ).createShader(rect),
    );
    void pool(Offset c, double r, Color color, double a) {
      final pr = Rect.fromCircle(center: c, radius: r);
      canvas.drawRect(
        pr,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: a),
              Colors.transparent,
            ],
          ).createShader(pr),
      );
    }

    pool(
      Offset(size.width * 0.85, size.height * 0.05),
      size.width * 0.75,
      SukoonIdentityColors.teal,
      dark ? 0.16 : 0.08,
    );
    pool(
      Offset(size.width * 0.08, size.height * 0.92),
      size.width * 0.7,
      SukoonIdentityColors.gold,
      dark ? 0.09 : 0.09,
    );
    SukoonSigGrainPainter.paintGrain(
      canvas,
      rect,
      density: 0.10,
      light: dark,
      seedValue: 3,
    );
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.dark != dark;
}

/// Seed-stroke icons. Every glyph is drawn with round-cap strokes, one
/// petal/seed motif, and a gold seed dot as its accent — so the set reads
/// as Sukoon at 20dp, where Material/iOS glyphs read as generic.
enum SukoonSigIconKind {
  home,
  wallet,
  agent,
  settings,
  search,
  bell,
  heart,
  star,
  plus,
  check,
}

class SukoonSigIcon extends StatelessWidget {
  const SukoonSigIcon(
    this.kind, {
    super.key,
    this.size = 24,
    this.color,
    this.seedColor = SukoonIdentityColors.gold,
    this.strokeWidth = 2.1,
  });

  final SukoonSigIconKind kind;
  final double size;
  final Color? color;
  final Color seedColor;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? SukoonIdentityColors.teal;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SigIconPainter(kind, c, seedColor, strokeWidth),
      ),
    );
  }
}

class _SigIconPainter extends CustomPainter {
  _SigIconPainter(this.kind, this.color, this.seed, this.stroke);
  final SukoonSigIconKind kind;
  final Color color;
  final Color seed;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    final fill = Paint()..color = color;
    final seedPaint = Paint()..color = seed;

    void seedDot(double x, double y, [double r = 2.1]) =>
        canvas.drawCircle(Offset(x, y), r, seedPaint);

    switch (kind) {
      case SukoonSigIconKind.home:
        // Petal roof: one sweeping arc, seed corner at bottom-left.
        final roof = Path()
          ..moveTo(3.5, 11)
          ..quadraticBezierTo(12, 2.5, 20.5, 11)
          ..lineTo(20.5, 19)
          ..quadraticBezierTo(20.5, 21, 18.5, 21)
          ..lineTo(6.5, 21)
          ..quadraticBezierTo(4.5, 21, 4.5, 19)
          ..lineTo(4.5, 12.5);
        canvas.drawPath(roof, p);
        seedDot(12, 16.5, 2.4); // the seed is the door
      case SukoonSigIconKind.wallet:
        final body = Path()
          ..moveTo(4, 7)
          ..quadraticBezierTo(4, 4.5, 7, 4.5)
          ..lineTo(18, 4.5)
          ..quadraticBezierTo(21, 4.5, 21, 8)
          ..lineTo(21, 17)
          ..quadraticBezierTo(21, 20.5, 17.5, 20.5)
          ..lineTo(7, 20.5)
          ..quadraticBezierTo(4, 20.5, 4, 18.5)
          ..close();
        canvas.drawPath(body, p);
        canvas.drawLine(const Offset(4, 10), const Offset(15, 10), p);
        seedDot(17.2, 15.2, 2.3);
      case SukoonSigIconKind.agent:
        // Seed with orbiting petal — the agent mark.
        canvas.drawCircle(const Offset(12, 13), 4.6, p);
        final orbit = Path()
          ..moveTo(3.5, 16.5)
          ..quadraticBezierTo(12, 23, 20.5, 16.5);
        canvas.drawPath(orbit, p);
        seedDot(12, 13, 2.2);
        seedDot(18.6, 5.4, 1.7);
        canvas.drawLine(const Offset(12, 8.4), const Offset(12, 5.2), p);
      case SukoonSigIconKind.settings:
        // Six petals around a seed core, not a cog.
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          final c = Offset(12 + 6.4 * math.cos(a), 12 + 6.4 * math.sin(a));
          canvas.drawCircle(c, 3.1, p);
        }
        seedDot(12, 12, 2.6);
      case SukoonSigIconKind.search:
        canvas.drawCircle(const Offset(10.5, 10.5), 6.4, p);
        canvas.drawLine(const Offset(15.4, 15.4), const Offset(20.5, 20.5), p);
        seedDot(10.5, 10.5, 2.1);
      case SukoonSigIconKind.bell:
        final bell = Path()
          ..moveTo(6, 18)
          ..quadraticBezierTo(6, 8, 12, 5.5)
          ..quadraticBezierTo(18, 8, 18, 18)
          ..lineTo(19.5, 20)
          ..lineTo(4.5, 20)
          ..close();
        canvas.drawPath(bell, p);
        seedDot(12, 3.6, 1.8);
        seedDot(12, 16.8, 1.9);
      case SukoonSigIconKind.heart:
        final heart = Path()
          ..moveTo(12, 20.5)
          ..quadraticBezierTo(3, 14.5, 4.2, 8.2)
          ..quadraticBezierTo(5.2, 4.6, 9, 5)
          ..quadraticBezierTo(11.4, 5.4, 12, 7.6)
          ..quadraticBezierTo(12.6, 5.4, 15, 5)
          ..quadraticBezierTo(18.8, 4.6, 19.8, 8.2)
          ..quadraticBezierTo(21, 14.5, 12, 20.5)
          ..close();
        canvas.drawPath(heart, p);
        seedDot(12, 12.6, 2);
      case SukoonSigIconKind.star:
        final star = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? 8.6 : 3.9;
          final a = -math.pi / 2 + i * math.pi / 5;
          final pt = Offset(12 + r * math.cos(a), 12.4 + r * math.sin(a));
          i == 0 ? star.moveTo(pt.dx, pt.dy) : star.lineTo(pt.dx, pt.dy);
        }
        star.close();
        canvas.drawPath(star, p);
        seedDot(12, 12.4, 2);
      case SukoonSigIconKind.plus:
        canvas.drawLine(const Offset(12, 4.5), const Offset(12, 19.5), p);
        canvas.drawLine(const Offset(4.5, 12), const Offset(19.5, 12), p);
        canvas.drawCircle(const Offset(12, 12), 3.4, fill..color = seed);
      case SukoonSigIconKind.check:
        final check = Path()
          ..moveTo(4.5, 13)
          ..quadraticBezierTo(8.5, 17.5, 10, 18.5)
          ..quadraticBezierTo(14.5, 10, 19.5, 5.5);
        canvas.drawPath(check, p);
        seedDot(19.5, 5.5, 1.9);
    }
  }

  @override
  bool shouldRepaint(_SigIconPainter old) =>
      old.kind != kind || old.color != color || old.seed != seed;
}

/// Petal-morph page transition: the new page blooms out of a petal clip
/// anchored at the seed point (bottom-start), not a slide/fade. This is
/// the navigation signature — Material slides, iOS pushes, Sukoon blooms.
class SukoonSigPetalRoute<T> extends PageRouteBuilder<T> {
  SukoonSigPetalRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (context, animation, secondary) => builder(context),
        transitionsBuilder: (context, animation, secondary, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: const Cubic(0.22, 1.1, 0.36, 1),
          );
          return AnimatedBuilder(
            animation: curved,
            builder: (context, _) {
              final t = curved.value.clamp(0.0, 1.0);
              return ClipPath(
                clipper: _PetalBloomClipper(t, Directionality.of(context)),
                child: Opacity(
                  opacity: (0.35 + 0.65 * t).clamp(0, 1),
                  child: child,
                ),
              );
            },
          );
        },
      );
}

class _PetalBloomClipper extends CustomClipper<Path> {
  _PetalBloomClipper(this.t, this.dir);
  final double t;
  final TextDirection dir;

  @override
  Path getClip(Size size) {
    final rtl = dir == TextDirection.rtl;
    // Seed point: bottom-start, where the small corner lives.
    final seed = Offset(rtl ? size.width - 36 : 36, size.height - 48);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height);
    final r = 24 + (maxR - 24) * t;
    final rect = Rect.fromCircle(center: seed, radius: r);
    // Petal-flavoured blob: ellipse leaning toward top-end as it grows.
    return Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(
            seed.dx + (rtl ? -1 : 1) * r * 0.22 * t,
            seed.dy - r * 0.30 * t,
          ),
          width: r * 2.05,
          height: r * 2.3,
        ),
      )
      ..addRect(rect); // union keeps corners covered at t=1
  }

  @override
  bool shouldReclip(_PetalBloomClipper old) => old.t != t || old.dir != dir;
}

/// Island morph: grows from a seed dot into a floating petal island and
/// back. Wrap island/notification content; toggle [expanded].
class SukoonSigIslandMorph extends StatelessWidget {
  const SukoonSigIslandMorph({
    super.key,
    required this.expanded,
    required this.child,
    this.dark = true,
  });

  final bool expanded;
  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 480),
      curve: const Cubic(0.22, 1.25, 0.36, 1),
      constraints: expanded
          ? const BoxConstraints(minWidth: 220, minHeight: 56)
          : const BoxConstraints.tightFor(width: 44, height: 44),
      child: SukoonSigStone(
        dark: dark,
        scale: expanded ? 0.8 : 0.45,
        notch: expanded ? 8 : 0,
        child: expanded
            ? child
            : const Center(child: SukoonSigSeed(size: 16, ring: true)),
      ),
    );
  }
}
