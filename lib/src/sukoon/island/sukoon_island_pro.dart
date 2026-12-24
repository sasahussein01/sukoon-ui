// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// جزيرة سكون برو — جزيرة/نوتش احترافية لحالات الوكيل الذكي: تفكير،
// تشغيل أداة، اكتمال، خطأ. مورف نابض بين المضغوط والموسّع، حافة
// لامعة (specular)، بطاقة نشاط حي بأسلوب شاشة القفل، ومساعد تخطيط
// يحترم منطقة النوتش.
// Sukoon Island Pro (v9): an agent-state island/notch overlay with a
// spring morph, specular edge, lock-screen live-activity card and a
// notch-safe layout helper. Complements the v1–v3 island presets
// ([SukoonIslandHost] and friends) with a dedicated agent surface and
// its own controller — no names collide with the earlier waves.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

// Island material: deep stone glass, shared with the v1–v3 presets.
const Color _stone = Color(0xF20C1712);
const Color _mint = Color(0xFF7FD1B9);
const Color _gold = Color(0xFFE4B96E);
const Color _rose = Color(0xFFF2B8B5);

TextStyle _islandText({
  double size = 14,
  FontWeight weight = FontWeight.w600,
  Color color = Colors.white,
  double height = 1.3,
}) {
  return TextStyle(
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: height,
    fontFamily: SukoonType.arabicFamily,
    fontFamilyFallback: const <String>[SukoonType.latinFamily],
    decoration: TextDecoration.none,
  );
}

// ---------------------------------------------------------------------------
// Agent state + data
// ---------------------------------------------------------------------------

/// حالة الوكيل الذكي كما تظهر في الجزيرة.
enum SukoonAgentState {
  /// يفكّر — نقطة بذرة نابضة.
  thinking,

  /// يشغّل أداة — أيقونة أداة واسمها.
  toolRunning,

  /// اكتمل — علامة صح بلون النعناع.
  done,

  /// حدث خطأ — تنبيه وردي هادئ، لا صراخ.
  error,
}

/// تسميات وأيقونات وألوان كل حالة وكيل.
extension SukoonAgentStateX on SukoonAgentState {
  /// Arabic label shown in the island.
  String get label => switch (this) {
    SukoonAgentState.thinking => 'يفكّر',
    SukoonAgentState.toolRunning => 'يشغّل أداة',
    SukoonAgentState.done => 'اكتمل',
    SukoonAgentState.error => 'حدث خطأ',
  };

  /// State icon.
  IconData get icon => switch (this) {
    SukoonAgentState.thinking => Icons.auto_awesome_rounded,
    SukoonAgentState.toolRunning => Icons.build_rounded,
    SukoonAgentState.done => Icons.check_rounded,
    SukoonAgentState.error => Icons.error_outline_rounded,
  };

  /// State accent on the dark stone glass.
  Color get color => switch (this) {
    SukoonAgentState.thinking => _gold,
    SukoonAgentState.toolRunning => _mint,
    SukoonAgentState.done => _mint,
    SukoonAgentState.error => _rose,
  };

  /// Whether the state is still working (pulse + progress make sense).
  bool get isWorking =>
      this == SukoonAgentState.thinking || this == SukoonAgentState.toolRunning;
}

/// وضع الجزيرة: مخفية، مضغوطة (حبة)، أو موسّعة (بطاقة).
enum SukoonIslandProMode { hidden, compact, expanded }

/// بيانات نشاط الوكيل المعروضة في الجزيرة وبطاقة شاشة القفل.
class SukoonIslandProData {
  const SukoonIslandProData({
    required this.state,
    required this.title,
    this.detail,
    this.toolName,
    this.progress,
    this.elapsed,
  });

  final SukoonAgentState state;

  /// Short task title, e.g. «بناء شاشة المحفظة».
  final String title;

  /// One calm detail line (expanded + live-activity card).
  final String? detail;

  /// Name of the running tool, e.g. `flutter analyze`.
  final String? toolName;

