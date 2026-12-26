// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v54 — controls, generation fifteen.
///
/// Each editor grows one dimension: the live scene island now
/// carries FIVE rooms at once ([sukoonFiveRoomTransitionV54]
/// computes every room's progress / current temperature /
/// in-transition state at one minute and says whether all five are
/// transitioning together; one black island stacks the five rows);
/// the four-period range compare exports a self-describing BUNDLE —
/// an Arabic `README.md` explaining the files, plus CSV + Markdown +
/// `manifest.json` ([sukoonCompareBundleReadmeV54], deterministic:
/// no timestamp, no randomness) through one host-adapter callback,
/// the library itself writing no files; the room schedule merge
/// LEARNS from manual conflict choices ([SukoonMergeLearnerV54] /
/// [sukoonScheduleMergeLearnV54]: a learned preference at ≥٦٠٠‰
/// confidence decides, explained, otherwise the announced auto
/// rules decide) with a choice sheet before anything is applied;
/// and the undo island previews one to SEVEN steps on compact
/// thresholds ٤٨ / ٩٦ / ١٤٤ / ١٩٢ / ٢٤٠ / ٢٨٨ / ٣٣٦px with a
/// one-line compact preview, committing exactly the previewed
/// steps.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV54] re-verifies the
/// composition through `SukoonSlopAudit.check` (gate: ≤ ٥/٣٠).
library;

import 'dart:convert' show JsonEncoder, jsonDecode, utf8;
import 'dart:math' as math;

import '../../bottom_sheet.dart' show showModalBottomSheet;
import '../../selectable_text.dart' show SelectableText;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v49/sukoon_controls_v49.dart';

/// Version stamp for v54 controls.
const String sukoonControlsV54Version = '54.0.0';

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

/// «٢٤٫٥» — always one decimal, for temperatures.
String _fmtTemp(double v) => _arDigits(v.toStringAsFixed(1));

/// «١٤:٣٠» from a minute of day (wrapped into ٠–١٤٣٩).
String _fmtMinute(int minute) {
  final int m = ((minute % 1440) + 1440) % 1440;
  final int h = m ~/ 60;
  final int mm = m % 60;
  return '${_arDigits(h)}:${_arDigits(mm.toString().padLeft(2, '0'))}';
}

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

