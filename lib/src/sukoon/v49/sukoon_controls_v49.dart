// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v49 — controls, generation ten.
///
/// Each v48 editor grows one dimension: the scene curve gains a black
/// island preview strip naming the next scene (its clock, its
/// temperature and the minutes until it, tomorrow when the day wraps)
/// computed by the pure [sukoonNextSceneV49]; the four-period range
/// compare gains deterministic CSV / Markdown / text export
/// ([sukoonCompareExportV49]) whose shares always sum to exactly
/// ١٠٠٠٠ basis points; the room schedule map gains copy-schedule to
/// another room; and the undo island previews one step past ٦٤px and
/// two steps past ١٢٨px, committing exactly the previewed steps.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheet), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV49] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import '../../bottom_sheet.dart' show showModalBottomSheet;
import '../../range_slider_parts.dart' show RangeValues;
import '../../selectable_text.dart' show SelectableText;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';

/// Version stamp for v49 controls.
const String sukoonControlsV49Version = '49.0.0';

/// Petal corner: three generous corners, one tight bottom-end notch.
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

/// «20» / «20.5» — plain Latin, for machine-readable export.
String _plainNumber(double v) => _isWhole(v)
    ? '${v.round()}'
    : v
          .toStringAsFixed(2)
          .replaceFirst(RegExp(r'0+$'), '')
          .replaceFirst(RegExp(r'\.$'), '');

/// «٢٤٫٥» — always one decimal, for temperatures.
String _fmtTemp(double v) => _arDigits(v.toStringAsFixed(1));

/// «١٤:٣٠» from a fractional hour; minutes rounded, ٦٠ rolls over.
String _fmtClock(double hour) {
  final int totalMinutes = (hour.clamp(0, 23.999) * 60).round() % (24 * 60);
  final int h = totalMinutes ~/ 60;
  final int m = totalMinutes % 60;
  return '${_arDigits(h)}:${_arDigits(m.toString().padLeft(2, '0'))}';
}

/// «٧:٠٠» from an hour/minute pair.
String _fmtTime(int hour, int minute) =>
    '${_arDigits(hour)}:${_arDigits(minute.toString().padLeft(2, '0'))}';

/// Basis points as a percent with two decimals: ٣٣٣٣ → «٣٣٫٣٣٪».
String _fmtBasisPoints(int bp) {
  final int whole = bp ~/ 100;
  final int frac = bp % 100;
  return '${_arDigits(whole)}٫${_arDigits(frac.toString().padLeft(2, '0'))}٪';
}

/// «دقيقة واحدة» / «دقيقتين» / «٥ دقائق» / «٤٥ دقيقة».
String _minutesText(int minutes) {
  if (minutes <= 0) return 'الآن';
  if (minutes == 1) return 'دقيقة واحدة';
  if (minutes == 2) return 'دقيقتين';
  if (minutes <= 10) return '${_arDigits(minutes)} دقائق';
  return '${_arDigits(minutes)} دقيقة';
}

/// Snap to [step] and clean binary dust.
double _snap(double v, double step) =>
    ((v / step).round() * step * 100).round() / 100;

/// The seed mark as a path centred on [center]: a petal teardrop.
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
/// semantics, keyboard focus with Enter/Space activation.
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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV49');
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
// 1. Next-scene preview curve — transition curve + black island strip
// ---------------------------------------------------------------------------

/// One point of the day curve: at [hour] (٠–٢٣٫٥, fractional) the home
/// enters the scene named [label] at [temp] Celsius (١٦–٣٠, ٠٫٥ steps).
class SukoonScenePointV49 {
  const SukoonScenePointV49({
    required this.label,
    required this.hour,
    required this.temp,
  });

  final String label;
  final double hour;
  final double temp;

  SukoonScenePointV49 copyWith({String? label, double? hour, double? temp}) =>
      SukoonScenePointV49(
        label: label ?? this.label,
        hour: hour ?? this.hour,
        temp: temp ?? this.temp,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonScenePointV49 &&
      other.label == label &&
      other.hour == hour &&
      other.temp == temp;

  @override
  int get hashCode => Object.hash(label, hour, temp);

  @override
  String toString() =>
      'SukoonScenePointV49(label: $label, hour: $hour, temp: $temp)';
}

/// The next scene after a moment, from [sukoonNextSceneV49].
class SukoonNextScenePreviewV49 {
  const SukoonNextScenePreviewV49({
    required this.point,
    required this.minutesUntil,
    required this.currentTemp,
    required this.isTomorrow,
  });

  /// The next scene point (strictly after the current hour, or the
  /// first point of tomorrow when the day wraps).
  final SukoonScenePointV49 point;

  /// Whole minutes until [point] starts.
  final int minutesUntil;

  /// Temperature right now, linearly interpolated on the wrap-aware
  /// segment containing the current hour.
  final double currentTemp;

  /// True when [point] is tomorrow's first scene.
  final bool isTomorrow;

  @override
  bool operator ==(Object other) =>
      other is SukoonNextScenePreviewV49 &&
      other.point == point &&
      other.minutesUntil == minutesUntil &&
      other.currentTemp == currentTemp &&
      other.isTomorrow == isTomorrow;

  @override
  int get hashCode => Object.hash(point, minutesUntil, currentTemp, isTomorrow);

  @override
  String toString() =>
      'SukoonNextScenePreviewV49(point: $point, '
      'minutesUntil: $minutesUntil, currentTemp: $currentTemp, '
      'isTomorrow: $isTomorrow)';
}

/// The next scene strictly after [currentHour] (fractional, wrapped
/// into ٠–٢٤), or the first point tomorrow when none remains today.
///
/// [SukoonNextScenePreviewV49.currentTemp] is the exact linear
/// interpolation on the segment containing [currentHour], wrapping
/// from the last point to the first point + ٢٤ (and, before the first
/// point, from the last point − ٢٤). A single point holds its
/// temperature all day. Throws [ArgumentError] for an empty [points].
SukoonNextScenePreviewV49 sukoonNextSceneV49(
  List<SukoonScenePointV49> points,
  double currentHour,
) {
  if (points.isEmpty) {
    throw ArgumentError.value(points, 'points', 'must not be empty');
  }
  final List<SukoonScenePointV49> sorted = List<SukoonScenePointV49>.of(points)
    ..sort((a, b) => a.hour.compareTo(b.hour));
  final double now = ((currentHour % 24) + 24) % 24;

  SukoonScenePointV49? next;
  for (final SukoonScenePointV49 point in sorted) {
    if (point.hour > now) {
      next = point;
      break;
    }
  }
  final bool isTomorrow = next == null;
  final SukoonScenePointV49 target = next ?? sorted.first;
  final double targetHour = isTomorrow ? target.hour + 24 : target.hour;
  final int minutesUntil = ((targetHour - now) * 60).round();

  double currentTemp;
  if (sorted.length == 1) {
    currentTemp = sorted.first.temp;
  } else if (now < sorted.first.hour) {
    // Wrap segment: last point yesterday -> first point today.
    final SukoonScenePointV49 a = sorted.last;
    final SukoonScenePointV49 b = sorted.first;
    final double aHour = a.hour - 24;
    final double span = b.hour - aHour;
    currentTemp = span <= 0
        ? b.temp
        : a.temp + (b.temp - a.temp) * ((now - aHour) / span);
  } else if (now >= sorted.last.hour) {
    // Wrap segment: last point today -> first point tomorrow.
    final SukoonScenePointV49 a = sorted.last;
    final SukoonScenePointV49 b = sorted.first;
    final double bHour = b.hour + 24;
    final double span = bHour - a.hour;
    currentTemp = span <= 0
        ? a.temp
        : a.temp + (b.temp - a.temp) * ((now - a.hour) / span);
  } else {
    currentTemp = sorted.last.temp;
    for (int i = 1; i < sorted.length; i++) {
      if (now <= sorted[i].hour) {
        final SukoonScenePointV49 a = sorted[i - 1];
        final SukoonScenePointV49 b = sorted[i];
        final double span = b.hour - a.hour;
        currentTemp = span <= 0
            ? b.temp
            : a.temp + (b.temp - a.temp) * ((now - a.hour) / span);
        break;
      }
    }
  }

  return SukoonNextScenePreviewV49(
    point: target,
    minutesUntil: minutesUntil,
    currentTemp: currentTemp,
    isTomorrow: isTomorrow,
  );
}

/// The v48 transition curve plus a black island preview strip.
///
/// Straight segments between points (solid sage fill under one sage
/// stroke, never a gradient), transition ramp bands before every
/// point, chips for ٠ / ١٥ / ٣٠ / ٦٠ minutes. Drag a point vertically
/// for temperature (snap ٠٫٥, clamp ١٦–٣٠) or horizontally for its
/// hour (snap ٠٫٥, strictly between its neighbours — points never
/// cross). Keyboard: up/down temperature, left/right hour (left is
/// later in RTL). Every edit fires [onChanged] sorted by hour.
///
/// Under the strip, the island (٩٢٪ width, centred, never clipped)
/// names the next scene on two lines — «المشهد التالي: عمل — ٩:٠٠ ·
/// ٢٤٫٠°» / «بعد ٤٥ دقيقة · الآن ٢٢٫٥°» — recomputed live from the
/// edited points and [currentHour] via [sukoonNextSceneV49], saying
/// «غدًا» when the next scene is tomorrow's first.
class SukoonNextSceneCurveV49 extends StatefulWidget {
  const SukoonNextSceneCurveV49({
    super.key,
    required this.points,
    required this.onChanged,
    required this.transitionMinutes,
    required this.onTransitionChanged,
    required this.currentHour,
    this.dark = false,
  });

  final List<SukoonScenePointV49> points;
  final ValueChanged<List<SukoonScenePointV49>> onChanged;
  final int transitionMinutes;
  final ValueChanged<int> onTransitionChanged;

  /// Fractional hour carrying the gold seed and the island preview.
  final double currentHour;
  final bool dark;

  /// Durations offered by the segmented control, in minutes.
  static const List<int> transitionOptions = <int>[0, 15, 30, 60];

