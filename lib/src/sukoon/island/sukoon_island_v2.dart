// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Island v2: split (dual) live activities, a second wave of
// presets, and a lock-screen style live-activity card.
//
// Compatibility: this file only *extends* `sukoon_island.dart`. Every
// preset below builds a plain [SukoonIslandContent], so it plugs into
// the existing [SukoonIsland] queue/host unchanged. The split island is
// the one exception: the v1 host renders a fixed 230dp compact pill
// with a single tap target, which cannot host two independently
// tappable activities, so [SukoonIslandV2.showSplit] presents through
// its own overlay entry (same stone-glass pill, same Seed Bloom spring)
// instead of forcing the v1 host to change shape. Do not show a split
// island and a v1 island at the same time; [SukoonIslandV2.showSplit]
// dismisses any current v1 island first.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../material.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_island.dart';

// Island palette (deep stone glass) — shared with the v1 presets.
const Color _mint = Color(0xFF7FD1B9);
const Color _gold = Color(0xFFE4B96E);
const Color _rose = Color(0xFFF2B8B5);
const Color _stone = Color(0xF20C1712);

TextStyle _islandText({
  double size = 14,
  FontWeight weight = FontWeight.w600,
  Color color = Colors.white,
}) {
  return TextStyle(
    color: color,
    fontSize: size,
    fontWeight: weight,
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: const <String>[SukoonType.latinFamily],
    decoration: TextDecoration.none,
  );
}

TextStyle get _title => _islandText(size: 17, weight: FontWeight.w700);

TextStyle get _sub =>
    _islandText(size: 13.5, color: Colors.white.withValues(alpha: 0.72));

Widget _compactRow(
  IconData icon,
  String text,
  Color color, {
  Widget? trailing,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Icon(icon, size: 19, color: color),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _islandText(),
        ),
      ),
      if (trailing != null) ...<Widget>[const SizedBox(width: 8), trailing],
    ],
  );
}

// ---------------------------------------------------------------------------
// Split island
// ---------------------------------------------------------------------------

/// One side of a [SukoonSplitIsland]: an icon, a short label and an
/// optional progress ring around the icon.
class SukoonSplitActivity {
  const SukoonSplitActivity({
    required this.icon,
    required this.label,
    this.progress,
    this.color = _mint,
    this.onTap,
    this.semanticLabel,
  });

  /// Activity icon.
  final IconData icon;

  /// Short label (one line, ellipsized).
  final String label;

  /// Progress 0..1 drawn as a ring around [icon]; null hides the ring.
  final double? progress;

  /// Accent color for the icon and ring.
  final Color color;

  /// Called when this side of the pill is tapped.
  final VoidCallback? onTap;

  /// Screen-reader label; defaults to [label].
  final String? semanticLabel;
}

/// Two simultaneous live activities side by side in one stone-glass
/// pill — for example a timer on the start side and music on the end
/// side. Sides are *start/end* (reading direction), so the layout
/// mirrors correctly in Arabic RTL.
///
/// Each side is independently tappable. Swipe the pill up (or fling it
/// sideways) to dismiss: the pill slides away and [onDismiss] fires.
/// Entrance is a Seed Bloom spring; reduced-motion shows it instantly.
///
/// This widget is standalone (usable anywhere, e.g. in a showcase).
/// To float it above the app use [SukoonIslandV2.showSplit].
class SukoonSplitIsland extends StatefulWidget {
  const SukoonSplitIsland({
    super.key,
    required this.start,
    required this.end,
    this.onDismiss,
    this.width = 344,
    this.height = 60,
  });

  /// Reading-start activity (right side in RTL).
  final SukoonSplitActivity start;

  /// Reading-end activity (left side in RTL).
  final SukoonSplitActivity end;

  /// Called after a dismiss swipe completes its slide-away.
  final VoidCallback? onDismiss;

  /// Pill width (clamped to the screen by the overlay helper).
  final double width;

  /// Pill height.
  final double height;

  @override
  State<SukoonSplitIsland> createState() => _SukoonSplitIslandState();
}