  /// 0.0–1.0, or null for indeterminate.
  final double? progress;

  /// Elapsed time for the live-activity card / expanded view.
  final Duration? elapsed;

  SukoonIslandProData copyWith({
    SukoonAgentState? state,
    String? title,
    String? detail,
    String? toolName,
    double? progress,
    Duration? elapsed,
  }) {
    return SukoonIslandProData(
      state: state ?? this.state,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      toolName: toolName ?? this.toolName,
      progress: progress ?? this.progress,
      elapsed: elapsed ?? this.elapsed,
    );
  }
}

/// تنسيق مدة منقضية بصيغة `mm:ss` (أو `h:mm:ss`).
String sukoonFormatElapsed(Duration duration) {
  final int totalSeconds = duration.inSeconds;
  final int hours = totalSeconds ~/ 3600;
  final int minutes = (totalSeconds % 3600) ~/ 60;
  final int seconds = totalSeconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${two(minutes)}:${two(seconds)}'
      : '${two(minutes)}:${two(seconds)}';
}

// ---------------------------------------------------------------------------
// Controller
// ---------------------------------------------------------------------------

/// متحكم جزيرة برو — إظهار وتحديث وتوسيع وإخفاء بسطر واحد لكلٍّ.
///
/// ```dart
/// final island = SukoonIslandProController();
/// island.thinking('أفكّر في خطتك…');
/// island.toolRunning('أفحص المشروع', toolName: 'flutter analyze', progress: 0.4);
/// island.done('تم بناء الشاشة');
/// island.dismiss();
/// ```
///
/// Put [SukoonIslandPro] once near the app root with this controller;
/// every call morphs the island in place.
class SukoonIslandProController extends ChangeNotifier {
  SukoonIslandProData? _data;
  SukoonIslandProMode _mode = SukoonIslandProMode.hidden;

  /// Current activity data, or null when dismissed.
  SukoonIslandProData? get data => _data;

  /// Current presentation mode.
  SukoonIslandProMode get mode => _mode;

  /// Whether anything is on screen.
  bool get isVisible => _mode != SukoonIslandProMode.hidden && _data != null;

  /// Shows [data] (compact by default, or [expanded]).
  void show(SukoonIslandProData data, {bool expanded = false}) {
    _data = data;
    _mode = expanded
        ? SukoonIslandProMode.expanded
        : SukoonIslandProMode.compact;
    notifyListeners();
  }

  /// Updates the visible activity in place, keeping the mode.
  /// If hidden, behaves like [show].
  void update(SukoonIslandProData data) {
    _data = data;
    if (_mode == SukoonIslandProMode.hidden) {
      _mode = SukoonIslandProMode.compact;
    }
    notifyListeners();
  }

  /// وكيل يفكّر.
  void thinking(String title, {String? detail}) {
    show(
      SukoonIslandProData(
        state: SukoonAgentState.thinking,
        title: title,
        detail: detail,
      ),
    );
  }

  /// وكيل يشغّل أداة، مع تقدم اختياري.
  void toolRunning(
    String title, {
    String? toolName,
    String? detail,
    double? progress,
    Duration? elapsed,
  }) {
    update(
      SukoonIslandProData(
        state: SukoonAgentState.toolRunning,
        title: title,
        toolName: toolName,
        detail: detail,
        progress: progress,
        elapsed: elapsed,
      ),
    );
  }

  /// اكتملت المهمة. مرّر [autoDismiss] لإخفائها تلقائيًا بعده.
  void done(
    String title, {
    String? detail,
    Duration? elapsed,
    Duration? autoDismiss,
  }) {
    update(
      SukoonIslandProData(
        state: SukoonAgentState.done,
        title: title,
        detail: detail,
        progress: 1,
        elapsed: elapsed,
      ),
    );
    if (autoDismiss != null) {
      Future<void>.delayed(autoDismiss, () {
        if (_data?.state == SukoonAgentState.done) dismiss();
      });
    }
  }

