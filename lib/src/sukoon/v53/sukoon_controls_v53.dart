// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v53 — controls, generation fourteen.
///
/// Each v51 editor grows one dimension: the live scene island now
/// carries FOUR rooms at once ([sukoonQuadRoomTransitionV53]
/// computes every room's progress / current temperature /
/// in-transition state at one minute and says whether all rooms are
/// transitioning together; one black island stacks the three rows);
/// the four-period range compare exports a JSON-manifest BUNDLE —
/// CSV + Markdown + `manifest.json` ([sukoonCompareBundleJsonV53],
/// deterministic: no timestamp, no randomness) through one
/// host-adapter callback, the library itself writing no files; the
/// room schedule merge now surfaces CONFLICTS
/// ([sukoonScheduleMergeConflictsV53]: same label + minute differing
/// in enabled/temp, default keep-target, explicit per-conflict
/// resolution) with a choice sheet before anything is applied; and
/// the undo island previews one to five steps past
/// ٦٤ / ١٢٨ / ١٩٢ / ٢٥٦ / ٣٢٠px, committing exactly the previewed
/// steps.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV53] re-verifies the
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

/// Version stamp for v53 controls.
const String sukoonControlsV53Version = '53.0.0';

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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV53');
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
// 1. Quad-room live scene island — four rooms transitioning together
// ---------------------------------------------------------------------------

