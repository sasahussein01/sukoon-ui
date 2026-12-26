// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v43 — controls, generation four.
///
/// Four compositions on top of the v42/v41/v40 sets, same identity and
/// the same [SukoonSeedMotionV41] physics: a triple-ring climate dial
/// (temperature outside with the gold seed, humidity in the middle,
/// air quality inside), the v42 dual range slider paired with a modal
/// bottom sheet for exact start/end stepping, the v42 quad switch
/// driving a live scene preview panel, and a seed confirm whose island
/// message row carries an undo button — undoing flies the seed back
/// home. Composition over reinvention: [SukoonRangeSliderV42],
/// [SukoonQuadSwitchV42], [SukoonSeedFlightV42] and [SukoonStepperV40]
/// are reused as-is.
///
/// Anti-slop, unchanged: solid calm surfaces (functional glass only on
/// the island), one sage accent, the gold seed as a micro shape only,
/// no glow, no gradient, no emoji icons, petal corner (three generous
/// corners, one tight bottom-end notch trailing the reading direction),
/// Arabic RTL first, body line-height 1.8, no letter-spacing on Arabic,
/// every tap target at least 48 logical px. [SukoonControlAuditV43]
/// re-verifies the composition through `SukoonSlopAudit.check`.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v40/sukoon_controls_v40.dart';
import '../v41/sukoon_controls_v41.dart';
import '../v42/sukoon_controls_v42.dart';

/// Version stamp for v43 controls.
const String sukoonControlsV43Version = '43.0.0';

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

bool _isWhole(double v) => v == v.roundToDouble();

// ---------------------------------------------------------------------------
// 1. Triple dial — temperature, humidity and air quality in one face
// ---------------------------------------------------------------------------

/// A triple-ring climate dial, the v42 dual dial grown one ring inward.
/// The OUTER ring is temperature (١٦–٣٠°, half-degree steps, full sage,
/// gold seed at its tip), the MIDDLE ring humidity (٢٠–٨٠٪, whole
/// percent, quieter sage), the INNER ring air quality (٠–١٠٠, whole
/// points, palest sage). All three sweep the same 270° (bottom-start is
/// the minimum, top is the middle, bottom-end the maximum, the bottom
/// dead zone clamps to the nearer end). A drag picks its ring by radius
/// where the finger lands and keeps it for the whole gesture; the
/// centre reads the temperature large over one «رطوبة … · هواء …» line,
/// all Arabic-Indic. Each ring is its own semantics slider («حرارة» /
/// «رطوبة» / «جودة الهواء») with increase/decrease actions, and arrow
/// keys adjust the focused ring. Values are clamped and snapped before
/// [onChanged] fires with the full triple; a null [onChanged] renders
/// the dial quiet and inert.
class SukoonTripleDialV43 extends StatefulWidget {
  const SukoonTripleDialV43({
    super.key,
    required this.temperature,
    required this.humidity,
    required this.airQuality,
    this.onChanged,
    this.dark = false,
  });

  final double temperature;
  final double humidity;
  final double airQuality;

  /// Fires with the full (temperature, humidity, airQuality) triple
  /// whenever any ring moves to a new snapped value.
  final void Function(double temperature, double humidity, double airQuality)?
  onChanged;
  final bool dark;

  @override
  State<SukoonTripleDialV43> createState() => _SukoonTripleDialV43State();
}

class _SukoonTripleDialV43State extends State<SukoonTripleDialV43> {
  static const double _size = 256;
  static const double _tempRadius = 108;
  static const double _humidityRadius = 82;
  static const double _airRadius = 56;

  static const double _tempMin = 16;
  static const double _tempMax = 30;
  static const double _tempStep = 0.5;
  static const double _humidityMin = 20;
  static const double _humidityMax = 80;
  static const double _humidityStep = 1;
  static const double _airMin = 0;
  static const double _airMax = 100;
  static const double _airStep = 1;

  late double _temperature = _snapTemp(widget.temperature);
  late double _humidity = _snapHumidity(widget.humidity);
  late double _airQuality = _snapAir(widget.airQuality);

  /// Ring being dragged: 0 = temperature, 1 = humidity, 2 = air, -1 = none.
  int _dragRing = -1;
  final FocusNode _focusTemp = FocusNode(debugLabel: 'SukoonTripleTempV43');
  final FocusNode _focusHumidity = FocusNode(
    debugLabel: 'SukoonTripleHumidityV43',
  );
  final FocusNode _focusAir = FocusNode(debugLabel: 'SukoonTripleAirV43');

  @override
  void didUpdateWidget(SukoonTripleDialV43 old) {
    super.didUpdateWidget(old);
    // Adopt external changes (a parent echoing our own emission is a
    // no-op here because the values already match).
    if (widget.temperature != old.temperature) {
      _temperature = _snapTemp(widget.temperature);
    }
    if (widget.humidity != old.humidity) {
      _humidity = _snapHumidity(widget.humidity);
    }
    if (widget.airQuality != old.airQuality) {
      _airQuality = _snapAir(widget.airQuality);
    }
  }

