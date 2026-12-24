// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Motion Pack (v4): physics-feeling interactions in the Seed
// Bloom language — 3D tilt with specular shine, a swipe deck, parallax
// headers, staggered entrances, shared-axis / petal-morph page
// transitions and a magnetic button. Every piece honors
// reduced-motion (MediaQuery.disableAnimations) and mirrors correctly
// in Arabic RTL.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Tilt card
// ---------------------------------------------------------------------------

/// A card that tilts in 3D toward the pointer (drag or hover) with a
/// specular shine gradient that follows the light, then springs back
/// with Seed Bloom settle on release.
///
/// ```dart
/// SukoonTiltCard(
///   onTap: openDetails,
///   child: MyHeroCard(),
/// )
/// ```
///
/// The child should paint its own surface; the shine is clipped to
/// petal corners of [radius]. Reduced-motion disables the tilt.
class SukoonTiltCard extends StatefulWidget {
  const SukoonTiltCard({
    super.key,
    required this.child,
    this.onTap,
    this.maxTiltDegrees = 10,
    this.radius = SukoonRadius.lg,
    this.enableShine = true,
    this.semanticLabel,
  });

  /// Card content (paints its own background).
  final Widget child;

  /// Optional tap handler.
  final VoidCallback? onTap;

  /// Maximum tilt on each axis, in degrees.
  final double maxTiltDegrees;

  /// Petal corner radius used to clip the shine.
  final double radius;

  /// Draw the moving specular highlight.
  final bool enableShine;

  /// Screen-reader label when [onTap] is set.
  final String? semanticLabel;

  @override
  State<SukoonTiltCard> createState() => _SukoonTiltCardState();
}

class _SukoonTiltCardState extends State<SukoonTiltCard> {
  /// Normalized pointer position, -1..1 on each axis.
  Offset _target = Offset.zero;
  bool _active = false;

  void _update(Offset local, Size size) {
    if (context.reduceMotion || size.isEmpty) return;
    setState(() {
      _active = true;
      _target = Offset(
        ((local.dx / size.width) * 2 - 1).clamp(-1, 1),
        ((local.dy / size.height) * 2 - 1).clamp(-1, 1),
      );
    });
  }

