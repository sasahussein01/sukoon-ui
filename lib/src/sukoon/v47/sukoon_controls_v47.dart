// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v47 — controls, generation eight.
///
/// The v46 editors grow one dimension each: the day curve's points now
/// carry a named scene («نوم» / «صباح» / «عمل» / «سهرة») and move in
/// time as well as temperature — horizontal drag walks a point's hour
/// without ever crossing its neighbours, scene chips rename it — the
/// range comparison grows to four periods (solid fill, solid outline,
/// dashed outline, dotted outline, one sage throughout), the room map
/// gains sound and temperature beside light and warmth, and the undo
/// island shows a mini history of the last three entries and answers
/// a sequential swipe: toward the reading end undoes, toward the
/// reading start redoes, one step per drag.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the island, dock and sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction — the petal-and-seed mark that
/// separates Sukoon from iPhone glass), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV47] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import '../../range_slider_parts.dart' show RangeValues;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';

/// Version stamp for v47 controls.
const String sukoonControlsV47Version = '47.0.0';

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

/// The seed mark as a path centred on [center]: a petal teardrop,
/// tip up. Shape, never glow.
Path _seedPath(Offset center, double size) {
  final double w = size;
  final double h = size * 1.25;
  return Path()
    ..moveTo(center.dx, center.dy - h / 2)
    ..quadraticBezierTo(
      center.dx + w / 2,
      center.dy - h * 0.05,
      center.dx + w * 0.28,
      center.dy + h * 0.38,
    )
    ..quadraticBezierTo(
      center.dx,
      center.dy + h / 2,
      center.dx - w * 0.28,
      center.dy + h * 0.38,
    )
    ..quadraticBezierTo(
      center.dx - w / 2,
      center.dy - h * 0.05,
      center.dx,
      center.dy - h / 2,
    )
    ..close();
}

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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV47');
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
                  horizontal: 10,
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
// 1. Day scene curve — scene points that move in time and temperature
// ---------------------------------------------------------------------------

/// One point of [SukoonDaySceneCurveV47]: at [hour] (٠–٢٣) the home
/// enters [scene] («نوم», «صباح», …) at [temp] Celsius (edited in ٠٫٥
/// steps between ١٦ and ٣٠).
class SukoonScenePointV47 {
  const SukoonScenePointV47({
    required this.hour,
    required this.temp,
    required this.scene,
  });

  final int hour;
  final double temp;
  final String scene;

  SukoonScenePointV47 copyWith({int? hour, double? temp, String? scene}) =>
      SukoonScenePointV47(
        hour: hour ?? this.hour,
        temp: temp ?? this.temp,
        scene: scene ?? this.scene,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonScenePointV47 &&
      other.hour == hour &&
      other.temp == temp &&
      other.scene == scene;

  @override
  int get hashCode => Object.hash(hour, temp, scene);

  @override
  String toString() =>
      'SukoonScenePointV47(hour: $hour, temp: $temp, scene: $scene)';
}

/// A 24-hour scene curve the hand can rewrite.
///
/// The strip draws one smooth curve through the scene points — solid
/// sage fill under one sage stroke, never a gradient — each point a
/// seed marker labelled with its scene and hour, the gold seed riding
/// the curve at [currentHour] (interpolated between neighbours). Hour
/// ٠ sits at the reading start, so the day flows right-to-left in RTL.
/// Gestures, locked to the dominant axis once the drag passes a few
/// pixels:
///
/// * tap a point (or near it) to select it;
/// * vertical drag on the selected/nearest point rewrites its
///   temperature (snap ٠٫٥°, clamp ١٦–٣٠°);
/// * horizontal drag moves its hour (snap ١, clamp ٠–٢٣), stopping
///   strictly between its neighbours — points never cross and never
///   share an hour;
/// * the scene chips under the strip (48px) rename the selected
///   point's scene.
///
/// Every edit fires [onChanged] with the full list, sorted by hour.
/// The summary line is derived from the data on every edit (selected
/// point plus the day's low and high). Keyboard, when focused:
/// up/down adjust temperature, left/right move the hour — left is
/// later in RTL, earlier in LTR, matching the strip. Semantics expose
/// the strip as one slider for the selected point's temperature, with
/// increase/decrease actions and the summary in its label.
class SukoonDaySceneCurveV47 extends StatefulWidget {
  const SukoonDaySceneCurveV47({
    super.key,
    required this.points,
    required this.onChanged,
    this.currentHour = 14,
    this.scenes = const <String>['نوم', 'صباح', 'عمل', 'سهرة'],
    this.dark = false,
  });

  /// The scene points, sorted by hour; echoed back sorted through
  /// [onChanged] on every edit.
  final List<SukoonScenePointV47> points;

  /// Fires with the full new list whenever a point changes.
  final ValueChanged<List<SukoonScenePointV47>> onChanged;

  /// Hour carrying the gold seed (the «now» of the day).
  final int currentHour;

  /// Scene names offered by the chips row.
  final List<String> scenes;
  final bool dark;

  @override
  State<SukoonDaySceneCurveV47> createState() => _SukoonDaySceneCurveV47State();
}

class _SukoonDaySceneCurveV47State extends State<SukoonDaySceneCurveV47> {
  static const double _minTemp = 16;
  static const double _maxTemp = 30;
  static const double _stripHeight = 184;
  static const double _plotTop = 44;
  static const double _plotBottom = 164;

  late List<SukoonScenePointV47> _points = _sorted(widget.points);
  late int _selectedIndex = _nearestIndex(widget.currentHour);
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonDaySceneCurveV47');

  // Drag bookkeeping: mode locks to the dominant axis past ٨px.
  Offset? _dragStart;
  int _dragIndex = 0;
  double _dragStartTemp = 0;
  int _dragStartHour = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (temp), 2 horizontal (hour)

  static List<SukoonScenePointV47> _sorted(List<SukoonScenePointV47> points) =>
      List<SukoonScenePointV47>.of(points)
        ..sort((a, b) => a.hour.compareTo(b.hour));

