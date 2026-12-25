// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v19 — glass motion engine v2: one element, three homes.
///
/// v15 morphed surfaces between routes and v17 flew glass cards across
/// screens. v19 follows a single piece of glass through the places an
/// activity actually lives: the black **island** at the top, a home
/// **widget**, and a **lock-screen card**. [SukoonTravelingGlassElement]
/// is that one element — its size, petal radius, backdrop blur, frost
/// tint and content interpolate together under the calm island spring,
/// so the eye never loses it and it never feels like three widgets
/// swapping places.
///
/// [SukoonGlassMorphController] holds the stage (drive it from app
/// state, or let taps cycle it). [SukoonIslandWidgetLockMorph] is the
/// ready-made demo: a calm sage backdrop, stage chips, and the element
/// travelling between its three homes on tap.
///
/// Reduced motion collapses every morph to an instant, quiet cut.
/// Identity as always: frosted calm, black island, petal corner, one
/// gold seed, **no glow**. Arabic-first, full RTL.
library;

import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_motion_v15.dart' show SukoonGlassMotion;
import '../glass/sukoon_glass_tokens.dart';
import '../glass/sukoon_island_v5.dart' show SukoonIslandSpringCurve;

/// The three homes a travelling glass element morphs between.
enum SukoonGlassMorphStage {
  /// Compact matte-black pill at the top of the screen.
  island,

  /// Frosted home-screen widget.
  widget,

  /// Large frosted lock-screen card.
  lockCard;

  String get labelAr => switch (this) {
    SukoonGlassMorphStage.island => 'الجزيرة',
    SukoonGlassMorphStage.widget => 'الويدجت',
    SukoonGlassMorphStage.lockCard => 'بطاقة القفل',
  };

  String get descriptionAr => switch (this) {
    SukoonGlassMorphStage.island => 'حبة سوداء هادئة أعلى الشاشة',
    SukoonGlassMorphStage.widget => 'زجاج مصقّع على الشاشة الرئيسية',
    SukoonGlassMorphStage.lockCard => 'بطاقة زجاجية كبيرة على شاشة القفل',
  };

  /// Next stage in the tap-to-cycle loop (lock card wraps to island).
  SukoonGlassMorphStage get next =>
      SukoonGlassMorphStage.values[(index + 1) % values.length];

  SukoonGlassMorphStage get previous =>
      SukoonGlassMorphStage.values[(index - 1 + values.length) % values.length];
}

/// Geometry + glass parameters of the element at one stage, and the
/// interpolation between stages.
///
/// Pure value type: [lerp] is deterministic and unit-testable without a
/// widget tree. Size and radius may overshoot by a hair under the calm
/// spring (that is what makes it feel alive); blur and tint are clamped
/// so the frost never goes negative or opaque-white mid-flight.
@immutable
class SukoonGlassMorphGeometry {
  const SukoonGlassMorphGeometry({
    required this.size,
    required this.radius,
    required this.blur,
    required this.tintOpacity,
    required this.tintColor,
    required this.dark,
    required this.seedSize,
  });

  final Size size;

  /// Petal corner radius (seed corner derives from it).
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

  /// Resting geometry for [stage], width-capped to [maxWidth] so the
  /// element fits narrow screens without distorting its height.
  factory SukoonGlassMorphGeometry.forStage(
    SukoonGlassMorphStage stage, {
    double maxWidth = 360,
  }) {
    final SukoonGlassMorphGeometry base = switch (stage) {
      SukoonGlassMorphStage.island => const SukoonGlassMorphGeometry(
        size: Size(208, 54),
        radius: 27,
        blur: 0,
        tintOpacity: 0.97,
        tintColor: SukoonGlassColors.island,
        dark: true,
        seedSize: 6,
      ),
      SukoonGlassMorphStage.widget => const SukoonGlassMorphGeometry(
        size: Size(322, 150),
        radius: 30,
        blur: 22,
        tintOpacity: 0.46,
        tintColor: Color(0xFFFBF9F1),
        dark: false,
        seedSize: 7,
      ),
      SukoonGlassMorphStage.lockCard => const SukoonGlassMorphGeometry(
        size: Size(342, 202),
        radius: 34,
        blur: 26,
        tintOpacity: 0.16,
        tintColor: Color(0xFFFFFFFF),
        dark: true,
        seedSize: 8,
      ),
    };
    if (base.size.width <= maxWidth) return base;
    return base.copyWith(size: Size(maxWidth, base.size.height));
  }