  void _release() {
    if (!_active && _target == Offset.zero) return;
    setState(() {
      _active = false;
      _target = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double maxRad = widget.maxTiltDegrees * math.pi / 180;
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size size = constraints.biggest;
          return MouseRegion(
            onHover: (PointerHoverEvent e) => _update(e.localPosition, size),
            onExit: (_) => _release(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      widget.onTap!();
                    },
              onPanDown: (DragDownDetails d) => _update(d.localPosition, size),
              onPanUpdate: (DragUpdateDetails d) =>
                  _update(d.localPosition, size),
              onPanEnd: (_) => _release(),
              onPanCancel: _release,
              child: TweenAnimationBuilder<Offset>(
                tween: Tween<Offset>(end: _target),
                duration: context.reduceMotion
                    ? Duration.zero
                    : _active
                    ? const Duration(milliseconds: 90)
                    : SukoonMotion.settle,
                curve: _active ? Curves.easeOut : SukoonMotion.bloomCurve,
                builder: (BuildContext context, Offset tilt, Widget? child) {
                  final Matrix4 matrix = Matrix4.identity()
                    ..setEntry(3, 2, 0.0011)
                    ..rotateX(-tilt.dy * maxRad)
                    ..rotateY(tilt.dx * maxRad);
                  return Transform(
                    transform: matrix,
                    alignment: Alignment.center,
                    child: Stack(
                      children: <Widget>[
                        child!,
                        if (widget.enableShine)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ClipPath(
                                clipper: ShapeBorderClipper(
                                  shape: SukoonPetalBorder(
                                    radius: widget.radius,
                                    seedRadius: SukoonRadius.xs,
                                  ),
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: Alignment(tilt.dx, tilt.dy),
                                      radius: 1.15,
                                      colors: <Color>[
                                        Colors.white.withValues(
                                          alpha:
                                              0.20 * tilt.distance.clamp(0, 1),
                                        ),
                                        Colors.white.withValues(alpha: 0),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
                child: widget.child,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Swipe deck
// ---------------------------------------------------------------------------

/// Direction a [SukoonSwipeDeck] card was flung. Physical directions:
/// in RTL, [SukoonSwipeDirection.start] is still the reading-start
/// side — use [SukoonSwipeDeck.onSwipe] with the index and interpret
/// start/end in your own terms.
enum SukoonSwipeDirection { start, end }

/// Controls a [SukoonSwipeDeck] from outside (buttons, keyboard…).
class SukoonSwipeDeckController {
  _SukoonSwipeDeckState? _state;

  /// Fling the top card toward [direction] programmatically.
  void swipe(SukoonSwipeDirection direction) => _state?._fling(direction);

  /// Bring the previous card back.
  void undo() => _state?._undo();

  /// Restart the deck from the first card.
  void reset() => _state?._reset();

  /// Index of the current top card (0-based), or null before mount.
  int? get index => _state?._index;
}

/// Physics card stack: drag the top card (it rotates as it travels),
/// fling or drag past [threshold] to dismiss it, and the next card
/// blooms up into place. Dragging short of the threshold springs back.
///
/// ```dart
/// SukoonSwipeDeck(
///   itemCount: places.length,
///   itemBuilder: (context, i) => PlaceCard(places[i]),
///   onSwipe: (i, dir) => dir == SukoonSwipeDirection.end
///       ? save(places[i]) : skip(places[i]),
///   emptyBuilder: (context) => Text('انتهت البطاقات'),
/// )
/// ```
class SukoonSwipeDeck extends StatefulWidget {
  const SukoonSwipeDeck({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.onSwipe,
    this.onEmpty,
    this.emptyBuilder,
    this.controller,
    this.threshold = 110,
    this.visibleCount = 3,
    this.height = 420,
  });

  /// Number of cards in the deck.
  final int itemCount;

  /// Builds the card at [index].
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// Called after a card is dismissed, with its index and direction.
  final void Function(int index, SukoonSwipeDirection direction)? onSwipe;

  /// Called when the last card leaves the deck.
  final VoidCallback? onEmpty;

  /// Shown when the deck is exhausted.
  final WidgetBuilder? emptyBuilder;

  /// Optional external controller (swipe / undo / reset).
  final SukoonSwipeDeckController? controller;

  /// Horizontal drag distance (dp) that commits a dismissal.
  final double threshold;

  /// How many cards peek out behind the top one.
  final int visibleCount;

  /// Deck height.
  final double height;

  @override
  State<SukoonSwipeDeck> createState() => _SukoonSwipeDeckState();
}

class _SukoonSwipeDeckState extends State<SukoonSwipeDeck>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  Offset _drag = Offset.zero;
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: SukoonMotion.travel,
  );
  Offset _animFrom = Offset.zero;
  Offset _animTo = Offset.zero;
  SukoonSwipeDirection? _pendingDirection;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(SukoonSwipeDeck old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller?._state = null;
      widget.controller?._state = this;
    }
  }

  @override
  void dispose() {
    if (widget.controller?._state == this) widget.controller?._state = null;
    _anim.dispose();
    super.dispose();
  }

  bool get _isRtl => Directionality.of(context) == TextDirection.rtl;

  /// Physical sign of a logical direction (+1 = toward the right).
  double _sign(SukoonSwipeDirection direction) {
    final bool towardEnd = direction == SukoonSwipeDirection.end;
    if (_isRtl) return towardEnd ? -1 : 1;
    return towardEnd ? 1 : -1;
  }

  SukoonSwipeDirection _directionFor(double dx) {
    final bool physicalRight = dx > 0;
    if (_isRtl) {
      return physicalRight
          ? SukoonSwipeDirection.start
          : SukoonSwipeDirection.end;
    }
    return physicalRight
        ? SukoonSwipeDirection.end
        : SukoonSwipeDirection.start;
  }

  void _animateTo(Offset to, {SukoonSwipeDirection? dismissAs}) {
    _animFrom = _drag;
    _animTo = to;
    _pendingDirection = dismissAs;
    _busy = true;
    if (context.reduceMotion) {
      _drag = to;
      _finishAnimation();
      return;
    }
    _anim
      ..reset()
      ..forward().whenComplete(_finishAnimation);
  }

  void _finishAnimation() {
    if (!mounted) return;
    final SukoonSwipeDirection? direction = _pendingDirection;
    _pendingDirection = null;
    _busy = false;
    if (direction != null) {
      final int dismissed = _index;
      setState(() {
        _index++;
        _drag = Offset.zero;
      });
      HapticFeedback.mediumImpact();
      widget.onSwipe?.call(dismissed, direction);
      if (_index >= widget.itemCount) widget.onEmpty?.call();
    } else {
      setState(() => _drag = Offset.zero);
    }
  }

  void _fling(SukoonSwipeDirection direction) {
    if (_busy || _index >= widget.itemCount) return;
    final double width = MediaQuery.sizeOf(context).width;
    _animateTo(
      Offset(_sign(direction) * (width + 120), _drag.dy - 30),
      dismissAs: direction,
    );
  }

  void _undo() {
    if (_busy || _index == 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index--;
      _drag = Offset.zero;
    });
  }

  void _reset() {
    if (_busy) return;
    setState(() {
      _index = 0;
      _drag = Offset.zero;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_busy) return;
    final double velocity = details.velocity.pixelsPerSecond.dx;
    if (_drag.dx.abs() > widget.threshold || velocity.abs() > 650) {
      _fling(_directionFor(_drag.dx != 0 ? _drag.dx : velocity));
    } else {
      _animateTo(Offset.zero);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_index >= widget.itemCount) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child:
              widget.emptyBuilder?.call(context) ??
              Icon(
                Icons.check_circle_rounded,
                size: 44,
                color: context.colors.primary,
              ),
        ),
      );
    }
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _anim,
        builder: (BuildContext context, _) {
          final double t = _busy
              ? Curves.easeOutCubic.transform(_anim.value)
              : 0;
          final Offset topOffset = _busy
              ? Offset.lerp(_animFrom, _animTo, t)!
              : _drag;
          // How far the top card has travelled toward dismissal; the
          // cards behind bloom up proportionally.
          final double travel = (topOffset.dx.abs() / widget.threshold).clamp(
            0,
            1,
          );
          final List<Widget> cards = <Widget>[];
          final int last = math.min(
            widget.itemCount - 1,
            _index + widget.visibleCount - 1,
          );
          for (int i = last; i >= _index; i--) {
            final int depth = i - _index;
            if (depth == 0) {
              cards.add(
                Semantics(
                  label: 'بطاقة ${_index + 1} من ${widget.itemCount}',
                  hint: 'اسحب يمينًا أو يسارًا للتصنيف',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    // Horizontal only: a pan recognizer here stole the
                    // arena from any enclosing vertical scrollable.
                    onHorizontalDragUpdate: _busy
                        ? null
                        : (DragUpdateDetails d) => setState(
                            () => _drag = Offset(_drag.dx + d.delta.dx, 0),
                          ),
                    onHorizontalDragEnd: _busy ? null : _onPanEnd,
                    // Arena lost / pointer cancelled: never leave the
                    // top card stranded off-center.
                    onHorizontalDragCancel: _busy
                        ? null
                        : () => _animateTo(Offset.zero),
                    child: Transform.translate(
                      offset: topOffset,
                      child: Transform.rotate(
                        angle: topOffset.dx / 1400,
                        child: widget.itemBuilder(context, i),
                      ),
                    ),
                  ),
                ),
              );
            } else {
              final double scale =
                  1 - 0.045 * depth + 0.045 * travel * (depth == 1 ? 1 : 0.4);
              cards.add(
                IgnorePointer(
                  child: Transform.translate(
                    offset: Offset(0, 14.0 * depth * (1 - travel * 0.7)),
                    child: Transform.scale(
                      scale: scale,
                      alignment: Alignment.topCenter,
                      child: widget.itemBuilder(context, i),
                    ),
                  ),
                ),
              );
            }
          }
          return Stack(fit: StackFit.expand, children: cards);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Parallax header (sliver)
// ---------------------------------------------------------------------------

/// Parallax collapsing header for a [CustomScrollView]. The
/// [background] drifts at half scroll speed and scales gently on
/// overscroll; the title settles from hero size into the collapsed
/// bar over a stone scrim.
///
/// ```dart
/// CustomScrollView(slivers: [
///   SukoonParallaxHeader(
///     title: 'واحة سكون',
///     subtitle: '١٢ مكانًا هادئًا',
///     background: Image.asset('assets/oasis.jpg', fit: BoxFit.cover),
///   ),
///   SliverList(...),
/// ])
/// ```
///
/// For full control use [SukoonParallaxHeaderDelegate] directly with
/// [SliverPersistentHeader].
class SukoonParallaxHeader extends StatelessWidget {
  const SukoonParallaxHeader({
    super.key,
    required this.title,
    required this.background,
    this.subtitle,
    this.expandedHeight = 280,
    this.collapsedHeight = 76,
    this.pinned = true,
    this.leading,
    this.actions = const <Widget>[],
  });

  /// Header title.
  final String title;

  /// Background layer (image, gradient mesh, glass…), sized to fill.
  final Widget background;

  /// Optional line under the title (fades out as it collapses).
  final String? subtitle;

  /// Height when fully expanded.
  final double expandedHeight;

  /// Height when collapsed (plus the top safe-area inset).
  final double collapsedHeight;

  /// Keep the collapsed bar pinned.
  final bool pinned;

  /// Optional leading widget (e.g. a glass back button).
  final Widget? leading;

  /// Optional trailing actions.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SliverPersistentHeader(
      pinned: pinned,
      delegate: SukoonParallaxHeaderDelegate(
        title: title,
        subtitle: subtitle,
        background: background,
        expandedHeight: expandedHeight,
        collapsedHeight: collapsedHeight,
        topPadding: MediaQuery.paddingOf(context).top,
        leading: leading,
        actions: actions,
        reduceMotion: context.reduceMotion,
      ),
    );
  }
}

/// Delegate behind [SukoonParallaxHeader]; public so it can be used
/// with a bare [SliverPersistentHeader] when needed.
class SukoonParallaxHeaderDelegate extends SliverPersistentHeaderDelegate {
  const SukoonParallaxHeaderDelegate({
    required this.title,
    required this.background,
    this.subtitle,
    this.expandedHeight = 280,
    this.collapsedHeight = 76,
    this.topPadding = 0,
    this.leading,
    this.actions = const <Widget>[],
    this.reduceMotion = false,
  });

  /// Header title.
  final String title;

  /// Background layer, sized to fill.
  final Widget background;

  /// Optional subtitle.
  final String? subtitle;

  /// Expanded height.
  final double expandedHeight;

  /// Collapsed height (excluding [topPadding]).
  final double collapsedHeight;

  /// Top safe-area inset added to both extents.
  final double topPadding;

  /// Optional leading widget.
  final Widget? leading;

  /// Trailing actions.
  final List<Widget> actions;

  /// Disable parallax drift (reduced-motion).
  final bool reduceMotion;

  @override
  double get maxExtent => expandedHeight + topPadding;

  @override
  double get minExtent => collapsedHeight + topPadding;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final ColorScheme scheme = context.colors;
    final double range = math.max(1, maxExtent - minExtent);
    final double progress = (shrinkOffset / range).clamp(0, 1);
    final double parallax = reduceMotion ? 0 : shrinkOffset * 0.45;
    final double overscroll = shrinkOffset < 0 ? -shrinkOffset : 0;
    final double bgScale = 1 + (reduceMotion ? 0 : overscroll / 900);
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Transform.translate(
            offset: Offset(0, -parallax + overscroll * 0.4),
            child: Transform.scale(
              scale: bgScale,
              alignment: Alignment.topCenter,
              child: SizedBox(
                height: maxExtent + range * 0.45,
                child: background,
              ),
            ),
          ),
          // Stone scrim: light when expanded, solid bar when collapsed.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.black.withValues(alpha: 0.10 + 0.25 * progress),
                  Colors.black.withValues(alpha: 0.42),
                ],
              ),
            ),
          ),
          if (progress > 0.55)
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface.withValues(
                  alpha: ((progress - 0.55) / 0.45).clamp(0, 1) * 0.96,
                ),
              ),
            ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (leading != null) leading!,
                      const Spacer(),
                      ...actions,
                    ],
                  ),
                  const Spacer(),
                  Transform.translate(
                    offset: Offset(0, 10 * progress),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontSize: 30 - 9 * progress,
                        fontWeight: FontWeight.w800,
                        color: Color.lerp(
                          Colors.white,
                          scheme.onSurface,
                          ((progress - 0.55) / 0.45).clamp(0, 1),
                        ),
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    Opacity(
                      opacity: (1 - progress * 1.8).clamp(0, 1),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(SukoonParallaxHeaderDelegate old) {
    return title != old.title ||
        subtitle != old.subtitle ||
        background != old.background ||
        expandedHeight != old.expandedHeight ||
        collapsedHeight != old.collapsedHeight ||
        topPadding != old.topPadding ||
        leading != old.leading ||
        actions != old.actions ||
        reduceMotion != old.reduceMotion;
  }
}

// ---------------------------------------------------------------------------
// Staggered entrance
// ---------------------------------------------------------------------------

/// Index-based Seed Bloom entrance: the child fades, rises and unfolds
/// from its seed corner, delayed by [index] × [step] (capped so long
/// lists never feel stuck). Reduced-motion shows it instantly.
///
/// Wrap each list/grid item, or use [SukoonStaggeredListView] /
/// [SukoonStaggeredGridView] which do it for you.
class SukoonStaggeredEntrance extends StatefulWidget {
  const SukoonStaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.step = const Duration(milliseconds: 55),
    this.maxDelay = const Duration(milliseconds: 550),
  });

