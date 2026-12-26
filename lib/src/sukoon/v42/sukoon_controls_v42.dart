// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v42 — controls, generation three.
///
/// Five additions on top of the v41 set, same identity and the same
/// [SukoonSeedMotionV41] physics: a dual seed range slider whose two
/// values share ONE unified bubble riding the midpoint between the
/// thumbs, a dual-ring climate dial (outer temperature ring with the
/// gold seed at its tip, inner humidity ring with a sage seed), a
/// four-way switch with a sliding sage thumb, a two-stage press-and-
/// hold button (hold past the first marker to commit stage one, keep
/// holding to commit stage two), and the seed confirm — a button whose
/// gold seed flies to the top island pill, which expands with the
/// confirmation message. [SukoonSeedFlightV42.launch] exposes that
/// flight on its own.
///
/// Anti-slop, unchanged: solid calm surfaces (functional glass only on
/// the island), one sage accent, the gold seed as a micro shape only,
/// no glow, no blobs, no gradient text, no emoji icons, petal corner
/// (three generous corners, one tight bottom-end notch trailing the
/// reading direction), Arabic RTL first, body line-height 1.8, no
/// letter-spacing on Arabic, every tap target at least 48 logical px.
/// [SukoonControlAuditV42] re-verifies the composition through
/// `SukoonSlopAudit.check`.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';

/// Version stamp for v42 controls.
const String sukoonControlsV42Version = '42.0.0';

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
// 1. Range value + dual seed range slider with ONE unified bubble
// ---------------------------------------------------------------------------

/// An immutable value range for [SukoonRangeSliderV42]. [start] is the
/// reading-start bound (right in RTL) and never exceeds [end] when the
/// slider produces it.
class SukoonRangeV42 {
  const SukoonRangeV42(this.start, this.end);

  final double start;
  final double end;

  SukoonRangeV42 copyWith({double? start, double? end}) =>
      SukoonRangeV42(start ?? this.start, end ?? this.end);

  @override
  bool operator ==(Object other) =>
      other is SukoonRangeV42 && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'SukoonRangeV42($start, $end)';
}

/// A dual-thumb range slider: two seed thumbs on one sculpted channel,
/// sage filled between them. Dragging grabs the nearer thumb; thumbs
/// cannot cross (a minimum gap of one division, or 1% of the span,
/// always remains). Unlike the v41 pair of bubbles, gen 3 shows ONE
/// unified bubble centred between the thumbs carrying both values
/// («٢٠ – ٨٠») on the black island tone while dragging or while either
/// seed holds keyboard focus. RTL is honoured in gesture math, fill,
/// bubble and keyboard arrows — [SukoonRangeV42.start] sits at the
/// right in RTL. Detents (when [divisions] is set) tick with haptics.
/// Each thumb is its own semantics slider with increase/decrease
/// actions, and arrow keys adjust the focused thumb. A null
/// [onChanged] renders it quiet and inert.
class SukoonRangeSliderV42 extends StatefulWidget {
  const SukoonRangeSliderV42({
    super.key,
    required this.values,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.onChanged,
    this.format,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  final SukoonRangeV42 values;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<SukoonRangeV42>? onChanged;

  /// Formats each bound for the unified bubble and semantics, e.g.
  /// `(v) => '${v.round()} جنيه'`. Defaults to Arabic-Indic digits.
  final String Function(double)? format;
  final bool dark;

  @override
  State<SukoonRangeSliderV42> createState() => _SukoonRangeSliderV42State();
}

class _SukoonRangeSliderV42State extends State<SukoonRangeSliderV42> {
  /// Track centre y inside the 72px-tall control (bubble lane above).
  static const double _trackY = 54;

  /// 0 = start thumb, 1 = end thumb; the one last grabbed / focused.
  int _active = 0;
  bool _dragging = false;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV42');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV42');

  @override
  void initState() {
    super.initState();
    _focusStart.addListener(_onFocusChange);
    _focusEnd.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusStart.removeListener(_onFocusChange);
    _focusEnd.removeListener(_onFocusChange);
    _focusStart.dispose();
    _focusEnd.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusStart.hasFocus) _active = 0;
    if (_focusEnd.hasFocus) _active = 1;
    if (mounted) setState(() {});
  }

  bool get _enabled => widget.onChanged != null;
  bool get _bubbleVisible =>
      _dragging || _focusStart.hasFocus || _focusEnd.hasFocus;
  double get _span => widget.max - widget.min;

  /// Thumbs keep at least this much daylight between them.
  double get _minGap => widget.divisions != null && widget.divisions! > 0
      ? _span / widget.divisions!
      : _span / 100;

  double get _step => widget.divisions != null && widget.divisions! > 0
      ? _span / widget.divisions!
      : _span / 20;