  SukoonGlassMorphGeometry copyWith({
    Size? size,
    double? radius,
    double? blur,
    double? tintOpacity,
    Color? tintColor,
    bool? dark,
    double? seedSize,
  }) {
    return SukoonGlassMorphGeometry(
      size: size ?? this.size,
      radius: radius ?? this.radius,
      blur: blur ?? this.blur,
      tintOpacity: tintOpacity ?? this.tintOpacity,
      tintColor: tintColor ?? this.tintColor,
      dark: dark ?? this.dark,
      seedSize: seedSize ?? this.seedSize,
    );
  }

  /// Interpolates [a] → [b] at [t]. [t] outside 0–1 (spring overshoot)
  /// is honoured for size/radius within a small calm bound and clamped
  /// for blur/tint/seed.
  static SukoonGlassMorphGeometry lerp(
    SukoonGlassMorphGeometry a,
    SukoonGlassMorphGeometry b,
    double t,
  ) {
    final double springT = t.clamp(-0.03, 1.03);
    final double calmT = t.clamp(0.0, 1.0);
    return SukoonGlassMorphGeometry(
      size: Size(
        lerpDouble(a.size.width, b.size.width, springT)!,
        lerpDouble(a.size.height, b.size.height, springT)!,
      ),
      radius: lerpDouble(a.radius, b.radius, springT)!,
      blur: lerpDouble(a.blur, b.blur, calmT)!,
      tintOpacity: lerpDouble(a.tintOpacity, b.tintOpacity, calmT)!,
      tintColor: Color.lerp(a.tintColor, b.tintColor, calmT)!,
      dark: calmT < 0.5 ? a.dark : b.dark,
      seedSize: lerpDouble(a.seedSize, b.seedSize, calmT)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonGlassMorphGeometry &&
      other.size == size &&
      other.radius == radius &&
      other.blur == blur &&
      other.tintOpacity == tintOpacity &&
      other.tintColor == tintColor &&
      other.dark == dark &&
      other.seedSize == seedSize;

  @override
  int get hashCode =>
      Object.hash(size, radius, blur, tintOpacity, tintColor, dark, seedSize);

  @override
  String toString() =>
      'SukoonGlassMorphGeometry($size, r=$radius, blur=$blur, '
      'tint=$tintOpacity, dark=$dark)';
}

/// Holds which stage the travelling element is in (or heading to).
///
/// Drive it from app state — «the user locked the phone» →
/// `goTo(SukoonGlassMorphStage.lockCard)` — or let taps call [cycle].
/// Widgets listening to it animate from wherever they currently are, so
/// interrupting a morph mid-flight is smooth, never a jump.
class SukoonGlassMorphController extends ChangeNotifier {
  SukoonGlassMorphController({
    SukoonGlassMorphStage initialStage = SukoonGlassMorphStage.island,
  }) : _stage = initialStage,
       _previousStage = initialStage;

  SukoonGlassMorphStage _stage;
  SukoonGlassMorphStage _previousStage;
  bool _isAnimating = false;

  /// Current (or target) stage.
  SukoonGlassMorphStage get stage => _stage;

  /// Stage the current/last morph started from.
  SukoonGlassMorphStage get previousStage => _previousStage;

  /// True while a listening element reports a morph in flight.
  bool get isAnimating => _isAnimating;

  void goTo(SukoonGlassMorphStage stage) {
    if (stage == _stage) return;
    _previousStage = _stage;
    _stage = stage;
    notifyListeners();
  }

  /// island → widget → lock card → island…
  void cycle() => goTo(_stage.next);

  void cycleBack() => goTo(_stage.previous);

  void reset() => goTo(SukoonGlassMorphStage.island);

  /// Called by the element widget; not part of the app-facing API.
  void reportAnimating(bool animating) {
    if (_isAnimating == animating) return;
    _isAnimating = animating;
    notifyListeners();
  }
}

/// One glass element travelling between island, widget and lock card.
///
/// Tap cycles to the next stage (disable with [tapToCycle]). Content
/// cross-fades at the morph's midpoint so text never stretches: compact
/// row on the island, title + progress on the widget, a large value and
/// full detail on the lock card. The gold seed rides the petal corner
/// the whole way.
class SukoonTravelingGlassElement extends StatefulWidget {
  const SukoonTravelingGlassElement({
    super.key,
    this.controller,
    this.initialStage = SukoonGlassMorphStage.island,
    this.title = 'يُشغَّل الآن',
    this.subtitle = 'قائمة المساء الهادئة',
    this.valueText = '٠٣:٢٤',
    this.icon,
    this.emoji,
    this.accent = SukoonGlassColors.goldSoft,
    this.progress,
    this.duration = const Duration(milliseconds: 560),
    this.maxWidth = 360,
    this.tapToCycle = true,
    this.reducedMotion,
    this.onStageChanged,
  }) : assert(progress == null || (progress >= 0 && progress <= 1));

  /// External controller; an internal one is created when omitted.
  final SukoonGlassMorphController? controller;
  final SukoonGlassMorphStage initialStage;
  final String title;
  final String subtitle;

  /// Trailing / hero value: «٠٣:٢٤», «١٢ د», «بوابة ٤»…
  final String valueText;
  final IconData? icon;
  final String? emoji;
  final Color accent;

  /// 0–1 progress shown on widget and lock-card stages.
  final double? progress;
  final Duration duration;
  final double maxWidth;
  final bool tapToCycle;

  /// Overrides the platform reduced-motion setting when set.
  final bool? reducedMotion;
  final ValueChanged<SukoonGlassMorphStage>? onStageChanged;

  @override
  State<SukoonTravelingGlassElement> createState() =>
      _SukoonTravelingGlassElementState();
}

class _SukoonTravelingGlassElementState
    extends State<SukoonTravelingGlassElement>
    with SingleTickerProviderStateMixin {
  late SukoonGlassMorphController _controller;
  bool _ownsController = false;
  late final AnimationController _anim;
  late SukoonGlassMorphGeometry _from;
  late SukoonGlassMorphGeometry _to;
  SukoonGlassMorphStage _contentFrom = SukoonGlassMorphStage.island;
  SukoonGlassMorphStage? _handledStage;
  bool _reduced = false;

  SukoonGlassMorphGeometry _geometryFor(SukoonGlassMorphStage stage) =>
      SukoonGlassMorphGeometry.forStage(stage, maxWidth: widget.maxWidth);

  SukoonGlassMorphGeometry get _currentGeometry {
    final double t = const SukoonIslandSpringCurve().transform(
      _anim.value.clamp(0.0, 1.0),
    );
    return SukoonGlassMorphGeometry.lerp(_from, _to, t);
  }

  @override
  void initState() {
    super.initState();
    _attachController();
    _anim = AnimationController(vsync: this, duration: widget.duration)
      ..value = 1
      ..addStatusListener(_onAnimStatus);
    _from = _geometryFor(_controller.stage);
    _to = _from;
    _contentFrom = _controller.stage;
    _handledStage = _controller.stage;
  }

  void _attachController() {
    _controller =
        widget.controller ??
        SukoonGlassMorphController(initialStage: widget.initialStage);
    _ownsController = widget.controller == null;
    _controller.addListener(_onStageChanged);
  }

  @override
  void didUpdateWidget(SukoonTravelingGlassElement oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _controller.removeListener(_onStageChanged);
      if (_ownsController) _controller.dispose();
      _attachController();
      _from = _geometryFor(_controller.stage);
      _to = _from;
      _contentFrom = _controller.stage;
      _handledStage = _controller.stage;
      _anim.value = 1;
    }
    if (oldWidget.duration != widget.duration) {
      _anim.duration = widget.duration;
    }
    if (oldWidget.maxWidth != widget.maxWidth && !_anim.isAnimating) {
      _from = _geometryFor(_controller.stage);
      _to = _from;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = widget.reducedMotion ?? SukoonGlassMotion.reduced(context);
  }

  void _onAnimStatus(AnimationStatus status) {
    _controller.reportAnimating(
      status == AnimationStatus.forward || status == AnimationStatus.reverse,
    );
  }

  void _onStageChanged() {
    if (!mounted) return;
    final SukoonGlassMorphStage target = _controller.stage;
    // reportAnimating() also notifies; only a real stage change morphs.
    if (target == _handledStage) return;
    _handledStage = target;
    // Snapshot wherever we are — interrupting mid-flight stays smooth.
    _from = _currentGeometry;
    _contentFrom = _anim.value < 0.5 ? _contentFrom : _controller.previousStage;
    _to = _geometryFor(target);
    widget.onStageChanged?.call(target);
    if (_reduced || widget.duration == Duration.zero) {
      _anim.value = 1;
      _from = _to;
      _contentFrom = target;
      _controller.reportAnimating(false);
      setState(() {});
      return;
    }
    _anim.forward(from: 0);
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onStageChanged);
    if (_ownsController) _controller.dispose();
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonGlassMorphStage stage = _controller.stage;
    return Semantics(
      button: widget.tapToCycle,
      label:
          'عنصر زجاجي متنقّل — ${stage.labelAr}: ${widget.title}'
          '${widget.tapToCycle ? '، اضغط للانتقال إلى ${stage.next.labelAr}' : ''}',
      child: GestureDetector(
        onTap: widget.tapToCycle ? _controller.cycle : null,
        child: AnimatedBuilder(
          animation: _anim,
          builder: (BuildContext context, Widget? _) {
            final SukoonGlassMorphGeometry g = _currentGeometry;
            final double rawT = _anim.value.clamp(0.0, 1.0);
            // Content swaps at the midpoint, cross-fading around it.
            final bool showTarget = rawT >= 0.5;
            final SukoonGlassMorphStage contentStage = showTarget
                ? stage
                : _contentFrom;
            final double contentOpacity = _reduced
                ? 1
                : (showTarget
                      ? ((rawT - 0.5) * 2).clamp(0.0, 1.0)
                      : (1 - rawT * 2).clamp(0.0, 1.0));
            final BorderRadius radius = sukoonGlassPetalRadius(
              g.radius,
              Directionality.of(context),
            );
            final Color ink = sukoonGlassInk(g.dark);
            Widget surface = Container(
              width: g.size.width,
              height: g.size.height,
              decoration: BoxDecoration(
                color: g.tintColor.withValues(alpha: g.tintOpacity),
                borderRadius: radius,
                border: Border.all(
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
                      // Content is laid out at its stage's resting size
                      // and scaled down while the geometry catches up, so
                      // text never overflows mid-morph.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                          width: _geometryFor(contentStage).size.width,
                          height: _geometryFor(contentStage).size.height,
                          child: _StageContent(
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
            if (g.blur > 0.1) {
              surface = ClipRRect(
                borderRadius: radius,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: g.blur, sigmaY: g.blur),
                  child: surface,
                ),
              );
            } else {
              surface = ClipRRect(borderRadius: radius, child: surface);
            }
            return surface;
          },
        ),
      ),
    );
  }
}

/// Per-stage content. Each layout is built for its resting size; during
/// the morph it fades out before the geometry outgrows it.
class _StageContent extends StatelessWidget {
  const _StageContent({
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

  final SukoonGlassMorphStage stage;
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
      return Text(emoji!, style: TextStyle(fontSize: size));
    }
    if (icon != null) return Icon(icon, size: size + 4, color: accent);
    // Calm lens dot, like the compact island's camera.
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
      case SukoonGlassMorphStage.island:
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
                style: TextStyle(color: accent, fontSize: 13),
              ),
            ],
          ),
        );
      case SukoonGlassMorphStage.widget:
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
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    valueText,
                    style: TextStyle(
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
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const Spacer(),
              if (progress != null) _progressBar(ink.withValues(alpha: 0.14)),
            ],
          ),
        );
      case SukoonGlassMorphStage.lockCard:
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(22, 20, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _leading(18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      stage.labelAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: muted, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                valueText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const Spacer(),
              if (progress != null) _progressBar(ink.withValues(alpha: 0.18)),
            ],
          ),
        );
    }
  }
}