  /// Position in the list/grid; drives the delay.
  final int index;

  /// Item content.
  final Widget child;

  /// Extra delay per index step.
  final Duration step;

  /// Delay cap for large indices.
  final Duration maxDelay;

  @override
  State<SukoonStaggeredEntrance> createState() =>
      _SukoonStaggeredEntranceState();
}

class _SukoonStaggeredEntranceState extends State<SukoonStaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SukoonMotion.settle,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.reduceMotion) {
        _controller.value = 1;
        return;
      }
      final Duration delay = Duration(
        milliseconds: math.min(
          widget.step.inMilliseconds * widget.index,
          widget.maxDelay.inMilliseconds,
        ),
      );
      _timer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;
    final Animation<double> curved = CurvedAnimation(
      parent: _controller,
      curve: SukoonMotion.bloomCurve,
    );
    return AnimatedBuilder(
      animation: curved,
      builder: (BuildContext context, Widget? child) {
        final double t = curved.value;
        return Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - t.clamp(0, 1))),
            child: Transform.scale(
              scale: 0.95 + 0.05 * t,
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

/// A [ListView] whose items bloom in staggered by index.
class SukoonStaggeredListView extends StatelessWidget {
  const SukoonStaggeredListView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
    this.separatorBuilder,
  });

  /// Number of items.
  final int itemCount;

  /// Builds the item at [index] (entrance wrapper is added for you).
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// List padding.
  final EdgeInsetsGeometry? padding;

  /// Scroll physics.
  final ScrollPhysics? physics;

  /// Shrink-wrap the list.
  final bool shrinkWrap;

  /// Optional separator between items.
  final Widget Function(BuildContext context, int index)? separatorBuilder;

  @override
  Widget build(BuildContext context) {
    if (separatorBuilder != null) {
      return ListView.separated(
        padding: padding,
        physics: physics,
        shrinkWrap: shrinkWrap,
        itemCount: itemCount,
        separatorBuilder: separatorBuilder!,
        itemBuilder: (BuildContext context, int i) =>
            SukoonStaggeredEntrance(index: i, child: itemBuilder(context, i)),
      );
    }
    return ListView.builder(
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      itemBuilder: (BuildContext context, int i) =>
          SukoonStaggeredEntrance(index: i, child: itemBuilder(context, i)),
    );
  }
}