class _SukoonSplitIslandState extends State<SukoonSplitIsland>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: SukoonMotion.settle,
  );
  Offset _drag = Offset.zero;
  bool _leaving = false;

  /// True while the pill is animating back home after a short swipe,
  /// so [AnimatedSlide] uses the travel duration instead of snapping
  /// instantly (duration zero while the finger is down).
  bool _returning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _entrance.value = 1;
      } else {
        _entrance.forward();
      }
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _dismiss(Offset direction) {
    if (_leaving) return;
    _leaving = true;
    _returning = false;
    HapticFeedback.mediumImpact();
    setState(() => _drag = direction);
    Future<void>.delayed(SukoonMotion.travel, () {
      if (mounted) widget.onDismiss?.call();
    });
  }

  void _springHome() {
    if (_leaving || _drag == Offset.zero) return;
    setState(() {
      _returning = true;
      _drag = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Animation<double> bloom = CurvedAnimation(
      parent: _entrance,
      curve: SukoonMotion.bloomCurve,
    );
    return AnimatedBuilder(
      animation: bloom,
      builder: (BuildContext context, Widget? child) {
        final double t = bloom.value;
        return Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.translate(
            offset: Offset(0, -26 * (1 - t.clamp(0, 1))),
            child: Transform.scale(scale: 0.86 + 0.14 * t, child: child),
          ),
        );
      },
      child: AnimatedSlide(
        offset: Offset(_drag.dx / widget.width, _drag.dy / widget.height),
        duration: _leaving || _returning ? SukoonMotion.travel : Duration.zero,
        curve: SukoonMotion.travelCurve,
        onEnd: () {
          if (_returning && mounted) setState(() => _returning = false);
        },
        child: AnimatedOpacity(
          opacity: _leaving ? 0 : 1,
          duration: SukoonMotion.travel,
          child: GestureDetector(
            onVerticalDragUpdate: (DragUpdateDetails d) {
              if (_leaving) return;
              setState(() {
                _drag = Offset(_drag.dx, math.min(0, _drag.dy + d.delta.dy));
              });
            },
            onVerticalDragEnd: (DragEndDetails d) {
              final double v = d.primaryVelocity ?? 0;
              if (v < -220 || _drag.dy < -28) {
                _dismiss(const Offset(0, -140));
              } else {
                _springHome();
              }
            },
            onVerticalDragCancel: _springHome,
            // Follow the finger sideways too (previously only the
            // release velocity was read, so a horizontal swipe did
            // not move the pill at all until it suddenly vanished).
            onHorizontalDragUpdate: (DragUpdateDetails d) {
              if (_leaving) return;
              setState(() {
                _returning = false;
                _drag = Offset(_drag.dx + d.delta.dx, _drag.dy);
              });
            },
            onHorizontalDragEnd: (DragEndDetails d) {
              final double v = d.primaryVelocity ?? 0;
              if (v.abs() > 520 || _drag.dx.abs() > widget.width * 0.35) {
                final double sign = v.abs() > 520 ? v.sign : _drag.dx.sign;
                _dismiss(Offset(sign * (widget.width + 80), 0));
              } else {
                _springHome();
              }
            },
            onHorizontalDragCancel: _springHome,
            child: Container(
              width: widget.width,
              height: widget.height,
              decoration: ShapeDecoration(
                color: _stone,
                shape: SukoonPetalBorder(
                  radius: widget.height / 2,
                  seedRadius: widget.height / 2,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                ),
                shadows: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Row(
                  children: <Widget>[
                    Expanded(child: _SplitSide(activity: widget.start)),
                    Container(
                      width: 1,
                      height: 30,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2),
                      child: SukoonSeedDot(size: 6),
                    ),
                    Expanded(child: _SplitSide(activity: widget.end)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplitSide extends StatelessWidget {
  const _SplitSide({required this.activity});

  final SukoonSplitActivity activity;

  @override
  Widget build(BuildContext context) {
    final double? progress = activity.progress?.clamp(0, 1);
    return Semantics(
      button: activity.onTap != null,
      label: activity.semanticLabel ?? activity.label,
      value: progress == null ? null : '${(progress * 100).round()}%',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: activity.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                activity.onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    if (progress != null)
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : SukoonMotion.settle,
                        curve: SukoonMotion.bloomCurve,
                        builder: (BuildContext context, double v, _) =>
                            CustomPaint(
                              size: const Size.square(38),
                              painter: _ArcPainter(
                                value: v,
                                color: activity.color,
                                track: Colors.white.withValues(alpha: 0.16),
                                strokeWidth: 3.4,
                              ),
                            ),
                      ),
                    Icon(activity.icon, size: 19, color: activity.color),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      activity.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _islandText(size: 13.5),
                    ),
                    if (progress != null)
                      Text(
                        '${(progress * 100).round()}%',
                        style: _islandText(
                          size: 11.5,
                          weight: FontWeight.w500,
                          color: activity.color,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.strokeWidth,
  });

  final double value;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * value,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Handle for a split island shown with [SukoonIslandV2.showSplit]:
/// update either side in place, or dismiss it.
class SukoonSplitIslandHandle {
  SukoonSplitIslandHandle._(this._controller);

  final _SplitController _controller;

  /// Replace one or both activities (the pill stays in place).
  void update({SukoonSplitActivity? start, SukoonSplitActivity? end}) =>
      _controller.update(start: start, end: end);

  /// Slide the pill away and remove it.
  void dismiss() => _controller.dismiss();
}

/// Shared state between [SukoonSplitIslandHandle] and the overlay, so
/// the handle works from the moment [SukoonIslandV2.showSplit]
/// returns — even before the overlay's first frame.
class _SplitController extends ChangeNotifier {
  _SplitController({required this.start, required this.end});

  SukoonSplitActivity start;
  SukoonSplitActivity end;
  VoidCallback? onDismissRequest;
  bool _dismissed = false;

  void update({SukoonSplitActivity? start, SukoonSplitActivity? end}) {
    if (_dismissed) return;
    if (start != null) this.start = start;
    if (end != null) this.end = end;
    notifyListeners();
  }

  void dismiss() {
    if (_dismissed) return;
    _dismissed = true;
    onDismissRequest?.call();
  }
}

/// Island v2 entry points that need their own presentation layer.
/// (Presets live in [SukoonIslandPresetsV2] and reuse the v1 host.)
abstract final class SukoonIslandV2 {
  /// Float a [SukoonSplitIsland] above the app.
  ///
  /// Any current v1 island is dismissed first so the two never overlap.
  /// Auto-dismisses after [duration] unless [persistent]. Swipe up /
  /// fling sideways also dismisses. Returns a handle to update or
  /// dismiss the pill.
  ///
  /// ```dart
  /// final split = SukoonIslandV2.showSplit(
  ///   context,
  ///   start: SukoonSplitActivity(
  ///     icon: Icons.timer_rounded, label: 'المؤقّت', progress: 0.4),
  ///   end: SukoonSplitActivity(
  ///     icon: Icons.music_note_rounded, label: 'ليلة هادئة'),
  ///   persistent: true,
  /// );
  /// split.update(end: ...); // later
  /// split.dismiss();
  /// ```
  static SukoonSplitIslandHandle showSplit(
    BuildContext context, {
    required SukoonSplitActivity start,
    required SukoonSplitActivity end,
    Duration duration = const Duration(seconds: 6),
    bool persistent = false,
  }) {
    SukoonIsland.dismiss();
    HapticFeedback.mediumImpact();
    final _SplitController controller = _SplitController(
      start: start,
      end: end,
    );
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => _SplitOverlay(
        controller: controller,
        duration: duration,
        persistent: persistent,
        onRemove: () => entry.remove(),
      ),
    );
    Overlay.of(context).insert(entry);
    return SukoonSplitIslandHandle._(controller);
  }
}

class _SplitOverlay extends StatefulWidget {
  const _SplitOverlay({
    required this.controller,
    required this.duration,
    required this.persistent,
    required this.onRemove,
  });

  final _SplitController controller;
  final Duration duration;
  final bool persistent;
  final VoidCallback onRemove;

  @override
  State<_SplitOverlay> createState() => _SplitOverlayState();
}

class _SplitOverlayState extends State<_SplitOverlay> {
  Timer? _timer;
  bool _removed = false;

  @override
  void initState() {
    super.initState();
    widget.controller.onDismissRequest = _remove;
    widget.controller.addListener(_onControllerChanged);
    if (!widget.persistent) {
      _timer = Timer(widget.duration, widget.controller.dismiss);
    }
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _remove() {
    if (_removed) return;
    _removed = true;
    _timer?.cancel();
    widget.onRemove();
  }

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.paddingOf(context).top + 10;
    final double width = math.min(344, MediaQuery.sizeOf(context).width - 24);
    return Positioned(
      top: top,
      left: 0,
      right: 0,
      child: Center(
        child: SukoonSplitIsland(
          start: widget.controller.start,
          end: widget.controller.end,
          width: width,
          onDismiss: widget.controller.dismiss,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Presets v2 — content builders + show helpers on the existing host
// ---------------------------------------------------------------------------

/// Second wave of island presets. Each `xxxContent` builder returns a
/// plain [SukoonIslandContent] for the existing [SukoonIsland] host;
/// each `showXxx` is a one-call convenience on top of it. Live presets
/// return the v1 [SukoonLiveActivity] handle — update them with
/// `handle.update(SukoonIslandPresetsV2.xxxContent(...))`.
abstract final class SukoonIslandPresetsV2 {
  /// Face-unlock style confirmation: a ring draws itself around a face
  /// glyph, then a check blooms in. Original Sukoon drawing, no
  /// platform assets.
  static SukoonIslandContent faceUnlockContent({
    String label = 'تم التحقق',
    String subtitle = 'مرحبًا بعودتك',
  }) {
    return SukoonIslandContent(
      compact: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _FaceUnlockMark(size: 30),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _islandText(),
            ),
          ),
        ],
      ),
      expanded: Row(
        children: <Widget>[
          const _FaceUnlockMark(size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: _title),
                const SizedBox(height: 3),
                Text(subtitle, style: _sub),
              ],
            ),
          ),
          const SukoonSeedDot(size: 7),
        ],
      ),
      expandedHeight: 118,
      duration: const Duration(milliseconds: 2600),
    );
  }

  /// Show the face-unlock confirmation pill.
  static void showFaceUnlock(
    BuildContext context, {
    String label = 'تم التحقق',
    String subtitle = 'مرحبًا بعودتك',
  }) {
    SukoonIsland.show(
      context,
      faceUnlockContent(label: label, subtitle: subtitle),
    );
  }

  /// Share / receive progress with concentric rings and a percentage
  /// (airdrop-*like* in spirit, drawn in Sukoon's own seed-ring style).
  static SukoonIslandContent shareProgressContent({
    required double progress,
    String from = 'جهاز قريب',
    String item = 'ملف',
    bool sending = false,
  }) {
    final double p = progress.clamp(0, 1);
    final String pct = '${(p * 100).round()}%';
    return SukoonIslandContent(
      id: 'sukoon-share-v2',
      compact: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _ConcentricRings(progress: p, size: 30),
          const SizedBox(width: 10),
          Text(pct, style: _islandText(color: _gold)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              from,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _islandText(color: Colors.white.withValues(alpha: 0.8)),
            ),
          ),
        ],
      ),
      expanded: Row(
        children: <Widget>[
          _ConcentricRings(progress: p, size: 76),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  sending ? 'جارٍ الإرسال إلى $from' : 'جارٍ الاستلام من $from',
                  style: _title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(item, style: _sub, maxLines: 1),
                const SizedBox(height: 10),
                _IslandBar(value: p, color: _gold),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(pct, style: _islandText(size: 20, weight: FontWeight.w700)),
        ],
      ),
      expandedHeight: 132,
      persistent: true,
    );
  }

  /// Start share progress as a live activity. Update it with
  /// `handle.update(shareProgressContent(progress: next, ...))`.
  static SukoonLiveActivity showShareProgress(
    BuildContext context, {
    required double progress,
    String from = 'جهاز قريب',
    String item = 'ملف',
    bool sending = false,
  }) {
    return SukoonIsland.liveActivity(
      context,
      shareProgressContent(
        progress: progress,
        from: from,
        item: item,
        sending: sending,
      ),
    );
  }

  /// Focus mode: crescent moon with a calm countdown to the end of
  /// the focus session. Persistent live activity.
  static SukoonIslandContent focusModeContent({
    required Duration remaining,
    String label = 'وضع التركيز',
    VoidCallback? onDone,
  }) {
    return SukoonIslandContent(
      id: 'sukoon-focus-v2',
      compact: _compactRow(
        Icons.nightlight_round,
        label,
        _gold,
        trailing: _CountdownText(duration: remaining, color: _gold),
      ),
      expanded: Row(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            decoration: ShapeDecoration(
              color: _gold.withValues(alpha: 0.16),
              shape: const SukoonPetalBorder(radius: 20, seedRadius: 9),
            ),
            child: const Icon(Icons.nightlight_round, color: _gold, size: 29),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: _title),
                const SizedBox(height: 3),
                Text('الإشعارات صامتة حتى تنتهي الجلسة', style: _sub),
              ],
            ),
          ),
          _CountdownText(
            duration: remaining,
            color: Colors.white,
            size: 20,
            onDone: onDone,
          ),
        ],
      ),
      expandedHeight: 118,
      persistent: true,
    );
  }

  /// Start focus mode as a live activity.
  static SukoonLiveActivity showFocusMode(
    BuildContext context, {
    required Duration remaining,
    String label = 'وضع التركيز',
    VoidCallback? onDone,
  }) {
    return SukoonIsland.liveActivity(
      context,
      focusModeContent(remaining: remaining, label: label, onDone: onDone),
    );
  }

  /// Low-battery warning: red pill with the remaining percentage.
  static SukoonIslandContent lowBatteryContent({
    required int percent,
    String subtitle = 'وصّل الشاحن قريبًا',
  }) {
    final int p = percent.clamp(0, 100);
    return SukoonIslandContent(
      compact: _compactRow(
        Icons.battery_alert_rounded,
        'البطارية $p%',
        _rose,
        trailing: const SukoonSeedDot(size: 7, color: _rose),
      ),
      expanded: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.battery_alert_rounded, color: _rose, size: 26),
              const SizedBox(width: 10),
              Expanded(child: Text('بطارية منخفضة — $p%', style: _title)),
            ],
          ),
          const SizedBox(height: 12),
          _IslandBar(value: p / 100, color: _rose),
          const SizedBox(height: 10),
          Text(subtitle, style: _sub),
        ],
      ),
      expandedHeight: 132,
      priority: SukoonIslandPriority.high,
      duration: const Duration(seconds: 5),
    );
  }

  /// Show the low-battery pill.
  static void showLowBattery(
    BuildContext context, {
    required int percent,
    String subtitle = 'وصّل الشاحن قريبًا',
  }) {
    SukoonIsland.show(
      context,
      lowBatteryContent(percent: percent, subtitle: subtitle),
    );
  }

  /// Recording live activity: animated waveform bars with an elapsed
  /// timer counting up. Tap the pill to stop (fires [onStop] and
  /// dismisses), unless [onStop] is null.
  static SukoonIslandContent recordingWaveformContent({
    String label = 'جارٍ التسجيل',
    Duration elapsed = Duration.zero,
    VoidCallback? onStop,
  }) {
    return SukoonIslandContent(
      id: 'sukoon-recording-v2',
      compact: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SukoonSeedDot(size: 8, color: _rose),
          const SizedBox(width: 8),
          const _WaveBars(bars: 5, color: _rose, compact: true),
          const SizedBox(width: 10),
          _ElapsedText(from: elapsed),
        ],
      ),
      expanded: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SukoonSeedDot(size: 9, color: _rose),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: _title)),
              _ElapsedText(from: elapsed, size: 18),
            ],
          ),
          const SizedBox(height: 14),
          const Center(child: _WaveBars(bars: 24, color: _rose)),
          const SizedBox(height: 10),
          Text('اضغط على الجزيرة للإيقاف', style: _sub),
        ],
      ),
      expandedHeight: 148,
      persistent: true,
      onTap: onStop == null
          ? null
          : () {
              SukoonIsland.dismiss();
              onStop();
            },
    );
  }

  /// Start the recording waveform as a live activity.
  static SukoonLiveActivity showRecordingWaveform(
    BuildContext context, {
    String label = 'جارٍ التسجيل',
    Duration elapsed = Duration.zero,
    VoidCallback? onStop,
  }) {
    return SukoonIsland.liveActivity(
      context,
      recordingWaveformContent(label: label, elapsed: elapsed, onStop: onStop),
    );
  }
}