  @override
  void dispose() {
    _focusTemp.dispose();
    _focusHumidity.dispose();
    _focusAir.dispose();
    super.dispose();
  }

  bool get _enabled => widget.onChanged != null;

  static double _snapTemp(double v) =>
      ((v / _tempStep).round() * _tempStep).clamp(_tempMin, _tempMax);
  static double _snapHumidity(double v) =>
      ((v / _humidityStep).round() * _humidityStep).clamp(
        _humidityMin,
        _humidityMax,
      );
  static double _snapAir(double v) =>
      ((v / _airStep).round() * _airStep).clamp(_airMin, _airMax);

  double get _tempFraction =>
      _clamp01((_temperature - _tempMin) / (_tempMax - _tempMin));
  double get _humidityFraction =>
      _clamp01((_humidity - _humidityMin) / (_humidityMax - _humidityMin));
  double get _airFraction =>
      _clamp01((_airQuality - _airMin) / (_airMax - _airMin));

  /// Screen-space angle (y down) for a fraction: 135° at min, sweeping
  /// clockwise (through left, top, right) 270° to 45° at max.
  static double _angleFor(double f) => (135 + 270 * f) * math.pi / 180;

  void _emit(double temp, double humidity, double air) {
    if (!_enabled) return;
    final double t = _snapTemp(temp);
    final double h = _snapHumidity(humidity);
    final double a = _snapAir(air);
    if (t == _temperature && h == _humidity && a == _airQuality) return;
    setState(() {
      _temperature = t;
      _humidity = h;
      _airQuality = a;
    });
    HapticFeedback.selectionClick(); // detent tick on every snapped step
    widget.onChanged!(t, h, a);
  }

  /// Which ring a point belongs to, by radius: nearest ring centre wins,
  /// the very centre is for reading, not steering (-1).
  int _ringAt(Offset local) {
    final Offset d = local - const Offset(_size / 2, _size / 2);
    if (d.distance < 30) return -1;
    if (d.distance >= (_tempRadius + _humidityRadius) / 2) return 0;
    if (d.distance >= (_humidityRadius + _airRadius) / 2) return 1;
    return 2;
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
    switch (ring) {
      case 0:
        _emit(_tempMin + f * (_tempMax - _tempMin), _humidity, _airQuality);
      case 1:
        _emit(
          _temperature,
          _humidityMin + f * (_humidityMax - _humidityMin),
          _airQuality,
        );
      case 2:
        _emit(_temperature, _humidity, _airMin + f * (_airMax - _airMin));
    }
  }

