// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'sukoon_tokens.dart';

/// The Sukoon petal shape: three generous corners and one small seed
/// corner. Direction-aware, so the seed corner sits at the reading-start
/// bottom corner in both LTR and RTL.
class SukoonPetalBorder extends OutlinedBorder {
  const SukoonPetalBorder({
    this.radius = SukoonRadius.lg,
    this.seedRadius = SukoonRadius.xs,
    super.side,
  });

  final double radius;
  final double seedRadius;

  BorderRadiusDirectional get _directional => BorderRadiusDirectional.only(
    topStart: Radius.circular(radius),
    topEnd: Radius.circular(radius),
    bottomEnd: Radius.circular(radius),
    bottomStart: Radius.circular(seedRadius),
  );

  @override
  SukoonPetalBorder copyWith({
    BorderSide? side,
    double? radius,
    double? seedRadius,
  }) {
    return SukoonPetalBorder(
      radius: radius ?? this.radius,
      seedRadius: seedRadius ?? this.seedRadius,
      side: side ?? this.side,
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  ShapeBorder scale(double t) => SukoonPetalBorder(
    radius: radius * t,
    seedRadius: seedRadius * t,
    side: side.scale(t),
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is SukoonPetalBorder) {
      return SukoonPetalBorder(
        radius: ui.lerpDouble(a.radius, radius, t)!,
        seedRadius: ui.lerpDouble(a.seedRadius, seedRadius, t)!,
        side: BorderSide.lerp(a.side, side, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is SukoonPetalBorder) {
      return SukoonPetalBorder(
        radius: ui.lerpDouble(radius, b.radius, t)!,
        seedRadius: ui.lerpDouble(seedRadius, b.seedRadius, t)!,
        side: BorderSide.lerp(side, b.side, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(
      _directional
          .resolve(textDirection ?? TextDirection.ltr)
          .toRRect(rect.deflate(side.width)),
    );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRRect(
      _directional.resolve(textDirection ?? TextDirection.ltr).toRRect(rect),
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) {
      return;
    }
    final Path path = getOuterPath(
      rect.deflate(side.width / 2),
      textDirection: textDirection,
    );
    canvas.drawPath(path, side.toPaint());
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonPetalBorder &&
      other.radius == radius &&
      other.seedRadius == seedRadius &&
      other.side == side;

  @override
  int get hashCode => Object.hash(radius, seedRadius, side);
}

/// A small golden seed dot — the recurring Sukoon motif.
class SukoonSeedDot extends StatelessWidget {
  const SukoonSeedDot({super.key, this.size = 8, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final bool dark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? (dark ? SukoonColors.darkSeed : SukoonColors.lightSeed),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Seed Bloom press feedback: the surface dents like soft clay toward its
/// seed point, then blooms back with a gentle shape overshoot. Includes a
/// light haptic tick. Honors reduced-motion.
class SukoonPressable extends StatefulWidget {
  const SukoonPressable({
    super.key,
    required this.child,
    this.onTap,
    this.haptics = true,
    this.pressedScale = 0.965,
    this.magnetic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool haptics;
  final double pressedScale;

  /// Magnetic/elastic drag: the surface follows the finger slightly and
  /// springs back on release.
  final bool magnetic;

  @override
  State<SukoonPressable> createState() => _SukoonPressableState();
}

class _SukoonPressableState extends State<SukoonPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SukoonMotion.bloom,
    reverseDuration: SukoonMotion.quick,
  );
  late final Animation<double> _scale =
      Tween<double>(begin: 1.0, end: widget.pressedScale).animate(
        CurvedAnimation(parent: _controller, curve: SukoonMotion.pressCurve),
      );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward();
    if (widget.haptics) HapticFeedback.selectionClick();
  }

  Offset _drag = Offset.zero;

  void _up() {
    _controller.reverse();
    if (_drag != Offset.zero) setState(() => _drag = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : _down,
      onTapUp: widget.onTap == null ? null : (_) => _up(),
      onTapCancel: widget.onTap == null ? null : _up,
      onTap: widget.onTap,
      onPanUpdate: widget.magnetic
          ? (DragUpdateDetails d) => setState(() {
              _drag = Offset(
                (_drag.dx + d.delta.dx * 0.35).clamp(-14, 14),
                (_drag.dy + d.delta.dy * 0.35).clamp(-10, 10),
              );
            })
          : null,
      onPanEnd: widget.magnetic ? (_) => _up() : null,
      child: AnimatedSlide(
        offset: Offset(_drag.dx / 200, _drag.dy / 200),
        duration: _drag == Offset.zero
            ? SukoonMotion.settle
            : const Duration(milliseconds: 60),
        curve: SukoonMotion.bloomCurve,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}

/// Entrance choreography: content grows from its seed point and unfolds,
/// staggered by [index]. Honors reduced-motion.
class SukoonBloomIn extends StatefulWidget {
  const SukoonBloomIn({
    super.key,
    required this.child,
    this.index = 0,
    this.delay,
  });

  final Widget child;
  final int index;
  final Duration? delay;

  @override
  State<SukoonBloomIn> createState() => _SukoonBloomInState();
}

class _SukoonBloomInState extends State<SukoonBloomIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SukoonMotion.settle,
  );

  @override
  void initState() {
    super.initState();
    final Duration delay =
        widget.delay ?? Duration(milliseconds: 60 * widget.index);
    Future<void>.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: SukoonMotion.bloomCurve,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? child) {
        final double t = curved.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - t)),
            child: Transform.scale(
              scale: 0.96 + 0.04 * curved.value,
              alignment: AlignmentDirectional.bottomStart,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Sprouting-seed loading indicator — Sukoon's replacement for a spinner.
/// A seed dot breathes and a petal arc blooms around it.
class SukoonSeedLoader extends StatefulWidget {
  const SukoonSeedLoader({super.key, this.size = 44, this.color});

  final double size;
  final Color? color;

  @override
  State<SukoonSeedLoader> createState() => _SukoonSeedLoaderState();
}

class _SukoonSeedLoaderState extends State<SukoonSeedLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool dark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final Color color =
        widget.color ??
        (dark ? SukoonColors.darkPrimary : SukoonColors.lightPrimary);
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, _) {
          return CustomPaint(
            painter: _SeedLoaderPainter(
              progress: _controller.value,
              color: color,
            ),
          );
        },
      ),
    );
  }
}

class _SeedLoaderPainter extends CustomPainter {
  _SeedLoaderPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    final Paint arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final double sweep = 0.6 + 1.9 * (0.5 - (progress - 0.5).abs()) * 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r - 4),
      progress * 6.28318 - 1.57,
      sweep,
      false,
      arc,
    );
    final double breathe = 1 + 0.25 * (0.5 - (progress - 0.5).abs()) * 2;
    canvas.drawCircle(
      center,
      4.5 * breathe,
      Paint()..color = SukoonColors.lightSeed,
    );
  }

  @override
  bool shouldRepaint(_SeedLoaderPainter old) =>
      old.progress != progress || old.color != color;
}
