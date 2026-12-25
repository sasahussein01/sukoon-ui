// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v20 — the travelling element, across all screens.
///
/// v19's [SukoonTravelingGlassElement] morphed one piece of glass
/// between island, widget and lock card. v20 takes it the whole way:
/// **island pill → card in the body → full page**, in place, as an
/// overlay — Hero-like continuity without a route push, so the eye
/// never loses the element and the page underneath never rebuilds.
///
/// * [SukoonTravelingStage] — the three anchors.
/// * [SukoonTravelingControllerV20] — `goTo` / `next` / `previous`.
/// * [SukoonTravelingElementV20] — the element itself: position,
///   size, petal radius, blur, frost tint and content all interpolate
///   together under the calm island spring; content cross-fades at
///   the midpoint so text never stretches.
/// * [SukoonTravelingScaffold] — a demo-able scaffold with content
///   slots per stage, a calm backdrop, and Arabic stage controls.
///
/// Reduced motion (`MediaQuery.disableAnimations`, or an explicit
/// override) collapses every trip to an instant, quiet cut.
/// Identity as always: frosted calm, black island, petal corner,
/// one gold seed, **no glow**. Arabic-first, full RTL.
library;

import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart' show Icons, Scaffold;
import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_motion_v15.dart' show SukoonGlassMotion;
import '../glass/sukoon_glass_tokens.dart';
import '../glass/sukoon_island_v5.dart' show SukoonIslandSpringCurve;
import '../v19/sukoon_glass_motion_v19.dart'
    show SukoonGlassMorphGeometry, SukoonGlassMorphStage;

// ---------------------------------------------------------------------------
// Stages
// ---------------------------------------------------------------------------

/// The three anchors a travelling element moves between.
enum SukoonTravelingStage {
  /// Compact matte-black pill pinned to the top.
  island,

  /// Frosted card resting in the body of the screen.
  card,

  /// The element opened into the full page.
  page;

  String get labelAr => switch (this) {
    SukoonTravelingStage.island => 'الجزيرة',
    SukoonTravelingStage.card => 'البطاقة',
    SukoonTravelingStage.page => 'الصفحة',
  };

  String get descriptionAr => switch (this) {
    SukoonTravelingStage.island => 'حبة سوداء هادئة أعلى الشاشة',
    SukoonTravelingStage.card => 'بطاقة زجاجية في جسم الشاشة',
    SukoonTravelingStage.page => 'العنصر نفسه مفتوحًا كصفحة كاملة',
  };

  /// The v19 morph stage this anchor corresponds to, where one
  /// exists (the full page is new in v20 and maps to the lock card's
  /// frost).
  SukoonGlassMorphStage get morphStage => switch (this) {
    SukoonTravelingStage.island => SukoonGlassMorphStage.island,
    SukoonTravelingStage.card => SukoonGlassMorphStage.widget,
    SukoonTravelingStage.page => SukoonGlassMorphStage.lockCard,
  };

  /// Next anchor, or null at the full page (no wrap — a page is a
  /// destination, not a loop).
  SukoonTravelingStage? get nextOrNull =>
      index + 1 < values.length ? values[index + 1] : null;

  /// Previous anchor, or null at the island.
  SukoonTravelingStage? get previousOrNull =>
      index > 0 ? values[index - 1] : null;

  /// Next anchor, wrapping page → island (tap-to-cycle).
  SukoonTravelingStage get cycleNext => values[(index + 1) % values.length];
}

// ---------------------------------------------------------------------------
// Geometry
// ---------------------------------------------------------------------------

/// Where the element sits and what its glass looks like at one
/// anchor, plus the interpolation between anchors.
///
/// Pure value type — [lerp] is deterministic and unit-testable.
/// Island and card geometries are borrowed from v19's
/// [SukoonGlassMorphGeometry.forStage]; the page anchor stretches to
/// the viewport with square corners and a deep olive-night frost.
@immutable
class SukoonTravelingGeometryV20 {
  const SukoonTravelingGeometryV20({
    required this.size,
    required this.alignment,
    required this.radius,
    required this.blur,
    required this.tintOpacity,
    required this.tintColor,
    required this.dark,
    required this.seedSize,
  });

  final Size size;

  /// Anchor position inside the stage viewport (-1..1 both axes).
  final Alignment alignment;

  /// Petal corner radius (seed corner derives from it); 0 on the page.
  final double radius;

