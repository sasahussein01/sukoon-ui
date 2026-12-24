// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../theme.dart';
import '../../icons.dart';
import '../../refresh_indicator.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';

/// Seed-particle confetti burst — Sukoon's celebration effect.
///
/// ```dart
/// SukoonConfetti.burst(context);
/// ```
///
/// Particles are golden seeds and petal shards in preset colors.
/// Honors reduced-motion (no burst).
abstract final class SukoonConfetti {
  /// Fire a burst from the center of the screen (or [origin] if given).
  static void burst(BuildContext context, {Offset? origin, int count = 90}) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    HapticFeedback.mediumImpact();
    final OverlayState overlay = Overlay.of(context);
    final Size size = MediaQuery.sizeOf(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => IgnorePointer(
        child: _ConfettiLayer(
          origin: origin ?? Offset(size.width / 2, size.height * 0.42),
          count: count,
          colors: <Color>[
            scheme.primary,
            scheme.tertiary,
            scheme.primaryContainer,
            scheme.secondary,
          ],
          onDone: () => entry.remove(),
        ),
      ),
    );
    overlay.insert(entry);
  }
}

class _ConfettiLayer extends StatefulWidget {
  const _ConfettiLayer({
    required this.origin,
    required this.count,
    required this.colors,
    required this.onDone,
  });

  final Offset origin;
  final int count;
  final List<Color> colors;
  final VoidCallback onDone;

  @override
  State<_ConfettiLayer> createState() => _ConfettiLayerState();
}

class _ConfettiLayerState extends State<_ConfettiLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final math.Random random = math.Random(7);
    _particles = List<_Particle>.generate(widget.count, (int i) {
      final double angle = random.nextDouble() * math.pi * 2;
      final double speed = 130 + random.nextDouble() * 330;
      return _Particle(
        velocity: Offset(
          math.cos(angle) * speed,
          math.sin(angle) * speed - 190,
        ),
        size: 5 + random.nextDouble() * 7,
        color: widget.colors[i % widget.colors.length],
        rotation: random.nextDouble() * math.pi,
        spin: (random.nextDouble() - 0.5) * 9,
        round: random.nextBool(),
      );
    });
    _controller.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) => CustomPaint(
        size: Size.infinite,
        painter: _ConfettiPainter(
          origin: widget.origin,
          particles: _particles,
          t: _controller.value,
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.velocity,
    required this.size,
    required this.color,
    required this.rotation,
    required this.spin,
    required this.round,
  });

  final Offset velocity;
  final double size;
  final Color color;
  final double rotation;
  final double spin;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.origin,
    required this.particles,
    required this.t,
  });

  final Offset origin;
  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final double seconds = t * 1.9;
    final double fade = t < 0.7 ? 1 : 1 - (t - 0.7) / 0.3;
    for (final _Particle p in particles) {
      final Offset pos =
          origin +
          Offset(
            p.velocity.dx * seconds * (1 - 0.32 * t),
            p.velocity.dy * seconds + 460 * seconds * seconds * 0.5,
          );
      final Paint paint = Paint()
        ..color = p.color.withValues(alpha: fade.clamp(0, 1));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.rotation + p.spin * seconds);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * 0.62,
            ),
            topLeft: Radius.circular(p.size * 0.4),
            topRight: Radius.circular(p.size * 0.4),
            bottomRight: Radius.circular(p.size * 0.4),
            bottomLeft: Radius.circular(p.size * 0.12),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Animated gradient-mesh background in preset colors — calm, luminous,
/// slowly breathing. Honors reduced-motion (static mesh).
class SukoonGradientMesh extends StatefulWidget {
  const SukoonGradientMesh({
    super.key,
    required this.child,
    this.intensity = 1,
  });

  /// Content above the mesh.
  final Widget child;

  /// Color intensity multiplier.
  final double intensity;

  @override
  State<SukoonGradientMesh> createState() => _SukoonGradientMeshState();
}