class _IslandBar extends StatelessWidget {
  const _IslandBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 8,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value.clamp(0, 1)),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : SukoonMotion.settle,
          curve: SukoonMotion.bloomCurve,
          builder: (BuildContext context, double v, _) => Stack(
            children: <Widget>[
              Container(color: Colors.white.withValues(alpha: 0.16)),
              FractionallySizedBox(
                widthFactor: v,
                child: Container(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ring that draws itself, then a check blooms in over a face glyph.
class _FaceUnlockMark extends StatefulWidget {
  const _FaceUnlockMark({required this.size});

  final double size;

  @override
  State<_FaceUnlockMark> createState() => _FaceUnlockMarkState();
}

class _FaceUnlockMarkState extends State<_FaceUnlockMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, _) {
          final double ring = Curves.easeOutCubic.transform(
            (_controller.value / 0.62).clamp(0, 1),
          );
          final double check = SukoonMotion.bloomCurve.transform(
            ((_controller.value - 0.5) / 0.5).clamp(0, 1),
          );
          return Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: Size.square(widget.size),
                painter: _ArcPainter(
                  value: ring,
                  color: _mint,
                  track: Colors.white.withValues(alpha: 0.16),
                  strokeWidth: widget.size * 0.09,
                ),
              ),
              Opacity(
                opacity: (1 - check).clamp(0, 1),
                child: Icon(
                  Icons.face_rounded,
                  size: widget.size * 0.52,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              Transform.scale(
                scale: check.clamp(0, 1.15),
                child: Opacity(
                  opacity: check.clamp(0, 1),
                  child: Icon(
                    Icons.check_rounded,
                    size: widget.size * 0.56,
                    color: _mint,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Concentric seed rings filling with progress (share/receive).
class _ConcentricRings extends StatelessWidget {
  const _ConcentricRings({required this.progress, required this.size});

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : SukoonMotion.settle,
      curve: SukoonMotion.bloomCurve,
      builder: (BuildContext context, double v, _) => CustomPaint(
        size: Size.square(size),
        painter: _ConcentricPainter(progress: v),
      ),
    );
  }
}

class _ConcentricPainter extends CustomPainter {
  const _ConcentricPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    const List<double> fractions = <double>[1, 0.72, 0.44];
    const List<Color> colors = <Color>[_gold, _mint, _gold];
    for (int i = 0; i < fractions.length; i++) {
      final double radius = size.shortestSide / 2 * fractions[i] - 2;
      final double stroke = math.max(2.4, size.shortestSide * 0.055);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
      // Inner rings fill a little ahead of the outer one, like ripples.
      final double local = (progress * 1.25 - i * 0.12).clamp(0, 1);
      if (local <= 0) continue;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        math.pi * 2 * local,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(center, size.shortestSide * 0.07, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(_ConcentricPainter old) => old.progress != progress;
}

class _WaveBars extends StatefulWidget {
  const _WaveBars({
    required this.bars,
    required this.color,
    this.compact = false,
  });

  final int bars;
  final Color color;
  final bool compact;

  @override
  State<_WaveBars> createState() => _WaveBarsState();
}

class _WaveBarsState extends State<_WaveBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !MediaQuery.disableAnimationsOf(context)) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        final double t = still ? 0.4 : _controller.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            for (int i = 0; i < widget.bars; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 1.6),
                width: 3.4,
                height:
                    (widget.compact ? 7 : 10) +
                    (widget.compact ? 11 : 26) *
                        (0.5 + 0.5 * math.sin(t * math.pi * 2 + i * 0.85)),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
          ],
        );
      },
    );
  }
}

String _formatClock(int totalSeconds) {
  final int s = math.max(0, totalSeconds);
  final int h = s ~/ 3600;
  final int m = (s % 3600) ~/ 60;
  final int sec = s % 60;
  final String mm = m.toString().padLeft(2, '0');
  final String ss = sec.toString().padLeft(2, '0');
  return h > 0 ? '$h:$mm:$ss' : '$m:$ss';
}

class _CountdownText extends StatefulWidget {
  const _CountdownText({
    required this.duration,
    required this.color,
    this.size = 14,
    this.onDone,
  });

  final Duration duration;
  final Color color;
  final double size;
  final VoidCallback? onDone;

  @override
  State<_CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<_CountdownText> {
  late int _seconds = widget.duration.inSeconds;
  Timer? _timer;
  bool _fired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_seconds <= 1) {
        _timer?.cancel();
        setState(() => _seconds = 0);
        if (!_fired) {
          _fired = true;
          widget.onDone?.call();
        }
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _formatClock(_seconds),
      style: _islandText(size: widget.size, color: widget.color),
    );
  }
}

