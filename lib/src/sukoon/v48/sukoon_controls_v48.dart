// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v48 — controls, generation nine.
///
/// The v47 editors grow one dimension each: the day scene curve gains
/// a transition-duration control (٠ / ١٥ / ٣٠ / ٦٠ minutes) whose
/// ramp-in window is shaded as a solid sage band before every scene
/// point, with the current hour's temperature read out by exact
/// linear interpolation between the neighbouring points; the
/// four-period range compare gains a compare sheet — a bottom sheet
/// holding a draft range and a per-period counts/shares table whose
/// shares always sum to exactly ١٠٠٠٠ basis points, applied only on
/// confirm and discarded on cancel; the room climate map gains a
/// per-room schedule of toggleable time chips with an enabled-count
/// summary; and the undo island previews the next undo/redo while it
/// is being dragged, committing only past a threshold on release and
/// cancelling below it.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the island, dock and sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction — the petal-and-seed mark that
/// separates Sukoon from iPhone glass), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV48] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import '../../bottom_sheet.dart' show showModalBottomSheet;
import '../../range_slider_parts.dart' show RangeValues;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';

/// Version stamp for v48 controls.
const String sukoonControlsV48Version = '48.0.0';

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

/// «١٤:٣٠» from a fractional hour; minutes rounded, ٦٠ rolls over.
String _fmtClock(double hour) {
  final int totalMinutes = (hour.clamp(0, 23.999) * 60).round();
  final int h = totalMinutes ~/ 60;
  final int m = totalMinutes % 60;
  return '${_arDigits(h)}:${_arDigits(m.toString().padLeft(2, '0'))}';
}

/// «٧:٠٠» from an hour/minute pair.
String _fmtTime(int hour, int minute) =>
    '${_arDigits(hour)}:${_arDigits(minute.toString().padLeft(2, '0'))}';

/// Basis points as a percent with two decimals: ٣٣٣٣ → «٣٣٫٣٣٪»,
/// ١٠٠٠٠ → «١٠٠٫٠٠٪». Exact, never rounded a second time.
String _fmtBasisPoints(int bp) {
  final int whole = bp ~/ 100;
  final int frac = bp % 100;
  return '${_arDigits(whole)}٫${_arDigits(frac.toString().padLeft(2, '0'))}٪';
}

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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV48');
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
// 1. Scene transition curve — smooth ramps between day scenes
// ---------------------------------------------------------------------------

/// One point of [SukoonSceneTransitionCurveV48]: at [hour] (٠–٢٣) the
/// home enters the scene named [label] («نوم» / «صباح» / «عمل» /
/// «سهرة») at [temp] Celsius (edited in ٠٫٥ steps between ١٦ and ٣٠).
class SukoonScenePointV48 {
  const SukoonScenePointV48({
    required this.hour,
    required this.temp,
    required this.label,
  });

  final int hour;
  final double temp;
  final String label;

  SukoonScenePointV48 copyWith({int? hour, double? temp, String? label}) =>
      SukoonScenePointV48(
        hour: hour ?? this.hour,
        temp: temp ?? this.temp,
        label: label ?? this.label,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonScenePointV48 &&
      other.hour == hour &&
      other.temp == temp &&
      other.label == label;

  @override
  int get hashCode => Object.hash(hour, temp, label);

  @override
  String toString() =>
      'SukoonScenePointV48(hour: $hour, temp: $temp, label: $label)';
}

/// A 24-hour scene curve with smooth transitions between scenes.
///
/// The strip draws the day as straight segments between the scene
/// points — solid sage fill under one sage stroke, never a gradient —
/// so the drawn curve is exactly the linear interpolation the readout
/// reports: at [currentHour] the gold seed rides the segment and the
/// readout («الآن ١٠:٣٠ — ٢٣٫٠°») is the temperature interpolated
/// linearly between the neighbouring points (holding the end points'
/// temperatures outside their span; see [interpolatedTempAt]).
///
/// The transition control under the strip picks how long the home
/// takes to ramp into each scene — ٠ / ١٥ / ٣٠ / ٦٠ minutes, 48px
/// segmented buttons firing [onTransitionChanged]. The ramp-in window
/// before every scene point is shaded as a solid sage-tint band (one
/// flat tone, no gradient), so a longer transition is visibly a wider
/// band; ٠ minutes means the scene switches on the hour with no band.
///
/// Editing, locked to the dominant axis once the drag passes a few
/// pixels (hour ٠ at the reading start, so the day flows
/// right-to-left in RTL): tap a point to select it; vertical drag
/// rewrites its temperature (snap ٠٫٥°, clamp ١٦–٣٠°); horizontal
/// drag moves its hour (snap ١, clamp ٠–٢٣), stopping strictly
/// between its neighbours — points never cross and never share an
/// hour. Every edit fires [onChanged] with the full list sorted by
/// hour. Keyboard, when focused: up/down adjust temperature,
/// left/right move the hour (left is later in RTL). Semantics expose
/// the strip as one slider for the selected point's temperature.
class SukoonSceneTransitionCurveV48 extends StatefulWidget {
  const SukoonSceneTransitionCurveV48({
    super.key,
    required this.points,
    required this.onChanged,
    required this.transitionMinutes,
    required this.onTransitionChanged,
    this.currentHour = 14,
    this.dark = false,
  });

  /// The scene points, sorted by hour; echoed back sorted through
  /// [onChanged] on every edit.
  final List<SukoonScenePointV48> points;

  /// Fires with the full new list whenever a point changes.
  final ValueChanged<List<SukoonScenePointV48>> onChanged;

  /// Ramp-in duration before each scene, in minutes. The segmented
  /// control offers [transitionOptions]; other values simply show no
  /// segment selected and still shade their band.
  final int transitionMinutes;

  /// Fires with the picked duration from [transitionOptions].
  final ValueChanged<int> onTransitionChanged;

  /// Fractional hour carrying the gold seed and the interpolated
  /// readout (١٠٫٥ is ١٠:٣٠).
  final double currentHour;
  final bool dark;

  /// Durations offered by the segmented control, in minutes.
  static const List<int> transitionOptions = <int>[0, 15, 30, 60];