  /// Backdrop blur sigma; 0 on the solid black island.
  final double blur;

  /// Frost fill alpha over [tintColor].
  final double tintOpacity;
  final Color tintColor;

  /// Whether ink on this surface should be light.
  final bool dark;

  /// Gold seed size — it grows slightly as the element does.
  final double seedSize;

  /// Resting geometry for [stage] inside [viewport].
  factory SukoonTravelingGeometryV20.forStage(
    SukoonTravelingStage stage, {
    required Size viewport,
  }) {
    switch (stage) {
      case SukoonTravelingStage.island:
        final SukoonGlassMorphGeometry g = SukoonGlassMorphGeometry.forStage(
          SukoonGlassMorphStage.island,
          maxWidth: viewport.width - 32,
        );
        return SukoonTravelingGeometryV20(
          size: g.size,
          alignment: const Alignment(0, -0.94),
          radius: g.radius,
          blur: g.blur,
          tintOpacity: g.tintOpacity,
          tintColor: g.tintColor,
          dark: g.dark,
          seedSize: g.seedSize,
        );
      case SukoonTravelingStage.card:
        final SukoonGlassMorphGeometry g = SukoonGlassMorphGeometry.forStage(
          SukoonGlassMorphStage.widget,
          maxWidth: viewport.width - 32,
        );
        return SukoonTravelingGeometryV20(
          size: Size(g.size.width, g.size.height + 44),
          alignment: const Alignment(0, -0.08),
          radius: g.radius + 4,
          blur: g.blur,
          tintOpacity: g.tintOpacity,
          tintColor: g.tintColor,
          dark: g.dark,
          seedSize: g.seedSize,
        );
      case SukoonTravelingStage.page:
        return SukoonTravelingGeometryV20(
          size: viewport,
          alignment: Alignment.center,
          radius: 0,
          blur: 18,
          tintOpacity: 0.92,
          tintColor: const Color(0xFF20261C),
          dark: true,
          seedSize: 9,
        );
    }
  }

