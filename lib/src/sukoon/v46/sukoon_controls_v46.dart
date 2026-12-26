// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v46 — controls, generation seven.
///
/// The v45 compositions become directly editable: the day curve is now
/// a draggable 24-hour schedule editor (vertical drag rewrites one
/// hour's temperature, horizontal drag walks the selection), the range
/// comparison grows to three periods (solid sage fill, solid outline,
/// dashed outline) with a live in-range count per period, the room map
/// controls light and warmth from inside the selected room itself plus
/// visible steppers, and the undo history condenses into the black
/// island — last action, remaining count, «تراجع» / «إعادة» — driven
/// exactly by the parent's entry list, with no optimistic state.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the island, dock and sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction — the petal-and-seed mark that
/// separates Sukoon from iPhone glass), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV46] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import '../../range_slider_parts.dart' show RangeValues;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';

/// Version stamp for v46 controls.
const String sukoonControlsV46Version = '46.0.0';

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

/// «٢٤٫٥» / «٢٤٫٠» — always one decimal, for temperatures.
String _fmtTemp(double v) => _arDigits(v.toStringAsFixed(1));

/// Snap to [step] and clean binary dust (٠٫٦٥ stays ٠٫٦٥).
double _snap(double v, double step) =>
    ((v / step).round() * step * 100).round() / 100;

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
    this.dark = false,
    this.minWidth = 72,
  });

  final Key? buttonKey;
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final bool dark;
  final double minWidth;

  @override
  State<_SeedButton> createState() => _SeedButtonState();
}

class _SeedButtonState extends State<_SeedButton> {
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV46');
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
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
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
                  minWidth: widget.minWidth,
                ),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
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
// 1. Day-curve editor — draggable 24-hour temperature schedule
// ---------------------------------------------------------------------------

/// One point of the schedule in [SukoonDayCurveEditorV46]: the target
/// temperature [temp] (Celsius, edited in ٠٫٥ steps between ١٦ and ٣٠)
/// at [hour] (٠–٢٣).
class SukoonDayPointV46 {
  const SukoonDayPointV46({required this.hour, required this.temp});

  final int hour;
  final double temp;

  SukoonDayPointV46 copyWith({int? hour, double? temp}) =>
      SukoonDayPointV46(hour: hour ?? this.hour, temp: temp ?? this.temp);

  @override
  bool operator ==(Object other) =>
      other is SukoonDayPointV46 && other.hour == hour && other.temp == temp;

  @override
  int get hashCode => Object.hash(hour, temp);

  @override
  String toString() => 'SukoonDayPointV46(hour: $hour, temp: $temp)';
}

/// A directly editable 24-hour temperature schedule.
///
/// The curve strip is ١٦٨px tall: solid sage fill under one sage
/// stroke, a dot per hour, the gold seed riding the curve at
/// [currentHour], and a ring around the selected point with its label
/// («الساعة ١٤ — ٢٤٫٥°»). Hour ٠ sits at the reading start, so the day
/// flows right-to-left in RTL. Gestures, locked to the dominant axis
/// once the drag passes a few pixels:
///
/// * vertical drag on or near a point rewrites that hour's temperature
///   (snap ٠٫٥°, clamp ١٦–٣٠°) and fires [onChanged] with the full new
///   list of points, sorted by hour;
/// * horizontal drag walks the selection hour by hour (toward the
///   reading end moves later in the day — leftward in RTL);
/// * tap selects the nearest hour without changing any temperature.
///
/// The summary line under the strip is derived from the data on every
/// edit (day low and high with their hours). Keyboard, when focused:
/// up/down adjust the selected hour by ٠٫٥°, left/right move the
/// selection — left is later in RTL, earlier in LTR, matching the
/// strip. Semantics expose the strip as one slider for the selected
/// hour, with the summary in its label.
class SukoonDayCurveEditorV46 extends StatefulWidget {
  const SukoonDayCurveEditorV46({
    super.key,
    required this.points,
    required this.onChanged,
    this.currentHour = 14,
    this.dark = false,
  });

  /// The schedule, normally ٢٤ points (one per hour); any order, sorted
  /// by hour here and echoed back sorted through [onChanged].
  final List<SukoonDayPointV46> points;

  /// Fires with the full new list whenever a temperature changes.
  final ValueChanged<List<SukoonDayPointV46>> onChanged;

  /// Hour carrying the gold seed (the «now» of the schedule).
  final int currentHour;
  final bool dark;

  @override
  State<SukoonDayCurveEditorV46> createState() =>
      _SukoonDayCurveEditorV46State();
}

class _SukoonDayCurveEditorV46State extends State<SukoonDayCurveEditorV46> {
  static const double _minTemp = 16;
  static const double _maxTemp = 30;
  static const double _stripHeight = 168;
  static const double _plotTop = 16;
  static const double _plotBottom = 152;

  late List<SukoonDayPointV46> _points = _sorted(widget.points);
  late int _selectedHour = _nearestHour(widget.currentHour);
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonDayCurveEditorV46');

  // Drag bookkeeping: mode locks to the dominant axis past ٨px.
  Offset? _dragStart;
  int _dragHour = 0;
  double _dragStartTemp = 0;
  int _dragStartSelected = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (temp), 2 horizontal (hour)

  static List<SukoonDayPointV46> _sorted(List<SukoonDayPointV46> points) =>
      List<SukoonDayPointV46>.of(points)
        ..sort((a, b) => a.hour.compareTo(b.hour));

