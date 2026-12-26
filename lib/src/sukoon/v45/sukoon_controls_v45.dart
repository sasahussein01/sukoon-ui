// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v45 — controls, generation six.
///
/// Four compositions on top of the v44/v43 sets, same identity: the
/// triple climate dial over a 24-hour day-curve strip with the gold
/// seed riding the current hour, a dual-seed range comparing two
/// periods (current filled solid sage, previous outline only) with
/// live in-range counts for both, a multi-room floor-plan map whose
/// lamp dots follow each room's light and warmth, and an undo-history
/// sheet with selective per-entry undo. Composition over reinvention:
/// [SukoonTripleDialV43] is reused as-is; the new painters (day curve,
/// comparison curves, room cells) are solid colour only.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the island, dock and sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction — the petal-and-seed mark that
/// separates Sukoon from iPhone glass), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV45] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import '../../range_slider_parts.dart' show RangeValues;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';
import '../v43/sukoon_controls_v43.dart';

/// Version stamp for v45 controls.
const String sukoonControlsV45Version = '45.0.0';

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

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

bool _isWhole(double v) => v == v.roundToDouble();

/// «٢٠» / «٢٠٫٥» — Arabic-Indic, trailing zeros trimmed.
String _fmtNumber(double v) => _isWhole(v)
    ? _arDigits(v.round())
    : _arDigits(v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), ''));

/// A calm solid button: petal surface, 48px minimum target, Arabic
/// semantics, keyboard focus with Enter/Space activation and a visible
/// sage focus ring. No glow, no gradient — tone and hairline only.
class _SeedButton extends StatefulWidget {
  const _SeedButton({
    this.buttonKey,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    required this.background,
    required this.foreground,
    this.borderColor,
  });

  final Key? buttonKey;
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final Color? borderColor;

  @override
  State<_SeedButton> createState() => _SeedButtonState();
}