  /// Interpolates [a] → [b] at [t]. Spring overshoot outside 0–1 is
  /// honoured for size/radius/position within a small calm bound and
  /// clamped for blur/tint/seed, mirroring v19.
  static SukoonTravelingGeometryV20 lerp(
    SukoonTravelingGeometryV20 a,
    SukoonTravelingGeometryV20 b,
    double t,
  ) {
    final double springT = t.clamp(-0.03, 1.03);
    final double calmT = t.clamp(0.0, 1.0);
    return SukoonTravelingGeometryV20(
      size: Size(
        lerpDouble(a.size.width, b.size.width, springT)!,
        lerpDouble(a.size.height, b.size.height, springT)!,
      ),
      alignment: Alignment.lerp(a.alignment, b.alignment, springT)!,
      radius: lerpDouble(a.radius, b.radius, springT)!.clamp(0, 99),
      blur: lerpDouble(a.blur, b.blur, calmT)!,
      tintOpacity: lerpDouble(a.tintOpacity, b.tintOpacity, calmT)!,
      tintColor: Color.lerp(a.tintColor, b.tintColor, calmT)!,
      dark: calmT < 0.5 ? a.dark : b.dark,
      seedSize: lerpDouble(a.seedSize, b.seedSize, calmT)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonTravelingGeometryV20 &&
      other.size == size &&
      other.alignment == alignment &&
      other.radius == radius &&
      other.blur == blur &&
      other.tintOpacity == tintOpacity &&
      other.tintColor == tintColor &&
      other.dark == dark &&
      other.seedSize == seedSize;

  @override
  int get hashCode => Object.hash(
    size,
    alignment,
    radius,
    blur,
    tintOpacity,
    tintColor,
    dark,
    seedSize,
  );

  @override
  String toString() =>
      'SukoonTravelingGeometryV20($size @ $alignment, r=$radius, '
      'blur=$blur, dark=$dark)';
}

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

/// Holds which anchor the travelling element is at (or heading to).
///
/// Drive it from app state — a notification arrives →
/// `goTo(SukoonTravelingStage.card)`, the user opens it →
/// `goTo(SukoonTravelingStage.page)` — or let taps call [cycle].
/// [next] / [previous] clamp at the ends; they never wrap.
class SukoonTravelingControllerV20 extends ChangeNotifier {
  SukoonTravelingControllerV20({
    SukoonTravelingStage initialStage = SukoonTravelingStage.island,
  }) : _stage = initialStage,
       _previousStage = initialStage;

  SukoonTravelingStage _stage;
  SukoonTravelingStage _previousStage;
  bool _isAnimating = false;

  /// Current (or target) anchor.
  SukoonTravelingStage get stage => _stage;

  /// Anchor the current/last trip started from.
  SukoonTravelingStage get previousStage => _previousStage;

  /// True while a listening element reports a trip in flight.
  bool get isAnimating => _isAnimating;

  bool get canGoNext => _stage.nextOrNull != null;
  bool get canGoPrevious => _stage.previousOrNull != null;

  void goTo(SukoonTravelingStage stage) {
    if (stage == _stage) return;
    _previousStage = _stage;
    _stage = stage;
    notifyListeners();
  }

  /// island → card → page; a no-op on the page.
  void next() {
    final SukoonTravelingStage? target = _stage.nextOrNull;
    if (target != null) goTo(target);
  }

  /// page → card → island; a no-op on the island.
  void previous() {
    final SukoonTravelingStage? target = _stage.previousOrNull;
    if (target != null) goTo(target);
  }

  /// island → card → page → island… (tap behaviour).
  void cycle() => goTo(_stage.cycleNext);

  void reset() => goTo(SukoonTravelingStage.island);

  /// Called by the element widget; not part of the app-facing API.
  void reportAnimating(bool animating) {
    if (_isAnimating == animating) return;
    _isAnimating = animating;
    notifyListeners();
  }
}

// ---------------------------------------------------------------------------
// Element
// ---------------------------------------------------------------------------

/// Builds the element's content for one anchor. The content is laid
/// out at that anchor's resting size and cross-faded mid-trip, so
/// builders should design for the resting size, not the flight.
typedef SukoonTravelingContentBuilder = Widget Function(
  BuildContext context,
  SukoonTravelingStage stage,
);

/// One glass element travelling island → card → full page, in place.
///
/// Fills its parent (give it a bounded area — a screen body, a demo
/// frame) and positions itself at the current anchor inside that
/// area, overlaying whatever is beneath. Tap cycles to the next
/// anchor (page wraps back to the island); disable with
/// [tapToCycle]. Per-anchor content comes from [islandBuilder] /
/// [cardBuilder] / [pageBuilder], falling back to [contentBuilder],
/// then to a calm built-in layout from [title] / [subtitle] /
/// [valueText].
class SukoonTravelingElementV20 extends StatefulWidget {
  const SukoonTravelingElementV20({
    super.key,
    this.controller,
    this.initialStage = SukoonTravelingStage.island,
    this.title = 'يُشغَّل الآن',
    this.subtitle = 'قائمة المساء الهادئة',
    this.valueText = '٠٣:٢٤',
    this.icon,
    this.emoji,
    this.accent = SukoonGlassColors.goldSoft,
    this.progress,
    this.contentBuilder,
    this.islandBuilder,
    this.cardBuilder,
    this.pageBuilder,
    this.duration = const Duration(milliseconds: 640),
    this.tapToCycle = true,
    this.reducedMotion,
    this.onStageChanged,
  }) : assert(progress == null || (progress >= 0 && progress <= 1));

  /// External controller; an internal one is created when omitted.
  final SukoonTravelingControllerV20? controller;
  final SukoonTravelingStage initialStage;
  final String title;
  final String subtitle;

  /// Trailing / hero value: «٠٣:٢٤», «١٢ د», «بوابة ٤»…
  final String valueText;
  final IconData? icon;
  final String? emoji;
  final Color accent;

  /// 0–1 progress shown on card and page stages.
  final double? progress;

  /// Content for every anchor (per-anchor builders win).
  final SukoonTravelingContentBuilder? contentBuilder;
  final SukoonTravelingContentBuilder? islandBuilder;
  final SukoonTravelingContentBuilder? cardBuilder;
  final SukoonTravelingContentBuilder? pageBuilder;

  final Duration duration;
  final bool tapToCycle;

  /// Overrides `MediaQuery.disableAnimations` when set.
  final bool? reducedMotion;
  final ValueChanged<SukoonTravelingStage>? onStageChanged;

  @override
  State<SukoonTravelingElementV20> createState() =>
      _SukoonTravelingElementV20State();
}

class _SukoonTravelingElementV20State extends State<SukoonTravelingElementV20>
    with SingleTickerProviderStateMixin {
  late SukoonTravelingControllerV20 _controller;
  bool _ownsController = false;
  late final AnimationController _anim;
  SukoonTravelingGeometryV20? _from;
  SukoonTravelingStage _contentFrom = SukoonTravelingStage.island;
  SukoonTravelingStage? _handledStage;
  bool _reduced = false;
  Size _viewport = Size.zero;

  SukoonTravelingGeometryV20 _geometryFor(SukoonTravelingStage stage) =>
      SukoonTravelingGeometryV20.forStage(stage, viewport: _viewport);

  SukoonTravelingGeometryV20 _currentGeometry(
    SukoonTravelingGeometryV20 from,
    SukoonTravelingGeometryV20 to,
  ) {
    final double t = const SukoonIslandSpringCurve().transform(
      _anim.value.clamp(0.0, 1.0),
    );
    return SukoonTravelingGeometryV20.lerp(from, to, t);
  }

  @override
  void initState() {
    super.initState();
    _attachController();
    _anim = AnimationController(vsync: this, duration: widget.duration)
      ..value = 1
      ..addStatusListener(_onAnimStatus);
    _contentFrom = _controller.stage;
    _handledStage = _controller.stage;
  }

  void _attachController() {
    _controller =
        widget.controller ??
        SukoonTravelingControllerV20(initialStage: widget.initialStage);
    _ownsController = widget.controller == null;
    _controller.addListener(_onStageChanged);
  }

  @override
  void didUpdateWidget(SukoonTravelingElementV20 oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_onStageChanged);
      if (_ownsController) _controller.dispose();
      _attachController();
      _from = null;
      _contentFrom = _controller.stage;
      _handledStage = _controller.stage;
      _anim.value = 1;
    }
    if (oldWidget.duration != widget.duration) {
      _anim.duration = widget.duration;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced =
        widget.reducedMotion ??
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false) ||
            SukoonGlassMotion.reduced(context);
  }