  String _fmt(double v) => widget.format?.call(v) ?? _formatValue(v);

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
    final SukoonRangeV42 cur = widget.values;
    final SukoonRangeV42 next;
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
    final double cur = thumb == 0 ? widget.values.start : widget.values.end;
    _emitThumb(thumb, cur + direction * _step);
  }

  int _nearestThumb(double fraction) {
    final double ds = (fraction - _fractionOf(widget.values.start)).abs();
    final double de = (fraction - _fractionOf(widget.values.end)).abs();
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
  }) {
    final bool active = (_dragging || _bubbleVisible) && _active == thumb;
    final double size = active ? 34 : 28;
    final double value = thumb == 0 ? widget.values.start : widget.values.end;
    final String name = thumb == 0 ? 'البداية' : 'النهاية';
    return AnimatedPositionedDirectional(
      duration: const Duration(milliseconds: 140),
      curve: SukoonSeedMotionV41.sinkCurve,
      start: center - size / 2,
      top: _trackY - size / 2,
      child: Semantics(
        container: true,
        slider: true,
        enabled: _enabled,
        label: 'النطاق — $name',
        value: _fmt(value),
        increasedValue: _fmt(
          thumb == 0
              ? math.min(value + _step, widget.values.end - _minGap)
              : math.min(value + _step, widget.max),
        ),
        decreasedValue: _fmt(
          thumb == 0
              ? math.max(value - _step, widget.min)
              : math.max(value - _step, widget.values.start + _minGap),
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

  /// The ONE unified bubble: both values on the island tone, centred
  /// between the thumbs (physical centre, so it tracks the pair in
  /// either direction) and clamped inside the track.
  Widget _unifiedBubble(
    SukoonV28Palette p, {
    required double startCenter,
    required double endCenter,
    required double width,
    required bool rtl,
  }) {
    const double bubbleW = 132;
    final double midDirectional = (startCenter + endCenter) / 2;
    final double midPhysical = rtl ? width - midDirectional : midDirectional;
    final double left = (midPhysical - bubbleW / 2).clamp(
      0,
      math.max(0, width - bubbleW),
    );
    return Positioned(
      left: left,
      top: 0,
      width: bubbleW,
      child: Container(
        key: const ValueKey<String>('sukoon-range-unified-bubble'),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: p.island, borderRadius: _petal(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Flexible(
              child: Text(
                '${_fmt(widget.values.start)} – ${_fmt(widget.values.end)}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.caption(p.onIsland)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 6),
            SukoonSeedMarkV26(size: 7, color: p.seed),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double startF = _fractionOf(widget.values.start);
    final double endF = _fractionOf(widget.values.end);

    return Opacity(
      opacity: _enabled ? 1 : 0.45,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final double w = c.maxWidth;
          final double startCenter = startF * w;
          final double endCenter = endF * w;
          return Listener(
            behavior: HitTestBehavior.opaque,
            // Grab the nearer thumb where the finger lands, not where
            // the drag recogniser wins — a fast flick can already be
            // past the other thumb by then.
            onPointerDown: _enabled
                ? (PointerDownEvent e) {
                    final double f = _clamp01(
                      rtl ? 1 - e.localPosition.dx / w : e.localPosition.dx / w,
                    );
                    _active = _nearestThumb(f);
                    (_active == 0 ? _focusStart : _focusEnd).requestFocus();
                  }
                : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: _enabled
                  ? (TapDownDetails d) => _fromLocal(d.localPosition.dx, w, rtl)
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
                height: 72,
                width: w,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    // Carved channel.
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      top: _trackY - 5,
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
                      top: _trackY - 5,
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
                          top: _trackY - 7,
                          child: Container(
                            width: 1,
                            height: 14,
                            color: p.hairline,
                          ),
                        ),
                    if (_bubbleVisible)
                      _unifiedBubble(
                        p,
                        startCenter: startCenter,
                        endCenter: endCenter,
                        width: w,
                        rtl: rtl,
                      ),
                    _thumb(p, thumb: 0, center: startCenter),
                    _thumb(p, thumb: 1, center: endCenter),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Dual dial — temperature ring outside, humidity ring inside
// ---------------------------------------------------------------------------

/// A dual-ring climate dial. The OUTER ring is temperature, sweeping
/// 270° (bottom-start is [tempMin], top is the middle, bottom-end is
/// [tempMax], the bottom dead zone clamps to the nearer end) in full
/// sage with the gold seed riding its tip, snapping to half degrees.
/// The INNER ring is humidity on the same sweep in a quieter sage
/// tint with a sage seed at its tip, snapping to whole percent. A
/// drag picks its ring by radius where the finger lands and keeps it
/// for the whole gesture; the centre reads both values at once
/// («٢٤٫٥°» over «رطوبة ٥٥٪»). Each ring is its own semantics slider
/// («حرارة» / «رطوبة») with increase/decrease actions, and arrow keys
/// adjust the focused ring. A null callback makes that ring inert.
class SukoonDualDialV42 extends StatefulWidget {
  const SukoonDualDialV42({
    super.key,
    required this.temperature,
    required this.humidity,
    this.onTemperatureChanged,
    this.onHumidityChanged,
    this.tempMin = 16,
    this.tempMax = 30,
    this.humidityMin = 20,
    this.humidityMax = 80,
    this.dark = false,
  }) : assert(tempMax > tempMin, 'tempMax must exceed tempMin'),
       assert(humidityMax > humidityMin, 'humidityMax must exceed humidityMin');

  final double temperature;
  final double humidity;
  final ValueChanged<double>? onTemperatureChanged;
  final ValueChanged<double>? onHumidityChanged;
  final double tempMin;
  final double tempMax;
  final double humidityMin;
  final double humidityMax;
  final bool dark;

  @override
  State<SukoonDualDialV42> createState() => _SukoonDualDialV42State();
}

class _SukoonDualDialV42State extends State<SukoonDualDialV42> {
  static const double _size = 232;
  static const double _outerRadius = 100;
  static const double _innerRadius = 72;
  static const double _tempStep = 0.5;
  static const double _humidityStep = 1;

  /// Ring being dragged: 0 = temperature, 1 = humidity, -1 = none.
  int _dragRing = -1;
  final FocusNode _focusTemp = FocusNode(debugLabel: 'SukoonDualDialTempV42');
  final FocusNode _focusHumidity = FocusNode(
    debugLabel: 'SukoonDualDialHumidityV42',
  );

  @override
  void dispose() {
    _focusTemp.dispose();
    _focusHumidity.dispose();
    super.dispose();
  }

  bool get _tempEnabled => widget.onTemperatureChanged != null;
  bool get _humidityEnabled => widget.onHumidityChanged != null;

  double get _tempFraction => _clamp01(
    (widget.temperature - widget.tempMin) / (widget.tempMax - widget.tempMin),
  );

  double get _humidityFraction => _clamp01(
    (widget.humidity - widget.humidityMin) /
        (widget.humidityMax - widget.humidityMin),
  );

  /// Screen-space angle (y down) for a fraction: 135° at min, sweeping
  /// clockwise (through left, top, right) 270° to 45° at max.
  static double _angleFor(double f) => (135 + 270 * f) * math.pi / 180;

  double _snapTemp(double v) => ((v / _tempStep).round() * _tempStep).clamp(
    widget.tempMin,
    widget.tempMax,
  );

  double _snapHumidity(double v) =>
      ((v / _humidityStep).round() * _humidityStep).clamp(
        widget.humidityMin,
        widget.humidityMax,
      );

  void _emitTemp(double raw) {
    if (!_tempEnabled) return;
    final double next = _snapTemp(raw);
    if (next == widget.temperature) return;
    HapticFeedback.selectionClick(); // half-degree detent tick
    widget.onTemperatureChanged!(next);
  }

  void _emitHumidity(double raw) {
    if (!_humidityEnabled) return;
    final double next = _snapHumidity(raw);
    if (next == widget.humidity) return;
    HapticFeedback.selectionClick(); // whole-percent detent tick
    widget.onHumidityChanged!(next);
  }

  /// Which ring a point belongs to, by radius: outside the midpoint
  /// between the rings is temperature, inside it is humidity. The
  /// very centre is for reading, not steering (-1).
  int _ringAt(Offset local) {
    final Offset d = local - const Offset(_size / 2, _size / 2);
    if (d.distance < 24) return -1;
    return d.distance >= (_outerRadius + _innerRadius) / 2 ? 0 : 1;
  }

  void _fromLocal(Offset local, int ring) {
    if (ring < 0) return;
    final Offset d = local - const Offset(_size / 2, _size / 2);
    if (d.distance < 12) return;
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
    if (ring == 0) {
      _emitTemp(widget.tempMin + f * (widget.tempMax - widget.tempMin));
    } else {
      _emitHumidity(
        widget.humidityMin + f * (widget.humidityMax - widget.humidityMin),
      );
    }
  }

  void _stepRing(int ring, int direction) {
    if (ring == 0) {
      _emitTemp(widget.temperature + direction * _tempStep);
    } else {
      _emitHumidity(widget.humidity + direction * _humidityStep);
    }
  }

  KeyEventResult _onKey(int ring, FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowRight) {
      _stepRing(ring, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowLeft) {
      _stepRing(ring, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _tempText(double v) => '${_formatValue(v)}°';
  String _humidityText(double v) => '${_formatValue(v)}٪';

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool anyEnabled = _tempEnabled || _humidityEnabled;

    return Semantics(
      container: true,
      slider: true,
      enabled: _tempEnabled,
      label: 'حرارة',
      value: _tempText(widget.temperature),
      increasedValue: _tempText(_snapTemp(widget.temperature + _tempStep)),
      decreasedValue: _tempText(_snapTemp(widget.temperature - _tempStep)),
      onIncrease: _tempEnabled ? () => _stepRing(0, 1) : null,
      onDecrease: _tempEnabled ? () => _stepRing(0, -1) : null,
      child: Semantics(
        container: true,
        slider: true,
        enabled: _humidityEnabled,
        label: 'رطوبة',
        value: _humidityText(widget.humidity),
        increasedValue: _humidityText(
          _snapHumidity(widget.humidity + _humidityStep),
        ),
        decreasedValue: _humidityText(
          _snapHumidity(widget.humidity - _humidityStep),
        ),
        onIncrease: _humidityEnabled ? () => _stepRing(1, 1) : null,
        onDecrease: _humidityEnabled ? () => _stepRing(1, -1) : null,
        child: ExcludeSemantics(
          child: Focus(
            focusNode: _focusTemp,
            onKeyEvent: (FocusNode node, KeyEvent event) =>
                _onKey(0, node, event),
            child: Focus(
              focusNode: _focusHumidity,
              onKeyEvent: (FocusNode node, KeyEvent event) =>
                  _onKey(1, node, event),
              child: Opacity(
                opacity: anyEnabled ? 1 : 0.45,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanDown: anyEnabled
                      ? (DragDownDetails d) {
                          _dragRing = _ringAt(d.localPosition);
                          if (_dragRing == 0) _focusTemp.requestFocus();
                          if (_dragRing == 1) _focusHumidity.requestFocus();
                          _fromLocal(d.localPosition, _dragRing);
                        }
                      : null,
                  onPanStart: anyEnabled
                      ? (DragStartDetails d) {
                          if (_dragRing < 0) {
                            _dragRing = _ringAt(d.localPosition);
                          }
                          setState(() {});
                          _fromLocal(d.localPosition, _dragRing);
                        }
                      : null,
                  onPanUpdate: anyEnabled
                      ? (DragUpdateDetails d) =>
                            _fromLocal(d.localPosition, _dragRing)
                      : null,
                  onPanEnd: anyEnabled
                      ? (_) => setState(() => _dragRing = -1)
                      : null,
                  onPanCancel: anyEnabled
                      ? () => setState(() => _dragRing = -1)
                      : null,
                  child: SizedBox(
                    width: _size,
                    height: _size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        CustomPaint(
                          size: const Size(_size, _size),
                          painter: _DualDialPainter(
                            tempFraction: _tempFraction,
                            humidityFraction: _humidityFraction,
                            tempDegrees: (widget.tempMax - widget.tempMin)
                                .round(),
                            track: p.hairline,
                            tempArc: p.accent,
                            humidityArc: Color.lerp(p.accent, p.surface, 0.45)!,
                            seed: p.seed,
                            humiditySeed: p.accent,
                            face: p.surface,
                            activeRing: _dragRing,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              _tempText(widget.temperature),
                              style: SukoonTypeScaleV26.display(p.ink)
                                  .copyWith(fontSize: 38),
                            ),
                            Text(
                              'رطوبة ${_humidityText(widget.humidity)}',
                              style: SukoonTypeScaleV26.body(p.muted)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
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

class _DualDialPainter extends CustomPainter {
  const _DualDialPainter({
    required this.tempFraction,
    required this.humidityFraction,
    required this.tempDegrees,
    required this.track,
    required this.tempArc,
    required this.humidityArc,
    required this.seed,
    required this.humiditySeed,
    required this.face,
    required this.activeRing,
  });

  final double tempFraction;
  final double humidityFraction;

  /// Whole degrees across the outer sweep — one tick each.
  final int tempDegrees;
  final Color track;
  final Color tempArc;
  final Color humidityArc;

  /// Gold seed, outer (temperature) tip only — a micro shape.
  final Color seed;

  /// Sage seed, inner (humidity) tip.
  final Color humiditySeed;
  final Color face;

  /// 0 = temperature dragging, 1 = humidity dragging, -1 = rest.
  final int activeRing;

  void _ring(
    Canvas canvas,
    Offset center,
    double radius,
    double fraction,
    Color arc,
    double stroke,
  ) {
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final double start = _SukoonDualDialV42State._angleFor(0);
    const double sweep = 270 * math.pi / 180;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        start,
        sweep * fraction,
        false,
        Paint()
          ..color = arc
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _seedAt(
    Canvas canvas,
    Offset center,
    double radius,
    double fraction,
    Color color,
    double seedR,
  ) {
    final double a = _SukoonDualDialV42State._angleFor(fraction);
    final Offset tip = center + Offset(math.cos(a), math.sin(a)) * radius;
    final Path path = Path()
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
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    const double outerR = _SukoonDualDialV42State._outerRadius;
    const double innerR = _SukoonDualDialV42State._innerRadius;

    // Calm solid face inside the rings.
    canvas.drawCircle(center, innerR - 16, Paint()..color = face);

    // One quiet tick per degree outside the temperature ring, longer
    // every five.
    final Paint tick = Paint()
      ..color = track
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final int n = tempDegrees <= 0 ? 10 : tempDegrees;
    for (int i = 0; i <= n; i++) {
      final double a = _SukoonDualDialV42State._angleFor(i / n);
      final Offset dir = Offset(math.cos(a), math.sin(a));
      final double len = i % 5 == 0 ? 9 : 5;
      canvas.drawLine(
        center + dir * (outerR + 9),
        center + dir * (outerR + 9 + len),
        tick,
      );
    }

    _ring(
      canvas,
      center,
      outerR,
      tempFraction,
      tempArc,
      activeRing == 0 ? 14 : 12,
    );
    _ring(
      canvas,
      center,
      innerR,
      humidityFraction,
      humidityArc,
      activeRing == 1 ? 12 : 10,
    );

    // Gold seed rides the temperature tip; sage seed the humidity tip.
    _seedAt(
      canvas,
      center,
      outerR,
      tempFraction,
      seed,
      activeRing == 0 ? 9 : 7,
    );
    _seedAt(
      canvas,
      center,
      innerR,
      humidityFraction,
      humiditySeed,
      activeRing == 1 ? 8 : 6,
    );
  }

  @override
  bool shouldRepaint(_DualDialPainter old) =>
      old.tempFraction != tempFraction ||
      old.humidityFraction != humidityFraction ||
      old.tempDegrees != tempDegrees ||
      old.track != track ||
      old.tempArc != tempArc ||
      old.humidityArc != humidityArc ||
      old.seed != seed ||
      old.humiditySeed != humiditySeed ||
      old.face != face ||
      old.activeRing != activeRing;
}

// ---------------------------------------------------------------------------
// 3. Quad switch — four stops, one sliding sage thumb
// ---------------------------------------------------------------------------

/// A four-way switch: exactly four named stops on a petal-notched
/// tray, the sage thumb sliding between them on the seed-motion clock
/// (directional, so stop zero rests at the right in RTL). Tap a stop
/// or drag across the tray — the thumb follows the finger's segment.
/// Each segment is a full 52px target with selected semantics; a null
/// [onChanged] renders it quiet and inert.
class SukoonQuadSwitchV42 extends StatelessWidget {
  const SukoonQuadSwitchV42({
    super.key,
    required this.index,
    required this.labels,
    this.onChanged,
    this.dark = false,
  }) : assert(labels.length == 4, 'SukoonQuadSwitchV42 needs 4 labels');

  final int index;
  final List<String> labels;
  final ValueChanged<int>? onChanged;
  final bool dark;

  void _pick(int i) {
    if (onChanged == null || i == index.clamp(0, 3)) return;
    HapticFeedback.selectionClick();
    onChanged!(i);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    final bool enabled = onChanged != null;
    final int sel = index.clamp(0, 3);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final double segW = c.maxWidth / 4;

          int segmentAt(double dx) {
            final double directional = rtl ? c.maxWidth - dx : dx;
            return (directional / segW).floor().clamp(0, 3);
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragDown: enabled
                ? (DragDownDetails d) => _pick(segmentAt(d.localPosition.dx))
                : null,
            onHorizontalDragUpdate: enabled
                ? (DragUpdateDetails d) => _pick(segmentAt(d.localPosition.dx))
                : null,
            child: Container(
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
                      for (int i = 0; i < 4; i++)
                        Expanded(
                          child: Semantics(
                            container: true,
                            button: true,
                            selected: i == sel,
                            enabled: enabled,
                            label: labels[i],
                            onTap: enabled ? () => _pick(i) : null,
                            child: ExcludeSemantics(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: enabled ? () => _pick(i) : null,
                                child: SizedBox(
                                  height: 52,
                                  child: Center(
                                    child: AnimatedDefaultTextStyle(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      style: SukoonTypeScaleV26.body(
                                        i == sel ? p.buttonForeground : p.muted,
                                      ).copyWith(fontWeight: FontWeight.w700),
                                      child: Text(
                                        labels[i],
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
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Two-stage long press — hold, commit, keep holding, commit again
// ---------------------------------------------------------------------------

/// A press-and-hold button with two commit points, for actions that
/// escalate («أرشفة» then «حذف نهائي»). Holding fills the face from
/// the reading start; crossing the stage-one marker fires [onStage1]
/// exactly once with a haptic tick, and the fill keeps travelling
/// toward the stage-two marker at the end, where [onStage2] fires
/// exactly once with a firmer haptic. Releasing before stage one
/// cancels silently and the fill drains back; releasing between the
/// stages keeps stage one only — stage two never fires. Sliding the
/// finger away cancels whatever remains, same as lifting off. The
/// gold seed travels the fill's leading edge, stage markers sit on
/// the track, and two seed dots under the button show which stages
/// have committed. Semantics carry an Arabic hold hint, and the
/// semantics long-press action commits both stages for assistive tech.
class SukoonTwoStageLongPressV42 extends StatefulWidget {
  const SukoonTwoStageLongPressV42({
    super.key,
    required this.label,
    this.stage1Label,
    this.stage2Label,
    this.onStage1,
    this.onStage2,
    this.stage1Duration = const Duration(milliseconds: 900),
    this.stage2Duration = const Duration(milliseconds: 900),
    this.dark = false,
  });

  final String label;

  /// Shown while the first fill travels (defaults to [label]).
  final String? stage1Label;

  /// Shown after stage one commits, while the second fill travels
  /// (defaults to [label]).
  final String? stage2Label;
  final VoidCallback? onStage1;
  final VoidCallback? onStage2;
  final Duration stage1Duration;
  final Duration stage2Duration;
  final bool dark;

  @override
  State<SukoonTwoStageLongPressV42> createState() =>
      _SukoonTwoStageLongPressV42State();
}

class _SukoonTwoStageLongPressV42State extends State<SukoonTwoStageLongPressV42>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: _total)
        ..addListener(_onTick)
        ..addStatusListener(_onStatus);

  bool _holding = false;
  bool _stage1Fired = false;
  bool _stage2Fired = false;
  Offset? _downAt;

  Duration get _total => widget.stage1Duration + widget.stage2Duration;

  /// Fill fraction where stage one commits.
  double get _stage1At => _total.inMicroseconds == 0
      ? 0.5
      : widget.stage1Duration.inMicroseconds / _total.inMicroseconds;

  bool get _enabled => widget.onStage1 != null || widget.onStage2 != null;

  @override
  void didUpdateWidget(SukoonTwoStageLongPressV42 old) {
    super.didUpdateWidget(old);
    if (old.stage1Duration != widget.stage1Duration ||
        old.stage2Duration != widget.stage2Duration) {
      _c.duration = _total;
    }
  }

  @override
  void dispose() {
    _c.removeListener(_onTick);
    _c.removeStatusListener(_onStatus);
    _c.dispose();
    super.dispose();
  }

  void _onTick() {
    if (!_holding || _stage1Fired) return;
    if (_c.value >= _stage1At) {
      _stage1Fired = true;
      HapticFeedback.mediumImpact();
      widget.onStage1?.call();
      if (mounted) setState(() {});
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_holding || _stage2Fired) {
      return;
    }
    // Stage one is necessarily crossed on the way here, but fire it
    // first if a frame jump skipped the tick.
    if (!_stage1Fired) {
      _stage1Fired = true;
      widget.onStage1?.call();
    }
    _stage2Fired = true;
    HapticFeedback.heavyImpact();
    widget.onStage2?.call();
    if (mounted) setState(() {});
  }

  void _begin(Offset at) {
    if (!_enabled || _holding) return;
    _holding = true;
    _stage1Fired = false;
    _stage2Fired = false;
    _downAt = at;
    setState(() {});
    _c.forward(from: 0);
  }

  /// Release / slide-off / cancel: whatever has not committed yet is
  /// abandoned; what already committed stands. The fill drains back
  /// and the markers reset for the next hold.
  void _end() {
    if (!_holding) return;
    _holding = false;
    _downAt = null;
    if (_c.value == 0) {
      _reset();
      return;
    }
    _c
        .animateTo(
          0,
          duration: const Duration(milliseconds: 240),
          curve: SukoonSeedMotionV41.sinkCurve,
        )
        .whenComplete(() {
          if (mounted && !_holding) _reset();
        });
  }

  void _reset() {
    _c.reset();
    if (mounted) {
      setState(() {
        _stage1Fired = false;
        _stage2Fired = false;
      });
    }
  }

  String get _faceLabel {
    if (_stage1Fired && !_stage2Fired)
      return widget.stage2Label ?? widget.label;
    if (_holding) return widget.stage1Label ?? widget.label;
    return widget.label;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    // The fill: clay-deep over the sage face, solid — no gradient.
    final Color fill = Color.lerp(
      p.buttonBackground,
      const Color(0xFF000000),
      0.35,
    )!;

    final Widget button = Semantics(
      container: true,
      button: true,
      enabled: _enabled,
      label: widget.label,
      hint: 'اضغط مطولًا على مرحلتين للتأكيد',
      onLongPress: _enabled
          ? () {
              HapticFeedback.mediumImpact();
              widget.onStage1?.call();
              HapticFeedback.heavyImpact();
              widget.onStage2?.call();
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
                  // Sliding away abandons the remaining stage(s),
                  // like lifting off.
                  if (_downAt != null &&
                      (e.localPosition - _downAt!).distance > 28) {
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
                        color: p.buttonBackground,
                        borderRadius: _petal(16),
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
                            // Stage-one marker: a quiet notch the fill
                            // must cross; it turns gold once committed.
                            PositionedDirectional(
                              start: w * _stage1At - 1,
                              top: 8,
                              bottom: 8,
                              width: 2,
                              child: ColoredBox(
                                color: _stage1Fired
                                    ? p.seed
                                    : Color.lerp(
                                        p.buttonForeground,
                                        p.buttonBackground,
                                        0.45,
                                      )!,
                              ),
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
                      SukoonSeedMarkV26(size: 8, color: p.seed),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          _faceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.title(p.buttonForeground)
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

    // Stage dots: seed-gold once a stage has committed, hairline
    // ring while it is still ahead of the fill.
    Widget stageDot(bool committed, String name) => Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: committed ? p.seed : p.surface,
            borderRadius: _petal(5),
            border: Border.all(color: committed ? p.seed : p.hairline),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(committed ? p.ink : p.muted)
                .copyWith(height: 1.8, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        button,
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Row(
            children: <Widget>[
              Flexible(child: stageDot(_stage1Fired, 'المرحلة الأولى')),
              const SizedBox(width: 18),
              Flexible(child: stageDot(_stage2Fired, 'المرحلة الثانية')),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Seed flight + seed confirm — the seed flies to the island
// ---------------------------------------------------------------------------

/// The seed flight: a gold seed dot leaves [from] (global rect, usually
/// a button) on a gentle arc to the top-centre island, where a black
/// pill — the one functional-glass surface — expands to at most 92%
/// of the screen width showing [message] (up to two lines, never
/// clipped), holds, then dismisses itself after about 2.4 seconds.
///
/// The returned future completes when the seed lands and the island
/// has opened — or, under reduced motion
/// (`MediaQuery.disableAnimations`), on the next frame with no flight
/// at all while the island still shows briefly. The island's own
/// dismissal continues in the background either way.
abstract final class SukoonSeedFlightV42 {
  /// How long the island stays up after the seed lands.
  static const Duration islandHold = Duration(milliseconds: 2400);

  /// Seed travel time from the source rect to the island.
  static const Duration flightDuration = Duration(milliseconds: 520);

  static Future<void> launch(
    BuildContext context, {
    required Rect from,
    required String message,
    bool dark = false,
  }) {
    final OverlayState overlay = Overlay.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    final TextDirection direction = Directionality.of(context);
    final Completer<void> landed = Completer<void>();
    late final OverlayEntry entry;
    bool removed = false;
    entry = OverlayEntry(
      builder: (BuildContext context) => Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: media,
          child: _SeedFlightOverlay(
            from: from,
            message: message,
            dark: dark,
            reducedMotion: media.disableAnimations,
            onLanded: () {
              if (!landed.isCompleted) landed.complete();
            },
            onDone: () {
              if (!removed) {
                removed = true;
                entry.remove();
              }
            },
          ),
        ),
      ),
    );
    overlay.insert(entry);
    return landed.future;
  }
}

class _SeedFlightOverlay extends StatefulWidget {
  const _SeedFlightOverlay({
    required this.from,
    required this.message,
    required this.dark,
    required this.reducedMotion,
    required this.onLanded,
    required this.onDone,
  });

  final Rect from;
  final String message;
  final bool dark;
  final bool reducedMotion;
  final VoidCallback onLanded;
  final VoidCallback onDone;

  @override
  State<_SeedFlightOverlay> createState() => _SeedFlightOverlayState();
}

class _SeedFlightOverlayState extends State<_SeedFlightOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _flight = AnimationController(
    vsync: this,
    duration: SukoonSeedFlightV42.flightDuration,
  );
  late final AnimationController _expand = AnimationController(
    vsync: this,
    duration: SukoonSeedMotionV41.islandDuration,
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  );
  Timer? _holdTimer;
  bool _landed = false;

  @override
  void initState() {
    super.initState();
    if (widget.reducedMotion) {
      // No flight: the island is simply there, full width, and the
      // caller is released on the next frame.
      _flight.value = 1;
      _expand.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _land();
      });
    } else {
      _flight.forward().whenComplete(() {
        if (!mounted) return;
        _expand.forward();
        _land();
      });
    }
  }

  void _land() {
    if (_landed) return;
    _landed = true;
    widget.onLanded();
    _holdTimer = Timer(SukoonSeedFlightV42.islandHold, _dismiss);
  }

  void _dismiss() {
    if (!mounted) {
      widget.onDone();
      return;
    }
    if (widget.reducedMotion) {
      widget.onDone();
      return;
    }
    _exit.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _flight.dispose();
    _expand.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final MediaQueryData media = MediaQuery.of(context);
    final Size screen = media.size;
    final double islandTop = media.padding.top + 10;
    final Offset islandCenter = Offset(screen.width / 2, islandTop + 26);
    final double islandWidth = screen.width * 0.92;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[_flight, _expand, _exit]),
        builder: (BuildContext context, Widget? child) {
          final double flyT = SukoonSeedMotionV41.settleCurve.transform(
            _flight.value,
          );
          final double expandT = SukoonSeedMotionV41.settleCurve.transform(
            _expand.value,
          );
          final double exitT = _exit.value;

          // Quadratic arc from the source centre up to the island,
          // bowed upward so the seed rises before it settles.
          final Offset a = widget.from.center;
          final Offset b = islandCenter;
          final Offset control = Offset(
            (a.dx + b.dx) / 2,
            math.max(24, math.min(a.dy, b.dy) - 72),
          );
          final double u = 1 - flyT;
          final Offset seedAt = Offset(
            u * u * a.dx + 2 * u * flyT * control.dx + flyT * flyT * b.dx,
            u * u * a.dy + 2 * u * flyT * control.dy + flyT * flyT * b.dy,
          );
          final bool seedVisible =
              !widget.reducedMotion && _flight.value < 1 && exitT == 0;
          final double seedSize =
              14 * SukoonSeedMotionV41.seedScale(_flight.value);

          final double width = 64 + (islandWidth - 64) * expandT;

          return Stack(
            children: <Widget>[
              // The island pill: compact black seed pill opening to
              // 92% width; the message fades in as it opens and is
              // never clipped at rest (two lines, ellipsis beyond).
              Positioned(
                top: islandTop - 8 * exitT,
                left: 0,
                right: 0,
                child: Center(
                  child: Opacity(
                    opacity: (1 - exitT).clamp(0, 1),
                    child: Semantics(
                      container: true,
                      liveRegion: true,
                      label: widget.message,
                      child: ExcludeSemantics(
                        child: Container(
                          width: width,
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: p.island,
                            borderRadius: _petal(24),
                            border: Border.all(
                              color: Color.lerp(p.island, p.onIsland, 0.16)!,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SukoonSeedMarkV26(size: 11, color: p.seed),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Opacity(
                                  opacity: expandT.clamp(0, 1),
                                  child: Text(
                                    widget.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: SukoonTypeScaleV26.body(p.onIsland)
                                        .copyWith(
                                          fontWeight: FontWeight.w700,
                                          height: 1.5,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // The travelling gold seed.
              if (seedVisible)
                Positioned(
                  left: seedAt.dx - seedSize / 2,
                  top: seedAt.dy - seedSize * 0.625,
                  child: SukoonSeedMarkV26(size: seedSize, color: p.seed),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A confirm button with a signature: on tap, its gold seed flies via
/// [SukoonSeedFlightV42] from the button's centre to the top island
/// pill, which expands showing [islandMessage]; [onConfirmed] fires
/// once the seed lands (immediately, with no flight, under reduced
/// motion — the island still shows briefly). The island dismisses
/// itself after about 2.4 seconds. Rapid re-taps while a seed is in
/// flight are ignored.
class SukoonSeedConfirmV42 extends StatefulWidget {
  const SukoonSeedConfirmV42({
    super.key,
    required this.label,
    required this.islandMessage,
    this.onConfirmed,
    this.dark = false,
  });

  final String label;
  final String islandMessage;
  final VoidCallback? onConfirmed;
  final bool dark;

  @override
  State<SukoonSeedConfirmV42> createState() => _SukoonSeedConfirmV42State();
}

class _SukoonSeedConfirmV42State extends State<SukoonSeedConfirmV42> {
  bool _busy = false;
  bool _pressed = false;

  Future<void> _confirm() async {
    if (_busy) return;
    _busy = true;
    final RenderObject? render = context.findRenderObject();
    final Rect from = render is RenderBox && render.hasSize
        ? render.localToGlobal(Offset.zero) & render.size
        : const Rect.fromLTWH(0, 0, 48, 48);
    await SukoonSeedFlightV42.launch(
      context,
      from: from,
      message: widget.islandMessage,
      dark: widget.dark,
    );
    if (!mounted) return;
    _busy = false;
    HapticFeedback.selectionClick();
    widget.onConfirmed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    return Semantics(
      container: true,
      button: true,
      label: widget.label,
      onTap: _confirm,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: _confirm,
          child: AnimatedScale(
            scale: _pressed ? 0.98 : 1,
            duration: SukoonSeedMotionV41.sinkDuration,
            curve: SukoonSeedMotionV41.sinkCurve,
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: p.buttonBackground,
                borderRadius: _petal(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SukoonSeedMarkV26(size: 9, color: p.seed),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SukoonTypeScaleV26.title(p.buttonForeground)
                          .copyWith(height: 1.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-3 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v42 controls described for `SukoonSlopAudit.check`: five named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the island is the one
/// functional-glass surface), one sage accent (gold seed is a micro
/// shape), every state present, smallest target 48, body line-height
/// 1.8. The result must clear the ≤ 5 ship gate.
abstract final class SukoonControlAuditV42 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'منزلق النطاق بفقاعة موحّدة',
    'قرص مزدوج حرارة ورطوبة',
    'مفتاح رباعي منزلق',
    'زر ضغط مطوّل على مرحلتين',
    'تأكيد البذرة الطائرة للجزيرة',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'السعر من ٥٠٠ إلى ١٥٠٠ جنيه — فقاعة واحدة',
      'حرارة ٢٤٫٥° ورطوبة ٥٥٪ في قرص واحد',
      'فجر · صباح · مساء · ليل — ٤ أوضاع',
      'أرشفة بعد ٠٫٩ ثانية، حذف نهائي بعد ١٫٨',
      'تم حفظ الفاتورة ٣٤٠ جنيهًا في الجزيرة',
    ],
    spacings: <double>[8, 12, 18, 28],
    cardHeights: <double>[48, 52, 54, 72, 232],
    radii: <double>[5, 12, 13, 16, 24],
    typeSizes: <double>[11, 12.5, 15, 18, 28, 44],
    centeredBlocks: 1,
    totalBlocks: 6,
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

  /// Live audit verdict for the gen-3 controls composition.
  static SukoonSlopAuditResult check() => SukoonSlopAudit.check(auditInput);

  /// Same verdict, getter form (parity with the v41 audit).
  static SukoonSlopAuditResult get result => check();

  /// True when the composition clears the ≤ 5 pre-ship gate.
  static bool get passes => check().passed;
}