class _SukoonGradientMeshState extends State<SukoonGradientMesh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, _) {
              final double t = context.reduceMotion ? 0.35 : _controller.value;
              return CustomPaint(
                painter: _MeshPainter(
                  t: t,
                  base: scheme.surface,
                  colors: <Color>[
                    scheme.primary.withValues(alpha: 0.30 * widget.intensity),
                    scheme.tertiary.withValues(alpha: 0.20 * widget.intensity),
                    scheme.primaryContainer.withValues(
                      alpha: 0.55 * widget.intensity,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _MeshPainter extends CustomPainter {
  _MeshPainter({required this.t, required this.base, required this.colors});

  final double t;
  final Color base;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final List<Offset> centers = <Offset>[
      Offset(size.width * (0.18 + 0.14 * t), size.height * 0.16),
      Offset(size.width * (0.88 - 0.10 * t), size.height * (0.30 + 0.12 * t)),
      Offset(size.width * 0.55, size.height * (0.92 - 0.10 * t)),
    ];
    final List<double> radii = <double>[
      size.width * 0.85,
      size.width * 0.70,
      size.width * 0.95,
    ];
    for (int i = 0; i < colors.length; i++) {
      final Paint paint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[colors[i], colors[i].withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: centers[i], radius: radii[i]));
      canvas.drawCircle(centers[i], radii[i], paint);
    }
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.t != t || old.base != base;
}

/// Shimmer sweep over any child (e.g. a hero card or button).
class SukoonShimmer extends StatefulWidget {
  const SukoonShimmer({super.key, required this.child});

  /// Child to sweep light across.
  final Widget child;

  @override
  State<SukoonShimmer> createState() => _SukoonShimmerState();
}

class _SukoonShimmerState extends State<SukoonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (Rect bounds) => LinearGradient(
            begin: Alignment(-1.6 + 3.2 * t, -0.4),
            end: Alignment(-0.6 + 3.2 * t, 0.4),
            colors: <Color>[
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: 0.20),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(bounds),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Pull-to-refresh with the sprouting-seed indicator.
class SukoonPullRefresh extends StatelessWidget {
  const SukoonPullRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Refresh callback.
  final Future<void> Function() onRefresh;

  /// Scrollable child.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        HapticFeedback.mediumImpact();
        await onRefresh();
      },
      color: context.colors.primary,
      backgroundColor: context.colors.surfaceBright,
      displacement: 56,
      child: child,
    );
  }
}

/// Swipe-to-act row (archive / delete style) with petal action panels.
class SukoonSwipeAction extends StatefulWidget {
  const SukoonSwipeAction({
    super.key,
    required this.child,
    this.onSwipeStart,
    this.onSwipeEnd,
    this.startIcon = Icons.archive_outlined,
    this.endIcon = Icons.delete_outline_rounded,
    this.dismissKey,
  });

  /// Row content.
  final Widget child;

  /// Swiped toward the end (reveals start action).
  final VoidCallback? onSwipeStart;

  /// Swiped toward the start (reveals end action).
  final VoidCallback? onSwipeEnd;

  /// Start-side action icon.
  final IconData startIcon;

  /// End-side action icon.
  final IconData endIcon;

  /// Dismissible key.
  final Key? dismissKey;

  @override
  State<SukoonSwipeAction> createState() => _SukoonSwipeActionState();
}

class _SukoonSwipeActionState extends State<SukoonSwipeAction> {
  /// Stable fallback key. Creating a [UniqueKey] in build (the old
  /// code) reset the [Dismissible] state on every rebuild, killing
  /// an in-progress swipe and snapping the row home mid-drag.
  final Key _fallbackKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    Widget panel(Color color, IconData icon, Alignment alignment) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: ShapeDecoration(
          color: color,
          shape: const SukoonPetalBorder(radius: 22, seedRadius: 10),
        ),
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Icon(icon, color: Colors.white, size: 24),
      );
    }

    return Dismissible(
      key: widget.dismissKey ?? _fallbackKey,
      direction: widget.onSwipeStart != null && widget.onSwipeEnd != null
          ? DismissDirection.horizontal
          : widget.onSwipeStart != null
          ? DismissDirection.startToEnd
          : widget.onSwipeEnd != null
          ? DismissDirection.endToStart
          : DismissDirection.none,
      background: panel(
        scheme.primary,
        widget.startIcon,
        context.isRtl ? Alignment.centerRight : Alignment.centerLeft,
      ),
      secondaryBackground: panel(
        scheme.error,
        widget.endIcon,
        context.isRtl ? Alignment.centerLeft : Alignment.centerRight,
      ),
      confirmDismiss: (DismissDirection direction) async {
        HapticFeedback.mediumImpact();
        if (direction == DismissDirection.startToEnd) {
          widget.onSwipeStart?.call();
        } else {
          widget.onSwipeEnd?.call();
        }
        return false; // Action handled by caller; row springs back.
      },
      child: widget.child,
    );
  }
}

/// Tasteful marquee ticker for announcements.
class SukoonMarquee extends StatefulWidget {
  const SukoonMarquee({
    super.key,
    required this.text,
    this.style,
    this.speed = 42,
  });

  /// Ticker text.
  final String text;

  /// Text style.
  final TextStyle? style;

  /// Pixels per second.
  final double speed;

  @override
  State<SukoonMarquee> createState() => _SukoonMarqueeState();
}

class _SukoonMarqueeState extends State<SukoonMarquee>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 10),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle style =
        widget.style ?? context.textTheme.labelLarge ?? const TextStyle();
    if (context.reduceMotion) {
      return Text(widget.text, style: style, overflow: TextOverflow.ellipsis);
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final TextPainter painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          maxLines: 1,
        )..layout();
        final double textWidth = painter.width + 64;
        return ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, _) {
              final double offset =
                  (_controller.value * widget.speed * 10) % textWidth;
              return Transform.translate(
                offset: Offset(context.isRtl ? offset : -offset, 0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < 4; i++) ...<Widget>[
                      Text(widget.text, style: style, maxLines: 1),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 26),
                        child: SukoonSeedDot(size: 6),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Rubber-band overscroll physics (iPhone-grade scroll feel) for lists.
class SukoonScrollPhysics extends BouncingScrollPhysics {
  const SukoonScrollPhysics({super.parent});

  @override
  SukoonScrollPhysics applyTo(ScrollPhysics? ancestor) =>
      SukoonScrollPhysics(parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    // Slightly stronger resistance at the edges than stock bouncing.
    if (!position.outOfRange) return offset;
    final double overscrollPastStart = math.max(
      position.minScrollExtent - position.pixels,
      0,
    );
    final double overscrollPastEnd = math.max(
      position.pixels - position.maxScrollExtent,
      0,
    );
    final double overscroll = math.max(overscrollPastStart, overscrollPastEnd);
    final bool easing =
        (overscrollPastStart > 0 && offset < 0) ||
        (overscrollPastEnd > 0 && offset > 0);
    final double friction = easing
        ? 0.52 * math.pow(1 - overscroll / position.viewportDimension, 2)
        : 0.52;
    return offset * friction.toDouble();
  }
}