  /// حدث خطأ — تتوسع الجزيرة تلقائيًا حتى يُقرأ السبب.
  void error(String title, {String? detail}) {
    show(
      SukoonIslandProData(
        state: SukoonAgentState.error,
        title: title,
        detail: detail,
      ),
      expanded: true,
    );
  }

  /// Expands to the card layout (no-op when hidden).
  void expand() {
    if (!isVisible || _mode == SukoonIslandProMode.expanded) return;
    _mode = SukoonIslandProMode.expanded;
    notifyListeners();
  }

  /// Collapses back to the compact pill.
  void collapse() {
    if (!isVisible || _mode == SukoonIslandProMode.compact) return;
    _mode = SukoonIslandProMode.compact;
    notifyListeners();
  }

  /// Toggles compact ↔ expanded.
  void toggle() {
    if (_mode == SukoonIslandProMode.compact) {
      expand();
    } else if (_mode == SukoonIslandProMode.expanded) {
      collapse();
    }
  }

  /// Hides the island (data is kept for a possible re-show).
  void dismiss() {
    if (_mode == SukoonIslandProMode.hidden) return;
    _mode = SukoonIslandProMode.hidden;
    notifyListeners();
  }
}

/// يمرّر [SukoonIslandProController] عبر الشجرة:
/// `SukoonIslandProScope.of(context).thinking('…')`.
class SukoonIslandProScope
    extends InheritedNotifier<SukoonIslandProController> {
  const SukoonIslandProScope({
    super.key,
    required SukoonIslandProController controller,
    required super.child,
  }) : super(notifier: controller);

  /// The nearest controller. Throws in debug if no scope is present.
  static SukoonIslandProController of(BuildContext context) {
    final SukoonIslandProScope? scope = context
        .dependOnInheritedWidgetOfExactType<SukoonIslandProScope>();
    assert(scope != null, 'لا يوجد SukoonIslandProScope فوق هذا السياق');
    return scope!.notifier!;
  }

  /// The nearest controller, or null.
  static SukoonIslandProController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SukoonIslandProScope>()
        ?.notifier;
  }
}

// ---------------------------------------------------------------------------
// Island widget
// ---------------------------------------------------------------------------

/// جزيرة سكون برو — طبقة عائمة أعلى الشاشة بحافة لامعة ومورف نابض.
///
/// ```dart
/// SukoonIslandPro(
///   controller: island,
///   child: Scaffold(body: HomeScreen()),
/// )
/// ```
///
/// Without [child] it renders just the island (place it in your own
/// [Stack]). Tap toggles compact ↔ expanded; the expanded card has a
/// dismiss button. Reduced-motion is respected: the morph becomes a
/// short fade and the thinking pulse stops.
class SukoonIslandPro extends StatelessWidget {
  const SukoonIslandPro({
    super.key,
    required this.controller,
    this.child,
    this.topOffset,
    this.onTap,
  });

  final SukoonIslandProController controller;

  /// App content under the island. When null, only the island renders.
  final Widget? child;

  /// Distance from the top safe area. Defaults to 8 below the notch /
  /// status bar, so the island hugs the notch like hardware.
  final double? topOffset;

  /// Overrides the default tap-to-toggle behavior.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget island = ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        return _IslandProSurface(
          data: controller.data,
          mode: controller.mode,
          onTap: onTap ?? controller.toggle,
          onDismiss: controller.dismiss,
        );
      },
    );
    if (child == null) return island;
    final double top =
        MediaQuery.paddingOf(context).top + (topOffset ?? SukoonSpacing.xs);
    return Stack(
      children: <Widget>[
        child!,
        Positioned(
          top: top,
          left: 0,
          right: 0,
          child: Center(child: island),
        ),
      ],
    );
  }
}

class _IslandProSurface extends StatelessWidget {
  const _IslandProSurface({
    required this.data,
    required this.mode,
    required this.onTap,
    required this.onDismiss,
  });