  void _onAnimStatus(AnimationStatus status) {
    _controller.reportAnimating(
      status == AnimationStatus.forward || status == AnimationStatus.reverse,
    );
  }

  void _onStageChanged() {
    if (!mounted) return;
    final SukoonTravelingStage target = _controller.stage;
    // reportAnimating() also notifies; only a real stage change travels.
    if (target == _handledStage) return;
    // Snapshot wherever we are — interrupting mid-flight stays smooth.
    if (_viewport != Size.zero) {
      final SukoonTravelingGeometryV20 rest = _geometryFor(
        _controller.previousStage,
      );
      _from = _currentGeometry(_from ?? rest, rest);
      // The snapshot above is only exact at rest; mid-flight the
      // build below re-derives from the stored _from of the last leg.
      if (_anim.isAnimating && _lastFrom != null && _lastTo != null) {
        _from = _currentGeometry(_lastFrom!, _lastTo!);
      }
    }
    _contentFrom = _anim.value < 0.5 ? _contentFrom : _controller.previousStage;
    _handledStage = target;
    widget.onStageChanged?.call(target);
    if (_reduced || widget.duration == Duration.zero) {
      _anim.value = 1;
      _from = null;
      _lastFrom = null;
      _lastTo = null;
      _contentFrom = target;
      _controller.reportAnimating(false);
      setState(() {});
      return;
    }
    _anim.forward(from: 0);
    setState(() {});
  }

  SukoonTravelingGeometryV20? _lastFrom;
  SukoonTravelingGeometryV20? _lastTo;

  @override
  void dispose() {
    _controller.removeListener(_onStageChanged);
    if (_ownsController) _controller.dispose();
    _anim.dispose();
    super.dispose();
  }