bool _listEq<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// A calm solid button / chip: petal surface, 48px minimum target,
/// Arabic semantics, keyboard focus with Enter/Space activation.
class _SeedButton extends StatefulWidget {
  const _SeedButton({
    this.buttonKey,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    required this.background,
    required this.foreground,
    this.borderColor,
    this.selected = false,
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
  final bool selected;
  final bool dark;
  final double minWidth;

  @override
  State<_SeedButton> createState() => _SeedButtonState();
}

class _SeedButtonState extends State<_SeedButton> {
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV54');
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
      selected: widget.selected,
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

/// Sheet shell shared by the export and conflict sheets: solid
/// surface, petal top corners, drag handle, scrollable body.
Widget _sheetShell({
  required Key bodyKey,
  required SukoonV28Palette p,
  required List<Widget> children,
}) {
  return Container(
    key: bodyKey,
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
              ...children,
            ],
          ),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// 1. Five-room live scene island — five rooms transitioning together
// ---------------------------------------------------------------------------

/// One room's single scene transition for
/// [SukoonFiveRoomLiveIslandV54]: from [fromScene] at [fromTemp]°
/// to [toScene] at [toTemp]°, starting at [startMinute] (minute of
/// day, ٠–١٤٣٩) and ramping linearly over [durationMinutes].
class SukoonRoomSceneV54 {
  const SukoonRoomSceneV54({
    required this.name,
    required this.fromScene,
    required this.toScene,
    required this.fromTemp,
    required this.toTemp,
    required this.startMinute,
    required this.durationMinutes,
  });

  /// Arabic room name, e.g. «المعيشة».
  final String name;

  /// Scene being left, e.g. «صباح».
  final String fromScene;

  /// Scene being entered, e.g. «عمل».
  final String toScene;

  /// Temperature at the start of the ramp, °C.
  final double fromTemp;

  /// Temperature at the end of the ramp, °C.
  final double toTemp;

  /// Minute of day the ramp starts (wrapped into ٠–١٤٣٩).
  final int startMinute;

  /// Ramp length in minutes; ≤ ٠ means an instant switch.
  final int durationMinutes;

  /// Minute of day the ramp ends (wrapped into ٠–١٤٣٩).
  int get endMinute =>
      ((startMinute + (durationMinutes > 0 ? durationMinutes : 0)) % 1440 +
          1440) %
      1440;

  SukoonRoomSceneV54 copyWith({
    String? name,
    String? fromScene,
    String? toScene,
    double? fromTemp,
    double? toTemp,
    int? startMinute,
    int? durationMinutes,
  }) => SukoonRoomSceneV54(
    name: name ?? this.name,
    fromScene: fromScene ?? this.fromScene,
    toScene: toScene ?? this.toScene,
    fromTemp: fromTemp ?? this.fromTemp,
    toTemp: toTemp ?? this.toTemp,
    startMinute: startMinute ?? this.startMinute,
    durationMinutes: durationMinutes ?? this.durationMinutes,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomSceneV54 &&
      other.name == name &&
      other.fromScene == fromScene &&
      other.toScene == toScene &&
      other.fromTemp == fromTemp &&
      other.toTemp == toTemp &&
      other.startMinute == startMinute &&
      other.durationMinutes == durationMinutes;

  @override
  int get hashCode => Object.hash(
    name,
    fromScene,
    toScene,
    fromTemp,
    toTemp,
    startMinute,
    durationMinutes,
  );

  @override
  String toString() =>
      'SukoonRoomSceneV54($name, $fromScene→$toScene, '
      '$fromTemp°→$toTemp°, start $startMinute, $durationMinutes min)';
}

/// One room's live transition state at a minute, from
/// [sukoonFiveRoomTransitionV54].
class SukoonRoomTransitionStateV54 {
  const SukoonRoomTransitionStateV54({
    required this.room,
    required this.progress,
    required this.currentTemp,
    required this.inTransition,
    required this.elapsedMinutes,
    required this.remainingMinutes,
    required this.minutesToStart,
  });

  /// The room this state describes.
  final SukoonRoomSceneV54 room;

  /// Ramp progress ٠–١ (٠ before the start, ١ once finished).
  final double progress;

  /// Interpolated temperature now, °C.
  final double currentTemp;

  /// True while inside the ramp window [start, start+duration).
  final bool inTransition;

  /// Minutes since the ramp started (negative before it starts,
  /// clamped to the duration once finished).
  final int elapsedMinutes;

  /// Minutes until the ramp finishes (٠ when finished / not started
  /// reports the full duration).
  final int remainingMinutes;

  /// Minutes until the ramp starts (٠ once it has started).
  final int minutesToStart;

  /// Alias of [inTransition].
  bool get transitioning => inTransition;

  /// Alias of [inTransition].
  bool get isTransitioning => inTransition;

  /// True once the ramp has fully landed on [SukoonRoomSceneV54.toScene].
  bool get isDone => progress >= 1 && !inTransition;

  /// True before the ramp starts.
  bool get isPending => progress <= 0 && !inTransition;

  /// Arabic one-liner: «المعيشة: صباح ← عمل · ٢٣٫٠°».
  String get line =>
      '${room.name}: ${room.fromScene} ← ${room.toScene} · '
      '${_fmtTemp(currentTemp)}°';

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomTransitionStateV54 &&
      other.room == room &&
      other.progress == progress &&
      other.currentTemp == currentTemp &&
      other.inTransition == inTransition &&
      other.elapsedMinutes == elapsedMinutes &&
      other.remainingMinutes == remainingMinutes &&
      other.minutesToStart == minutesToStart;

  @override
  int get hashCode => Object.hash(
    room,
    progress,
    currentTemp,
    inTransition,
    elapsedMinutes,
    remainingMinutes,
    minutesToStart,
  );

  @override
  String toString() =>
      'SukoonRoomTransitionStateV54(${room.name}, '
      'progress: $progress, temp: $currentTemp, '
      'inTransition: $inTransition)';
}

/// All rooms' live transition state at one minute, from
/// [sukoonFiveRoomTransitionV54] — normally five rooms, but the
/// computation is honest for any count.
class SukoonFiveRoomTransitionV54 {
  const SukoonFiveRoomTransitionV54({
    required this.states,
    required this.nowMinute,
  });

  /// Per-room state, in input order.
  final List<SukoonRoomTransitionStateV54> states;

  /// The minute of day the state was computed at (wrapped ٠–١٤٣٩).
  final int nowMinute;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV54> get roomStates => states;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV54> get transitions => states;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV54> get perRoom => states;

  /// How many rooms are inside their ramp right now.
  int get transitioningCount =>
      states.where((SukoonRoomTransitionStateV54 s) => s.inTransition).length;

  /// True when EVERY room is transitioning at once (and there is at
  /// least one room) — the ramps really are happening together.
  bool get allTogether =>
      states.isNotEmpty && transitioningCount == states.length;

  /// Alias of [allTogether].
  bool get allTransitioning => allTogether;

  /// True when at least one room is transitioning now.
  bool get anyTransitioning => transitioningCount > 0;

  /// Mean ramp progress across rooms (٠ when empty).
  double get averageProgress => states.isEmpty
      ? 0
      : states.fold(
              0.0,
              (double a, SukoonRoomTransitionStateV54 e) => a + e.progress,
            ) /
            states.length;

  /// Room finishing soonest among those transitioning, else null.
  SukoonRoomTransitionStateV54? get finishingSoonest {
    SukoonRoomTransitionStateV54? best;
    for (final SukoonRoomTransitionStateV54 e in states) {
      if (!e.inTransition) continue;
      if (best == null || e.remainingMinutes < best.remainingMinutes) best = e;
    }
    return best;
  }

  /// Arabic summary: all together / some / none (pending or done).
  String get summary {
    if (states.isEmpty) return 'لا غرف بعد';
    if (allTogether) {
      return states.length == 5
          ? 'الغرف الخمس تنتقل الآن معًا'
          : 'كل الغرف تنتقل الآن معًا';
    }
    if (anyTransitioning) {
      final String names = <String>[
        for (final SukoonRoomTransitionStateV54 s in states)
          if (s.inTransition) s.room.name,
      ].join(' و');
      return 'تنتقل ${_arDigits(transitioningCount)} من '
          '${_arDigits(states.length)} غرف الآن — $names';
    }
    final List<SukoonRoomTransitionStateV54> pending =
        <SukoonRoomTransitionStateV54>[
          for (final SukoonRoomTransitionStateV54 s in states)
            if (s.isPending) s,
        ];
    if (pending.isNotEmpty) {
      pending.sort((a, b) => a.minutesToStart.compareTo(b.minutesToStart));
      return 'لا انتقال الآن — الأقرب ${pending.first.room.name} '
          'بعد ${_minutesText(pending.first.minutesToStart)}';
    }
    return 'اكتمل انتقال كل الغرف';
  }

  /// Alias of [summary].
  String get summaryAr => summary;

  @override
  bool operator ==(Object other) =>
      other is SukoonFiveRoomTransitionV54 &&
      other.nowMinute == nowMinute &&
      _listEq(other.states, states);

  @override
  int get hashCode => Object.hash(nowMinute, Object.hashAll(states));

  @override
  String toString() =>
      'SukoonFiveRoomTransitionV54(now: $nowMinute, '
      'transitioning: $transitioningCount/${states.length}, '
      'allTogether: $allTogether)';
}

/// The simultaneous live state of [rooms] at [nowMinute] (minute of
/// day, wrapped into ٠–١٤٣٩).
///
/// Each room ramps linearly from `fromTemp` to `toTemp` over
/// `[startMinute, startMinute + durationMinutes)`; a ramp crossing
/// midnight (start ٢٣:٣٠, duration ٦٠) is still in transition at
/// ٠٠:١٥. Before the start: progress ٠, temp `fromTemp`. At/after
/// the end: progress ١, temp `toTemp`. A duration ≤ ٠ is an instant
/// switch at the start minute (never in transition). Pure: same
/// input, same result.
SukoonFiveRoomTransitionV54 sukoonFiveRoomTransitionV54({
  required List<SukoonRoomSceneV54> rooms,
  required int nowMinute,
}) {
  final int now = ((nowMinute % 1440) + 1440) % 1440;
  final List<SukoonRoomTransitionStateV54> states =
      <SukoonRoomTransitionStateV54>[];
  for (final SukoonRoomSceneV54 room in rooms) {
    final int start = ((room.startMinute % 1440) + 1440) % 1440;
    final int duration = room.durationMinutes > 0 ? room.durationMinutes : 0;
    // Signed distance from the start, folded so a ramp crossing
    // midnight reads as small positive elapsed just after ٠٠:٠٠,
    // while a start later today reads as negative (pending).
    int elapsed = now - start;
    if (elapsed < -720) elapsed += 1440;
    if (elapsed > 720) elapsed -= 1440;
    final double progress;
    final bool inTransition;
    if (duration == 0) {
      progress = elapsed >= 0 ? 1 : 0;
      inTransition = false;
    } else if (elapsed < 0) {
      progress = 0;
      inTransition = false;
    } else if (elapsed >= duration) {
      progress = 1;
      inTransition = false;
    } else {
      progress = elapsed / duration;
      inTransition = true;
    }
    states.add(
      SukoonRoomTransitionStateV54(
        room: room,
        progress: progress,
        currentTemp: room.fromTemp + (room.toTemp - room.fromTemp) * progress,
        inTransition: inTransition,
        elapsedMinutes: duration == 0
            ? elapsed
            : elapsed.clamp(-1440, duration),
        remainingMinutes: inTransition
            ? duration - elapsed
            : (elapsed < 0 ? duration : 0),
        minutesToStart: elapsed < 0 ? -elapsed : 0,
      ),
    );
  }
  return SukoonFiveRoomTransitionV54(
    states: List<SukoonRoomTransitionStateV54>.unmodifiable(states),
    nowMinute: now,
  );
}

/// Five rooms' live transitions inside ONE black island.
///
/// The island (٩٢٪ width, centred, never clipped) stacks one row per
/// room under the [SukoonFiveRoomTransitionV54.summary] header:
/// name, «صباح ← عمل · ٢٣٫٠°», its own sage progress bar and the
/// minutes left (or until it starts). Each row is a ≥٤٨px tap target
/// (tap, Enter/Space; semantics button + selected) firing
/// [onRoomTap] with the room index; the tapped row stays selected.
/// Honest for fewer/more than five rooms — rows follow [rooms].
class SukoonFiveRoomLiveIslandV54 extends StatefulWidget {
  const SukoonFiveRoomLiveIslandV54({
    super.key,
    required this.rooms,
    required this.nowMinute,
    this.onRoomTap,
    this.dark = false,
  });

  /// The rooms transitioning (normally five).
  final List<SukoonRoomSceneV54> rooms;

  /// Minute of day carrying the live island.
  final int nowMinute;

  /// Fires with the tapped room's index in [rooms].
  final ValueChanged<int>? onRoomTap;
  final bool dark;

  @override
  State<SukoonFiveRoomLiveIslandV54> createState() =>
      _SukoonFiveRoomLiveIslandV54State();
}

class _SukoonFiveRoomLiveIslandV54State
    extends State<SukoonFiveRoomLiveIslandV54> {
  int _selected = 0;
  final Map<int, FocusNode> _focusNodes = <int, FocusNode>{};

  @override
  void dispose() {
    for (final FocusNode node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusFor(int index) => _focusNodes.putIfAbsent(
    index,
    () => FocusNode(debugLabel: 'SukoonFiveRoomLiveIslandV54-$index'),
  );

  void _tap(int index) {
    _focusFor(index).requestFocus();
    if (_selected != index) setState(() => _selected = index);
    HapticFeedback.selectionClick();
    widget.onRoomTap?.call(index);
  }

  KeyEventResult _onRoomKey(int index, FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.space ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _tap(index);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  String _stateText(SukoonRoomTransitionStateV54 s) {
    if (s.inTransition) {
      return '${_minutesText(s.remainingMinutes)} حتى ${s.room.toScene}';
    }
    if (s.isPending) return 'يبدأ بعد ${_minutesText(s.minutesToStart)}';
    return 'اكتمل — ${s.room.toScene}';
  }

  Widget _roomRow(
    SukoonV28Palette p,
    int index,
    SukoonRoomTransitionStateV54 s,
  ) {
    final bool selected = index == _selected;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.28)!;
    final String line = s.line;
    final String state = _stateText(s);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '$line، $state${selected ? '، محددة' : ''}',
      onTap: () => _tap(index),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(index),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(index, node, event),
          child: GestureDetector(
            key: ValueKey<String>('five-room-row-v54-$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _tap(index),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 8),
              decoration: BoxDecoration(
                color: selected
                    ? Color.lerp(p.island, p.onIsland, 0.14)!
                    : p.island,
                borderRadius: _petal(14),
                border: Border.all(
                  color: selected
                      ? p.accent
                      : Color.lerp(p.island, p.onIsland, 0.32)!,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      SukoonSeedMarkV26(
                        size: 8,
                        color: s.inTransition ? p.seed : mutedOnIsland,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          key: ValueKey<String>('five-room-line-v54-$index'),
                          line,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(
                            p.onIsland,
                          ).copyWith(fontWeight: FontWeight.w800, height: 1.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_arDigits((s.progress * 100).round())}٪',
                        maxLines: 1,
                        style: SukoonTypeScaleV26.caption(p.accent)
                            .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          key: ValueKey<String>(
                            'five-room-progress-v54-$index',
                          ),
                          height: 8,
                          decoration: BoxDecoration(
                            color: Color.lerp(p.island, p.onIsland, 0.18)!,
                            borderRadius: _petal(4),
                          ),
                          child: FractionallySizedBox(
                            alignment: AlignmentDirectional.centerStart,
                            widthFactor: _clamp01(s.progress),
                            child: Container(
                              decoration: BoxDecoration(
                                color: p.accent,
                                borderRadius: _petal(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          key: ValueKey<String>('five-room-state-v54-$index'),
                          state,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(mutedOnIsland)
                              .copyWith(height: 1.5),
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

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonFiveRoomTransitionV54 result = sukoonFiveRoomTransitionV54(
      rooms: widget.rooms,
      nowMinute: widget.nowMinute,
    );
    if (_selected >= result.states.length && result.states.isNotEmpty) {
      _selected = result.states.length - 1;
    }
    final String islandLabel = <String>[
      result.summary,
      for (final SukoonRoomTransitionStateV54 s in result.states)
        '${s.line}، ${_stateText(s)}',
    ].join('، ');

    return Align(
      alignment: Alignment.center,
      child: FractionallySizedBox(
        widthFactor: 0.92,
        child: Semantics(
          container: true,
          liveRegion: true,
          label: islandLabel,
          child: Container(
            key: const ValueKey<String>('five-room-island-v54'),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: p.island,
              borderRadius: _petal(20),
              border: Border.all(
                color: Color.lerp(p.island, p.onIsland, 0.32)!,
              ),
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
                        key: const ValueKey<String>('five-room-summary-v54'),
                        result.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SukoonTypeScaleV26.caption(
                          Color.lerp(p.onIsland, p.island, 0.2)!,
                        ).copyWith(fontWeight: FontWeight.w800, height: 1.5),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      key: const ValueKey<String>('five-room-clock-v54'),
                      'الآن ${_fmtMinute(widget.nowMinute)}',
                      maxLines: 1,
                      style: SukoonTypeScaleV26.caption(p.accent)
                          .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (result.states.isEmpty)
                  Text(
                    'لا غرف بعد — أضف غرفة لترى انتقالها هنا',
                    style: SukoonTypeScaleV26.body(p.onIsland),
                  )
                else
                  for (int i = 0; i < result.states.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(height: 8),
                    _roomRow(p, i, result.states[i]),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Range compare export bundle + Arabic README — one host call
// ---------------------------------------------------------------------------

/// One named file inside a [SukoonExportBundleReadmeV54]: [name]
/// (e.g. `sukoon-compare.csv`), [mime] (e.g. `text/csv`) and its
/// full text [content]. The library only describes files; the host
/// app decides where they go — the library writes no files itself.
class SukoonBundleFileV54 {
  const SukoonBundleFileV54({
    required this.name,
    required this.mime,
    required this.content,
  });

  final String name;
  final String mime;
  final String content;

  /// Alias of [name] (v50/v51 export-file naming).
  String get filename => name;

  /// Alias of [mime] (v50/v51 export-file naming).
  String get mimeType => mime;

  SukoonBundleFileV54 copyWith({String? name, String? mime, String? content}) =>
      SukoonBundleFileV54(
        name: name ?? this.name,
        mime: mime ?? this.mime,
        content: content ?? this.content,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBundleFileV54 &&
      other.name == name &&
      other.mime == mime &&
      other.content == content;

  @override
  int get hashCode => Object.hash(name, mime, content);

  @override
  String toString() =>
      'SukoonBundleFileV54($name, $mime, ${content.length} chars)';
}

/// FNV-1a 32-bit checksum of [content] as 8 hex digits.
/// Deterministic integrity tag for the manifest — NOT a
/// cryptographic signature; it catches accidental corruption.
String sukoonBundleChecksumV54(String content) {
  int hash = 0x811c9dc5;
  for (final int byte in utf8.encode(content)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// UTF-8 byte length of [content] (what a host file will weigh).
int sukoonBundleBytesV54(String content) => utf8.encode(content).length;

/// Verify a bundle against its own manifest: `README.md` is
/// present and listed, every listed file exists with matching byte
/// size and checksum (a tampered README is caught exactly like a
/// tampered CSV), shares sum to ١٠٠٠٠ when anything is in range.
/// Returns Arabic issue lines; empty means the bundle is intact.
List<String> sukoonVerifyBundleManifestV54(SukoonExportBundleReadmeV54 bundle) {
  final List<String> issues = <String>[];
  final Map<String, Object?> manifest = bundle.manifestMap;
  if (manifest.isEmpty) return <String>['البيان غير قابل للقراءة'];
  final Object? filesRaw = manifest['files'];
  if (filesRaw is! List) return <String>['البيان بلا قائمة ملفات'];
  final bool readmeInFiles = bundle.files.any(
    (SukoonBundleFileV54 f) => f.name == 'README.md',
  );
  final bool readmeInManifest = filesRaw.any(
    (Object? e) => e is Map && e['name'] == 'README.md',
  );
  if (!readmeInFiles) issues.add('ملف مفقود: README.md');
  if (!readmeInManifest) issues.add('البيان لا يذكر README.md');
  for (final Object? entry in filesRaw) {
    if (entry is! Map) continue;
    final String name = '${entry['name']}';
    final SukoonBundleFileV54? file = bundle.files
        .where((SukoonBundleFileV54 f) => f.name == name)
        .firstOrNull;
    if (file == null) {
      issues.add('ملف مفقود: $name');
      continue;
    }
    if (entry['self'] == true) continue;
    if (entry['bytes'] != sukoonBundleBytesV54(file.content)) {
      issues.add('حجم مختلف: $name');
    }
    if (entry['checksum'] != sukoonBundleChecksumV54(file.content)) {
      issues.add('بصمة مختلفة: $name');
    }
  }
  final Object? shareTotal = manifest['shareBasisPointsTotal'];
  final Object? totalInRange = manifest['totalInRange'];
  if (totalInRange is int && totalInRange > 0 && shareTotal != 10000) {
    issues.add('مجموع الحصص ليس ١٠٠٠٠');
  }
  return issues;
}

/// A self-describing export bundle: an Arabic `README.md`
/// explaining the bundle, the same comparison as CSV + Markdown,
/// and `manifest.json` — handed to the host adapter in ONE
/// callback. [manifestJson] is exactly the manifest file's
/// content, kept beside [files] so hosts can read it without
/// searching the list.
class SukoonExportBundleReadmeV54 {
  const SukoonExportBundleReadmeV54({
    required this.files,
    required this.manifestJson,
  });

  /// Exactly four files from [sukoonCompareBundleReadmeV54]:
  /// `README.md` first, then CSV, Markdown, and the JSON manifest.
  final List<SukoonBundleFileV54> files;

  /// The manifest document, identical to the manifest file's content.
  final String manifestJson;

  /// The CSV file (`text/csv`).
  SukoonBundleFileV54 get csv =>
      files.firstWhere((SukoonBundleFileV54 f) => f.mime == 'text/csv');

  /// The Arabic `README.md` explaining the bundle.
  SukoonBundleFileV54 get readme =>
      files.firstWhere((SukoonBundleFileV54 f) => f.name == 'README.md');

  /// The comparison Markdown file (not the README).
  SukoonBundleFileV54 get markdown => files.firstWhere(
    (SukoonBundleFileV54 f) =>
        f.mime == 'text/markdown' && f.name != 'README.md',
  );

  /// Alias of [markdown].
  SukoonBundleFileV54 get comparisonMarkdown => markdown;

  /// The JSON manifest file (`application/json`).
  SukoonBundleFileV54 get manifest =>
      files.firstWhere((SukoonBundleFileV54 f) => f.mime == 'application/json');

  /// The manifest parsed back into a map (empty map if unparsable).
  Map<String, Object?> get manifestMap {
    try {
      final Object? decoded = jsonDecode(manifestJson);
      if (decoded is Map) {
        return <String, Object?>{
          for (final MapEntry<dynamic, dynamic> e in decoded.entries)
            e.key.toString(): e.value,
        };
      }
    } on FormatException {
      // Fall through to the empty map: a hand-built bundle may carry
      // any manifest text; parsing must never throw at the host.
    }
    return const <String, Object?>{};
  }

  /// All filenames, in bundle order.
  List<String> get filenames => <String>[
    for (final SukoonBundleFileV54 file in files) file.name,
  ];

  /// «README.md + sukoon-compare.csv + sukoon-compare.md +
  /// manifest.json».
  String get joinedNames => filenames.join(' + ');

  /// Total content length across all files, in characters.
  int get totalChars =>
      files.fold(0, (int sum, SukoonBundleFileV54 f) => sum + f.content.length);

  @override
  bool operator ==(Object other) =>
      other is SukoonExportBundleReadmeV54 &&
      other.manifestJson == manifestJson &&
      _listEq(other.files, files);

  @override
  int get hashCode => Object.hash(manifestJson, Object.hashAll(files));

  @override
  String toString() =>
      'SukoonExportBundleReadmeV54($joinedNames, $totalChars chars)';
}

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

/// CSV cell: quote when the value carries a comma, quote or newline.
String _csvCell(String value) =>
    (value.contains(',') || value.contains('"') || value.contains('\n'))
    ? '"${value.replaceAll('"', '""')}"'
    : value;

/// Deterministic JSON number: whole doubles as ints, else the raw
/// double (Dart's encoder is stable for the same input).
Object _jsonNumber(double v) => _isWhole(v) ? v.round() : v;

/// Latin-digit plain number for machine files.
String _plainNumber(double v) => _isWhole(v)
    ? v.round().toString()
    : v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');

/// The period comparison over `[rangeStart, rangeEnd]` as a
/// four-file, self-describing bundle.
///
/// Files: `README.md` (`text/markdown`, Arabic: what each file is,
/// the range, the periods, and the honest limits of the FNV
/// checksum — an integrity tag, NOT a signature — plus the
/// anti-slop skill path `skills/design-director-pro/`),
/// `[baseName].csv` (`text/csv`, machine headers, Latin digits),
/// `[baseName].md` (`text/markdown`, Arabic table) and
/// `manifest.json` (`application/json`) — all agreeing on the
/// per-period counts inside the range and their basis-point shares
/// (summing to exactly ١٠٠٠٠ whenever anything is in range). The
/// manifest carries the title, unit, range, period/total counts,
/// shares and the file list — README included, with its byte size
/// and checksum, so [sukoonVerifyBundleManifestV54] catches a
/// tampered README. Deterministic: no timestamp, no randomness —
/// same input, same bundle, byte for byte.
///
/// [baseName] is trimmed, a trailing `.csv` / `.md` / `.json` is
/// stripped so extensions never double, and path-hostile characters
/// (`/ \ : * ? " < > |`) become `-`. Throws [ArgumentError] when
/// [rangeEnd] < [rangeStart], when [title] is blank, or when nothing
/// usable remains of [baseName].
SukoonExportBundleReadmeV54 sukoonCompareBundleReadmeV54({
  required String title,
  required List<SukoonPeriodDataV49> periods,
  required double rangeStart,
  required double rangeEnd,
  required String unit,
  String baseName = 'sukoon-compare',
}) {
  if (title.trim().isEmpty) {
    throw ArgumentError.value(title, 'title', 'must name the comparison');
  }
  if (rangeEnd < rangeStart) {
    throw ArgumentError.value(
      rangeEnd,
      'rangeEnd',
      'must not be below rangeStart',
    );
  }
  String base = baseName.trim();
  final String lower = base.toLowerCase();
  for (final String ext in const <String>['.csv', '.md', '.json']) {
    if (lower.endsWith(ext)) {
      base = base.substring(0, base.length - ext.length).trim();
      break;
    }
  }
  base = base.replaceAll(RegExp(r'[/\\:*?"<>|]'), '-').trim();
  if (base.isEmpty) {
    throw ArgumentError.value(baseName, 'baseName', 'must name the files');
  }

  final List<int> counts = <int>[
    for (final SukoonPeriodDataV49 period in periods)
      _countInRange(period.values, rangeStart, rangeEnd),
  ];
  final List<int> shares = _sharesBasisPoints(counts);
  final int totalInRange = counts.fold(0, (int s, int c) => s + c);
  final int totalValues = periods.fold(
    0,
    (int s, SukoonPeriodDataV49 p) => s + p.values.length,
  );
  final int shareTotal = shares.fold(0, (int s, int c) => s + c);

  final String csvName = '$base.csv';
  final String mdName = '$base.md';
  const String manifestName = 'manifest.json';

  final StringBuffer csv = StringBuffer()
    ..writeln(
      'period,count,total,share_basis_points,share_percent,'
      'unit,range_start,range_end',
    );
  for (int i = 0; i < periods.length; i++) {
    csv.writeln(
      <String>[
        _csvCell(periods[i].label),
        counts[i].toString(),
        periods[i].values.length.toString(),
        shares[i].toString(),
        (shares[i] / 100).toStringAsFixed(2),
        _csvCell(unit),
        _plainNumber(rangeStart),
        _plainNumber(rangeEnd),
      ].join(','),
    );
  }

  final String rangeText =
      '${_fmtNumber(rangeStart)} – ${_fmtNumber(rangeEnd)}'
      '${unit.isEmpty ? '' : ' $unit'}';
  final StringBuffer md = StringBuffer()
    ..writeln('# ${title.trim()}')
    ..writeln()
    ..writeln('النطاق: $rangeText')
    ..writeln()
    ..writeln('| الفترة | داخل النطاق | الكل | الحصة |')
    ..writeln('| --- | ---: | ---: | ---: |');
  for (int i = 0; i < periods.length; i++) {
    md.writeln(
      '| ${periods[i].label.replaceAll('|', '¦')} | '
      '${_arDigits(counts[i])} | ${_arDigits(periods[i].values.length)} | '
      '${_fmtBasisPoints(shares[i])} |',
    );
  }
  md
    ..writeln()
    ..writeln(
      'المجموع داخل النطاق: ${_arDigits(totalInRange)} من '
      '${_arDigits(totalValues)}',
    );

  final String csvContent = csv.toString();
  final String mdContent = md.toString();
  const String readmeName = 'README.md';
  final StringBuffer readme = StringBuffer()
    ..writeln('# حزمة مقارنة الفترات — ${title.trim()}')
    ..writeln()
    ..writeln(
      'هذه الحزمة من مكتبة Sukoon UI. اقرأ هذا الملف أولًا: '
      'يشرح كل ملف، والنطاق، والفترات، وحدود بصمة التحقق بصراحة.',
    )
    ..writeln()
    ..writeln('## النطاق والفترات')
    ..writeln()
    ..writeln('- النطاق: $rangeText')
    ..writeln('- عدد الفترات: ${_arDigits(periods.length)}')
    ..writeln(
      '- داخل النطاق: ${_arDigits(totalInRange)} من '
      '${_arDigits(totalValues)} قيمة',
    );
  for (int i = 0; i < periods.length; i++) {
    readme.writeln(
      '- ${periods[i].label}: ${_arDigits(counts[i])} من '
      '${_arDigits(periods[i].values.length)} داخل النطاق، '
      'الحصة ${_fmtBasisPoints(shares[i])}',
    );
  }
  readme
    ..writeln()
    ..writeln('## الملفات')
    ..writeln()
    ..writeln('- `README.md` — هذا الشرح بالعربية.')
    ..writeln(
      '- `$csvName` — جدول آلي (CSV) بأعمدة إنجليزية وأرقام لاتينية: '
      'الفترة، العدد داخل النطاق، الكل، الحصة بنقاط الأساس والنسبة.',
    )
    ..writeln('- `$mdName` — نفس المقارنة جدولًا عربيًا للقراءة والمشاركة.')
    ..writeln(
      '- `$manifestName` — بيان آلي (JSON): العنوان والوحدة والنطاق '
      'والفترات والحصص وقائمة الملفات بأحجامها وبصماتها.',
    )
    ..writeln()
    ..writeln('## بصمة التحقق — بصراحة')
    ..writeln()
    ..writeln(
      'البصمة FNV-1a بطول ٣٢ بت: وسم سلامة يكشف التلف أو التعديل '
      'العرضي عند المقارنة بالبيان، وهي ليست توقيعًا رقميًا ولا '
      'تثبت مصدر الملف ولا تمنع تعديلًا مقصودًا يعيد حسابها. '
      'البيان لا يبصم نفسه، لكنه يبصم هذا الـREADME وملفي البيانات، '
      'فأي عبث بأيٍّ منها يظهر عند التحقق.',
    )
    ..writeln()
    ..writeln('## مهارة مكافحة السلوب')
    ..writeln()
    ..writeln(
      'قواعد التصميم التي بُنيت بها هذه الحزمة مدمجة في المكتبة عند '
      '`skills/design-director-pro/` — ابدأ من '
      '`skills/design-director-pro/SKILL.md` قبل أي واجهة: أسطح '
      'صلبة هادئة، زجاج وظيفي فقط، لون مميز واحد، بلا توهج ولا '
      'تدرّج ولا إيموجي كأيقونات، عربي RTL أولًا.',
    )
    ..writeln()
    ..writeln(
      'الحزمة حتمية: بلا طابع زمني وبلا عشوائية — نفس المدخلات '
      'تعطي نفس الملفات بايتًا ببايت.',
    );
  final String readmeContent = readme.toString();
  // Insertion-ordered map + fixed indent: byte-stable output.
  final Map<String, Object?> manifest = <String, Object?>{
    'schema': 'sukoon.compare-bundle/54',
    'title': title.trim(),
    'unit': unit,
    'range': <String, Object?>{
      'start': _jsonNumber(rangeStart),
      'end': _jsonNumber(rangeEnd),
    },
    'periodCount': periods.length,
    'totalInRange': totalInRange,
    'totalValues': totalValues,
    'shareBasisPointsTotal': shareTotal,
    'periods': <Map<String, Object?>>[
      for (int i = 0; i < periods.length; i++)
        <String, Object?>{
          'label': periods[i].label,
          'count': counts[i],
          'total': periods[i].values.length,
          'shareBasisPoints': shares[i],
        },
    ],
    'checksumAlgorithm': 'fnv1a-32',
    'readme': readmeName,
    'files': <Map<String, Object?>>[
      <String, Object?>{
        'name': readmeName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV54(readmeContent),
        'checksum': sukoonBundleChecksumV54(readmeContent),
      },
      <String, Object?>{
        'name': csvName,
        'mime': 'text/csv',
        'bytes': sukoonBundleBytesV54(csvContent),
        'checksum': sukoonBundleChecksumV54(csvContent),
      },
      <String, Object?>{
        'name': mdName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV54(mdContent),
        'checksum': sukoonBundleChecksumV54(mdContent),
      },
      // The manifest cannot checksum itself; hosts verify the
      // README and the two data files against it (see
      // sukoonVerifyBundleManifestV54).
      <String, Object?>{
        'name': manifestName,
        'mime': 'application/json',
        'self': true,
      },
    ],
  };
  final String manifestJson =
      '${const JsonEncoder.withIndent('  ').convert(manifest)}\n';

  return SukoonExportBundleReadmeV54(
    files: List<SukoonBundleFileV54>.unmodifiable(<SukoonBundleFileV54>[
      SukoonBundleFileV54(
        name: readmeName,
        mime: 'text/markdown',
        content: readmeContent,
      ),
      SukoonBundleFileV54(name: csvName, mime: 'text/csv', content: csvContent),
      SukoonBundleFileV54(
        name: mdName,
        mime: 'text/markdown',
        content: mdContent,
      ),
      SukoonBundleFileV54(
        name: manifestName,
        mime: 'application/json',
        content: manifestJson,
      ),
    ]),
    manifestJson: manifestJson,
  );
}

/// Dual-seed range compare (up to four periods) exporting a
/// self-describing bundle with an Arabic README.
///
/// Solid calm surface: the range readout, one ledger row per period
/// (label, count inside the range, sage share bar), and a dual-seed
/// track — seeds never cross (one step of daylight), drag or
/// keyboard arrows (each seed its own semantics slider, RTL
/// honoured). The button opens the sheet: a draft range with ±
/// steppers, the counts/shares table (summing to ١٠٠٠٠), the four
/// filenames, the README + manifest previews, and ONE export
/// button that
/// builds [sukoonCompareBundleReadmeV54] from the draft and hands it
/// to the host adapter [onExport] in a single call. «تأكيد» applies
/// the draft range to the surface, «إلغاء» discards it. The library
/// writes no files.
class SukoonRangeCompareBundleReadmeV54 extends StatefulWidget {
  const SukoonRangeCompareBundleReadmeV54({
    super.key,
    this.title = 'مقارنة الفترات',
    required this.periods,
    required this.min,
    required this.max,
    required this.unit,
    required this.onExport,
    this.dark = false,
  }) : assert(max > min, 'max must exceed min');

  /// Comparison title carried into the Markdown + manifest.
  final String title;

  /// Up to four periods (extra periods are ignored on the surface).
  final List<SukoonPeriodDataV49> periods;
  final double min;
  final double max;

  /// Unit label carried into the range text and the exported files.
  final String unit;

  /// Host adapter receiving each exported bundle — README, CSV,
  /// Markdown and manifest together, in one call. Saving/sharing
  /// them is the host's job.
  final ValueChanged<SukoonExportBundleReadmeV54> onExport;
  final bool dark;

  /// Basis-point shares, largest remainder — see
  /// [sukoonCompareBundleReadmeV54].
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareBundleReadmeV54> createState() =>
      _SukoonRangeCompareBundleReadmeV54State();
}

class _SukoonRangeCompareBundleReadmeV54State
    extends State<SukoonRangeCompareBundleReadmeV54> {
  late double _start;
  late double _end;
  SukoonExportBundleReadmeV54? _lastBundle;

  List<SukoonPeriodDataV49> get _periods => widget.periods.length <= 4
      ? widget.periods
      : widget.periods.sublist(0, 4);

  double get _span => widget.max - widget.min;
  double get _step => _span >= 20 ? 1 : _span / 20;

  @override
  void initState() {
    super.initState();
    // Start on the middle three-fifths so counts read immediately.
    _start = _snap(widget.min + _span * 0.2, _step);
    _end = _snap(widget.max - _span * 0.2, _step);
    final (double start, double end) = _separated(_start, _end);
    _start = start;
    _end = end;
  }

  @override
  void didUpdateWidget(SukoonRangeCompareBundleReadmeV54 old) {
    super.didUpdateWidget(old);
    if (widget.min != old.min || widget.max != old.max) {
      _start = _start.clamp(widget.min, widget.max);
      _end = _end.clamp(widget.min, widget.max);
      final (double start, double end) = _separated(_start, _end);
      _start = start;
      _end = end;
    }
  }

  (double, double) _separated(double start, double end) {
    if (end - start >= _step) return (start, end);
    final double nextEnd = math.min(widget.max, start + _step);
    return (math.min(start, nextEnd - _step), nextEnd);
  }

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

  String _rangeText(double start, double end) {
    final String base = '${_fmtNumber(start)} – ${_fmtNumber(end)}';
    return widget.unit.isEmpty ? base : '$base ${widget.unit}';
  }

  void _applyRange(double start, double end, {int? seed}) {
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
  }

  void _moveSeed(int seed, double raw) {
    if (seed == 0) {
      _applyRange(raw, _end, seed: 0);
    } else {
      _applyRange(_start, raw, seed: 1);
    }
  }

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final (double, double)? confirmed =
        await showModalBottomSheet<(double, double)>(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0x00000000),
          builder: (BuildContext sheetContext) => _RangeBundleReadmeSheetBody(
            title: widget.title,
            initialStart: _start,
            initialEnd: _end,
            periods: _periods,
            min: widget.min,
            max: widget.max,
            step: _step,
            unit: widget.unit,
            dark: widget.dark,
            clampSpan: _clampedSpan,
            onExport: (SukoonExportBundleReadmeV54 bundle) {
              if (mounted) setState(() => _lastBundle = bundle);
              widget.onExport(bundle);
            },
          ),
        );
    if (confirmed != null && mounted) {
      _applyRange(confirmed.$1, confirmed.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final List<SukoonPeriodDataV49> periods = _periods;
    final String rangeText = _rangeText(_start, _end);
    final List<int> counts = <int>[
      for (final SukoonPeriodDataV49 period in periods)
        _countInRange(period.values, _start, _end),
    ];
    final List<int> shares = _sharesBasisPoints(counts);

    return Column(
      key: const ValueKey<String>('range-compare-bundle-readme-v54'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                label: '${widget.title}، النطاق المحدد: $rangeText',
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
        const SizedBox(height: 6),
        _RangeTrackV54(
          trackKey: const ValueKey<String>('range-compare-track-v54'),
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
          if (i > 0) const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            label:
                '${periods[i].label}: داخل النطاق ${_arDigits(counts[i])} '
                'من ${_arDigits(periods[i].values.length)}، '
                'الحصة ${_fmtBasisPoints(shares[i])}',
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          periods[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(
                            i == 0 ? p.ink : p.muted,
                          ).copyWith(fontWeight: FontWeight.w700, height: 1.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          key: ValueKey<String>('range-compare-count-v54-$i'),
                          '${_arDigits(counts[i])} من '
                          '${_arDigits(periods[i].values.length)} · '
                          '${_fmtBasisPoints(shares[i])}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.body(p.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: Color.lerp(p.accent, p.surface, 0.82)!,
                      borderRadius: _petal(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: shares[i] / 10000,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color.lerp(p.accent, p.surface, i * 0.16)!,
                          borderRadius: _petal(3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v54'),
          label: 'قارن وصدّر حزمة مع README',
          semanticLabel:
              'فتح ورقة مقارنة الفترات وتصدير حزمة README وCSV وMarkdown '
              'ومانيفست JSON',
          background: p.buttonBackground,
          foreground: p.buttonForeground,
          dark: widget.dark,
          onTap: _openSheet,
        ),
        if (_lastBundle != null) ...<Widget>[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            label: 'آخر حزمة مُصدَّرة: ${_lastBundle!.joinedNames}',
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'range-compare-bundle-filenames-v54',
                ),
                'تم تصدير الحزمة: ${_lastBundle!.joinedNames}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.accent)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Dual-seed track: 56px strip, seeds stop one step short of each
/// other, each its own semantics slider with keyboard arrows (left
/// increases in RTL).
class _RangeTrackV54 extends StatefulWidget {
  const _RangeTrackV54({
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
  State<_RangeTrackV54> createState() => _RangeTrackV54State();
}

class _RangeTrackV54State extends State<_RangeTrackV54> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV54');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV54');

  @override
  void dispose() {
    _focusStart.dispose();
    _focusEnd.dispose();
    super.dispose();
  }

  double get _span => widget.max - widget.min;
  double _fractionOf(double v) => _clamp01((v - widget.min) / _span);

  KeyEventResult _onSeedKey(int seed, FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double current = seed == 0 ? widget.start : widget.end;
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      widget.onMoveSeed(seed, current + (rtl ? widget.step : -widget.step));
    } else if (key == LogicalKeyboardKey.arrowRight) {
      widget.onMoveSeed(seed, current + (rtl ? -widget.step : widget.step));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      widget.onMoveSeed(seed, current + widget.step);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      widget.onMoveSeed(seed, current - widget.step);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        double valueAt(double dx) {
          final double fraction = rtl
              ? 1 - _clamp01(dx / width)
              : _clamp01(dx / width);
          return _snap(widget.min + fraction * _span, widget.step);
        }

        int nearestSeed(double value) =>
            (value - widget.start).abs() <= (value - widget.end).abs() ? 0 : 1;

        Widget seed(int index, double value, FocusNode focus) {
          final double fraction = _fractionOf(value);
          final double left = (rtl ? 1 - fraction : fraction) * width;
          return Positioned(
            left: (left - 24).clamp(0, math.max(width - 48, 0)),
            top: 4,
            child: Semantics(
              container: true,
              slider: true,
              label: index == 0 ? 'بداية النطاق' : 'نهاية النطاق',
              value: _fmtNumber(value),
              increasedValue: _fmtNumber(value + widget.step),
              decreasedValue: _fmtNumber(value - widget.step),
              onIncrease: () => widget.onMoveSeed(index, value + widget.step),
              onDecrease: () => widget.onMoveSeed(index, value - widget.step),
              child: ExcludeSemantics(
                child: Focus(
                  focusNode: focus,
                  onKeyEvent: (FocusNode node, KeyEvent event) =>
                      _onSeedKey(index, node, event),
                  child: GestureDetector(
                    key: ValueKey<String>('range-compare-seed-v54-$index'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      setState(() => _active = index);
                      focus.requestFocus();
                    },
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: _active == index ? p.accent : p.surface,
                            borderRadius: _petal(11),
                            border: Border.all(color: p.accent, width: 2),
                          ),
                          child: Center(
                            child: SukoonSeedMarkV26(size: 7, color: p.seed),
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

        final double startFraction = _fractionOf(widget.start);
        final double endFraction = _fractionOf(widget.end);
        final double fillLeft = (rtl ? 1 - endFraction : startFraction) * width;
        final double fillWidth = (endFraction - startFraction) * width;
        return GestureDetector(
          key: widget.trackKey,
          behavior: HitTestBehavior.opaque,
          onHorizontalDragDown: (DragDownDetails d) {
            final double value = valueAt(d.localPosition.dx);
            _active = nearestSeed(value);
            (_active == 0 ? _focusStart : _focusEnd).requestFocus();
          },
          onHorizontalDragUpdate: (DragUpdateDetails d) {
            widget.onMoveSeed(_active, valueAt(d.localPosition.dx));
          },
          onTapDown: (TapDownDetails d) {
            final double value = valueAt(d.localPosition.dx);
            final int seedIndex = nearestSeed(value);
            setState(() => _active = seedIndex);
            (seedIndex == 0 ? _focusStart : _focusEnd).requestFocus();
            widget.onMoveSeed(seedIndex, value);
          },
          child: SizedBox(
            height: 56,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  top: 24,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Color.lerp(p.accent, p.surface, 0.82)!,
                      borderRadius: _petal(4),
                    ),
                  ),
                ),
                Positioned(
                  left: fillLeft,
                  top: 24,
                  child: Container(
                    width: math.max(fillWidth, 0),
                    height: 8,
                    decoration: BoxDecoration(
                      color: Color.lerp(p.accent, p.surface, 0.38)!,
                      borderRadius: _petal(4),
                    ),
                  ),
                ),
                seed(0, widget.start, _focusStart),
                seed(1, widget.end, _focusEnd),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Sheet body: draft range steppers, counts/shares table, filenames,
/// manifest preview, one export button, confirm / cancel.
class _RangeBundleReadmeSheetBody extends StatefulWidget {
  const _RangeBundleReadmeSheetBody({
    required this.title,
    required this.initialStart,
    required this.initialEnd,
    required this.periods,
    required this.min,
    required this.max,
    required this.step,
    required this.unit,
    required this.dark,
    required this.clampSpan,
    required this.onExport,
  });

  final String title;
  final double initialStart;
  final double initialEnd;
  final List<SukoonPeriodDataV49> periods;
  final double min;
  final double max;
  final double step;
  final String unit;
  final bool dark;
  final (double, double) Function(double, double, {int? seed}) clampSpan;
  final ValueChanged<SukoonExportBundleReadmeV54> onExport;

  @override
  State<_RangeBundleReadmeSheetBody> createState() =>
      _RangeBundleReadmeSheetBodyState();
}

class _RangeBundleReadmeSheetBodyState
    extends State<_RangeBundleReadmeSheetBody> {
  late double _start = widget.initialStart;
  late double _end = widget.initialEnd;
  SukoonExportBundleReadmeV54? _exported;

  void _stepSeed(int seed, double delta) {
    final (double start, double end) = seed == 0
        ? widget.clampSpan(_start + delta, _end, seed: 0)
        : widget.clampSpan(_start, _end + delta, seed: 1);
    if (start == _start && end == _end) return;
    setState(() {
      _start = start;
      _end = end;
      _exported = null;
    });
    HapticFeedback.selectionClick();
  }

  SukoonExportBundleReadmeV54 _bundle() => sukoonCompareBundleReadmeV54(
    title: widget.title,
    periods: widget.periods,
    rangeStart: _start,
    rangeEnd: _end,
    unit: widget.unit,
  );

  void _export() {
    final SukoonExportBundleReadmeV54 bundle = _bundle();
    setState(() => _exported = bundle);
    HapticFeedback.selectionClick();
    widget.onExport(bundle);
  }

  Widget _stepper(
    SukoonV28Palette p, {
    required int seed,
    required String label,
    required double value,
  }) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            '$label: ${_fmtNumber(value)}'
            '${widget.unit.isEmpty ? '' : ' ${widget.unit}'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.body(p.ink)
                .copyWith(fontWeight: FontWeight.w700, height: 1.5),
          ),
        ),
        _SeedButton(
          buttonKey: ValueKey<String>('range-sheet-seed$seed-down-v54'),
          label: '−',
          semanticLabel: 'إنقاص $label',
          background: p.surface,
          foreground: p.accent,
          borderColor: p.hairline,
          dark: widget.dark,
          minWidth: 48,
          onTap: () => _stepSeed(seed, -widget.step),
        ),
        const SizedBox(width: 8),
        _SeedButton(
          buttonKey: ValueKey<String>('range-sheet-seed$seed-up-v54'),
          label: '+',
          semanticLabel: 'زيادة $label',
          background: p.surface,
          foreground: p.accent,
          borderColor: p.hairline,
          dark: widget.dark,
          minWidth: 48,
          onTap: () => _stepSeed(seed, widget.step),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final List<int> counts = <int>[
      for (final SukoonPeriodDataV49 period in widget.periods)
        _countInRange(period.values, _start, _end),
    ];
    final List<int> shares = _sharesBasisPoints(counts);
    final SukoonExportBundleReadmeV54 preview = _bundle();

    return _sheetShell(
      bodyKey: const ValueKey<String>('range-compare-sheet-v54'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _stepper(p, seed: 0, label: 'بداية النطاق', value: _start),
        const SizedBox(height: 8),
        _stepper(p, seed: 1, label: 'نهاية النطاق', value: _end),
        const SizedBox(height: 12),
        for (int i = 0; i < widget.periods.length; i++) ...<Widget>[
          if (i > 0) Container(height: 1, color: p.hairline),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    widget.periods[i].label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.body(p.ink)
                        .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                  ),
                ),
                Text(
                  key: ValueKey<String>('range-sheet-count-v54-$i'),
                  '${_arDigits(counts[i])} من '
                  '${_arDigits(widget.periods[i].values.length)} · '
                  '${_fmtBasisPoints(shares[i])}',
                  maxLines: 1,
                  style: SukoonTypeScaleV26.body(p.muted),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 8),
        Semantics(
          label: 'ملفات الحزمة: ${preview.joinedNames}',
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('range-sheet-filenames-v54'),
              preview.joinedNames,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.caption(p.accent)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'README.md — شرح الحزمة بالعربية',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SukoonTypeScaleV26.body(p.ink)
              .copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(maxHeight: 150),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Color.lerp(p.accent, p.surface, 0.9)!,
            borderRadius: _petal(14),
            border: Border.all(color: p.hairline),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              preview.readme.content,
              key: const ValueKey<String>('range-sheet-readme-v54'),
              style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          constraints: const BoxConstraints(maxHeight: 180),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Color.lerp(p.accent, p.surface, 0.9)!,
            borderRadius: _petal(14),
            border: Border.all(color: p.hairline),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              preview.manifestJson,
              key: const ValueKey<String>('range-sheet-manifest-v54'),
              style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-sheet-export-v54'),
          label: 'تصدير الحزمة مع README',
          semanticLabel:
              'تصدير حزمة README وCSV وMarkdown ومانيفست JSON إلى '
              'التطبيق المضيف',
          background: p.buttonBackground,
          foreground: p.buttonForeground,
          dark: widget.dark,
          onTap: _export,
        ),
        if (_exported != null) ...<Widget>[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            label: 'تم تصدير الحزمة: ${_exported!.joinedNames}',
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>('range-sheet-exported-v54'),
                'تم تصدير الحزمة: ${_exported!.joinedNames}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.accent)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('range-sheet-cancel-v54'),
                label: 'إلغاء',
                semanticLabel: 'إلغاء وتجاهل مسودة النطاق',
                background: p.surface,
                foreground: p.muted,
                borderColor: p.hairline,
                dark: widget.dark,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('range-sheet-confirm-v54'),
                label: 'تأكيد',
                semanticLabel: 'تأكيد النطاق وتطبيقه على السطح',
                background: p.buttonBackground,
                foreground: p.buttonForeground,
                dark: widget.dark,
                onTap: () => Navigator.of(context).pop((_start, _end)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Room schedule merge — conflicts, auto rules, learned preference
// ---------------------------------------------------------------------------

/// One schedule slot for [SukoonRoomScheduleMergeLearnV54]:
/// Arabic [label], [minute] of day (٠–١٤٣٩), [enabled] and target
/// [temp] °C.
class SukoonScheduleSlotV54 {
  const SukoonScheduleSlotV54({
    required this.label,
    required this.minute,
    required this.enabled,
    required this.temp,
  });

  final String label;

  /// Minute of day (wrapped into ٠–١٤٣٩ for display/matching).
  final int minute;
  final bool enabled;

  /// Target temperature, °C.
  final double temp;

  /// Minute of day wrapped into ٠–١٤٣٩.
  int get minuteOfDay => ((minute % 1440) + 1440) % 1440;

  /// «٧:٠٠» — Arabic-Indic clock text.
  String get timeLabel => _fmtMinute(minute);

  /// «صباحًا ٧:٠٠ · مفعّل · ٢٢٫٠°» — one honest ledger line.
  String get line =>
      '$label $timeLabel · ${enabled ? 'مفعّل' : 'معطّل'} · '
      '${_fmtTemp(temp)}°';

  SukoonScheduleSlotV54 copyWith({
    String? label,
    int? minute,
    bool? enabled,
    double? temp,
  }) => SukoonScheduleSlotV54(
    label: label ?? this.label,
    minute: minute ?? this.minute,
    enabled: enabled ?? this.enabled,
    temp: temp ?? this.temp,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleSlotV54 &&
      other.label == label &&
      other.minute == minute &&
      other.enabled == enabled &&
      other.temp == temp;

  @override
  int get hashCode => Object.hash(label, minute, enabled, temp);

  @override
  String toString() =>
      'SukoonScheduleSlotV54($label, $minute, enabled: $enabled, '
      'temp: $temp)';
}

/// How one merge conflict is resolved: keep the target room's slot
/// (the default — merging never silently overwrites) or take the
/// source room's slot instead.
enum SukoonConflictResolutionV54 { keepTarget, useSource }

/// One conflict between a source and a target slot that share label
/// + minute but differ in enabled and/or temp, from
/// [sukoonScheduleMergeConflictsV54]. [resolution] is the choice
/// that was (or will be) applied — [SukoonConflictResolutionV54
/// .keepTarget] unless explicitly resolved otherwise.
class SukoonMergeConflictV54 {
  const SukoonMergeConflictV54({
    required this.label,
    required this.source,
    required this.target,
    this.resolution = SukoonConflictResolutionV54.keepTarget,
  });

  /// The shared slot label.
  final String label;

  /// The source room's version of the slot.
  final SukoonScheduleSlotV54 source;

  /// The target room's version of the slot.
  final SukoonScheduleSlotV54 target;

  /// The resolution applied to this conflict.
  final SukoonConflictResolutionV54 resolution;

  /// Alias of [label].
  String get slotLabel => label;

  /// Alias of [source].
  SukoonScheduleSlotV54 get sourceSlot => source;

  /// Alias of [target].
  SukoonScheduleSlotV54 get targetSlot => target;

  /// The shared minute of day.
  int get minute => target.minuteOfDay;

  /// Resolution-map key: `label@minute` (the bare label also works
  /// as a key in [sukoonScheduleMergeConflictsV54]).
  String get key => '$label@$minute';

  /// The slot that lands in the merged schedule.
  SukoonScheduleSlotV54 get resolvedSlot =>
      resolution == SukoonConflictResolutionV54.useSource ? source : target;

  SukoonMergeConflictV54 copyWith({
    String? label,
    SukoonScheduleSlotV54? source,
    SukoonScheduleSlotV54? target,
    SukoonConflictResolutionV54? resolution,
  }) => SukoonMergeConflictV54(
    label: label ?? this.label,
    source: source ?? this.source,
    target: target ?? this.target,
    resolution: resolution ?? this.resolution,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonMergeConflictV54 &&
      other.label == label &&
      other.source == source &&
      other.target == target &&
      other.resolution == resolution;

  @override
  int get hashCode => Object.hash(label, source, target, resolution);

  @override
  String toString() =>
      'SukoonMergeConflictV54($label@$minute, resolution: $resolution)';
}

/// The result of [sukoonScheduleMergeConflictsV54]: the merged
/// schedule, every conflict found (with the resolution applied),
/// and the added / changed counts.
class SukoonScheduleMergeConflictsResultV54 {
  const SukoonScheduleMergeConflictsResultV54({
    required this.merged,
    required this.conflicts,
    required this.addedSlots,
    required this.changedSlots,
  });

  /// Merged schedule: target order (conflicts resolved in place),
  /// then source-only additions in source order.
  final List<SukoonScheduleSlotV54> merged;

  /// Every conflict found, each carrying its applied resolution.
  final List<SukoonMergeConflictV54> conflicts;

  /// Source-only slots appended to the target.
  final List<SukoonScheduleSlotV54> addedSlots;

  /// Target slots actually replaced (conflicts resolved useSource).
  final List<SukoonScheduleSlotV54> changedSlots;

  /// Alias of [merged].
  List<SukoonScheduleSlotV54> get mergedSlots => merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV54> get slots => merged;

  /// How many slots the merge added.
  int get addedCount => addedSlots.length;

  /// How many existing target slots the merge changed (conflicts
  /// resolved to the source). Kept-target conflicts change nothing.
  int get changedCount => changedSlots.length;

  /// Added + changed — everything the merge touched.
  int get totalChangedCount => addedCount + changedCount;

  /// How many conflicts were found (resolved either way).
  int get conflictCount => conflicts.length;

  /// True when the merge changes nothing at all.
  bool get isNoop => totalChangedCount == 0;

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleMergeConflictsResultV54 &&
      _listEq(other.merged, merged) &&
      _listEq(other.conflicts, conflicts) &&
      _listEq(other.addedSlots, addedSlots) &&
      _listEq(other.changedSlots, changedSlots);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(merged),
    Object.hashAll(conflicts),
    Object.hashAll(addedSlots),
    Object.hashAll(changedSlots),
  );

  @override
  String toString() =>
      'SukoonScheduleMergeConflictsResultV54(added: $addedCount, '
      'changed: $changedCount, conflicts: $conflictCount)';
}

/// Merge [source] slots INTO [target] slots, surfacing conflicts
/// instead of silently picking a side.
///
/// Slots match by label + minute-of-day. Source-only slots are
/// appended (added); target-only and identical slots are kept. A
/// matched pair differing in `enabled` and/or `temp` is a
/// [SukoonMergeConflictV54]: by default the target wins
/// ([SukoonConflictResolutionV54.keepTarget] — merging never
/// silently overwrites), and an explicit entry in [resolutions]
/// applies instead. Resolution keys are `label@minute` (exact) or
/// the bare `label` (every conflict with that label); the exact key
/// wins. Duplicate label+minute keys inside one list collapse to
/// the first occurrence. Pure: same input, same result.
SukoonScheduleMergeConflictsResultV54 sukoonScheduleMergeConflictsV54({
  required List<SukoonScheduleSlotV54> source,
  required List<SukoonScheduleSlotV54> target,
  Map<String, SukoonConflictResolutionV54> resolutions =
      const <String, SukoonConflictResolutionV54>{},
}) {
  String keyOf(SukoonScheduleSlotV54 slot) =>
      '${slot.label}@${slot.minuteOfDay}';

  final List<SukoonScheduleSlotV54> merged = <SukoonScheduleSlotV54>[];
  final Map<String, int> indexByKey = <String, int>{};
  for (final SukoonScheduleSlotV54 slot in target) {
    final String key = keyOf(slot);
    if (indexByKey.containsKey(key)) continue;
    indexByKey[key] = merged.length;
    merged.add(slot);
  }

  final List<SukoonMergeConflictV54> conflicts = <SukoonMergeConflictV54>[];
  final List<SukoonScheduleSlotV54> added = <SukoonScheduleSlotV54>[];
  final List<SukoonScheduleSlotV54> changed = <SukoonScheduleSlotV54>[];
  final Set<String> seenSourceKeys = <String>{};
  for (final SukoonScheduleSlotV54 slot in source) {
    final String key = keyOf(slot);
    if (!seenSourceKeys.add(key)) continue;
    final int? at = indexByKey[key];
    if (at == null) {
      indexByKey[key] = merged.length;
      merged.add(slot);
      added.add(slot);
      continue;
    }
    final SukoonScheduleSlotV54 existing = merged[at];
    if (existing.enabled == slot.enabled && existing.temp == slot.temp) {
      continue; // Identical where it matters: no conflict.
    }
    final SukoonConflictResolutionV54 resolution =
        resolutions[key] ??
        resolutions[slot.label] ??
        SukoonConflictResolutionV54.keepTarget;
    final SukoonMergeConflictV54 conflict = SukoonMergeConflictV54(
      label: slot.label,
      source: slot,
      target: existing,
      resolution: resolution,
    );
    conflicts.add(conflict);
    if (resolution == SukoonConflictResolutionV54.useSource) {
      merged[at] = slot;
      changed.add(slot);
    }
  }

  return SukoonScheduleMergeConflictsResultV54(
    merged: List<SukoonScheduleSlotV54>.unmodifiable(merged),
    conflicts: List<SukoonMergeConflictV54>.unmodifiable(conflicts),
    addedSlots: List<SukoonScheduleSlotV54>.unmodifiable(added),
    changedSlots: List<SukoonScheduleSlotV54>.unmodifiable(changed),
  );
}

/// Automatic conflict rules for [sukoonScheduleMergeAutoV54],
/// applied in order; every decision is reported with its rule
/// name so nothing is silently overwritten.
enum SukoonMergeAutoRuleV54 {
  /// Enabled beats disabled (a live slot is never switched off
  /// by a merge).
  enabledWins,

  /// Otherwise the cooler target wins in summer mode / warmer
  /// in winter mode — see [SukoonMergeAutoOptionsV54.preferCooler].
  temperaturePreference,

  /// Otherwise keep the target (the v52 default).
  keepTarget,

  /// A preference learned from the user's own manual choices
  /// ([SukoonMergeLearnerV54]) at ≥٦٠٠‰ confidence.
  learnedPreference,

  /// The user's explicit manual choice for this conflict.
  manualChoice,
}

class SukoonMergeAutoOptionsV54 {
  const SukoonMergeAutoOptionsV54({
    this.enabledWins = true,
    this.preferCooler = true,
    this.tempEpsilon = 0.01,
  });
  final bool enabledWins;
  final bool preferCooler;
  final double tempEpsilon;
}

/// One auto-resolved conflict with the rule that decided it.
class SukoonMergeAutoDecisionV54 {
  const SukoonMergeAutoDecisionV54({
    required this.conflict,
    required this.rule,
    required this.reasonAr,
  });
  final SukoonMergeConflictV54 conflict;
  final SukoonMergeAutoRuleV54 rule;
  final String reasonAr;
}

class SukoonScheduleMergeAutoResultV54 {
  const SukoonScheduleMergeAutoResultV54({
    required this.result,
    required this.decisions,
  });
  final SukoonScheduleMergeConflictsResultV54 result;
  final List<SukoonMergeAutoDecisionV54> decisions;
  int get autoResolvedCount => decisions.length;
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا تلقائيًا بقواعد معلنة';
}

/// Merge with automatic, explained conflict rules. Manual
/// [resolutions] always win over the rules. Pure.
SukoonScheduleMergeAutoResultV54 sukoonScheduleMergeAutoV54({
  required List<SukoonScheduleSlotV54> source,
  required List<SukoonScheduleSlotV54> target,
  SukoonMergeAutoOptionsV54 options = const SukoonMergeAutoOptionsV54(),
  Map<String, SukoonConflictResolutionV54> resolutions =
      const <String, SukoonConflictResolutionV54>{},
}) {
  // First pass with defaults to enumerate conflicts.
  final SukoonScheduleMergeConflictsResultV54 probe =
      sukoonScheduleMergeConflictsV54(source: source, target: target);
  final Map<String, SukoonConflictResolutionV54> effective =
      <String, SukoonConflictResolutionV54>{...resolutions};
  final List<SukoonMergeAutoDecisionV54> decisions =
      <SukoonMergeAutoDecisionV54>[];
  for (final SukoonMergeConflictV54 c in probe.conflicts) {
    if (effective.containsKey(c.key) || effective.containsKey(c.label)) {
      continue; // Manual choice wins, not an auto decision.
    }
    final SukoonConflictResolutionV54 resolution;
    final SukoonMergeAutoRuleV54 rule;
    final String reason;
    if (options.enabledWins && c.source.enabled != c.target.enabled) {
      resolution = c.source.enabled
          ? SukoonConflictResolutionV54.useSource
          : SukoonConflictResolutionV54.keepTarget;
      rule = SukoonMergeAutoRuleV54.enabledWins;
      reason = 'المفعّل يكسب: لا يُطفأ موعد حي بالدمج';
    } else if ((c.source.temp - c.target.temp).abs() > options.tempEpsilon) {
      final bool sourcePreferred = options.preferCooler
          ? c.source.temp < c.target.temp
          : c.source.temp > c.target.temp;
      resolution = sourcePreferred
          ? SukoonConflictResolutionV54.useSource
          : SukoonConflictResolutionV54.keepTarget;
      rule = SukoonMergeAutoRuleV54.temperaturePreference;
      reason = options.preferCooler
          ? 'الأبرد يكسب حسب قاعدة الصيف المعلنة'
          : 'الأدفأ يكسب حسب قاعدة الشتاء المعلنة';
    } else {
      resolution = SukoonConflictResolutionV54.keepTarget;
      rule = SukoonMergeAutoRuleV54.keepTarget;
      reason = 'لا فرق مؤثر: يبقى الهدف';
    }
    effective[c.key] = resolution;
    decisions.add(
      SukoonMergeAutoDecisionV54(
        conflict: c.copyWith(resolution: resolution),
        rule: rule,
        reasonAr: reason,
      ),
    );
  }
  return SukoonScheduleMergeAutoResultV54(
    result: sukoonScheduleMergeConflictsV54(
      source: source,
      target: target,
      resolutions: effective,
    ),
    decisions: List<SukoonMergeAutoDecisionV54>.unmodifiable(decisions),
  );
}

/// Learns the user's merge preference from their own manual
/// conflict choices — counts per resolution overall and per slot
/// label, nothing else (no temperatures, no rooms, no network).
///
/// Feed it every explicit chip choice through [recordManualChoice]
/// (the learn sheet does this on confirm). [preferredResolution]
/// is null with no choices or on a tie; [confidencePermille] is
/// the leading share ×١٠٠٠. [suggestResolution] prefers a
/// label-specific preference when that label has an untied record,
/// else the global one. The learner only ever SUGGESTS:
/// [sukoonScheduleMergeLearnV54] applies a suggestion only at
/// ≥٦٠٠‰ confidence and always explains itself.
class SukoonMergeLearnerV54 {
  SukoonMergeLearnerV54();

  int _keepTargetCount = 0;
  int _useSourceCount = 0;
  int? _lastAtMinute;
  final Map<String, List<int>> _byLabel = <String, List<int>>{};

  /// Manual choices that kept the target, all labels.
  int get keepTargetCount => _keepTargetCount;

  /// Manual choices that took the source, all labels.
  int get useSourceCount => _useSourceCount;

  /// All manual choices recorded.
  int get totalChoices => _keepTargetCount + _useSourceCount;

  /// Minute of day of the last recorded choice, when supplied.
  int? get lastAtMinute => _lastAtMinute;

  /// Labels with at least one recorded choice.
  List<String> get learnedLabels => List<String>.unmodifiable(_byLabel.keys);

  /// Keep-target choices recorded for one [label].
  int keepTargetCountForLabel(String label) => _byLabel[label]?[0] ?? 0;

  /// Use-source choices recorded for one [label].
  int useSourceCountForLabel(String label) => _byLabel[label]?[1] ?? 0;

  /// All choices recorded for one [label].
  int totalChoicesForLabel(String label) =>
      keepTargetCountForLabel(label) + useSourceCountForLabel(label);

  static SukoonConflictResolutionV54? _preferred(int keep, int use) {
    if (keep == use) return null;
    return keep > use
        ? SukoonConflictResolutionV54.keepTarget
        : SukoonConflictResolutionV54.useSource;
  }

  static int _confidence(int keep, int use) {
    final int total = keep + use;
    if (total == 0) return 0;
    final int lead = keep > use ? keep : use;
    return (lead * 1000 / total).round();
  }

  /// The learned global preference; null when nothing was recorded
  /// or the counts are tied — a tie teaches nothing.
  SukoonConflictResolutionV54? get preferredResolution =>
      _preferred(_keepTargetCount, _useSourceCount);

  /// The learned preference for one [label]; null on none/tie.
  SukoonConflictResolutionV54? preferredResolutionForLabel(String label) =>
      _preferred(keepTargetCountForLabel(label), useSourceCountForLabel(label));

  /// Leading share of all choices, per mille (٠ with no choices,
  /// ٥٠٠ on an even tie, ١٠٠٠ when unanimous).
  int get confidencePermille => _confidence(_keepTargetCount, _useSourceCount);

  /// Confidence behind [suggestResolution] for [conflict]: the
  /// label's own record when it is untied, else the global record.
  int confidencePermilleFor(SukoonMergeConflictV54 conflict) {
    if (preferredResolutionForLabel(conflict.label) != null) {
      return _confidence(
        keepTargetCountForLabel(conflict.label),
        useSourceCountForLabel(conflict.label),
      );
    }
    return confidencePermille;
  }

  /// Record one explicit manual [resolution] for the slot [label]
  /// at [minute] of day; [atMinute] optionally stamps when the
  /// choice was made. This is the ONLY way the learner learns.
  void recordManualChoice({
    required String label,
    required int minute,
    required SukoonConflictResolutionV54 resolution,
    int? atMinute,
  }) {
    final List<int> counts = _byLabel.putIfAbsent(label, () => <int>[0, 0]);
    if (resolution == SukoonConflictResolutionV54.keepTarget) {
      _keepTargetCount++;
      counts[0]++;
    } else {
      _useSourceCount++;
      counts[1]++;
    }
    if (atMinute != null) {
      _lastAtMinute = ((atMinute % 1440) + 1440) % 1440;
    }
  }

  /// The resolution this learner suggests for [conflict]: the
  /// label's own untied preference first, else the global one;
  /// null when neither exists (none recorded, or tied).
  SukoonConflictResolutionV54? suggestResolution(
    SukoonMergeConflictV54 conflict,
  ) => preferredResolutionForLabel(conflict.label) ?? preferredResolution;

  /// Arabic explanation of what was learned, for the sheet: counts,
  /// the preference and its confidence — or honestly that nothing
  /// has been learned yet / the record is tied.
  String get explanationAr {
    if (totalChoices == 0) {
      return 'لم يتعلّم الدمج بعد — اختر يدويًا في التعارضات '
          'وسيتذكّر ميلك هنا';
    }
    final SukoonConflictResolutionV54? preferred = preferredResolution;
    final String counts =
        'من ${_arDigits(totalChoices)} اختيارات يدوية: '
        'إبقاء الهدف ${_arDigits(_keepTargetCount)} مقابل '
        'استخدام المصدر ${_arDigits(_useSourceCount)}';
    if (preferred == null) {
      return 'تعلّم الدمج $counts — تعادل، فلا ميل بعد '
          'وتحسم القواعد المعلنة';
    }
    final String side = preferred == SukoonConflictResolutionV54.keepTarget
        ? 'إبقاء الهدف'
        : 'استخدام المصدر';
    return 'تعلّم الدمج $counts — يميل إلى $side '
        'بثقة ${_arDigits(confidencePermille)} بالألف';
  }

  /// Forget every recorded choice.
  void clear() {
    _keepTargetCount = 0;
    _useSourceCount = 0;
    _lastAtMinute = null;
    _byLabel.clear();
  }
}

/// The result of [sukoonScheduleMergeLearnV54]: the merged
/// schedule (inside [result]), one explained decision per
/// conflict, and how many conflicts the learned preference
/// decided ([learnedCount]).
class SukoonScheduleMergeLearnResultV54 {
  const SukoonScheduleMergeLearnResultV54({
    required this.result,
    required this.decisions,
    required this.learnedCount,
  });

  /// The underlying merge: merged slots, conflicts, counts.
  final SukoonScheduleMergeConflictsResultV54 result;

  /// One decision per conflict, in conflict order: learned,
  /// manual, or auto-rule — each with its Arabic reason.
  final List<SukoonMergeAutoDecisionV54> decisions;

  /// Conflicts decided by the learned preference (≥٦٠٠‰).
  final int learnedCount;

  /// Alias of `result.merged`.
  List<SukoonScheduleSlotV54> get merged => result.merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV54> get mergedSlots => result.merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV54> get slots => result.merged;

  /// Alias of `result.conflicts`.
  List<SukoonMergeConflictV54> get conflicts => result.conflicts;

  /// Conflicts decided by the announced auto rules.
  int get autoCount => decisions
      .where(
        (SukoonMergeAutoDecisionV54 d) =>
            d.rule != SukoonMergeAutoRuleV54.learnedPreference &&
            d.rule != SukoonMergeAutoRuleV54.manualChoice,
      )
      .length;

  /// Conflicts decided by an explicit manual resolution.
  int get manualCount => decisions
      .where(
        (SukoonMergeAutoDecisionV54 d) =>
            d.rule == SukoonMergeAutoRuleV54.manualChoice,
      )
      .length;

  /// Arabic one-liner for the surface.
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا: '
      'تعلّم ${_arDigits(learnedCount)} · '
      'قواعد ${_arDigits(autoCount)} · '
      'يدوي ${_arDigits(manualCount)}';
}

/// Merge [source] into [target], letting [learner]'s learned
/// preference decide conflicts it is confident about.
///
/// Per conflict, in order: an explicit entry in [resolutions]
/// (manual) always wins; else the learner's suggestion applies
/// when its confidence for that conflict is ≥٦٠٠‰ — reported as a
/// [SukoonMergeAutoRuleV54.learnedPreference] decision whose
/// reason names the counts and confidence; else the announced
/// auto [options] rules decide exactly as in
/// [sukoonScheduleMergeAutoV54]. Nothing is silently overwritten:
/// every conflict yields one explained decision. Pure with
/// respect to the learner — this function reads it, never records
/// into it (recording is the sheet's confirm step).
SukoonScheduleMergeLearnResultV54 sukoonScheduleMergeLearnV54({
  required List<SukoonScheduleSlotV54> target,
  required List<SukoonScheduleSlotV54> source,
  required SukoonMergeLearnerV54 learner,
  SukoonMergeAutoOptionsV54 options = const SukoonMergeAutoOptionsV54(),
  Map<String, SukoonConflictResolutionV54> resolutions =
      const <String, SukoonConflictResolutionV54>{},
}) {
  final SukoonScheduleMergeConflictsResultV54 probe =
      sukoonScheduleMergeConflictsV54(source: source, target: target);
  final Map<String, SukoonConflictResolutionV54> effective =
      <String, SukoonConflictResolutionV54>{...resolutions};
  final Map<String, SukoonMergeAutoDecisionV54> decided =
      <String, SukoonMergeAutoDecisionV54>{};
  int learnedCount = 0;
  for (final SukoonMergeConflictV54 c in probe.conflicts) {
    final SukoonConflictResolutionV54? manual =
        resolutions[c.key] ?? resolutions[c.label];
    if (manual != null) {
      decided[c.key] = SukoonMergeAutoDecisionV54(
        conflict: c.copyWith(resolution: manual),
        rule: SukoonMergeAutoRuleV54.manualChoice,
        reasonAr: 'اختيارك اليدوي لهذا التعارض',
      );
      continue;
    }
    final SukoonConflictResolutionV54? suggestion = learner.suggestResolution(
      c,
    );
    final int confidence = learner.confidencePermilleFor(c);
    if (suggestion == null || confidence < 600) continue;
    effective[c.key] = suggestion;
    learnedCount++;
    final String side = suggestion == SukoonConflictResolutionV54.keepTarget
        ? 'إبقاء الهدف'
        : 'استخدام المصدر';
    decided[c.key] = SukoonMergeAutoDecisionV54(
      conflict: c.copyWith(resolution: suggestion),
      rule: SukoonMergeAutoRuleV54.learnedPreference,
      reasonAr:
          'تعلّم من اختياراتك: تميل إلى $side '
          'بثقة ${_arDigits(confidence)} بالألف '
          '(${_arDigits(learner.keepTargetCount)} إبقاء مقابل '
          '${_arDigits(learner.useSourceCount)} استخدام)',
    );
  }
  final SukoonScheduleMergeAutoResultV54 auto = sukoonScheduleMergeAutoV54(
    source: source,
    target: target,
    options: options,
    resolutions: effective,
  );
  for (final SukoonMergeAutoDecisionV54 d in auto.decisions) {
    decided[d.conflict.key] = d;
  }
  return SukoonScheduleMergeLearnResultV54(
    result: auto.result,
    decisions: List<SukoonMergeAutoDecisionV54>.unmodifiable(
      <SukoonMergeAutoDecisionV54>[
        for (final SukoonMergeConflictV54 c in probe.conflicts)
          if (decided[c.key] != null) decided[c.key]!,
      ],
    ),
    learnedCount: learnedCount,
  );
}

/// Room schedule merge that learns from manual conflict choices.
///
/// Solid calm surface: what the learner has learned so far
/// ([SukoonMergeLearnerV54.explanationAr]), conflict / addition /
/// learned counts for this merge, and «مراجعة الدمج والتعلّم»
/// opening the sheet. The sheet lists every conflict (target line
/// vs source line) pre-decided by the learned preference (≥٦٠٠‰)
/// or the announced auto rules — each with its Arabic reason —
/// and per-conflict choice chips «إبقاء الهدف» / «استخدام
/// المصدر» (≥٤٨px, keyboard-focusable, semantics selected) to
/// override. «تأكيد الدمج» records ONLY the chips the user
/// actually touched into [learner] (defaults never teach — no
/// self-reinforcing loop), applies through [onApply] exactly
/// once; «إلغاء» discards and nothing fires or is learned.
class SukoonRoomScheduleMergeLearnV54 extends StatefulWidget {
  const SukoonRoomScheduleMergeLearnV54({
    super.key,
    required this.target,
    required this.source,
    required this.learner,
    required this.onApply,
    this.dark = false,
  });

  /// Target room slots (kept unless a conflict resolves away).
  final List<SukoonScheduleSlotV54> target;

  /// Source room slots being merged in.
  final List<SukoonScheduleSlotV54> source;

  /// The learner: read for suggestions, written on confirm with
  /// the user's explicit chip choices only.
  final SukoonMergeLearnerV54 learner;

  /// Fires once per confirmed merge with the full learn result
  /// (merged slots inside `result`, explained decisions,
  /// learnedCount).
  final ValueChanged<SukoonScheduleMergeLearnResultV54> onApply;
  final bool dark;

  @override
  State<SukoonRoomScheduleMergeLearnV54> createState() =>
      _SukoonRoomScheduleMergeLearnV54State();
}

class _SukoonRoomScheduleMergeLearnV54State
    extends State<SukoonRoomScheduleMergeLearnV54> {
  SukoonScheduleMergeLearnResultV54? _lastApplied;

  SukoonScheduleMergeLearnResultV54 get _preview => sukoonScheduleMergeLearnV54(
    target: widget.target,
    source: widget.source,
    learner: widget.learner,
  );

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final SukoonScheduleMergeLearnResultV54? result =
        await showModalBottomSheet<SukoonScheduleMergeLearnResultV54>(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0x00000000),
          builder: (BuildContext sheetContext) => _MergeLearnSheetBody(
            target: widget.target,
            source: widget.source,
            learner: widget.learner,
            dark: widget.dark,
          ),
        );
    if (result == null || !mounted) return;
    setState(() => _lastApplied = result);
    HapticFeedback.selectionClick();
    widget.onApply(result);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonScheduleMergeLearnResultV54 preview = _preview;
    final String summary =
        'تعارضات ${_arDigits(preview.conflicts.length)} · '
        'يُضاف ${_arDigits(preview.result.addedCount)} · '
        'سيحسم التعلّم ${_arDigits(preview.learnedCount)}';

    return Container(
      key: const ValueKey<String>('room-schedule-merge-learn-v54'),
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
                  'دمج الجدول بتعلّم اختياراتك',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.title(p.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            label: widget.learner.explanationAr,
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'merge-learn-surface-explanation-v54',
                ),
                widget.learner.explanationAr,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.muted)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.8),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            label: summary,
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>('merge-learn-summary-v54'),
                summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.body(p.muted)
                    .copyWith(fontWeight: FontWeight.w700, height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _SeedButton(
            buttonKey: const ValueKey<String>('merge-learn-open-v54'),
            label: 'مراجعة الدمج والتعلّم',
            semanticLabel: 'فتح ورقة دمج الجدول، $summary',
            background: p.buttonBackground,
            foreground: p.buttonForeground,
            dark: widget.dark,
            onTap: _openSheet,
          ),
          if (_lastApplied != null) ...<Widget>[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              label:
                  'طُبّق الدمج: أُضيف '
                  '${_arDigits(_lastApplied!.result.addedCount)} '
                  'وتغيّر ${_arDigits(_lastApplied!.result.changedCount)}، '
                  '${_lastApplied!.summaryAr}',
              child: ExcludeSemantics(
                child: Text(
                  key: const ValueKey<String>('merge-learn-applied-v54'),
                  'طُبّق الدمج: أُضيف '
                  '${_arDigits(_lastApplied!.result.addedCount)} '
                  'وتغيّر ${_arDigits(_lastApplied!.result.changedCount)} — '
                  '${_lastApplied!.summaryAr}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.body(p.accent)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sheet body: learned explanation, per-conflict reasons + choice
/// chips, confirm records touched chips and applies, cancel
/// discards. Returns the learn result, or null on cancel.
class _MergeLearnSheetBody extends StatefulWidget {
  const _MergeLearnSheetBody({
    required this.target,
    required this.source,
    required this.learner,
    required this.dark,
  });

  final List<SukoonScheduleSlotV54> target;
  final List<SukoonScheduleSlotV54> source;
  final SukoonMergeLearnerV54 learner;
  final bool dark;

  @override
  State<_MergeLearnSheetBody> createState() => _MergeLearnSheetBodyState();
}

class _MergeLearnSheetBodyState extends State<_MergeLearnSheetBody> {
  late final SukoonScheduleMergeLearnResultV54 _preview =
      sukoonScheduleMergeLearnV54(
        target: widget.target,
        source: widget.source,
        learner: widget.learner,
      );
  late final Map<String, SukoonConflictResolutionV54> _resolutions =
      <String, SukoonConflictResolutionV54>{
        for (final SukoonMergeAutoDecisionV54 d in _preview.decisions)
          d.conflict.key: d.conflict.resolution,
      };
  final Set<String> _touched = <String>{};

  SukoonMergeAutoDecisionV54? _decisionFor(SukoonMergeConflictV54 conflict) {
    for (final SukoonMergeAutoDecisionV54 d in _preview.decisions) {
      if (d.conflict.key == conflict.key) return d;
    }
    return null;
  }

  void _choose(SukoonMergeConflictV54 conflict, SukoonConflictResolutionV54 r) {
    // Even re-tapping the pre-decided side is an explicit manual
    // choice and is recorded on confirm.
    setState(() {
      _resolutions[conflict.key] = r;
      _touched.add(conflict.key);
    });
    HapticFeedback.selectionClick();
  }

  void _confirm() {
    for (final SukoonMergeConflictV54 conflict in _preview.conflicts) {
      if (!_touched.contains(conflict.key)) continue;
      widget.learner.recordManualChoice(
        label: conflict.label,
        minute: conflict.minute,
        resolution: _resolutions[conflict.key]!,
      );
    }
    final SukoonScheduleMergeConflictsResultV54 result =
        sukoonScheduleMergeConflictsV54(
          source: widget.source,
          target: widget.target,
          resolutions: _resolutions,
        );
    final List<SukoonMergeAutoDecisionV54> decisions =
        <SukoonMergeAutoDecisionV54>[
          for (final SukoonMergeConflictV54 conflict in _preview.conflicts)
            if (_touched.contains(conflict.key))
              SukoonMergeAutoDecisionV54(
                conflict: conflict.copyWith(
                  resolution: _resolutions[conflict.key],
                ),
                rule: SukoonMergeAutoRuleV54.manualChoice,
                reasonAr: 'اختيارك اليدوي — سُجّل الآن ليتعلّم الدمج ميلك',
              )
            else
              _decisionFor(conflict)!,
        ];
    Navigator.of(context).pop(
      SukoonScheduleMergeLearnResultV54(
        result: result,
        decisions: List<SukoonMergeAutoDecisionV54>.unmodifiable(decisions),
        learnedCount: decisions
            .where(
              (SukoonMergeAutoDecisionV54 d) =>
                  d.rule == SukoonMergeAutoRuleV54.learnedPreference,
            )
            .length,
      ),
    );
  }

  Widget _conflictRow(
    SukoonV28Palette p,
    int index,
    SukoonMergeConflictV54 conflict,
  ) {
    final SukoonConflictResolutionV54 chosen =
        _resolutions[conflict.key] ?? SukoonConflictResolutionV54.keepTarget;
    final bool touched = _touched.contains(conflict.key);
    final String reason = touched
        ? 'اختيار يدوي — سيُسجّل للتعلّم عند التأكيد'
        : (_decisionFor(conflict)?.reasonAr ?? '');
    Widget chip(
      SukoonConflictResolutionV54 resolution,
      String label,
      String keySuffix,
    ) {
      final bool selected = chosen == resolution;
      return Expanded(
        child: _SeedButton(
          buttonKey: ValueKey<String>(
            'merge-learn-conflict-$index-$keySuffix-v54',
          ),
          label: label,
          semanticLabel:
              '$label لخانة ${conflict.label} ${conflict.target.timeLabel}'
              '${selected ? '، مختار' : ''}',
          background: selected
              ? p.buttonBackground
              : Color.lerp(p.accent, p.surface, 0.9)!,
          foreground: selected ? p.buttonForeground : p.accent,
          borderColor: selected ? p.buttonBackground : p.hairline,
          selected: selected,
          dark: widget.dark,
          onTap: () => _choose(conflict, resolution),
        ),
      );
    }

    return Semantics(
      container: true,
      label:
          'تعارض ${conflict.label} ${conflict.target.timeLabel}: '
          'الهدف ${conflict.target.line}، المصدر ${conflict.source.line}، '
          '$reason',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              SukoonSeedMarkV26(size: 8, color: p.seed),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  key: ValueKey<String>('merge-learn-title-v54-$index'),
                  '${conflict.label} — ${conflict.target.timeLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.body(p.ink)
                      .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            key: ValueKey<String>('merge-learn-target-v54-$index'),
            'الهدف: ${conflict.target.line}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
          ),
          Text(
            key: ValueKey<String>('merge-learn-source-v54-$index'),
            'المصدر: ${conflict.source.line}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
          ),
          if (reason.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              key: ValueKey<String>('merge-learn-reason-v54-$index'),
              reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.caption(p.accent)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.8),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              chip(
                SukoonConflictResolutionV54.keepTarget,
                'إبقاء الهدف',
                'keep',
              ),
              const SizedBox(width: 10),
              chip(
                SukoonConflictResolutionV54.useSource,
                'استخدام المصدر',
                'source',
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonScheduleMergeConflictsResultV54 result =
        sukoonScheduleMergeConflictsV54(
          source: widget.source,
          target: widget.target,
          resolutions: _resolutions,
        );

    return _sheetShell(
      bodyKey: const ValueKey<String>('merge-learn-sheet-v54'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'دمج الجدول بتعلّم اختياراتك',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          label: widget.learner.explanationAr,
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('merge-learn-explanation-v54'),
              widget.learner.explanationAr,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          key: const ValueKey<String>('merge-learn-sheet-summary-v54'),
          'تعارضات ${_arDigits(result.conflictCount)} · '
          'يُضاف ${_arDigits(result.addedCount)} · '
          'سيتغيّر ${_arDigits(result.changedCount)} · '
          'حسم التعلّم ${_arDigits(_preview.learnedCount)}',
          maxLines: 2,
          style: SukoonTypeScaleV26.body(p.muted)
              .copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
        const SizedBox(height: 12),
        if (_preview.conflicts.isEmpty)
          Text(
            key: const ValueKey<String>('merge-learn-none-v54'),
            'لا تعارضات — الدمج يضيف الجديد فقط ولا يغيّر الموجود',
            style: SukoonTypeScaleV26.body(p.ink),
          )
        else
          for (int i = 0; i < _preview.conflicts.length; i++) ...<Widget>[
            if (i > 0) ...<Widget>[
              const SizedBox(height: 12),
              Container(height: 1, color: p.hairline),
              const SizedBox(height: 12),
            ],
            _conflictRow(p, i, _preview.conflicts[i]),
          ],
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('merge-learn-cancel-v54'),
                label: 'إلغاء',
                semanticLabel: 'إلغاء الدمج وتجاهل الاختيارات دون تعلّم',
                background: p.surface,
                foreground: p.muted,
                borderColor: p.hairline,
                dark: widget.dark,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('merge-learn-confirm-v54'),
                label: 'تأكيد الدمج',
                semanticLabel:
                    'تأكيد الدمج: يُضاف ${_arDigits(result.addedCount)} '
                    'ويتغيّر ${_arDigits(result.changedCount)}، '
                    'وتُسجّل اختياراتك اليدوية للتعلّم',
                background: p.buttonBackground,
                foreground: p.buttonForeground,
                dark: widget.dark,
                onTap: _confirm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Undo swipe preview — seven compact stages, commit the preview
// ---------------------------------------------------------------------------

/// The undo island that previews one to seven steps before
/// committing, on compact ٤٨px-spaced thresholds.
///
/// ٩٢٪ width black island, mini history of the last seven entries
/// (undone struck through), «تراجع» / «إعادة» buttons for one step.
/// Swiping toward the reading end (leftward in RTL, rightward in
/// LTR) previews undo; toward the reading start previews redo. The
/// compact preview line names the steps it would take — one past
/// ٤٨px, then one more each ٤٨px: ٩٦ / ١٤٤ / ١٩٢ / ٢٤٠ / ٢٨٨ /
/// ٣٣٦ for seven («التراجع ٧ خطوات: أ ثم ب ثم …», most recent
/// first, long labels clipped so the line stays compact) — always
/// capped by what actually exists. Releasing past ٤٨px commits
/// exactly the previewed steps through [onUndoSteps] /
/// [onRedoSteps], once, with the count. Releasing at or below ٤٨px
/// cancels and nothing fires. The island's visual offset is capped
/// (٢٥٦ × ٠٫٠٨px) so it never clips, however far the finger travels.
/// Keyboard arrows commit one step in their reading direction. The
/// island holds no history state; [entries] (chronological, last =
/// most recent) is the parent's truth.
class SukoonUndoSwipePreview7V54 extends StatefulWidget {
  const SukoonUndoSwipePreview7V54({
    super.key,
    required this.entries,
    required this.onUndoSteps,
    required this.onRedoSteps,
    this.dark = false,
  });

  final List<SukoonUndoEntryV49> entries;

  /// Committed undo steps (swipe count, or ١ from the button/keys).
  final ValueChanged<int> onUndoSteps;

  /// Committed redo steps (swipe count, or ١ from the button/keys).
  final ValueChanged<int> onRedoSteps;
  final bool dark;

  /// Past this drag distance, releasing commits one previewed step.
  static const double commitThreshold = 48;

  /// Past this drag distance, the preview grows to two steps.
  static const double twoStepThreshold = 96;

  /// Past this drag distance, the preview grows to three steps.
  static const double threeStepThreshold = 144;

  /// Past this drag distance, the preview grows to four steps.
  static const double fourStepThreshold = 192;

  /// Past this drag distance, the preview grows to five steps.
  static const double fiveStepThreshold = 240;

  /// Past this drag distance, the preview grows to six steps.
  static const double sixStepThreshold = 288;

  /// Past this drag distance, the preview grows to seven steps.
  static const double sevenStepThreshold = 336;

  /// All seven compact stage thresholds, in order.
  static const List<double> stageThresholds = <double>[
    commitThreshold,
    twoStepThreshold,
    threeStepThreshold,
    fourStepThreshold,
    fiveStepThreshold,
    sixStepThreshold,
    sevenStepThreshold,
  ];

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  /// Visual offset cap in px: the island never translates further,
  /// so a ٣٣٦px+ swipe cannot push it into clipping.
  static const double maxOffsetPx = 256 * 0.08;

  @override
  State<SukoonUndoSwipePreview7V54> createState() =>
      _SukoonUndoSwipePreview7V54State();
}

class _SukoonUndoSwipePreview7V54State
    extends State<SukoonUndoSwipePreview7V54> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview7V54');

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

  /// Steps previewed at [absDx]: one per compact threshold passed
  /// (٤٨ / ٩٦ / ١٤٤ / ١٩٢ / ٢٤٠ / ٢٨٨ / ٣٣٦), one named while
  /// approaching the first so the finger sees what is coming,
  /// capped by what actually exists.
  int _previewSteps(double absDx, int available) {
    if (available <= 0) return 0;
    int wanted = 1;
    for (final double threshold in SukoonUndoSwipePreview7V54.stageThresholds) {
      if (absDx > threshold) wanted++;
    }
    // Approaching (≤٤٨) previews one; past ٤٨ the count is the
    // number of thresholds passed, at most seven.
    if (wanted > 1) wanted--;
    return math.min(wanted, available);
  }

  void _commit({required bool undo, required int steps}) {
    if (steps <= 0) return;
    HapticFeedback.selectionClick();
    if (undo) {
      widget.onUndoSteps(steps);
    } else {
      widget.onRedoSteps(steps);
    }
  }

  double _dxFrom(Offset global) {
    final Offset? start = _dragStartGlobal;
    if (start == null) return _dragDx;
    // Measured drag may run past the seven-step threshold; the
    // VISUAL offset is capped separately in build.
    return (global.dx - start.dx).clamp(-480, 480);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview7V54.commitThreshold) return;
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
        if (_undoTargets.isNotEmpty) _commit(undo: true, steps: 1);
      } else {
        if (_redoTargets.isNotEmpty) _commit(undo: false, steps: 1);
      }
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      if (rtl) {
        if (_redoTargets.isNotEmpty) _commit(undo: false, steps: 1);
      } else {
        if (_undoTargets.isNotEmpty) _commit(undo: true, steps: 1);
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Compact one-line preview: verb + count + names joined «ثم»,
  /// each long label clipped so seven steps still fit the island.
  String _previewText(bool towardEnd, int steps) {
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? _undoTargets
        : _redoTargets;
    if (targets.isEmpty) {
      return towardEnd ? 'لا إجراء للتراجع' : 'لا إجراء للإعادة';
    }
    String clip(String label) {
      final List<int> runes = label.runes.toList();
      if (runes.length <= 14) return label;
      return '${String.fromCharCodes(runes.take(13))}…';
    }

    final String names = <String>[
      for (int i = 0; i < steps && i < targets.length; i++)
        clip(targets[i].label),
    ].join(' ثم ');
    final String verb = towardEnd ? 'التراجع' : 'الإعادة';
    if (steps <= 1) return '$verb خطوة: $names';
    if (steps == 2) return '$verb خطوتين: $names';
    return '$verb ${_arDigits(steps)} خطوات: $names';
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

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 7
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 7).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview7V54.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview7V54.commitThreshold;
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
              key: const ValueKey<String>('undo-swipe-preview7-v54'),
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
                // Offset capped: a seven-stage swipe never pushes the
                // ٩٢٪ island into clipping.
                offset: Offset(
                  (_dragDx.clamp(-256, 256) * 0.08).clamp(
                    -SukoonUndoSwipePreview7V54.maxOffsetPx,
                    SukoonUndoSwipePreview7V54.maxOffsetPx,
                  ),
                  0,
                ),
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
                                    'undo-swipe7-headline-v54',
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
                                    'undo-swipe7-subline-v54',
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
                                      'undo-swipe7-row-v54-$i',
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
                            'undo-swipe7-preview-strip-v54',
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
                                    'undo-swipe7-preview-text-v54',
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
                                  'undo-swipe7-preview-hint-v54',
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
                          'اسحب لمعاينة التراجع أو الإعادة — أبعد لسبع خطوات',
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
                                'undo-swipe7-undo-v54',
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
                                  : () => _commit(undo: true, steps: 1),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SeedButton(
                              buttonKey: const ValueKey<String>(
                                'undo-swipe7-redo-v54',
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
                                  : () => _commit(undo: false, steps: 1),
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
// Audit — the gen-15 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v54 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the five-room island, the
/// undo island and the two sheets are the functional-glass
/// surfaces), one sage accent (gold seed is a micro shape), every
/// state present, smallest target 48, body line-height 1.8.
/// [passes] is the ship gate (audit ≤ ٥/٣٠).
abstract final class SukoonControlAuditV54 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'جزيرة انتقال حي لخمس غرف معًا بخمسة أشرطة تقدم',
    'نطاق مقارنة أربع فترات بتصدير حزمة مع README عربي ومانيفست',
    'دمج جدول غرف يتعلّم من اختياراتك اليدوية ويفسّر قراره',
    'جزيرة تراجع بمعاينة مدمجة حتى سبع خطوات',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المعيشة: صباح ← عمل · ٢٣٫٠° — الغرف الخمس تنتقل الآن معًا',
      'تم تصدير الحزمة: README.md + sukoon-compare.csv + '
          'sukoon-compare.md + manifest.json',
      'تعلّم الدمج من ٥ اختيارات: يميل إلى إبقاء الهدف بثقة ٨٠٠ بالألف',
      'التراجع ٧ خطوات: حذف ثم نقل ثم إعادة تسمية ثم إنشاء ثم أرشفة',
    ],
    spacings: <double>[6, 8, 10, 12, 14, 20],
    cardHeights: <double>[48, 56, 104, 124, 196, 288],
    radii: <double>[4, 14, 16, 18, 20, 24],
    typeSizes: <double>[11, 12.5, 15, 18, 24, 32],
    centeredBlocks: 1,
    totalBlocks: 5,
    gradientCount: 0,
    shadowCount: 0,
    purpleGradientCount: 0,
    gradientTextCount: 0,
    decorativeGlassCount: 0,
    functionalGlassCount: 4,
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

  /// Live audit verdict for the gen-15 controls composition.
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