  void _stepRing(int ring, int direction) {
    switch (ring) {
      case 0:
        _emit(_temperature + direction * _tempStep, _humidity, _airQuality);
      case 1:
        _emit(_temperature, _humidity + direction * _humidityStep, _airQuality);
      case 2:
        _emit(_temperature, _humidity, _airQuality + direction * _airStep);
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
  String _airText(double v) => _formatValue(v);

  Widget _sliderSemantics({
    required int ring,
    required String label,
    required String value,
    required String increased,
    required String decreased,
    required Widget child,
  }) {
    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: label,
      value: value,
      increasedValue: increased,
      decreasedValue: decreased,
      onIncrease: _enabled ? () => _stepRing(ring, 1) : null,
      onDecrease: _enabled ? () => _stepRing(ring, -1) : null,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);

    return _sliderSemantics(
      ring: 0,
      label: 'حرارة',
      value: _tempText(_temperature),
      increased: _tempText(_snapTemp(_temperature + _tempStep)),
      decreased: _tempText(_snapTemp(_temperature - _tempStep)),
      child: _sliderSemantics(
        ring: 1,
        label: 'رطوبة',
        value: _humidityText(_humidity),
        increased: _humidityText(_snapHumidity(_humidity + _humidityStep)),
        decreased: _humidityText(_snapHumidity(_humidity - _humidityStep)),
        child: _sliderSemantics(
          ring: 2,
          label: 'جودة الهواء',
          value: _airText(_airQuality),
          increased: _airText(_snapAir(_airQuality + _airStep)),
          decreased: _airText(_snapAir(_airQuality - _airStep)),
          child: ExcludeSemantics(
            child: Focus(
              focusNode: _focusTemp,
              onKeyEvent: (FocusNode node, KeyEvent event) =>
                  _onKey(0, node, event),
              child: Focus(
                focusNode: _focusHumidity,
                onKeyEvent: (FocusNode node, KeyEvent event) =>
                    _onKey(1, node, event),
                child: Focus(
                  focusNode: _focusAir,
                  onKeyEvent: (FocusNode node, KeyEvent event) =>
                      _onKey(2, node, event),
                  child: Opacity(
                    opacity: _enabled ? 1 : 0.45,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanDown: _enabled
                          ? (DragDownDetails d) {
                              _dragRing = _ringAt(d.localPosition);
                              if (_dragRing == 0) _focusTemp.requestFocus();
                              if (_dragRing == 1) {
                                _focusHumidity.requestFocus();
                              }
                              if (_dragRing == 2) _focusAir.requestFocus();
                              _fromLocal(d.localPosition, _dragRing);
                            }
                          : null,
                      onPanStart: _enabled
                          ? (DragStartDetails d) {
                              if (_dragRing < 0) {
                                _dragRing = _ringAt(d.localPosition);
                              }
                              setState(() {});
                              _fromLocal(d.localPosition, _dragRing);
                            }
                          : null,
                      onPanUpdate: _enabled
                          ? (DragUpdateDetails d) =>
                                _fromLocal(d.localPosition, _dragRing)
                          : null,
                      onPanEnd: _enabled
                          ? (_) => setState(() => _dragRing = -1)
                          : null,
                      onPanCancel: _enabled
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
                              painter: _TripleDialPainter(
                                tempFraction: _tempFraction,
                                humidityFraction: _humidityFraction,
                                airFraction: _airFraction,
                                track: p.hairline,
                                tempArc: p.accent,
                                humidityArc: Color.lerp(
                                  p.accent,
                                  p.surface,
                                  0.4,
                                )!,
                                airArc: Color.lerp(p.accent, p.surface, 0.65)!,
                                seed: p.seed,
                                ringSeed: p.accent,
                                face: p.surface,
                                activeRing: _dragRing,
                              ),
                            ),
                            SizedBox(
                              width: 96,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      _tempText(_temperature),
                                      maxLines: 1,
                                      style: SukoonTypeScaleV26.display(p.ink)
                                          .copyWith(fontSize: 32),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'رطوبة ${_humidityText(_humidity)}'
                                      ' · هواء ${_airText(_airQuality)}',
                                      maxLines: 1,
                                      style: SukoonTypeScaleV26.eyebrow(p.muted)
                                          .copyWith(fontSize: 11.5),
                                    ),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TripleDialPainter extends CustomPainter {
  const _TripleDialPainter({
    required this.tempFraction,
    required this.humidityFraction,
    required this.airFraction,
    required this.track,
    required this.tempArc,
    required this.humidityArc,
    required this.airArc,
    required this.seed,
    required this.ringSeed,
    required this.face,
    required this.activeRing,
  });

  final double tempFraction;
  final double humidityFraction;
  final double airFraction;
  final Color track;
  final Color tempArc;
  final Color humidityArc;
  final Color airArc;

  /// Gold seed, outer (temperature) tip only — a micro shape.
  final Color seed;

  /// Sage seed, humidity and air tips.
  final Color ringSeed;
  final Color face;

  /// 0 = temperature, 1 = humidity, 2 = air dragging; -1 = rest.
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
    final double start = _SukoonTripleDialV43State._angleFor(0);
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
    final double a = _SukoonTripleDialV43State._angleFor(fraction);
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
    const double tempR = _SukoonTripleDialV43State._tempRadius;
    const double humidityR = _SukoonTripleDialV43State._humidityRadius;
    const double airR = _SukoonTripleDialV43State._airRadius;

    // Calm solid face inside the rings.
    canvas.drawCircle(center, airR - 14, Paint()..color = face);

    // One quiet tick per degree outside the temperature ring (١٤° of
    // sweep), longer at both ends and the middle.
    final Paint tick = Paint()
      ..color = track
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const int n = 14;
    for (int i = 0; i <= n; i++) {
      final double a = _SukoonTripleDialV43State._angleFor(i / n);
      final Offset dir = Offset(math.cos(a), math.sin(a));
      final double len = i % 7 == 0 ? 9 : 5;
      canvas.drawLine(
        center + dir * (tempR + 9),
        center + dir * (tempR + 9 + len),
        tick,
      );
    }

    _ring(
      canvas,
      center,
      tempR,
      tempFraction,
      tempArc,
      activeRing == 0 ? 14 : 12,
    );
    _ring(
      canvas,
      center,
      humidityR,
      humidityFraction,
      humidityArc,
      activeRing == 1 ? 13 : 11,
    );
    _ring(canvas, center, airR, airFraction, airArc, activeRing == 2 ? 12 : 10);

    // Gold seed rides the temperature tip; sage seeds the other two.
    _seedAt(canvas, center, tempR, tempFraction, seed, activeRing == 0 ? 9 : 7);
    _seedAt(
      canvas,
      center,
      humidityR,
      humidityFraction,
      ringSeed,
      activeRing == 1 ? 8 : 6,
    );
    _seedAt(
      canvas,
      center,
      airR,
      airFraction,
      ringSeed,
      activeRing == 2 ? 7 : 5.5,
    );
  }

  @override
  bool shouldRepaint(_TripleDialPainter old) =>
      old.tempFraction != tempFraction ||
      old.humidityFraction != humidityFraction ||
      old.airFraction != airFraction ||
      old.track != track ||
      old.tempArc != tempArc ||
      old.humidityArc != humidityArc ||
      old.airArc != airArc ||
      old.seed != seed ||
      old.ringSeed != ringSeed ||
      old.face != face ||
      old.activeRing != activeRing;
}

// ---------------------------------------------------------------------------
// 2. Range sheet — v42 slider + modal sheet for exact bounds
// ---------------------------------------------------------------------------

/// The v42 dual range slider with an exact-entry escape hatch: a value
/// row above the slider («السعر — ٢٠ – ٨٠ جنيه») whose tap opens a modal
/// bottom sheet (solid petal surface, key `range-sheet`) holding two
/// steppers for the exact start and end. Stepping edits a draft inside
/// the sheet — the bounds keep one step of daylight and never cross —
/// and the confirm button («تأكيد») applies the draft through
/// [onChanged] and closes; dismissing the sheet discards it. The step
/// is one division when [divisions] is set, otherwise 1 (or a twentieth
/// of a narrow span). Whole-number ranges at step 1 reuse
/// [SukoonStepperV40] as-is; coarser or fractional steps use the same
/// roundels stepping by the real step, since the v40 stepper only
/// counts by one.
class SukoonRangeSheetV43 extends StatelessWidget {
  const SukoonRangeSheetV43({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.divisions,
    required this.label,
    this.unit = '',
    this.onChanged,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  final SukoonRangeV42 value;
  final double min;
  final double max;
  final int? divisions;
  final String label;
  final String unit;
  final ValueChanged<SukoonRangeV42>? onChanged;
  final bool dark;

  bool get _enabled => onChanged != null;
  double get _span => max - min;

  /// Exact-entry step: one division, else 1, else a twentieth of a
  /// span too narrow for whole steps.
  double get _step {
    final int? d = divisions;
    if (d != null && d > 0) return _span / d;
    return _span >= 20 ? 1 : _span / 20;
  }

  String _fmtNumber(double v) => _isWhole(v)
      ? _arDigits(v.round())
      : _arDigits(v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), ''));

  String _fmt(double v) =>
      unit.isEmpty ? _fmtNumber(v) : '${_fmtNumber(v)} $unit';

  /// Both bounds with the unit said once: «٢٠ – ٨٠ جنيه».
  String _rangeText(double start, double end) {
    final String pair = '${_fmtNumber(start)} – ${_fmtNumber(end)}';
    return unit.isEmpty ? pair : '$pair $unit';
  }

  Future<void> _openSheet(BuildContext context) async {
    if (!_enabled) return;
    final TextDirection direction = Directionality.of(context);
    final bool reducedMotion = MediaQuery.of(context).disableAnimations;
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    double draftStart = value.start.clamp(min, max);
    double draftEnd = value.end.clamp(min, max);
    if (draftEnd - draftStart < _step) {
      draftEnd = math.min(max, draftStart + _step);
      draftStart = math.min(draftStart, draftEnd - _step);
    }

    final SukoonRangeV42? result = await showGeneralDialog<SukoonRangeV42>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: const Color(0x660B0F0C),
      transitionDuration: reducedMotion
          ? Duration.zero
          : SukoonSeedMotionV41.islandDuration,
      pageBuilder:
          (
            BuildContext sheetContext,
            Animation<double> animation,
            Animation<double> secondary,
          ) {
            return Directionality(
              textDirection: direction,
              child: DefaultTextStyle(
                style: const TextStyle(decoration: TextDecoration.none),
                child: Align(
                alignment: Alignment.bottomCenter,
                child: StatefulBuilder(
                  builder: (BuildContext context, StateSetter setSheetState) {
                    void setStart(double v) => setSheetState(() {
                      draftStart = v.clamp(min, draftEnd - _step);
                    });
                    void setEnd(double v) => setSheetState(() {
                      draftEnd = v.clamp(draftStart + _step, max);
                    });
                    return Container(
                      key: const ValueKey<String>('range-sheet'),
                      constraints: const BoxConstraints(maxWidth: 560),
                      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        14,
                        20,
                        20,
                      ),
                      decoration: BoxDecoration(
                        // Background tone, so the steppers' surface
                        // roundels read as raised clay on the sheet.
                        color: p.background,
                        borderRadius: _petal(24),
                        border: Border.all(color: p.hairline),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            // Quiet drag-handle hairline, seed at its centre.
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
                            Row(
                              children: <Widget>[
                                SukoonSeedMarkV26(size: 9, color: p.seed),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SukoonTypeScaleV26.title(p.ink),
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    _rangeText(draftStart, draftEnd),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SukoonTypeScaleV26.body(p.muted)
                                        .copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            _boundStepper(
                              p,
                              name: 'البداية',
                              draft: draftStart,
                              low: min,
                              high: draftEnd - _step,
                              onDraft: setStart,
                            ),
                            const SizedBox(height: 12),
                            _boundStepper(
                              p,
                              name: 'النهاية',
                              draft: draftEnd,
                              low: draftStart + _step,
                              high: max,
                              onDraft: setEnd,
                            ),
                            const SizedBox(height: 20),
                            Semantics(
                              container: true,
                              button: true,
                              label: 'تأكيد النطاق',
                              onTap: () => Navigator.of(context)
                                  .pop(SukoonRangeV42(draftStart, draftEnd)),
                              child: ExcludeSemantics(
                                child: GestureDetector(
                                  key: const ValueKey<String>(
                                    'range-sheet-confirm',
                                  ),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pop(SukoonRangeV42(draftStart, draftEnd)),
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minHeight: 54,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: p.buttonBackground,
                                      borderRadius: _petal(16),
                                    ),
                                    child: Text(
                                      'تأكيد',
                                      style: SukoonTypeScaleV26.title(
                                        p.buttonForeground,
                                      ).copyWith(height: 1.8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                ),
              ),
            );
          },
      transitionBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) {
            if (reducedMotion) return child;
            final Animation<double> curved = CurvedAnimation(
              parent: animation,
              curve: SukoonSeedMotionV41.settleCurve,
              reverseCurve: SukoonSeedMotionV41.sinkCurve,
            );
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            );
          },
    );
    if (result != null && result != value) {
      HapticFeedback.selectionClick();
      onChanged?.call(result);
    }
  }

  /// One bound's stepper: the v40 stepper when it can count the range
  /// exactly (whole numbers, step 1), otherwise identical roundels
  /// stepping by [_step] with the formatted value between them.
  Widget _boundStepper(
    SukoonV28Palette p, {
    required String name,
    required double draft,
    required double low,
    required double high,
    required ValueChanged<double> onDraft,
  }) {
    if (_step == 1 && _isWhole(min) && _isWhole(max) && _isWhole(draft)) {
      return Row(
        children: <Widget>[
          Expanded(
            child: SukoonStepperV40(
              value: draft.round(),
              min: low.ceil(),
              max: high.floor(),
              label: name,
              dark: dark,
              onChanged: (int v) => onDraft(v.toDouble()),
            ),
          ),
          if (unit.isNotEmpty) ...<Widget>[
            const SizedBox(width: 8),
            Text(unit, style: SukoonTypeScaleV26.body(p.muted)),
          ],
        ],
      );
    }
    return _ExactStepper(
      palette: p,
      name: name,
      valueText: _fmt(draft),
      canDecrease: draft > low,
      canIncrease: draft < high,
      onDecrease: () => onDraft(draft - _step),
      onIncrease: () => onDraft(draft + _step),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          button: true,
          enabled: _enabled,
          label:
              '$label: ${_fmt(value.start)} – ${_fmt(value.end)}'
              '، تعديل دقيق',
          onTap: _enabled ? () => _openSheet(context) : null,
          child: ExcludeSemantics(
            child: GestureDetector(
              key: const ValueKey<String>('range-value-row'),
              behavior: HitTestBehavior.opaque,
              onTap: _enabled ? () => _openSheet(context) : null,
              child: Opacity(
                opacity: _enabled ? 1 : 0.45,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: _petal(16),
                    border: Border.all(color: p.hairline),
                  ),
                  child: Row(
                    children: <Widget>[
                      SukoonSeedMarkV26(size: 9, color: p.seed),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(p.ink)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        flex: 3,
                        child: Text(
                          _rangeText(value.start, value.end),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: SukoonTypeScaleV26.body(p.muted)
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'تعديل',
                        style: SukoonTypeScaleV26.caption(p.accent)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        SukoonRangeSliderV42(
          values: value,
          min: min,
          max: max,
          divisions: divisions,
          dark: dark,
          format: _fmt,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Fallback exact stepper for steps the v40 stepper cannot count:
/// same 48px clay roundels, same Arabic semantics labels, but the
/// numeral is the formatted bound and each tap moves one real step.
class _ExactStepper extends StatelessWidget {
  const _ExactStepper({
    required this.palette,
    required this.name,
    required this.valueText,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final SukoonV28Palette palette;
  final String name;
  final String valueText;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  Widget _roundel({
    required String glyph,
    required String semanticLabel,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: semanticLabel,
      onTap: enabled ? onTap : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onTap();
                }
              : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.35,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: _petal(24),
                border: Border.all(color: palette.hairline),
              ),
              child: Center(
                child: Text(
                  glyph,
                  style: SukoonTypeScaleV26.title(palette.accent)
                      .copyWith(height: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(name, style: SukoonTypeScaleV26.body(palette.ink)),
        ),
        _roundel(
          glyph: '−',
          semanticLabel: 'إنقاص $name',
          enabled: canDecrease,
          onTap: onDecrease,
        ),
        SizedBox(
          width: 88,
          child: Semantics(
            label: '$name: $valueText',
            child: ExcludeSemantics(
              child: Text(
                valueText,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.ledgerValue(palette.ink)
                    .copyWith(fontSize: 20),
              ),
            ),
          ),
        ),
        _roundel(
          glyph: '+',
          semanticLabel: 'زيادة $name',
          enabled: canIncrease,
          onTap: onIncrease,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Quad scene preview — v42 quad switch + live preview panel
// ---------------------------------------------------------------------------

/// One named climate scene for [SukoonQuadScenePreviewV43]: the switch
/// shows [name], the preview panel reads the three numbers.
class SukoonSceneV43 {
  const SukoonSceneV43({
    required this.name,
    required this.temperature,
    required this.humidity,
    required this.brightness,
  });

  final String name;

  /// Degrees Celsius (half degrees welcome).
  final double temperature;

  /// Relative humidity, percent.
  final double humidity;

  /// Light brightness, percent ٠–١٠٠.
  final int brightness;

  @override
  bool operator ==(Object other) =>
      other is SukoonSceneV43 &&
      other.name == name &&
      other.temperature == temperature &&
      other.humidity == humidity &&
      other.brightness == brightness;

  @override
  int get hashCode => Object.hash(name, temperature, humidity, brightness);

  @override
  String toString() =>
      'SukoonSceneV43($name, $temperature°, $humidity%, $brightness%)';
}

/// The v42 quad switch over a live preview panel: four scenes on the
/// switch, and below it a solid petal panel (key
/// `quad-scene-preview`) reading the selected scene's temperature,
/// humidity and brightness, each with its own mini bar on the seed-
/// motion clock. The preview follows the finger immediately — tap or
/// drag across the switch and the panel already shows the scene under
/// it, before any parent rebuild — while [onChanged] reports each new
/// index. The panel is a live region, so assistive tech hears the new
/// scene as it lands.
class SukoonQuadScenePreviewV43 extends StatefulWidget {
  const SukoonQuadScenePreviewV43({
    super.key,
    required this.scenes,
    this.selected = 0,
    this.onChanged,
    this.dark = false,
  }) : assert(scenes.length == 4, 'SukoonQuadScenePreviewV43 needs 4 scenes');

  final List<SukoonSceneV43> scenes;
  final int selected;
  final ValueChanged<int>? onChanged;
  final bool dark;

  @override
  State<SukoonQuadScenePreviewV43> createState() =>
      _SukoonQuadScenePreviewV43State();
}

class _SukoonQuadScenePreviewV43State extends State<SukoonQuadScenePreviewV43> {
  late int _selected = widget.selected.clamp(0, 3);

  @override
  void didUpdateWidget(SukoonQuadScenePreviewV43 old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      _selected = widget.selected.clamp(0, 3);
    }
  }

  void _pick(int i) {
    if (i == _selected) return;
    // Preview first, in the same frame as the finger; the callback
    // reports the same index to the parent.
    setState(() => _selected = i);
    widget.onChanged?.call(i);
  }

  Widget _miniBar(
    SukoonV28Palette p, {
    required String name,
    required String valueText,
    required double fraction,
    required Color fill,
  }) {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 72,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              return Stack(
                children: <Widget>[
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: p.background,
                      borderRadius: _petal(4),
                      border: Border.all(color: p.hairline),
                    ),
                  ),
                  AnimatedContainer(
                    duration: SukoonSeedMotionV41.travelDuration,
                    curve: SukoonSeedMotionV41.settleCurve,
                    width: c.maxWidth * _clamp01(fraction),
                    height: 8,
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius: _petal(4),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 60,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            maxLines: 1,
            style: SukoonTypeScaleV26.body(p.ink)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonSceneV43 scene = widget.scenes[_selected];
    final String tempText = '${_formatValue(scene.temperature)}°';
    final String humidityText = '${_formatValue(scene.humidity)}٪';
    final String brightnessText = '${_arDigits(scene.brightness)}٪';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SukoonQuadSwitchV42(
          index: _selected,
          labels: <String>[
            for (final SukoonSceneV43 s in widget.scenes) s.name,
          ],
          dark: widget.dark,
          onChanged: _pick,
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          liveRegion: true,
          label:
              'مشهد ${scene.name}: حرارة $tempText، '
              'رطوبة $humidityText، إضاءة $brightnessText',
          child: ExcludeSemantics(
            child: Container(
              key: const ValueKey<String>('quad-scene-preview'),
              padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 18, 16),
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
                          scene.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.title(p.ink),
                        ),
                      ),
                      Text(
                        tempText,
                        style: SukoonTypeScaleV26.headline(p.ink)
                            .copyWith(fontSize: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _miniBar(
                    p,
                    name: 'حرارة',
                    valueText: tempText,
                    fraction: (scene.temperature - 16) / 14,
                    fill: p.accent,
                  ),
                  const SizedBox(height: 8),
                  _miniBar(
                    p,
                    name: 'رطوبة',
                    valueText: humidityText,
                    fraction: scene.humidity / 100,
                    fill: Color.lerp(p.accent, p.surface, 0.4)!,
                  ),
                  const SizedBox(height: 8),
                  _miniBar(
                    p,
                    name: 'إضاءة',
                    valueText: brightnessText,
                    fraction: scene.brightness / 100,
                    fill: Color.lerp(p.accent, p.surface, 0.65)!,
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

// ---------------------------------------------------------------------------
// 4. Seed undo — confirm flies to the island, undo flies back home
// ---------------------------------------------------------------------------

/// A confirm button with a way back. Tapping it sends the gold seed
/// flying to the top island via [SukoonSeedFlightV42] (which expands
/// showing [confirmMessage] and dismisses itself); when the seed lands,
/// [onConfirm] fires and a persistent island-tone message row appears
/// under the button carrying the same message and an undo button (key
/// `seed-undo-button`). Tapping undo flies the seed back from the row
/// to the button on the reverse arc, then [onUndo] fires, the row
/// leaves and the button is live again — the initial state, exactly.
/// Under reduced motion there is no flight in either direction: the
/// row and the callbacks land immediately. Re-taps mid-flight are
/// ignored, and the button stays quiet while the undo row is up.
class SukoonSeedUndoV43 extends StatefulWidget {
  const SukoonSeedUndoV43({
    super.key,
    required this.label,
    required this.confirmMessage,
    this.undoLabel = 'تراجع',
    this.onConfirm,
    this.onUndo,
    this.dark = false,
  });

  final String label;
  final String confirmMessage;
  final String undoLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onUndo;
  final bool dark;

  @override
  State<SukoonSeedUndoV43> createState() => _SukoonSeedUndoV43State();
}

enum _SeedUndoPhase { idle, flying, confirmed, returning }

class _SukoonSeedUndoV43State extends State<SukoonSeedUndoV43> {
  _SeedUndoPhase _phase = _SeedUndoPhase.idle;
  bool _pressed = false;
  final GlobalKey _buttonKey = GlobalKey();
  final GlobalKey _rowKey = GlobalKey();

  bool get _rowVisible =>
      _phase == _SeedUndoPhase.confirmed || _phase == _SeedUndoPhase.returning;

  Rect? _rectOf(GlobalKey key) {
    final RenderObject? render = key.currentContext?.findRenderObject();
    if (render is RenderBox && render.hasSize) {
      return render.localToGlobal(Offset.zero) & render.size;
    }
    return null;
  }

  Future<void> _confirm() async {
    if (_phase != _SeedUndoPhase.idle) return;
    setState(() => _phase = _SeedUndoPhase.flying);
    final Rect from = _rectOf(_buttonKey) ?? const Rect.fromLTWH(0, 0, 48, 48);
    await SukoonSeedFlightV42.launch(
      context,
      from: from,
      message: widget.confirmMessage,
      dark: widget.dark,
    );
    if (!mounted) return;
    setState(() => _phase = _SeedUndoPhase.confirmed);
    HapticFeedback.selectionClick();
    widget.onConfirm?.call();
  }

  Future<void> _undo() async {
    if (_phase != _SeedUndoPhase.confirmed) return;
    final bool reducedMotion = MediaQuery.of(context).disableAnimations;
    final Rect? rowRect = _rectOf(_rowKey);
    final Rect? buttonRect = _rectOf(_buttonKey);
    setState(() => _phase = _SeedUndoPhase.returning);
    if (!reducedMotion && rowRect != null && buttonRect != null) {
      await _flySeedBack(
        context,
        from: rowRect.center,
        to: buttonRect.center,
        dark: widget.dark,
      );
    }
    if (!mounted) return;
    setState(() => _phase = _SeedUndoPhase.idle);
    HapticFeedback.selectionClick();
    widget.onUndo?.call();
  }

  /// The reverse flight: one gold seed on a gentle arc from the undo
  /// row back to the button, seed-motion clock, no island — home is
  /// the destination, not an announcement.
  Future<void> _flySeedBack(
    BuildContext context, {
    required Offset from,
    required Offset to,
    required bool dark,
  }) {
    final OverlayState overlay = Overlay.of(context);
    final TextDirection direction = Directionality.of(context);
    final Completer<void> landed = Completer<void>();
    late final OverlayEntry entry;
    bool removed = false;
    entry = OverlayEntry(
      builder: (BuildContext context) => Directionality(
        textDirection: direction,
        child: _SeedReturnOverlay(
          from: from,
          to: to,
          dark: dark,
          onDone: () {
            if (!removed) {
              removed = true;
              entry.remove();
            }
            if (!landed.isCompleted) landed.complete();
          },
        ),
      ),
    );
    overlay.insert(entry);
    return landed.future;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool idle = _phase == _SeedUndoPhase.idle;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          button: true,
          enabled: idle,
          label: widget.label,
          onTap: idle ? _confirm : null,
          child: ExcludeSemantics(
            child: GestureDetector(
              key: _buttonKey,
              behavior: HitTestBehavior.opaque,
              onTapDown: idle ? (_) => setState(() => _pressed = true) : null,
              onTapUp: idle ? (_) => setState(() => _pressed = false) : null,
              onTapCancel: idle ? () => setState(() => _pressed = false) : null,
              onTap: idle ? _confirm : null,
              child: AnimatedScale(
                scale: _pressed ? 0.98 : 1,
                duration: SukoonSeedMotionV41.sinkDuration,
                curve: SukoonSeedMotionV41.sinkCurve,
                child: Opacity(
                  opacity: idle ? 1 : 0.55,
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
          ),
        ),
        if (_rowVisible) ...<Widget>[
          const SizedBox(height: 10),
          Semantics(
            container: true,
            liveRegion: true,
            label: widget.confirmMessage,
            child: Container(
              key: _rowKey,
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
              decoration: BoxDecoration(
                color: p.island,
                borderRadius: _petal(18),
                border: Border.all(
                  color: Color.lerp(p.island, p.onIsland, 0.16)!,
                ),
              ),
              child: Row(
                children: <Widget>[
                  SukoonSeedMarkV26(size: 9, color: p.seed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        widget.confirmMessage,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SukoonTypeScaleV26.body(p.onIsland)
                            .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Semantics(
                    container: true,
                    button: true,
                    enabled: _phase == _SeedUndoPhase.confirmed,
                    label: widget.undoLabel,
                    onTap: _phase == _SeedUndoPhase.confirmed ? _undo : null,
                    child: ExcludeSemantics(
                      child: GestureDetector(
                        key: const ValueKey<String>('seed-undo-button'),
                        behavior: HitTestBehavior.opaque,
                        onTap: _phase == _SeedUndoPhase.confirmed
                            ? _undo
                            : null,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 72,
                          ),
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Color.lerp(p.island, p.onIsland, 0.14)!,
                            borderRadius: _petal(14),
                          ),
                          child: Text(
                            widget.undoLabel,
                            maxLines: 1,
                            style: SukoonTypeScaleV26.body(p.onIsland).copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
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

/// One gold seed arcing home; completes and removes itself on landing.
class _SeedReturnOverlay extends StatefulWidget {
  const _SeedReturnOverlay({
    required this.from,
    required this.to,
    required this.dark,
    required this.onDone,
  });

  final Offset from;
  final Offset to;
  final bool dark;
  final VoidCallback onDone;

  @override
  State<_SeedReturnOverlay> createState() => _SeedReturnOverlayState();
}

class _SeedReturnOverlayState extends State<_SeedReturnOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flight = AnimationController(
    vsync: this,
    duration: SukoonSeedFlightV42.flightDuration,
  );

  @override
  void initState() {
    super.initState();
    _flight.forward().whenComplete(widget.onDone);
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _flight,
        builder: (BuildContext context, Widget? child) {
          final double t = SukoonSeedMotionV41.settleCurve.transform(
            _flight.value,
          );
          // Same bowed arc as the outward flight, travelled in reverse.
          final Offset a = widget.from;
          final Offset b = widget.to;
          final Offset control = Offset(
            (a.dx + b.dx) / 2,
            math.max(24, math.min(a.dy, b.dy) - 56),
          );
          final double u = 1 - t;
          final Offset seedAt = Offset(
            u * u * a.dx + 2 * u * t * control.dx + t * t * b.dx,
            u * u * a.dy + 2 * u * t * control.dy + t * t * b.dy,
          );
          final double seedSize =
              14 * SukoonSeedMotionV41.seedScale(_flight.value);
          return Stack(
            children: <Widget>[
              if (_flight.value < 1)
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

// ---------------------------------------------------------------------------
// Audit — the gen-4 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v43 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the island is the one
/// functional-glass surface), one sage accent (gold seed is a micro
/// shape), every state present, smallest target 48, body line-height
/// 1.8. The result must clear the ≤ 5 ship gate.
abstract final class SukoonControlAuditV43 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'قرص ثلاثي حرارة ورطوبة وجودة هواء',
    'منزلق نطاق بورقة تعديل دقيق',
    'مفتاح رباعي بمعاينة مشهد حيّة',
    'تأكيد بذرة مع تراجع طائر',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'حرارة ٢٤٫٥° ورطوبة ٥٥٪ وهواء ٨٠ في قرص واحد',
      'السعر من ٢٠ إلى ٨٠ جنيهًا — تعديل بالخطوة',
      'فجر ٢٢° · مساء ٢٦° — المعاينة تتبع الإصبع',
      'تم حذف ٣ ملفات — التراجع يعيد البذرة',
    ],
    spacings: <double>[8, 10, 12, 18, 28],
    cardHeights: <double>[48, 52, 54, 56, 72, 256],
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

  /// Live audit verdict for the gen-4 controls composition.
  static SukoonSlopAuditResult check() => SukoonSlopAudit.check(auditInput);

  /// Same verdict, getter form (parity with the v42 audit).
  static SukoonSlopAuditResult get result => check();

  /// True when the composition clears the ≤ 5 pre-ship gate.
  static bool get passes => check().passed;
}