  SukoonTravelingContentBuilder? _builderFor(SukoonTravelingStage stage) {
    return switch (stage) {
          SukoonTravelingStage.island => widget.islandBuilder,
          SukoonTravelingStage.card => widget.cardBuilder,
          SukoonTravelingStage.page => widget.pageBuilder,
        } ??
        widget.contentBuilder;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonTravelingStage stage = _controller.stage;
    return Semantics(
      button: widget.tapToCycle,
      label:
          'عنصر زجاجي متنقّل — ${stage.labelAr}: ${widget.title}'
          '${widget.tapToCycle ? '، اضغط للانتقال إلى ${stage.cycleNext.labelAr}' : ''}',
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          _viewport = Size(
            constraints.maxWidth.isFinite ? constraints.maxWidth : 390,
            constraints.maxHeight.isFinite ? constraints.maxHeight : 700,
          );
          return AnimatedBuilder(
            animation: _anim,
            builder: (BuildContext context, Widget? _) {
              final SukoonTravelingGeometryV20 to = _geometryFor(stage);
              final SukoonTravelingGeometryV20 from =
                  _from ?? _geometryFor(_contentFrom);
              _lastFrom = from;
              _lastTo = to;
              final SukoonTravelingGeometryV20 g = _anim.value >= 1
                  ? to
                  : _currentGeometry(from, to);
              final double rawT = _anim.value.clamp(0.0, 1.0);
              final bool showTarget = rawT >= 0.5;
              final SukoonTravelingStage contentStage = showTarget
                  ? stage
                  : _contentFrom;
              final double contentOpacity = _reduced
                  ? 1
                  : (showTarget
                        ? ((rawT - 0.5) * 2).clamp(0.0, 1.0)
                        : (1 - rawT * 2).clamp(0.0, 1.0));
              final BorderRadius radius = g.radius <= 0.5
                  ? BorderRadius.zero
                  : sukoonGlassPetalRadius(
                      g.radius,
                      Directionality.of(context),
                    );
              final Color ink = sukoonGlassInk(g.dark);
              final Size restSize = _geometryFor(contentStage).size;
              final SukoonTravelingContentBuilder? builder = _builderFor(
                contentStage,
              );

              Widget surface = Container(
                width: g.size.width,
                height: g.size.height,
                decoration: BoxDecoration(
                  color: g.tintColor.withValues(alpha: g.tintOpacity),
                  borderRadius: radius,
                  border: g.radius <= 0.5
                      ? null
                      : Border.all(
                          color:
                              (g.dark
                                      ? const Color(0xFFFFFFFF)
                                      : const Color(0xFF000000))
                                  .withValues(alpha: g.dark ? 0.14 : 0.07),
                        ),
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: Opacity(
                        opacity: contentOpacity == 0 ? 0.001 : contentOpacity,
                        // Content is laid out at its anchor's resting
                        // size and scaled while the geometry catches
                        // up, so text never overflows mid-flight.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: restSize.width,
                            height: restSize.height,
                            child: builder != null
                                ? builder(context, contentStage)
                                : _DefaultTravelingContent(
                                    stage: contentStage,
                                    title: widget.title,
                                    subtitle: widget.subtitle,
                                    valueText: widget.valueText,
                                    icon: widget.icon,
                                    emoji: widget.emoji,
                                    accent: widget.accent,
                                    progress: widget.progress,
                                    ink: ink,
                                  ),
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 14,
                      bottom: 12,
                      child: SukoonGlassSeed(
                        size: g.seedSize,
                        color: g.dark
                            ? SukoonGlassColors.goldSoft
                            : SukoonGlassColors.gold,
                      ),
                    ),
                  ],
                ),
              );
              surface = ClipRRect(
                borderRadius: radius,
                child: g.blur > 0.1
                    ? BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: g.blur,
                          sigmaY: g.blur,
                        ),
                        child: surface,
                      )
                    : surface,
              );

              final double left =
                  (_viewport.width - g.size.width) * (g.alignment.x + 1) / 2;
              final double top =
                  (_viewport.height - g.size.height) * (g.alignment.y + 1) / 2;
              return Stack(
                children: <Widget>[
                  Positioned(
                    left: left,
                    top: top,
                    child: GestureDetector(
                      onTap: widget.tapToCycle ? _controller.cycle : null,
                      child: surface,
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

/// Calm built-in content per anchor, used when no builder is given.
class _DefaultTravelingContent extends StatelessWidget {
  const _DefaultTravelingContent({
    required this.stage,
    required this.title,
    required this.subtitle,
    required this.valueText,
    required this.icon,
    required this.emoji,
    required this.accent,
    required this.progress,
    required this.ink,
  });

  final SukoonTravelingStage stage;
  final String title;
  final String subtitle;
  final String valueText;
  final IconData? icon;
  final String? emoji;
  final Color accent;
  final double? progress;
  final Color ink;

  Widget _leading(double size) {
    if (emoji != null && emoji!.isNotEmpty) {
      return Text(emoji!, style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], fontSize: size));
    }
    if (icon != null) return Icon(icon, size: size + 4, color: accent);
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: SukoonGlassColors.islandLens,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _progressBar(Color track) {
    final double p = (progress ?? 0).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        child: Stack(
          children: <Widget>[
            Positioned.fill(child: ColoredBox(color: track)),
            FractionallySizedBox(
              widthFactor: p == 0 ? 0.001 : p,
              child: ColoredBox(color: accent),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color muted = ink.withValues(alpha: 0.62);
    switch (stage) {
      case SukoonTravelingStage.island:
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
          child: Row(
            children: <Widget>[
              _leading(14),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                valueText,
                maxLines: 1,
                style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], color: accent, fontSize: 13),
              ),
            ],
          ),
        );
      case SukoonTravelingStage.card:
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _leading(18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    valueText,
                    style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
                      color: ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], color: muted, fontSize: 13),
              ),
              const Spacer(),
              Text(
                'اضغط عشان تفتح الصفحة الكاملة',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], color: muted, fontSize: 12.5),
              ),
              if (progress != null) ...<Widget>[
                const SizedBox(height: 10),
                _progressBar(ink.withValues(alpha: 0.14)),
              ],
            ],
          ),
        );
      case SukoonTravelingStage.page:
        return SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 28, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _leading(20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        stage.labelAr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], color: muted, fontSize: 13),
                      ),
                    ),
                    SukoonGlassSeed(size: 8, color: accent),
                  ],
                ),
                const SizedBox(height: 26),
                Text(
                  valueText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
                    color: ink,
                    fontSize: 44,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
                    color: ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], color: muted, fontSize: 15, height: 1.55),
                ),
                const SizedBox(height: 22),
                if (progress != null) _progressBar(ink.withValues(alpha: 0.18)),
                const Spacer(),
                Text(
                  'دي الصفحة الكاملة — نفس العنصر اللي كان جزيرة وبطاقة.',
                  style: TextStyle(fontFamilyFallback: const <String>['packages/sukoon_ui/SukoonArabic', 'SukoonArabic'], color: muted, fontSize: 13, height: 1.55),
                ),
              ],
            ),
          ),
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Scaffold
// ---------------------------------------------------------------------------