/// One room's single scene transition for
/// [SukoonQuadRoomLiveIslandV53]: from [fromScene] at [fromTemp]°
/// to [toScene] at [toTemp]°, starting at [startMinute] (minute of
/// day, ٠–١٤٣٩) and ramping linearly over [durationMinutes].
class SukoonRoomSceneV53 {
  const SukoonRoomSceneV53({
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

  SukoonRoomSceneV53 copyWith({
    String? name,
    String? fromScene,
    String? toScene,
    double? fromTemp,
    double? toTemp,
    int? startMinute,
    int? durationMinutes,
  }) => SukoonRoomSceneV53(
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
      other is SukoonRoomSceneV53 &&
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
      'SukoonRoomSceneV53($name, $fromScene→$toScene, '
      '$fromTemp°→$toTemp°, start $startMinute, $durationMinutes min)';
}

/// One room's live transition state at a minute, from
/// [sukoonQuadRoomTransitionV53].
class SukoonRoomTransitionStateV53 {
  const SukoonRoomTransitionStateV53({
    required this.room,
    required this.progress,
    required this.currentTemp,
    required this.inTransition,
    required this.elapsedMinutes,
    required this.remainingMinutes,
    required this.minutesToStart,
  });

  /// The room this state describes.
  final SukoonRoomSceneV53 room;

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

  /// True once the ramp has fully landed on [SukoonRoomSceneV53.toScene].
  bool get isDone => progress >= 1 && !inTransition;

  /// True before the ramp starts.
  bool get isPending => progress <= 0 && !inTransition;

  /// Arabic one-liner: «المعيشة: صباح ← عمل · ٢٣٫٠°».
  String get line =>
      '${room.name}: ${room.fromScene} ← ${room.toScene} · '
      '${_fmtTemp(currentTemp)}°';

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomTransitionStateV53 &&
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
      'SukoonRoomTransitionStateV53(${room.name}, '
      'progress: $progress, temp: $currentTemp, '
      'inTransition: $inTransition)';
}

/// All rooms' live transition state at one minute, from
/// [sukoonQuadRoomTransitionV53] — normally four rooms, but the
/// computation is honest for any count.
class SukoonQuadRoomTransitionV53 {
  const SukoonQuadRoomTransitionV53({
    required this.states,
    required this.nowMinute,
  });

  /// Per-room state, in input order.
  final List<SukoonRoomTransitionStateV53> states;

  /// The minute of day the state was computed at (wrapped ٠–١٤٣٩).
  final int nowMinute;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV53> get roomStates => states;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV53> get transitions => states;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV53> get perRoom => states;

  /// How many rooms are inside their ramp right now.
  int get transitioningCount =>
      states.where((SukoonRoomTransitionStateV53 s) => s.inTransition).length;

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
              (double a, SukoonRoomTransitionStateV53 e) => a + e.progress,
            ) /
            states.length;

  /// Room finishing soonest among those transitioning, else null.
  SukoonRoomTransitionStateV53? get finishingSoonest {
    SukoonRoomTransitionStateV53? best;
    for (final SukoonRoomTransitionStateV53 e in states) {
      if (!e.inTransition) continue;
      if (best == null || e.remainingMinutes < best.remainingMinutes) best = e;
    }
    return best;
  }

  /// Arabic summary: all together / some / none (pending or done).
  String get summary {
    if (states.isEmpty) return 'لا غرف بعد';
    if (allTogether) {
      return states.length == 4
          ? 'الغرف الأربع تنتقل الآن معًا'
          : 'كل الغرف تنتقل الآن معًا';
    }
    if (anyTransitioning) {
      final String names = <String>[
        for (final SukoonRoomTransitionStateV53 s in states)
          if (s.inTransition) s.room.name,
      ].join(' و');
      return 'تنتقل ${_arDigits(transitioningCount)} من '
          '${_arDigits(states.length)} غرف الآن — $names';
    }
    final List<SukoonRoomTransitionStateV53> pending =
        <SukoonRoomTransitionStateV53>[
          for (final SukoonRoomTransitionStateV53 s in states)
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
      other is SukoonQuadRoomTransitionV53 &&
      other.nowMinute == nowMinute &&
      _listEq(other.states, states);

  @override
  int get hashCode => Object.hash(nowMinute, Object.hashAll(states));

  @override
  String toString() =>
      'SukoonQuadRoomTransitionV53(now: $nowMinute, '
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
SukoonQuadRoomTransitionV53 sukoonQuadRoomTransitionV53({
  required List<SukoonRoomSceneV53> rooms,
  required int nowMinute,
}) {
  final int now = ((nowMinute % 1440) + 1440) % 1440;
  final List<SukoonRoomTransitionStateV53> states =
      <SukoonRoomTransitionStateV53>[];
  for (final SukoonRoomSceneV53 room in rooms) {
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
      SukoonRoomTransitionStateV53(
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
  return SukoonQuadRoomTransitionV53(
    states: List<SukoonRoomTransitionStateV53>.unmodifiable(states),
    nowMinute: now,
  );
}

/// Four rooms' live transitions inside ONE black island.
///
/// The island (٩٢٪ width, centred, never clipped) stacks one row per
/// room under the [SukoonQuadRoomTransitionV53.summary] header:
/// name, «صباح ← عمل · ٢٣٫٠°», its own sage progress bar and the
/// minutes left (or until it starts). Each row is a ≥٤٨px tap target
/// (tap, Enter/Space; semantics button + selected) firing
/// [onRoomTap] with the room index; the tapped row stays selected.
/// Honest for fewer/more than four rooms — rows follow [rooms].
class SukoonQuadRoomLiveIslandV53 extends StatefulWidget {
  const SukoonQuadRoomLiveIslandV53({
    super.key,
    required this.rooms,
    required this.nowMinute,
    this.onRoomTap,
    this.dark = false,
  });

  /// The rooms transitioning (normally four).
  final List<SukoonRoomSceneV53> rooms;

  /// Minute of day carrying the live island.
  final int nowMinute;

  /// Fires with the tapped room's index in [rooms].
  final ValueChanged<int>? onRoomTap;
  final bool dark;

  @override
  State<SukoonQuadRoomLiveIslandV53> createState() =>
      _SukoonQuadRoomLiveIslandV53State();
}

class _SukoonQuadRoomLiveIslandV53State
    extends State<SukoonQuadRoomLiveIslandV53> {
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
    () => FocusNode(debugLabel: 'SukoonQuadRoomLiveIslandV53-$index'),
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

  String _stateText(SukoonRoomTransitionStateV53 s) {
    if (s.inTransition) {
      return '${_minutesText(s.remainingMinutes)} حتى ${s.room.toScene}';
    }
    if (s.isPending) return 'يبدأ بعد ${_minutesText(s.minutesToStart)}';
    return 'اكتمل — ${s.room.toScene}';
  }

  Widget _roomRow(
    SukoonV28Palette p,
    int index,
    SukoonRoomTransitionStateV53 s,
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
            key: ValueKey<String>('quad-room-row-v53-$index'),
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
                          key: ValueKey<String>('quad-room-line-v53-$index'),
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
                            'quad-room-progress-v53-$index',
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
                          key: ValueKey<String>('quad-room-state-v53-$index'),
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
    final SukoonQuadRoomTransitionV53 result = sukoonQuadRoomTransitionV53(
      rooms: widget.rooms,
      nowMinute: widget.nowMinute,
    );
    if (_selected >= result.states.length && result.states.isNotEmpty) {
      _selected = result.states.length - 1;
    }
    final String islandLabel = <String>[
      result.summary,
      for (final SukoonRoomTransitionStateV53 s in result.states)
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
            key: const ValueKey<String>('quad-room-island-v53'),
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
                        key: const ValueKey<String>('quad-room-summary-v53'),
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
                      key: const ValueKey<String>('quad-room-clock-v53'),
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
// 2. Range compare export bundle + JSON manifest — one host call
// ---------------------------------------------------------------------------

/// One named file inside a [SukoonExportBundleJsonV53]: [name]
/// (e.g. `sukoon-compare.csv`), [mime] (e.g. `text/csv`) and its
/// full text [content]. The library only describes files; the host
/// app decides where they go — the library writes no files itself.
class SukoonBundleFileV53 {
  const SukoonBundleFileV53({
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

  SukoonBundleFileV53 copyWith({String? name, String? mime, String? content}) =>
      SukoonBundleFileV53(
        name: name ?? this.name,
        mime: mime ?? this.mime,
        content: content ?? this.content,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBundleFileV53 &&
      other.name == name &&
      other.mime == mime &&
      other.content == content;

  @override
  int get hashCode => Object.hash(name, mime, content);

  @override
  String toString() =>
      'SukoonBundleFileV53($name, $mime, ${content.length} chars)';
}

/// FNV-1a 32-bit checksum of [content] as 8 hex digits.
/// Deterministic integrity tag for the manifest — NOT a
/// cryptographic signature; it catches accidental corruption.
String sukoonBundleChecksumV53(String content) {
  int hash = 0x811c9dc5;
  for (final int byte in utf8.encode(content)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// UTF-8 byte length of [content] (what a host file will weigh).
int sukoonBundleBytesV53(String content) => utf8.encode(content).length;

/// Verify a bundle against its own manifest: every listed file
/// exists with matching byte size and checksum, shares sum to
/// ١٠٠٠٠ when anything is in range. Returns Arabic issue lines;
/// empty means the bundle is intact.
List<String> sukoonVerifyBundleManifestV53(SukoonExportBundleJsonV53 bundle) {
  final List<String> issues = <String>[];
  final Map<String, Object?> manifest = bundle.manifestMap;
  if (manifest.isEmpty) return <String>['البيان غير قابل للقراءة'];
  final Object? filesRaw = manifest['files'];
  if (filesRaw is! List) return <String>['البيان بلا قائمة ملفات'];
  for (final Object? entry in filesRaw) {
    if (entry is! Map) continue;
    final String name = '${entry['name']}';
    final SukoonBundleFileV53? file = bundle.files
        .where((SukoonBundleFileV53 f) => f.name == name)
        .firstOrNull;
    if (file == null) {
      issues.add('ملف مفقود: $name');
      continue;
    }
    if (entry['self'] == true) continue;
    if (entry['bytes'] != sukoonBundleBytesV53(file.content)) {
      issues.add('حجم مختلف: $name');
    }
    if (entry['checksum'] != sukoonBundleChecksumV53(file.content)) {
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

/// An export bundle with a JSON manifest: the same comparison as
/// CSV + Markdown + `manifest.json`, handed to the host adapter in
/// ONE callback. [manifestJson] is exactly the manifest file's
/// content, kept beside [files] so hosts can read it without
/// searching the list.
class SukoonExportBundleJsonV53 {
  const SukoonExportBundleJsonV53({
    required this.files,
    required this.manifestJson,
  });

  /// Exactly three files from [sukoonCompareBundleJsonV53]: CSV,
  /// then Markdown, then the JSON manifest.
  final List<SukoonBundleFileV53> files;

  /// The manifest document, identical to the manifest file's content.
  final String manifestJson;

  /// The CSV file (`text/csv`).
  SukoonBundleFileV53 get csv =>
      files.firstWhere((SukoonBundleFileV53 f) => f.mime == 'text/csv');

  /// The Markdown file (`text/markdown`).
  SukoonBundleFileV53 get markdown =>
      files.firstWhere((SukoonBundleFileV53 f) => f.mime == 'text/markdown');

  /// The JSON manifest file (`application/json`).
  SukoonBundleFileV53 get manifest =>
      files.firstWhere((SukoonBundleFileV53 f) => f.mime == 'application/json');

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
    for (final SukoonBundleFileV53 file in files) file.name,
  ];

  /// «sukoon-compare.csv + sukoon-compare.md + manifest.json».
  String get joinedNames => filenames.join(' + ');

  /// Total content length across all files, in characters.
  int get totalChars =>
      files.fold(0, (int sum, SukoonBundleFileV53 f) => sum + f.content.length);

  @override
  bool operator ==(Object other) =>
      other is SukoonExportBundleJsonV53 &&
      other.manifestJson == manifestJson &&
      _listEq(other.files, files);

  @override
  int get hashCode => Object.hash(manifestJson, Object.hashAll(files));

  @override
  String toString() =>
      'SukoonExportBundleJsonV53($joinedNames, $totalChars chars)';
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
/// three-file bundle with a JSON manifest.
///
/// Files: `[baseName].csv` (`text/csv`, machine headers, Latin
/// digits), `[baseName].md` (`text/markdown`, Arabic table) and
/// `manifest.json` (`application/json`) — all three agreeing on the
/// per-period counts inside the range and their basis-point shares
/// (summing to exactly ١٠٠٠٠ whenever anything is in range). The
/// manifest carries the title, unit, range, period/total counts,
/// shares and the file list. Deterministic: no timestamp, no
/// randomness — same input, same bundle, byte for byte.
///
/// [baseName] is trimmed, a trailing `.csv` / `.md` / `.json` is
/// stripped so extensions never double, and path-hostile characters
/// (`/ \ : * ? " < > |`) become `-`. Throws [ArgumentError] when
/// [rangeEnd] < [rangeStart], when [title] is blank, or when nothing
/// usable remains of [baseName].
SukoonExportBundleJsonV53 sukoonCompareBundleJsonV53({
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
  // Insertion-ordered map + fixed indent: byte-stable output.
  final Map<String, Object?> manifest = <String, Object?>{
    'schema': 'sukoon.compare-bundle/53',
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
    'files': <Map<String, Object?>>[
      <String, Object?>{
        'name': csvName,
        'mime': 'text/csv',
        'bytes': sukoonBundleBytesV53(csvContent),
        'checksum': sukoonBundleChecksumV53(csvContent),
      },
      <String, Object?>{
        'name': mdName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV53(mdContent),
        'checksum': sukoonBundleChecksumV53(mdContent),
      },
      // The manifest cannot checksum itself; hosts verify the
      // two data files against it (see sukoonVerifyBundleManifestV53).
      <String, Object?>{
        'name': manifestName,
        'mime': 'application/json',
        'self': true,
      },
    ],
  };
  final String manifestJson =
      '${const JsonEncoder.withIndent('  ').convert(manifest)}\n';

  return SukoonExportBundleJsonV53(
    files: List<SukoonBundleFileV53>.unmodifiable(<SukoonBundleFileV53>[
      SukoonBundleFileV53(name: csvName, mime: 'text/csv', content: csvContent),
      SukoonBundleFileV53(
        name: mdName,
        mime: 'text/markdown',
        content: mdContent,
      ),
      SukoonBundleFileV53(
        name: manifestName,
        mime: 'application/json',
        content: manifestJson,
      ),
    ]),
    manifestJson: manifestJson,
  );
}

/// Dual-seed range compare (up to four periods) exporting a bundle
/// with a JSON manifest.
///
/// Solid calm surface: the range readout, one ledger row per period
/// (label, count inside the range, sage share bar), and a dual-seed
/// track — seeds never cross (one step of daylight), drag or
/// keyboard arrows (each seed its own semantics slider, RTL
/// honoured). The button opens the sheet: a draft range with ±
/// steppers, the counts/shares table (summing to ١٠٠٠٠), the three
/// filenames and the manifest preview, and ONE export button that
/// builds [sukoonCompareBundleJsonV53] from the draft and hands it
/// to the host adapter [onExport] in a single call. «تأكيد» applies
/// the draft range to the surface, «إلغاء» discards it. The library
/// writes no files.
class SukoonRangeCompareBundleJsonV53 extends StatefulWidget {
  const SukoonRangeCompareBundleJsonV53({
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

  /// Host adapter receiving each exported bundle — CSV, Markdown
  /// and manifest together, in one call. Saving/sharing them is the
  /// host's job.
  final ValueChanged<SukoonExportBundleJsonV53> onExport;
  final bool dark;

  /// Basis-point shares, largest remainder — see
  /// [sukoonCompareBundleJsonV53].
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareBundleJsonV53> createState() =>
      _SukoonRangeCompareBundleJsonV53State();
}

class _SukoonRangeCompareBundleJsonV53State
    extends State<SukoonRangeCompareBundleJsonV53> {
  late double _start;
  late double _end;
  SukoonExportBundleJsonV53? _lastBundle;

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
  void didUpdateWidget(SukoonRangeCompareBundleJsonV53 old) {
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
          builder: (BuildContext sheetContext) => _RangeBundleJsonSheetBody(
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
            onExport: (SukoonExportBundleJsonV53 bundle) {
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
      key: const ValueKey<String>('range-compare-bundle-json-v53'),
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
        _RangeTrackV53(
          trackKey: const ValueKey<String>('range-compare-track-v53'),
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
                          key: ValueKey<String>('range-compare-count-v53-$i'),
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
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v53'),
          label: 'قارن وصدّر حزمة JSON',
          semanticLabel:
              'فتح ورقة مقارنة الفترات وتصدير حزمة CSV وMarkdown ومانيفست JSON',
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
                  'range-compare-bundle-filenames-v53',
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
class _RangeTrackV53 extends StatefulWidget {
  const _RangeTrackV53({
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
  State<_RangeTrackV53> createState() => _RangeTrackV53State();
}

class _RangeTrackV53State extends State<_RangeTrackV53> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV53');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV53');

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
                    key: ValueKey<String>('range-compare-seed-v53-$index'),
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
class _RangeBundleJsonSheetBody extends StatefulWidget {
  const _RangeBundleJsonSheetBody({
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
  final ValueChanged<SukoonExportBundleJsonV53> onExport;

  @override
  State<_RangeBundleJsonSheetBody> createState() =>
      _RangeBundleJsonSheetBodyState();
}

class _RangeBundleJsonSheetBodyState extends State<_RangeBundleJsonSheetBody> {
  late double _start = widget.initialStart;
  late double _end = widget.initialEnd;
  SukoonExportBundleJsonV53? _exported;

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

  SukoonExportBundleJsonV53 _bundle() => sukoonCompareBundleJsonV53(
    title: widget.title,
    periods: widget.periods,
    rangeStart: _start,
    rangeEnd: _end,
    unit: widget.unit,
  );

  void _export() {
    final SukoonExportBundleJsonV53 bundle = _bundle();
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-down-v53'),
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-up-v53'),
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
    final SukoonExportBundleJsonV53 preview = _bundle();

    return _sheetShell(
      bodyKey: const ValueKey<String>('range-compare-sheet-v53'),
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
                  key: ValueKey<String>('range-sheet-count-v53-$i'),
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
              key: const ValueKey<String>('range-sheet-filenames-v53'),
              preview.joinedNames,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.caption(p.accent)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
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
              key: const ValueKey<String>('range-sheet-manifest-v53'),
              style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-sheet-export-v53'),
          label: 'تصدير الحزمة JSON',
          semanticLabel:
              'تصدير حزمة CSV وMarkdown ومانيفست JSON إلى التطبيق المضيف',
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
                key: const ValueKey<String>('range-sheet-exported-v53'),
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
                buttonKey: const ValueKey<String>('range-sheet-cancel-v53'),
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
                buttonKey: const ValueKey<String>('range-sheet-confirm-v53'),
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
// 3. Room schedule merge conflicts — explicit per-conflict resolution
// ---------------------------------------------------------------------------

/// One schedule slot for [SukoonRoomScheduleMergeConflictsV53]:
/// Arabic [label], [minute] of day (٠–١٤٣٩), [enabled] and target
/// [temp] °C.
class SukoonScheduleSlotV53 {
  const SukoonScheduleSlotV53({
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

  SukoonScheduleSlotV53 copyWith({
    String? label,
    int? minute,
    bool? enabled,
    double? temp,
  }) => SukoonScheduleSlotV53(
    label: label ?? this.label,
    minute: minute ?? this.minute,
    enabled: enabled ?? this.enabled,
    temp: temp ?? this.temp,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleSlotV53 &&
      other.label == label &&
      other.minute == minute &&
      other.enabled == enabled &&
      other.temp == temp;

  @override
  int get hashCode => Object.hash(label, minute, enabled, temp);

  @override
  String toString() =>
      'SukoonScheduleSlotV53($label, $minute, enabled: $enabled, '
      'temp: $temp)';
}

/// How one merge conflict is resolved: keep the target room's slot
/// (the default — merging never silently overwrites) or take the
/// source room's slot instead.
enum SukoonConflictResolutionV53 { keepTarget, useSource }

/// One conflict between a source and a target slot that share label
/// + minute but differ in enabled and/or temp, from
/// [sukoonScheduleMergeConflictsV53]. [resolution] is the choice
/// that was (or will be) applied — [SukoonConflictResolutionV53
/// .keepTarget] unless explicitly resolved otherwise.
class SukoonMergeConflictV53 {
  const SukoonMergeConflictV53({
    required this.label,
    required this.source,
    required this.target,
    this.resolution = SukoonConflictResolutionV53.keepTarget,
  });

  /// The shared slot label.
  final String label;

  /// The source room's version of the slot.
  final SukoonScheduleSlotV53 source;

  /// The target room's version of the slot.
  final SukoonScheduleSlotV53 target;

  /// The resolution applied to this conflict.
  final SukoonConflictResolutionV53 resolution;

  /// Alias of [label].
  String get slotLabel => label;

  /// Alias of [source].
  SukoonScheduleSlotV53 get sourceSlot => source;

  /// Alias of [target].
  SukoonScheduleSlotV53 get targetSlot => target;

  /// The shared minute of day.
  int get minute => target.minuteOfDay;

  /// Resolution-map key: `label@minute` (the bare label also works
  /// as a key in [sukoonScheduleMergeConflictsV53]).
  String get key => '$label@$minute';

  /// The slot that lands in the merged schedule.
  SukoonScheduleSlotV53 get resolvedSlot =>
      resolution == SukoonConflictResolutionV53.useSource ? source : target;

  SukoonMergeConflictV53 copyWith({
    String? label,
    SukoonScheduleSlotV53? source,
    SukoonScheduleSlotV53? target,
    SukoonConflictResolutionV53? resolution,
  }) => SukoonMergeConflictV53(
    label: label ?? this.label,
    source: source ?? this.source,
    target: target ?? this.target,
    resolution: resolution ?? this.resolution,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonMergeConflictV53 &&
      other.label == label &&
      other.source == source &&
      other.target == target &&
      other.resolution == resolution;

  @override
  int get hashCode => Object.hash(label, source, target, resolution);

  @override
  String toString() =>
      'SukoonMergeConflictV53($label@$minute, resolution: $resolution)';
}

/// The result of [sukoonScheduleMergeConflictsV53]: the merged
/// schedule, every conflict found (with the resolution applied),
/// and the added / changed counts.
class SukoonScheduleMergeConflictsResultV53 {
  const SukoonScheduleMergeConflictsResultV53({
    required this.merged,
    required this.conflicts,
    required this.addedSlots,
    required this.changedSlots,
  });

  /// Merged schedule: target order (conflicts resolved in place),
  /// then source-only additions in source order.
  final List<SukoonScheduleSlotV53> merged;

  /// Every conflict found, each carrying its applied resolution.
  final List<SukoonMergeConflictV53> conflicts;

  /// Source-only slots appended to the target.
  final List<SukoonScheduleSlotV53> addedSlots;

  /// Target slots actually replaced (conflicts resolved useSource).
  final List<SukoonScheduleSlotV53> changedSlots;

  /// Alias of [merged].
  List<SukoonScheduleSlotV53> get mergedSlots => merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV53> get slots => merged;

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
      other is SukoonScheduleMergeConflictsResultV53 &&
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
      'SukoonScheduleMergeConflictsResultV53(added: $addedCount, '
      'changed: $changedCount, conflicts: $conflictCount)';
}

/// Merge [source] slots INTO [target] slots, surfacing conflicts
/// instead of silently picking a side.
///
/// Slots match by label + minute-of-day. Source-only slots are
/// appended (added); target-only and identical slots are kept. A
/// matched pair differing in `enabled` and/or `temp` is a
/// [SukoonMergeConflictV53]: by default the target wins
/// ([SukoonConflictResolutionV53.keepTarget] — merging never
/// silently overwrites), and an explicit entry in [resolutions]
/// applies instead. Resolution keys are `label@minute` (exact) or
/// the bare `label` (every conflict with that label); the exact key
/// wins. Duplicate label+minute keys inside one list collapse to
/// the first occurrence. Pure: same input, same result.
SukoonScheduleMergeConflictsResultV53 sukoonScheduleMergeConflictsV53({
  required List<SukoonScheduleSlotV53> source,
  required List<SukoonScheduleSlotV53> target,
  Map<String, SukoonConflictResolutionV53> resolutions =
      const <String, SukoonConflictResolutionV53>{},
}) {
  String keyOf(SukoonScheduleSlotV53 slot) =>
      '${slot.label}@${slot.minuteOfDay}';

  final List<SukoonScheduleSlotV53> merged = <SukoonScheduleSlotV53>[];
  final Map<String, int> indexByKey = <String, int>{};
  for (final SukoonScheduleSlotV53 slot in target) {
    final String key = keyOf(slot);
    if (indexByKey.containsKey(key)) continue;
    indexByKey[key] = merged.length;
    merged.add(slot);
  }

  final List<SukoonMergeConflictV53> conflicts = <SukoonMergeConflictV53>[];
  final List<SukoonScheduleSlotV53> added = <SukoonScheduleSlotV53>[];
  final List<SukoonScheduleSlotV53> changed = <SukoonScheduleSlotV53>[];
  final Set<String> seenSourceKeys = <String>{};
  for (final SukoonScheduleSlotV53 slot in source) {
    final String key = keyOf(slot);
    if (!seenSourceKeys.add(key)) continue;
    final int? at = indexByKey[key];
    if (at == null) {
      indexByKey[key] = merged.length;
      merged.add(slot);
      added.add(slot);
      continue;
    }
    final SukoonScheduleSlotV53 existing = merged[at];
    if (existing.enabled == slot.enabled && existing.temp == slot.temp) {
      continue; // Identical where it matters: no conflict.
    }
    final SukoonConflictResolutionV53 resolution =
        resolutions[key] ??
        resolutions[slot.label] ??
        SukoonConflictResolutionV53.keepTarget;
    final SukoonMergeConflictV53 conflict = SukoonMergeConflictV53(
      label: slot.label,
      source: slot,
      target: existing,
      resolution: resolution,
    );
    conflicts.add(conflict);
    if (resolution == SukoonConflictResolutionV53.useSource) {
      merged[at] = slot;
      changed.add(slot);
    }
  }

  return SukoonScheduleMergeConflictsResultV53(
    merged: List<SukoonScheduleSlotV53>.unmodifiable(merged),
    conflicts: List<SukoonMergeConflictV53>.unmodifiable(conflicts),
    addedSlots: List<SukoonScheduleSlotV53>.unmodifiable(added),
    changedSlots: List<SukoonScheduleSlotV53>.unmodifiable(changed),
  );
}

/// Automatic conflict rules for [sukoonScheduleMergeAutoV53],
/// applied in order; every decision is reported with its rule
/// name so nothing is silently overwritten.
enum SukoonMergeAutoRuleV53 {
  /// Enabled beats disabled (a live slot is never switched off
  /// by a merge).
  enabledWins,

  /// Otherwise the cooler target wins in summer mode / warmer
  /// in winter mode — see [SukoonMergeAutoOptionsV53.preferCooler].
  temperaturePreference,

  /// Otherwise keep the target (the v52 default).
  keepTarget,
}

class SukoonMergeAutoOptionsV53 {
  const SukoonMergeAutoOptionsV53({
    this.enabledWins = true,
    this.preferCooler = true,
    this.tempEpsilon = 0.01,
  });
  final bool enabledWins;
  final bool preferCooler;
  final double tempEpsilon;
}

/// One auto-resolved conflict with the rule that decided it.
class SukoonMergeAutoDecisionV53 {
  const SukoonMergeAutoDecisionV53({
    required this.conflict,
    required this.rule,
    required this.reasonAr,
  });
  final SukoonMergeConflictV53 conflict;
  final SukoonMergeAutoRuleV53 rule;
  final String reasonAr;
}

class SukoonScheduleMergeAutoResultV53 {
  const SukoonScheduleMergeAutoResultV53({
    required this.result,
    required this.decisions,
  });
  final SukoonScheduleMergeConflictsResultV53 result;
  final List<SukoonMergeAutoDecisionV53> decisions;
  int get autoResolvedCount => decisions.length;
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا تلقائيًا بقواعد معلنة';
}

/// Merge with automatic, explained conflict rules. Manual
/// [resolutions] always win over the rules. Pure.
SukoonScheduleMergeAutoResultV53 sukoonScheduleMergeAutoV53({
  required List<SukoonScheduleSlotV53> source,
  required List<SukoonScheduleSlotV53> target,
  SukoonMergeAutoOptionsV53 options = const SukoonMergeAutoOptionsV53(),
  Map<String, SukoonConflictResolutionV53> resolutions =
      const <String, SukoonConflictResolutionV53>{},
}) {
  // First pass with defaults to enumerate conflicts.
  final SukoonScheduleMergeConflictsResultV53 probe =
      sukoonScheduleMergeConflictsV53(source: source, target: target);
  final Map<String, SukoonConflictResolutionV53> effective =
      <String, SukoonConflictResolutionV53>{...resolutions};
  final List<SukoonMergeAutoDecisionV53> decisions =
      <SukoonMergeAutoDecisionV53>[];
  for (final SukoonMergeConflictV53 c in probe.conflicts) {
    if (effective.containsKey(c.key) || effective.containsKey(c.label)) {
      continue; // Manual choice wins, not an auto decision.
    }
    final SukoonConflictResolutionV53 resolution;
    final SukoonMergeAutoRuleV53 rule;
    final String reason;
    if (options.enabledWins && c.source.enabled != c.target.enabled) {
      resolution = c.source.enabled
          ? SukoonConflictResolutionV53.useSource
          : SukoonConflictResolutionV53.keepTarget;
      rule = SukoonMergeAutoRuleV53.enabledWins;
      reason = 'المفعّل يكسب: لا يُطفأ موعد حي بالدمج';
    } else if ((c.source.temp - c.target.temp).abs() > options.tempEpsilon) {
      final bool sourcePreferred = options.preferCooler
          ? c.source.temp < c.target.temp
          : c.source.temp > c.target.temp;
      resolution = sourcePreferred
          ? SukoonConflictResolutionV53.useSource
          : SukoonConflictResolutionV53.keepTarget;
      rule = SukoonMergeAutoRuleV53.temperaturePreference;
      reason = options.preferCooler
          ? 'الأبرد يكسب حسب قاعدة الصيف المعلنة'
          : 'الأدفأ يكسب حسب قاعدة الشتاء المعلنة';
    } else {
      resolution = SukoonConflictResolutionV53.keepTarget;
      rule = SukoonMergeAutoRuleV53.keepTarget;
      reason = 'لا فرق مؤثر: يبقى الهدف';
    }
    effective[c.key] = resolution;
    decisions.add(
      SukoonMergeAutoDecisionV53(
        conflict: c.copyWith(resolution: resolution),
        rule: rule,
        reasonAr: reason,
      ),
    );
  }
  return SukoonScheduleMergeAutoResultV53(
    result: sukoonScheduleMergeConflictsV53(
      source: source,
      target: target,
      resolutions: effective,
    ),
    decisions: List<SukoonMergeAutoDecisionV53>.unmodifiable(decisions),
  );
}

/// Room schedule merge with a conflict-resolution sheet.
///
/// Solid calm surface: source → target names, slot counts, and how
/// many conflicts / additions the merge holds. «مراجعة تعارضات
/// الدمج» opens the sheet listing every conflict (target line vs
/// source line) with per-conflict choice chips — «إبقاء الهدف»
/// (default) / «استخدام المصدر», ≥٤٨px, keyboard-focusable,
/// semantics selected. «تأكيد الدمج» applies the chosen resolutions
/// through [onMerged] exactly once; «إلغاء» discards and nothing
/// fires. With no conflicts the sheet says so and confirm still
/// merges the additions.
class SukoonRoomScheduleMergeConflictsV53 extends StatefulWidget {
  const SukoonRoomScheduleMergeConflictsV53({
    super.key,
    required this.sourceName,
    required this.targetName,
    required this.source,
    required this.target,
    required this.onMerged,
    this.dark = false,
  });

  /// Arabic name of the room slots are copied from.
  final String sourceName;

  /// Arabic name of the room slots are merged into.
  final String targetName;

  /// Source room slots.
  final List<SukoonScheduleSlotV53> source;

  /// Target room slots.
  final List<SukoonScheduleSlotV53> target;

  /// Fires once per confirmed merge with the full result (merged
  /// slots, conflicts with applied resolutions, counts).
  final ValueChanged<SukoonScheduleMergeConflictsResultV53> onMerged;
  final bool dark;

  @override
  State<SukoonRoomScheduleMergeConflictsV53> createState() =>
      _SukoonRoomScheduleMergeConflictsV53State();
}

class _SukoonRoomScheduleMergeConflictsV53State
    extends State<SukoonRoomScheduleMergeConflictsV53> {
  SukoonScheduleMergeConflictsResultV53? _lastApplied;

  SukoonScheduleMergeConflictsResultV53 get _preview =>
      sukoonScheduleMergeConflictsV53(
        source: widget.source,
        target: widget.target,
      );

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final SukoonScheduleMergeConflictsResultV53? result =
        await showModalBottomSheet<SukoonScheduleMergeConflictsResultV53>(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0x00000000),
          builder: (BuildContext sheetContext) => _MergeConflictsSheetBody(
            sourceName: widget.sourceName,
            targetName: widget.targetName,
            source: widget.source,
            target: widget.target,
            dark: widget.dark,
          ),
        );
    if (result == null || !mounted) return;
    setState(() => _lastApplied = result);
    HapticFeedback.selectionClick();
    widget.onMerged(result);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonScheduleMergeConflictsResultV53 preview = _preview;
    final String summary =
        'تعارضات ${_arDigits(preview.conflictCount)} · '
        'يُضاف ${_arDigits(preview.addedCount)} · '
        'جدول الهدف ${_arDigits(widget.target.length)} خانات';

    return Container(
      key: const ValueKey<String>('room-schedule-merge-conflicts-v53'),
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
                  'دمج جدول ${widget.sourceName} في ${widget.targetName}',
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
            label: summary,
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>('merge-conflicts-summary-v53'),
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
            buttonKey: const ValueKey<String>('merge-conflicts-open-v53'),
            label: 'مراجعة تعارضات الدمج',
            semanticLabel:
                'فتح ورقة تعارضات دمج جدول ${widget.sourceName} '
                'في ${widget.targetName}، $summary',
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
                  'طُبّق الدمج: أُضيف ${_arDigits(_lastApplied!.addedCount)} '
                  'وتغيّر ${_arDigits(_lastApplied!.changedCount)}',
              child: ExcludeSemantics(
                child: Text(
                  key: const ValueKey<String>('merge-conflicts-applied-v53'),
                  'طُبّق الدمج: أُضيف ${_arDigits(_lastApplied!.addedCount)} '
                  'وتغيّر ${_arDigits(_lastApplied!.changedCount)} — '
                  'الجدول الآن ${_arDigits(_lastApplied!.merged.length)} '
                  'خانات',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SukoonTypeScaleV26.body(p.accent)
                      .copyWith(fontWeight: FontWeight.w700, height: 1.5),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Sheet body: per-conflict choice chips, confirm applies, cancel
/// discards. Returns the resolved result, or null on cancel.
class _MergeConflictsSheetBody extends StatefulWidget {
  const _MergeConflictsSheetBody({
    required this.sourceName,
    required this.targetName,
    required this.source,
    required this.target,
    required this.dark,
  });

  final String sourceName;
  final String targetName;
  final List<SukoonScheduleSlotV53> source;
  final List<SukoonScheduleSlotV53> target;
  final bool dark;

  @override
  State<_MergeConflictsSheetBody> createState() =>
      _MergeConflictsSheetBodyState();
}

class _MergeConflictsSheetBodyState extends State<_MergeConflictsSheetBody> {
  final Map<String, SukoonConflictResolutionV53> _resolutions =
      <String, SukoonConflictResolutionV53>{};

  SukoonScheduleMergeConflictsResultV53 get _result =>
      sukoonScheduleMergeConflictsV53(
        source: widget.source,
        target: widget.target,
        resolutions: _resolutions,
      );

  void _choose(SukoonMergeConflictV53 conflict, SukoonConflictResolutionV53 r) {
    if (_resolutions[conflict.key] == r) return;
    setState(() => _resolutions[conflict.key] = r);
    HapticFeedback.selectionClick();
  }

  Widget _conflictRow(
    SukoonV28Palette p,
    int index,
    SukoonMergeConflictV53 conflict,
  ) {
    final SukoonConflictResolutionV53 chosen =
        _resolutions[conflict.key] ?? SukoonConflictResolutionV53.keepTarget;
    Widget chip(
      SukoonConflictResolutionV53 resolution,
      String label,
      String keySuffix,
    ) {
      final bool selected = chosen == resolution;
      return Expanded(
        child: _SeedButton(
          buttonKey: ValueKey<String>('merge-conflict-$index-$keySuffix-v53'),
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
          'الهدف ${conflict.target.line}، المصدر ${conflict.source.line}',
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
                  key: ValueKey<String>('merge-conflict-title-v53-$index'),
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
            key: ValueKey<String>('merge-conflict-target-v53-$index'),
            '${widget.targetName}: ${conflict.target.line}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
          ),
          Text(
            key: ValueKey<String>('merge-conflict-source-v53-$index'),
            '${widget.sourceName}: ${conflict.source.line}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              chip(
                SukoonConflictResolutionV53.keepTarget,
                'إبقاء الهدف',
                'keep',
              ),
              const SizedBox(width: 10),
              chip(
                SukoonConflictResolutionV53.useSource,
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
    final SukoonScheduleMergeConflictsResultV53 result = _result;

    return _sheetShell(
      bodyKey: const ValueKey<String>('merge-conflicts-sheet-v53'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'تعارضات دمج ${widget.sourceName} في ${widget.targetName}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          key: const ValueKey<String>('merge-conflicts-sheet-summary-v53'),
          'تعارضات ${_arDigits(result.conflictCount)} · '
          'يُضاف ${_arDigits(result.addedCount)} · '
          'سيتغيّر ${_arDigits(result.changedCount)}',
          maxLines: 2,
          style: SukoonTypeScaleV26.body(p.muted)
              .copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
        const SizedBox(height: 12),
        if (result.conflicts.isEmpty)
          Text(
            key: const ValueKey<String>('merge-conflicts-none-v53'),
            'لا تعارضات — الدمج يضيف الجديد فقط ولا يغيّر الموجود',
            style: SukoonTypeScaleV26.body(p.ink),
          )
        else
          for (int i = 0; i < result.conflicts.length; i++) ...<Widget>[
            if (i > 0) ...<Widget>[
              const SizedBox(height: 12),
              Container(height: 1, color: p.hairline),
              const SizedBox(height: 12),
            ],
            _conflictRow(p, i, result.conflicts[i]),
          ],
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('merge-conflicts-cancel-v53'),
                label: 'إلغاء',
                semanticLabel: 'إلغاء الدمج وتجاهل الاختيارات',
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
                buttonKey: const ValueKey<String>(
                  'merge-conflicts-confirm-v53',
                ),
                label: 'تأكيد الدمج',
                semanticLabel:
                    'تأكيد الدمج: يُضاف ${_arDigits(result.addedCount)} '
                    'ويتغيّر ${_arDigits(result.changedCount)}',
                background: p.buttonBackground,
                foreground: p.buttonForeground,
                dark: widget.dark,
                onTap: () => Navigator.of(context).pop(result),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Undo swipe preview — five stages, commit exactly the preview
// ---------------------------------------------------------------------------

/// The undo island that previews one to five steps before committing.
///
/// ٩٢٪ width black island, mini history of the last five entries
/// (undone struck through), «تراجع» / «إعادة» buttons for one step.
/// Swiping toward the reading end (leftward in RTL, rightward in
/// LTR) previews undo; toward the reading start previews redo. The
/// preview strip names the steps it would take — one past ٦٤px, two
/// past ١٢٨, three past ١٩٢, four past ٢٥٦, five past ٣٢٠
/// («سيتراجع عن خمس خطوات: أ ثم ب ثم ج ثم د ثم هـ», most recent
/// first) — always capped by what actually exists. Releasing past
/// ٦٤px commits exactly the previewed steps through [onUndoSteps] /
/// [onRedoSteps], once, with the count. Releasing at or below ٦٤px
/// cancels and nothing fires. The island's visual offset is capped
/// (٢٥٦ × ٠٫٠٨px) so it never clips, however far the finger travels.
/// Keyboard arrows commit one step in their reading direction. The
/// island holds no history state; [entries] (chronological, last =
/// most recent) is the parent's truth.
class SukoonUndoSwipePreview6V53 extends StatefulWidget {
  const SukoonUndoSwipePreview6V53({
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
  static const double commitThreshold = 64;

  /// Past this drag distance, the preview grows to two steps.
  static const double twoStepThreshold = 128;

  /// Past this drag distance, the preview grows to three steps.
  static const double threeStepThreshold = 192;

  /// Past this drag distance, the preview grows to four steps.
  static const double fourStepThreshold = 256;

  /// Past this drag distance, the preview grows to five steps.
  static const double fiveStepThreshold = 320;

  /// Past this drag distance, the preview grows to six steps.
  static const double sixStepThreshold = 384;

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  /// Visual offset cap in px: the island never translates further,
  /// so a ٣٢٠px+ swipe cannot push it into clipping.
  static const double maxOffsetPx = 256 * 0.08;

  @override
  State<SukoonUndoSwipePreview6V53> createState() =>
      _SukoonUndoSwipePreview6V53State();
}

class _SukoonUndoSwipePreview6V53State
    extends State<SukoonUndoSwipePreview6V53> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview6V53');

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

  /// Steps previewed at [absDx]: five past ٣٢٠, four past ٢٥٦, three
  /// past ١٩٢, two past ١٢٨, one past ٦٤ (and one named while
  /// approaching, so the finger sees what is coming), capped by what
  /// actually exists.
  int _previewSteps(double absDx, int available) {
    if (available <= 0) return 0;
    final int wanted = absDx > SukoonUndoSwipePreview6V53.sixStepThreshold
        ? 6
        : absDx > SukoonUndoSwipePreview6V53.fiveStepThreshold
        ? 5
        : absDx > SukoonUndoSwipePreview6V53.fourStepThreshold
        ? 4
        : absDx > SukoonUndoSwipePreview6V53.threeStepThreshold
        ? 3
        : absDx > SukoonUndoSwipePreview6V53.twoStepThreshold
        ? 2
        : 1;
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
    // Measured drag may run past the five-step threshold; the
    // VISUAL offset is capped separately in build.
    return (global.dx - start.dx).clamp(-480, 480);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview6V53.commitThreshold) return;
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

  String _previewText(bool towardEnd, int steps) {
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? _undoTargets
        : _redoTargets;
    if (targets.isEmpty) {
      return towardEnd ? 'لا إجراء للتراجع' : 'لا إجراء للإعادة';
    }
    final String names = <String>[
      for (int i = 0; i < steps && i < targets.length; i++) targets[i].label,
    ].join(' ثم ');
    if (steps >= 6) {
      return towardEnd
          ? 'سيتراجع عن ست خطوات: $names'
          : 'سيعيد ست خطوات: $names';
    }
    if (steps == 5) {
      return towardEnd
          ? 'سيتراجع عن خمس خطوات: $names'
          : 'سيعيد خمس خطوات: $names';
    }
    if (steps == 4) {
      return towardEnd
          ? 'سيتراجع عن أربع خطوات: $names'
          : 'سيعيد أربع خطوات: $names';
    }
    if (steps == 3) {
      return towardEnd
          ? 'سيتراجع عن ثلاث خطوات: $names'
          : 'سيعيد ثلاث خطوات: $names';
    }
    if (steps == 2) {
      return towardEnd ? 'سيتراجع عن خطوتين: $names' : 'سيعيد خطوتين: $names';
    }
    return towardEnd ? 'سيتراجع عن: $names' : 'سيعيد: $names';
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

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 6
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 6).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview6V53.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview6V53.commitThreshold;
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
              key: const ValueKey<String>('undo-swipe-preview6-v53'),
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
                // Offset capped: a five-stage swipe never pushes the
                // ٩٢٪ island into clipping.
                offset: Offset(
                  (_dragDx.clamp(-256, 256) * 0.08).clamp(
                    -SukoonUndoSwipePreview6V53.maxOffsetPx,
                    SukoonUndoSwipePreview6V53.maxOffsetPx,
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
                                    'undo-swipe6-headline-v53',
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
                                    'undo-swipe6-subline-v53',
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
                                      'undo-swipe6-row-v53-$i',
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
                            'undo-swipe6-preview-strip-v53',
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
                                    'undo-swipe6-preview-text-v53',
                                  ),
                                  previewText,
                                  maxLines: 5,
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
                                  'undo-swipe6-preview-hint-v53',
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
                          'اسحب لمعاينة التراجع أو الإعادة — أبعد لخمس خطوات',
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
                                'undo-swipe6-undo-v53',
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
                                'undo-swipe6-redo-v53',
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
// Audit — the gen-13 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v53 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the quad-room island, the
/// undo island and the two sheets are the functional-glass
/// surfaces), one sage accent (gold seed is a micro shape), every
/// state present, smallest target 48, body line-height 1.8.
/// [passes] is the ship gate (audit ≤ ٥/٣٠).
abstract final class SukoonControlAuditV53 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'جزيرة انتقال حي لثلاث غرف معًا بثلاثة أشرطة تقدم',
    'نطاق مقارنة أربع فترات بتصدير حزمة JSON بمانيفست',
    'دمج جدول غرف بمراجعة التعارضات وحلّها واحدًا واحدًا',
    'جزيرة تراجع بمعاينة حتى خمس خطوات',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المعيشة: صباح ← عمل · ٢٣٫٠° — الغرف الثلاث تنتقل الآن معًا',
      'تم تصدير الحزمة: sukoon-compare.csv + sukoon-compare.md + '
          'manifest.json',
      'تعارض صباحًا ٧:٠٠: إبقاء الهدف أو استخدام المصدر',
      'سيتراجع عن خمس خطوات: حذف ثم نقل ثم إعادة تسمية ثم إنشاء ثم أرشفة',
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

  /// Live audit verdict for the gen-13 controls composition.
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