/// Ready-made island → widget → lock-card morph demo / showcase.
///
/// A calm matte sage backdrop (no glow pools), tappable stage chips,
/// and one [SukoonTravelingGlassElement] that both morphs and travels:
/// top-centre as the island, centre as the widget, lower as the lock
/// card. Tap the element itself to cycle. Drop it into a gallery,
/// onboarding, or the example app as-is.
class SukoonIslandWidgetLockMorph extends StatefulWidget {
  const SukoonIslandWidgetLockMorph({
    super.key,
    this.controller,
    this.title = 'يُشغَّل الآن',
    this.subtitle = 'قائمة المساء الهادئة',
    this.valueText = '٠٣:٢٤',
    this.icon,
    this.emoji,
    this.accent = SukoonGlassColors.goldSoft,
    this.progress = 0.42,
    this.height = 440,
    this.duration = const Duration(milliseconds: 560),
    this.reducedMotion,
    this.onStageChanged,
  });

  final SukoonGlassMorphController? controller;
  final String title;
  final String subtitle;
  final String valueText;
  final IconData? icon;
  final String? emoji;
  final Color accent;
  final double? progress;
  final double height;
  final Duration duration;
  final bool? reducedMotion;
  final ValueChanged<SukoonGlassMorphStage>? onStageChanged;