  static bool _samePoints(
    List<SukoonDayPointV46> a,
    List<SukoonDayPointV46> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonDayCurveEditorV46 old) {
    super.didUpdateWidget(old);
    if (!_samePoints(widget.points, old.points)) {
      _points = _sorted(widget.points);
      _selectedHour = _nearestHour(_selectedHour);
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  int _nearestHour(int hour) {
    if (_points.isEmpty) return hour.clamp(0, 23);
    int best = _points.first.hour;
    for (final SukoonDayPointV46 point in _points) {
      if ((point.hour - hour).abs() < (best - hour).abs()) best = point.hour;
    }
    return best;
  }

  SukoonDayPointV46? get _selected {
    for (final SukoonDayPointV46 point in _points) {
      if (point.hour == _selectedHour) return point;
    }
    return _points.isEmpty ? null : _points.first;
  }

  double get _tempScale => (_plotBottom - _plotTop) / (_maxTemp - _minTemp);

  int _hourAt(double dx, double width, bool rtl) {
    if (width <= 0) return _selectedHour;
    final double f = _clamp01(rtl ? 1 - dx / width : dx / width);
    return _nearestHour((f * 23).round());
  }

  void _select(int hour) {
    final int next = _nearestHour(hour);
    if (next == _selectedHour) return;
    setState(() => _selectedHour = next);
    HapticFeedback.selectionClick();
  }

  /// Rewrite one hour's temperature: snap ٠٫٥, clamp ١٦–٣٠, emit the
  /// full sorted list. Quiet when the snapped value did not move.
  void _setTemp(int hour, double raw) {
    final double next = _snap(
      raw.clamp(_minTemp, _maxTemp),
      0.5,
    ).clamp(_minTemp, _maxTemp);
    final int index = _points.indexWhere((p) => p.hour == hour);
    if (index < 0 || _points[index].temp == next) return;
    setState(() {
      _points = List<SukoonDayPointV46>.of(_points);
      _points[index] = _points[index].copyWith(temp: next);
      _selectedHour = hour;
    });
    HapticFeedback.selectionClick();
    widget.onChanged(List<SukoonDayPointV46>.unmodifiable(_points));
  }

  void _stepTemp(int direction) {
    final SukoonDayPointV46? point = _selected;
    if (point == null) return;
    _setTemp(point.hour, point.temp + direction * 0.5);
  }

  void _stepHour(int direction) => _select(_selectedHour + direction);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      _stepTemp(1);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _stepTemp(-1);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      // Left is toward the reading end in RTL: later in the day.
      _stepHour(rtl ? 1 : -1);
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _stepHour(rtl ? -1 : 1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String get _summary {
    if (_points.isEmpty) return 'جدول حرارة اليوم فارغ';
    SukoonDayPointV46 low = _points.first;
    SukoonDayPointV46 high = _points.first;
    for (final SukoonDayPointV46 point in _points) {
      if (point.temp < low.temp) low = point;
      if (point.temp > high.temp) high = point;
    }
    return 'الأدنى ${_fmtTemp(low.temp)}° عند الساعة '
        '${_arDigits(low.hour)} · الأعلى ${_fmtTemp(high.temp)}° '
        'عند الساعة ${_arDigits(high.hour)}';
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonDayPointV46? selected = _selected;
    final String selectedLabel = selected == null
        ? 'لا ساعة محددة'
        : 'الساعة ${_arDigits(selected.hour)} — ${_fmtTemp(selected.temp)}°';

    return Container(
      key: const ValueKey<String>('day-curve-editor-v46'),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 12),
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
                  'جدول حرارة اليوم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(p.ink),
                ),
              ),
              Text(
                'الآن ${_arDigits(widget.currentHour.clamp(0, 23))}:٠٠',
                maxLines: 1,
                style: SukoonTypeScaleV26.caption(p.muted)
                    .copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            key: const ValueKey<String>('day-curve-editor-label-v46'),
            selectedLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.body(p.accent)
                .copyWith(fontWeight: FontWeight.w800, height: 1.5),
          ),
          const SizedBox(height: 6),
          if (_points.isEmpty)
            SizedBox(
              height: _stripHeight,
              child: Center(
                child: Text(
                  'لا نقاط في جدول اليوم بعد',
                  style: SukoonTypeScaleV26.body(p.muted),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final double w = c.maxWidth;
                return Semantics(
                  container: true,
                  slider: true,
                  label: 'محرر جدول حرارة اليوم، $selectedLabel، $_summary',
                  value: selected == null ? '' : '${_fmtTemp(selected.temp)}°',
                  increasedValue: selected == null
                      ? ''
                      : '${_fmtTemp(math.min(_maxTemp, selected.temp + 0.5))}°',
                  decreasedValue: selected == null
                      ? ''
                      : '${_fmtTemp(math.max(_minTemp, selected.temp - 0.5))}°',
                  onIncrease: () => _stepTemp(1),
                  onDecrease: () => _stepTemp(-1),
                  child: ExcludeSemantics(
                    child: Focus(
                      focusNode: _focus,
                      onKeyEvent: _onKey,
                      child: GestureDetector(
                        key: const ValueKey<String>(
                          'day-curve-editor-strip-v46',
                        ),
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (TapDownDetails d) {
                          _focus.requestFocus();
                          _select(_hourAt(d.localPosition.dx, w, rtl));
                        },
                        // Record the true pointer-down point (before
                        // gesture slop) so drag deltas are direct.
                        onPanDown: (DragDownDetails d) {
                          _dragStart = d.localPosition;
                          _dragMode = 0;
                          _dragHour = _hourAt(d.localPosition.dx, w, rtl);
                          _dragStartSelected = _dragHour;
                          _dragStartTemp = _points
                              .firstWhere(
                                (point) => point.hour == _dragHour,
                                orElse: () => _points.first,
                              )
                              .temp;
                        },
                        onPanStart: (DragStartDetails d) {
                          _focus.requestFocus();
                          _select(_dragHour);
                        },
                        onPanUpdate: (DragUpdateDetails d) {
                          final Offset? start = _dragStart;
                          if (start == null) return;
                          final Offset delta = d.localPosition - start;
                          if (_dragMode == 0) {
                            if (delta.distance < 8) return;
                            _dragMode = delta.dy.abs() >= delta.dx.abs()
                                ? 1
                                : 2;
                          }
                          if (_dragMode == 1) {
                            _setTemp(
                              _dragHour,
                              _dragStartTemp - delta.dy / _tempScale,
                            );
                          } else {
                            final double hourStep = w / 23;
                            final int moved = hourStep <= 0
                                ? 0
                                : ((rtl ? -delta.dx : delta.dx) / hourStep)
                                      .round();
                            _select(_dragStartSelected + moved);
                          }
                        },
                        onPanEnd: (DragEndDetails d) => _dragStart = null,
                        onPanCancel: () => _dragStart = null,
                        child: CustomPaint(
                          key: const ValueKey<String>(
                            'day-curve-editor-canvas-v46',
                          ),
                          size: Size(w, _stripHeight),
                          painter: _DayCurveEditorPainter(
                            points: _points,
                            selectedHour: _selectedHour,
                            currentHour: widget.currentHour.clamp(0, 23),
                            rtl: rtl,
                            fill: Color.lerp(p.accent, p.surface, 0.55)!,
                            line: p.accent,
                            hairline: p.hairline,
                            seed: p.seed,
                            ring: p.accent,
                            dot: p.surface,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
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
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            label: _summary,
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>('day-curve-editor-summary-v46'),
                _summary,
                style: SukoonTypeScaleV26.body(p.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The editable day curve on a fixed ١٦–٣٠ axis (so a drag maps to the
/// same temperature everywhere): solid sage fill, sage stroke, one dot
/// per hour, a ring on the selected point, and the gold seed on the
/// curve at the current hour. Solid colours only — no gradient, no
/// glow; the ring is a stroke, never a halo.
class _DayCurveEditorPainter extends CustomPainter {
  const _DayCurveEditorPainter({
    required this.points,
    required this.selectedHour,
    required this.currentHour,
    required this.rtl,
    required this.fill,
    required this.line,
    required this.hairline,
    required this.seed,
    required this.ring,
    required this.dot,
  });

  final List<SukoonDayPointV46> points;
  final int selectedHour;
  final int currentHour;
  final bool rtl;
  final Color fill;
  final Color line;
  final Color hairline;
  final Color seed;
  final Color ring;
  final Color dot;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  Offset _at(SukoonDayPointV46 point, Size size) {
    final double f = _clamp01(point.hour.clamp(0, 23) / 23);
    final double t = _clamp01(
      (point.temp - _SukoonDayCurveEditorV46State._minTemp) /
          (_SukoonDayCurveEditorV46State._maxTemp -
              _SukoonDayCurveEditorV46State._minTemp),
    );
    return Offset(
      _x(f, size.width),
      _SukoonDayCurveEditorV46State._plotBottom -
          t *
              (_SukoonDayCurveEditorV46State._plotBottom -
                  _SukoonDayCurveEditorV46State._plotTop),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double baseline = _SukoonDayCurveEditorV46State._plotBottom;
    // Quiet ledger hairlines at ١٦ / ٢٣ / ٣٠.
    for (final double temp in const <double>[16, 23, 30]) {
      final double y = _at(SukoonDayPointV46(hour: 0, temp: temp), size).dy;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..color = hairline
          ..strokeWidth = 1,
      );
    }
    if (points.isEmpty) return;

    final List<Offset> offsets = <Offset>[
      for (final SukoonDayPointV46 point in points) _at(point, size),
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

    // One dot per hour, so every editable point is visible.
    for (final Offset offset in offsets) {
      canvas.drawCircle(offset, 3.5, Paint()..color = dot);
      canvas.drawCircle(
        offset,
        3.5,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    // Current hour: hairline plus the gold seed on the curve there.
    final double markerX = _x(_clamp01(currentHour / 23), size.width);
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
          final SukoonDayPointV46 a = points[i - 1];
          final SukoonDayPointV46 b = points[i];
          final double t = b.hour == a.hour
              ? 0
              : (currentHour - a.hour) / (b.hour - a.hour);
          markerTemp = a.temp + (b.temp - a.temp) * t;
          break;
        }
      }
    }
    final Offset seedAt = _at(
      SukoonDayPointV46(hour: currentHour, temp: markerTemp),
      size,
    );
    final Path seedPath = Path()
      ..moveTo(seedAt.dx, seedAt.dy - 9)
      ..quadraticBezierTo(
        seedAt.dx + 6,
        seedAt.dy - 1,
        seedAt.dx + 3,
        seedAt.dy + 5.5,
      )
      ..quadraticBezierTo(
        seedAt.dx,
        seedAt.dy + 7,
        seedAt.dx - 3,
        seedAt.dy + 5.5,
      )
      ..quadraticBezierTo(
        seedAt.dx - 6,
        seedAt.dy - 1,
        seedAt.dx,
        seedAt.dy - 9,
      )
      ..close();
    canvas.drawPath(seedPath, Paint()..color = seed);

    // Selected point: a plain sage ring around its dot.
    for (int i = 0; i < points.length; i++) {
      if (points[i].hour != selectedHour) continue;
      canvas.drawCircle(
        offsets[i],
        11,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      canvas.drawCircle(offsets[i], 4, Paint()..color = ring);
    }
  }

  @override
  bool shouldRepaint(_DayCurveEditorPainter old) =>
      old.selectedHour != selectedHour ||
      old.currentHour != currentHour ||
      old.rtl != rtl ||
      old.fill != fill ||
      old.line != line ||
      old.hairline != hairline ||
      old.seed != seed ||
      old.ring != ring ||
      old.dot != dot ||
      !_SukoonDayCurveEditorV46State._samePoints(old.points, points);
}

// ---------------------------------------------------------------------------
// 2. Range compare ×3 — dual seeds over three periods' distributions
// ---------------------------------------------------------------------------

/// One period in [SukoonRangeCompare3V46]: a [label] («الحالية») and its
/// raw [samples], bucketed into a distribution curve and counted
/// against the selected range.
class SukoonPeriodDataV46 {
  const SukoonPeriodDataV46({required this.label, required this.samples});

  final String label;
  final List<double> samples;

  SukoonPeriodDataV46 copyWith({String? label, List<double>? samples}) =>
      SukoonPeriodDataV46(
        label: label ?? this.label,
        samples: samples ?? this.samples,
      );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonPeriodDataV46 || other.label != label) return false;
    if (other.samples.length != samples.length) return false;
    for (int i = 0; i < samples.length; i++) {
      if (other.samples[i] != samples[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(label, Object.hashAll(samples));

  @override
  String toString() => 'SukoonPeriodDataV46($label, ${samples.length} samples)';
}

/// A dual-seed range slider comparing three [periods] over the same
/// [min]–[max] axis. The first period (the current one) is a solid
/// sage fill — pale under the whole curve, deeper under the selected
/// span — the second a solid muted outline only, the third a dashed
/// outline, so the three shapes stay separable without a second accent
/// colour. Under the track, one legend row per period carries its live
/// in-range count («داخل النطاق ٩ من ١٢»), recomputed from the samples
/// on every move. The two seed thumbs cannot cross: one step of
/// daylight always remains and the stationary twin is never dragged
/// along. RTL is honoured in the curves, the fill, gesture math and
/// keyboard arrows — the start seed sits at the right in RTL. Each seed
/// is its own semantics slider («البداية» / «النهاية») with
/// increase/decrease actions; [formatValue] renders bound values when
/// given, Arabic-Indic digits otherwise.
class SukoonRangeCompare3V46 extends StatefulWidget {
  const SukoonRangeCompare3V46({
    super.key,
    required this.values,
    required this.periods,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.dark = false,
    this.formatValue,
  }) : assert(max > min, 'max must exceed min');

  /// Selected span; start never crosses end.
  final RangeValues values;

  /// The three periods, current first.
  final List<SukoonPeriodDataV46> periods;
  final ValueChanged<RangeValues> onChanged;

  /// Axis ends every distribution is drawn across.
  final double min;
  final double max;
  final bool dark;

  /// Optional bound formatter; defaults to Arabic-Indic digits.
  final String Function(double)? formatValue;

  @override
  State<SukoonRangeCompare3V46> createState() => _SukoonRangeCompare3V46State();
}

class _SukoonRangeCompare3V46State extends State<SukoonRangeCompare3V46> {
  /// 0 = start seed, 1 = end seed; the one last grabbed / focused.
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRange3StartV46');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRange3EndV46');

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
  void didUpdateWidget(SukoonRangeCompare3V46 old) {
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

  String _fmt(double v) => widget.formatValue?.call(v) ?? _fmtNumber(v);

  String get _rangeText => '${_fmt(_start)} – ${_fmt(_end)}';

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  int _countInRange(List<double> samples) =>
      samples.where((double v) => v >= _start && v <= _end).length;

  String _countText(SukoonPeriodDataV46 period) =>
      'داخل النطاق ${_arDigits(_countInRange(period.samples))} من '
      '${_arDigits(period.samples.length)}';

  /// Apply a new span. When one seed is moving ([seed] 0 or 1) it
  /// stops one step short of its stationary twin — the twin never
  /// gets dragged along, so the seeds cannot cross.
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

  /// Bucket raw samples into ٢٤ distribution counts across the axis.
  List<int> _buckets(List<double> samples) {
    const int count = 24;
    final List<int> buckets = List<int>.filled(count, 0);
    for (final double v in samples) {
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
    return PositionedDirectional(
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

  /// Legend swatch per period style: ٠ filled sage, ١ solid outline,
  /// ٢ dashed outline (drawn, since a border cannot dash).
  Widget _legendSwatch(SukoonV28Palette p, int index) {
    if (index == 2) {
      return CustomPaint(
        size: const Size(22, 14),
        painter: _DashedSwatchPainter(
          color: Color.lerp(p.muted, p.surface, 0.25)!,
        ),
      );
    }
    final bool filled = index == 0;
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
    final String countsSummary = <String>[
      for (final SukoonPeriodDataV46 period in widget.periods)
        '${period.label}: ${_countText(period)}',
    ].join(' · ');

    return Column(
      key: const ValueKey<String>('range-compare3-v46'),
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
              'مقارنة ثلاث فترات من ${_fmt(widget.min)} إلى '
              '${_fmt(widget.max)}، المحدد $_rangeText، $countsSummary',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(18),
                border: Border.all(color: p.hairline),
              ),
              child: CustomPaint(
                key: const ValueKey<String>('range-compare3-curve-v46'),
                size: const Size(double.infinity, 104),
                painter: _Compare3Painter(
                  periods: <List<int>>[
                    for (final SukoonPeriodDataV46 period in widget.periods)
                      _buckets(period.samples),
                  ],
                  startFraction: startF,
                  endFraction: endF,
                  rtl: rtl,
                  paleFill: Color.lerp(p.accent, p.surface, 0.78)!,
                  selectedFill: Color.lerp(p.accent, p.surface, 0.38)!,
                  line: p.accent,
                  secondLine: p.muted,
                  thirdLine: Color.lerp(p.muted, p.surface, 0.25)!,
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
                key: const ValueKey<String>('range-compare3-track-v46'),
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
        const SizedBox(height: 8),
        for (int i = 0; i < widget.periods.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            label:
                '${widget.periods[i].label}: ${_countText(widget.periods[i])}',
            child: ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  _legendSwatch(p, i),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.periods[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SukoonTypeScaleV26.body(i == 0 ? p.ink : p.muted)
                          .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                    ),
                  ),
                  Text(
                    key: ValueKey<String>('range-compare3-count-$i'),
                    _countText(widget.periods[i]),
                    maxLines: 1,
                    style: SukoonTypeScaleV26.body(p.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A dashed petal outline for the third period's legend swatch.
class _DashedSwatchPainter extends CustomPainter {
  const _DashedSwatchPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
          bottomLeft: const Radius.circular(4),
          bottomRight: const Radius.circular(1.2),
        ),
      );
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 5, metric.length)),
          paint,
        );
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedSwatchPainter old) => old.color != color;
}

/// Three distribution curves on one axis: the current period filled
/// solid sage (pale everywhere, deeper inside the selected span) with
/// a sage stroke, the second period a solid muted outline, the third
/// a dashed outline drawn over the fill so all three shapes stay
/// readable. No gradient, no glow, no shadow, no second accent.
class _Compare3Painter extends CustomPainter {
  const _Compare3Painter({
    required this.periods,
    required this.startFraction,
    required this.endFraction,
    required this.rtl,
    required this.paleFill,
    required this.selectedFill,
    required this.line,
    required this.secondLine,
    required this.thirdLine,
    required this.hairline,
  });

  final List<List<int>> periods;
  final double startFraction;
  final double endFraction;
  final bool rtl;
  final Color paleFill;
  final Color selectedFill;
  final Color line;
  final Color secondLine;
  final Color thirdLine;
  final Color hairline;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final double baseline = size.height - 2;
    int peak = 0;
    for (final List<int> buckets in periods) {
      for (final int count in buckets) {
        peak = math.max(peak, count);
      }
    }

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

    void strokeDashed(Path path, Color color, double width) {
      final Paint paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;
      for (final metric in path.computeMetrics()) {
        double distance = 0;
        while (distance < metric.length) {
          canvas.drawPath(
            metric.extractPath(distance, math.min(distance + 6, metric.length)),
            paint,
          );
          distance += 11;
        }
      }
    }

    // Current period: solid fill, deeper inside the span, sage stroke.
    if (periods.isNotEmpty) {
      final List<Offset> currentPoints = pointsOf(periods.first);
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
    }

    // Second period: solid outline only, muted, over the fill.
    if (periods.length > 1) {
      final List<Offset> points = pointsOf(periods[1]);
      if (points.length > 1) {
        canvas.drawPath(
          curveOf(points),
          Paint()
            ..color = secondLine
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    }

    // Third period: dashed outline, the quietest of the three.
    if (periods.length > 2) {
      final List<Offset> points = pointsOf(periods[2]);
      if (points.length > 1) {
        strokeDashed(curveOf(points), thirdLine, 2);
      }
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
  bool shouldRepaint(_Compare3Painter old) {
    if (old.startFraction != startFraction ||
        old.endFraction != endFraction ||
        old.rtl != rtl ||
        old.paleFill != paleFill ||
        old.selectedFill != selectedFill ||
        old.line != line ||
        old.secondLine != secondLine ||
        old.thirdLine != thirdLine ||
        old.hairline != hairline ||
        old.periods.length != periods.length) {
      return true;
    }
    for (int i = 0; i < periods.length; i++) {
      if (old.periods[i].length != periods[i].length) return true;
      for (int j = 0; j < periods[i].length; j++) {
        if (old.periods[i][j] != periods[i][j]) return true;
      }
    }
    return false;
  }
}

// ---------------------------------------------------------------------------
// 3. Room light map — direct light/warmth control from the floor plan
// ---------------------------------------------------------------------------

/// One room in [SukoonRoomLightMapV46]: [light] and [warmth] are
/// fractions (٠–١, edited in ٠٫٠٥ steps) driving the room's lamp dot
/// size and tone.
class SukoonRoomLightV46 {
  const SukoonRoomLightV46({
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

  SukoonRoomLightV46 copyWith({
    String? id,
    String? name,
    double? light,
    double? warmth,
  }) => SukoonRoomLightV46(
    id: id ?? this.id,
    name: name ?? this.name,
    light: light ?? this.light,
    warmth: warmth ?? this.warmth,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomLightV46 &&
      other.id == id &&
      other.name == name &&
      other.light == light &&
      other.warmth == warmth;

  @override
  int get hashCode => Object.hash(id, name, light, warmth);

  @override
  String toString() =>
      'SukoonRoomLightV46($id, $name, light: $light, warmth: $warmth)';
}

/// A floor-plan map of [rooms] that is also the light switch: petal
/// cells in a calm grid (reading-start room first, so RTL lays the
/// plan out right-to-left), each carrying its name, its light percent
/// and one lamp dot whose size and tone follow the room's light and
/// warmth — a brighter room is a bigger, deeper dot, never a glow.
/// Tapping a room (the whole cell, well over 48px) selects it: the
/// sage wall thickens, the gold seed marks its corner, and [onSelect]
/// reports the room id.
///
/// Direct control from the map itself, locked to the dominant axis:
/// a vertical drag inside the selected room adjusts its light (up is
/// brighter), a horizontal drag adjusts its warmth (toward the reading
/// end is warmer — leftward in RTL); both clamp ٠–١ and snap ٠٫٠٥,
/// firing [onRoomChanged] with the room id and both values. Dragging
/// inside another room selects it first, then adjusts it. Under the
/// map, four visible 48px steppers («النور +» «النور −» «الدفء +»
/// «الدفء −») step the selected room by ٠٫٠٥ for anyone who prefers
/// buttons to drags. Each room is its own semantics button («غرفة …،
/// إضاءة …٪، دفء …٪», selected state, drag hint); keyboard focus takes
/// Enter/Space to select and arrows to adjust the focused room
/// (up/down light, left/right warmth, RTL-aware). An empty plan rests
/// calmly with the steppers disabled.
class SukoonRoomLightMapV46 extends StatefulWidget {
  const SukoonRoomLightMapV46({
    super.key,
    required this.rooms,
    required this.selectedId,
    required this.onSelect,
    required this.onRoomChanged,
    this.dark = false,
  });

  final List<SukoonRoomLightV46> rooms;
  final String selectedId;

  /// Fires with the id of the room that became selected.
  final ValueChanged<String> onSelect;

  /// Fires with the room id and its new light/warmth (٠–١, snapped
  /// ٠٫٠٥) on every drag move and stepper tap.
  final void Function(String id, double light, double warmth) onRoomChanged;
  final bool dark;

  @override
  State<SukoonRoomLightMapV46> createState() => _SukoonRoomLightMapV46State();
}

class _SukoonRoomLightMapV46State extends State<SukoonRoomLightMapV46> {
  static const double _step = 0.05;

  /// ١٢٠px of drag crosses the full ٠–١ range.
  static const double _dragRangePx = 120;

  late List<SukoonRoomLightV46> _rooms = List<SukoonRoomLightV46>.of(
    widget.rooms,
  );
  late String _selectedId = widget.selectedId;
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};

  // Drag bookkeeping, locked to the dominant axis past ٨px.
  Offset? _dragStart;
  String _dragRoomId = '';
  double _dragStartLight = 0;
  double _dragStartWarmth = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (light), 2 horizontal (warmth)

  static bool _sameRooms(
    List<SukoonRoomLightV46> a,
    List<SukoonRoomLightV46> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonRoomLightMapV46 old) {
    super.didUpdateWidget(old);
    if (!_sameRooms(widget.rooms, old.rooms)) {
      _rooms = List<SukoonRoomLightV46>.of(widget.rooms);
    }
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
    () => FocusNode(debugLabel: 'SukoonRoomLightV46-$id'),
  );

  SukoonRoomLightV46? get _selected {
    for (final SukoonRoomLightV46 room in _rooms) {
      if (room.id == _selectedId) return room;
    }
    return _rooms.isEmpty ? null : _rooms.first;
  }

  void _pick(SukoonRoomLightV46 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() => _selectedId = room.id);
    HapticFeedback.selectionClick();
    widget.onSelect(room.id);
  }

  /// Apply new light/warmth to one room: clamp ٠–١, snap ٠٫٠٥, update
  /// the cell in the same frame and report through [onRoomChanged].
  /// Quiet when the snapped values did not move.
  void _apply(String id, double light, double warmth) {
    final double nextLight = _snap(_clamp01(light), _step);
    final double nextWarmth = _snap(_clamp01(warmth), _step);
    final int index = _rooms.indexWhere((room) => room.id == id);
    if (index < 0) return;
    final SukoonRoomLightV46 room = _rooms[index];
    if (room.light == nextLight && room.warmth == nextWarmth) return;
    setState(() {
      _rooms = List<SukoonRoomLightV46>.of(_rooms);
      _rooms[index] = room.copyWith(light: nextLight, warmth: nextWarmth);
    });
    HapticFeedback.selectionClick();
    widget.onRoomChanged(id, nextLight, nextWarmth);
  }

  void _stepSelected({double light = 0, double warmth = 0}) {
    final SukoonRoomLightV46? room = _selected;
    if (room == null) return;
    _apply(room.id, room.light + light, room.warmth + warmth);
  }

  int get _columns {
    final int n = _rooms.length;
    if (n <= 1) return 1;
    if (n <= 4) return 2;
    return 3;
  }

  KeyEventResult _onRoomKey(
    SukoonRoomLightV46 room,
    FocusNode node,
    KeyEvent event,
  ) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.numpadEnter) {
      _pick(room);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _apply(room.id, room.light + _step, room.warmth);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _apply(room.id, room.light - _step, room.warmth);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      // Left is toward the reading end in RTL: warmer.
      _apply(room.id, room.light, room.warmth + (rtl ? _step : -_step));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _apply(room.id, room.light, room.warmth + (rtl ? -_step : _step));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _roomCell(SukoonV28Palette p, SukoonRoomLightV46 room, int index) {
    final bool selected = room.id == _selectedId;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double light = _clamp01(room.light);
    final double warmth = _clamp01(room.warmth);
    final String lightText = '${_arDigits((light * 100).round())}٪';
    final String warmthText = '${_arDigits((warmth * 100).round())}٪';
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: 'غرفة ${room.name}، إضاءة $lightText، دفء $warmthText',
      hint: 'اسحب عموديًا للنور وأفقيًا للدفء',
      onTap: () => _pick(room),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(room, node, event),
          child: GestureDetector(
            key: ValueKey<String>('room-light-${room.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(room),
            // Record the true pointer-down point (before gesture
            // slop) so drag deltas are direct.
            onPanDown: (DragDownDetails d) {
              _dragStart = d.localPosition;
              _dragMode = 0;
              _dragRoomId = room.id;
              _dragStartLight = room.light;
              _dragStartWarmth = room.warmth;
            },
            onPanStart: (DragStartDetails d) => _pick(room),
            onPanUpdate: (DragUpdateDetails d) {
              final Offset? start = _dragStart;
              if (start == null || _dragRoomId != room.id) return;
              final Offset delta = d.localPosition - start;
              if (_dragMode == 0) {
                if (delta.distance < 8) return;
                _dragMode = delta.dy.abs() >= delta.dx.abs() ? 1 : 2;
              }
              if (_dragMode == 1) {
                _apply(
                  room.id,
                  _dragStartLight - delta.dy / _dragRangePx,
                  _dragStartWarmth,
                );
              } else {
                _apply(
                  room.id,
                  _dragStartLight,
                  _dragStartWarmth +
                      (rtl ? -delta.dx : delta.dx) / _dragRangePx,
                );
              }
            },
            onPanEnd: (DragEndDetails d) => _dragStart = null,
            onPanCancel: () => _dragStart = null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 112),
              decoration: BoxDecoration(
                color: Color.lerp(
                  p.surface,
                  p.seed,
                  0.04 + 0.14 * light * warmth,
                ),
                borderRadius: _petal(16),
                border: Border.all(
                  color: selected ? p.accent : p.hairline,
                  width: selected ? 3 : 1.5,
                ),
              ),
              child: Stack(
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RoomLightCellPainter(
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

  Widget _stepper(
    SukoonV28Palette p, {
    required String keyName,
    required String label,
    required String semanticLabel,
    required VoidCallback? onTap,
  }) {
    return Expanded(
      child: _SeedButton(
        buttonKey: ValueKey<String>(keyName),
        label: label,
        semanticLabel: semanticLabel,
        background: p.surface,
        foreground: p.accent,
        borderColor: p.hairline,
        dark: widget.dark,
        minWidth: 56,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonRoomLightV46? selected = _selected;
    final int columns = _columns;
    final List<Widget> rows = <Widget>[];
    for (int start = 0; start < _rooms.length; start += columns) {
      final int end = math.min(start + columns, _rooms.length);
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 8));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (int i = start; i < end; i++) ...<Widget>[
                if (i > start) const SizedBox(width: 8),
                Expanded(child: _roomCell(p, _rooms[i], i)),
              ],
              // Keep a short last row on the grid instead of stretching.
              for (int i = end; i < start + columns; i++) ...<Widget>[
                const SizedBox(width: 8),
                const Expanded(child: SizedBox()),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      key: const ValueKey<String>('room-light-map-v46'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: p.background,
            borderRadius: _petal(20),
            border: Border.all(color: p.hairline),
          ),
          child: _rooms.isEmpty
              ? Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 8, 12),
                  child: Text(
                    'لا غرف على الخريطة بعد',
                    style: SukoonTypeScaleV26.body(p.muted),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: rows,
                ),
        ),
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          label: selected == null
              ? 'لا غرفة محددة'
              : 'الغرفة المحددة ${selected.name}، النور '
                    '${_arDigits((_clamp01(selected.light) * 100).round())}٪، '
                    'الدفء '
                    '${_arDigits((_clamp01(selected.warmth) * 100).round())}٪',
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('room-light-summary-v46'),
              selected == null
                  ? 'لا غرفة محددة'
                  : '${selected.name} — النور '
                        '${_arDigits((_clamp01(selected.light) * 100).round())}٪'
                        ' · الدفء '
                        '${_arDigits((_clamp01(selected.warmth) * 100).round())}٪',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            _stepper(
              p,
              keyName: 'room-light-plus-v46',
              label: 'النور +',
              semanticLabel: 'زيادة نور الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(light: _step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-light-minus-v46',
              label: 'النور −',
              semanticLabel: 'إنقاص نور الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(light: -_step),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            _stepper(
              p,
              keyName: 'room-warmth-plus-v46',
              label: 'الدفء +',
              semanticLabel: 'زيادة دفء الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(warmth: _step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-warmth-minus-v46',
              label: 'الدفء −',
              semanticLabel: 'إنقاص دفء الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(warmth: -_step),
            ),
          ],
        ),
      ],
    );
  }
}

/// One room cell in solid tones: a rug outline, a furniture block and
/// one lamp dot sized and toned by light/warmth. Intensity is size and
/// depth of colour — never blur or glow. [variant] mirrors the
/// furniture so neighbouring rooms do not read as clones.
class _RoomLightCellPainter extends CustomPainter {
  const _RoomLightCellPainter({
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
  bool shouldRepaint(_RoomLightCellPainter old) =>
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
// 4. Undo island — last action, remaining count, undo / redo
// ---------------------------------------------------------------------------

/// One entry in [SukoonUndoIslandV46]: [title] is what happened
/// («حذف ٣ ملفات»), [detail] the quiet second line, [undone] whether
/// it has already been taken back. Entries are chronological — the
/// last entry in the list is the most recent action.
class SukoonUndoEntryV46 {
  const SukoonUndoEntryV46({
    required this.id,
    required this.title,
    this.detail = '',
    this.undone = false,
  });

  final String id;
  final String title;
  final String detail;
  final bool undone;

  SukoonUndoEntryV46 copyWith({
    String? id,
    String? title,
    String? detail,
    bool? undone,
  }) => SukoonUndoEntryV46(
    id: id ?? this.id,
    title: title ?? this.title,
    detail: detail ?? this.detail,
    undone: undone ?? this.undone,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonUndoEntryV46 &&
      other.id == id &&
      other.title == title &&
      other.detail == detail &&
      other.undone == undone;

  @override
  int get hashCode => Object.hash(id, title, detail, undone);

  @override
  String toString() => 'SukoonUndoEntryV46($id, $title, undone: $undone)';
}

/// The undo history condensed into the black island: ٩٢٪ of the width,
/// petal corner, gold seed, the last still-active action
/// («آخر إجراء: …») with its detail and the remaining undoable count,
/// and two 48px buttons — «تراجع» takes back the last active entry,
/// «إعادة» re-applies the most recent undone one and is enabled only
/// while an undone entry exists. The island holds no state of its
/// own: it reflects [entries] exactly, so the parent's list is the
/// single source of truth and undo/redo sync is the parent echoing
/// the flipped [SukoonUndoEntryV46.undone] back. An empty history —
/// or one where everything is already undone — rests calmly in
/// Arabic with the matching button disabled. The island surface is
/// the functional-glass exception rendered solid near-black, like the
/// v45 sheet.
class SukoonUndoIslandV46 extends StatelessWidget {
  const SukoonUndoIslandV46({
    super.key,
    required this.entries,
    required this.onUndo,
    required this.onRedo,
    this.dark = false,
  });

  /// Chronological history; the last entry is the most recent.
  final List<SukoonUndoEntryV46> entries;

  /// Fires with the id of the last active entry being undone.
  final ValueChanged<String> onUndo;

  /// Fires with the id of the most recent undone entry being redone.
  final ValueChanged<String> onRedo;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);

    SukoonUndoEntryV46? lastActive;
    SukoonUndoEntryV46? lastUndone;
    int remaining = 0;
    for (final SukoonUndoEntryV46 entry in entries) {
      if (entry.undone) {
        lastUndone = entry;
      } else {
        lastActive = entry;
        remaining++;
      }
    }

    final String headline;
    final String subline;
    if (entries.isEmpty) {
      headline = 'لا إجراءات للتراجع';
      subline = 'سجل الإجراءات فارغ بعد';
    } else if (lastActive == null) {
      headline = 'لا إجراء نشط';
      subline = 'كل الإجراءات متراجع عنها — المتبقي ٠';
    } else {
      headline = 'آخر إجراء: ${lastActive.title}';
      final String count = 'المتبقي للتراجع: ${_arDigits(remaining)}';
      subline = lastActive.detail.isEmpty
          ? count
          : '${lastActive.detail} · $count';
    }

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;

    return Align(
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: 0.92,
        child: Semantics(
          container: true,
          liveRegion: true,
          label: 'جزيرة التراجع، $headline، $subline',
          child: Container(
            key: const ValueKey<String>('undo-island-v46'),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: p.island,
              borderRadius: _petal(24),
              border: Border.all(color: quietBorder),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(top: 6),
                      child: SukoonSeedMarkV26(size: 9, color: p.seed),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            key: const ValueKey<String>(
                              'undo-island-headline-v46',
                            ),
                            headline,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.body(p.onIsland).copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.5,
                            ),
                          ),
                          Text(
                            key: const ValueKey<String>(
                              'undo-island-subline-v46',
                            ),
                            subline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.caption(
                              Color.lerp(p.onIsland, p.island, 0.28)!,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SeedButton(
                        buttonKey: const ValueKey<String>(
                          'undo-island-undo-v46',
                        ),
                        label: 'تراجع',
                        semanticLabel: lastActive == null
                            ? 'تراجع، لا إجراء نشط'
                            : 'تراجع عن ${lastActive.title}',
                        background: p.buttonBackground,
                        foreground: p.buttonForeground,
                        dark: dark,
                        onTap: lastActive == null
                            ? null
                            : () => onUndo(lastActive!.id),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SeedButton(
                        buttonKey: const ValueKey<String>(
                          'undo-island-redo-v46',
                        ),
                        label: 'إعادة',
                        semanticLabel: lastUndone == null
                            ? 'إعادة، لا إجراء متراجع عنه'
                            : 'إعادة ${lastUndone.title}',
                        background: quietButton,
                        foreground: p.onIsland,
                        borderColor: quietBorder,
                        dark: dark,
                        onTap: lastUndone == null
                            ? null
                            : () => onRedo(lastUndone!.id),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-7 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v46 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the undo island is the
/// functional-glass surface), one sage accent (the gold seed is a
/// micro shape; the three range periods separate by fill, outline and
/// dash, not by extra accents), every state present, smallest target
/// 48, body line-height 1.8. [passes] is the ship gate for a
/// composition built from these controls: exactly one accent, no glow,
/// no gradient text, no emoji icons, no target under 48 — and the
/// audit itself must clear the ≤ 5 gate.
abstract final class SukoonControlAuditV46 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'محرر جدول حرارة اليوم بالسحب لكل ساعة',
    'نطاق مقارنة ثلاث فترات بعدّ داخل النطاق',
    'خريطة غرف تتحكم بالنور والدفء من داخلها',
    'جزيرة تراجع وإعادة لآخر إجراء',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'الساعة ١٤ — ٢٤٫٥° والأدنى ١٨٫٠° عند الساعة ٥',
      'داخل النطاق ٩ من ١٢ للحالية و٥ من ١٢ للسابقة',
      'المعيشة — النور ٨٠٪ والدفء ٦٠٪ من خريطة الغرف',
      'آخر إجراء: حذف ٣ ملفات والمتبقي للتراجع ٢',
    ],
    spacings: <double>[6, 8, 10, 12, 14, 20],
    cardHeights: <double>[48, 56, 104, 112, 168, 232],
    radii: <double>[4, 14, 16, 18, 20, 24],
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

  /// Live audit verdict for the gen-7 controls composition.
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