  final SukoonIslandProData? data;
  final SukoonIslandProMode mode;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool visible = mode != SukoonIslandProMode.hidden && data != null;
    final bool expanded = mode == SukoonIslandProMode.expanded;
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double width = !visible
        ? 120
        : expanded
        ? math.min(352, screenWidth - SukoonSpacing.xl)
        : math.min(232, screenWidth - SukoonSpacing.xl);
    final double height = !visible ? 36 : (expanded ? 148 : 46);
    final double radius = expanded ? 36 : 999;

    return Semantics(
      container: true,
      liveRegion: true,
      label: visible
          ? 'جزيرة سكون: ${data!.state.label} — ${data!.title}'
          : 'جزيرة سكون مخفية',
      button: visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 220),
        child: AnimatedScale(
          scale: visible ? 1 : 0.7,
          duration: reduceMotion ? Duration.zero : SukoonMotion.bloom,
          curve: SukoonMotion.bloomCurve,
          child: GestureDetector(
            onTap: visible
                ? () {
                    HapticFeedback.selectionClick();
                    onTap();
                  }
                : null,
            child: AnimatedContainer(
              duration: reduceMotion ? Duration.zero : SukoonMotion.settle,
              curve: SukoonMotion.bloomCurve,
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: CustomPaint(
                    painter: _SpecularEdgePainter(radius: radius),
                    child: DecoratedBox(
                      decoration: const BoxDecoration(color: _stone),
                      child: visible
                          ? AnimatedSwitcher(
                              duration: reduceMotion
                                  ? Duration.zero
                                  : SukoonMotion.bloom,
                              switchInCurve: SukoonMotion.travelCurve,
                              switchOutCurve: Curves.easeOut,
                              child: expanded
                                  ? _ExpandedContent(
                                      key: const ValueKey<String>('expanded'),
                                      data: data!,
                                      onDismiss: onDismiss,
                                    )
                                  : _CompactContent(
                                      key: const ValueKey<String>('compact'),
                                      data: data!,
                                    ),
                            )
                          : const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Specular edge: a 1px gradient hairline, brightest at the top —
/// light catching the rim of the glass, the way hardware islands read.
class _SpecularEdgePainter extends CustomPainter {
  const _SpecularEdgePainter({required this.radius});

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(radius, size.height / 2)),
    );
    final Paint edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = ui.Gradient.linear(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height),
        <Color>[
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.10),
          _mint.withValues(alpha: 0.18),
        ],
        <double>[0, 0.45, 1],
      );
    canvas.drawRRect(rrect.deflate(0.5), edge);

    // Top gloss streak.
    final Paint gloss = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height * 0.5),
        <Color>[Colors.white.withValues(alpha: 0.10), Colors.transparent],
      );
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height * 0.5), gloss);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SpecularEdgePainter oldDelegate) =>
      oldDelegate.radius != radius;
}

/// Pulsing seed dot for working states; static under reduced-motion.
class _PulseSeed extends StatefulWidget {
  const _PulseSeed({required this.color, this.size = 10});

  final Color color;
  final double size;

  @override
  State<_PulseSeed> createState() => _PulseSeedState();
}