  @override
  State<SukoonIslandWidgetLockMorph> createState() =>
      _SukoonIslandWidgetLockMorphState();
}

class _SukoonIslandWidgetLockMorphState
    extends State<SukoonIslandWidgetLockMorph> {
  late SukoonGlassMorphController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    _controller = widget.controller ?? SukoonGlassMorphController();
    _ownsController = widget.controller == null;
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SukoonIslandWidgetLockMorph oldWidget) {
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

  Alignment _alignmentFor(SukoonGlassMorphStage stage) => switch (stage) {
    SukoonGlassMorphStage.island => const Alignment(0, -0.92),
    SukoonGlassMorphStage.widget => const Alignment(0, -0.05),
    SukoonGlassMorphStage.lockCard => const Alignment(0, 0.82),
  };

  @override
  Widget build(BuildContext context) {
    final bool reduced =
        widget.reducedMotion ?? SukoonGlassMotion.reduced(context);
    final SukoonGlassMorphStage stage = _controller.stage;
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: sukoonGlassPetalRadius(32, Directionality.of(context)),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            Color(0xFFDCE6D2),
            Color(0xFFF1EFE0),
            Color(0xFFCBD8C2),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: sukoonGlassPetalRadius(32, Directionality.of(context)),
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final SukoonGlassMorphStage s
                      in SukoonGlassMorphStage.values)
                    _StageChip(
                      stage: s,
                      selected: s == stage,
                      onTap: () => _controller.goTo(s),
                    ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedAlign(
                alignment: _alignmentFor(stage),
                duration: reduced ? Duration.zero : widget.duration,
                curve: const SukoonIslandSpringCurve(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SukoonTravelingGlassElement(
                    controller: _controller,
                    title: widget.title,
                    subtitle: widget.subtitle,
                    valueText: widget.valueText,
                    icon: widget.icon,
                    emoji: widget.emoji,
                    accent: widget.accent,
                    progress: widget.progress,
                    duration: widget.duration,
                    reducedMotion: widget.reducedMotion,
                    onStageChanged: widget.onStageChanged,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 18),
              child: Column(
                children: <Widget>[
                  Text(
                    '${stage.labelAr} — ${stage.descriptionAr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SukoonGlassColors.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'اضغط العنصر الزجاجي لينتقل إلى ${stage.next.labelAr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: SukoonGlassColors.ink.withValues(alpha: 0.62),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({
    required this.stage,
    required this.selected,
    required this.onTap,
  });

  final SukoonGlassMorphStage stage;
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
          padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 14, 8),
          decoration: BoxDecoration(
            color: selected
                ? SukoonGlassColors.island
                : const Color(0xFFFBF9F1).withValues(alpha: 0.55),
            borderRadius: sukoonGlassPetalRadius(
              99,
              Directionality.of(context),
            ),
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