  /// The temperature at [hour] interpolated linearly between the
  /// neighbouring scene points: before the first point and after the
  /// last it holds that point's temperature, exactly on a point it is
  /// that point's temperature, and midway between two points it is
  /// their exact mean. An empty [points] list reads ٠.
  static double interpolatedTempAt(
    List<SukoonScenePointV48> points,
    double hour,
  ) {
    if (points.isEmpty) return 0;
    final List<SukoonScenePointV48> sorted = List<SukoonScenePointV48>.of(
      points,
    )..sort((a, b) => a.hour.compareTo(b.hour));
    if (hour <= sorted.first.hour) return sorted.first.temp;
    if (hour >= sorted.last.hour) return sorted.last.temp;
    for (int i = 1; i < sorted.length; i++) {
      if (hour <= sorted[i].hour) {
        final SukoonScenePointV48 a = sorted[i - 1];
        final SukoonScenePointV48 b = sorted[i];
        if (b.hour == a.hour) return b.temp;
        final double t = (hour - a.hour) / (b.hour - a.hour);
        return a.temp + (b.temp - a.temp) * t;
      }
    }
    return sorted.last.temp;
  }

  @override
  State<SukoonSceneTransitionCurveV48> createState() =>
      _SukoonSceneTransitionCurveV48State();
}

class _SukoonSceneTransitionCurveV48State
    extends State<SukoonSceneTransitionCurveV48> {
  static const double _minTemp = 16;
  static const double _maxTemp = 30;
  static const double _stripHeight = 184;
  static const double _plotTop = 44;
  static const double _plotBottom = 164;

  late List<SukoonScenePointV48> _points = _sorted(widget.points);
  late int _selectedIndex = _nearestIndex(widget.currentHour.round());
  late int _transitionMinutes = widget.transitionMinutes;
  final FocusNode _focus = FocusNode(
    debugLabel: 'SukoonSceneTransitionCurveV48',
  );

  // Drag bookkeeping: mode locks to the dominant axis past ٨px.
  Offset? _dragStart;
  int _dragIndex = 0;
  double _dragStartTemp = 0;
  int _dragStartHour = 0;
  int _dragMode = 0; // 0 undecided, 1 vertical (temp), 2 horizontal (hour)

  static List<SukoonScenePointV48> _sorted(List<SukoonScenePointV48> points) =>
      List<SukoonScenePointV48>.of(points)
        ..sort((a, b) => a.hour.compareTo(b.hour));

  static bool _samePoints(
    List<SukoonScenePointV48> a,
    List<SukoonScenePointV48> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonSceneTransitionCurveV48 old) {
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

  SukoonScenePointV48? get _selected => _points.isEmpty
      ? null
      : _points[_selectedIndex.clamp(0, _points.length - 1)];

  double get _tempScale => (_plotBottom - _plotTop) / (_maxTemp - _minTemp);

  double _xOf(double hour, double width, bool rtl) {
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
      final double d = (dx - _xOf(_points[i].hour.toDouble(), width, rtl))
          .abs();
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
  void _emitPoint(int index, SukoonScenePointV48 next) {
    if (index < 0 || index >= _points.length) return;
    if (_points[index] == next) return;
    setState(() {
      _points = List<SukoonScenePointV48>.of(_points);
      _points[index] = next;
      _points = _sorted(_points);
      _selectedIndex = _points.indexOf(next);
    });
    HapticFeedback.selectionClick();
    widget.onChanged(List<SukoonScenePointV48>.unmodifiable(_points));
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

  void _stepTemp(int direction) {
    final SukoonScenePointV48? point = _selected;
    if (point == null) return;
    _setTemp(_selectedIndex, point.temp + direction * 0.5);
  }

  void _stepHour(int direction) {
    final SukoonScenePointV48? point = _selected;
    if (point == null) return;
    _setHour(_selectedIndex, point.hour + direction);
  }

  void _pickTransition(int minutes) {
    if (minutes == _transitionMinutes) return;
    setState(() => _transitionMinutes = minutes);
    HapticFeedback.selectionClick();
    widget.onTransitionChanged(minutes);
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

  String get _readout {
    if (_points.isEmpty) return 'الآن ${_fmtClock(widget.currentHour)}';
    final double temp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      _points,
      widget.currentHour,
    );
    return 'الآن ${_fmtClock(widget.currentHour)} — ${_fmtTemp(temp)}°';
  }

  String get _summary {
    final SukoonScenePointV48? selected = _selected;
    if (selected == null) return 'منحنى انتقال المشاهد فارغ';
    final String transition = _transitionMinutes == 0
        ? 'انتقال فوري على الساعة'
        : 'انتقال خلال ${_arDigits(_transitionMinutes)} دقيقة';
    return '${selected.label} عند الساعة ${_arDigits(selected.hour)} — '
        '${_fmtTemp(selected.temp)}° · $transition · $_readout';
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonScenePointV48? selected = _selected;
    final String selectedLabel = selected == null
        ? 'لا نقطة محددة'
        : 'المحدد: ${selected.label} — الساعة '
              '${_arDigits(selected.hour)} — ${_fmtTemp(selected.temp)}°';

    Widget transitionSegment(int minutes) {
      final bool active = minutes == _transitionMinutes;
      return Expanded(
        child: _SeedButton(
          buttonKey: ValueKey<String>('scene-transition-$minutes-v48'),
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
      key: const ValueKey<String>('scene-transition-curve-v48'),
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
                key: const ValueKey<String>('scene-transition-readout-v48'),
                _readout,
                maxLines: 1,
                style: SukoonTypeScaleV26.caption(p.accent)
                    .copyWith(fontWeight: FontWeight.w800, height: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            key: const ValueKey<String>('scene-transition-label-v48'),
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
                  label: 'انتقالات مشاهد اليوم، $selectedLabel، $_summary',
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
                          'scene-transition-strip-v48',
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
                                  'scene-transition-canvas-v48',
                                ),
                                size: Size(w, _stripHeight),
                                painter: _SceneTransitionPainter(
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
                              // Scene label + hour over each seed marker.
                              for (int i = 0; i < _points.length; i++)
                                Positioned(
                                  left:
                                      (_xOf(
                                                _points[i].hour.toDouble(),
                                                w,
                                                rtl,
                                              ) -
                                              36)
                                          .clamp(0, math.max(0, w - 72)),
                                  top: math.max(
                                    0,
                                    _yOf(_points[i].temp) -
                                        38 -
                                        // Stagger labels of close
                                        // neighbours so names never collide.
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
                i < SukoonSceneTransitionCurveV48.transitionOptions.length;
                i++
              ) ...<Widget>[
                if (i > 0) const SizedBox(width: 8),
                transitionSegment(
                  SukoonSceneTransitionCurveV48.transitionOptions[i],
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            label: _summary,
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>('scene-transition-summary-v48'),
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

/// The transition curve on a fixed ١٦–٣٠ axis: a solid sage-tint band
/// over each scene's ramp-in window (from [transitionMinutes] before
/// its hour up to the hour itself), straight segments between points
/// with solid sage fill under one sage stroke, a seed marker per
/// point (ringed when selected), and the gold seed at the current
/// hour on the interpolated temperature. Solid colours only — the
/// band is one flat tint, never a gradient; no glow anywhere.
class _SceneTransitionPainter extends CustomPainter {
  const _SceneTransitionPainter({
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

  final List<SukoonScenePointV48> points;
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
    final double f = _clamp01(hour.clamp(0, 23) / 23);
    return rtl ? width * (1 - f) : width * f;
  }

  Offset _at(double hour, double temp, Size size) {
    const double top = _SukoonSceneTransitionCurveV48State._plotTop;
    const double bottom = _SukoonSceneTransitionCurveV48State._plotBottom;
    final double t = _clamp01(
      (temp - _SukoonSceneTransitionCurveV48State._minTemp) /
          (_SukoonSceneTransitionCurveV48State._maxTemp -
              _SukoonSceneTransitionCurveV48State._minTemp),
    );
    return Offset(_x(hour, size.width), bottom - t * (bottom - top));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double top = _SukoonSceneTransitionCurveV48State._plotTop;
    const double baseline = _SukoonSceneTransitionCurveV48State._plotBottom;
    // Transition bands first, under everything: one solid tint rect
    // per ramp-in window. Zero minutes draws no band at all.
    if (transitionMinutes > 0) {
      final double windowHours = transitionMinutes / 60;
      final Paint bandPaint = Paint()..color = band;
      for (final SukoonScenePointV48 point in points) {
        final double x0 = _x(point.hour - windowHours, size.width);
        final double x1 = _x(point.hour.toDouble(), size.width);
        canvas.drawRect(
          Rect.fromLTRB(math.min(x0, x1), top - 16, math.max(x0, x1), baseline),
          bandPaint,
        );
      }
    }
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
      for (final SukoonScenePointV48 point in points)
        _at(point.hour.toDouble(), point.temp, size),
    ];

    if (offsets.length == 1) {
      canvas.drawPath(_seedPath(offsets.first, 13), Paint()..color = line);
    } else {
      // Straight segments: the drawn curve is the linear
      // interpolation the readout reports, nothing smoothed away.
      final Path fillPath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        fillPath.lineTo(offsets[i].dx, offsets[i].dy);
      }
      fillPath
        ..lineTo(offsets.last.dx, baseline)
        ..lineTo(offsets.first.dx, baseline)
        ..close();
      canvas.drawPath(fillPath, Paint()..color = fill);
      final Path linePath = Path()..moveTo(offsets.first.dx, offsets.first.dy);
      for (int i = 1; i < offsets.length; i++) {
        linePath.lineTo(offsets[i].dx, offsets[i].dy);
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

    // Current hour: hairline plus the gold seed on the interpolated
    // temperature there.
    final double markerX = _x(currentHour, size.width);
    canvas.drawLine(
      Offset(markerX, 4),
      Offset(markerX, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1.5,
    );
    final double markerTemp = SukoonSceneTransitionCurveV48.interpolatedTempAt(
      points,
      currentHour,
    );
    canvas.drawPath(
      _seedPath(_at(currentHour, markerTemp, size), 13),
      Paint()..color = seed,
    );
  }

  @override
  bool shouldRepaint(_SceneTransitionPainter old) =>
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
      !_SukoonSceneTransitionCurveV48State._samePoints(old.points, points);
}

// ---------------------------------------------------------------------------
// 2. Range compare sheet — four periods, draft range, exact shares
// ---------------------------------------------------------------------------

/// One period in [SukoonRangeCompareSheetV48]: a [label] («الحالية»)
/// and its raw [samples], bucketed into a distribution curve, counted
/// against the selected range, and given a share of the in-range
/// total in the compare sheet.
class SukoonPeriodDataV48 {
  const SukoonPeriodDataV48({required this.label, required this.samples});

  final String label;
  final List<double> samples;

  SukoonPeriodDataV48 copyWith({String? label, List<double>? samples}) =>
      SukoonPeriodDataV48(
        label: label ?? this.label,
        samples: samples ?? this.samples,
      );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonPeriodDataV48 || other.label != label) return false;
    if (other.samples.length != samples.length) return false;
    for (int i = 0; i < samples.length; i++) {
      if (other.samples[i] != samples[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(label, Object.hashAll(samples));

  @override
  String toString() => 'SukoonPeriodDataV48($label, ${samples.length} samples)';
}

/// A dual-seed range slider comparing up to four [periods] over the
/// same [min]–[max] axis, with a compare sheet for the exact numbers.
///
/// On the surface: the first period (the current one) is a solid sage
/// fill — pale under the whole curve, deeper under the selected span
/// — the second a solid sage outline, the third a dashed outline, the
/// fourth a dotted outline, so the four shapes stay separable in one
/// sage with no extra accent. One legend row per period carries its
/// swatch, label and live in-range count («داخل النطاق ٩ من ١٢»). The
/// two seed thumbs cannot cross: one step of daylight always remains
/// and the stationary twin is never dragged along. RTL is honoured in
/// the curves, the fill, gesture math and keyboard arrows — the start
/// seed sits at the right in RTL. Each seed is its own semantics
/// slider («البداية» / «النهاية») with increase/decrease actions.
///
/// The «قارن الفترات» button opens the compare sheet (the functional-
/// glass surface, rendered solid): a draft copy of the range with its
/// own dual-seed track, and a table with one row per period — label,
/// in-range count, and that count's share of the in-range total
/// across all periods. Shares are basis points from
/// [sharesBasisPoints] and always sum to exactly ١٠٠٠٠ (١٠٠٫٠٠٪)
/// whenever anything is in range. Editing the draft updates the table
/// live but touches nothing outside the sheet: «تأكيد» applies the
/// draft through [onChanged] and closes, «إلغاء» (or dismissing the
/// sheet) discards it. [unitLabel], when given, follows the range
/// text («٢٠ – ٨٠ درجة»).
class SukoonRangeCompareSheetV48 extends StatefulWidget {
  const SukoonRangeCompareSheetV48({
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
  /// drawn or counted.
  final List<SukoonPeriodDataV48> periods;

  /// Fires when the surface seeds move and when the sheet's draft is
  /// confirmed. Never fires for a discarded draft.
  final ValueChanged<RangeValues> onChanged;

  /// Axis ends every distribution is drawn across.
  final double min;
  final double max;

  /// Optional unit after the range text («درجة», «٪», …).
  final String unitLabel;
  final bool dark;

  /// Each count's share of the total, in basis points (١٠٠٠٠ =
  /// ١٠٠٫٠٠٪), by the largest-remainder method: every share is floored
  /// and the leftover points go one each to the largest fractional
  /// remainders (earlier index wins a tie), so the shares sum to
  /// exactly ١٠٠٠٠ whenever the total is positive. A zero total gives
  /// all-zero shares — there is nothing to share out.
  static List<int> sharesBasisPoints(List<int> counts) {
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

  @override
  State<SukoonRangeCompareSheetV48> createState() =>
      _SukoonRangeCompareSheetV48State();
}

class _SukoonRangeCompareSheetV48State
    extends State<SukoonRangeCompareSheetV48> {
  late double _start;
  late double _end;

  List<SukoonPeriodDataV48> get _periods => widget.periods.length <= 4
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
  void didUpdateWidget(SukoonRangeCompareSheetV48 old) {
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

  /// Keyboard step and minimum daylight between the seeds.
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

  int _countInRange(List<double> samples, double start, double end) =>
      samples.where((double v) => v >= start && v <= end).length;

  String _countText(SukoonPeriodDataV48 period, double start, double end) =>
      'داخل النطاق ${_arDigits(_countInRange(period.samples, start, end))} '
      'من ${_arDigits(period.samples.length)}';

  /// Apply a new span. When one seed is moving ([seed] 0 or 1) it
  /// stops one step short of its stationary twin — the twin never
  /// gets dragged along, so the seeds cannot cross.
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

  /// Open the compare sheet with a draft copy of the range. Only a
  /// confirmed draft reaches [_emit]; cancel and dismissal discard.
  Future<void> _openCompareSheet() async {
    HapticFeedback.selectionClick();
    final RangeValues? confirmed = await showModalBottomSheet<RangeValues>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0x00000000),
      builder: (BuildContext sheetContext) => _RangeCompareSheetBody(
        initial: RangeValues(_start, _end),
        periods: _periods,
        min: widget.min,
        max: widget.max,
        step: _step,
        unitLabel: widget.unitLabel,
        dark: widget.dark,
        clampSpan: _clampedSpan,
        countInRange: _countInRange,
      ),
    );
    if (confirmed != null && mounted) {
      _emit(confirmed.start, confirmed.end);
    }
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
    final List<SukoonPeriodDataV48> periods = _periods;
    final String rangeText = _rangeText(_start, _end);
    final String countsSummary = <String>[
      for (final SukoonPeriodDataV48 period in periods)
        '${period.label}: ${_countText(period, _start, _end)}',
    ].join(' · ');

    return Column(
      key: const ValueKey<String>('range-compare-sheet-v48'),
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
                key: const ValueKey<String>('range-compare-curve-v48'),
                size: const Size(double.infinity, 104),
                painter: _CompareSheetPainter(
                  periods: <List<int>>[
                    for (final SukoonPeriodDataV48 period in periods)
                      _buckets(period.samples),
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
        _RangeTrackV48(
          trackKey: const ValueKey<String>('range-compare-track-v48'),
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
                    key: ValueKey<String>('range-compare-count-v48-$i'),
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
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v48'),
          label: 'قارن الفترات',
          semanticLabel: 'فتح ورقة مقارنة الفترات بالحصص الدقيقة',
          background: p.buttonBackground,
          foreground: p.buttonForeground,
          dark: widget.dark,
          onTap: _openCompareSheet,
        ),
      ],
    );
  }
}

/// The dual-seed track shared by the compare surface and its sheet:
/// a 56px-tall strip (48px+ target), sage span between two seed
/// thumbs that stop one step short of each other, each seed its own
/// semantics slider with keyboard arrows (left increases in RTL).
class _RangeTrackV48 extends StatefulWidget {
  const _RangeTrackV48({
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

  /// Seed ٠ is the start, ١ the end; [raw] is the unclamped value —
  /// the owner clamps and keeps the seeds apart.
  final void Function(int seed, double raw) onMoveSeed;

  @override
  State<_RangeTrackV48> createState() => _RangeTrackV48State();
}

class _RangeTrackV48State extends State<_RangeTrackV48> {
  /// 0 = start seed, 1 = end seed; the one last grabbed / focused.
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV48');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV48');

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

/// The compare sheet's body: draft range, live counts/shares table,
/// confirm applies (pops with the draft), cancel discards (pops
/// empty). The draft lives only here until confirmed.
class _RangeCompareSheetBody extends StatefulWidget {
  const _RangeCompareSheetBody({
    required this.initial,
    required this.periods,
    required this.min,
    required this.max,
    required this.step,
    required this.unitLabel,
    required this.dark,
    required this.clampSpan,
    required this.countInRange,
  });

  final RangeValues initial;
  final List<SukoonPeriodDataV48> periods;
  final double min;
  final double max;
  final double step;
  final String unitLabel;
  final bool dark;
  final (double, double) Function(double start, double end, {int? seed})
  clampSpan;
  final int Function(List<double> samples, double start, double end)
  countInRange;

  @override
  State<_RangeCompareSheetBody> createState() => _RangeCompareSheetBodyState();
}

class _RangeCompareSheetBodyState extends State<_RangeCompareSheetBody> {
  late double _draftStart = widget.initial.start;
  late double _draftEnd = widget.initial.end;

  void _moveDraftSeed(int seed, double raw) {
    final (double start, double end) = seed == 0
        ? widget.clampSpan(raw, _draftEnd, seed: 0)
        : widget.clampSpan(_draftStart, raw, seed: 1);
    if (start == _draftStart && end == _draftEnd) return;
    setState(() {
      _draftStart = start;
      _draftEnd = end;
    });
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final List<int> counts = <int>[
      for (final SukoonPeriodDataV48 period in widget.periods)
        widget.countInRange(period.samples, _draftStart, _draftEnd),
    ];
    final List<int> shares = SukoonRangeCompareSheetV48.sharesBasisPoints(
      counts,
    );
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

    return Container(
      key: const ValueKey<String>('range-compare-sheet-body-v48'),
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
                      'مقارنة الفترات',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SukoonTypeScaleV26.title(p.ink),
                    ),
                  ),
                  Text(
                    key: const ValueKey<String>(
                      'range-compare-sheet-draft-v48',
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
                'حرّك النطاق المسودة ثم أكّد للتطبيق أو ألغِ للتجاهل',
                style: SukoonTypeScaleV26.body(p.muted),
              ),
              _RangeTrackV48(
                trackKey: const ValueKey<String>(
                  'range-compare-sheet-track-v48',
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
                      '${_arDigits(widget.periods[i].samples.length)}، '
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
                            '${_arDigits(widget.periods[i].samples.length)}',
                            cellKey: ValueKey<String>(
                              'range-compare-sheet-count-v48-$i',
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 84,
                          child: tableCell(
                            _fmtBasisPoints(shares[i]),
                            cellKey: ValueKey<String>(
                              'range-compare-share-v48-$i',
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
                        'range-compare-sheet-total-count-v48',
                      ),
                      strong: true,
                    ),
                  ),
                  SizedBox(
                    width: 84,
                    child: tableCell(
                      _fmtBasisPoints(totalShare),
                      cellKey: const ValueKey<String>(
                        'range-compare-sheet-total-share-v48',
                      ),
                      strong: true,
                      align: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _SeedButton(
                      buttonKey: const ValueKey<String>(
                        'range-compare-sheet-confirm-v48',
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
                        'range-compare-sheet-cancel-v48',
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

/// Four distribution curves in one sage: period ٠ solid fill (pale
/// everywhere, deeper inside the selected span), ١ solid outline,
/// ٢ dashed outline, ٣ dotted outline. Solid colours only.
class _CompareSheetPainter extends CustomPainter {
  const _CompareSheetPainter({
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

    // Period ٠: pale fill everywhere, deeper fill clipped to the span.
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

    // Periods ١–٣: solid, dashed, dotted outlines in fading sage.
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
  bool shouldRepaint(_CompareSheetPainter old) {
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
// 3. Room climate schedule — per-room schedule chips on the climate map
// ---------------------------------------------------------------------------

/// One scheduled moment in a room's day: at [hour]:[minute] the room's
/// climate applies, while [enabled] is on. Toggled by its chip in
/// [SukoonRoomClimateScheduleV48]; [id] is stable per room.
class SukoonScheduleSlotV48 {
  const SukoonScheduleSlotV48({
    required this.id,
    required this.hour,
    this.minute = 0,
    this.enabled = false,
  });

  final String id;
  final int hour;
  final int minute;
  final bool enabled;

  /// «٧:٠٠» — Arabic-Indic clock text for chips and semantics.
  String get timeLabel => _fmtTime(hour, minute);

  SukoonScheduleSlotV48 copyWith({
    String? id,
    int? hour,
    int? minute,
    bool? enabled,
  }) => SukoonScheduleSlotV48(
    id: id ?? this.id,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleSlotV48 &&
      other.id == id &&
      other.hour == hour &&
      other.minute == minute &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(id, hour, minute, enabled);

  @override
  String toString() =>
      'SukoonScheduleSlotV48($id, $hour:$minute, enabled: $enabled)';
}

/// One room in [SukoonRoomClimateScheduleV48]: [light], [warmth] and
/// [sound] are fractions (٠–١, edited in ٠٫٠٥ steps), [temp] is
/// Celsius (١٦–٣٠, edited in ٠٫٥ steps), and [schedules] is the
/// room's own list of toggleable times — each room keeps its own, so
/// toggling one room's ٧:٠٠ never touches another's.
class SukoonRoomClimateV48 {
  const SukoonRoomClimateV48({
    required this.id,
    required this.name,
    required this.light,
    required this.warmth,
    required this.sound,
    required this.temp,
    this.schedules = const <SukoonScheduleSlotV48>[],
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

  /// This room's schedule slots, in day order.
  final List<SukoonScheduleSlotV48> schedules;

  /// How many of this room's slots are enabled.
  int get enabledSchedules =>
      schedules.where((SukoonScheduleSlotV48 s) => s.enabled).length;

  SukoonRoomClimateV48 copyWith({
    String? id,
    String? name,
    double? light,
    double? warmth,
    double? sound,
    double? temp,
    List<SukoonScheduleSlotV48>? schedules,
  }) => SukoonRoomClimateV48(
    id: id ?? this.id,
    name: name ?? this.name,
    light: light ?? this.light,
    warmth: warmth ?? this.warmth,
    sound: sound ?? this.sound,
    temp: temp ?? this.temp,
    schedules: schedules ?? this.schedules,
  );

  @override
  bool operator ==(Object other) {
    if (other is! SukoonRoomClimateV48 ||
        other.id != id ||
        other.name != name ||
        other.light != light ||
        other.warmth != warmth ||
        other.sound != sound ||
        other.temp != temp ||
        other.schedules.length != schedules.length) {
      return false;
    }
    for (int i = 0; i < schedules.length; i++) {
      if (other.schedules[i] != schedules[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    light,
    warmth,
    sound,
    temp,
    Object.hashAll(schedules),
  );

  @override
  String toString() =>
      'SukoonRoomClimateV48($id, $name, light: $light, warmth: $warmth, '
      'sound: $sound, temp: $temp, schedules: ${schedules.length})';
}

/// A floor-plan map of [rooms] that is also the climate control and
/// the schedule editor.
///
/// The map: petal cells in a two-column grid (reading-start room
/// first, so RTL lays the plan out right-to-left), each carrying its
/// name, its temperature and sound percent, its enabled-schedule
/// count, and one lamp dot whose size and tone follow light and
/// warmth — a brighter room is a bigger, deeper dot, never a glow.
/// Tapping a room (the whole cell, well over 48px) selects it: the
/// sage wall thickens, the gold seed marks its corner, and [onSelect]
/// reports the room id.
///
/// Direct control from the map, locked to the dominant axis: a
/// vertical drag inside a room adjusts its light (up is brighter), a
/// horizontal drag adjusts its warmth (toward the reading end is
/// warmer — leftward in RTL); both clamp ٠–١ and snap ٠٫٠٥, firing
/// [onRoomChanged] with the room id and the whole updated room.
/// Dragging inside another room selects it first, then adjusts it.
///
/// Under the map, the selected room's schedule: one 48px chip per
/// slot («٧:٠٠ · مفعّل» filled sage, «٢٢:٠٠ · معطّل» quiet) toggling
/// that slot's [SukoonScheduleSlotV48.enabled] for this room only,
/// then «صوت ±» / «حرارة ±» steppers (٠٫٠٥ / ٠٫٥°) for the selected
/// room. The summary line counts enabled schedules across every room
/// («الجداول المفعّلة: ٣ من ٨») beside the selected room's climate.
/// Each room is its own semantics button with its full climate and
/// schedule count in the label; keyboard focus takes Enter/Space to
/// select and arrows to adjust the focused room (up/down light,
/// left/right warmth, RTL-aware). An empty plan rests calmly with
/// the steppers disabled.
class SukoonRoomClimateScheduleV48 extends StatefulWidget {
  const SukoonRoomClimateScheduleV48({
    super.key,
    required this.rooms,
    required this.selectedId,
    required this.onSelect,
    required this.onRoomChanged,
    this.dark = false,
  });

  final List<SukoonRoomClimateV48> rooms;
  final String selectedId;

  /// Fires with the id of the room that became selected.
  final ValueChanged<String> onSelect;

  /// Fires with the room id and the whole updated room on every drag
  /// move, stepper tap and schedule-chip toggle.
  final void Function(String id, SukoonRoomClimateV48 room) onRoomChanged;
  final bool dark;

  @override
  State<SukoonRoomClimateScheduleV48> createState() =>
      _SukoonRoomClimateScheduleV48State();
}

class _SukoonRoomClimateScheduleV48State
    extends State<SukoonRoomClimateScheduleV48> {
  static const double _step = 0.05;
  static const double _tempStep = 0.5;
  static const double _minTemp = 16;
  static const double _maxTemp = 30;

  /// ١٢٠px of drag crosses the full ٠–١ range.
  static const double _dragRangePx = 120;

  late List<SukoonRoomClimateV48> _rooms = List<SukoonRoomClimateV48>.of(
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
    List<SukoonRoomClimateV48> a,
    List<SukoonRoomClimateV48> b,
  ) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void didUpdateWidget(SukoonRoomClimateScheduleV48 old) {
    super.didUpdateWidget(old);
    if (!_sameRooms(widget.rooms, old.rooms)) {
      _rooms = List<SukoonRoomClimateV48>.of(widget.rooms);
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
    () => FocusNode(debugLabel: 'SukoonRoomClimateScheduleV48-$id'),
  );

  SukoonRoomClimateV48? get _selected {
    for (final SukoonRoomClimateV48 room in _rooms) {
      if (room.id == _selectedId) return room;
    }
    return _rooms.isEmpty ? null : _rooms.first;
  }

  int get _enabledTotal => _rooms.fold(
    0,
    (int sum, SukoonRoomClimateV48 room) => sum + room.enabledSchedules,
  );

  int get _slotsTotal => _rooms.fold(
    0,
    (int sum, SukoonRoomClimateV48 room) => sum + room.schedules.length,
  );

  String _pct(double v) => '${_arDigits((_clamp01(v) * 100).round())}٪';

  void _pick(SukoonRoomClimateV48 room) {
    _focusFor(room.id).requestFocus();
    if (room.id == _selectedId) return;
    setState(() => _selectedId = room.id);
    HapticFeedback.selectionClick();
    widget.onSelect(room.id);
  }

  /// Apply a whole updated room: fractions clamp ٠–١ and snap ٠٫٠٥,
  /// temperature clamps ١٦–٣٠ and snaps ٠٫٥, schedules ride along
  /// untouched unless the caller replaced them; the cell updates in
  /// the same frame and [onRoomChanged] reports id + room. Quiet when
  /// nothing changed.
  void _apply(String id, SukoonRoomClimateV48 raw) {
    final SukoonRoomClimateV48 next = raw.copyWith(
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
      _rooms = List<SukoonRoomClimateV48>.of(_rooms);
      _rooms[index] = next;
    });
    HapticFeedback.selectionClick();
    widget.onRoomChanged(id, next);
  }

  void _stepSelected({double sound = 0, double temp = 0}) {
    final SukoonRoomClimateV48? room = _selected;
    if (room == null) return;
    _apply(
      room.id,
      room.copyWith(sound: room.sound + sound, temp: room.temp + temp),
    );
  }

  /// Toggle one schedule slot of the selected room — this room only;
  /// every other room's slots keep their state.
  void _toggleSlot(SukoonScheduleSlotV48 slot) {
    final SukoonRoomClimateV48? room = _selected;
    if (room == null) return;
    _apply(
      room.id,
      room.copyWith(
        schedules: <SukoonScheduleSlotV48>[
          for (final SukoonScheduleSlotV48 s in room.schedules)
            s.id == slot.id ? s.copyWith(enabled: !s.enabled) : s,
        ],
      ),
    );
  }

  KeyEventResult _onRoomKey(
    SukoonRoomClimateV48 room,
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

  Widget _roomCell(SukoonV28Palette p, SukoonRoomClimateV48 room, int index) {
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
          'حرارة ${_fmtTemp(room.temp)}°، جداول مفعّلة '
          '${_arDigits(room.enabledSchedules)} من '
          '${_arDigits(room.schedules.length)}',
      hint: 'اسحب عموديًا للنور وأفقيًا للدفء',
      onTap: () => _pick(room),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(room.id),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(room, node, event),
          child: GestureDetector(
            key: ValueKey<String>('room-schedule-${room.id}'),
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
              // Read the live room so sound/temp/schedules survive.
              final SukoonRoomClimateV48 live = _rooms.firstWhere(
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
                      painter: _RoomScheduleCellPainter(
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
                          '${_fmtTemp(room.temp)}° · صوت ${_pct(room.sound)} · جداول '
                          '${_arDigits(room.enabledSchedules)}/'
                          '${_arDigits(room.schedules.length)}',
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

  Widget _scheduleChip(
    SukoonV28Palette p,
    SukoonRoomClimateV48 room,
    SukoonScheduleSlotV48 slot,
  ) {
    return _SeedButton(
      buttonKey: ValueKey<String>(
        'room-schedule-chip-v48-${room.id}-${slot.id}',
      ),
      label: '${slot.timeLabel} · ${slot.enabled ? 'مفعّل' : 'معطّل'}',
      semanticLabel:
          'جدول ${room.name} ${slot.timeLabel}، '
          '${slot.enabled ? 'مفعّل، اضغط للتعطيل' : 'معطّل، اضغط للتفعيل'}',
      background: slot.enabled ? p.buttonBackground : p.surface,
      foreground: slot.enabled ? p.buttonForeground : p.muted,
      borderColor: slot.enabled ? p.buttonBackground : p.hairline,
      dark: widget.dark,
      minWidth: 104,
      onTap: () => _toggleSlot(slot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonRoomClimateV48? selected = _selected;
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
              'حرارة ${_fmtTemp(selected.temp)}° · '
              'الجداول المفعّلة: ${_arDigits(_enabledTotal)} من '
              '${_arDigits(_slotsTotal)}';

    return Column(
      key: const ValueKey<String>('room-climate-schedule-v48'),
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
              key: const ValueKey<String>('room-schedule-summary-v48'),
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (selected != null) ...<Widget>[
          Text(
            'جداول ${selected.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted)
                .copyWith(fontWeight: FontWeight.w700, height: 1.5),
          ),
          const SizedBox(height: 6),
          if (selected.schedules.isEmpty)
            Text(
              'لا جداول لهذه الغرفة بعد',
              style: SukoonTypeScaleV26.body(p.muted),
            )
          else if (selected.schedules.length <= 3)
            Row(
              children: <Widget>[
                for (int i = 0; i < selected.schedules.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _scheduleChip(p, selected, selected.schedules[i]),
                  ),
                ],
              ],
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonScheduleSlotV48 slot in selected.schedules)
                  SizedBox(width: 112, child: _scheduleChip(p, selected, slot)),
              ],
            ),
          const SizedBox(height: 8),
        ],
        Row(
          children: <Widget>[
            _stepper(
              p,
              keyName: 'room-schedule-sound-plus-v48',
              label: 'صوت +',
              semanticLabel: 'زيادة صوت الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(sound: _step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-schedule-sound-minus-v48',
              label: 'صوت −',
              semanticLabel: 'إنقاص صوت الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(sound: -_step),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-schedule-temp-plus-v48',
              label: 'حرارة +',
              semanticLabel: 'زيادة حرارة الغرفة المحددة',
              onTap: selected == null
                  ? null
                  : () => _stepSelected(temp: _tempStep),
            ),
            const SizedBox(width: 8),
            _stepper(
              p,
              keyName: 'room-schedule-temp-minus-v48',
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
class _RoomScheduleCellPainter extends CustomPainter {
  const _RoomScheduleCellPainter({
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
  bool shouldRepaint(_RoomScheduleCellPainter old) =>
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
// 4. Undo swipe preview — see the next action before you commit
// ---------------------------------------------------------------------------

/// One entry in [SukoonUndoSwipePreviewV48]: [title] is what happened
/// («حذف ٣ ملفات»), [undone] whether it has already been taken back.
/// Entries are chronological — the last entry in the list is the most
/// recent action.
class SukoonUndoEntryV48 {
  const SukoonUndoEntryV48({
    required this.id,
    required this.title,
    this.undone = false,
  });

  final String id;
  final String title;
  final bool undone;

  SukoonUndoEntryV48 copyWith({String? id, String? title, bool? undone}) =>
      SukoonUndoEntryV48(
        id: id ?? this.id,
        title: title ?? this.title,
        undone: undone ?? this.undone,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonUndoEntryV48 &&
      other.id == id &&
      other.title == title &&
      other.undone == undone;

  @override
  int get hashCode => Object.hash(id, title, undone);

  @override
  String toString() => 'SukoonUndoEntryV48($id, $title, undone: $undone)';
}

/// The undo island that shows its hand before it acts: ٩٢٪ of the
/// width, petal corner, gold seed, the last still-active action
/// («آخر إجراء: …») with the remaining undoable count, a mini history
/// of the last three entries (undone struck through and muted, most
/// recent first), and two 48px buttons — «تراجع» takes back the last
/// active entry, «إعادة» re-applies the most recent undone one, each
/// enabled only while its target exists.
///
/// Swipe with preview: dragging the island horizontally reveals,
/// while the finger is still down, exactly what releasing would do —
/// toward the reading end (leftward in RTL) «سيتراجع عن: …», toward
/// the reading start «سيعيد: …» — with «اسحب أكثر للتأكيد» below the
/// [commitThreshold] and «اترك للتأكيد» once past it. Releasing past
/// the threshold commits one step; releasing below it cancels and
/// nothing fires. The island leans with the drag and settles back on
/// release either way.
///
/// The island holds no history state of its own — only the transient
/// drag offset for the preview. [entries] is reflected exactly, so
/// the parent's list is the single source of truth and undo/redo sync
/// is the parent echoing the flipped [SukoonUndoEntryV48.undone]
/// back. An empty history — or one where everything is already
/// undone — rests calmly in Arabic, and a preview toward a side with
/// no target says so («لا إجراء للتراجع») instead of promising. The
/// island surface is the functional-glass exception rendered solid
/// near-black, like the v47 island.
class SukoonUndoSwipePreviewV48 extends StatefulWidget {
  const SukoonUndoSwipePreviewV48({
    super.key,
    required this.entries,
    required this.onUndo,
    required this.onRedo,
    this.dark = false,
  });

  /// Chronological history; the last entry is the most recent.
  final List<SukoonUndoEntryV48> entries;

  /// Fires with the id of the last active entry being undone.
  final ValueChanged<String> onUndo;

  /// Fires with the id of the most recent undone entry being redone.
  final ValueChanged<String> onRedo;
  final bool dark;

  /// Drag distance (logical px) at which releasing commits the
  /// previewed action; below it the swipe cancels.
  static const double commitThreshold = 64;

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  @override
  State<SukoonUndoSwipePreviewV48> createState() =>
      _SukoonUndoSwipePreviewV48State();
}

class _SukoonUndoSwipePreviewV48State extends State<SukoonUndoSwipePreviewV48> {
  /// Transient gesture state only — the history itself is the
  /// parent's list, never copied here.
  double _dragDx = 0;
  bool _dragging = false;

  SukoonUndoEntryV48? get _lastActive {
    SukoonUndoEntryV48? found;
    for (final SukoonUndoEntryV48 entry in widget.entries) {
      if (!entry.undone) found = entry;
    }
    return found;
  }

  SukoonUndoEntryV48? get _lastUndone {
    SukoonUndoEntryV48? found;
    for (final SukoonUndoEntryV48 entry in widget.entries) {
      if (entry.undone) found = entry;
    }
    return found;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _dragDx = (_dragDx + details.delta.dx).clamp(-160, 160);
    });
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() < SukoonUndoSwipePreviewV48.commitThreshold) return;
    // Toward the reading end undoes: leftward in RTL, rightward in
    // LTR. Toward the reading start redoes.
    final bool towardEnd = rtl ? dx < 0 : dx > 0;
    if (towardEnd) {
      final SukoonUndoEntryV48? target = _lastActive;
      if (target != null) {
        HapticFeedback.selectionClick();
        widget.onUndo(target.id);
      }
    } else {
      final SukoonUndoEntryV48? target = _lastUndone;
      if (target != null) {
        HapticFeedback.selectionClick();
        widget.onRedo(target.id);
      }
    }
  }

  void _onDragCancel() {
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonUndoEntryV48? lastActive = _lastActive;
    final SukoonUndoEntryV48? lastUndone = _lastUndone;
    final int remaining = widget.entries
        .where((SukoonUndoEntryV48 e) => !e.undone)
        .length;

    final String headline;
    final String subline;
    if (widget.entries.isEmpty) {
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
    final List<SukoonUndoEntryV48> mini = widget.entries.length <= 3
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 3).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    // The preview: what releasing now would do, named before release.
    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreviewV48.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() >= SukoonUndoSwipePreviewV48.commitThreshold;
    final String previewText;
    if (!showPreview) {
      previewText = '';
    } else if (towardEnd) {
      previewText = lastActive == null
          ? 'لا إجراء للتراجع'
          : 'سيتراجع عن: ${lastActive.title}';
    } else {
      previewText = lastUndone == null
          ? 'لا إجراء للإعادة'
          : 'سيعيد: ${lastUndone.title}';
    }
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
          child: GestureDetector(
            key: const ValueKey<String>('undo-swipe-preview-v48'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (DragStartDetails details) {
              setState(() {
                _dragging = true;
                _dragDx = 0;
              });
            },
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: (DragEndDetails details) => _onDragEnd(rtl),
            onHorizontalDragCancel: _onDragCancel,
            child: Transform.translate(
              // The island leans with the finger, at half distance,
              // and settles back when the drag ends.
              offset: Offset(_dragDx.clamp(-96, 96) * 0.5, 0),
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
                decoration: BoxDecoration(
                  color: p.island,
                  borderRadius: _petal(24),
                  border: Border.all(
                    color: showPreview && pastThreshold ? p.seed : quietBorder,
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
                                  'undo-swipe-headline-v48',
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
                                  'undo-swipe-subline-v48',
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
                      for (final SukoonUndoEntryV48 entry in mini)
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
                                    'undo-swipe-row-v48-${entry.id}',
                                  ),
                                  entry.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      SukoonTypeScaleV26.caption(
                                        entry.undone
                                            ? mutedOnIsland
                                            : p.onIsland,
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
                    if (showPreview)
                      Container(
                        key: const ValueKey<String>(
                          'undo-swipe-preview-strip-v48',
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
                                  'undo-swipe-preview-v48-text',
                                ),
                                previewText,
                                maxLines: 1,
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
                                'undo-swipe-preview-hint-v48',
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
                        'اسحب لمعاينة التراجع أو الإعادة',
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
                              'undo-swipe-undo-v48',
                            ),
                            label: 'تراجع',
                            semanticLabel: lastActive == null
                                ? 'تراجع، لا إجراء نشط'
                                : 'تراجع عن ${lastActive.title}',
                            background: p.buttonBackground,
                            foreground: p.buttonForeground,
                            dark: widget.dark,
                            onTap: lastActive == null
                                ? null
                                : () => widget.onUndo(lastActive.id),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SeedButton(
                            buttonKey: const ValueKey<String>(
                              'undo-swipe-redo-v48',
                            ),
                            label: 'إعادة',
                            semanticLabel: lastUndone == null
                                ? 'إعادة، لا إجراء متراجع عنه'
                                : 'إعادة ${lastUndone.title}',
                            background: quietButton,
                            foreground: p.onIsland,
                            borderColor: quietBorder,
                            dark: widget.dark,
                            onTap: lastUndone == null
                                ? null
                                : () => widget.onRedo(lastUndone.id),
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
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-9 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v48 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the undo island and the
/// compare sheet are the functional-glass surfaces), one sage accent
/// (the gold seed is a micro shape; the four range periods separate
/// by fill, solid, dashed and dotted outlines, not by extra accents),
/// every state present, smallest target 48, body line-height 1.8.
/// [passes] is the ship gate for a composition built from these
/// controls: exactly one accent, no glow, no gradient text, no emoji
/// icons, no target under 48 — and the audit itself must clear the
/// ≤ 5 gate.
abstract final class SukoonControlAuditV48 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'منحنى مشاهد بانتقالات ناعمة وقراءة مستوفاة',
    'نطاق مقارنة أربع فترات بورقة حصص دقيقة',
    'خريطة غرف مناخية بجداول لكل غرفة',
    'جزيرة تراجع بمعاينة السحب قبل التأكيد',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'الآن ١٠:٣٠ — ٢٣٫٠° وانتقال خلال ٣٠ دقيقة',
      'الحالية داخل النطاق ٨ من ١٢ وحصتها ٤٤٫٤٤٪',
      'المعيشة — نور ٨٠٪ والجداول المفعّلة ٣ من ٨',
      'سيتراجع عن: حذف ٣ ملفات — اترك للتأكيد',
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
    functionalGlassCount: 2,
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

  /// Live audit verdict for the gen-9 controls composition.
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
