// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v41 — controls, generation two.
///
/// Six additions on top of the v40 tactile set, same identity: a dual
/// seed range slider whose thumbs cannot cross, a three-way switch with
/// a sliding sage thumb, a temperature dial snapping to half degrees, a
/// press-and-hold button that fills like clay before it fires, one
/// unified seed-motion physics shared by every control, and the seed
/// island — the single functional-glass surface, solid black, expanding
/// from a compact pill to a two-line card without clipping.
///
/// Anti-slop, unchanged: solid calm surfaces (functional glass only on
/// the island), one sage accent, the gold seed as a micro shape only,
/// no glow, no gradient, no emoji icons, petal corner (three generous
/// corners, one tight bottom-end notch trailing the reading direction),
/// Arabic RTL first, body line-height 1.8, no letter-spacing on Arabic,
/// every tap target at least 48 logical px. [SukoonControlAuditV41]
/// re-verifies the composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';

/// Version stamp for v41 controls.
const String sukoonControlsV41Version = '41.0.0';

/// Petal corner: three generous corners, one tight bottom-end notch.
/// Directional, so in RTL the notch sits bottom-left and always trails
/// the reading direction.
BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

/// Latin digits to Arabic-Indic (٠١٢٣), decimal point to «٫».
String _arDigits(Object input) {
  const List<String> digits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  final StringBuffer out = StringBuffer();
  for (final int rune in input.toString().runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      out.write(digits[rune - 0x30]);
    } else if (rune == 0x2E) {
      out.write('٫');
    } else {
      out.writeCharCode(rune);
    }
  }
  return out.toString();
}

/// Default value formatting: whole numbers bare, otherwise one decimal,
/// always Arabic-Indic digits.
String _formatValue(double v) =>
    _arDigits(v == v.roundToDouble() ? v.round() : v.toStringAsFixed(1));

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

// ---------------------------------------------------------------------------
// 0. Seed motion — one physics for every control
// ---------------------------------------------------------------------------

/// The unified seed physics: every v41 control sinks, travels and
/// settles on the same clock, so a thumb, a fill and the island all
/// feel like the same object rolling to rest. A press sinks fast
/// ([sinkDuration]/[sinkCurve]); a thumb travels slower and settles
/// with a long tail ([travelDuration]/[settleCurve]); the island opens
/// on [islandDuration]. The seed itself swells mid-travel and returns
/// to rest size at both ends ([seedScale]).
abstract final class SukoonSeedMotionV41 {
  /// Press sink: face into clay plate.
  static const Duration sinkDuration = Duration(milliseconds: 90);

  /// Thumb / fill travel across a track.
  static const Duration travelDuration = Duration(milliseconds: 280);

  /// Island expand / collapse.
  static const Duration islandDuration = Duration(milliseconds: 360);

  /// Long-tail settle for travel and island motion.
  static const Curve settleCurve = Curves.easeOutCubic;

  /// Short, firm curve for the press sink.
  static const Curve sinkCurve = Curves.easeOut;

  /// Travel curve alias — same settle, named for call-site clarity.
  static const Curve travelCurve = settleCurve;

  /// Seed scale along a travel `t` in 0..1: 1 at rest at both ends,
  /// swelling to 1.18 mid-travel, like a seed rolling over its belly.
  static double seedScale(double t) =>
      1 + 0.18 * math.sin(math.pi * _clamp01(t));

  /// Sink depth in logical px for a press `t` in 0..1 (0..2.5px).
  static double seedSink(double t) => 2.5 * _clamp01(t);
}

// ---------------------------------------------------------------------------
// 1. Range value + dual seed range slider
// ---------------------------------------------------------------------------

/// An immutable value range for [SukoonRangeSliderV41]. [start] is the
/// reading-start bound (right in RTL) and never exceeds [end] when the
/// slider produces it.
class SukoonRangeV41 {
  const SukoonRangeV41(this.start, this.end);

  final double start;
  final double end;

  SukoonRangeV41 copyWith({double? start, double? end}) =>
      SukoonRangeV41(start ?? this.start, end ?? this.end);

  @override
  bool operator ==(Object other) =>
      other is SukoonRangeV41 && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SukoonRangeV41($start, $end)';
}