/// Demo-able scaffold for the travelling element.
///
/// A calm matte backdrop with [background] content underneath, the
/// [SukoonTravelingElementV20] overlaying it island → card → page,
/// and Arabic stage controls (previous / chips / next) pinned to the
/// bottom — they stay reachable even when the element is the page.
/// Drop it in as a route body or a gallery frame as-is.
class SukoonTravelingScaffold extends StatefulWidget {
  const SukoonTravelingScaffold({
    super.key,
    this.controller,
    this.initialStage = SukoonTravelingStage.island,
    this.title = 'يُشغَّل الآن',
    this.subtitle = 'قائمة المساء الهادئة',
    this.valueText = '٠٣:٢٤',
    this.icon,
    this.emoji,
    this.accent = SukoonGlassColors.goldSoft,
    this.progress = 0.42,
    this.background,
    this.contentBuilder,
    this.islandBuilder,
    this.cardBuilder,
    this.pageBuilder,
    this.showControls = true,
    this.dark = false,
    this.duration = const Duration(milliseconds: 640),
    this.reducedMotion,
    this.onStageChanged,
  });

  final SukoonTravelingControllerV20? controller;
  final SukoonTravelingStage initialStage;
  final String title;
  final String subtitle;
  final String valueText;
  final IconData? icon;
  final String? emoji;
  final Color accent;
  final double? progress;

  /// Content under the travelling element (the "home screen").
  final Widget? background;

  final SukoonTravelingContentBuilder? contentBuilder;
  final SukoonTravelingContentBuilder? islandBuilder;
  final SukoonTravelingContentBuilder? cardBuilder;
  final SukoonTravelingContentBuilder? pageBuilder;

  /// Arabic previous / stage-chip / next controls at the bottom.
  final bool showControls;

  /// Dark olive-night backdrop instead of the sage morning one.
  final bool dark;

  final Duration duration;
  final bool? reducedMotion;
  final ValueChanged<SukoonTravelingStage>? onStageChanged;

  @override
  State<SukoonTravelingScaffold> createState() =>
      _SukoonTravelingScaffoldState();
}