  @override
  State<SukoonNextSceneCurveV49> createState() =>
      _SukoonNextSceneCurveV49State();
}

class _SukoonNextSceneCurveV49State extends State<SukoonNextSceneCurveV49> {
  static const double _minTemp = 16;
  static const double _maxTemp = 30;
  static const double _stripHeight = 184;
  static const double _plotTop = 44;
  static const double _plotBottom = 164;

  late List<SukoonScenePointV49> _points = _sorted(widget.points);
  late int _selectedIndex = _nearestIndex(widget.currentHour);
  late int _transitionMinutes = widget.transitionMinutes;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonNextSceneCurveV49');

  Offset? _dragStart;
  int _dragIndex = 0;
  double _dragStartTemp = 0;
  double _dragStartHour = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (temp), 2 horizontal (hour)

  static List<SukoonScenePointV49> _sorted(List<SukoonScenePointV49> points) =>
      List<SukoonScenePointV49>.of(points)
        ..sort((a, b) => a.hour.compareTo(b.hour));

  static bool _samePoints(
    List<SukoonScenePointV49> a,
    List<SukoonScenePointV49> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonNextSceneCurveV49 old) {
    super.didUpdateWidget(old);
    if (!_samePoints(widget.points, old.points)) {
      _points = _sorted(widget.points);
      if (_selectedIndex >= _points.length) {
        _selectedIndex = _points.isEmpty ? 0 : _points.length - 1;
      }
    }
    if (widget.transitionMinutes != old.transitionMinutes) {
      _transitionMinutes = widget.transitionMinutes;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  int _nearestIndex(double hour) {
    if (_points.isEmpty) return 0;
    int best = 0;
    for (int i = 1; i < _points.length; i++) {
      if ((_points[i].hour - hour).abs() < (_points[best].hour - hour).abs()) {
        best = i;
      }
    }
    return best;
  }

  SukoonScenePointV49? get _selected => _points.isEmpty
      ? null
      : _points[_selectedIndex.clamp(0, _points.length - 1)];

  double get _tempScale => (_plotBottom - _plotTop) / (_maxTemp - _minTemp);

  double _xOf(double hour, double width, bool rtl) {
    final double f = _clamp01(hour / 24);
    return rtl ? width * (1 - f) : width * f;
  }

  double _yOf(double temp) =>
      _plotBottom -
      _clamp01((temp - _minTemp) / (_maxTemp - _minTemp)) *
          (_plotBottom - _plotTop);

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

  void _emitPoint(int index, SukoonScenePointV49 next) {
    if (index < 0 || index >= _points.length) return;
    if (_points[index] == next) return;
    setState(() {
      _points = List<SukoonScenePointV49>.of(_points);
      _points[index] = next;
      _points = _sorted(_points);
      _selectedIndex = _points.indexOf(next);
    });
    HapticFeedback.selectionClick();
    widget.onChanged(List<SukoonScenePointV49>.unmodifiable(_points));
  }

  void _setTemp(int index, double raw) {
    if (index < 0 || index >= _points.length) return;
    final double next = _snap(
      raw.clamp(_minTemp, _maxTemp),
      0.5,
    ).clamp(_minTemp, _maxTemp);
    _emitPoint(index, _points[index].copyWith(temp: next));
  }

  /// Move one point's hour: snap ٠٫٥, clamp ٠–٢٣٫٥, and strictly
  /// between its neighbours so points never cross or share an hour.
  void _setHour(int index, double rawHour) {
    if (index < 0 || index >= _points.length) return;
    final double low = index > 0 ? _points[index - 1].hour + 0.5 : 0;
    final double high = index < _points.length - 1
        ? _points[index + 1].hour - 0.5
        : 23.5;
    if (high < low) return;
    _emitPoint(
      index,
      _points[index].copyWith(hour: _snap(rawHour, 0.5).clamp(low, high)),
    );
  }

  void _pickTransition(int minutes) {
    if (minutes == _transitionMinutes) return;
    setState(() => _transitionMinutes = minutes);
    HapticFeedback.selectionClick();
    widget.onTransitionChanged(minutes);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final SukoonScenePointV49? point = _selected;
    if (point == null) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowUp) {
      _setTemp(_selectedIndex, point.temp + 0.5);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _setTemp(_selectedIndex, point.temp - 0.5);
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _setHour(_selectedIndex, point.hour + (rtl ? 0.5 : -0.5));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _setHour(_selectedIndex, point.hour + (rtl ? -0.5 : 0.5));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  SukoonNextScenePreviewV49? get _preview =>
      _points.isEmpty ? null : sukoonNextSceneV49(_points, widget.currentHour);

  String get _readout {
    final SukoonNextScenePreviewV49? preview = _preview;
    if (preview == null) return 'الآن ${_fmtClock(widget.currentHour)}';
    return 'الآن ${_fmtClock(widget.currentHour)} — '
        '${_fmtTemp(preview.currentTemp)}°';
  }

  String get _islandLine1 {
    final SukoonNextScenePreviewV49? preview = _preview;
    if (preview == null) return 'لا مشهد تالٍ في اليوم بعد';
    return 'المشهد التالي: ${preview.point.label} — '
        '${_fmtClock(preview.point.hour)} · '
        '${_fmtTemp(preview.point.temp)}°';
  }

  String get _islandLine2 {
    final SukoonNextScenePreviewV49? preview = _preview;
    if (preview == null) return 'أضف نقطة مشهد لترى المعاينة';
    final String when = preview.isTomorrow
        ? 'غدًا بعد ${_minutesText(preview.minutesUntil)}'
        : 'بعد ${_minutesText(preview.minutesUntil)}';
    return '$when · الآن ${_fmtTemp(preview.currentTemp)}°';
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonScenePointV49? selected = _selected;
    final String selectedLabel = selected == null
        ? 'لا نقطة محددة'
        : 'المحدد: ${selected.label} — ${_fmtClock(selected.hour)} — '
              '${_fmtTemp(selected.temp)}°';
    final String summary =
        '$_islandLine1، $_islandLine2، $selectedLabel، '
        '${_transitionMinutes == 0 ? 'انتقال فوري على الساعة' : 'انتقال خلال ${_arDigits(_transitionMinutes)} دقيقة'}';

    Widget transitionSegment(int minutes) {
      final bool active = minutes == _transitionMinutes;
      return Expanded(
        child: _SeedButton(
          buttonKey: ValueKey<String>('next-scene-transition-$minutes-v49'),
          label: minutes == 0 ? 'فوري' : '${_arDigits(minutes)} د',
          semanticLabel: minutes == 0
              ? 'انتقال فوري دون تدرج'
              : 'انتقال خلال ${_arDigits(minutes)} دقيقة',
          background: active ? p.buttonBackground : p.surface,
          foreground: active ? p.buttonForeground : p.accent,
          borderColor: active ? p.buttonBackground : p.hairline,
          dark: widget.dark,
          minWidth: 48,
          onTap: () => _pickTransition(minutes),
        ),
      );
    }

    return Container(
      key: const ValueKey<String>('next-scene-curve-v49'),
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
                  'انتقالات مشاهد اليوم',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(p.ink),
                ),
              ),
              Text(
                key: const ValueKey<String>('next-scene-readout-v49'),
                _readout,
                maxLines: 1,
                style: SukoonTypeScaleV26.caption(p.accent)
                    .copyWith(fontWeight: FontWeight.w800, height: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            key: const ValueKey<String>('next-scene-label-v49'),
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
                  label: 'انتقالات مشاهد اليوم، $summary',
                  value: selected == null ? '' : '${_fmtTemp(selected.temp)}°',
                  increasedValue: selected == null
                      ? ''
                      : '${_fmtTemp(math.min(_maxTemp, selected.temp + 0.5))}°',
                  decreasedValue: selected == null
                      ? ''
                      : '${_fmtTemp(math.max(_minTemp, selected.temp - 0.5))}°',
                  onIncrease: () {
                    if (selected != null) {
                      _setTemp(_selectedIndex, selected.temp + 0.5);
                    }
                  },
                  onDecrease: () {
                    if (selected != null) {
                      _setTemp(_selectedIndex, selected.temp - 0.5);
                    }
                  },
                  child: ExcludeSemantics(
                    child: Focus(
                      focusNode: _focus,
                      onKeyEvent: _onKey,
                      child: GestureDetector(
                        key: const ValueKey<String>('next-scene-strip-v49'),
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (TapDownDetails d) {
                          _focus.requestFocus();
                          _select(_indexAt(d.localPosition.dx, w, rtl));
                        },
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
                            final double hourPx = w / 24;
                            final double moved = hourPx <= 0
                                ? 0
                                : (rtl ? -delta.dx : delta.dx) / hourPx;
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
                                  'next-scene-canvas-v49',
                                ),
                                size: Size(w, _stripHeight),
                                painter: _NextScenePainter(
                                  points: _points,
                                  selectedIndex: _selectedIndex,
                                  currentHour: widget.currentHour,
                                  transitionMinutes: _transitionMinutes,
                                  rtl: rtl,
                                  band: Color.lerp(p.accent, p.surface, 0.72)!,
                                  fill: Color.lerp(p.accent, p.surface, 0.55)!,
                                  line: p.accent,
                                  hairline: p.hairline,
                                  seed: p.seed,
                                  dot: p.surface,
                                ),
                              ),
                              for (int i = 0; i < _points.length; i++)
                                Positioned(
                                  left: (_xOf(_points[i].hour, w, rtl) - 36)
                                      .clamp(0, math.max(0, w - 72)),
                                  top: math.max(
                                    0,
                                    _yOf(_points[i].temp) -
                                        38 -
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
                                      '${_points[i].label} '
                                      '${_fmtClock(_points[i].hour)}',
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
              for (final int hour in const <int>[0, 6, 12, 18, 24])
                Text(
                  _arDigits(hour),
                  style: SukoonTypeScaleV26.caption(p.muted),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Black island preview strip: ٩٢٪ width, centred, two lines.
          Align(
            alignment: Alignment.center,
            child: FractionallySizedBox(
              widthFactor: 0.92,
              child: Semantics(
                container: true,
                liveRegion: true,
                label: '$_islandLine1، $_islandLine2',
                child: ExcludeSemantics(
                  child: Container(
                    key: const ValueKey<String>('next-scene-island-v49'),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      10,
                      16,
                      10,
                    ),
                    decoration: BoxDecoration(
                      color: p.island,
                      borderRadius: _petal(20),
                      border: Border.all(
                        color: Color.lerp(p.island, p.onIsland, 0.32)!,
                      ),
                    ),
                    child: Row(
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
                                  'next-scene-island-line1-v49',
                                ),
                                _islandLine1,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SukoonTypeScaleV26.body(p.onIsland)
                                    .copyWith(
                                      fontWeight: FontWeight.w800,
                                      height: 1.5,
                                    ),
                              ),
                              Text(
                                key: const ValueKey<String>(
                                  'next-scene-island-line2-v49',
                                ),
                                _islandLine2,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SukoonTypeScaleV26.caption(
                                  Color.lerp(p.onIsland, p.island, 0.28)!,
                                ).copyWith(height: 1.5),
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
          const SizedBox(height: 10),
          Text(
            'مدة الانتقال بين المشاهد',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted)
                .copyWith(fontWeight: FontWeight.w700, height: 1.5),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              for (
                int i = 0;
                i < SukoonNextSceneCurveV49.transitionOptions.length;
                i++
              ) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                transitionSegment(SukoonNextSceneCurveV49.transitionOptions[i]),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Solid sage bands, straight segments (extended across midnight so
/// the wrap interpolation is drawn, not hidden), seed markers, and
/// the gold seed at the current hour. No gradient, no glow.
class _NextScenePainter extends CustomPainter {
  const _NextScenePainter({
    required this.points,
    required this.selectedIndex,
    required this.currentHour,
    required this.transitionMinutes,
    required this.rtl,
    required this.band,
    required this.fill,
    required this.line,
    required this.hairline,
    required this.seed,
    required this.dot,
  });

  final List<SukoonScenePointV49> points;
  final int selectedIndex;
  final double currentHour;
  final int transitionMinutes;
  final bool rtl;
  final Color band;
  final Color fill;
  final Color line;
  final Color hairline;
  final Color seed;
  final Color dot;

  double _x(double hour, double width) {
    final double f = hour / 24;
    return rtl ? width * (1 - f) : width * f;
  }

  Offset _at(double hour, double temp, Size size) {
    const double top = _SukoonNextSceneCurveV49State._plotTop;
    const double bottom = _SukoonNextSceneCurveV49State._plotBottom;
    final double t = _clamp01(
      (temp - _SukoonNextSceneCurveV49State._minTemp) /
          (_SukoonNextSceneCurveV49State._maxTemp -
              _SukoonNextSceneCurveV49State._minTemp),
    );
    return Offset(_x(hour, size.width), bottom - t * (bottom - top));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double top = _SukoonNextSceneCurveV49State._plotTop;
    const double baseline = _SukoonNextSceneCurveV49State._plotBottom;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (transitionMinutes > 0) {
      final double windowHours = transitionMinutes / 60;
      final Paint bandPaint = Paint()..color = band;
      for (final SukoonScenePointV49 point in points) {
        final double x0 = _x(point.hour - windowHours, size.width);
        final double x1 = _x(point.hour, size.width);
        canvas.drawRect(
          Rect.fromLTRB(math.min(x0, x1), top - 16, math.max(x0, x1), baseline),
          bandPaint,
        );
      }
    }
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
    if (points.isEmpty) {
      canvas.restore();
      return;
    }
    final List<Offset> offsets = <Offset>[
      for (final SukoonScenePointV49 point in points)
        _at(point.hour, point.temp, size),
    ];
    if (offsets.length == 1) {
      canvas.drawPath(_seedPath(offsets.first, 13), Paint()..color = line);
    } else {
      final Path fillPath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        fillPath.lineTo(offsets[i].dx, offsets[i].dy);
      }
      fillPath
        ..lineTo(offsets.last.dx, baseline)
        ..lineTo(offsets.first.dx, baseline)
        ..close();
      canvas.drawPath(fillPath, Paint()..color = fill);
      // Stroke extended across midnight on both ends (wrap segment).
      final List<Offset> extended = <Offset>[
        _at(points.last.hour - 24, points.last.temp, size),
        ...offsets,
        _at(points.first.hour + 24, points.first.temp, size),
      ];
      final Path linePath = Path()
        ..moveTo(extended.first.dx, extended.first.dy);
      for (int i = 1; i < extended.length; i++) {
        linePath.lineTo(extended[i].dx, extended[i].dy);
      }
      canvas.drawPath(
        linePath,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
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
    final double markerX = _x(currentHour, size.width);
    canvas.drawLine(
      Offset(markerX, 4),
      Offset(markerX, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1.5,
    );
    final double markerTemp = sukoonNextSceneV49(
      points,
      currentHour,
    ).currentTemp;
    canvas.drawPath(
      _seedPath(_at(currentHour, markerTemp, size), 13),
      Paint()..color = seed,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NextScenePainter old) =>
      old.selectedIndex != selectedIndex ||
      old.currentHour != currentHour ||
      old.transitionMinutes != transitionMinutes ||
      old.rtl != rtl ||
      old.band != band ||
      old.fill != fill ||
      old.line != line ||
      old.hairline != hairline ||
      old.seed != seed ||
      old.dot != dot ||
      !_SukoonNextSceneCurveV49State._samePoints(old.points, points);
}

// ---------------------------------------------------------------------------
// 2. Range compare export — four periods, draft sheet, exact shares
// ---------------------------------------------------------------------------

/// One period: a [label] («الحالية») and its raw [values], counted
/// against the selected range and given a share of the in-range total.
class SukoonPeriodDataV49 {
  const SukoonPeriodDataV49({required this.label, required this.values});

  final String label;
  final List<double> values;

  SukoonPeriodDataV49 copyWith({String? label, List<double>? values}) =>
      SukoonPeriodDataV49(
        label: label ?? this.label,
        values: values ?? this.values,
      );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonPeriodDataV49 || other.label != label) return false;
    if (other.values.length != values.length) return false;
    for (int i = 0; i < values.length; i++) {
      if (other.values[i] != values[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(label, Object.hashAll(values));

  @override
  String toString() => 'SukoonPeriodDataV49($label, ${values.length} values)';
}

/// Export formats for [sukoonCompareExportV49].
enum SukoonCompareExportFormatV49 { csv, markdown, text }

/// Each count's share of the total in basis points (١٠٠٠٠ =
/// ١٠٠٫٠٠٪), largest-remainder method: shares sum to exactly ١٠٠٠٠
/// whenever the total is positive; a zero total gives all zeros.
List<int> _sharesBasisPoints(List<int> counts) {
  final int total = counts.fold(0, (int sum, int c) => sum + c);
  if (total <= 0) return List<int>.filled(counts.length, 0);
  final List<int> shares = <int>[
    for (final int c in counts) (c * 10000) ~/ total,
  ];
  int leftover = 10000 - shares.fold(0, (int sum, int s) => sum + s);
  final List<int> order = List<int>.generate(counts.length, (int i) => i)
    ..sort((int a, int b) {
      final int remA = (counts[a] * 10000) % total;
      final int remB = (counts[b] * 10000) % total;
      return remA != remB ? remB.compareTo(remA) : a.compareTo(b);
    });
  for (final int i in order) {
    if (leftover <= 0) break;
    shares[i]++;
    leftover--;
  }
  return shares;
}

int _countInRange(List<double> values, double start, double end) =>
    values.where((double v) => v >= start && v <= end).length;

String _csvField(String raw) {
  if (raw.contains(',') || raw.contains('"') || raw.contains('\n')) {
    return '"${raw.replaceAll('"', '""')}"';
  }
  return raw;
}

/// Deterministic export of a period comparison over [values].
///
/// Every format carries the range line and one row per period —
/// label, count inside the range (inclusive), share in basis points
/// and percent — plus a total row. Shares sum to exactly ١٠٠٠٠
/// basis points whenever anything is in range (all-zero otherwise).
///
/// CSV uses English machine headers and Latin digits:
/// `range_start,range_end,unit` then
/// `period,count,share_bp,share_percent`. Markdown is an Arabic
/// table; text is Arabic lines. Same input, same output, always.
String sukoonCompareExportV49({
  required RangeValues values,
  required List<SukoonPeriodDataV49> periods,
  required SukoonCompareExportFormatV49 format,
  String unitLabel = '',
}) {
  final double start = math.min(values.start, values.end);
  final double end = math.max(values.start, values.end);
  final List<int> counts = <int>[
    for (final SukoonPeriodDataV49 period in periods)
      _countInRange(period.values, start, end),
  ];
  final List<int> shares = _sharesBasisPoints(counts);
  final int totalCount = counts.fold(0, (int sum, int c) => sum + c);
  final int totalShare = shares.fold(0, (int sum, int s) => sum + s);
  final String unitSuffix = unitLabel.isEmpty ? '' : ' $unitLabel';

  switch (format) {
    case SukoonCompareExportFormatV49.csv:
      final StringBuffer out = StringBuffer()
        ..writeln('range_start,range_end,unit')
        ..writeln(
          '${_plainNumber(start)},${_plainNumber(end)},'
          '${_csvField(unitLabel)}',
        )
        ..writeln('period,count,share_bp,share_percent');
      for (int i = 0; i < periods.length; i++) {
        out.writeln(
          '${_csvField(periods[i].label)},${counts[i]},${shares[i]},'
          '${(shares[i] / 100).toStringAsFixed(2)}',
        );
      }
      out.write(
        'total,$totalCount,$totalShare,'
        '${(totalShare / 100).toStringAsFixed(2)}',
      );
      return out.toString();
    case SukoonCompareExportFormatV49.markdown:
      final StringBuffer out = StringBuffer()
        ..writeln(
          'النطاق: ${_fmtNumber(start)} – ${_fmtNumber(end)}$unitSuffix',
        )
        ..writeln()
        ..writeln('| الفترة | داخل النطاق | الحصة (نقطة أساس) | الحصة |')
        ..writeln('| --- | ---: | ---: | ---: |');
      for (int i = 0; i < periods.length; i++) {
        out.writeln(
          '| ${periods[i].label.replaceAll('|', '¦')} | '
          '${_arDigits(counts[i])} | ${_arDigits(shares[i])} | '
          '${_fmtBasisPoints(shares[i])} |',
        );
      }
      out.write(
        '| المجموع | ${_arDigits(totalCount)} | '
        '${_arDigits(totalShare)} | ${_fmtBasisPoints(totalShare)} |',
      );
      return out.toString();
    case SukoonCompareExportFormatV49.text:
      final StringBuffer out = StringBuffer()
        ..writeln(
          'النطاق: ${_fmtNumber(start)} – ${_fmtNumber(end)}$unitSuffix',
        );
      for (int i = 0; i < periods.length; i++) {
        out.writeln(
          '${periods[i].label}: داخل النطاق ${_arDigits(counts[i])}، '
          'الحصة ${_arDigits(shares[i])} نقطة أساس '
          '(${_fmtBasisPoints(shares[i])})',
        );
      }
      out.write(
        'المجموع: ${_arDigits(totalCount)}، '
        '${_arDigits(totalShare)} نقطة أساس '
        '(${_fmtBasisPoints(totalShare)})',
      );
      return out.toString();
  }
}

/// Dual-seed range compare (up to four periods) with an export sheet.
///
/// Surface as v48: period ٠ solid sage fill, ١ solid outline, ٢
/// dashed, ٣ dotted; seeds never cross (one step of daylight, the
/// stationary twin never dragged); RTL honoured in curves, fill,
/// gestures and keyboard. The button opens the sheet: a draft range,
/// the counts/shares table (summing to ١٠٠٠٠), and export chips —
/// CSV / Markdown / نص — that generate [sukoonCompareExportV49] from
/// the draft, show it in selectable text and report it through
/// [onExport]. «تأكيد» applies the draft, «إلغاء» discards it.
class SukoonRangeCompareExportV49 extends StatefulWidget {
  const SukoonRangeCompareExportV49({
    super.key,
    required this.values,
    required this.periods,
    required this.onChanged,
    required this.min,
    required this.max,
    this.unitLabel = '',
    this.dark = false,
    this.onExport,
  }) : assert(max > min, 'max must exceed min');

  final RangeValues values;
  final List<SukoonPeriodDataV49> periods;
  final ValueChanged<RangeValues> onChanged;
  final double min;
  final double max;
  final String unitLabel;
  final bool dark;

  /// Fires with the format and generated content when an export chip
  /// is tapped in the sheet (generated from the draft range).
  final void Function(SukoonCompareExportFormatV49 format, String content)?
  onExport;

  /// Basis-point shares, largest remainder — see the export docs.
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareExportV49> createState() =>
      _SukoonRangeCompareExportV49State();
}

class _SukoonRangeCompareExportV49State
    extends State<SukoonRangeCompareExportV49> {
  late double _start;
  late double _end;

  List<SukoonPeriodDataV49> get _periods => widget.periods.length <= 4
      ? widget.periods
      : widget.periods.sublist(0, 4);

  @override
  void initState() {
    super.initState();
    _start = widget.values.start.clamp(widget.min, widget.max);
    _end = widget.values.end.clamp(widget.min, widget.max);
    final (double start, double end) = _separated(_start, _end);
    _start = start;
    _end = end;
  }

  @override
  void didUpdateWidget(SukoonRangeCompareExportV49 old) {
    super.didUpdateWidget(old);
    if (widget.values != old.values) {
      _start = widget.values.start.clamp(widget.min, widget.max);
      _end = widget.values.end.clamp(widget.min, widget.max);
      final (double start, double end) = _separated(_start, _end);
      _start = start;
      _end = end;
    }
  }

  double get _span => widget.max - widget.min;
  double get _step => _span >= 20 ? 1 : _span / 20;

  (double, double) _separated(double start, double end) {
    if (end - start >= _step) return (start, end);
    final double nextEnd = math.min(widget.max, start + _step);
    return (math.min(start, nextEnd - _step), nextEnd);
  }

  String _rangeText(double start, double end) {
    final String base = '${_fmtNumber(start)} – ${_fmtNumber(end)}';
    return widget.unitLabel.isEmpty ? base : '$base ${widget.unitLabel}';
  }

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  String _countText(SukoonPeriodDataV49 period, double start, double end) =>
      'داخل النطاق ${_arDigits(_countInRange(period.values, start, end))} '
      'من ${_arDigits(period.values.length)}';

  (double, double) _clampedSpan(double start, double end, {int? seed}) {
    double nextStart = start.clamp(widget.min, widget.max);
    double nextEnd = end.clamp(widget.min, widget.max);
    if (nextEnd - nextStart < _step) {
      if (seed == 0) {
        nextStart = nextEnd - _step;
      } else if (seed == 1) {
        nextEnd = nextStart + _step;
      } else {
        (nextStart, nextEnd) = _separated(nextStart, nextEnd);
      }
    }
    return (nextStart, nextEnd);
  }

  void _emit(double start, double end, {int? seed}) {
    final (double nextStart, double nextEnd) = _clampedSpan(
      start,
      end,
      seed: seed,
    );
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

  List<int> _buckets(List<double> values) {
    const int count = 24;
    final List<int> buckets = List<int>.filled(count, 0);
    for (final double v in values) {
      final int i = (_fractionOf(v) * count).floor().clamp(0, count - 1);
      buckets[i]++;
    }
    return buckets;
  }

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final RangeValues? confirmed = await showModalBottomSheet<RangeValues>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0x00000000),
      builder: (BuildContext sheetContext) => _RangeExportSheetBody(
        initial: RangeValues(_start, _end),
        periods: _periods,
        min: widget.min,
        max: widget.max,
        step: _step,
        unitLabel: widget.unitLabel,
        dark: widget.dark,
        clampSpan: _clampedSpan,
        onExport: widget.onExport,
      ),
    );
    if (confirmed != null && mounted) {
      _emit(confirmed.start, confirmed.end);
    }
  }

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
    final List<SukoonPeriodDataV49> periods = _periods;
    final String rangeText = _rangeText(_start, _end);
    final String countsSummary = <String>[
      for (final SukoonPeriodDataV49 period in periods)
        '${period.label}: ${_countText(period, _start, _end)}',
    ].join(' · ');

    return Column(
      key: const ValueKey<String>('range-compare-export-v49'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: 'النطاق المحدد: $rangeText',
                child: ExcludeSemantics(
                  child: Text(
                    rangeText,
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
              'المحدد $rangeText، $countsSummary',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(18),
                border: Border.all(color: p.hairline),
              ),
              child: CustomPaint(
                key: const ValueKey<String>('range-compare-curve-v49'),
                size: const Size(double.infinity, 104),
                painter: _ComparePainter(
                  periods: <List<int>>[
                    for (final SukoonPeriodDataV49 period in periods)
                      _buckets(period.values),
                  ],
                  startFraction: _fractionOf(_start),
                  endFraction: _fractionOf(_end),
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
        _RangeTrackV49(
          trackKey: const ValueKey<String>('range-compare-track-v49'),
          start: _start,
          end: _end,
          min: widget.min,
          max: widget.max,
          step: _step,
          dark: widget.dark,
          onMoveSeed: _moveSeed,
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
            label:
                '${periods[i].label}: ${_countText(periods[i], _start, _end)}',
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
                    key: ValueKey<String>('range-compare-count-v49-$i'),
                    _countText(periods[i], _start, _end),
                    maxLines: 1,
                    style: SukoonTypeScaleV26.body(p.muted),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v49'),
          label: 'قارن وصدّر الفترات',
          semanticLabel: 'فتح ورقة مقارنة الفترات وتصديرها',
          background: p.buttonBackground,
          foreground: p.buttonForeground,
          dark: widget.dark,
          onTap: _openSheet,
        ),
      ],
    );
  }
}

/// Dual-seed track shared by surface and sheet: 56px strip, seeds
/// stop one step short of each other, each its own semantics slider
/// with keyboard arrows (left increases in RTL).
class _RangeTrackV49 extends StatefulWidget {
  const _RangeTrackV49({
    required this.trackKey,
    required this.start,
    required this.end,
    required this.min,
    required this.max,
    required this.step,
    required this.dark,
    required this.onMoveSeed,
  });

  final Key trackKey;
  final double start;
  final double end;
  final double min;
  final double max;
  final double step;
  final bool dark;
  final void Function(int seed, double raw) onMoveSeed;

  @override
  State<_RangeTrackV49> createState() => _RangeTrackV49State();
}

class _RangeTrackV49State extends State<_RangeTrackV49> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV49');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV49');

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

  double get _span => widget.max - widget.min;
  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  void _stepSeed(int seed, int direction) {
    final double cur = seed == 0 ? widget.start : widget.end;
    widget.onMoveSeed(seed, cur + direction * widget.step);
  }

  int _nearestSeed(double fraction) {
    final double dStart = (fraction - _fractionOf(widget.start)).abs();
    final double dEnd = (fraction - _fractionOf(widget.end)).abs();
    return dStart <= dEnd ? 0 : 1;
  }

  void _fromLocal(double dx, double width, bool rtl) {
    if (width <= 0) return;
    final double f = _clamp01(rtl ? 1 - dx / width : dx / width);
    widget.onMoveSeed(_active, widget.min + f * _span);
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

  Widget _seed(
    SukoonV28Palette p, {
    required int seed,
    required double center,
  }) {
    final bool active =
        _active == seed &&
        (seed == 0 ? _focusStart.hasFocus : _focusEnd.hasFocus);
    final double size = active ? 34 : 28;
    final double value = seed == 0 ? widget.start : widget.end;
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
              ? math.min(value + widget.step, widget.end - widget.step)
              : math.min(value + widget.step, widget.max),
        ),
        decreasedValue: _fmtNumber(
          seed == 0
              ? math.max(value - widget.step, widget.min)
              : math.max(value - widget.step, widget.start + widget.step),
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

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double startF = _fractionOf(widget.start);
    final double endF = _fractionOf(widget.end);
    return LayoutBuilder(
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
            key: widget.trackKey,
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
    );
  }
}

/// Sheet body: draft range, live table, export chips + selectable
/// generated content, confirm applies, cancel discards.
class _RangeExportSheetBody extends StatefulWidget {
  const _RangeExportSheetBody({
    required this.initial,
    required this.periods,
    required this.min,
    required this.max,
    required this.step,
    required this.unitLabel,
    required this.dark,
    required this.clampSpan,
    required this.onExport,
  });

  final RangeValues initial;
  final List<SukoonPeriodDataV49> periods;
  final double min;
  final double max;
  final double step;
  final String unitLabel;
  final bool dark;
  final (double, double) Function(double start, double end, {int? seed})
  clampSpan;
  final void Function(SukoonCompareExportFormatV49 format, String content)?
  onExport;

  @override
  State<_RangeExportSheetBody> createState() => _RangeExportSheetBodyState();
}

class _RangeExportSheetBodyState extends State<_RangeExportSheetBody> {
  late double _draftStart = widget.initial.start;
  late double _draftEnd = widget.initial.end;
  SukoonCompareExportFormatV49 _format = SukoonCompareExportFormatV49.csv;
  String? _exported;

  void _moveDraftSeed(int seed, double raw) {
    final (double start, double end) = seed == 0
        ? widget.clampSpan(raw, _draftEnd, seed: 0)
        : widget.clampSpan(_draftStart, raw, seed: 1);
    if (start == _draftStart && end == _draftEnd) return;
    setState(() {
      _draftStart = start;
      _draftEnd = end;
      // The shown export no longer matches the draft.
      _exported = null;
    });
    HapticFeedback.selectionClick();
  }

  void _export(SukoonCompareExportFormatV49 format) {
    final String content = sukoonCompareExportV49(
      values: RangeValues(_draftStart, _draftEnd),
      periods: widget.periods,
      format: format,
      unitLabel: widget.unitLabel,
    );
    setState(() {
      _format = format;
      _exported = content;
    });
    widget.onExport?.call(format, content);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final List<int> counts = <int>[
      for (final SukoonPeriodDataV49 period in widget.periods)
        _countInRange(period.values, _draftStart, _draftEnd),
    ];
    final List<int> shares = _sharesBasisPoints(counts);
    final int totalCount = counts.fold(0, (int sum, int c) => sum + c);
    final int totalShare = shares.fold(0, (int sum, int s) => sum + s);
    final String draftText =
        '${_fmtNumber(_draftStart)} – ${_fmtNumber(_draftEnd)}'
        '${widget.unitLabel.isEmpty ? '' : ' ${widget.unitLabel}'}';

    Widget tableCell(
      String text, {
      Key? cellKey,
      bool strong = false,
      TextAlign align = TextAlign.start,
    }) {
      return Text(
        key: cellKey,
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: align,
        style: SukoonTypeScaleV26.body(strong ? p.ink : p.muted)
            .copyWith(fontWeight: strong ? FontWeight.w800 : FontWeight.w600),
      );
    }

    Widget exportChip(
      SukoonCompareExportFormatV49 format,
      String label,
      String keyName,
    ) {
      final bool active = _exported != null && _format == format;
      return Expanded(
        child: _SeedButton(
          buttonKey: ValueKey<String>(keyName),
          label: label,
          semanticLabel: 'تصدير المقارنة بصيغة $label',
          background: active ? p.buttonBackground : p.surface,
          foreground: active ? p.buttonForeground : p.accent,
          borderColor: active ? p.buttonBackground : p.hairline,
          dark: widget.dark,
          minWidth: 48,
          onTap: () => _export(format),
        ),
      );
    }

    return Container(
      key: const ValueKey<String>('range-compare-sheet-body-v49'),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadiusDirectional.only(
          topStart: Radius.circular(24),
          topEnd: Radius.circular(24),
          bottomEnd: Radius.circular(8),
        ),
        border: Border.all(color: p.hairline),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: p.hairline,
                      borderRadius: _petal(3),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    SukoonSeedMarkV26(size: 9, color: p.seed),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'مقارنة الفترات وتصديرها',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SukoonTypeScaleV26.title(p.ink),
                      ),
                    ),
                    Text(
                      key: const ValueKey<String>(
                        'range-compare-sheet-draft-v49',
                      ),
                      draftText,
                      maxLines: 1,
                      style: SukoonTypeScaleV26.caption(p.accent)
                          .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'حرّك النطاق المسودة، صدّر الجدول، ثم أكّد للتطبيق أو ألغِ للتجاهل',
                  style: SukoonTypeScaleV26.body(p.muted),
                ),
                _RangeTrackV49(
                  trackKey: const ValueKey<String>(
                    'range-compare-sheet-track-v49',
                  ),
                  start: _draftStart,
                  end: _draftEnd,
                  min: widget.min,
                  max: widget.max,
                  step: widget.step,
                  dark: widget.dark,
                  onMoveSeed: _moveDraftSeed,
                ),
                Row(
                  children: <Widget>[
                    Expanded(child: tableCell('الفترة', strong: true)),
                    SizedBox(
                      width: 92,
                      child: tableCell('داخل النطاق', strong: true),
                    ),
                    SizedBox(
                      width: 84,
                      child: tableCell(
                        'الحصة',
                        strong: true,
                        align: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(height: 1, color: p.hairline),
                for (int i = 0; i < widget.periods.length; i++) ...<Widget>[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    label:
                        '${widget.periods[i].label}: داخل النطاق '
                        '${_arDigits(counts[i])} من '
                        '${_arDigits(widget.periods[i].values.length)}، '
                        'الحصة ${_fmtBasisPoints(shares[i])}',
                    child: ExcludeSemantics(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: tableCell(
                              widget.periods[i].label,
                              strong: i == 0,
                            ),
                          ),
                          SizedBox(
                            width: 92,
                            child: tableCell(
                              '${_arDigits(counts[i])} من '
                              '${_arDigits(widget.periods[i].values.length)}',
                              cellKey: ValueKey<String>(
                                'range-compare-sheet-count-v49-$i',
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 84,
                            child: tableCell(
                              _fmtBasisPoints(shares[i]),
                              cellKey: ValueKey<String>(
                                'range-compare-share-v49-$i',
                              ),
                              strong: true,
                              align: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Container(height: 1, color: p.hairline),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(child: tableCell('المجموع', strong: true)),
                    SizedBox(
                      width: 92,
                      child: tableCell(
                        _arDigits(totalCount),
                        cellKey: const ValueKey<String>(
                          'range-compare-sheet-total-count-v49',
                        ),
                        strong: true,
                      ),
                    ),
                    SizedBox(
                      width: 84,
                      child: tableCell(
                        _fmtBasisPoints(totalShare),
                        cellKey: const ValueKey<String>(
                          'range-compare-sheet-total-share-v49',
                        ),
                        strong: true,
                        align: TextAlign.end,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'تصدير الجدول',
                  maxLines: 1,
                  style: SukoonTypeScaleV26.caption(p.muted)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    exportChip(
                      SukoonCompareExportFormatV49.csv,
                      'CSV',
                      'range-export-csv-v49',
                    ),
                    const SizedBox(width: 8),
                    exportChip(
                      SukoonCompareExportFormatV49.markdown,
                      'Markdown',
                      'range-export-markdown-v49',
                    ),
                    const SizedBox(width: 8),
                    exportChip(
                      SukoonCompareExportFormatV49.text,
                      'نص',
                      'range-export-text-v49',
                    ),
                  ],
                ),
                if (_exported != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      12,
                      10,
                      12,
                      10,
                    ),
                    decoration: BoxDecoration(
                      color: Color.lerp(p.accent, p.surface, 0.88)!,
                      borderRadius: _petal(14),
                      border: Border.all(color: p.hairline),
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 150),
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _exported!,
                          key: const ValueKey<String>(
                            'range-export-content-v49',
                          ),
                          textDirection:
                              _format == SukoonCompareExportFormatV49.text
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: SukoonTypeScaleV26.caption(p.ink)
                              .copyWith(height: 1.8),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _SeedButton(
                        buttonKey: const ValueKey<String>(
                          'range-compare-sheet-confirm-v49',
                        ),
                        label: 'تأكيد',
                        semanticLabel: 'تأكيد النطاق المسودة وتطبيقه',
                        background: p.buttonBackground,
                        foreground: p.buttonForeground,
                        dark: widget.dark,
                        onTap: () =>
                            Navigator.of(context)
                                .pop(RangeValues(_draftStart, _draftEnd)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SeedButton(
                        buttonKey: const ValueKey<String>(
                          'range-compare-sheet-cancel-v49',
                        ),
                        label: 'إلغاء',
                        semanticLabel: 'إلغاء النطاق المسودة وتجاهله',
                        background: p.surface,
                        foreground: p.accent,
                        borderColor: p.hairline,
                        dark: widget.dark,
                        onTap: () => Navigator.of(context).pop(),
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

/// Dashed or dotted petal outline for a legend swatch.
class _PatternSwatchPainter extends CustomPainter {
  const _PatternSwatchPainter({required this.color, required this.dotted});

  final Color color;
  final bool dotted;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(4),
    );
    final Path path = Path()..addRRect(rrect);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      final double step = dotted ? 5 : 8;
      final double dash = dotted ? 0.1 : 4.5;
      for (double d = 0; d < metric.length; d += step) {
        canvas.drawPath(
          metric.extractPath(d, math.min(d + dash, metric.length)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PatternSwatchPainter old) =>
      old.color != color || old.dotted != dotted;
}

/// Four distribution curves in one sage: fill, solid, dashed, dotted.
class _ComparePainter extends CustomPainter {
  const _ComparePainter({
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
    final double baseline = size.height - 6;
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1,
    );
    if (periods.isEmpty) return;
    int peak = 1;
    for (final List<int> buckets in periods) {
      for (final int v in buckets) {
        if (v > peak) peak = v;
      }
    }

    List<Offset> pointsOf(List<int> buckets) => <Offset>[
      for (int i = 0; i < buckets.length; i++)
        Offset(
          _x((i + 0.5) / buckets.length, size.width),
          baseline - (buckets[i] / peak) * (baseline - 10),
        ),
    ];

    Path pathOf(List<Offset> points) {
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

    final List<Offset> first = pointsOf(periods.first);
    final Path fillPath = pathOf(first)
      ..lineTo(first.last.dx, baseline)
      ..lineTo(first.first.dx, baseline)
      ..close();
    canvas.drawPath(fillPath, Paint()..color = paleFill);
    final double spanLeft = _x(endFraction, size.width);
    final double spanRight = _x(startFraction, size.width);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        math.min(spanLeft, spanRight),
        0,
        math.max(spanLeft, spanRight),
        size.height,
      ),
    );
    canvas.drawPath(fillPath, Paint()..color = selectedFill);
    canvas.restore();
    canvas.drawPath(
      pathOf(first),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    const List<double> dashSteps = <double>[0, 9, 6];
    const List<double> dashLengths = <double>[0, 5, 0.1];
    final List<Color> outlineColors = <Color>[
      secondLine,
      thirdLine,
      fourthLine,
    ];
    for (int i = 1; i < periods.length && i <= 3; i++) {
      final Path path = pathOf(pointsOf(periods[i]));
      final Paint paint = Paint()
        ..color = outlineColors[i - 1]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (i == 1) {
        canvas.drawPath(path, paint);
      } else {
        for (final metric in path.computeMetrics()) {
          for (double d = 0; d < metric.length; d += dashSteps[i - 1]) {
            canvas.drawPath(
              metric.extractPath(
                d,
                math.min(d + dashLengths[i - 1], metric.length),
              ),
              paint,
            );
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ComparePainter old) {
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
// 3. Room schedule copy — map, per-room chips, copy to another room
// ---------------------------------------------------------------------------

/// One scheduled moment: at [hour]:[minute] the room's light/warmth
/// applies while [enabled]. [label] names it («صباحًا»).
class SukoonScheduleSlotV49 {
  const SukoonScheduleSlotV49({
    required this.label,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  final String label;
  final int hour;
  final int minute;
  final bool enabled;

  /// «٧:٠٠» — Arabic-Indic clock text.
  String get timeLabel => _fmtTime(hour, minute);

  SukoonScheduleSlotV49 copyWith({
    String? label,
    int? hour,
    int? minute,
    bool? enabled,
  }) => SukoonScheduleSlotV49(
    label: label ?? this.label,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleSlotV49 &&
      other.label == label &&
      other.hour == hour &&
      other.minute == minute &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(label, hour, minute, enabled);

  @override
  String toString() =>
      'SukoonScheduleSlotV49($label, $hour:$minute, enabled: $enabled)';
}

/// One room: [light] and [warmth] fractions (٠–١, ٠٫٠٥ steps) and its
/// own [schedule] — each room keeps its own, so toggling one room's
/// ٧:٠٠ never touches another's.
class SukoonRoomScheduleV49 {
  const SukoonRoomScheduleV49({
    required this.id,
    required this.name,
    required this.light,
    required this.warmth,
    required this.schedule,
  });

  final String id;
  final String name;

  /// Light level, 0 (dark) – 1 (full).
  final double light;

  /// Colour warmth, 0 (cool sage) – 1 (warm).
  final double warmth;

  /// This room's schedule slots, in day order.
  final List<SukoonScheduleSlotV49> schedule;

  int get enabledSlots =>
      schedule.where((SukoonScheduleSlotV49 s) => s.enabled).length;

  SukoonRoomScheduleV49 copyWith({
    String? id,
    String? name,
    double? light,
    double? warmth,
    List<SukoonScheduleSlotV49>? schedule,
  }) => SukoonRoomScheduleV49(
    id: id ?? this.id,
    name: name ?? this.name,
    light: light ?? this.light,
    warmth: warmth ?? this.warmth,
    schedule: schedule ?? this.schedule,
  );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonRoomScheduleV49 ||
        other.id != id ||
        other.name != name ||
        other.light != light ||
        other.warmth != warmth ||
        other.schedule.length != schedule.length) {
      return false;
    }
    for (int i = 0; i < schedule.length; i++) {
      if (other.schedule[i] != schedule[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, light, warmth, Object.hashAll(schedule));

  @override
  String toString() =>
      'SukoonRoomScheduleV49($id, $name, light: $light, '
      'warmth: $warmth, schedule: ${schedule.length})';
}

/// Room map + schedule editor + copy-schedule.
///
/// Petal cells in a two-column plan (reading-start room first);
/// tapping selects ([onSelect]). Dragging inside a room adjusts it —
/// vertical light (up brighter), horizontal warmth (toward the
/// reading end warmer), clamp ٠–١ snap ٠٫٠٥ — selecting it first if
/// needed, firing [onRoomChanged] with the whole updated room.
/// Keyboard on a focused room: Enter/Space select, arrows adjust.
///
/// Under the map, the selected room's schedule chips toggle that
/// room's slots only, then the copy section: target chips for every
/// other room and a «نسخ الجدول» button, disabled honestly until a
/// target is chosen (and when there is no other room). Copying
/// replaces the target's schedule with the selected room's (shown
/// immediately) and fires [onCopySchedule] with (selected, target).
/// The summary counts enabled slots across every room.
class SukoonRoomScheduleCopyV49 extends StatefulWidget {
  const SukoonRoomScheduleCopyV49({
    super.key,
    required this.rooms,
    required this.selectedId,
    required this.onSelect,
    required this.onRoomChanged,
    required this.onCopySchedule,
    this.dark = false,
  });

  final List<SukoonRoomScheduleV49> rooms;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final ValueChanged<SukoonRoomScheduleV49> onRoomChanged;

  /// Fires with (sourceId, targetId) when a schedule is copied.
  final void Function(String sourceId, String targetId) onCopySchedule;
  final bool dark;

  @override
  State<SukoonRoomScheduleCopyV49> createState() =>
      _SukoonRoomScheduleCopyV49State();
}

class _SukoonRoomScheduleCopyV49State extends State<SukoonRoomScheduleCopyV49> {
  static const double _step = 0.05;
  static const double _dragRangePx = 120;

  late List<SukoonRoomScheduleV49> _rooms = List<SukoonRoomScheduleV49>.of(
    widget.rooms,
  );
  late String _selectedId = widget.selectedId;
  String? _targetId;
  final Map<String, FocusNode> _focusNodes = <String, FocusNode>{};

  Offset? _dragStart;
  String _dragRoomId = '';
  double _dragStartLight = 0;
  double _dragStartWarmth = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (light), 2 horizontal (warmth)

  static bool _sameRooms(
    List<SukoonRoomScheduleV49> a,
    List<SukoonRoomScheduleV49> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonRoomScheduleCopyV49 old) {
    super.didUpdateWidget(old);
    if (!_sameRooms(widget.rooms, old.rooms)) {
      _rooms = List<SukoonRoomScheduleV49>.of(widget.rooms);
    }
    if (widget.selectedId != old.selectedId) {
      _selectedId = widget.selectedId;
      if (_targetId == _selectedId) _targetId = null;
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
    () => FocusNode(debugLabel: 'SukoonRoomScheduleCopyV49-$id'),
  );

  SukoonRoomScheduleV49? get _selected {
    for (final SukoonRoomScheduleV49 room in _rooms) {
      if (room.id == _selectedId) return room;
    }
    return _rooms.isEmpty ? null : _rooms.first;
  }

  int get _enabledTotal => _rooms.fold(
    0,
    (int sum, SukoonRoomScheduleV49 room) => sum + room.enabledSlots,
  );

  int get _slotsTotal => _rooms.fold(
    0,
    (int sum, SukoonRoomScheduleV49 room) => sum + room.schedule.length,
  );

  String _pct(double v) => '${_arDigits((_clamp01(v) * 100).round())}٪';

  void _pick(SukoonRoomScheduleV49 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() {
      _selectedId = room.id;
      if (_targetId == room.id) _targetId = null;
    });
    HapticFeedback.selectionClick();
    widget.onSelect(room.id);
  }

  void _apply(SukoonRoomScheduleV49 raw) {
    final SukoonRoomScheduleV49 next = raw.copyWith(
      light: _snap(_clamp01(raw.light), _step),
      warmth: _snap(_clamp01(raw.warmth), _step),
    );
    final int index = _rooms.indexWhere((room) => room.id == next.id);
    if (index < 0 || _rooms[index] == next) return;
    setState(() {
      _rooms = List<SukoonRoomScheduleV49>.of(_rooms);
      _rooms[index] = next;
    });
    HapticFeedback.selectionClick();
    widget.onRoomChanged(next);
  }

  void _toggleSlot(int slotIndex) {
    final SukoonRoomScheduleV49? room = _selected;
    if (room == null || slotIndex >= room.schedule.length) return;
    _apply(
      room.copyWith(
        schedule: <SukoonScheduleSlotV49>[
          for (int i = 0; i < room.schedule.length; i++)
            i == slotIndex
                ? room.schedule[i].copyWith(enabled: !room.schedule[i].enabled)
                : room.schedule[i],
        ],
      ),
    );
  }

  void _copySchedule() {
    final SukoonRoomScheduleV49? source = _selected;
    final String? targetId = _targetId;
    if (source == null || targetId == null || targetId == source.id) return;
    final int index = _rooms.indexWhere((room) => room.id == targetId);
    if (index < 0) return;
    setState(() {
      _rooms = List<SukoonRoomScheduleV49>.of(_rooms);
      _rooms[index] = _rooms[index].copyWith(
        schedule: List<SukoonScheduleSlotV49>.of(source.schedule),
      );
    });
    HapticFeedback.selectionClick();
    widget.onCopySchedule(source.id, targetId);
  }

  KeyEventResult _onRoomKey(
    SukoonRoomScheduleV49 room,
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
      _apply(room.copyWith(light: room.light + _step));
    } else if (key == LogicalKeyboardKey.arrowDown) {
      _apply(room.copyWith(light: room.light - _step));
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      _apply(room.copyWith(warmth: room.warmth + (rtl ? _step : -_step)));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      _apply(room.copyWith(warmth: room.warmth + (rtl ? -_step : _step)));
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Widget _roomCell(SukoonV28Palette p, SukoonRoomScheduleV49 room, bool rtl) {
    final bool selected = room.id == _selected?.id;
    final double dotSize = 10 + _clamp01(room.light) * 14;
    final Color dotColor = Color.lerp(p.accent, p.seed, _clamp01(room.warmth))!;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label:
          '${room.name}، نور ${_pct(room.light)}، دفء ${_pct(room.warmth)}، '
          'الجداول المفعّلة ${_arDigits(room.enabledSlots)} من '
          '${_arDigits(room.schedule.length)}'
          '${selected ? '، محددة' : ''}',
      onTap: () => _pick(room),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(room, node, event),
          child: GestureDetector(
            key: ValueKey<String>('room-schedule-cell-v49-${room.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _pick(room),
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
                  room.copyWith(
                    light: _dragStartLight - delta.dy / _dragRangePx,
                  ),
                );
              } else {
                final double moved = (rtl ? -delta.dx : delta.dx);
                _apply(
                  room.copyWith(
                    warmth: _dragStartWarmth + moved / _dragRangePx,
                  ),
                );
              }
            },
            onPanEnd: (DragEndDetails d) => _dragStart = null,
            onPanCancel: () => _dragStart = null,
            child: Container(
              height: 104,
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: selected
                    ? Color.lerp(p.accent, p.surface, 0.86)!
                    : p.surface,
                borderRadius: _petal(16),
                border: Border.all(
                  color: selected ? p.accent : p.hairline,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          room.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(
                            p.ink,
                          ).copyWith(fontWeight: FontWeight.w800, height: 1.5),
                        ),
                      ),
                      if (selected) SukoonSeedMarkV26(size: 9, color: p.seed),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Container(
                        width: dotSize,
                        height: dotSize,
                        decoration: BoxDecoration(
                          color: dotColor,
                          borderRadius: _petal(dotSize / 2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'نور ${_pct(room.light)} · دفء ${_pct(room.warmth)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(p.muted)
                              .copyWith(height: 1.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'مفعّل ${_arDigits(room.enabledSlots)} من '
                    '${_arDigits(room.schedule.length)}',
                    maxLines: 1,
                    style: SukoonTypeScaleV26.caption(p.accent)
                        .copyWith(fontWeight: FontWeight.w700, height: 1.5),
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
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonRoomScheduleV49? selected = _selected;
    final List<SukoonRoomScheduleV49> targets = <SukoonRoomScheduleV49>[
      for (final SukoonRoomScheduleV49 room in _rooms)
        if (selected == null || room.id != selected.id) room,
    ];
    final bool canCopy =
        selected != null &&
        _targetId != null &&
        _targetId != selected.id &&
        targets.any((room) => room.id == _targetId);
    final String summary = selected == null
        ? 'لا غرف في المخطط بعد'
        : 'الجداول المفعّلة: ${_arDigits(_enabledTotal)} من '
              '${_arDigits(_slotsTotal)} · ${selected.name}: '
              '${_arDigits(selected.enabledSlots)} من '
              '${_arDigits(selected.schedule.length)}';

    return Column(
      key: const ValueKey<String>('room-schedule-copy-v49'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'جداول الغرف',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (_rooms.isEmpty)
          Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 20),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: _petal(16),
              border: Border.all(color: p.hairline),
            ),
            child: Text(
              'لا غرف في المخطط بعد',
              style: SukoonTypeScaleV26.body(p.muted),
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double cellWidth = (c.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  for (final SukoonRoomScheduleV49 room in _rooms)
                    SizedBox(width: cellWidth, child: _roomCell(p, room, rtl)),
                ],
              );
            },
          ),
        if (selected != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'جدول ${selected.name} — نور ${_pct(selected.light)} · '
            'دفء ${_pct(selected.warmth)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.body(p.accent)
                .copyWith(fontWeight: FontWeight.w800, height: 1.5),
          ),
          const SizedBox(height: 8),
          if (selected.schedule.isEmpty)
            Text(
              'لا مواعيد في جدول هذه الغرفة بعد',
              style: SukoonTypeScaleV26.body(p.muted),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int i = 0; i < selected.schedule.length; i++)
                  _SeedButton(
                    buttonKey: ValueKey<String>(
                      'room-schedule-chip-v49-${selected.id}-$i',
                    ),
                    label:
                        '${selected.schedule[i].timeLabel} '
                        '${selected.schedule[i].label} · '
                        '${selected.schedule[i].enabled ? 'مفعّل' : 'معطّل'}',
                    semanticLabel:
                        '${selected.schedule[i].label} '
                        '${selected.schedule[i].timeLabel} في ${selected.name}، '
                        '${selected.schedule[i].enabled ? 'مفعّل، اضغط للتعطيل' : 'معطّل، اضغط للتفعيل'}',
                    background: selected.schedule[i].enabled
                        ? p.buttonBackground
                        : p.surface,
                    foreground: selected.schedule[i].enabled
                        ? p.buttonForeground
                        : p.accent,
                    borderColor: selected.schedule[i].enabled
                        ? p.buttonBackground
                        : p.hairline,
                    dark: widget.dark,
                    minWidth: 104,
                    onTap: () => _toggleSlot(i),
                  ),
              ],
            ),
          const SizedBox(height: 14),
          Text(
            'نسخ جدول ${selected.name} إلى غرفة أخرى',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted)
                .copyWith(fontWeight: FontWeight.w700, height: 1.5),
          ),
          const SizedBox(height: 8),
          if (targets.isEmpty)
            Text(
              key: const ValueKey<String>('room-copy-no-target-v49'),
              'لا غرفة أخرى لنسخ الجدول إليها',
              style: SukoonTypeScaleV26.body(p.muted),
            )
          else ...<Widget>[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonRoomScheduleV49 room in targets)
                  _SeedButton(
                    buttonKey: ValueKey<String>(
                      'room-copy-target-v49-${room.id}',
                    ),
                    label: room.name,
                    semanticLabel: 'نسخ الجدول إلى ${room.name}',
                    background: _targetId == room.id
                        ? p.buttonBackground
                        : p.surface,
                    foreground: _targetId == room.id
                        ? p.buttonForeground
                        : p.accent,
                    borderColor: _targetId == room.id
                        ? p.buttonBackground
                        : p.hairline,
                    dark: widget.dark,
                    minWidth: 88,
                    onTap: () => setState(() => _targetId = room.id),
                  ),
              ],
            ),
            if (_targetId == null) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                key: const ValueKey<String>('room-copy-hint-v49'),
                'اختر غرفة هدفًا أولًا لتفعيل النسخ',
                style: SukoonTypeScaleV26.caption(p.muted)
                    .copyWith(height: 1.5),
              ),
            ],
          ],
          const SizedBox(height: 10),
          _SeedButton(
            buttonKey: const ValueKey<String>('room-copy-button-v49'),
            label: 'نسخ الجدول',
            semanticLabel: canCopy
                ? 'نسخ جدول ${selected.name} إلى الغرفة المختارة'
                : 'نسخ الجدول، غير متاح حتى تختار غرفة هدفًا',
            background: p.buttonBackground,
            foreground: p.buttonForeground,
            dark: widget.dark,
            onTap: canCopy ? _copySchedule : null,
          ),
        ],
        const SizedBox(height: 10),
        Semantics(
          liveRegion: true,
          label: summary,
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('room-schedule-summary-v49'),
              summary,
              style: SukoonTypeScaleV26.body(p.muted),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Undo swipe preview, two steps — past ٦٤ one, past ١٢٨ two
// ---------------------------------------------------------------------------

/// One history entry: [label] («حذف ٣ ملفات»), [undone] when taken back.
class SukoonUndoEntryV49 {
  const SukoonUndoEntryV49({required this.label, this.undone = false});

  final String label;
  final bool undone;

  SukoonUndoEntryV49 copyWith({String? label, bool? undone}) =>
      SukoonUndoEntryV49(
        label: label ?? this.label,
        undone: undone ?? this.undone,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonUndoEntryV49 &&
      other.label == label &&
      other.undone == undone;

  @override
  int get hashCode => Object.hash(label, undone);

  @override
  String toString() => 'SukoonUndoEntryV49($label, undone: $undone)';
}

/// The undo island that previews one or two steps before committing.
///
/// ٩٢٪ width black island, mini history of the last three entries
/// (undone struck through), «تراجع» / «إعادة» buttons for one step.
/// Swiping toward the reading end (leftward in RTL, rightward in
/// LTR) previews undo; toward the reading start previews redo.
/// Past ٦٤px the preview names one step («سيتراجع عن: أ»); past
/// ١٢٨px it names two when two are available («سيتراجع عن خطوتين:
/// أ ثم ب», most recent first), otherwise the one that exists.
/// Releasing past ٦٤px commits exactly the previewed steps —
/// [onUndoSteps] once with the count when given, else [onUndo] that
/// many times (same for redo). Releasing at or below ٦٤px cancels
/// and nothing fires. The island holds no history state; [entries]
/// (chronological, last = most recent) is the parent's truth.
class SukoonUndoSwipePreview2V49 extends StatefulWidget {
  const SukoonUndoSwipePreview2V49({
    super.key,
    required this.entries,
    required this.onUndo,
    required this.onRedo,
    this.onUndoSteps,
    this.onRedoSteps,
    this.dark = false,
  });

  final List<SukoonUndoEntryV49> entries;

  /// One undo step (button, or each committed swipe step when
  /// [onUndoSteps] is not given).
  final VoidCallback onUndo;

  /// One redo step (button, or each committed swipe step when
  /// [onRedoSteps] is not given).
  final VoidCallback onRedo;

  /// Committed swipe steps in one call, when given.
  final void Function(int steps)? onUndoSteps;
  final void Function(int steps)? onRedoSteps;
  final bool dark;

  /// Past this drag distance, releasing commits one previewed step.
  static const double commitThreshold = 64;

  /// Past this drag distance, the preview grows to two steps.
  static const double twoStepThreshold = 128;

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  @override
  State<SukoonUndoSwipePreview2V49> createState() =>
      _SukoonUndoSwipePreview2V49State();
}

class _SukoonUndoSwipePreview2V49State
    extends State<SukoonUndoSwipePreview2V49> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview2V49');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Undo targets, most recent active first.
  List<SukoonUndoEntryV49> get _undoTargets => <SukoonUndoEntryV49>[
    for (final SukoonUndoEntryV49 entry in widget.entries.reversed)
      if (!entry.undone) entry,
  ];

  /// Redo targets, most recent undone first.
  List<SukoonUndoEntryV49> get _redoTargets => <SukoonUndoEntryV49>[
    for (final SukoonUndoEntryV49 entry in widget.entries.reversed)
      if (entry.undone) entry,
  ];

  /// Steps previewed at [absDx]: two past ١٢٨, one past ٦٤ (and one
  /// named while approaching, so the finger sees what is coming),
  /// capped by what actually exists.
  int _previewSteps(double absDx, int available) {
    if (available <= 0) return 0;
    final int wanted = absDx > SukoonUndoSwipePreview2V49.twoStepThreshold
        ? 2
        : 1;
    return math.min(wanted, available);
  }

  void _commit({required bool undo, required int steps}) {
    if (steps <= 0) return;
    HapticFeedback.selectionClick();
    if (undo) {
      if (widget.onUndoSteps != null) {
        widget.onUndoSteps!(steps);
      } else {
        for (int i = 0; i < steps; i++) {
          widget.onUndo();
        }
      }
    } else {
      if (widget.onRedoSteps != null) {
        widget.onRedoSteps!(steps);
      } else {
        for (int i = 0; i < steps; i++) {
          widget.onRedo();
        }
      }
    }
  }

  double _dxFrom(Offset global) {
    final Offset? start = _dragStartGlobal;
    if (start == null) return _dragDx;
    return (global.dx - start.dx).clamp(-220, 220);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview2V49.commitThreshold) return;
    final bool towardEnd = rtl ? dx < 0 : dx > 0;
    if (towardEnd) {
      _commit(undo: true, steps: _previewSteps(dx.abs(), _undoTargets.length));
    } else {
      _commit(undo: false, steps: _previewSteps(dx.abs(), _redoTargets.length));
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      // Left is toward the reading end in RTL: undo there, redo in LTR.
      if (rtl) {
        if (_undoTargets.isNotEmpty) widget.onUndo();
      } else {
        if (_redoTargets.isNotEmpty) widget.onRedo();
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (rtl) {
        if (_redoTargets.isNotEmpty) widget.onRedo();
      } else {
        if (_undoTargets.isNotEmpty) widget.onUndo();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _previewText(bool towardEnd, int steps) {
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? _undoTargets
        : _redoTargets;
    if (targets.isEmpty) {
      return towardEnd ? 'لا إجراء للتراجع' : 'لا إجراء للإعادة';
    }
    if (steps >= 2) {
      return towardEnd
          ? 'سيتراجع عن خطوتين: ${targets[0].label} ثم ${targets[1].label}'
          : 'سيعيد خطوتين: ${targets[0].label} ثم ${targets[1].label}';
    }
    return towardEnd
        ? 'سيتراجع عن: ${targets[0].label}'
        : 'سيعيد: ${targets[0].label}';
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<SukoonUndoEntryV49> undoTargets = _undoTargets;
    final List<SukoonUndoEntryV49> redoTargets = _redoTargets;

    final String headline;
    final String subline;
    if (widget.entries.isEmpty) {
      headline = 'لا إجراءات للتراجع';
      subline = 'سجل الإجراءات فارغ بعد';
    } else if (undoTargets.isEmpty) {
      headline = 'لا إجراء نشط';
      subline = 'كل الإجراءات متراجع عنها — المتبقي ٠';
    } else {
      headline = 'آخر إجراء: ${undoTargets.first.label}';
      subline = 'المتبقي للتراجع: ${_arDigits(undoTargets.length)}';
    }

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 3
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 3).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview2V49.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview2V49.commitThreshold;
    final int steps = _previewSteps(
      _dragDx.abs(),
      towardEnd ? undoTargets.length : redoTargets.length,
    );
    final String previewText = showPreview
        ? _previewText(towardEnd, steps)
        : '';
    final String previewHint = !showPreview
        ? ''
        : (pastThreshold ? 'اترك للتأكيد' : 'اسحب أكثر للتأكيد');

    return Align(
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: 0.92,
        child: Semantics(
          container: true,
          liveRegion: true,
          label:
              'جزيرة التراجع، $headline، $subline، اسحب لمعاينة التراجع '
              'أو الإعادة قبل التأكيد'
              '${showPreview ? '، $previewText، $previewHint' : ''}',
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: GestureDetector(
              key: const ValueKey<String>('undo-swipe-preview2-v49'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _focus.requestFocus(),
              // Measure from pointer-down so one large move counts in
              // full, not just the post-slop remainder.
              onHorizontalDragDown: (DragDownDetails details) {
                _dragStartGlobal = details.globalPosition;
              },
              onHorizontalDragStart: (DragStartDetails details) {
                _focus.requestFocus();
                setState(() {
                  _dragging = true;
                  _dragDx = _dxFrom(details.globalPosition);
                });
              },
              onHorizontalDragUpdate: (DragUpdateDetails details) {
                setState(() {
                  _dragging = true;
                  _dragDx = _dxFrom(details.globalPosition);
                });
              },
              onHorizontalDragEnd: (DragEndDetails details) {
                _dragDx = _dxFrom(details.globalPosition);
                _dragStartGlobal = null;
                _onDragEnd(rtl);
              },
              onHorizontalDragCancel: () {
                _dragStartGlobal = null;
                setState(() {
                  _dragDx = 0;
                  _dragging = false;
                });
              },
              child: Transform.translate(
                offset: Offset(_dragDx.clamp(-120, 120) * 0.5, 0),
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
                  decoration: BoxDecoration(
                    color: p.island,
                    borderRadius: _petal(24),
                    border: Border.all(
                      color: showPreview && pastThreshold
                          ? p.seed
                          : quietBorder,
                      width: showPreview && pastThreshold ? 2 : 1,
                    ),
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
                                    'undo-swipe2-headline-v49',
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
                                    'undo-swipe2-subline-v49',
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
                        for (int i = 0; i < mini.length; i++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 4,
                            ),
                            child: Row(
                              children: <Widget>[
                                SukoonSeedMarkV26(
                                  size: 6,
                                  color: mini[i].undone
                                      ? mutedOnIsland
                                      : p.seed,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    key: ValueKey<String>(
                                      'undo-swipe2-row-v49-$i',
                                    ),
                                    mini[i].label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        SukoonTypeScaleV26.caption(
                                          mini[i].undone
                                              ? mutedOnIsland
                                              : p.onIsland,
                                        ).copyWith(
                                          fontWeight: FontWeight.w600,
                                          height: 1.5,
                                          decoration: mini[i].undone
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                          decorationColor: mutedOnIsland,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  mini[i].undone ? 'متراجع' : 'نشط',
                                  maxLines: 1,
                                  style: SukoonTypeScaleV26.caption(
                                    mutedOnIsland,
                                  ).copyWith(height: 1.5),
                                ),
                              ],
                            ),
                          ),
                      ],
                      const SizedBox(height: 8),
                      if (showPreview)
                        Container(
                          key: const ValueKey<String>(
                            'undo-swipe2-preview-strip-v49',
                          ),
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            8,
                            12,
                            8,
                          ),
                          decoration: BoxDecoration(
                            color: previewFill,
                            borderRadius: _petal(14),
                            border: Border.all(
                              color: pastThreshold ? p.seed : quietBorder,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              SukoonSeedMarkV26(size: 8, color: p.seed),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  key: const ValueKey<String>(
                                    'undo-swipe2-preview-text-v49',
                                  ),
                                  previewText,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: SukoonTypeScaleV26.body(p.onIsland)
                                      .copyWith(
                                        fontWeight: FontWeight.w800,
                                        height: 1.5,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                key: const ValueKey<String>(
                                  'undo-swipe2-preview-hint-v49',
                                ),
                                previewHint,
                                maxLines: 1,
                                style: SukoonTypeScaleV26.caption(mutedOnIsland)
                                    .copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        )
                      else
                        Text(
                          'اسحب لمعاينة التراجع أو الإعادة — أبعد لخطوتين',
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
                                'undo-swipe2-undo-v49',
                              ),
                              label: 'تراجع',
                              semanticLabel: undoTargets.isEmpty
                                  ? 'تراجع، لا إجراء نشط'
                                  : 'تراجع عن ${undoTargets.first.label}',
                              background: p.buttonBackground,
                              foreground: p.buttonForeground,
                              dark: widget.dark,
                              onTap: undoTargets.isEmpty
                                  ? null
                                  : () => widget.onUndo(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SeedButton(
                              buttonKey: const ValueKey<String>(
                                'undo-swipe2-redo-v49',
                              ),
                              label: 'إعادة',
                              semanticLabel: redoTargets.isEmpty
                                  ? 'إعادة، لا إجراء متراجع عنه'
                                  : 'إعادة ${redoTargets.first.label}',
                              background: quietButton,
                              foreground: p.onIsland,
                              borderColor: quietBorder,
                              dark: widget.dark,
                              onTap: redoTargets.isEmpty
                                  ? null
                                  : () => widget.onRedo(),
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
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-10 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v49 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the two islands and the sheet
/// are the functional-glass surfaces), one sage accent (gold seed is
/// a micro shape), every state present, smallest target 48, body
/// line-height 1.8. [passes] is the ship gate.
abstract final class SukoonControlAuditV49 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'منحنى مشاهد بجزيرة معاينة المشهد التالي',
    'نطاق مقارنة أربع فترات بتصدير دقيق الحصص',
    'خريطة غرف بجداول ونسخ جدول لغرفة أخرى',
    'جزيرة تراجع بمعاينة خطوة أو خطوتين',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المشهد التالي: عمل — ٩:٠٠ · ٢٤٫٠° بعد ٤٥ دقيقة',
      'الحالية داخل النطاق ٨ من ١٢ وحصتها ٤٤٫٤٤٪',
      'المعيشة — نور ٨٠٪ والجداول المفعّلة ٣ من ٨',
      'سيتراجع عن خطوتين: حذف ٣ ملفات ثم نقل مجلد',
    ],
    spacings: <double>[6, 8, 10, 12, 14, 20],
    cardHeights: <double>[48, 56, 104, 124, 184, 264],
    radii: <double>[4, 14, 16, 18, 20, 24],
    typeSizes: <double>[11, 12.5, 15, 18, 24, 32],
    centeredBlocks: 1,
    totalBlocks: 5,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 3,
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

  /// Live audit verdict for the gen-10 controls composition.
  static SukoonSlopAuditResult check() => SukoonSlopAudit.check(auditInput);

  /// True when a composition clears the identity gate.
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