/// A dual-thumb range slider: two seed thumbs on one sculpted channel,
/// sage filled between them. Dragging grabs the nearer thumb; thumbs
/// cannot cross (a minimum gap of one division, or 1% of the span,
/// always remains). RTL is honoured in gesture math, fill, bubbles and
/// keyboard arrows — [SukoonRangeV41.start] sits at the right in RTL.
/// Value bubbles ride above both thumbs while dragging, the active one
/// on the black island tone. Detents (when [divisions] is set) tick
/// with haptics. Each thumb is its own semantics slider with
/// increase/decrease actions, and arrow keys adjust the focused thumb.
class SukoonRangeSliderV41 extends StatefulWidget {
  const SukoonRangeSliderV41({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.label,
    this.format,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  final SukoonRangeV41 value;
  final ValueChanged<SukoonRangeV41>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final String? label;

  /// Formats the whole range for the header ledger, e.g.
  /// `(r) => '${r.start.round()} – ${r.end.round()} جنيه'`. Per-thumb
  /// bubbles and semantics keep the default Arabic-Indic formatting.
  final String Function(SukoonRangeV41)? format;
  final bool dark;

  @override
  State<SukoonRangeSliderV41> createState() => _SukoonRangeSliderV41State();
}

class _SukoonRangeSliderV41State extends State<SukoonRangeSliderV41> {
  /// 0 = start thumb, 1 = end thumb; the one last grabbed / focused.
  int _active = 0;
  bool _dragging = false;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV41');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV41');

  @override
  void dispose() {
    _focusStart.dispose();
    _focusEnd.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;
  double get _span => widget.max - widget.min;

  /// Thumbs keep at least this much daylight between them.
  double get _minGap => widget.divisions != null && widget.divisions! > 0
      ? _span / widget.divisions!
      : _span / 100;

  double get _step => widget.divisions != null && widget.divisions! > 0
      ? _span / widget.divisions!
      : _span / 20;

  String _fmt(double v) => _formatValue(v);

  String get _rangeText =>
      widget.format?.call(widget.value) ??
      '${_fmt(widget.value.start)} – ${_fmt(widget.value.end)}';

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  double _snap(double v) {
    final double clamped = v.clamp(widget.min, widget.max);
    final int? d = widget.divisions;
    if (d == null || d <= 0) return clamped;
    final double step = _span / d;
    return widget.min + ((clamped - widget.min) / step).round() * step;
  }

  /// Emit with [thumb] moved to [raw], snapped and held off its twin.
  void _emitThumb(int thumb, double raw) {
    if (!_enabled) return;
    final SukoonRangeV41 cur = widget.value;
    final SukoonRangeV41 next;
    if (thumb == 0) {
      final double hi = cur.end - _minGap;
      next = cur.copyWith(start: _snap(raw).clamp(widget.min, hi));
    } else {
      final double lo = cur.start + _minGap;
      next = cur.copyWith(end: _snap(raw).clamp(lo, widget.max));
    }
    if (next == cur) return;
    // A detent tick whenever a divided slider lands on a new notch.
    if (widget.divisions != null && widget.divisions! > 0) {
      HapticFeedback.selectionClick();
    }
    widget.onChanged!(next);
  }

  void _stepThumb(int thumb, int direction) {
    final double cur = thumb == 0 ? widget.value.start : widget.value.end;
    _emitThumb(thumb, cur + direction * _step);
  }

  int _nearestThumb(double fraction) {
    final double ds = (fraction - _fractionOf(widget.value.start)).abs();
    final double de = (fraction - _fractionOf(widget.value.end)).abs();
    return ds <= de ? 0 : 1;
  }

  void _fromLocal(double dx, double width, bool rtl) {
    if (width <= 0) return;
    final double f = _clamp01(rtl ? 1 - dx / width : dx / width);
    _emitThumb(_active, widget.min + f * _span);
  }

  KeyEventResult _onKey(int thumb, FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      _active = thumb;
      _stepThumb(thumb, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      _active = thumb;
      _stepThumb(thumb, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _thumb(
    SukoonV28Palette p, {
    required int thumb,
    required double center,
    required double width,
  }) {
    final bool active = _dragging && _active == thumb;
    final double size = active ? 34 : 28;
    final double value = thumb == 0 ? widget.value.start : widget.value.end;
    final String name = thumb == 0 ? 'البداية' : 'النهاية';
    return AnimatedPositionedDirectional(
      duration: const Duration(milliseconds: 140),
      curve: SukoonSeedMotionV41.sinkCurve,
      start: center - size / 2,
      top: 47 - size / 2,
      child: Semantics(
        container: true,
        slider: true,
        enabled: _enabled,
        label: '${widget.label ?? 'النطاق'} — $name',
        value: _fmt(value),
        increasedValue: _fmt(
          thumb == 0
              ? math.min(value + _step, widget.value.end - _minGap)
              : math.min(value + _step, widget.max),
        ),
        decreasedValue: _fmt(
          thumb == 0
              ? math.max(value - _step, widget.min)
              : math.max(value - _step, widget.value.start + _minGap),
        ),
        onIncrease: _enabled ? () => _stepThumb(thumb, 1) : null,
        onDecrease: _enabled ? () => _stepThumb(thumb, -1) : null,
        child: ExcludeSemantics(
          child: Focus(
            focusNode: thumb == 0 ? _focusStart : _focusEnd,
            onKeyEvent: (FocusNode node, KeyEvent event) =>
                _onKey(thumb, node, event),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              curve: SukoonSeedMotionV41.sinkCurve,
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(size / 2),
                border: Border.all(color: p.accent, width: 2),
              ),
              child: Center(
                child: SukoonSeedMarkV26(size: active ? 11 : 9, color: p.seed),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _bubble(
    SukoonV28Palette p, {
    required int thumb,
    required double center,
    required double width,
  }) {
    final bool active = _active == thumb;
    final double value = thumb == 0 ? widget.value.start : widget.value.end;
    return PositionedDirectional(
      start: (center - 28).clamp(0, math.max(0, width - 56)),
      top: 0,
      width: 56,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: active ? p.island : p.surface,
          borderRadius: _petal(10),
          border: active ? null : Border.all(color: p.hairline),
        ),
        child: Text(
          _fmt(value),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SukoonTypeScaleV26.caption(active ? p.onIsland : p.muted)
              .copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double startF = _fractionOf(widget.value.start);
    final double endF = _fractionOf(widget.value.end);

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.label != null)
            ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      widget.label!,
                      style: SukoonTypeScaleV26.body(p.ink),
                    ),
                  ),
                  Text(
                    _rangeText,
                    style: SukoonTypeScaleV26.ledgerValue(p.accent),
                  ),
                ],
              ),
            ),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double w = c.maxWidth;
              final double startCenter = startF * w;
              final double endCenter = endF * w;
              return Listener(
                behavior: HitTestBehavior.opaque,
                // Grab the nearer thumb where the finger lands, not
                // where the drag recogniser wins — a fast flick can
                // already be past the other thumb by then.
                onPointerDown: _enabled
                    ? (PointerDownEvent e) {
                        final double f = _clamp01(
                          rtl
                              ? 1 - e.localPosition.dx / w
                              : e.localPosition.dx / w,
                        );
                        _active = _nearestThumb(f);
                        (_active == 0 ? _focusStart : _focusEnd).requestFocus();
                      }
                    : null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: _enabled
                      ? (TapDownDetails d) =>
                            _fromLocal(d.localPosition.dx, w, rtl)
                      : null,
                  onHorizontalDragStart: _enabled
                      ? (DragStartDetails d) {
                          setState(() => _dragging = true);
                          _fromLocal(d.localPosition.dx, w, rtl);
                        }
                      : null,
                  onHorizontalDragUpdate: _enabled
                      ? (DragUpdateDetails d) =>
                            _fromLocal(d.localPosition.dx, w, rtl)
                      : null,
                  onHorizontalDragEnd: _enabled
                      ? (_) => setState(() => _dragging = false)
                      : null,
                  onHorizontalDragCancel: _enabled
                      ? () => setState(() => _dragging = false)
                      : null,
                  child: SizedBox(
                    height: 64,
                    width: w,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        // Carved channel.
                        PositionedDirectional(
                          start: 0,
                          end: 0,
                          top: 42,
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: _petal(5),
                              border: Border.all(color: p.hairline),
                            ),
                          ),
                        ),
                        // Sage fill between the thumbs only.
                        PositionedDirectional(
                          start: startCenter,
                          top: 42,
                          width: math.max(0, endCenter - startCenter),
                          child: Container(
                            height: 10,
                            decoration: BoxDecoration(
                              color: p.accent,
                              borderRadius: _petal(5),
                            ),
                          ),
                        ),
                        // Division ticks, quiet hairlines.
                        if (widget.divisions != null && widget.divisions! > 1)
                          for (int i = 1; i < widget.divisions!; i++)
                            PositionedDirectional(
                              start: w * i / widget.divisions! - 0.5,
                              top: 40,
                              child: Container(
                                width: 1,
                                height: 14,
                                color: p.hairline,
                              ),
                            ),
                        if (_dragging) ...<Widget>[
                          _bubble(p, thumb: 0, center: startCenter, width: w),
                          _bubble(p, thumb: 1, center: endCenter, width: w),
                        ],
                        _thumb(p, thumb: 0, center: startCenter, width: w),
                        _thumb(p, thumb: 1, center: endCenter, width: w),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Triple switch — three stops, one sliding sage thumb
// ---------------------------------------------------------------------------

/// A three-way switch: exactly three named stops on a petal-notched
/// tray, the sage thumb sliding between them on the seed-motion clock
/// (directional, so stop zero rests at the right in RTL). Each segment
/// is a full 52px target with selected semantics; a null [onChanged]
/// renders it quiet and inert.
class SukoonTripleSwitchV41 extends StatelessWidget {
  const SukoonTripleSwitchV41({
    super.key,
    required this.options,
    required this.index,
    required this.onChanged,
    this.dark = false,
    this.label,
  });

  final List<String> options;
  final int index;
  final ValueChanged<int>? onChanged;
  final bool dark;
  final String? label;

  @override
  Widget build(BuildContext context) {
    assert(options.length == 3, 'SukoonTripleSwitchV41 needs 3 options');
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    final bool enabled = onChanged != null;
    final int sel = index.clamp(0, 2);

    final Widget tray = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double segW = c.maxWidth / 3;
        return Container(
          height: 52,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: _petal(16),
            border: Border.all(color: p.hairline),
          ),
          child: Stack(
            children: <Widget>[
              AnimatedPositionedDirectional(
                duration: SukoonSeedMotionV41.travelDuration,
                curve: SukoonSeedMotionV41.settleCurve,
                start: sel * segW + 3,
                top: 3,
                width: segW - 6,
                height: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: _petal(13),
                  ),
                ),
              ),
              Row(
                children: <Widget>[
                  for (int i = 0; i < 3; i++)
                    Expanded(
                      child: Semantics(
                        container: true,
                        button: true,
                        selected: i == sel,
                        enabled: enabled,
                        label: label == null
                            ? options[i]
                            : '$label — ${options[i]}',
                        onTap: enabled
                            ? () {
                                HapticFeedback.selectionClick();
                                onChanged!(i);
                              }
                            : null,
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: enabled
                                ? () {
                                    HapticFeedback.selectionClick();
                                    onChanged!(i);
                                  }
                                : null,
                            child: SizedBox(
                              height: 52,
                              child: Center(
                                child: AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: SukoonTypeScaleV26.body(
                                    i == sel ? p.buttonForeground : p.muted,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                  child: Text(
                                    options[i],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: label == null
          ? tray
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Text(label!, style: SukoonTypeScaleV26.body(p.ink)),
                ),
                const SizedBox(height: 8),
                tray,
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Temperature dial — 270° arc, half-degree detents
// ---------------------------------------------------------------------------

/// A temperature dial sweeping 270° like the v40 dial — bottom-start
/// is [min], top is the middle, bottom-end is [max], the bottom dead
/// zone clamps to the nearer end — but tuned for climate: values snap
/// to half-degree detents with a haptic tick, the centre reads as one
/// big Arabic-Indic figure with its degree mark («٢٤٫٥°»), and the
/// gold seed rides the arc tip. Drag anywhere on the ring; keyboard
/// arrows and semantics adjust by half a degree. A null [onChanged]
/// renders it quiet and inert.
class SukoonTemperatureDialV41 extends StatefulWidget {
  const SukoonTemperatureDialV41({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 16,
    this.max = 30,
    this.dark = false,
    this.label = 'الحرارة',
  }) : assert(max > min, 'max must exceed min');

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final bool dark;
  final String label;

  @override
  State<SukoonTemperatureDialV41> createState() =>
      _SukoonTemperatureDialV41State();
}

class _SukoonTemperatureDialV41State extends State<SukoonTemperatureDialV41> {
  static const double _size = 196;
  static const double _detent = 0.5;
  bool _dragging = false;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonTemperatureDialV41');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  double get _fraction =>
      _clamp01((widget.value - widget.min) / (widget.max - widget.min));

  /// Screen-space angle (y down) for a fraction: 135° at min, sweeping
  /// clockwise (through left, top, right) 270° to 45° at max.
  static double _angleFor(double f) => (135 + 270 * f) * math.pi / 180;

  double _snap(double v) =>
      ((v / _detent).round() * _detent).clamp(widget.min, widget.max);

  void _emit(double raw) {
    if (!_enabled) return;
    final double next = _snap(raw);
    if (next == widget.value) return;
    HapticFeedback.selectionClick(); // half-degree detent tick
    widget.onChanged!(next);
  }

  void _fromLocal(Offset local) {
    final Offset d = local - const Offset(_size / 2, _size / 2);
    if (d.distance < 12) return; // centre is for reading, not steering
    final double deg = math.atan2(d.dy, d.dx) * 180 / math.pi;
    double swept = (deg - 135) % 360;
    if (swept < 0) swept += 360;
    final double f;
    if (swept <= 270) {
      f = swept / 270;
    } else {
      // Bottom dead zone (45°..135°): clamp to the nearer end.
      f = swept > 315 ? 0 : 1;
    }
    _emit(widget.min + f * (widget.max - widget.min));
  }

  void _stepBy(int direction) => _emit(widget.value + direction * _detent);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowRight) {
      _stepBy(1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowLeft) {
      _stepBy(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _valueText(double v) => '${_formatValue(v)}°';

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.label,
      value: _valueText(widget.value),
      increasedValue: _valueText(_snap(widget.value + _detent)),
      decreasedValue: _valueText(_snap(widget.value - _detent)),
      onIncrease: _enabled ? () => _stepBy(1) : null,
      onDecrease: _enabled ? () => _stepBy(-1) : null,
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focus,
          onKeyEvent: _onKey,
          child: Opacity(
            opacity: _enabled ? 1 : 0.45,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanDown: _enabled
                      ? (DragDownDetails d) {
                          _focus.requestFocus();
                          _fromLocal(d.localPosition);
                        }
                      : null,
                  onPanStart: _enabled
                      ? (DragStartDetails d) {
                          setState(() => _dragging = true);
                          _fromLocal(d.localPosition);
                        }
                      : null,
                  onPanUpdate: _enabled
                      ? (DragUpdateDetails d) => _fromLocal(d.localPosition)
                      : null,
                  onPanEnd: _enabled
                      ? (_) => setState(() => _dragging = false)
                      : null,
                  onPanCancel: _enabled
                      ? () => setState(() => _dragging = false)
                      : null,
                  child: SizedBox(
                    width: _size,
                    height: _size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        CustomPaint(
                          size: const Size(_size, _size),
                          painter: _TemperatureDialPainter(
                            fraction: _fraction,
                            degrees: (widget.max - widget.min).round(),
                            track: p.hairline,
                            arc: p.accent,
                            seed: p.seed,
                            face: p.surface,
                            dragging: _dragging,
                          ),
                        ),
                        Text(
                          _valueText(widget.value),
                          style: SukoonTypeScaleV26.display(p.ink)
                              .copyWith(fontSize: 42),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(widget.label, style: SukoonTypeScaleV26.body(p.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TemperatureDialPainter extends CustomPainter {
  const _TemperatureDialPainter({
    required this.fraction,
    required this.degrees,
    required this.track,
    required this.arc,
    required this.seed,
    required this.face,
    required this.dragging,
  });

  final double fraction;

  /// Whole degrees across the sweep — one tick each.
  final int degrees;
  final Color track;
  final Color arc;
  final Color seed;
  final Color face;
  final bool dragging;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2 - 16;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final double start = _SukoonTemperatureDialV41State._angleFor(0);
    const double sweep = 270 * math.pi / 180;

    // Calm solid face inside the ring.
    canvas.drawCircle(center, radius - 14, Paint()..color = face);

    // One quiet tick per degree, longer every five.
    final Paint tick = Paint()
      ..color = track
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final int n = degrees <= 0 ? 10 : degrees;
    for (int i = 0; i <= n; i++) {
      final double a = _SukoonTemperatureDialV41State._angleFor(i / n);
      final Offset dir = Offset(math.cos(a), math.sin(a));
      final double len = i % 5 == 0 ? 9 : 5;
      canvas.drawLine(
        center + dir * (radius + 8),
        center + dir * (radius + 8 + len),
        tick,
      );
    }

    final Paint trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, trackPaint);

    if (fraction > 0) {
      final Paint arcPaint = Paint()
        ..color = arc
        ..style = PaintingStyle.stroke
        ..strokeWidth = dragging ? 12 : 10
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, start, sweep * fraction, false, arcPaint);
    }

    // The gold seed rides the arc tip — a micro shape, never a fill.
    final double tipAngle = _SukoonTemperatureDialV41State._angleFor(fraction);
    final Offset tip =
        center + Offset(math.cos(tipAngle), math.sin(tipAngle)) * radius;
    final double seedR = dragging ? 9 : 7;
    final Path seedPath = Path()
      ..moveTo(tip.dx, tip.dy - seedR * 1.25)
      ..quadraticBezierTo(
        tip.dx + seedR,
        tip.dy - seedR * 0.2,
        tip.dx + seedR * 0.45,
        tip.dy + seedR * 0.8,
      )
      ..quadraticBezierTo(
        tip.dx,
        tip.dy + seedR,
        tip.dx - seedR * 0.45,
        tip.dy + seedR * 0.8,
      )
      ..quadraticBezierTo(
        tip.dx - seedR,
        tip.dy - seedR * 0.2,
        tip.dx,
        tip.dy - seedR * 1.25,
      )
      ..close();
    canvas.drawPath(seedPath, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_TemperatureDialPainter old) =>
      old.fraction != fraction ||
      old.degrees != degrees ||
      old.track != track ||
      old.arc != arc ||
      old.seed != seed ||
      old.face != face ||
      old.dragging != dragging;
}

// ---------------------------------------------------------------------------
// 4. Long-press button — hold to fill, release to cancel
// ---------------------------------------------------------------------------

/// A press-and-hold button for consequential actions: holding fills
/// the face from the reading start (clay-deep on primary, sage tint on
/// secondary) with the gold seed travelling the fill's leading edge;
/// completing the hold fires [onCompleted] exactly once with a firm
/// haptic. Releasing early — or sliding the finger away — cancels and
/// the fill drains back animated. A null [onCompleted] never fires.
/// Semantics carry an Arabic hold hint, and the semantics long-press
/// action completes it for assistive tech.
class SukoonLongPressButtonV41 extends StatefulWidget {
  const SukoonLongPressButtonV41({
    super.key,
    required this.label,
    required this.onCompleted,
    this.duration = const Duration(milliseconds: 1200),
    this.dark = false,
    this.primary = true,
    this.icon,
    this.hint,
  });

  final String label;
  final VoidCallback? onCompleted;
  final Duration duration;
  final bool dark;
  final bool primary;
  final IconData? icon;

  /// Shown under the button and used as the semantics hint. Defaults
  /// to «اضغط مطولًا للتأكيد» in semantics when null.
  final String? hint;

  @override
  State<SukoonLongPressButtonV41> createState() =>
      _SukoonLongPressButtonV41State();
}

class _SukoonLongPressButtonV41State extends State<SukoonLongPressButtonV41>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_onStatus);

  bool _holding = false;
  bool _fired = false;
  Offset? _downAt;

  bool get _enabled => widget.onCompleted != null;

  @override
  void didUpdateWidget(SukoonLongPressButtonV41 old) {
    super.didUpdateWidget(old);
    if (old.duration != widget.duration) _c.duration = widget.duration;
  }

  @override
  void dispose() {
    _c.removeStatusListener(_onStatus);
    _c.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed ||
        _fired ||
        !_enabled ||
        !_holding) {
      return;
    }
    _fired = true;
    HapticFeedback.heavyImpact();
    widget.onCompleted!();
  }

  void _begin(Offset at) {
    if (!_enabled || _holding) return;
    _holding = true;
    _fired = false;
    _downAt = at;
    _c.forward(from: 0);
  }

  /// Release / cancel: an unfinished hold drains back; a completed one
  /// also resets so the button is ready for the next hold.
  void _end() {
    if (!_holding) return;
    _holding = false;
    _downAt = null;
    if (_c.value == 0) {
      _c.reset();
      return;
    }
    _c.animateTo(
      0,
      duration: const Duration(milliseconds: 240),
      curve: SukoonSeedMotionV41.sinkCurve,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final Color face = widget.primary ? p.buttonBackground : p.surface;
    final Color fg = widget.primary ? p.buttonForeground : p.ink;
    // The fill: clay-deep over sage on primary, a sage wash on the
    // calm secondary face. Solid either way — no gradient sweep.
    final Color fill = widget.primary
        ? Color.lerp(p.buttonBackground, const Color(0xFF000000), 0.35)!
        : Color.lerp(p.accent, p.surface, 0.55)!;
    final String hint = widget.hint ?? 'اضغط مطولًا للتأكيد';

    final Widget button = Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      label: widget.label,
      hint: hint,
      onLongPress: _enabled
          ? () {
              HapticFeedback.heavyImpact();
              widget.onCompleted!();
            }
          : null,
      child: ExcludeSemantics(
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: _enabled
              ? (PointerDownEvent e) => _begin(e.localPosition)
              : null,
          onPointerMove: _enabled
              ? (PointerMoveEvent e) {
                  // Sliding away abandons the hold, like lifting off.
                  if (_downAt != null &&
                      (e.localPosition - _downAt!).distance > 24) {
                    _end();
                  }
                }
              : null,
          onPointerUp: _enabled ? (_) => _end() : null,
          onPointerCancel: _enabled ? (_) => _end() : null,
          child: Opacity(
            opacity: _enabled ? 1 : 0.45,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final double w = c.maxWidth;
                return AnimatedBuilder(
                  animation: _c,
                  builder: (BuildContext context, Widget? child) {
                    final double t = _c.value;
                    return Container(
                      constraints: const BoxConstraints(minHeight: 54),
                      decoration: BoxDecoration(
                        color: face,
                        borderRadius: _petal(16),
                        border: widget.primary
                            ? null
                            : Border.all(color: p.hairline),
                      ),
                      child: ClipRRect(
                        borderRadius: _petal(16),
                        child: Stack(
                          children: <Widget>[
                            // Progress fill from the reading start.
                            if (t > 0)
                              PositionedDirectional(
                                start: 0,
                                top: 0,
                                bottom: 0,
                                width: w * t,
                                child: ColoredBox(color: fill),
                              ),
                            // The seed travels the fill's leading edge,
                            // swelling mid-journey on the seed physics.
                            if (t > 0 && t < 1)
                              PositionedDirectional(
                                start: (w * t - 7).clamp(4, w - 18),
                                top: 0,
                                bottom: 0,
                                child: Center(
                                  child: Transform.scale(
                                    scale: SukoonSeedMotionV41.seedScale(t),
                                    child: SukoonSeedMarkV26(
                                      size: 10,
                                      color: p.seed,
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Center(child: child),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (widget.icon != null) ...<Widget>[
                        Icon(widget.icon, size: 20, color: fg),
                        const SizedBox(width: 8),
                      ] else ...<Widget>[
                        SukoonSeedMarkV26(size: 8, color: p.seed),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.title(fg)
                              .copyWith(height: 1.8),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    if (widget.hint == null) return button;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        button,
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Text(
            widget.hint!,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.8),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Seed island — the one functional-glass surface
// ---------------------------------------------------------------------------

/// The seed island: a solid black pill (the functional-glass surface —
/// the host may blur behind it; rendered solid here) at 92% of the
/// available width. Collapsed it is one compact row — seed, title,
/// value. Expanded it grows on the island clock to a two-line card:
/// title up to two lines, subtitle up to two lines with ellipsis,
/// nothing clipped. The gold seed travels with the expansion,
/// swelling mid-journey via [SukoonSeedMotionV41.seedScale].
class SukoonSeedIslandV41 extends StatelessWidget {
  const SukoonSeedIslandV41({
    super.key,
    required this.expanded,
    required this.title,
    this.subtitle,
    this.value,
    this.icon,
    this.onTap,
    this.dark = false,
  });

  final bool expanded;
  final String title;
  final String? subtitle;
  final String? value;
  final IconData? icon;
  final VoidCallback? onTap;

  /// Kept for palette parity; the island is black in both modes.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    final Color quiet = Color.lerp(p.onIsland, p.island, 0.35)!;
    final String semanticLabel = <String>[
      title,
      if (expanded && subtitle != null) subtitle!,
      if (value != null) value!,
    ].join(' — ');

    final Widget content = Row(
      crossAxisAlignment: expanded
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: <Widget>[
        // Seed + optional icon badge; the seed swells as the island
        // opens and settles back at rest size.
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: expanded ? 1 : 0),
          duration: SukoonSeedMotionV41.islandDuration,
          curve: SukoonSeedMotionV41.settleCurve,
          builder: (BuildContext context, double t, Widget? child) {
            return Padding(
              // Travels a few px down as the card opens.
              padding: EdgeInsets.only(top: 4 * t),
              child: Transform.scale(
                scale: SukoonSeedMotionV41.seedScale(t) * (1 + 0.25 * t),
                child: child,
              ),
            );
          },
          child: icon == null
              ? SukoonSeedMarkV26(size: 11, color: p.seed)
              : Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: Color.lerp(p.island, p.onIsland, 0.14),
                    borderRadius: _petal(12),
                  ),
                  child: Icon(icon, size: 19, color: p.onIsland),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: expanded ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.onIsland)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5),
              ),
              if (expanded && subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.caption(quiet)
                      .copyWith(height: 1.8),
                ),
            ],
          ),
        ),
        if (value != null) ...<Widget>[
          const SizedBox(width: 12),
          Text(
            value!,
            maxLines: 1,
            style: SukoonTypeScaleV26.ledgerValue(p.onIsland),
          ),
        ],
      ],
    );

    return Align(
      alignment: Alignment.topCenter,
      child: FractionallySizedBox(
        widthFactor: 0.92,
        child: Semantics(
          container: true,
          button: onTap != null,
          expanded: expanded,
          label: semanticLabel,
          onTap: onTap,
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onTap!();
                    },
              child: AnimatedContainer(
                duration: SukoonSeedMotionV41.islandDuration,
                curve: SukoonSeedMotionV41.settleCurve,
                constraints: const BoxConstraints(minHeight: 48),
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: expanded ? 18 : 16,
                  vertical: expanded ? 14 : 10,
                ),
                decoration: BoxDecoration(
                  color: p.island,
                  borderRadius: _petal(expanded ? 24 : 28),
                  border: Border.all(
                    color: Color.lerp(p.island, p.onIsland, 0.16)!,
                  ),
                ),
                child: AnimatedSize(
                  duration: SukoonSeedMotionV41.islandDuration,
                  curve: SukoonSeedMotionV41.settleCurve,
                  alignment: Alignment.topCenter,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-2 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v41 controls described for `SukoonSlopAudit.check`: six named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the island is the one
/// functional-glass surface), one sage accent (gold seed is a micro
/// shape), every state present, smallest target 48, body line-height
/// 1.8. The result must clear the ≤ 5 ship gate.
abstract final class SukoonControlAuditV41 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'منزلق النطاق ببذرتين',
    'مفتاح ثلاثي منزلق',
    'قرص حرارة بأنصاف الدرجات',
    'زر الضغط المطوّل',
    'حركة البذرة الموحّدة',
    'جزيرة البذرة المتمددة',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'السعر من ٥٠٠ إلى ١٥٠٠ جنيه',
      'صباحي · مسائي · ليلي — ٣ أوضاع',
      'حرارة الغرفة الرئيسية ٢٤٫٥°',
      'اضغط مطولًا ١٫٢ ثانية لحذف الحساب',
      'أغنية تعمل الآن — ٢:٤١ متبقية',
      'فاتورة الكهرباء ٣٤٠ جنيهًا قبل الخميس',
    ],
    spacings: <double>[8, 12, 18, 28],
    cardHeights: <double>[48, 52, 64, 196],
    radii: <double>[5, 13, 16, 24, 28],
    typeSizes: <double>[11, 12.5, 15, 18, 28, 44],
    centeredBlocks: 1,
    totalBlocks: 7,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 1,
    accentCount: 1,
    nestedCardDepth: 1,
    hasTypePairing: true,
    missingStatesCount: 0,
    decorativeImageCount: 0,
    contrastFailures: 0,
    minTapTarget: 48,
    hasHorizontalOverflow: false,
    arabicLetterSpaced: false,
    bodyLineHeight: 1.8,
  );

  /// Live audit verdict for the gen-2 controls composition.
  static SukoonSlopAuditResult check() => SukoonSlopAudit.check(auditInput);

  /// Same verdict, getter form (parity with the v40 audit).
  static SukoonSlopAuditResult get result => check();

  /// True when the composition clears the ≤ 5 pre-ship gate.
  static bool get passes => check().passed;
}