  static bool _samePoints(
    List<SukoonScenePointV47> a,
    List<SukoonScenePointV47> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonDaySceneCurveV47 old) {
    super.didUpdateWidget(old);
    if (!_samePoints(widget.points, old.points)) {
      _points = _sorted(widget.points);
      if (_selectedIndex >= _points.length) {
        _selectedIndex = _points.isEmpty ? 0 : _points.length - 1;
      }
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  int _nearestIndex(int hour) {
    if (_points.isEmpty) return 0;
    int best = 0;
    for (int i = 1; i < _points.length; i++) {
      if ((_points[i].hour - hour).abs() < (_points[best].hour - hour).abs()) {
        best = i;
      }
    }
    return best;
  }

  SukoonScenePointV47? get _selected => _points.isEmpty
      ? null
      : _points[_selectedIndex.clamp(0, _points.length - 1)];

  double get _tempScale => (_plotBottom - _plotTop) / (_maxTemp - _minTemp);

  double _xOf(int hour, double width, bool rtl) {
    final double f = _clamp01(hour.clamp(0, 23) / 23);
    return rtl ? width * (1 - f) : width * f;
  }

  double _yOf(double temp) =>
      _plotBottom -
      _clamp01((temp - _minTemp) / (_maxTemp - _minTemp)) *
          (_plotBottom - _plotTop);

  /// Index of the point whose hour column is nearest [dx].
  int _indexAt(double dx, double width, bool rtl) {
    if (_points.isEmpty || width <= 0) return _selectedIndex;
    int best = 0;
    double bestDistance = double.infinity;
    for (int i = 0; i < _points.length; i++) {
      final double d = (dx - _xOf(_points[i].hour, width, rtl)).abs();
      if (d < bestDistance) {
        bestDistance = d;
        best = i;
      }
    }
    return best;
  }

  void _select(int index) {
    if (_points.isEmpty) return;
    final int next = index.clamp(0, _points.length - 1);
    if (next == _selectedIndex) return;
    setState(() => _selectedIndex = next);
    HapticFeedback.selectionClick();
  }

  /// Replace one point and emit the full sorted list. Quiet when the
  /// new point equals the old one.
  void _emitPoint(int index, SukoonScenePointV47 next) {
    if (index < 0 || index >= _points.length) return;
    if (_points[index] == next) return;
    setState(() {
      _points = List<SukoonScenePointV47>.of(_points);
      _points[index] = next;
      _points = _sorted(_points);
      _selectedIndex = _points.indexOf(next);
    });
    HapticFeedback.selectionClick();
    widget.onChanged(List<SukoonScenePointV47>.unmodifiable(_points));
  }

  void _setTemp(int index, double raw) {
    if (index < 0 || index >= _points.length) return;
    final double next = _snap(
      raw.clamp(_minTemp, _maxTemp),
      0.5,
    ).clamp(_minTemp, _maxTemp);
    _emitPoint(index, _points[index].copyWith(temp: next));
  }

  /// Move one point's hour: snap ١, clamp ٠–٢٣, and strictly between
  /// its neighbours so points never cross or share an hour.
  void _setHour(int index, int rawHour) {
    if (index < 0 || index >= _points.length) return;
    final int low = index > 0 ? _points[index - 1].hour + 1 : 0;
    final int high = index < _points.length - 1
        ? _points[index + 1].hour - 1
        : 23;
    if (high < low) return;
    _emitPoint(index, _points[index].copyWith(hour: rawHour.clamp(low, high)));
  }

  void _renameSelected(String scene) {
    final SukoonScenePointV47? point = _selected;
    if (point == null) return;
    _emitPoint(_selectedIndex, point.copyWith(scene: scene));
  }

  void _stepTemp(int direction) {
    final SukoonScenePointV47? point = _selected;
    if (point == null) return;
    _setTemp(_selectedIndex, point.temp + direction * 0.5);
  }

  void _stepHour(int direction) {
    final SukoonScenePointV47? point = _selected;
    if (point == null) return;
    _setHour(_selectedIndex, point.hour + direction);
  }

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
    final SukoonScenePointV47? selected = _selected;
    if (selected == null) return 'منحنى مشاهد اليوم فارغ';
    SukoonScenePointV47 low = _points.first;
    SukoonScenePointV47 high = _points.first;
    for (final SukoonScenePointV47 point in _points) {
      if (point.temp < low.temp) low = point;
      if (point.temp > high.temp) high = point;
    }
    return '${selected.scene} عند الساعة ${_arDigits(selected.hour)} — '
        '${_fmtTemp(selected.temp)}° · الأدنى ${_fmtTemp(low.temp)}° · '
        'الأعلى ${_fmtTemp(high.temp)}°';
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonScenePointV47? selected = _selected;
    final String selectedLabel = selected == null
        ? 'لا نقطة محددة'
        : 'المحدد: ${selected.scene} — الساعة '
              '${_arDigits(selected.hour)} — ${_fmtTemp(selected.temp)}°';

    Widget sceneChip(int i) => _SeedButton(
      buttonKey: ValueKey<String>('scene-chip-v47-${widget.scenes[i]}'),
      label: widget.scenes[i],
      semanticLabel: 'مشهد ${widget.scenes[i]} للنقطة المحددة',
      background: selected?.scene == widget.scenes[i]
          ? p.buttonBackground
          : p.surface,
      foreground: selected?.scene == widget.scenes[i]
          ? p.buttonForeground
          : p.accent,
      borderColor: selected?.scene == widget.scenes[i]
          ? p.buttonBackground
          : p.hairline,
      dark: widget.dark,
      minWidth: 68,
      onTap: selected == null ? null : () => _renameSelected(widget.scenes[i]),
    );

    return Container(
      key: const ValueKey<String>('day-scene-curve-v47'),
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
                  'منحنى مشاهد اليوم',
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
            key: const ValueKey<String>('day-scene-curve-label-v47'),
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
                  'لا نقاط مشاهد في اليوم بعد',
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
                  label: 'منحنى مشاهد اليوم، $selectedLabel، $_summary',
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
                          'day-scene-curve-strip-v47',
                        ),
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (TapDownDetails d) {
                          _focus.requestFocus();
                          _select(_indexAt(d.localPosition.dx, w, rtl));
                        },
                        // Record the true pointer-down point (before
                        // gesture slop) so drag deltas are direct.
                        onPanDown: (DragDownDetails d) {
                          _dragStart = d.localPosition;
                          _dragMode = 0;
                          _dragIndex = _indexAt(d.localPosition.dx, w, rtl);
                          _dragStartTemp = _points[_dragIndex].temp;
                          _dragStartHour = _points[_dragIndex].hour;
                        },
                        onPanStart: (DragStartDetails d) {
                          _focus.requestFocus();
                          _select(_dragIndex);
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
                              _dragIndex,
                              _dragStartTemp - delta.dy / _tempScale,
                            );
                          } else {
                            final double hourStep = w / 23;
                            final int moved = hourStep <= 0
                                ? 0
                                : ((rtl ? -delta.dx : delta.dx) / hourStep)
                                      .round();
                            _setHour(_dragIndex, _dragStartHour + moved);
                          }
                        },
                        onPanEnd: (DragEndDetails d) => _dragStart = null,
                        onPanCancel: () => _dragStart = null,
                        child: SizedBox(
                          width: w,
                          height: _stripHeight,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: <Widget>[
                              CustomPaint(
                                key: const ValueKey<String>(
                                  'day-scene-curve-canvas-v47',
                                ),
                                size: Size(w, _stripHeight),
                                painter: _DaySceneCurvePainter(
                                  points: _points,
                                  selectedIndex: _selectedIndex,
                                  currentHour: widget.currentHour.clamp(0, 23),
                                  rtl: rtl,
                                  fill: Color.lerp(p.accent, p.surface, 0.55)!,
                                  line: p.accent,
                                  hairline: p.hairline,
                                  seed: p.seed,
                                  dot: p.surface,
                                ),
                              ),
                              // Scene + hour label over each seed marker.
                              for (int i = 0; i < _points.length; i++)
                                Positioned(
                                  left: (_xOf(_points[i].hour, w, rtl) - 36)
                                      .clamp(0, math.max(0, w - 72)),
                                  top: math.max(
                                    0,
                                    _yOf(_points[i].temp) -
                                        38 -
                                        // Stagger labels of close
                                        // neighbours so scene names
                                        // never collide (نوم ٣ / صباح ٦).
                                        (i > 0 &&
                                                i.isOdd &&
                                                _points[i].hour -
                                                        _points[i - 1].hour <=
                                                    3
                                            ? 20
                                            : 0),
                                  ),
                                  width: 72,
                                  child: IgnorePointer(
                                    child: Text(
                                      '${_points[i].scene} '
                                      '${_arDigits(_points[i].hour)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style:
                                          SukoonTypeScaleV26.caption(
                                            i == _selectedIndex
                                                ? p.accent
                                                : p.muted,
                                          ).copyWith(
                                            fontWeight: i == _selectedIndex
                                                ? FontWeight.w800
                                                : FontWeight.w600,
                                            height: 1.4,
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
          const SizedBox(height: 8),
          // Up to four scenes share one equal row; more (or long
          // names like شمس ظهر) wrap at natural width — never ellipsis.
          if (widget.scenes.length <= 4)
            Row(
              children: <Widget>[
                for (int i = 0; i < widget.scenes.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: sceneChip(i)),
                ],
              ],
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < widget.scenes.length; i++)
                  SizedBox(width: 104, child: sceneChip(i)),
              ],
            ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            label: _summary,
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>('day-scene-curve-summary-v47'),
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

/// The scene curve on a fixed ١٦–٣٠ axis (so a drag maps to the same
/// temperature everywhere): solid sage fill, sage stroke, a seed
/// marker per point (ringed when selected), and the gold seed on the
/// curve at the current hour, interpolated between neighbours. Solid
/// colours only — no gradient, no glow; the ring is a stroke, never
/// a halo.
class _DaySceneCurvePainter extends CustomPainter {
  const _DaySceneCurvePainter({
    required this.points,
    required this.selectedIndex,
    required this.currentHour,
    required this.rtl,
    required this.fill,
    required this.line,
    required this.hairline,
    required this.seed,
    required this.dot,
  });

  final List<SukoonScenePointV47> points;
  final int selectedIndex;
  final int currentHour;
  final bool rtl;
  final Color fill;
  final Color line;
  final Color hairline;
  final Color seed;
  final Color dot;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  Offset _at(int hour, double temp, Size size) {
    final double t = _clamp01(
      (temp - _SukoonDaySceneCurveV47State._minTemp) /
          (_SukoonDaySceneCurveV47State._maxTemp -
              _SukoonDaySceneCurveV47State._minTemp),
    );
    return Offset(
      _x(_clamp01(hour.clamp(0, 23) / 23), size.width),
      _SukoonDaySceneCurveV47State._plotBottom -
          t *
              (_SukoonDaySceneCurveV47State._plotBottom -
                  _SukoonDaySceneCurveV47State._plotTop),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double baseline = _SukoonDaySceneCurveV47State._plotBottom;
    // Quiet ledger hairlines at ١٦ / ٢٣ / ٣٠.
    for (final double temp in const <double>[16, 23, 30]) {
      final double y = _at(0, temp, size).dy;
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
      for (final SukoonScenePointV47 point in points)
        _at(point.hour, point.temp, size),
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
      canvas.drawPath(_seedPath(offsets.first, 13), Paint()..color = line);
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

    // One seed marker per scene point, so every editable point reads
    // as the petal-and-seed mark, not a generic dot.
    for (int i = 0; i < offsets.length; i++) {
      final bool selected = i == selectedIndex;
      canvas.drawPath(
        _seedPath(offsets[i], selected ? 15 : 11),
        Paint()..color = selected ? line : dot,
      );
      canvas.drawPath(
        _seedPath(offsets[i], selected ? 15 : 11),
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = selected ? 2 : 1.5,
      );
      if (selected) {
        canvas.drawCircle(
          offsets[i],
          13,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }

    // Current hour: hairline plus the gold seed interpolated on the
    // curve there.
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
          final SukoonScenePointV47 a = points[i - 1];
          final SukoonScenePointV47 b = points[i];
          final double t = b.hour == a.hour
              ? 0
              : (currentHour - a.hour) / (b.hour - a.hour);
          markerTemp = a.temp + (b.temp - a.temp) * t;
          break;
        }
      }
    }
    canvas.drawPath(
      _seedPath(_at(currentHour, markerTemp, size), 13),
      Paint()..color = seed,
    );
  }

  @override
  bool shouldRepaint(_DaySceneCurvePainter old) =>
      old.selectedIndex != selectedIndex ||
      old.currentHour != currentHour ||
      old.rtl != rtl ||
      old.fill != fill ||
      old.line != line ||
      old.hairline != hairline ||
      old.seed != seed ||
      old.dot != dot ||
      !_SukoonDaySceneCurveV47State._samePoints(old.points, points);
}

// ---------------------------------------------------------------------------
// 2. Range compare ×4 — dual seeds over four periods' distributions
// ---------------------------------------------------------------------------

/// One period in [SukoonRangeCompare4V47]: a [label] («الحالية») and
/// its raw [samples], bucketed into a distribution curve and counted
/// against the selected range.
class SukoonPeriodDataV47 {
  const SukoonPeriodDataV47({required this.label, required this.samples});

  final String label;
  final List<double> samples;

  SukoonPeriodDataV47 copyWith({String? label, List<double>? samples}) =>
      SukoonPeriodDataV47(
        label: label ?? this.label,
        samples: samples ?? this.samples,
      );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonPeriodDataV47 || other.label != label) return false;
    if (other.samples.length != samples.length) return false;
    for (int i = 0; i < samples.length; i++) {
      if (other.samples[i] != samples[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(label, Object.hashAll(samples));

  @override
  String toString() => 'SukoonPeriodDataV47($label, ${samples.length} samples)';
}

/// A dual-seed range slider comparing up to four [periods] over the
/// same [min]–[max] axis. The first period (the current one) is a
/// solid sage fill — pale under the whole curve, deeper under the
/// selected span — the second a solid sage outline, the third a
/// dashed outline, the fourth a dotted outline, so the four shapes
/// stay separable in one sage with no extra accent. Under the track,
/// one legend row per period carries its swatch, label and live
/// in-range count («داخل النطاق ٩ من ١٢»), recomputed from the samples
/// on every move. The two seed thumbs cannot cross: one step of
/// daylight always remains and the stationary twin is never dragged
/// along. RTL is honoured in the curves, the fill, gesture math and
/// keyboard arrows — the start seed sits at the right in RTL. Each
/// seed is its own semantics slider («البداية» / «النهاية») with
/// increase/decrease actions. [unitLabel], when given, follows the
/// range text («٢٠ – ٨٠ درجة»).
class SukoonRangeCompare4V47 extends StatefulWidget {
  const SukoonRangeCompare4V47({
    super.key,
    required this.values,
    required this.periods,
    required this.onChanged,
    required this.min,
    required this.max,
    this.unitLabel = '',
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  /// Selected span; start never crosses end.
  final RangeValues values;

  /// Up to four periods, current first; extras beyond four are not
  /// drawn.
  final List<SukoonPeriodDataV47> periods;
  final ValueChanged<RangeValues> onChanged;

  /// Axis ends every distribution is drawn across.
  final double min;
  final double max;

  /// Optional unit after the range text («درجة», «٪», …).
  final String unitLabel;
  final bool dark;

  @override
  State<SukoonRangeCompare4V47> createState() => _SukoonRangeCompare4V47State();
}

class _SukoonRangeCompare4V47State extends State<SukoonRangeCompare4V47> {
  /// 0 = start seed, 1 = end seed; the one last grabbed / focused.
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRange4StartV47');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRange4EndV47');

  late double _start;
  late double _end;

  List<SukoonPeriodDataV47> get _periods => widget.periods.length <= 4
      ? widget.periods
      : widget.periods.sublist(0, 4);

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
  void didUpdateWidget(SukoonRangeCompare4V47 old) {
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

  String get _rangeText {
    final String base = '${_fmtNumber(_start)} – ${_fmtNumber(_end)}';
    return widget.unitLabel.isEmpty ? base : '$base ${widget.unitLabel}';
  }

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  int _countInRange(List<double> samples) =>
      samples.where((double v) => v >= _start && v <= _end).length;

  String _countText(SukoonPeriodDataV47 period) =>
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
        value: _fmtNumber(value),
        increasedValue: _fmtNumber(
          seed == 0
              ? math.min(value + _step, _end - _step)
              : math.min(value + _step, widget.max),
        ),
        decreasedValue: _fmtNumber(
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
  /// ٢ dashed outline, ٣ dotted outline (the last two drawn, since a
  /// border cannot dash or dot).
  Widget _legendSwatch(SukoonV28Palette p, int index) {
    if (index == 2 || index == 3) {
      return CustomPaint(
        size: const Size(22, 14),
        painter: _PatternSwatchPainter(
          color: Color.lerp(p.accent, p.surface, index == 2 ? 0.3 : 0.45)!,
          dotted: index == 3,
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
          color: filled ? p.accent : Color.lerp(p.accent, p.surface, 0.15)!,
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
    final List<SukoonPeriodDataV47> periods = _periods;
    final String countsSummary = <String>[
      for (final SukoonPeriodDataV47 period in periods)
        '${period.label}: ${_countText(period)}',
    ].join(' · ');

    return Column(
      key: const ValueKey<String>('range-compare4-v47'),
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
              'مقارنة ${_arDigits(periods.length)} فترات من '
              '${_fmtNumber(widget.min)} إلى ${_fmtNumber(widget.max)}، '
              'المحدد $_rangeText، $countsSummary',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(18),
                border: Border.all(color: p.hairline),
              ),
              child: CustomPaint(
                key: const ValueKey<String>('range-compare4-curve-v47'),
                size: const Size(double.infinity, 104),
                painter: _Compare4Painter(
                  periods: <List<int>>[
                    for (final SukoonPeriodDataV47 period in periods)
                      _buckets(period.samples),
                  ],
                  startFraction: startF,
                  endFraction: endF,
                  rtl: rtl,
                  paleFill: Color.lerp(p.accent, p.surface, 0.78)!,
                  selectedFill: Color.lerp(p.accent, p.surface, 0.38)!,
                  line: p.accent,
                  secondLine: Color.lerp(p.accent, p.surface, 0.15)!,
                  thirdLine: Color.lerp(p.accent, p.surface, 0.3)!,
                  fourthLine: Color.lerp(p.accent, p.surface, 0.45)!,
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
                key: const ValueKey<String>('range-compare4-track-v47'),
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
            Text(
              _fmtNumber(widget.min),
              style: SukoonTypeScaleV26.caption(p.muted),
            ),
            Text(
              _fmtNumber(widget.max),
              style: SukoonTypeScaleV26.caption(p.muted),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < periods.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            label: '${periods[i].label}: ${_countText(periods[i])}',
            child: ExcludeSemantics(
              child: Row(
                children: <Widget>[
                  _legendSwatch(p, i),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      periods[i].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SukoonTypeScaleV26.body(i == 0 ? p.ink : p.muted)
                          .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                    ),
                  ),
                  Text(
                    key: ValueKey<String>('range-compare4-count-$i'),
                    _countText(periods[i]),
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

/// A dashed or dotted petal outline for a legend swatch.
class _PatternSwatchPainter extends CustomPainter {
  const _PatternSwatchPainter({required this.color, required this.dotted});

  final Color color;
  final bool dotted;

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
      ..strokeWidth = dotted ? 2.5 : 2
      ..strokeCap = StrokeCap.round;
    final double dash = dotted ? 0.1 : 5;
    final double gap = dotted ? 5 : 4;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(
            distance,
            math.min(distance + dash, metric.length),
          ),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_PatternSwatchPainter old) =>
      old.color != color || old.dotted != dotted;
}

/// Four distribution curves on one axis, one sage throughout: the
/// current period filled solid (pale everywhere, deeper inside the
/// selected span) with a sage stroke, the second a solid outline, the
/// third dashed, the fourth dotted — drawn over the fill so all four
/// shapes stay readable. No gradient, no glow, no second accent.
class _Compare4Painter extends CustomPainter {
  const _Compare4Painter({
    required this.periods,
    required this.startFraction,
    required this.endFraction,
    required this.rtl,
    required this.paleFill,
    required this.selectedFill,
    required this.line,
    required this.secondLine,
    required this.thirdLine,
    required this.fourthLine,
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
  final Color fourthLine;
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

    void strokePattern(Path path, Color color, {required bool dotted}) {
      final Paint paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = dotted ? 2.5 : 2
        ..strokeCap = StrokeCap.round;
      final double dash = dotted ? 0.1 : 6;
      final double gap = dotted ? 6 : 5;
      for (final metric in path.computeMetrics()) {
        double distance = 0;
        while (distance < metric.length) {
          canvas.drawPath(
            metric.extractPath(
              distance,
              math.min(distance + dash, metric.length),
            ),
            paint,
          );
          distance += dash + gap;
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

    // Second period: solid outline only, over the fill.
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

    // Third period: dashed outline.
    if (periods.length > 2) {
      final List<Offset> points = pointsOf(periods[2]);
      if (points.length > 1) {
        strokePattern(curveOf(points), thirdLine, dotted: false);
      }
    }

    // Fourth period: dotted outline, the quietest of the four.
    if (periods.length > 3) {
      final List<Offset> points = pointsOf(periods[3]);
      if (points.length > 1) {
        strokePattern(curveOf(points), fourthLine, dotted: true);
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
  bool shouldRepaint(_Compare4Painter old) {
    if (old.startFraction != startFraction ||
        old.endFraction != endFraction ||
        old.rtl != rtl ||
        old.paleFill != paleFill ||
        old.selectedFill != selectedFill ||
        old.line != line ||
        old.secondLine != secondLine ||
        old.thirdLine != thirdLine ||
        old.fourthLine != fourthLine ||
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
// 3. Room climate map — light, warmth, sound and temperature per room
// ---------------------------------------------------------------------------

/// One room in [SukoonRoomClimateMapV47]: [light], [warmth] and
/// [sound] are fractions (٠–١, edited in ٠٫٠٥ steps) and [temp] is
/// Celsius (١٦–٣٠, edited in ٠٫٥ steps).
class SukoonRoomClimateV47 {
  const SukoonRoomClimateV47({
    required this.id,
    required this.name,
    required this.light,
    required this.warmth,
    required this.sound,
    required this.temp,
  });

  final String id;
  final String name;

  /// Light level, 0 (dark) – 1 (full).
  final double light;

  /// Colour warmth, 0 (cool sage) – 1 (warm gold).
  final double warmth;

  /// Sound level, 0 (silent) – 1 (full).
  final double sound;

  /// Temperature, Celsius.
  final double temp;

  SukoonRoomClimateV47 copyWith({
    String? id,
    String? name,
    double? light,
    double? warmth,
    double? sound,
    double? temp,
  }) => SukoonRoomClimateV47(
    id: id ?? this.id,
    name: name ?? this.name,
    light: light ?? this.light,
    warmth: warmth ?? this.warmth,
    sound: sound ?? this.sound,
    temp: temp ?? this.temp,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomClimateV47 &&
      other.id == id &&
      other.name == name &&
      other.light == light &&
      other.warmth == warmth &&
      other.sound == sound &&
      other.temp == temp;

  @override
  int get hashCode => Object.hash(id, name, light, warmth, sound, temp);

  @override
  String toString() =>
      'SukoonRoomClimateV47($id, $name, light: $light, warmth: $warmth, '
      'sound: $sound, temp: $temp)';
}

/// A floor-plan map of [rooms] that is also the climate control:
/// petal cells in a two-column grid (reading-start room first, so RTL
/// lays the plan out right-to-left), each carrying its name, its
/// temperature and sound percent, and one lamp dot whose size and
/// tone follow the room's light and warmth — a brighter room is a
/// bigger, deeper dot, never a glow. Tapping a room (the whole cell,
/// well over 48px) selects it: the sage wall thickens, the gold seed
/// marks its corner, and [onSelect] reports the room id.
///
/// Direct control from the map itself, locked to the dominant axis:
/// a vertical drag inside the selected room adjusts its light (up is
/// brighter), a horizontal drag adjusts its warmth (toward the
/// reading end is warmer — leftward in RTL); both clamp ٠–١ and snap
/// ٠٫٠٥, firing [onRoomChanged] with the room id and the whole updated
/// room. Dragging inside another room selects it first, then adjusts
/// it. Under the map, eight visible 48px steppers in two rows
/// («نور ±» «دفء ±» / «صوت ±» «حرارة ±») step the selected room —
/// fractions by ٠٫٠٥, temperature by ٠٫٥° — for anyone who prefers
/// buttons to drags. Each room is its own semantics button with its
/// full climate in the label; keyboard focus takes Enter/Space to
/// select and arrows to adjust the focused room (up/down light,
/// left/right warmth, RTL-aware). An empty plan rests calmly with
/// the steppers disabled.
class SukoonRoomClimateMapV47 extends StatefulWidget {
  const SukoonRoomClimateMapV47({
    super.key,
    required this.rooms,
    required this.selectedId,
    required this.onSelect,
    required this.onRoomChanged,
    this.dark = false,
  });

  final List<SukoonRoomClimateV47> rooms;
  final String selectedId;

  /// Fires with the id of the room that became selected.
  final ValueChanged<String> onSelect;

  /// Fires with the room id and the whole updated room on every drag
  /// move and stepper tap.
  final void Function(String id, SukoonRoomClimateV47 room) onRoomChanged;
  final bool dark;

  @override
  State<SukoonRoomClimateMapV47> createState() =>
      _SukoonRoomClimateMapV47State();
}

class _SukoonRoomClimateMapV47State extends State<SukoonRoomClimateMapV47> {
  static const double _step = 0.05;
  static const double _tempStep = 0.5;
  static const double _minTemp = 16;
  static const double _maxTemp = 30;

  /// ١٢٠px of drag crosses the full ٠–١ range.
  static const double _dragRangePx = 120;

  late List<SukoonRoomClimateV47> _rooms = List<SukoonRoomClimateV47>.of(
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
    List<SukoonRoomClimateV47> a,
    List<SukoonRoomClimateV47> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonRoomClimateMapV47 old) {
    super.didUpdateWidget(old);
    if (!_sameRooms(widget.rooms, old.rooms)) {
      _rooms = List<SukoonRoomClimateV47>.of(widget.rooms);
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
    () => FocusNode(debugLabel: 'SukoonRoomClimateV47-$id'),
  );

  SukoonRoomClimateV47? get _selected {
    for (final SukoonRoomClimateV47 room in _rooms) {
      if (room.id == _selectedId) return room;
    }
    return _rooms.isEmpty ? null : _rooms.first;
  }

  String _pct(double v) => '${_arDigits((_clamp01(v) * 100).round())}٪';

  void _pick(SukoonRoomClimateV47 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() => _selectedId = room.id);
    HapticFeedback.selectionClick();
    widget.onSelect(room.id);
  }

  /// Apply a whole updated room: fractions clamp ٠–١ and snap ٠٫٠٥,
  /// temperature clamps ١٦–٣٠ and snaps ٠٫٥; the cell updates in the
  /// same frame and [onRoomChanged] reports id + room. Quiet when
  /// nothing snapped to a new value.
  void _apply(String id, SukoonRoomClimateV47 raw) {
    final SukoonRoomClimateV47 next = raw.copyWith(
      light: _snap(_clamp01(raw.light), _step),
      warmth: _snap(_clamp01(raw.warmth), _step),
      sound: _snap(_clamp01(raw.sound), _step),
      temp: _snap(
        raw.temp.clamp(_minTemp, _maxTemp),
        _tempStep,
      ).clamp(_minTemp, _maxTemp),
    );
    final int index = _rooms.indexWhere((room) => room.id == id);
    if (index < 0 || _rooms[index] == next) return;
    setState(() {
      _rooms = List<SukoonRoomClimateV47>.of(_rooms);
      _rooms[index] = next;
    });
    HapticFeedback.selectionClick();
    widget.onRoomChanged(id, next);
  }

  void _stepSelected({
    double light = 0,
    double warmth = 0,
    double sound = 0,
    double temp = 0,
  }) {
    final SukoonRoomClimateV47? room = _selected;
    if (room == null) return;
    _apply(
      room.id,
      room.copyWith(
        light: room.light + light,
        warmth: room.warmth + warmth,
        sound: room.sound + sound,
        temp: room.temp + temp,
      ),
    );
  }

  KeyEventResult _onRoomKey(
    SukoonRoomClimateV47 room,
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
      _apply(room.id, room.copyWith(light: room.light + _step));
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _apply(room.id, room.copyWith(light: room.light - _step));
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      // Left is toward the reading end in RTL: warmer.
      _apply(
        room.id,
        room.copyWith(warmth: room.warmth + (rtl ? _step : -_step)),
      );
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _apply(
        room.id,
        room.copyWith(warmth: room.warmth + (rtl ? -_step : _step)),
      );
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _roomCell(SukoonV28Palette p, SukoonRoomClimateV47 room, int index) {
    final bool selected = room.id == _selectedId;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double light = _clamp01(room.light);
    final double warmth = _clamp01(room.warmth);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label:
          'غرفة ${room.name}، إضاءة ${_pct(room.light)}، '
          'دفء ${_pct(room.warmth)}، صوت ${_pct(room.sound)}، '
          'حرارة ${_fmtTemp(room.temp)}°',
      hint: 'اسحب عموديًا للنور وأفقيًا للدفء',
      onTap: () => _pick(room),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(room, node, event),
          child: GestureDetector(
            key: ValueKey<String>('room-climate-${room.id}'),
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
              // Read the live room so sound/temp edits are preserved.
              final SukoonRoomClimateV47 live = _rooms.firstWhere(
                (r) => r.id == room.id,
                orElse: () => room,
              );
              if (_dragMode == 1) {
                _apply(
                  room.id,
                  live.copyWith(
                    light: _dragStartLight - delta.dy / _dragRangePx,
                    warmth: _dragStartWarmth,
                  ),
                );
              } else {
                _apply(
                  room.id,
                  live.copyWith(
                    light: _dragStartLight,
                    warmth:
                        _dragStartWarmth +
                        (rtl ? -delta.dx : delta.dx) / _dragRangePx,
                  ),
                );
              }
            },
            onPanEnd: (DragEndDetails d) => _dragStart = null,
            onPanCancel: () => _dragStart = null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 124),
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
                      painter: _RoomClimateCellPainter(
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
                                maxLines: 1,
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
                          '${_fmtTemp(room.temp)}° · صوت ${_pct(room.sound)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(
                            p.muted,
                          ).copyWith(fontWeight: FontWeight.w700, height: 1.4),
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
        minWidth: 48,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonRoomClimateV47? selected = _selected;
    const int columns = 2;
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

    final String summary = selected == null
        ? 'لا غرفة محددة'
        : '${selected.name} — نور ${_pct(selected.light)} · '
              'دفء ${_pct(selected.warmth)} · صوت ${_pct(selected.sound)} · '
              'حرارة ${_fmtTemp(selected.temp)}°';

    return Column(
      key: const ValueKey<String>('room-climate-map-v47'),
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
          label: selected == null ? 'لا غرفة محددة' : 'الغرفة المحددة $summary',
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('room-climate-summary-v47'),
              summary,
              maxLines: 2,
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
              keyName: 'room-light-plus-v47',
              label: 'نور +',
              semanticLabel: 'زيادة نور الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(light: _step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-light-minus-v47',
              label: 'نور −',
              semanticLabel: 'إنقاص نور الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(light: -_step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-warmth-plus-v47',
              label: 'دفء +',
              semanticLabel: 'زيادة دفء الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(warmth: _step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-warmth-minus-v47',
              label: 'دفء −',
              semanticLabel: 'إنقاص دفء الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(warmth: -_step),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            _stepper(
              p,
              keyName: 'room-sound-plus-v47',
              label: 'صوت +',
              semanticLabel: 'زيادة صوت الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(sound: _step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-sound-minus-v47',
              label: 'صوت −',
              semanticLabel: 'إنقاص صوت الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(sound: -_step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-temp-plus-v47',
              label: 'حرارة +',
              semanticLabel: 'زيادة حرارة الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(temp: _tempStep),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-temp-minus-v47',
              label: 'حرارة −',
              semanticLabel: 'إنقاص حرارة الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(temp: -_tempStep),
            ),
          ],
        ),
      ],
    );
  }
}

/// One room cell in solid tones: a rug outline, a furniture block and
/// one lamp dot sized and toned by light/warmth. Intensity is size
/// and depth of colour — never blur or glow. [variant] mirrors the
/// furniture so neighbouring rooms do not read as clones.
class _RoomClimateCellPainter extends CustomPainter {
  const _RoomClimateCellPainter({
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
    final Rect rugRect = rectF(0.1, 0.1, 0.9, 0.58);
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
    final Rect block = rectF(0.16, 0.18, 0.58, 0.44);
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
      Offset(dx(0.37), size.height * 0.22),
      Offset(dx(0.37), size.height * 0.4),
      Paint()
        ..color = furnitureEdge
        ..strokeWidth = 1.5,
    );

    // Lamp dot: size and tone carry the room, solid colour only.
    final Color lamp = Color.lerp(lampCool, lampWarm, warmth)!;
    final double lampR = 4 + 8 * light;
    final Offset center = Offset(dx(0.78), size.height * 0.31);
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
  bool shouldRepaint(_RoomClimateCellPainter old) =>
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
// 4. Undo island history — mini history + sequential swipe
// ---------------------------------------------------------------------------

/// One entry in [SukoonUndoIslandHistoryV47]: [title] is what happened
/// («حذف ٣ ملفات»), [undone] whether it has already been taken back.
/// Entries are chronological — the last entry in the list is the most
/// recent action.
class SukoonUndoEntryV47 {
  const SukoonUndoEntryV47({
    required this.id,
    required this.title,
    this.undone = false,
  });

  final String id;
  final String title;
  final bool undone;

  SukoonUndoEntryV47 copyWith({String? id, String? title, bool? undone}) =>
      SukoonUndoEntryV47(
        id: id ?? this.id,
        title: title ?? this.title,
        undone: undone ?? this.undone,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonUndoEntryV47 &&
      other.id == id &&
      other.title == title &&
      other.undone == undone;

  @override
  int get hashCode => Object.hash(id, title, undone);

  @override
  String toString() => 'SukoonUndoEntryV47($id, $title, undone: $undone)';
}

/// The undo history condensed into the black island, now with memory:
/// ٩٢٪ of the width, petal corner, gold seed, the last still-active
/// action («آخر إجراء: …») with the remaining undoable count, a mini
/// history of the last three entries as small rows (undone entries
/// struck through and muted, active ones normal, most recent first),
/// and two 48px buttons — «تراجع» takes back the last active entry,
/// «إعادة» re-applies the most recent undone one, each enabled only
/// while its target exists.
///
/// Sequential swipe: a horizontal drag on the island of at least
/// 48px toward the reading end (leftward in RTL) undoes the last
/// active entry; toward the reading start it redoes the most recent
/// undone one — one trigger per drag, so walking the history back is
/// swipe, swipe, swipe («اسحب للتراجع المتسلسل»). The island holds
/// no state of its own: it reflects [entries] exactly, so the
/// parent's list is the single source of truth and undo/redo sync is
/// the parent echoing the flipped [SukoonUndoEntryV47.undone] back.
/// An empty history — or one where everything is already undone —
/// rests calmly in Arabic with the matching button disabled. The
/// island surface is the functional-glass exception rendered solid
/// near-black, like the v46 island.
class SukoonUndoIslandHistoryV47 extends StatelessWidget {
  const SukoonUndoIslandHistoryV47({
    super.key,
    required this.entries,
    required this.onUndo,
    required this.onRedo,
    this.dark = false,
  });

  /// Chronological history; the last entry is the most recent.
  final List<SukoonUndoEntryV47> entries;

  /// Fires with the id of the last active entry being undone.
  final ValueChanged<String> onUndo;

  /// Fires with the id of the most recent undone entry being redone.
  final ValueChanged<String> onRedo;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;

    SukoonUndoEntryV47? lastActive;
    SukoonUndoEntryV47? lastUndone;
    int remaining = 0;
    for (final SukoonUndoEntryV47 entry in entries) {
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
      subline = 'المتبقي للتراجع: ${_arDigits(remaining)}';
    }

    // Mini history: the last three entries, most recent first.
    final List<SukoonUndoEntryV47> mini = entries.length <= 3
        ? entries.reversed.toList()
        : entries.sublist(entries.length - 3).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;

    // Swipe bookkeeping lives in this build's closure, not in state:
    // the island stays stateless and reflects [entries] exactly. One
    // trigger per drag; a fresh drag re-arms it.
    double dragDx = 0;
    bool swipeTriggered = false;

    void onSwipeUpdate(DragUpdateDetails details) {
      if (swipeTriggered) return;
      dragDx += details.delta.dx;
      if (dragDx.abs() < 48) return;
      swipeTriggered = true;
      // Toward the reading end undoes: leftward in RTL, rightward in
      // LTR. Toward the reading start redoes.
      final bool towardEnd = rtl ? dragDx < 0 : dragDx > 0;
      if (towardEnd) {
        if (lastActive != null) {
          HapticFeedback.selectionClick();
          onUndo(lastActive.id);
        }
      } else if (lastUndone != null) {
        HapticFeedback.selectionClick();
        onRedo(lastUndone.id);
      }
    }

    return Align(
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: 0.92,
        child: Semantics(
          container: true,
          liveRegion: true,
          label: 'جزيرة التراجع، $headline، $subline، اسحب للتراجع المتسلسل',
          child: GestureDetector(
            key: const ValueKey<String>('undo-island-history-v47'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (DragStartDetails details) {
              dragDx = 0;
              swipeTriggered = false;
            },
            onHorizontalDragUpdate: onSwipeUpdate,
            onHorizontalDragEnd: (DragEndDetails details) {
              dragDx = 0;
              swipeTriggered = false;
            },
            onHorizontalDragCancel: () {
              dragDx = 0;
              swipeTriggered = false;
            },
            child: Container(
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
                                'undo-island-headline-v47',
                              ),
                              headline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: SukoonTypeScaleV26.body(p.onIsland)
                                  .copyWith(
                                    fontWeight: FontWeight.w800,
                                    height: 1.5,
                                  ),
                            ),
                            Text(
                              key: const ValueKey<String>(
                                'undo-island-subline-v47',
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
                  if (mini.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 10),
                    Container(height: 1, color: quietBorder),
                    const SizedBox(height: 8),
                    for (final SukoonUndoEntryV47 entry in mini)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: 4),
                        child: Row(
                          children: <Widget>[
                            SukoonSeedMarkV26(
                              size: 6,
                              color: entry.undone ? mutedOnIsland : p.seed,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                key: ValueKey<String>(
                                  'undo-history-row-v47-${entry.id}',
                                ),
                                entry.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    SukoonTypeScaleV26.caption(
                                      entry.undone ? mutedOnIsland : p.onIsland,
                                    ).copyWith(
                                      fontWeight: FontWeight.w600,
                                      height: 1.5,
                                      decoration: entry.undone
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                      decorationColor: mutedOnIsland,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              entry.undone ? 'متراجع' : 'نشط',
                              maxLines: 1,
                              style: SukoonTypeScaleV26.caption(mutedOnIsland)
                                  .copyWith(height: 1.5),
                            ),
                          ],
                        ),
                      ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'اسحب للتراجع المتسلسل',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.caption(mutedOnIsland)
                        .copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _SeedButton(
                          buttonKey: const ValueKey<String>(
                            'undo-island-undo-v47',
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
                            'undo-island-redo-v47',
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
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-8 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v47 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the undo island is the
/// functional-glass surface), one sage accent (the gold seed is a
/// micro shape; the four range periods separate by fill, solid,
/// dashed and dotted outlines, not by extra accents), every state
/// present, smallest target 48, body line-height 1.8. [passes] is the
/// ship gate for a composition built from these controls: exactly one
/// accent, no glow, no gradient text, no emoji icons, no target
/// under 48 — and the audit itself must clear the ≤ 5 gate.
abstract final class SukoonControlAuditV47 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'منحنى مشاهد اليوم بنقاط تتحرك في الوقت والحرارة',
    'نطاق مقارنة أربع فترات بعدّ داخل النطاق',
    'خريطة غرف للنور والدفء والصوت والحرارة',
    'جزيرة تراجع بسجل مصغر وسحب متسلسل',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'صباح عند الساعة ٧ — ٢٤٫٥° والأدنى ١٨٫٠°',
      'داخل النطاق ٩ من ١٢ للحالية و٥ من ١٢ للسابقة',
      'المعيشة — نور ٨٠٪ وصوت ٤٠٪ وحرارة ٢٤٫٠°',
      'آخر إجراء: حذف ٣ ملفات والمتبقي للتراجع ٢',
    ],
    spacings: <double>[6, 8, 10, 12, 14, 20],
    cardHeights: <double>[48, 56, 104, 124, 184, 248],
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

  /// Live audit verdict for the gen-8 controls composition.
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
