// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v44 — controls, generation five.
///
/// Four compositions on top of the v43/v42 sets, same identity: the
/// triple climate dial over a schedule ledger whose rows toggle their
/// slot, a dual-seed range slider riding a distribution curve with a
/// precise-entry sheet, the quad switch driving a painted room map,
/// and a seed undo stack on the black island. Composition over
/// reinvention: [SukoonTripleDialV43] and [SukoonQuadSwitchV42] are
/// reused as-is; the new painters (distribution curve, room map) are
/// solid colour only.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the island, dock and sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction — the petal-and-seed mark that
/// separates Sukoon from iPhone glass), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV44] re-verifies the
/// composition through `SukoonSlopAudit.check`.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v41/sukoon_controls_v41.dart';
import '../v42/sukoon_controls_v42.dart';
import '../v43/sukoon_controls_v43.dart';

/// Version stamp for v44 controls.
const String sukoonControlsV44Version = '44.0.0';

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
    this.minWidth = 72,
  });

  final Key? buttonKey;
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;
  final Color background;
  final Color foreground;
  final Color? borderColor;
  final double minWidth;

  @override
  State<_SeedButton> createState() => _SeedButtonState();
}

class _SeedButtonState extends State<_SeedButton> {
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV44');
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
                  minWidth: widget.minWidth,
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
// 1. Scheduled dial — triple climate dial over a schedule ledger
// ---------------------------------------------------------------------------

/// One scheduled scene slot in [SukoonScheduledDialV44]: at [hour]:[minute]
/// the room takes [scene]; [label] is the ledger row's Arabic name and
/// [enabled] whether the slot is armed.
class SukoonScheduleSlotV44 {
  const SukoonScheduleSlotV44({
    required this.hour,
    required this.minute,
    required this.scene,
    required this.label,
    this.enabled = true,
  });

  final int hour;
  final int minute;
  final String scene;
  final String label;
  final bool enabled;

  /// «٠٦:٣٠» — zero-padded, Arabic-Indic digits.
  String get timeLabel {
    final String h = hour.clamp(0, 23).toString().padLeft(2, '0');
    final String m = minute.clamp(0, 59).toString().padLeft(2, '0');
    return _arDigits('$h:$m');
  }

  SukoonScheduleSlotV44 copyWith({
    int? hour,
    int? minute,
    String? scene,
    String? label,
    bool? enabled,
  }) => SukoonScheduleSlotV44(
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    scene: scene ?? this.scene,
    label: label ?? this.label,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleSlotV44 &&
      other.hour == hour &&
      other.minute == minute &&
      other.scene == scene &&
      other.label == label &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(hour, minute, scene, label, enabled);

  @override
  String toString() =>
      'SukoonScheduleSlotV44($timeLabel, $scene, $label, enabled: $enabled)';
}

/// The v43 triple climate dial (temperature outside with the gold seed,
/// humidity in the middle, air quality inside) over a schedule ledger:
/// one row per [SukoonScheduleSlotV44] reading «٠٦:٣٠ · فجر · إيقاظ»
/// with a seed toggle. Tapping a row (a full 56px target, Enter/Space
/// when focused) arms or disarms that slot and reports the whole new
/// schedule through [onScheduleChanged]; the row updates in the same
/// frame even before the parent rebuilds. Dial moves report the
/// (temperature, humidity, airQuality) record through [onDialChanged].
/// An empty schedule reads calmly instead of showing a blank ledger.
class SukoonScheduledDialV44 extends StatefulWidget {
  const SukoonScheduledDialV44({
    super.key,
    required this.temperature,
    required this.humidity,
    required this.airQuality,
    required this.schedule,
    required this.onDialChanged,
    required this.onScheduleChanged,
    this.dark = false,
  });

  final double temperature;
  final double humidity;
  final double airQuality;
  final List<SukoonScheduleSlotV44> schedule;
  final ValueChanged<(double, double, double)> onDialChanged;
  final ValueChanged<List<SukoonScheduleSlotV44>> onScheduleChanged;
  final bool dark;

  @override
  State<SukoonScheduledDialV44> createState() => _SukoonScheduledDialV44State();
}

class _SukoonScheduledDialV44State extends State<SukoonScheduledDialV44> {
  late List<SukoonScheduleSlotV44> _schedule = List<SukoonScheduleSlotV44>.of(
    widget.schedule,
  );

  @override
  void didUpdateWidget(SukoonScheduledDialV44 old) {
    super.didUpdateWidget(old);
    if (!identical(widget.schedule, old.schedule)) {
      _schedule = List<SukoonScheduleSlotV44>.of(widget.schedule);
    }
  }

  void _toggle(int index) {
    final List<SukoonScheduleSlotV44> next = List<SukoonScheduleSlotV44>.of(
      _schedule,
    );
    next[index] = next[index].copyWith(enabled: !next[index].enabled);
    setState(() => _schedule = next);
    HapticFeedback.selectionClick();
    widget.onScheduleChanged(List<SukoonScheduleSlotV44>.unmodifiable(next));
  }

