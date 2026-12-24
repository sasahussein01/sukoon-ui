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
///
/// The press is transform-only (scale about the child's own center, inside
/// a [RepaintBoundary]): it never changes layout, so the child — and
/// everything around it — stays exactly in its slot while pressed.
///
/// With [magnetic], the surface also leans a few pixels toward the finger
/// and springs back on release. Magnetic tracking uses a raw [Listener],
/// never a pan recognizer, so it cannot steal the gesture arena from an
/// enclosing scrollable: a vertical drag still scrolls the list (and the
/// lean is cancelled as soon as the movement looks like a scroll).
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

  /// Magnetic/elastic lean: the surface follows the finger slightly
  /// (pixel-clamped) and springs back on release. Does not block
  /// scrolling.
  final bool magnetic;

  @override
  State<SukoonPressable> createState() => _SukoonPressableState();
}

class _SukoonPressableState extends State<SukoonPressable>
    with TickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: SukoonMotion.bloom,
    reverseDuration: SukoonMotion.quick,
  );
  late final CurvedAnimation _pressCurve = CurvedAnimation(
    parent: _press,
    curve: SukoonMotion.pressCurve,
    reverseCurve: Curves.easeOut,
  );

  /// Spring-back driver for the magnetic lean (0 = released position,
  /// 1 = home). The bloom curve overshoots past 1, so the lean settles
  /// with a small elastic overshoot instead of stopping dead.
  late final AnimationController _spring = AnimationController(
    vsync: this,
    duration: SukoonMotion.settle,
  )..addListener(_onSpringTick);

  /// Current magnetic translation, in logical pixels (never a fraction
  /// of the child's size, so small and large children lean the same).
  Offset _offset = Offset.zero;
  Offset _springFrom = Offset.zero;

  int? _pointer;
  Offset _downAt = Offset.zero;
  bool _scrollIntent = false;

  static const double _maxLeanX = 14;
  static const double _maxLeanY = 10;
  static const double _leanFactor = 0.35;

  @override
  void dispose() {
    _pressCurve.dispose();
    _press.dispose();
    _spring.dispose();
    super.dispose();
  }

  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  void _onSpringTick() {
    final double t = SukoonMotion.bloomCurve.transform(_spring.value);
    setState(() => _offset = Offset.lerp(_springFrom, Offset.zero, t)!);
  }

  void _springHome() {
    if (_offset == Offset.zero) return;
    if (_reduceMotion) {
      setState(() => _offset = Offset.zero);
      return;
    }
    _springFrom = _offset;
    _spring.forward(from: 0);
  }

  void _pointerDown(PointerDownEvent event) {
    if (_pointer != null) return;
    _pointer = event.pointer;
    _downAt = event.position;
    _scrollIntent = false;
    _spring.stop();
  }

  void _pointerMove(PointerMoveEvent event) {
    if (event.pointer != _pointer || _scrollIntent || _reduceMotion) return;
    final Offset travelled = event.position - _downAt;
    // A mostly-vertical movement past touch slop is a scroll, not a
    // lean: give the surface back and stop following this pointer so
    // the child does not trail along while the list scrolls.
    if (travelled.dy.abs() > 18 &&
        travelled.dy.abs() > travelled.dx.abs() * 1.4) {
      _scrollIntent = true;
      _springHome();
      return;
    }
    setState(() {
      _offset = Offset(
        (travelled.dx * _leanFactor).clamp(-_maxLeanX, _maxLeanX),
        (travelled.dy * _leanFactor).clamp(-_maxLeanY, _maxLeanY),
      );
    });
  }

  void _pointerEnd(PointerEvent event) {
    if (event.pointer != _pointer) return;
    _pointer = null;
    _springHome();
  }

  void _tapDown(TapDownDetails _) {
    if (_reduceMotion) return;
    _press.forward();
    if (widget.haptics) HapticFeedback.selectionClick();
  }

  void _tapEnd() => _press.reverse();

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null && !widget.magnetic) return widget.child;
    Widget result = RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pressCurve,
        builder: (BuildContext context, Widget? child) {
          final double scale =
              1 + (widget.pressedScale - 1) * _pressCurve.value;
          // Transform-only: translate in pixels, scale about the center.
          // Neither affects layout, so the slot never moves.
          return Transform.translate(
            offset: _offset,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
    if (widget.onTap != null) {
      result = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _tapDown,
        onTapUp: (_) => _tapEnd(),
        onTapCancel: _tapEnd,
        onTap: widget.onTap,
        child: result,
      );
    }
    if (widget.magnetic) {
      // Listener observes raw pointers without entering the gesture
      // arena, so scrollables and other recognizers keep working.
      result = Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _pointerDown,
        onPointerMove: _pointerMove,
        onPointerUp: _pointerEnd,
        onPointerCancel: _pointerEnd,
        child: result,
      );
    }
    return result;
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
