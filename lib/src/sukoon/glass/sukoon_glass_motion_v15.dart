// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon Glass motion polish (v15): shared-element morphs, calm page
/// transitions, gentle dock magnification and staggered glass entrances.
///
/// Everything here is deliberately quiet: short distances, soft springs,
/// no bounce overshoot theatrics and no glow. Reduced-motion settings
/// (MediaQuery.disableAnimations) collapse every effect to a plain fade.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Motion tokens for the glass identity. One source of truth so every
/// surface moves like it belongs to the same calm system.
abstract final class SukoonGlassMotion {
  /// Island morph / shared element duration.
  static const Duration morph = Duration(milliseconds: 420);

  /// Page transition duration.
  static const Duration page = Duration(milliseconds: 380);

  /// Entrance stagger step between siblings.
  static const Duration staggerStep = Duration(milliseconds: 55);

  /// The calm curve: fast settle, no overshoot.
  static const Curve calm = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Spring for island size morphs (slightly under-damped, still calm).
  static const SpringDescription islandSpring = SpringDescription(
    mass: 1,
    stiffness: 210,
    damping: 26,
  );

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Shared-element wrapper: tag two glass surfaces on different routes and
/// Flutter morphs between them. The flight shuttle keeps the petal shape
/// by simply flying the destination surface.
class SukoonGlassShared extends StatelessWidget {
  const SukoonGlassShared({super.key, required this.tag, required this.child});

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (SukoonGlassMotion.reduced(context)) return child;
    return Hero(
      tag: tag,
      flightShuttleBuilder: (_, _, _, _, toContext) => toContext.widget,
      child: child,
    );
  }
}

/// Calm page morph route: incoming page fades + rises 14px + scales from
/// 0.985 while the backdrop stays put, like a glass sheet settling.
class SukoonGlassPageRoute<T> extends PageRouteBuilder<T> {
  SukoonGlassPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: SukoonGlassMotion.page,
        reverseTransitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animation, _, child) {
          if (SukoonGlassMotion.reduced(context)) {
            return FadeTransition(opacity: animation, child: child);
          }
          final curved = CurvedAnimation(
            parent: animation,
            curve: SukoonGlassMotion.calm,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.022),
                end: Offset.zero,
              ).animate(curved),
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
                child: child,
              ),
            ),
          );
        },
      );
}

/// Staggered entrance for a column of glass cards: each child fades and
/// rises in turn. Index-based delay, capped so long lists stay snappy.
class SukoonGlassStagger extends StatefulWidget {
  const SukoonGlassStagger({
    super.key,
    required this.children,
    this.spacing = 12,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final double spacing;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  State<SukoonGlassStagger> createState() => _SukoonGlassStaggerState();
}

class _SukoonGlassStaggerState extends State<SukoonGlassStagger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds:
          420 + SukoonGlassMotion.staggerStep.inMilliseconds *
              math.min(widget.children.length, 10),
    ),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (SukoonGlassMotion.reduced(context)) {
      return Column(
        crossAxisAlignment: widget.crossAxisAlignment,
        children: [
          for (int i = 0; i < widget.children.length; i++) ...[
            if (i > 0) SizedBox(height: widget.spacing),
            widget.children[i],
          ],
        ],
      );
    }
    return Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      children: [
        for (int i = 0; i < widget.children.length; i++) ...[
          if (i > 0) SizedBox(height: widget.spacing),
          _StaggerItem(
            controller: _controller,
            index: i,
            total: widget.children.length,
            child: widget.children[i],
          ),
        ],
      ],
    );
  }
}

class _StaggerItem extends StatelessWidget {
  const _StaggerItem({
    required this.controller,
    required this.index,
    required this.total,
    required this.child,
  });

  final AnimationController controller;
  final int index;
  final int total;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double start = (index * 0.07).clamp(0.0, 0.6);
    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(start, math.min(start + 0.55, 1.0),
          curve: SukoonGlassMotion.calm),
    );
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(
        opacity: animation.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - animation.value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Calm dock magnification: items near the pointer grow gently (max
/// 1.18x) with a soft falloff — macOS-dock behaviour, Sukoon-quiet.
class SukoonGlassMagnifyDock extends StatefulWidget {
  const SukoonGlassMagnifyDock({
    super.key,
    required this.children,
    this.maxScale = 1.18,
    this.spacing = 6,
  });

  final List<Widget> children;
  final double maxScale;
  final double spacing;

  @override
  State<SukoonGlassMagnifyDock> createState() =>
      _SukoonGlassMagnifyDockState();
}

class _SukoonGlassMagnifyDockState extends State<SukoonGlassMagnifyDock> {
  double? _hoverX;
  final List<GlobalKey> _keys = [];

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.children.length) {
      _keys.add(GlobalKey());
    }
    final bool reduced = SukoonGlassMotion.reduced(context);
    return MouseRegion(
      onHover: reduced
          ? null
          : (event) => setState(() => _hoverX = event.localPosition.dx),
      onExit: (_) => setState(() => _hoverX = null),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < widget.children.length; i++) ...[
            if (i > 0) SizedBox(width: widget.spacing),
            AnimatedScale(
              key: _keys[i],
              scale: _scaleFor(i),
              duration: const Duration(milliseconds: 160),
              curve: SukoonGlassMotion.calm,
              alignment: Alignment.bottomCenter,
              child: widget.children[i],
            ),
          ],
        ],
      ),
    );
  }

  double _scaleFor(int index) {
    final hover = _hoverX;
    if (hover == null) return 1;
    final box = _keys[index].currentContext?.findRenderObject() as RenderBox?;
    final dockBox = context.findRenderObject() as RenderBox?;
    if (box == null || dockBox == null || !box.hasSize) return 1;
    final center = box.localToGlobal(
      Offset(box.size.width / 2, 0),
      ancestor: dockBox,
    );
    final distance = (hover - center.dx).abs();
    final falloff = math.exp(-(distance * distance) / (2 * 52 * 52));
    return 1 + (widget.maxScale - 1) * falloff;
  }
}

/// Press feedback for glass: a 0.97 settle with spring return. Transform
/// only — the surface never moves out of its layout slot.
class SukoonGlassPressable extends StatefulWidget {
  const SukoonGlassPressable({
    super.key,
    required this.child,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<SukoonGlassPressable> createState() => _SukoonGlassPressableState();
}

class _SukoonGlassPressableState extends State<SukoonGlassPressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool reduced = SukoonGlassMotion.reduced(context);
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: (_down && !reduced) ? 0.97 : 1,
          duration: const Duration(milliseconds: 140),
          curve: SukoonGlassMotion.calm,
          child: widget.child,
        ),
      ),
    );
  }
}