  Widget _toggleTrack(SukoonV28Palette p, bool enabled) {
    return Container(
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: enabled ? p.accent : p.background,
        borderRadius: _petal(16),
        border: Border.all(color: enabled ? p.accent : p.hairline),
      ),
      child: AnimatedAlign(
        duration: SukoonSeedMotionV41.travelDuration,
        curve: SukoonSeedMotionV41.settleCurve,
        alignment: enabled
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: _petal(12),
            border: Border.all(color: p.hairline),
          ),
          child: Center(
            child: SukoonSeedMarkV26(
              size: 8,
              color: enabled ? p.seed : p.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(SukoonV28Palette p, int index) {
    final SukoonScheduleSlotV44 slot = _schedule[index];
    return Semantics(
      container: true,
      button: true,
      toggled: slot.enabled,
      label:
          '${slot.label}، ${slot.timeLabel}، مشهد ${slot.scene}، '
          '${slot.enabled ? 'مفعّل' : 'معطّل'}',
      onTap: () => _toggle(index),
      child: ExcludeSemantics(
        child: Focus(
          onKeyEvent: (FocusNode node, KeyEvent event) {
            if (event is KeyUpEvent) return KeyEventResult.ignored;
            if (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space) {
              _toggle(index);
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: GestureDetector(
            key: ValueKey<String>('scheduled-dial-row-$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _toggle(index),
            child: Opacity(
              opacity: slot.enabled ? 1 : 0.55,
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 64,
                      child: Text(
                        slot.timeLabel,
                        maxLines: 1,
                        style: SukoonTypeScaleV26.ledgerValue(p.ink),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            slot.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.body(p.ink).copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                          Text(
                            'مشهد ${slot.scene}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.caption(p.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    _toggleTrack(p, slot.enabled),
                  ],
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
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final int armed = _schedule.where((s) => s.enabled).length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: SukoonTripleDialV43(
            temperature: widget.temperature,
            humidity: widget.humidity,
            airQuality: widget.airQuality,
            onChanged: (double t, double h, double a) =>
                widget.onDialChanged((t, h, a)),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          key: const ValueKey<String>('scheduled-dial-ledger'),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: _petal(20),
            border: Border.all(color: p.hairline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 4),
                child: Row(
                  children: <Widget>[
                    SukoonSeedMarkV26(size: 9, color: p.seed),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'الجدول',
                        maxLines: 1,
                        style: SukoonTypeScaleV26.title(p.ink),
                      ),
                    ),
                    Text(
                      '${_arDigits(armed)} من ${_arDigits(_schedule.length)} '
                      'مفعّلة',
                      maxLines: 1,
                      style: SukoonTypeScaleV26.caption(p.muted)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              if (_schedule.isEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 18),
                  child: Text(
                    'لا مواعيد مجدولة — القرص يعمل يدويًا الآن',
                    style: SukoonTypeScaleV26.body(p.muted),
                  ),
                )
              else
                for (int i = 0; i < _schedule.length; i++) ...<Widget>[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 16,
                      ),
                      child: Container(height: 1, color: p.hairline),
                    ),
                  _row(p, i),
                ],
              const SizedBox(height: 6),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Range distribution — dual seeds over a distribution curve + sheet
// ---------------------------------------------------------------------------

/// A dual-seed range slider riding its own distribution: [distribution]
/// bucket counts are drawn as a solid sage curve over the [min]–[max]
/// axis (pale fill under the whole curve, full sage under the selected
/// [low]–[high] span — solid tones, never a gradient), and the two
/// seed thumbs below it cannot cross: one step of daylight always
/// remains. [lowerBound]/[upperBound] are guardrails the selection may
/// not leave (a guardrail that contradicts the initial selection is
/// ignored rather than silently clamping it). RTL is honoured in the
/// curve, the fill, gesture math and keyboard arrows — [low] sits at
/// the right in RTL. Each seed is its own semantics slider («البداية» /
/// «النهاية») with increase/decrease actions; arrow keys adjust the
/// focused seed. The «تعديل دقيق» button opens a modal sheet (solid
/// petal surface, key `range-distribution-sheet`) whose steppers edit
/// a draft: «تأكيد» applies it through [onChanged], «إلغاء» or tapping
/// the barrier discards it untouched.
class SukoonRangeDistributionV44 extends StatefulWidget {
  const SukoonRangeDistributionV44({
    super.key,
    required this.min,
    required this.max,
    required this.low,
    required this.high,
    required this.distribution,
    required this.onChanged,
    this.unit = '',
    this.lowerBound = 0,
    this.upperBound = 100,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  /// Axis ends the distribution is drawn across.
  final double min;
  final double max;

  /// Selected span; [low] never crosses [high].
  final double low;
  final double high;

  /// Bucket counts across [min]–[max], reading-start bucket first.
  final List<int> distribution;
  final ValueChanged<(double, double)> onChanged;
  final String unit;

  /// Guardrails for the selection, inside the axis.
  final double lowerBound;
  final double upperBound;
  final bool dark;

  @override
  State<SukoonRangeDistributionV44> createState() =>
      _SukoonRangeDistributionV44State();
}

class _SukoonRangeDistributionV44State
    extends State<SukoonRangeDistributionV44> {
  /// 0 = low seed, 1 = high seed; the one last grabbed / focused.
  int _active = 0;
  final FocusNode _focusLow = FocusNode(debugLabel: 'SukoonRangeLowV44');
  final FocusNode _focusHigh = FocusNode(debugLabel: 'SukoonRangeHighV44');

  late double _low;
  late double _high;

  @override
  void initState() {
    super.initState();
    _low = widget.low.clamp(_guardLo, _guardHi);
    _high = widget.high.clamp(_guardLo, _guardHi);
    _separate();
    _focusLow.addListener(_onFocusChange);
    _focusHigh.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(SukoonRangeDistributionV44 old) {
    super.didUpdateWidget(old);
    if (widget.low != old.low) _low = widget.low.clamp(_guardLo, _guardHi);
    if (widget.high != old.high) {
      _high = widget.high.clamp(_guardLo, _guardHi);
    }
    if (widget.low != old.low || widget.high != old.high) _separate();
  }

  @override
  void dispose() {
    _focusLow.removeListener(_onFocusChange);
    _focusHigh.removeListener(_onFocusChange);
    _focusLow.dispose();
    _focusHigh.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_focusLow.hasFocus) _active = 0;
    if (_focusHigh.hasFocus) _active = 1;
    if (mounted) setState(() {});
  }

  double get _span => widget.max - widget.min;

  /// Precise-entry step and minimum daylight between the seeds.
  double get _step => _span >= 20 ? 1 : _span / 20;

  /// Guardrails, intersected with the axis. A guardrail that would
  /// exclude the caller's own initial selection is a mismatch (most
  /// often the ٠–١٠٠ defaults beside a wider axis) and is ignored.
  double get _guardLo {
    if (widget.lowerBound > widget.low) return widget.min;
    return math.max(widget.min, math.min(widget.lowerBound, widget.max));
  }

  double get _guardHi {
    if (widget.upperBound < widget.high) return widget.max;
    return math.min(widget.max, math.max(widget.upperBound, widget.min));
  }

  void _separate() {
    if (_high - _low >= _step) return;
    _high = math.min(_guardHi, _low + _step);
    _low = math.min(_low, _high - _step);
  }

  String _fmtNumber(double v) => _isWhole(v)
      ? _arDigits(v.round())
      : _arDigits(v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), ''));

  String _fmt(double v) =>
      widget.unit.isEmpty ? _fmtNumber(v) : '${_fmtNumber(v)} ${widget.unit}';

  /// Both bounds with the unit said once: «٢٠ – ٨٠ جنيه».
  String _rangeText(double low, double high) {
    final String pair = '${_fmtNumber(low)} – ${_fmtNumber(high)}';
    return widget.unit.isEmpty ? pair : '$pair ${widget.unit}';
  }

  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  /// Apply a new span. When one seed is moving ([seed] 0 or 1) it
  /// stops one step short of its stationary twin — the twin never
  /// gets dragged along. A whole-span change (the sheet) arrives
  /// already ordered and is only guard-clamped.
  void _emit(double low, double high, {int? seed}) {
    double nextLow = low.clamp(_guardLo, _guardHi);
    double nextHigh = high.clamp(_guardLo, _guardHi);
    if (nextHigh - nextLow < _step) {
      if (seed == 0) {
        nextLow = nextHigh - _step;
      } else if (seed == 1) {
        nextHigh = nextLow + _step;
      } else {
        nextHigh = math.min(_guardHi, nextLow + _step);
        nextLow = math.min(nextLow, nextHigh - _step);
      }
    }
    if (nextLow == _low && nextHigh == _high) return;
    setState(() {
      _low = nextLow;
      _high = nextHigh;
    });
    HapticFeedback.selectionClick();
    widget.onChanged((_low, _high));
  }

  void _moveSeed(int seed, double raw) {
    if (seed == 0) {
      _emit(raw, _high, seed: 0);
    } else {
      _emit(_low, raw, seed: 1);
    }
  }

  void _stepSeed(int seed, int direction) {
    final double cur = seed == 0 ? _low : _high;
    _moveSeed(seed, cur + direction * _step);
  }

  int _nearestSeed(double fraction) {
    final double dLow = (fraction - _fractionOf(_low)).abs();
    final double dHigh = (fraction - _fractionOf(_high)).abs();
    return dLow <= dHigh ? 0 : 1;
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

  Future<void> _openSheet() async {
    final TextDirection direction = Directionality.of(context);
    final bool reducedMotion = MediaQuery.of(context).disableAnimations;
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    double draftLow = _low;
    double draftHigh = _high;

    final (double, double)? result = await showGeneralDialog<(double, double)>(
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
                      void setLow(double v) => setSheetState(() {
                        draftLow = v.clamp(_guardLo, draftHigh - _step);
                      });
                      void setHigh(double v) => setSheetState(() {
                        draftHigh = v.clamp(draftLow + _step, _guardHi);
                      });
                      return Container(
                        key: const ValueKey<String>('range-distribution-sheet'),
                        constraints: const BoxConstraints(maxWidth: 560),
                        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          20,
                          14,
                          20,
                          20,
                        ),
                        decoration: BoxDecoration(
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
                                      'تعديل النطاق',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SukoonTypeScaleV26.title(p.ink),
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      _rangeText(draftLow, draftHigh),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SukoonTypeScaleV26.body(
                                        p.muted,
                                      ).copyWith(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              _boundStepper(
                                p,
                                name: 'البداية',
                                draft: draftLow,
                                canDecrease: draftLow > _guardLo,
                                canIncrease: draftLow < draftHigh - _step,
                                onDecrease: () => setLow(draftLow - _step),
                                onIncrease: () => setLow(draftLow + _step),
                              ),
                              const SizedBox(height: 12),
                              _boundStepper(
                                p,
                                name: 'النهاية',
                                draft: draftHigh,
                                canDecrease: draftHigh > draftLow + _step,
                                canIncrease: draftHigh < _guardHi,
                                onDecrease: () => setHigh(draftHigh - _step),
                                onIncrease: () => setHigh(draftHigh + _step),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _SeedButton(
                                      buttonKey: const ValueKey<String>(
                                        'range-distribution-confirm',
                                      ),
                                      label: 'تأكيد',
                                      semanticLabel: 'تأكيد النطاق',
                                      background: p.buttonBackground,
                                      foreground: p.buttonForeground,
                                      onTap: () =>
                                          Navigator.of(context)
                                              .pop((draftLow, draftHigh)),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _SeedButton(
                                      buttonKey: const ValueKey<String>(
                                        'range-distribution-discard',
                                      ),
                                      label: 'إلغاء',
                                      semanticLabel: 'إلغاء وتجاهل التعديل',
                                      background: p.surface,
                                      foreground: p.ink,
                                      borderColor: p.hairline,
                                      onTap: () => Navigator.of(context).pop(),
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
    if (!mounted || result == null) return;
    _emit(result.$1, result.$2);
  }

  Widget _boundStepper(
    SukoonV28Palette p, {
    required String name,
    required double draft,
    required bool canDecrease,
    required bool canIncrease,
    required VoidCallback onDecrease,
    required VoidCallback onIncrease,
  }) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(name, style: SukoonTypeScaleV26.body(p.ink))),
        _SeedButton(
          label: '−',
          semanticLabel: 'إنقاص $name',
          background: p.surface,
          foreground: p.accent,
          borderColor: p.hairline,
          minWidth: 48,
          onTap: canDecrease ? onDecrease : null,
        ),
        SizedBox(
          width: 88,
          child: Semantics(
            label: '$name: ${_fmt(draft)}',
            child: ExcludeSemantics(
              child: Text(
                _fmt(draft),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.ledgerValue(p.ink)
                    .copyWith(fontSize: 20),
              ),
            ),
          ),
        ),
        _SeedButton(
          label: '+',
          semanticLabel: 'زيادة $name',
          background: p.surface,
          foreground: p.accent,
          borderColor: p.hairline,
          minWidth: 48,
          onTap: canIncrease ? onIncrease : null,
        ),
      ],
    );
  }

  Widget _seed(
    SukoonV28Palette p, {
    required int seed,
    required double center,
  }) {
    final bool active =
        _active == seed &&
        (seed == 0 ? _focusLow.hasFocus : _focusHigh.hasFocus);
    final double size = active ? 34 : 28;
    final double value = seed == 0 ? _low : _high;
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
              ? math.min(value + _step, _high - _step)
              : math.min(value + _step, _guardHi),
        ),
        decreasedValue: _fmt(
          seed == 0
              ? math.max(value - _step, _guardLo)
              : math.max(value - _step, _low + _step),
        ),
        onIncrease: () => _stepSeed(seed, 1),
        onDecrease: () => _stepSeed(seed, -1),
        child: ExcludeSemantics(
          child: Focus(
            focusNode: seed == 0 ? _focusLow : _focusHigh,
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
    final double lowF = _fractionOf(_low);
    final double highF = _fractionOf(_high);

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
                label: 'النطاق المحدد: ${_rangeText(_low, _high)}',
                child: ExcludeSemantics(
                  child: Text(
                    _rangeText(_low, _high),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.title(p.ink),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _SeedButton(
              buttonKey: const ValueKey<String>('range-distribution-edit'),
              label: 'تعديل دقيق',
              semanticLabel: 'تعديل دقيق للنطاق ${_rangeText(_low, _high)}',
              background: p.surface,
              foreground: p.accent,
              borderColor: p.hairline,
              onTap: _openSheet,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          container: true,
          label:
              'توزيع القيم من ${_fmt(widget.min)} إلى ${_fmt(widget.max)}، '
              'المحدد ${_rangeText(_low, _high)}',
          child: ExcludeSemantics(
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: _petal(18),
                border: Border.all(color: p.hairline),
              ),
              child: CustomPaint(
                key: const ValueKey<String>('range-distribution-curve'),
                size: const Size(double.infinity, 84),
                painter: _DistributionPainter(
                  distribution: widget.distribution,
                  lowFraction: lowF,
                  highFraction: highF,
                  rtl: rtl,
                  paleFill: Color.lerp(p.accent, p.surface, 0.78)!,
                  selectedFill: Color.lerp(p.accent, p.surface, 0.38)!,
                  line: p.accent,
                  hairline: p.hairline,
                ),
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final double w = c.maxWidth;
            final double lowCenter = lowF * w;
            final double highCenter = highF * w;
            return Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (PointerDownEvent e) {
                final double f = _clamp01(
                  rtl ? 1 - e.localPosition.dx / w : e.localPosition.dx / w,
                );
                _active = _nearestSeed(f);
                (_active == 0 ? _focusLow : _focusHigh).requestFocus();
              },
              child: GestureDetector(
                key: const ValueKey<String>('range-distribution-track'),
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
                        start: lowCenter,
                        top: 23,
                        width: math.max(0, highCenter - lowCenter),
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.accent,
                            borderRadius: _petal(5),
                          ),
                        ),
                      ),
                      _seed(p, seed: 0, center: lowCenter),
                      _seed(p, seed: 1, center: highCenter),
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
      ],
    );
  }
}

/// The distribution curve: solid pale sage under the whole curve, solid
/// deeper sage under the selected span, one sage stroke on top. No
/// gradient, no glow, no shadow.
class _DistributionPainter extends CustomPainter {
  const _DistributionPainter({
    required this.distribution,
    required this.lowFraction,
    required this.highFraction,
    required this.rtl,
    required this.paleFill,
    required this.selectedFill,
    required this.line,
    required this.hairline,
  });

  final List<int> distribution;
  final double lowFraction;
  final double highFraction;
  final bool rtl;
  final Color paleFill;
  final Color selectedFill;
  final Color line;
  final Color hairline;

  double _x(double fraction, double width) =>
      rtl ? width * (1 - fraction) : width * fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final double baseline = size.height - 2;
    final List<int> buckets = distribution.isEmpty
        ? const <int>[0, 0]
        : distribution;
    final int peak = buckets.fold<int>(
      0,
      (int a, int b) => math.max(a, math.max(0, b)),
    );

    Offset pointAt(int i) {
      final double f = buckets.length == 1 ? 0.5 : i / (buckets.length - 1);
      final double h = peak == 0
          ? 0
          : math.max(0, buckets[i]) / peak * (size.height - 16);
      return Offset(_x(f, size.width), baseline - h);
    }

    final List<Offset> points = <Offset>[
      for (int i = 0; i < buckets.length; i++) pointAt(i),
    ];
    if (points.length == 1) {
      points.insert(0, Offset(_x(0, size.width), points.first.dy));
      points.add(Offset(_x(1, size.width), points.last.dy));
    }

    Path curvePath() {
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

    Path fillPath() {
      final Path path = curvePath()
        ..lineTo(points.last.dx, baseline)
        ..lineTo(points.first.dx, baseline)
        ..close();
      return path;
    }

    // Whole curve, pale; selected span, deeper — both solid.
    canvas.drawPath(fillPath(), Paint()..color = paleFill);
    final double xLow = _x(lowFraction, size.width);
    final double xHigh = _x(highFraction, size.width);
    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(
        math.min(xLow, xHigh),
        0,
        math.max(xLow, xHigh),
        size.height,
      ),
    );
    canvas.drawPath(fillPath(), Paint()..color = selectedFill);
    canvas.restore();

    // Span edges and the curve itself.
    final Paint edge = Paint()
      ..color = line
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(xLow, 6), Offset(xLow, baseline), edge);
    canvas.drawLine(Offset(xHigh, 6), Offset(xHigh, baseline), edge);
    canvas.drawPath(
      curvePath(),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = hairline
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_DistributionPainter old) =>
      !identical(old.distribution, distribution) ||
      old.lowFraction != lowFraction ||
      old.highFraction != highFraction ||
      old.rtl != rtl ||
      old.paleFill != paleFill ||
      old.selectedFill != selectedFill ||
      old.line != line ||
      old.hairline != hairline;
}

// ---------------------------------------------------------------------------
// 3. Quad scene room — quad switch over a painted room map
// ---------------------------------------------------------------------------

/// One named room scene for [SukoonQuadSceneRoomV44]. [brightness] and
/// [warmth] are permille (٠–١٠٠٠) so a scene can be stored and diffed
/// as exact integers; the room map reads them as fractions.
class SukoonRoomSceneV44 {
  const SukoonRoomSceneV44({
    required this.id,
    required this.label,
    required this.brightness,
    required this.warmth,
  });

  final String id;
  final String label;

  /// Light level, 0–1000 permille.
  final int brightness;

  /// Colour warmth, 0 (cool sage) – 1000 (warm gold) permille.
  final int warmth;

  double get brightnessFraction => _clamp01(brightness / 1000);
  double get warmthFraction => _clamp01(warmth / 1000);

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomSceneV44 &&
      other.id == id &&
      other.label == label &&
      other.brightness == brightness &&
      other.warmth == warmth;

  @override
  int get hashCode => Object.hash(id, label, brightness, warmth);

  @override
  String toString() =>
      'SukoonRoomSceneV44($id, $label, brightness: $brightness, '
      'warmth: $warmth)';
}

/// The v42 quad switch over a live room map: four scenes on the switch,
/// and below it a painted floor plan (key `quad-room-preview`) — walls
/// with a door gap, sofa, table and rug as solid shapes, three lamp
/// dots whose size and tone follow the selected scene's brightness and
/// warmth. Solid colours only: a brighter scene is a bigger, deeper
/// dot, never a glow. The map updates in the same frame as the finger
/// (tap or drag), before any parent rebuild, while [onChanged] reports
/// each new index. Arrow keys move the selection when the switch holds
/// focus; the preview is a live region, so assistive tech hears the
/// new scene as it lands.
class SukoonQuadSceneRoomV44 extends StatefulWidget {
  const SukoonQuadSceneRoomV44({
    super.key,
    required this.scenes,
    required this.selected,
    required this.onChanged,
    this.dark = false,
  }) : assert(scenes.length == 4, 'SukoonQuadSceneRoomV44 needs 4 scenes');

  final List<SukoonRoomSceneV44> scenes;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool dark;

  @override
  State<SukoonQuadSceneRoomV44> createState() => _SukoonQuadSceneRoomV44State();
}

class _SukoonQuadSceneRoomV44State extends State<SukoonQuadSceneRoomV44> {
  late int _selected = widget.selected.clamp(0, 3);
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonQuadRoomV44');

  @override
  void didUpdateWidget(SukoonQuadSceneRoomV44 old) {
    super.didUpdateWidget(old);
    if (widget.selected != old.selected) {
      _selected = widget.selected.clamp(0, 3);
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _pick(int i) {
    final int next = i.clamp(0, 3);
    if (next == _selected) return;
    // Map first, in the same frame as the finger; the callback
    // reports the same index to the parent.
    setState(() => _selected = next);
    widget.onChanged(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final LogicalKeyboardKey key = event.logicalKey;
    // In RTL the next segment sits to the left.
    if (key ==
            (rtl
                ? LogicalKeyboardKey.arrowLeft
                : LogicalKeyboardKey.arrowRight) ||
        key == LogicalKeyboardKey.arrowDown) {
      _pick(_selected + 1);
      return KeyEventResult.handled;
    }
    if (key ==
            (rtl
                ? LogicalKeyboardKey.arrowRight
                : LogicalKeyboardKey.arrowLeft) ||
        key == LogicalKeyboardKey.arrowUp) {
      _pick(_selected - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final SukoonRoomSceneV44 scene = widget.scenes[_selected];
    final String brightnessText =
        '${_arDigits((scene.brightnessFraction * 100).round())}٪';
    final String warmthText =
        '${_arDigits((scene.warmthFraction * 100).round())}٪';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _focus.requestFocus(),
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: SukoonQuadSwitchV42(
              index: _selected,
              labels: <String>[
                for (final SukoonRoomSceneV44 s in widget.scenes) s.label,
              ],
              onChanged: _pick,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          liveRegion: true,
          label:
              'مشهد ${scene.label}: إضاءة $brightnessText، '
              'دفء $warmthText',
          child: ExcludeSemantics(
            child: Container(
              key: const ValueKey<String>('quad-room-preview'),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 16),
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
                          scene.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.title(p.ink),
                        ),
                      ),
                      Text(
                        'إضاءة $brightnessText · دفء $warmthText',
                        maxLines: 1,
                        style: SukoonTypeScaleV26.caption(p.muted)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomPaint(
                    key: const ValueKey<String>('quad-room-map'),
                    size: const Size(double.infinity, 190),
                    painter: _RoomMapPainter(
                      brightness: scene.brightnessFraction,
                      warmth: scene.warmthFraction,
                      rtl: rtl,
                      floor: Color.lerp(
                        p.background,
                        p.seed,
                        0.06 +
                            0.16 *
                                scene.brightnessFraction *
                                scene.warmthFraction,
                      )!,
                      wall: p.ink,
                      hairline: p.hairline,
                      furniture: Color.lerp(p.accent, p.surface, 0.72)!,
                      furnitureEdge: Color.lerp(p.accent, p.surface, 0.35)!,
                      rug: Color.lerp(p.accent, p.surface, 0.88)!,
                      lampCool: Color.lerp(p.accent, p.surface, 0.25)!,
                      lampWarm: p.seed,
                      seed: p.seed,
                    ),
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

/// A floor plan in solid tones: outer walls (petal notch trailing the
/// reading direction), a partition with a door gap, sofa and table
/// rects, a rug outline, and three lamp dots sized and toned by the
/// scene. Intensity is size and depth of colour — never blur or glow.
class _RoomMapPainter extends CustomPainter {
  const _RoomMapPainter({
    required this.brightness,
    required this.warmth,
    required this.rtl,
    required this.floor,
    required this.wall,
    required this.hairline,
    required this.furniture,
    required this.furnitureEdge,
    required this.rug,
    required this.lampCool,
    required this.lampWarm,
    required this.seed,
  });

  final double brightness;
  final double warmth;
  final bool rtl;
  final Color floor;
  final Color wall;
  final Color hairline;
  final Color furniture;
  final Color furnitureEdge;
  final Color rug;
  final Color lampCool;
  final Color lampWarm;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect room = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    // Directional x: 0 is the reading start (right in RTL).
    double dx(double f) =>
        rtl ? room.right - f * room.width : room.left + f * room.width;
    double dy(double f) => room.top + f * room.height;
    Rect rectF(double x0, double y0, double x1, double y1) => Rect.fromLTRB(
      math.min(dx(x0), dx(x1)),
      dy(y0),
      math.max(dx(x0), dx(x1)),
      dy(y1),
    );

    // Floor and walls; the tight corner trails the reading direction.
    final RRect roomShape = RRect.fromRectAndCorners(
      room,
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
      bottomLeft: Radius.circular(rtl ? 6 : 18),
      bottomRight: Radius.circular(rtl ? 18 : 6),
    );
    canvas.drawRRect(roomShape, Paint()..color = floor);
    canvas.drawRRect(
      roomShape,
      Paint()
        ..color = wall
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Partition wall with a door gap, two-thirds across.
    final Paint partition = Paint()
      ..color = wall
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(dx(0.66), dy(0)),
      Offset(dx(0.66), dy(0.38)),
      partition,
    );
    canvas.drawLine(
      Offset(dx(0.66), dy(0.58)),
      Offset(dx(0.66), dy(1)),
      partition,
    );
    // Door swing arc, quiet hairline.
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(dx(0.66), dy(0.58)),
        radius: room.height * 0.2,
      ),
      rtl ? -math.pi / 2 : math.pi,
      math.pi / 2,
      false,
      Paint()
        ..color = hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Rug outline under the seating.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rectF(0.08, 0.3, 0.56, 0.9),
        const Radius.circular(14),
      ),
      Paint()
        ..color = rug
        ..style = PaintingStyle.fill,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rectF(0.08, 0.3, 0.56, 0.9),
        const Radius.circular(14),
      ),
      Paint()
        ..color = hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Sofa: back, seat and two cushion seams, solid sage tints.
    final Rect sofa = rectF(0.12, 0.38, 0.52, 0.62);
    canvas.drawRRect(
      RRect.fromRectAndRadius(sofa, const Radius.circular(12)),
      Paint()..color = furniture,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(sofa, const Radius.circular(12)),
      Paint()
        ..color = furnitureEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final Paint seam = Paint()
      ..color = furnitureEdge
      ..strokeWidth = 1.5;
    for (final double f in <double>[0.25, 0.38]) {
      canvas.drawLine(Offset(dx(f), dy(0.42)), Offset(dx(f), dy(0.58)), seam);
    }
    canvas.drawLine(
      Offset(dx(0.12), dy(0.46)),
      Offset(dx(0.52), dy(0.46)),
      seam,
    );

    // Table in front of the sofa, side table beyond the partition.
    final Rect table = rectF(0.2, 0.7, 0.44, 0.84);
    canvas.drawRRect(
      RRect.fromRectAndRadius(table, const Radius.circular(8)),
      Paint()..color = floor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(table, const Radius.circular(8)),
      Paint()
        ..color = furnitureEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final Rect desk = rectF(0.74, 0.14, 0.94, 0.4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(desk, const Radius.circular(8)),
      Paint()..color = furniture,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(desk, const Radius.circular(8)),
      Paint()
        ..color = furnitureEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Lamp dots: size and tone carry the scene, solid colour only.
    final Color lamp = Color.lerp(lampCool, lampWarm, warmth)!;
    final double lampR = 4 + 7 * brightness;
    final Color lampFill = lamp.withValues(alpha: 0.35 + 0.65 * brightness);
    for (final (double, double) at in <(double, double)>[
      (0.32, 0.18),
      (0.84, 0.68),
      (0.14, 0.84),
    ]) {
      final Offset center = Offset(dx(at.$1), dy(at.$2));
      canvas.drawCircle(center, lampR, Paint()..color = lampFill);
      canvas.drawCircle(
        center,
        lampR,
        Paint()
          ..color = furnitureEdge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    // The gold seed marks the reading-start corner — micro shape only.
    final Offset seedAt = Offset(dx(0.045), dy(0.1));
    final Path seedPath = Path()
      ..moveTo(seedAt.dx, seedAt.dy - 7)
      ..quadraticBezierTo(
        seedAt.dx + 5,
        seedAt.dy - 1,
        seedAt.dx + 2.5,
        seedAt.dy + 4.5,
      )
      ..quadraticBezierTo(
        seedAt.dx,
        seedAt.dy + 6,
        seedAt.dx - 2.5,
        seedAt.dy + 4.5,
      )
      ..quadraticBezierTo(
        seedAt.dx - 5,
        seedAt.dy - 1,
        seedAt.dx,
        seedAt.dy - 7,
      )
      ..close();
    canvas.drawPath(seedPath, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_RoomMapPainter old) =>
      old.brightness != brightness ||
      old.warmth != warmth ||
      old.rtl != rtl ||
      old.floor != floor ||
      old.wall != wall ||
      old.hairline != hairline ||
      old.furniture != furniture ||
      old.furnitureEdge != furnitureEdge ||
      old.rug != rug ||
      old.lampCool != lampCool ||
      old.lampWarm != lampWarm ||
      old.seed != seed;
}

// ---------------------------------------------------------------------------
// 4. Seed undo stack — last action on the black island, pop to undo
// ---------------------------------------------------------------------------

/// One undoable action in [SukoonSeedUndoStackV44]: [label] is what
/// happened («حذف ٣ ملفات»), [detail] the quiet second line.
class SukoonUndoActionV44 {
  const SukoonUndoActionV44({
    required this.id,
    required this.label,
    required this.detail,
  });

  final String id;
  final String label;
  final String detail;

  @override
  bool operator ==(Object other) =>
      other is SukoonUndoActionV44 &&
      other.id == id &&
      other.label == label &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(id, label, detail);

  @override
  String toString() => 'SukoonUndoActionV44($id, $label)';
}

/// A stack of undoable actions shown as the black island at 92% width,
/// nothing clipped: the LAST action's label and detail, a gold count
/// badge riding the top edge, a «تراجع» button, and «إعادة» when
/// [canRedo]. The parent owns [actions]; tapping undo pops the last
/// action visually at once and reports it through [onUndo] — if the
/// parent removes it, the next action is already showing; if the
/// parent does not rebuild, the pop still holds and the next undo
/// takes the next action down, in order. An empty stack rests calmly
/// («لا إجراءات للتراجع عنها») and still offers redo when [canRedo].
/// Reduced motion removes the pop transition entirely.
class SukoonSeedUndoStackV44 extends StatefulWidget {
  const SukoonSeedUndoStackV44({
    super.key,
    required this.actions,
    required this.onUndo,
    this.onRedo,
    this.canRedo = false,
    this.dark = false,
  });

  final List<SukoonUndoActionV44> actions;
  final ValueChanged<SukoonUndoActionV44> onUndo;
  final VoidCallback? onRedo;
  final bool canRedo;
  final bool dark;

  @override
  State<SukoonSeedUndoStackV44> createState() => _SukoonSeedUndoStackV44State();
}

class _SukoonSeedUndoStackV44State extends State<SukoonSeedUndoStackV44> {
  /// Actions popped visually whose removal the parent may not have
  /// echoed yet, matched by identity so equal-valued actions stay
  /// distinct.
  final List<SukoonUndoActionV44> _popped = <SukoonUndoActionV44>[];

  List<SukoonUndoActionV44> get _visible => <SukoonUndoActionV44>[
    for (final SukoonUndoActionV44 a in widget.actions)
      if (!_popped.any((SukoonUndoActionV44 p) => identical(p, a))) a,
  ];

  @override
  void didUpdateWidget(SukoonSeedUndoStackV44 old) {
    super.didUpdateWidget(old);
    // An action that newly (re)appears — a redo the parent applied —
    // is no longer popped, even if it is the same object we hid.
    for (final SukoonUndoActionV44 a in widget.actions) {
      final bool wasPresent = old.actions.any(
        (SukoonUndoActionV44 o) => identical(o, a),
      );
      if (!wasPresent) {
        _popped.removeWhere((SukoonUndoActionV44 p) => identical(p, a));
      }
    }
  }

  void _undo() {
    final List<SukoonUndoActionV44> visible = _visible;
    if (visible.isEmpty) return;
    final SukoonUndoActionV44 last = visible.last;
    setState(() => _popped.add(last));
    widget.onUndo(last);
  }

  void _redo() {
    if (!widget.canRedo || widget.onRedo == null) return;
    // The action coming back is the most recently popped one; unhide
    // it so the parent's re-added copy shows immediately.
    setState(() {
      if (_popped.isNotEmpty) _popped.removeLast();
    });
    widget.onRedo!();
  }

  Widget _redoButton(SukoonV28Palette p, {required bool onIsland}) {
    return _SeedButton(
      buttonKey: const ValueKey<String>('seed-undo-stack-redo'),
      label: 'إعادة',
      semanticLabel: 'إعادة آخر إجراء',
      background: onIsland
          ? Color.lerp(p.island, p.onIsland, 0.14)!
          : p.surface,
      foreground: onIsland ? p.onIsland : p.accent,
      borderColor: onIsland ? null : p.hairline,
      onTap: widget.onRedo == null ? null : _redo,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool reducedMotion = MediaQuery.of(context).disableAnimations;
    final List<SukoonUndoActionV44> visible = _visible;

    final Widget content;
    if (visible.isEmpty) {
      content = Container(
        key: const ValueKey<String>('seed-undo-stack-empty'),
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: _petal(20),
          border: Border.all(color: p.hairline),
        ),
        child: Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                liveRegion: true,
                label: 'لا إجراءات للتراجع عنها',
                child: ExcludeSemantics(
                  child: Text(
                    'لا إجراءات للتراجع عنها',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.body(p.muted),
                  ),
                ),
              ),
            ),
            if (widget.canRedo) ...<Widget>[
              const SizedBox(width: 10),
              _redoButton(p, onIsland: false),
            ],
          ],
        ),
      );
    } else {
      final SukoonUndoActionV44 last = visible.last;
      content = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Semantics(
            container: true,
            liveRegion: true,
            label:
                'آخر إجراء: ${last.label}، ${last.detail}، '
                'المتبقي ${_arDigits(visible.length)}',
            child: Container(
              key: const ValueKey<String>('seed-undo-stack-island'),
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 8, 10),
              decoration: BoxDecoration(
                color: p.island,
                borderRadius: _petal(20),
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
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            last.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.body(p.onIsland).copyWith(
                              fontWeight: FontWeight.w700,
                              height: 1.5,
                            ),
                          ),
                          Text(
                            '${last.detail} · المتبقي '
                            '${_arDigits(visible.length)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.caption(
                              Color.lerp(p.island, p.onIsland, 0.72)!,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _SeedButton(
                    buttonKey: const ValueKey<String>('seed-undo-stack-button'),
                    label: 'تراجع',
                    semanticLabel: 'تراجع عن ${last.label}',
                    background: Color.lerp(p.island, p.onIsland, 0.14)!,
                    foreground: p.onIsland,
                    onTap: _undo,
                  ),
                  if (widget.canRedo) ...<Widget>[
                    const SizedBox(width: 8),
                    _redoButton(p, onIsland: true),
                  ],
                ],
              ),
            ),
          ),
          // Count badge riding the island's top edge — the stack does
          // not clip, so the badge is never cut.
          PositionedDirectional(
            top: -9,
            end: 14,
            child: ExcludeSemantics(
              child: Container(
                key: const ValueKey<String>('seed-undo-stack-count'),
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.seed,
                  borderRadius: _petal(12),
                ),
                child: Text(
                  _arDigits(visible.length),
                  maxLines: 1,
                  style: SukoonTypeScaleV26.caption(p.ink)
                      .copyWith(fontWeight: FontWeight.w800, height: 1.2),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // The island rests at 92% width; the top padding leaves room for
    // the count badge so nothing above it clips the badge either.
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Align(
        alignment: Alignment.center,
        child: FractionallySizedBox(
          widthFactor: 0.92,
          child: AnimatedSwitcher(
            duration: reducedMotion
                ? Duration.zero
                : SukoonSeedMotionV41.travelDuration,
            switchInCurve: SukoonSeedMotionV41.settleCurve,
            switchOutCurve: SukoonSeedMotionV41.sinkCurve,
            transitionBuilder: (Widget child, Animation<double> animation) {
              if (reducedMotion) return child;
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.08),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey<String>(
                visible.isEmpty
                    ? 'undo-empty-${widget.canRedo}'
                    : 'undo-${visible.last.id}-${visible.length}-'
                          '${widget.canRedo}',
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Audit — the gen-5 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v44 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the island and the sheet are
/// the functional-glass surfaces), one sage accent (the gold seed is
/// a micro shape), every state present, smallest target 48, body
/// line-height 1.8. [passes] is the ship gate for a composition built
/// from these controls: exactly one accent, no glow, no gradient
/// text, no emoji icons, no target under 48 — and the audit itself
/// must clear the ≤ 5 gate.
abstract final class SukoonControlAuditV44 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'قرص ثلاثي بجدول مشاهد قابل للتبديل',
    'منزلق نطاق فوق منحنى توزيع بورقة دقيقة',
    'مفتاح رباعي بخريطة غرفة حيّة',
    'مكدّس تراجع بذرة على الجزيرة السوداء',
  ];

  /// The composition as audit numbers + specific copy (numbers and
  /// names, never vague marketing lines).
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      '٠٦:٣٠ فجر مفعّل — القرص والجدول في سطح واحد',
      'النطاق ٢٠ – ٨٠ جنيهًا فوق توزيع القيم',
      'مساء إضاءة ٦٠٪ ودفء ٧٥٪ على خريطة الغرفة',
      'حذف ٣ ملفات — المتبقي ٢ على الجزيرة',
    ],
    spacings: <double>[8, 10, 12, 14, 20],
    cardHeights: <double>[48, 52, 56, 64, 68, 190, 256],
    radii: <double>[4, 12, 14, 18, 20, 24],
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

  /// Live audit verdict for the gen-5 controls composition.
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