class _ElapsedText extends StatefulWidget {
  const _ElapsedText({required this.from, this.size = 14});

  final Duration from;
  final double size;

  @override
  State<_ElapsedText> createState() => _ElapsedTextState();
}

class _ElapsedTextState extends State<_ElapsedText> {
  late int _seconds = widget.from.inSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _formatClock(_seconds),
      style: _islandText(size: widget.size, color: Colors.white),
    );
  }
}

// ---------------------------------------------------------------------------
// Live activity card (lock-screen style, standalone)
// ---------------------------------------------------------------------------

/// Lock-screen style live-activity card: dark frosted glass, petal
/// corners, icon tile, title/subtitle, an animated progress bar and a
/// trailing value. Standalone — drop it in a list, a lock-screen
/// mock, or a home widget area; it does not need the island host.
///
/// ```dart
/// SukoonLiveActivityCard(
///   icon: Icons.directions_car_rounded,
///   title: 'السائق في الطريق',
///   subtitle: 'يصل خلال ٦ دقائق',
///   progress: 0.65,
///   trailingText: '6 د',
/// )
/// ```
class SukoonLiveActivityCard extends StatelessWidget {
  const SukoonLiveActivityCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.progress,
    this.trailingText,
    this.trailing,
    this.accentColor,
    this.onTap,
    this.semanticLabel,
  });

  /// Leading icon, shown in a tinted petal tile.
  final IconData icon;

  /// Card title (one line).
  final String title;

  /// Optional supporting line.
  final String? subtitle;

  /// Progress 0..1; null hides the bar.
  final double? progress;

  /// Trailing value text (e.g. `6 د`, `72%`). Ignored if [trailing]
  /// is given.
  final String? trailingText;

  /// Custom trailing widget (overrides [trailingText]).
  final Widget? trailing;

  /// Accent for the icon tile and progress bar. Defaults to the
  /// theme's dark primary (mint) so it reads on the dark glass in
  /// both light and dark themes.
  final Color? accentColor;

  /// Optional tap handler.
  final VoidCallback? onTap;

  /// Screen-reader label; defaults to title + subtitle.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Color accent = accentColor ?? SukoonColors.darkPrimary;
    final double? p = progress?.clamp(0, 1);
    final Widget card = ClipPath(
      clipper: const ShapeBorderClipper(
        shape: SukoonPetalBorder(radius: 30, seedRadius: 13),
      ),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(SukoonSpacing.lg),
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                const Color(0xFF1D2A23).withValues(alpha: 0.88),
                const Color(0xFF0C1712).withValues(alpha: 0.92),
              ],
            ),
            shape: SukoonPetalBorder(
              radius: 30,
              seedRadius: 13,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: ShapeDecoration(
                      color: accent.withValues(alpha: 0.18),
                      shape: const SukoonPetalBorder(radius: 18, seedRadius: 8),
                    ),
                    child: Icon(icon, color: accent, size: 25),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: _title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: _sub,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else if (trailingText != null)
                    Text(
                      trailingText!,
                      style: _islandText(
                        size: 19,
                        weight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                ],
              ),
              if (p != null) ...<Widget>[
                const SizedBox(height: 14),
                _IslandBar(value: p, color: accent),
              ],
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: onTap != null,
      label: semanticLabel ?? (subtitle == null ? title : '$title، $subtitle'),
      value: p == null ? trailingText : '${(p * 100).round()}%',
      child: onTap == null
          ? card
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onTap!();
              },
              child: card,
            ),
    );
  }
}