class _PulseSeedState extends State<_PulseSeed>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.6;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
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
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeInOut.transform(_controller.value);
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: 0.55 + 0.45 * t),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: widget.color.withValues(alpha: 0.35 * t),
                blurRadius: 10 * t + 2,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompactContent extends StatelessWidget {
  const _CompactContent({super.key, required this.data});

  final SukoonIslandProData data;

  @override
  Widget build(BuildContext context) {
    final SukoonAgentState state = data.state;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: <Widget>[
          if (state.isWorking)
            _PulseSeed(color: state.color)
          else
            Icon(state.icon, size: 19, color: state.color),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              data.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _islandText(size: 13.5),
            ),
          ),
          const SizedBox(width: 8),
          if (data.progress != null && state.isWorking)
            Text(
              '${(data.progress!.clamp(0.0, 1.0) * 100).round()}٪',
              style: _islandText(size: 12.5, color: state.color),
            )
          else
            Text(
              state.label,
              style: _islandText(
                size: 12,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExpandedContent extends StatelessWidget {
  const _ExpandedContent({
    super.key,
    required this.data,
    required this.onDismiss,
  });

  final SukoonIslandProData data;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final SukoonAgentState state = data.state;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: ShapeDecoration(
                  color: state.color.withValues(alpha: 0.16),
                  shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
                ),
                child: Icon(state.icon, size: 23, color: state.color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      data.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _islandText(size: 16, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.detail ?? state.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _islandText(
                        size: 12.5,
                        weight: FontWeight.w400,
                        color: Colors.white.withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
              Semantics(
                button: true,
                label: 'إخفاء الجزيرة',
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onDismiss();
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.10),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 17,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            children: <Widget>[
              if (data.toolName != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.terminal_rounded, size: 13, color: _mint),
                      const SizedBox(width: 5),
                      Text(
                        data.toolName!,
                        maxLines: 1,
                        style: _islandText(
                          size: 11.5,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _IslandProgressBar(
                  progress: data.progress,
                  color: state.color,
                  animate: state.isWorking && data.progress == null,
                ),
              ),
              if (data.elapsed != null) ...<Widget>[
                const SizedBox(width: 10),
                Text(
                  sukoonFormatElapsed(data.elapsed!),
                  style: _islandText(
                    size: 12,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Slim progress track with a seed-gold head; indeterminate shimmer
/// while working with unknown progress (static under reduced-motion).
class _IslandProgressBar extends StatefulWidget {
  const _IslandProgressBar({
    required this.progress,
    required this.color,
    required this.animate,
  });

  final double? progress;
  final Color color;
  final bool animate;

  @override
  State<_IslandProgressBar> createState() => _IslandProgressBarState();
}

class _IslandProgressBarState extends State<_IslandProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_IslandProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final bool shouldAnimate =
        widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (shouldAnimate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!shouldAnimate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.progress == null
          ? 'جارٍ العمل'
          : 'التقدم ${(widget.progress!.clamp(0.0, 1.0) * 100).round()} بالمئة',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        child: Container(
          height: 6,
          color: Colors.white.withValues(alpha: 0.12),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              if (widget.progress != null) {
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AnimatedContainer(
                    duration: SukoonMotion.bloom,
                    curve: SukoonMotion.travelCurve,
                    width:
                        constraints.maxWidth * widget.progress!.clamp(0.0, 1.0),
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    ),
                  ),
                );
              }
              return AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? child) {
                  final double t = _controller.isAnimating
                      ? _controller.value
                      : 0.35;
                  final double segment = constraints.maxWidth * 0.35;
                  final double start =
                      (constraints.maxWidth + segment) * t - segment;
                  return Stack(
                    children: <Widget>[
                      PositionedDirectional(
                        start: start,
                        top: 0,
                        bottom: 0,
                        width: segment,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: widget.color.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notch-safe layout
// ---------------------------------------------------------------------------

/// مساعد تخطيط يحترم النوتش/الجزيرة: يضيف حشوة علوية تكفي فلا يختفي
/// المحتوى تحت الجزيرة أو نوتش الجهاز أبدًا.
///
/// ```dart
/// SukoonNotchSafe(child: HomeScreen())               // notch only
/// SukoonNotchSafe(reserveIsland: true, child: ...)  // + island space
/// ```
class SukoonNotchSafe extends StatelessWidget {
  const SukoonNotchSafe({
    super.key,
    required this.child,
    this.reserveIsland = false,
    this.extraTop = 0,
    this.horizontal = true,
  });

  final Widget child;

  /// Reserve room for the compact island (46 + breathing space) even
  /// when the device has no notch.
  final bool reserveIsland;

  /// Extra top padding beyond the notch/island reserve.
  final double extraTop;

  /// Also respect side insets (landscape notch).
  final bool horizontal;

  /// Height reserved for the compact island + its top offset.
  static const double islandReserve = 62;

  /// The top inset this helper would apply in [context].
  static double topInset(
    BuildContext context, {
    bool reserveIsland = false,
    double extraTop = 0,
  }) {
    final double notch = MediaQuery.paddingOf(context).top;
    final double reserve = reserveIsland ? islandReserve : 0;
    return math.max(notch, reserve) + extraTop;
  }

  @override
  Widget build(BuildContext context) {
    final EdgeInsets padding = MediaQuery.paddingOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontal ? padding.left : 0,
        topInset(context, reserveIsland: reserveIsland, extraTop: extraTop),
        horizontal ? padding.right : 0,
        padding.bottom,
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------------------
// Lock-screen live activity card
// ---------------------------------------------------------------------------

/// بطاقة نشاط حي بأسلوب شاشة القفل: زجاج حجري داكن، حالة الوكيل،
/// المهمة، التقدم والوقت المنقضي — لشاشة قفل داخل التطبيق أو معاينة.
///
/// ```dart
/// SukoonAgentLiveActivityCard(
///   data: SukoonIslandProData(
///     state: SukoonAgentState.toolRunning,
///     title: 'بناء شاشة المحفظة',
///     toolName: 'flutter analyze',
///     progress: 0.62,
///     elapsed: Duration(minutes: 2, seconds: 14),
///   ),
///   onTap: () {},
/// )
/// ```
class SukoonAgentLiveActivityCard extends StatelessWidget {
  const SukoonAgentLiveActivityCard({
    super.key,
    required this.data,
    this.onTap,
    this.agentName = 'وكيل سكون',
  });

  final SukoonIslandProData data;
  final VoidCallback? onTap;

  /// Header name next to the seed dot.
  final String agentName;

  @override
  Widget build(BuildContext context) {
    final SukoonAgentState state = data.state;
    final Widget card = ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: CustomPaint(
          painter: const _SpecularEdgePainter(radius: 32),
          child: DecoratedBox(
            decoration: const BoxDecoration(color: _stone),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const SukoonSeedDot(size: 9, color: _gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          agentName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _islandText(
                            size: 12.5,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      if (data.elapsed != null)
                        Text(
                          sukoonFormatElapsed(data.elapsed!),
                          style: _islandText(
                            size: 12.5,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: ShapeDecoration(
                          color: state.color.withValues(alpha: 0.16),
                          shape: const SukoonPetalBorder(
                            radius: 18,
                            seedRadius: 7,
                          ),
                        ),
                        child: Icon(state.icon, size: 25, color: state.color),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              data.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _islandText(
                                size: 17,
                                weight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                            if (data.detail != null) ...<Widget>[
                              const SizedBox(height: 3),
                              Text(
                                data.detail!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: _islandText(
                                  size: 13,
                                  weight: FontWeight.w400,
                                  height: 1.45,
                                  color: Colors.white.withValues(alpha: 0.68),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: state.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            SukoonRadius.pill,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            if (state.isWorking)
                              _PulseSeed(color: state.color, size: 8)
                            else
                              Icon(state.icon, size: 14, color: state.color),
                            const SizedBox(width: 6),
                            Text(
                              state.label,
                              style: _islandText(size: 12, color: state.color),
                            ),
                          ],
                        ),
                      ),
                      if (data.toolName != null) ...<Widget>[
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            data.toolName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _islandText(
                              size: 12,
                              weight: FontWeight.w400,
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (data.progress != null)
                        Text(
                          '${(data.progress!.clamp(0.0, 1.0) * 100).round()}٪',
                          style: _islandText(size: 13, color: state.color),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _IslandProgressBar(
                    progress: data.progress,
                    color: state.color,
                    animate: state.isWorking && data.progress == null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(
      container: true,
      liveRegion: true,
      button: onTap != null,
      label:
          'نشاط حي: ${state.label} — ${data.title}'
          '${data.progress == null ? '' : '، التقدم ${(data.progress!.clamp(0.0, 1.0) * 100).round()} بالمئة'}',
      child: onTap == null
          ? card
          : GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onTap!();
              },
              child: card,
            ),
    );
  }
}