/// A [GridView] whose tiles bloom in staggered by index.
class SukoonStaggeredGridView extends StatelessWidget {
  const SukoonStaggeredGridView({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.gridDelegate,
    this.padding,
    this.physics,
    this.shrinkWrap = false,
  });

  /// Number of tiles.
  final int itemCount;

  /// Builds the tile at [index] (entrance wrapper is added for you).
  final Widget Function(BuildContext context, int index) itemBuilder;

  /// Grid layout delegate.
  final SliverGridDelegate gridDelegate;

  /// Grid padding.
  final EdgeInsetsGeometry? padding;

  /// Scroll physics.
  final ScrollPhysics? physics;

  /// Shrink-wrap the grid.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      physics: physics,
      shrinkWrap: shrinkWrap,
      itemCount: itemCount,
      gridDelegate: gridDelegate,
      itemBuilder: (BuildContext context, int i) =>
          SukoonStaggeredEntrance(index: i, child: itemBuilder(context, i)),
    );
  }
}

// ---------------------------------------------------------------------------
// Page transitions
// ---------------------------------------------------------------------------

/// Axis for [SukoonSharedAxisRoute].
enum SukoonSharedAxis { horizontal, vertical }

/// Shared-axis page transition: the incoming page slides a short way
/// along [axis] while fading through, and the outgoing page drifts
/// the opposite way. Horizontal is RTL-aware (forward = toward the
/// reading-end). Reduced-motion cuts straight to the page.
///
/// ```dart
/// Navigator.push(context, SukoonSharedAxisRoute(page: DetailsPage()));
/// ```
class SukoonSharedAxisRoute<T> extends PageRouteBuilder<T> {
  SukoonSharedAxisRoute({
    required Widget page,
    this.axis = SukoonSharedAxis.horizontal,
    super.settings,
  }) : super(
         transitionDuration: SukoonMotion.travel,
         reverseTransitionDuration: SukoonMotion.travel,
         pageBuilder: (
           BuildContext context,
           Animation<double> animation,
           Animation<double> secondary,
         ) => page,
         transitionsBuilder:
             (
               BuildContext context,
               Animation<double> animation,
               Animation<double> secondary,
               Widget child,
             ) {
               if (MediaQuery.disableAnimationsOf(context)) return child;
               final bool rtl = Directionality.of(context) == TextDirection.rtl;
               final double sign = rtl ? -1 : 1;
               final Animation<double> curved = CurvedAnimation(
                 parent: animation,
                 curve: SukoonMotion.travelCurve,
                 reverseCurve: SukoonMotion.travelCurve,
               );
               final Offset begin = axis == SukoonSharedAxis.horizontal
                   ? Offset(0.07 * sign, 0)
                   : const Offset(0, 0.05);
               return FadeTransition(
                 opacity: CurvedAnimation(
                   parent: animation,
                   curve: const Interval(0.15, 1),
                 ),
                 child: SlideTransition(
                   position: Tween<Offset>(
                     begin: begin,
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

  /// Slide axis.
  final SukoonSharedAxis axis;
}

/// Petal-morph page transition: the new page unfolds from its seed
/// corner (bottom-start, mirrored in RTL) inside an expanding petal
/// clip, fading in as it blooms. Sukoon's signature navigation for
/// hero moments. Reduced-motion cuts straight to the page.
class SukoonPetalMorphRoute<T> extends PageRouteBuilder<T> {
  SukoonPetalMorphRoute({required Widget page, super.settings})
    : super(
        transitionDuration: SukoonMotion.settle,
        reverseTransitionDuration: SukoonMotion.travel,
        pageBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) => page,
        transitionsBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondary,
              Widget child,
            ) {
              if (MediaQuery.disableAnimationsOf(context)) return child;
              final bool rtl = Directionality.of(context) == TextDirection.rtl;
              final Animation<double> curved = CurvedAnimation(
                parent: animation,
                curve: SukoonMotion.bloomCurve,
                reverseCurve: SukoonMotion.travelCurve,
              );
              return AnimatedBuilder(
                animation: curved,
                builder: (BuildContext context, Widget? child) {
                  final double t = curved.value.clamp(0, 1);
                  return Opacity(
                    opacity: (0.25 + 0.75 * t).clamp(0, 1),
                    child: ClipPath(
                      clipper: _PetalMorphClipper(progress: t, rtl: rtl),
                      child: Transform.scale(
                        scale: 0.97 + 0.03 * t,
                        alignment: rtl
                            ? Alignment.bottomRight
                            : Alignment.bottomLeft,
                        child: child,
                      ),
                    ),
                  );
                },
                child: child,
              );
            },
      );
}

class _PetalMorphClipper extends CustomClipper<Path> {
  const _PetalMorphClipper({required this.progress, required this.rtl});

  final double progress;
  final bool rtl;

  @override
  Path getClip(Size size) {
    if (progress >= 1) return Path()..addRect(Offset.zero & size);
    // A rounded rect growing out of the seed corner; its far corners
    // stay generously round (petal) until it covers the screen.
    final double w = size.width * (0.12 + 0.88 * progress);
    final double h = size.height * (0.10 + 0.90 * progress);
    final Rect rect = rtl
        ? Rect.fromLTWH(size.width - w, size.height - h, w, h)
        : Rect.fromLTWH(0, size.height - h, w, h);
    final double r = (1 - progress) * 140 + 8;
    return Path()..addRRect(
      RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(rtl ? r : r * 0.9),
        topRight: Radius.circular(rtl ? r * 0.9 : r),
        bottomRight: Radius.circular(rtl ? 14 : r),
        bottomLeft: Radius.circular(rtl ? r : 14),
      ),
    );
  }

  @override
  bool shouldReclip(_PetalMorphClipper old) =>
      old.progress != progress || old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Magnetic button
// ---------------------------------------------------------------------------

/// A button that leans toward the pointer: within [radius] the child
/// translates a fraction of the way to the cursor/finger (hover on
/// desktop, press-drag on touch) and springs back with Seed Bloom
/// settle when the pointer leaves or lifts. Best for hero CTAs; on
/// touch it only follows while pressed, so it never fights scrolling
/// until the finger is already down on it.
///
/// ```dart
/// SukoonMagneticButton(
///   onTap: start,
///   child: FilledButton(onPressed: start, child: Text('ابدأ')),
/// )
/// ```
///
/// Note: if the child is itself a button, give the tap to one of them
/// (usually this wrapper) to avoid double handling.
class SukoonMagneticButton extends StatefulWidget {
  const SukoonMagneticButton({
    super.key,
    required this.child,
    this.onTap,
    this.radius = 96,
    this.strength = 0.38,
    this.maxOffset = 16,
    this.semanticLabel,
  });

  /// Button content.
  final Widget child;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Pointer distance (dp from center) within which magnetism acts.
  final double radius;

  /// Fraction of the pointer offset the child follows (0..1).
  final double strength;

  /// Maximum translation on each axis.
  final double maxOffset;

  /// Screen-reader label.
  final String? semanticLabel;

  @override
  State<SukoonMagneticButton> createState() => _SukoonMagneticButtonState();
}

class _SukoonMagneticButtonState extends State<SukoonMagneticButton> {
  final GlobalKey _key = GlobalKey();
  Offset _target = Offset.zero;
  bool _engaged = false;

  /// Offset currently painted by the tween, recorded by its builder.
  /// The child's render box moves with the magnetic translation, so
  /// measuring the pointer against the painted center feeds back on
  /// itself (the closer it leans, the weaker the pull, then jitter).
  /// Subtracting the painted offset recovers the home center.
  Offset _painted = Offset.zero;

  void _attract(Offset globalPointer) {
    if (context.reduceMotion) return;
    final RenderObject? render = _key.currentContext?.findRenderObject();
    if (render is! RenderBox || !render.hasSize) return;
    final Offset center =
        render.localToGlobal(render.size.center(Offset.zero)) - _painted;
    final Offset delta = globalPointer - center;
    final double distance = delta.distance;
    if (distance > widget.radius) {
      _release();
      return;
    }
    // Ease the pull as the pointer nears the edge of the field.
    final double falloff = 1 - (distance / widget.radius) * 0.45;
    setState(() {
      _engaged = true;
      _target = Offset(
        (delta.dx * widget.strength * falloff).clamp(
          -widget.maxOffset,
          widget.maxOffset,
        ),
        (delta.dy * widget.strength * falloff).clamp(
          -widget.maxOffset,
          widget.maxOffset,
        ),
      );
    });
  }

  void _release() {
    if (!_engaged && _target == Offset.zero) return;
    setState(() {
      _engaged = false;
      _target = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: MouseRegion(
        onHover: (PointerHoverEvent e) => _attract(e.position),
        onExit: (_) => _release(),
        child: Listener(
          onPointerDown: (PointerDownEvent e) => _attract(e.position),
          onPointerMove: (PointerMoveEvent e) => _attract(e.position),
          onPointerUp: (_) => _release(),
          onPointerCancel: (_) => _release(),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    widget.onTap!();
                  },
            child: TweenAnimationBuilder<Offset>(
              tween: Tween<Offset>(end: _target),
              duration: context.reduceMotion
                  ? Duration.zero
                  : _engaged
                  ? const Duration(milliseconds: 110)
                  : SukoonMotion.settle,
              curve: _engaged ? Curves.easeOut : SukoonMotion.bloomCurve,
              builder: (BuildContext context, Offset offset, Widget? child) {
                _painted = offset;
                return Transform.translate(offset: offset, child: child);
              },
              child: KeyedSubtree(key: _key, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