class _SukoonTravelingScaffoldState extends State<SukoonTravelingScaffold> {
  late SukoonTravelingControllerV20 _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    _controller =
        widget.controller ??
        SukoonTravelingControllerV20(initialStage: widget.initialStage);
    _ownsController = widget.controller == null;
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SukoonTravelingScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_rebuild);
      if (_ownsController) _controller.dispose();
      _attach();
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonTravelingStage stage = _controller.stage;
    final bool dark = widget.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: dark
                  ? const <Color>[
                      Color(0xFF232B1E),
                      Color(0xFF171D14),
                      Color(0xFF20261C),
                    ]
                  : const <Color>[
                      Color(0xFFDCE6D2),
                      Color(0xFFF1EFE0),
                      Color(0xFFCBD8C2),
                    ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              if (widget.background != null)
                Positioned.fill(child: widget.background!),
              Positioned.fill(
                child: Padding(
                  // Keep the page anchor clear of the controls.
                  padding: EdgeInsets.only(
                    bottom: widget.showControls ? 92 : 0,
                  ),
                  child: SukoonTravelingElementV20(
                    controller: _controller,
                    title: widget.title,
                    subtitle: widget.subtitle,
                    valueText: widget.valueText,
                    icon: widget.icon,
                    emoji: widget.emoji,
                    accent: widget.accent,
                    progress: widget.progress,
                    contentBuilder: widget.contentBuilder,
                    islandBuilder: widget.islandBuilder,
                    cardBuilder: widget.cardBuilder,
                    pageBuilder: widget.pageBuilder,
                    duration: widget.duration,
                    reducedMotion: widget.reducedMotion,
                    onStageChanged: widget.onStageChanged,
                  ),
                ),
              ),
              if (widget.showControls)
                PositionedDirectional(
                  start: 16,
                  end: 16,
                  bottom: 18,
                  child: _controls(stage),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _controls(SukoonTravelingStage stage) {
    final Color ink = sukoonGlassInk(widget.dark);
    Widget navButton({
      required IconData icon,
      required String labelAr,
      required VoidCallback? onTap,
    }) {
      final bool enabled = onTap != null;
      return Semantics(
        button: true,
        enabled: enabled,
        label: labelAr,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: SukoonGlassColors.island.withValues(
                alpha: enabled ? 1 : 0.35,
              ),
              borderRadius: sukoonGlassPetalRadius(18, TextDirection.rtl),
            ),
            child: Icon(icon, size: 20, color: SukoonGlassColors.inkDark),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          '${stage.labelAr} — ${stage.descriptionAr}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
            color: stage == SukoonTravelingStage.page
                ? SukoonGlassColors.inkDark
                : ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // RTL: «السابق» sits at the start (right), «التالي» at end.
            navButton(
              icon: Icons.arrow_forward_rounded,
              labelAr: 'السابق',
              onTap: _controller.canGoPrevious ? _controller.previous : null,
            ),
            const SizedBox(width: 10),
            for (final SukoonTravelingStage s in SukoonTravelingStage.values)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: _StageChip(
                  stage: s,
                  selected: s == stage,
                  onTap: () => _controller.goTo(s),
                ),
              ),
            navButton(
              icon: Icons.arrow_back_rounded,
              labelAr: 'التالي',
              onTap: _controller.canGoNext ? _controller.next : null,
            ),
          ],
          ),
        ),
      ],
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({
    required this.stage,
    required this.selected,
    required this.onTap,
  });

  final SukoonTravelingStage stage;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: stage.labelAr,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
          decoration: BoxDecoration(
            color: selected
                ? SukoonGlassColors.island
                : const Color(0xFFFBF9F1).withValues(alpha: 0.6),
            borderRadius: sukoonGlassPetalRadius(99, TextDirection.rtl),
            border: Border.all(
              color: SukoonGlassColors.ink.withValues(
                alpha: selected ? 0 : 0.1,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) ...<Widget>[
                const SukoonGlassSeed(
                  size: 6,
                  color: SukoonGlassColors.goldSoft,
                ),
                const SizedBox(width: 7),
              ],
              Text(
                stage.labelAr,
                style: TextStyle(
            fontFamilyFallback: const <String>[
              'packages/sukoon_ui/SukoonArabic',
              'SukoonArabic',
            ],
                  color: selected
                      ? SukoonGlassColors.inkDark
                      : SukoonGlassColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