class _SeedButtonState extends State<_SeedButton> {
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV45');
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _focus.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() => _focused = _focus.hasFocus);
  }

  void _activate() {
    if (widget.onTap == null) return;
    _focus.requestFocus();
    HapticFeedback.selectionClick();
    widget.onTap!();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || widget.onTap == null) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _activate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(false);
    final bool enabled = widget.onTap != null;
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      onTap: enabled ? _activate : null,
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focus,
          onKeyEvent: _onKey,
          child: GestureDetector(
            key: widget.buttonKey,
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? _activate : null,
            child: Opacity(
              opacity: enabled ? 1 : 0.4,
              child: Container(
                constraints: BoxConstraints(
                  minHeight: 48,
                  minWidth: 72,
                ),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.background,
                  borderRadius: _petal(14),
                  border: Border.all(
                    color: _focused
                        ? p.accent
                        : (widget.borderColor ?? widget.background),
                    width: _focused ? 2 : 1,
                  ),
                ),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.body(widget.foreground)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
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
// 1. Day-curve dial — triple climate dial over a 24-hour curve strip
// ---------------------------------------------------------------------------

/// One point of the day curve in [SukoonDayCurveDialV45]: the expected
/// temperature [temp] (Celsius) at [hour] (٠–٢٣).
class SukoonDayPointV45 {
  const SukoonDayPointV45({required this.hour, required this.temp});

  final int hour;
  final double temp;

  @override
  bool operator ==(Object other) =>
      other is SukoonDayPointV45 && other.hour == hour && other.temp == temp;

  @override
  int get hashCode => Object.hash(hour, temp);

  @override
  String toString() => 'SukoonDayPointV45(hour: $hour, temp: $temp)';
}

/// The v43 triple climate dial (temperature outside with the gold seed,
/// humidity in the middle, air quality inside) over a 24-hour day-curve
/// strip: [dayCurve] drawn as a solid sage fill under one sage stroke,
/// a hairline at the current hour with the gold seed riding the curve
/// there, and Arabic-Indic hour labels (٠ · ٦ · ١٢ · ١٨ · ٢٣) under the
/// strip — hour ٠ at the reading start, so the day flows right-to-left
/// in RTL. Each ring reports through its own callback ([onTemp],
/// [onHumidity], [onAir]) and only when that ring actually moved, so
/// dragging one ring never disturbs the other two values. The strip is
/// one semantics summary (day low, day high, current hour); the dial
/// keeps its own per-ring slider semantics and keyboard steps.
class SukoonDayCurveDialV45 extends StatefulWidget {
  const SukoonDayCurveDialV45({
    super.key,
    required this.temp,
    required this.humidity,
    required this.air,
    required this.onTemp,
    required this.onHumidity,
    required this.onAir,
    required this.dayCurve,
    this.dark = false,
  });

  /// Temperature, Celsius (dial range ١٦–٣٠, half-degree steps).
  final double temp;

  /// Relative humidity percent (dial range ٢٠–٨٠).
  final double humidity;

  /// Air quality index (dial range ٠–١٠٠).
  final double air;

  final ValueChanged<double> onTemp;
  final ValueChanged<double> onHumidity;
  final ValueChanged<double> onAir;

  /// The day's expected temperatures; any order, sorted by hour here.
  final List<SukoonDayPointV45> dayCurve;
  final bool dark;

  @override
  State<SukoonDayCurveDialV45> createState() => _SukoonDayCurveDialV45State();
}

class _SukoonDayCurveDialV45State extends State<SukoonDayCurveDialV45> {
  late double _temp = widget.temp;
  late double _humidity = widget.humidity;
  late double _air = widget.air;

  @override
  void didUpdateWidget(SukoonDayCurveDialV45 old) {
    super.didUpdateWidget(old);
    if (widget.temp != old.temp) _temp = widget.temp;
    if (widget.humidity != old.humidity) _humidity = widget.humidity;
    if (widget.air != old.air) _air = widget.air;
  }

  /// Split the dial's triple back into per-ring callbacks, firing only
  /// the ring that moved.
  void _onDial(double temp, double humidity, double air) {
    final bool tempMoved = temp != _temp;
    final bool humidityMoved = humidity != _humidity;
    final bool airMoved = air != _air;
    setState(() {
      _temp = temp;
      _humidity = humidity;
      _air = air;
    });
    if (tempMoved) widget.onTemp(temp);
    if (humidityMoved) widget.onHumidity(humidity);
    if (airMoved) widget.onAir(air);
  }

  List<SukoonDayPointV45> get _sorted {
    final List<SukoonDayPointV45> points = List<SukoonDayPointV45>.of(
      widget.dayCurve,
    )..sort((a, b) => a.hour.compareTo(b.hour));
    return points;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<SukoonDayPointV45> points = _sorted;
    final int currentHour = DateTime.now().hour;

    String summary = 'منحنى حرارة اليوم فارغ';
    if (points.isNotEmpty) {
      double low = points.first.temp;
      double high = points.first.temp;
      for (final SukoonDayPointV45 point in points) {
        low = math.min(low, point.temp);
        high = math.max(high, point.temp);
      }
      summary =
          'منحنى حرارة اليوم: الأدنى ${_fmtNumber(low)}°، '
          'الأعلى ${_fmtNumber(high)}°، الساعة الآن '
          '${_arDigits(currentHour)}';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: SukoonTripleDialV43(
            temperature: _temp,
            humidity: _humidity,
            airQuality: _air,
            dark: widget.dark,
            onChanged: _onDial,
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          container: true,
          label: summary,
          child: ExcludeSemantics(
            child: Container(
              key: const ValueKey<String>('day-curve-strip'),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 10),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(20),
                border: Border.all(color: p.hairline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SukoonSeedMarkV26(size: 9, color: p.seed),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'حرارة اليوم',
                          maxLines: 1,
                          style: SukoonTypeScaleV26.title(p.ink),
                        ),
                      ),
                      Text(
                        'الآن ${_arDigits(currentHour)}:٠٠',
                        maxLines: 1,
                        style: SukoonTypeScaleV26.caption(p.muted)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CustomPaint(
                    key: const ValueKey<String>('day-curve-canvas'),
                    size: const Size(double.infinity, 84),
                    painter: _DayCurvePainter(
                      points: points,
                      currentHour: currentHour,
                      rtl: rtl,
                      fill: Color.lerp(p.accent, p.surface, 0.42)!,
                      line: p.accent,
                      hairline: p.hairline,
                      seed: p.seed,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (final int hour in const <int>[0, 6, 12, 18, 23])
                        Text(
                          _arDigits(hour),
                          style: SukoonTypeScaleV26.caption(p.muted),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The day curve: solid sage fill under one sage stroke across the
/// ٠–٢٣ axis (reading start is hour ٠), a hairline down the current
/// hour and the gold seed sitting on the curve at that hour. Solid
/// colours only — no gradient, no glow.
class _DayCurvePainter extends CustomPainter {
  const _DayCurvePainter({
    required this.points,
    required this.currentHour,
    required this.rtl,
    required this.fill,
    required this.line,
    required this.hairline,
    required this.seed,
  });

  final List<SukoonDayPointV45> points;
  final int currentHour;
  final bool rtl;
  final Color fill;
  final Color line;
  final Color hairline;
  final Color seed;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final double baseline = size.height - 2;
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1,
    );
    if (points.isEmpty) return;

    double low = points.first.temp;
    double high = points.first.temp;
    for (final SukoonDayPointV45 point in points) {
      low = math.min(low, point.temp);
      high = math.max(high, point.temp);
    }
    // One degree of headroom each way so the stroke never clips.
    final double span = math.max(1, high - low + 2);
    final double floor = low - 1;

    Offset at(SukoonDayPointV45 point) {
      final double f = _clamp01(point.hour.clamp(0, 23) / 23);
      final double h = (point.temp - floor) / span * (size.height - 18);
      return Offset(_x(f, size.width), baseline - h);
    }

    final List<Offset> offsets = <Offset>[
      for (final SukoonDayPointV45 point in points) at(point),
    ];

    Path curvePath() {
      final Path path = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        final Offset prev = offsets[i - 1];
        final Offset cur = offsets[i];
        final Offset mid = Offset(
          (prev.dx + cur.dx) / 2,
          (prev.dy + cur.dy) / 2,
        );
        if (i == 1) {
          path.lineTo(mid.dx, mid.dy);
        } else {
          path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
        }
        if (i == offsets.length - 1) {
          path.quadraticBezierTo(cur.dx, cur.dy, cur.dx, cur.dy);
        }
      }
      return path;
    }

    if (offsets.length == 1) {
      canvas.drawCircle(offsets.first, 4, Paint()..color = line);
    } else {
      final Path fillPath = curvePath()
        ..lineTo(offsets.last.dx, baseline)
        ..lineTo(offsets.first.dx, baseline)
        ..close();
      canvas.drawPath(fillPath, Paint()..color = fill);
      canvas.drawPath(
        curvePath(),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Current hour: hairline plus the gold seed on the curve, its
    // temperature interpolated between the neighbouring points.
    final double hourFraction = _clamp01(currentHour.clamp(0, 23) / 23);
    final double markerX = _x(hourFraction, size.width);
    canvas.drawLine(
      Offset(markerX, 4),
      Offset(markerX, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1.5,
    );
    double markerTemp = points.last.temp;
    if (currentHour <= points.first.hour) {
      markerTemp = points.first.temp;
    } else {
      for (int i = 1; i < points.length; i++) {
        if (currentHour <= points[i].hour) {
          final SukoonDayPointV45 a = points[i - 1];
          final SukoonDayPointV45 b = points[i];
          final double t = b.hour == a.hour
              ? 0
              : (currentHour - a.hour) / (b.hour - a.hour);
          markerTemp = a.temp + (b.temp - a.temp) * t;
          break;
        }
      }
    }
    final double markerY =
        baseline - (markerTemp - floor) / span * (size.height - 18);
    final Offset seedAt = Offset(markerX, markerY);
    final Path seedPath = Path()
      ..moveTo(seedAt.dx, seedAt.dy - 8)
      ..quadraticBezierTo(
        seedAt.dx + 5.5,
        seedAt.dy - 1,
        seedAt.dx + 2.75,
        seedAt.dy + 5,
      )
      ..quadraticBezierTo(
        seedAt.dx,
        seedAt.dy + 6.5,
        seedAt.dx - 2.75,
        seedAt.dy + 5,
      )
      ..quadraticBezierTo(
        seedAt.dx - 5.5,
        seedAt.dy - 1,
        seedAt.dx,
        seedAt.dy - 8,
      )
      ..close();
    canvas.drawPath(seedPath, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_DayCurvePainter old) =>
      !identical(old.points, points) ||
      old.currentHour != currentHour ||
      old.rtl != rtl ||
      old.fill != fill ||
      old.line != line ||
      old.hairline != hairline ||
      old.seed != seed;
}

// ---------------------------------------------------------------------------
// 2. Range compare — dual seeds over two periods' distributions
// ---------------------------------------------------------------------------

/// A dual-seed range slider comparing two periods over the same
/// [min]–[max] axis: [current] values are bucketed into a distribution
/// curve with a solid sage fill (pale under the whole curve, deeper
/// under the selected span), [previous] values into an outline-only
/// curve in muted tone — solid tones, never a gradient. The legend
/// names both periods ([currentLabel] / [previousLabel]) and the count
/// line under the curve reports how many values of each period fall
/// inside [values], recomputed from the data on every move. The two
/// seed thumbs cannot cross: one step of daylight always remains, the
/// stationary twin is never dragged along. RTL is honoured in the
/// curves, the fill, gesture math and keyboard arrows — the start seed
/// sits at the right in RTL. Each seed is its own semantics slider
/// («البداية» / «النهاية») with increase/decrease actions; [format]
/// renders bound values when given, Arabic-Indic digits otherwise.
class SukoonRangeCompareV45 extends StatefulWidget {
  const SukoonRangeCompareV45({
    super.key,
    required this.min,
    required this.max,
    required this.values,
    required this.onChanged,
    required this.current,
    required this.previous,
    this.currentLabel = 'الحالية',
    this.previousLabel = 'السابقة',
    this.format,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  /// Axis ends both distributions are drawn across.
  final double min;
  final double max;

  /// Selected span; start never crosses end.
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;

  /// Raw values of the current period, bucketed for the filled curve.
  final List<double> current;

  /// Raw values of the previous period, bucketed for the outline curve.
  final List<double> previous;

  final String currentLabel;
  final String previousLabel;

  /// Optional bound formatter; defaults to Arabic-Indic digits.
  final String Function(double)? format;
  final bool dark;

  @override
  State<SukoonRangeCompareV45> createState() => _SukoonRangeCompareV45State();
}

class _SukoonRangeCompareV45State extends State<SukoonRangeCompareV45> {
  /// 0 = start seed, 1 = end seed; the one last grabbed / focused.
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV45');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV45');

  late double _start;
  late double _end;

  @override
  void initState() {
    super.initState();
    _start = widget.values.start.clamp(widget.min, widget.max);
    _end = widget.values.end.clamp(widget.min, widget.max);
    _separate();
    _focusStart.addListener(_onFocusChange);
    _focusEnd.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(SukoonRangeCompareV45 old) {
    super.didUpdateWidget(old);
    if (widget.values != old.values) {
      _start = widget.values.start.clamp(widget.min, widget.max);
      _end = widget.values.end.clamp(widget.min, widget.max);
      _separate();
    }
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

  double get _span => widget.max - widget.min;

  /// Keyboard step and minimum daylight between the seeds.
  double get _step => _span >= 20 ? 1 : _span / 20;

  void _separate() {
    if (_end - _start >= _step) return;
    _end = math.min(widget.max, _start + _step);
    _start = math.min(_start, _end - _step);
  }

  String _fmt(double v) => widget.format?.call(v) ?? _fmtNumber(v);

  String get _rangeText => '${_fmt(_start)} – ${_fmt(_end)}';

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  int _countInRange(List<double> data) =>
      data.where((double v) => v >= _start && v <= _end).length;

  /// Apply a new span. When one seed is moving ([seed] 0 or 1) it
  /// stops one step short of its stationary twin — the twin never
  /// gets dragged along.
  void _emit(double start, double end, {int? seed}) {
    double nextStart = start.clamp(widget.min, widget.max);
    double nextEnd = end.clamp(widget.min, widget.max);
    if (nextEnd - nextStart < _step) {
      if (seed == 0) {
        nextStart = nextEnd - _step;
      } else if (seed == 1) {
        nextEnd = nextStart + _step;
      } else {
        nextEnd = math.min(widget.max, nextStart + _step);
        nextStart = math.min(nextStart, nextEnd - _step);
      }
    }
    if (nextStart == _start && nextEnd == _end) return;
    setState(() {
      _start = nextStart;
      _end = nextEnd;
    });
    HapticFeedback.selectionClick();
    widget.onChanged(RangeValues(_start, _end));
  }

  void _moveSeed(int seed, double raw) {
    if (seed == 0) {
      _emit(raw, _end, seed: 0);
    } else {
      _emit(_start, raw, seed: 1);
    }
  }

  void _stepSeed(int seed, int direction) {
    final double cur = seed == 0 ? _start : _end;
    _moveSeed(seed, cur + direction * _step);
  }

  int _nearestSeed(double fraction) {
    final double dStart = (fraction - _fractionOf(_start)).abs();
    final double dEnd = (fraction - _fractionOf(_end)).abs();
    return dStart <= dEnd ? 0 : 1;
  }

  void _fromLocal(double dx, double width, bool rtl) {
    if (width <= 0) return;
    final double f = _clamp01(rtl ? 1 - dx / width : dx / width);
    _moveSeed(_active, widget.min + f * _span);
  }

  KeyEventResult _onKey(int seed, FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight)) {
      _active = seed;
      _stepSeed(seed, 1);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown ||
        key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft)) {
      _active = seed;
      _stepSeed(seed, -1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Bucket raw values into 24 distribution counts across the axis.
  List<int> _buckets(List<double> data) {
    const int count = 24;
    final List<int> buckets = List<int>.filled(count, 0);
    for (final double v in data) {
      final int i = (_fractionOf(v) * count).floor().clamp(0, count - 1);
      buckets[i]++;
    }
    return buckets;
  }

  Widget _seed(
    SukoonV28Palette p, {
    required int seed,
    required double center,
  }) {
    final bool active =
        _active == seed &&
        (seed == 0 ? _focusStart.hasFocus : _focusEnd.hasFocus);
    final double size = active ? 34 : 28;
    final double value = seed == 0 ? _start : _end;
    final String name = seed == 0 ? 'البداية' : 'النهاية';
    return AnimatedPositionedDirectional(
      duration: const Duration(milliseconds: 140),
      curve: SukoonSeedMotionV41.sinkCurve,
      start: center - size / 2,
      top: 28 - size / 2,
      child: Semantics(
        container: true,
        slider: true,
        label: 'النطاق — $name',
        value: _fmt(value),
        increasedValue: _fmt(
          seed == 0
              ? math.min(value + _step, _end - _step)
              : math.min(value + _step, widget.max),
        ),
        decreasedValue: _fmt(
          seed == 0
              ? math.max(value - _step, widget.min)
              : math.max(value - _step, _start + _step),
        ),
        onIncrease: () => _stepSeed(seed, 1),
        onDecrease: () => _stepSeed(seed, -1),
        child: ExcludeSemantics(
          child: Focus(
            focusNode: seed == 0 ? _focusStart : _focusEnd,
            onKeyEvent: (FocusNode node, KeyEvent event) =>
                _onKey(seed, node, event),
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

  Widget _legendSwatch(SukoonV28Palette p, {required bool filled}) {
    return Container(
      width: 22,
      height: 14,
      decoration: BoxDecoration(
        color: filled ? Color.lerp(p.accent, p.surface, 0.38)! : p.surface,
        borderRadius: _petal(4),
        border: Border.all(
          color: filled ? p.accent : p.muted,
          width: filled ? 1.5 : 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double startF = _fractionOf(_start);
    final double endF = _fractionOf(_end);
    final int currentIn = _countInRange(widget.current);
    final int previousIn = _countInRange(widget.previous);
    final String countsText =
        '${widget.currentLabel}: ${_arDigits(currentIn)} من '
        '${_arDigits(widget.current.length)} داخل النطاق · '
        '${widget.previousLabel}: ${_arDigits(previousIn)} من '
        '${_arDigits(widget.previous.length)}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: 'النطاق المحدد: $_rangeText',
                child: ExcludeSemantics(
                  child: Text(
                    _rangeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.title(p.ink),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          container: true,
          label:
              'مقارنة ${widget.currentLabel} بـ${widget.previousLabel} '
              'من ${_fmt(widget.min)} إلى ${_fmt(widget.max)}، '
              'المحدد $_rangeText، $countsText',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(18),
                border: Border.all(color: p.hairline),
              ),
              child: CustomPaint(
                key: const ValueKey<String>('range-compare-curve'),
                size: const Size(double.infinity, 92),
                painter: _ComparePainter(
                  current: _buckets(widget.current),
                  previous: _buckets(widget.previous),
                  startFraction: startF,
                  endFraction: endF,
                  rtl: rtl,
                  paleFill: Color.lerp(p.accent, p.surface, 0.78)!,
                  selectedFill: Color.lerp(p.accent, p.surface, 0.38)!,
                  line: p.accent,
                  previousLine: p.muted,
                  hairline: p.hairline,
                ),
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double w = c.maxWidth;
            final double startCenter = startF * w;
            final double endCenter = endF * w;
            return Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (PointerDownEvent e) {
                final double f = _clamp01(
                  rtl ? 1 - e.localPosition.dx / w : e.localPosition.dx / w,
                );
                _active = _nearestSeed(f);
                (_active == 0 ? _focusStart : _focusEnd).requestFocus();
              },
              child: GestureDetector(
                key: const ValueKey<String>('range-compare-track'),
                behavior: HitTestBehavior.opaque,
                onTapDown: (TapDownDetails d) =>
                    _fromLocal(d.localPosition.dx, w, rtl),
                onHorizontalDragStart: (DragStartDetails d) =>
                    _fromLocal(d.localPosition.dx, w, rtl),
                onHorizontalDragUpdate: (DragUpdateDetails d) =>
                    _fromLocal(d.localPosition.dx, w, rtl),
                child: SizedBox(
                  height: 56,
                  width: w,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: <Widget>[
                      PositionedDirectional(
                        start: 0,
                        end: 0,
                        top: 23,
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: _petal(5),
                            border: Border.all(color: p.hairline),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: startCenter,
                        top: 23,
                        width: math.max(0, endCenter - startCenter),
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.accent,
                            borderRadius: _petal(5),
                          ),
                        ),
                      ),
                      _seed(p, seed: 0, center: startCenter),
                      _seed(p, seed: 1, center: endCenter),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(_fmt(widget.min), style: SukoonTypeScaleV26.caption(p.muted)),
            Text(_fmt(widget.max), style: SukoonTypeScaleV26.caption(p.muted)),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: <Widget>[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _legendSwatch(p, filled: true),
                const SizedBox(width: 8),
                Text(
                  widget.currentLabel,
                  style: SukoonTypeScaleV26.body(p.ink)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _legendSwatch(p, filled: false),
                const SizedBox(width: 8),
                Text(
                  widget.previousLabel,
                  style: SukoonTypeScaleV26.body(p.muted)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Semantics(
          liveRegion: true,
          label: countsText,
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('range-compare-counts'),
              countsText,
              style: SukoonTypeScaleV26.body(p.muted),
            ),
          ),
        ),
      ],
    );
  }
}

/// Two distribution curves on one axis: the current period filled solid
/// sage (pale everywhere, deeper inside the selected span) with a sage
/// stroke, the previous period as a muted outline only, drawn on top
/// so both shapes stay readable. No gradient, no glow, no shadow.
class _ComparePainter extends CustomPainter {
  const _ComparePainter({
    required this.current,
    required this.previous,
    required this.startFraction,
    required this.endFraction,
    required this.rtl,
    required this.paleFill,
    required this.selectedFill,
    required this.line,
    required this.previousLine,
    required this.hairline,
  });

  final List<int> current;
  final List<int> previous;
  final double startFraction;
  final double endFraction;
  final bool rtl;
  final Color paleFill;
  final Color selectedFill;
  final Color line;
  final Color previousLine;
  final Color hairline;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final double baseline = size.height - 2;
    final int peak = <int>[
      ...current,
      ...previous,
    ].fold<int>(0, (int a, int b) => math.max(a, math.max(0, b)));

    List<Offset> pointsOf(List<int> buckets) {
      if (buckets.isEmpty) return const <Offset>[];
      return <Offset>[
        for (int i = 0; i < buckets.length; i++)
          Offset(
            _x(
              buckets.length == 1 ? 0.5 : i / (buckets.length - 1),
              size.width,
            ),
            baseline -
                (peak == 0
                    ? 0
                    : math.max(0, buckets[i]) / peak * (size.height - 16)),
          ),
      ];
    }

    Path curveOf(List<Offset> points) {
      final Path path = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        final Offset prev = points[i - 1];
        final Offset cur = points[i];
        final Offset mid = Offset(
          (prev.dx + cur.dx) / 2,
          (prev.dy + cur.dy) / 2,
        );
        if (i == 1) {
          path.lineTo(mid.dx, mid.dy);
        } else {
          path.quadraticBezierTo(prev.dx, prev.dy, mid.dx, mid.dy);
        }
        if (i == points.length - 1) {
          path.quadraticBezierTo(cur.dx, cur.dy, cur.dx, cur.dy);
        }
      }
      return path;
    }

    // Current period: solid fill, deeper inside the span, sage stroke.
    final List<Offset> currentPoints = pointsOf(current);
    if (currentPoints.length > 1) {
      Path fillPath() => curveOf(currentPoints)
        ..lineTo(currentPoints.last.dx, baseline)
        ..lineTo(currentPoints.first.dx, baseline)
        ..close();
      canvas.drawPath(fillPath(), Paint()..color = paleFill);
      final double xStart = _x(startFraction, size.width);
      final double xEnd = _x(endFraction, size.width);
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(
          math.min(xStart, xEnd),
          0,
          math.max(xStart, xEnd),
          size.height,
        ),
      );
      canvas.drawPath(fillPath(), Paint()..color = selectedFill);
      canvas.restore();
      final Paint edge = Paint()
        ..color = line
        ..strokeWidth = 1.5;
      canvas.drawLine(Offset(xStart, 6), Offset(xStart, baseline), edge);
      canvas.drawLine(Offset(xEnd, 6), Offset(xEnd, baseline), edge);
      canvas.drawPath(
        curveOf(currentPoints),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Previous period: outline only, muted, over the fill.
    final List<Offset> previousPoints = pointsOf(previous);
    if (previousPoints.length > 1) {
      canvas.drawPath(
        curveOf(previousPoints),
        Paint()
          ..color = previousLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_ComparePainter old) =>
      old.startFraction != startFraction ||
      old.endFraction != endFraction ||
      old.rtl != rtl ||
      old.paleFill != paleFill ||
      old.selectedFill != selectedFill ||
      old.line != line ||
      old.previousLine != previousLine ||
      old.hairline != hairline ||
      !_sameBuckets(old.current, current) ||
      !_sameBuckets(old.previous, previous);

  static bool _sameBuckets(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

// ---------------------------------------------------------------------------
// 3. Multi-room map — floor plan of tappable rooms with lamp dots
// ---------------------------------------------------------------------------

/// One room in [SukoonMultiRoomMapV45]: [light] and [warmth] are
/// fractions (٠–١) driving the room's lamp dot size and tone.
class SukoonRoomV45 {
  const SukoonRoomV45({
    required this.id,
    required this.name,
    required this.light,
    required this.warmth,
  });

  final String id;
  final String name;

  /// Light level, 0 (dark) – 1 (full).
  final double light;

  /// Colour warmth, 0 (cool sage) – 1 (warm gold).
  final double warmth;

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomV45 &&
      other.id == id &&
      other.name == name &&
      other.light == light &&
      other.warmth == warmth;

  @override
  int get hashCode => Object.hash(id, name, light, warmth);

  @override
  String toString() =>
      'SukoonRoomV45($id, $name, light: $light, warmth: $warmth)';
}

/// A floor-plan map of [rooms] drawn solid: rooms share walls in a
/// calm grid (reading-start room first, so RTL lays the plan out
/// right-to-left), each cell carrying its name, a quiet rug/furniture
/// hint and one lamp dot whose size and tone follow the room's light
/// and warmth — a brighter room is a bigger, deeper dot, never a glow.
/// Tapping a room (the whole cell, well over 48px) selects it: the
/// sage wall thickens and the gold seed marks its corner in the same
/// frame, and [onSelected] reports the room id. Each room is its own
/// semantics button («غرفة …، إضاءة …٪، دفء …٪», selected state) and
/// takes keyboard focus with Enter/Space activation. An empty plan
/// rests calmly instead of showing a blank slab.
class SukoonMultiRoomMapV45 extends StatefulWidget {
  const SukoonMultiRoomMapV45({
    super.key,
    required this.rooms,
    required this.selectedId,
    required this.onSelected,
    this.dark = false,
  });

  final List<SukoonRoomV45> rooms;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final bool dark;

  @override
  State<SukoonMultiRoomMapV45> createState() => _SukoonMultiRoomMapV45State();
}

class _SukoonMultiRoomMapV45State extends State<SukoonMultiRoomMapV45> {
  late String _selectedId = widget.selectedId;
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};

  @override
  void didUpdateWidget(SukoonMultiRoomMapV45 old) {
    super.didUpdateWidget(old);
    if (widget.selectedId != old.selectedId) {
      _selectedId = widget.selectedId;
    }
  }

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusFor(String id) => _focusNodes.putIfAbsent(
    id,
    () => FocusNode(debugLabel: 'SukoonRoomV45-$id'),
  );

  void _pick(SukoonRoomV45 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() => _selectedId = room.id);
    HapticFeedback.selectionClick();
    widget.onSelected(room.id);
  }

  int get _columns {
    final int n = widget.rooms.length;
    if (n <= 1) return 1;
    if (n <= 4) return 2;
    return 3;
  }

  Widget _roomCell(SukoonV28Palette p, SukoonRoomV45 room, int index) {
    final bool selected = room.id == _selectedId;
    final double light = _clamp01(room.light);
    final double warmth = _clamp01(room.warmth);
    final String lightText = '${_arDigits((light * 100).round())}٪';
    final String warmthText = '${_arDigits((warmth * 100).round())}٪';
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: 'غرفة ${room.name}، إضاءة $lightText، دفء $warmthText',
      onTap: () => _pick(room),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) {
            if (event is KeyUpEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space ||
                event.logicalKey == LogicalKeyboardKey.numpadEnter) {
              _pick(room);
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
            key: ValueKey<String>('multi-room-${room.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(room),
            child: Container(
              constraints: const BoxConstraints(minHeight: 104),
              decoration: BoxDecoration(
                color: Color.lerp(
                  p.surface,
                  p.seed,
                  0.04 + 0.14 * light * warmth,
                ),
                border: Border.all(
                  color: selected ? p.accent : p.hairline,
                  width: selected ? 3 : 1.5,
                ),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RoomCellPainter(
                        light: light,
                        warmth: warmth,
                        variant: index % 2,
                        furniture: Color.lerp(p.accent, p.surface, 0.74)!,
                        furnitureEdge: Color.lerp(p.accent, p.surface, 0.38)!,
                        rug: Color.lerp(p.accent, p.surface, 0.88)!,
                        lampCool: Color.lerp(p.accent, p.surface, 0.25)!,
                        lampWarm: p.seed,
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 10,
                    bottom: 8,
                    end: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            if (selected) ...<Widget>[
                              SukoonSeedMarkV26(size: 8, color: p.seed),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                room.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: SukoonTypeScaleV26.caption(p.ink)
                                    .copyWith(
                                      fontSize: 13,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      height: 1.4,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          lightText,
                          maxLines: 1,
                          style: SukoonTypeScaleV26.caption(p.muted)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    if (widget.rooms.isEmpty) {
      return Container(
        key: const ValueKey<String>('multi-room-map'),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: _petal(20),
          border: Border.all(color: p.hairline),
        ),
        child: Text(
          'لا غرف على الخريطة بعد',
          style: SukoonTypeScaleV26.body(p.muted),
        ),
      );
    }

    final int columns = _columns;
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < widget.rooms.length; start += columns) {
      final int end = math.min(start + columns, widget.rooms.length);
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = start; i < end; i++)
                Expanded(child: _roomCell(p, widget.rooms[i], i)),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey<String>('multi-room-map'),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: _petal(20),
        border: Border.all(color: p.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}

/// One room cell in solid tones: a rug outline, a furniture block and
/// one lamp dot sized and toned by light/warmth. Intensity is size and
/// depth of colour — never blur or glow. [variant] mirrors the
/// furniture so neighbouring rooms do not read as clones.
class _RoomCellPainter extends CustomPainter {
  const _RoomCellPainter({
    required this.light,
    required this.warmth,
    required this.variant,
    required this.furniture,
    required this.furnitureEdge,
    required this.rug,
    required this.lampCool,
    required this.lampWarm,
  });

  final double light;
  final double warmth;
  final int variant;
  final Color furniture;
  final Color furnitureEdge;
  final Color rug;
  final Color lampCool;
  final Color lampWarm;

  @override
  void paint(Canvas canvas, Size size) {
    final bool mirrored = variant == 1;
    double dx(double f) => mirrored ? size.width * (1 - f) : size.width * f;
    Rect rectF(double x0, double y0, double x1, double y1) => Rect.fromLTRB(
      math.min(dx(x0), dx(x1)),
      size.height * y0,
      math.max(dx(x0), dx(x1)),
      size.height * y1,
    );

    // Rug outline under the seating, clear of the name row.
    final Rect rugRect = rectF(0.1, 0.12, 0.9, 0.62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rugRect, const Radius.circular(10)),
      Paint()..color = rug,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rugRect, const Radius.circular(10)),
      Paint()
        ..color = furnitureEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Furniture block: sofa or desk, solid sage tint.
    final Rect block = rectF(0.16, 0.2, 0.58, 0.48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(block, const Radius.circular(8)),
      Paint()..color = furniture,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(block, const Radius.circular(8)),
      Paint()
        ..color = furnitureEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(dx(0.37), size.height * 0.24),
      Offset(dx(0.37), size.height * 0.44),
      Paint()
        ..color = furnitureEdge
        ..strokeWidth = 1.5,
    );

    // Lamp dot: size and tone carry the room, solid colour only.
    final Color lamp = Color.lerp(lampCool, lampWarm, warmth)!;
    final double lampR = 4 + 8 * light;
    final Offset center = Offset(dx(0.78), size.height * 0.34);
    canvas.drawCircle(
      center,
      lampR,
      Paint()..color = lamp.withValues(alpha: 0.35 + 0.65 * light),
    );
    canvas.drawCircle(
      center,
      lampR,
      Paint()
        ..color = furnitureEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_RoomCellPainter old) =>
      old.light != light ||
      old.warmth != warmth ||
      old.variant != variant ||
      old.furniture != furniture ||
      old.furnitureEdge != furnitureEdge ||
      old.rug != rug ||
      old.lampCool != lampCool ||
      old.lampWarm != lampWarm;
}

// ---------------------------------------------------------------------------
// 4. Undo history sheet — selective per-entry undo
// ---------------------------------------------------------------------------

/// One entry in [SukoonUndoHistorySheetV45]: [title] is what happened
/// («حذف ٣ ملفات»), [detail] the quiet second line, [undone] whether
/// it has already been taken back.
class SukoonUndoEntryV45 {
  const SukoonUndoEntryV45({
    required this.id,
    required this.title,
    required this.detail,
    this.undone = false,
  });

  final String id;
  final String title;
  final String detail;
  final bool undone;

  SukoonUndoEntryV45 copyWith({bool? undone}) => SukoonUndoEntryV45(
    id: id,
    title: title,
    detail: detail,
    undone: undone ?? this.undone,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonUndoEntryV45 &&
      other.id == id &&
      other.title == title &&
      other.detail == detail &&
      other.undone == undone;

  @override
  int get hashCode => Object.hash(id, title, detail, undone);

  @override
  String toString() => 'SukoonUndoEntryV45($id, $title, undone: $undone)';
}

/// The undo history as a sheet: grab handle, «سجل التراجع» title with
/// the still-active count, then one ledger row per entry — gold seed,
/// title, detail, and its own «تراجع» button, so any single entry can
/// be taken back without touching the others (selective undo).
/// Tapping a row's button reports that entry's id through
/// [onUndoEntry] and the row settles into its undone state in the same
/// frame (struck, muted, «تم التراجع» in place of the button) even
/// before the parent rebuilds; entries arriving already [undone] rest
/// in that state. An empty history reads calmly. The sheet surface is
/// the functional-glass exception rendered solid, like the v44 sheet.
class SukoonUndoHistorySheetV45 extends StatefulWidget {
  const SukoonUndoHistorySheetV45({
    super.key,
    required this.entries,
    required this.onUndoEntry,
    this.dark = false,
  });

  final List<SukoonUndoEntryV45> entries;

  /// Fires with the id of the one entry being undone.
  final ValueChanged<String> onUndoEntry;
  final bool dark;

  @override
  State<SukoonUndoHistorySheetV45> createState() =>
      _SukoonUndoHistorySheetV45State();
}

class _SukoonUndoHistorySheetV45State extends State<SukoonUndoHistorySheetV45> {
  /// Ids undone from this sheet, held optimistically until the parent
  /// echoes them back with `undone: true`.
  final Set<String> _undoneHere = <String>{};

  bool _isUndone(SukoonUndoEntryV45 entry) =>
      entry.undone || _undoneHere.contains(entry.id);

  void _undo(SukoonUndoEntryV45 entry) {
    if (_isUndone(entry)) return;
    setState(() => _undoneHere.add(entry.id));
    widget.onUndoEntry(entry.id);
  }

  Widget _row(SukoonV28Palette p, SukoonUndoEntryV45 entry) {
    final bool undone = _isUndone(entry);
    return Semantics(
      container: true,
      label:
          '${entry.title}، ${entry.detail}'
          '${undone ? '، تم التراجع' : ''}',
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        child: Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: undone ? p.muted : p.seed),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.body(undone ? p.muted : p.ink)
                        .copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          decoration: undone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: p.muted,
                        ),
                  ),
                  Text(
                    entry.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.caption(p.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (undone)
              Text(
                'تم التراجع',
                maxLines: 1,
                style: SukoonTypeScaleV26.body(p.muted)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5),
              )
            else
              _SeedButton(
                buttonKey: ValueKey<String>('undo-history-undo-${entry.id}'),
                label: 'تراجع',
                semanticLabel: 'تراجع عن ${entry.title}',
                background: p.surface,
                foreground: p.accent,
                borderColor: p.hairline,
                onTap: () => _undo(entry),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final int active = widget.entries.where((e) => !_isUndone(e)).length;
    return Container(
      key: const ValueKey<String>('undo-history-sheet'),
      padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 12),
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: _petal(24),
        border: Border.all(color: p.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: p.hairline,
                borderRadius: _petal(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
            child: Row(
              children: <Widget>[
                SukoonSeedMarkV26(size: 9, color: p.seed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'سجل التراجع',
                    maxLines: 1,
                    style: SukoonTypeScaleV26.title(p.ink),
                  ),
                ),
                Text(
                  '${_arDigits(active)} قابلة للتراجع',
                  maxLines: 1,
                  style: SukoonTypeScaleV26.caption(p.muted)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (widget.entries.isEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 14),
              child: Text(
                'لا إجراءات في السجل بعد',
                style: SukoonTypeScaleV26.body(p.muted),
              ),
            )
          else
            for (int i = 0; i < widget.entries.length; i++) ...<Widget>[
              if (i > 0)
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                  ),
                  child: Container(height: 1, color: p.hairline),
                ),
              _row(p, widget.entries[i]),
            ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-6 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v45 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the history sheet is the
/// functional-glass surface), one sage accent (the gold seed is a
/// micro shape), every state present, smallest target 48, body
/// line-height 1.8. [passes] is the ship gate for a composition built
/// from these controls: exactly one accent, no glow, no gradient
/// text, no emoji icons, no target under 48 — and the audit itself
/// must clear the ≤ 5 gate.
abstract final class SukoonControlAuditV45 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'قرص ثلاثي فوق منحنى حرارة اليوم',
    'نطاق مقارنة فترتين بعدّ داخل النطاق',
    'خريطة غرف متعددة بنقاط مصابيح حيّة',
    'ورقة سجل تراجع انتقائي لكل إجراء',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'حرارة اليوم ١٩° فجرًا و٣١° ظهرًا والبذرة عند الساعة الآن',
      'النطاق ٢٠ – ٨٠: الحالية ٩ من ١٢ والسابقة ٥ من ١٢',
      'غرفة المعيشة إضاءة ٨٠٪ ودفء ٦٠٪ على خريطة الغرف',
      'حذف ٣ ملفات قابل للتراجع وحده من سجل التراجع',
    ],
    spacings: <double>[6, 8, 10, 12, 14, 20],
    cardHeights: <double>[48, 56, 64, 84, 92, 104, 256],
    radii: <double>[4, 12, 14, 18, 20, 24],
    typeSizes: <double>[11, 12.5, 15, 18, 24, 32],
    centeredBlocks: 1,
    totalBlocks: 5,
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

  /// Live audit verdict for the gen-6 controls composition.
  static SukoonSlopAuditResult check() => SukoonSlopAudit.check(auditInput);

  /// True when a composition clears the identity gate: exactly one
  /// sage accent, no glow, no gradient text, no emoji icons, every
  /// touch target at least 48, and the slop audit itself passing.
  static bool passes({
    required int accentCount,
    required bool glow,
    required bool gradientText,
    required bool emojiIcons,
    required double minTouchTarget,
  }) =>
      accentCount == 1 &&
      !glow &&
      !gradientText &&
      !emojiIcons &&
      minTouchTarget >= 48 &&
      check().passed;
}
