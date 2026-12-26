// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v60 — controls, generation twenty-one.
///
/// Each editor grows one dimension again: the live scene island now
/// carries ELEVEN rooms in a ٦+٥ two-row grid
/// ([sukoonElevenRoomTransitionV60] / [sukoonElevenRoomSummaryV60]
/// compute every room's progress / current temperature /
/// in-transition state at one minute; each cell is a ≥٤٨px tap
/// target with abbreviated name, temperature, percent and its own
/// sage progress bar, and tapping a cell names that room IN FULL
/// in the island's selected line); the four-period range compare
/// exports a self-describing TEN-file BUNDLE — Arabic
/// `README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`,
/// `CODE_OF_CONDUCT.md`, `SUPPORT.md` and now an Arabic
/// `GOVERNANCE.md` (who decides what, the roles — bundle owner,
/// reviewer, contributor, user — how a decision is proposed,
/// reviewed, approved and recorded, and the honest note that the
/// FNV-1a fingerprint is an integrity tag, not a signature), plus
/// `data.csv`, `report.md` and `manifest.json` whose FNV-1a
/// fingerprints cover GOVERNANCE.md too
/// ([sukoonCompareBundleGovernanceV60], deterministic: no
/// timestamp, no randomness; [sukoonVerifyBundleManifestV60]
/// catches a tampered or missing GOVERNANCE.md exactly like any
/// other file) through one host-adapter callback, the library
/// itself writing no files; the room schedule merge LEARNS PER
/// (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET)
/// ([SukoonMergeLearnerV60] /
/// [sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeTimeV60]:
/// separate confidence and history for each (room, slot = label +
/// minute, weekday, season, weather, time bucket — dawn / morning
/// / noon / afternoon / evening / night, see
/// [SukoonTimeBucketV60] and [sukoonTimeBucketForMinuteV60])
/// sextuple, fully isolated — no fallback across time bucket,
/// weather, season, day, slot or room — a learned preference at
/// ≥٦٠٠‰ confidence in that same sextuple decides with a written
/// Arabic reason naming all six, manual choices always win,
/// cancelling teaches nothing, otherwise the announced auto rules
/// decide) with a choice sheet before anything is applied; and
/// the undo island previews one to THIRTEEN stages on compact
/// ٣٠px thresholds with a counter chip that is ALWAYS visible
/// («٠/١٣» … «١٣/١٣»), thirteen mini stage seed-dots filled to
/// the previewed depth, and itself NAMES the current stage
/// («٣/١٣ · حذف» — the deepest previewed stage inside the
/// counter), committing exactly the previewed count, redo the
/// reverse swipe, RTL/LTR and keyboard honoured, the visual
/// offset clamped so the island never clips.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV60] re-verifies the
/// composition through `SukoonSlopAudit.check` (gate: ≤ ٥/٣٠).
library;

import 'dart:convert' show JsonEncoder, jsonDecode;
import 'dart:math' as math;

import '../../bottom_sheet.dart' show showModalBottomSheet;
import '../../selectable_text.dart' show SelectableText;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v28/sukoon_legacy_subscreens_v28.dart';
import '../v49/sukoon_controls_v49.dart';
import '../v56/sukoon_controls_v56.dart';

/// Version stamp for v60 controls (generation twenty-one).
const String sukoonControlsV60Version = '60.0.0';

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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV60');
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

/// A titled, scrollable, selectable document preview inside a sheet
/// (README / CHANGELOG / CONTRIBUTING / SECURITY / CODE_OF_CONDUCT /
/// SUPPORT / GOVERNANCE / manifest).
Widget _docPreview(
  SukoonV28Palette p, {
  required String title,
  required Key previewKey,
  required String content,
  double maxHeight = 120,
}) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: SukoonTypeScaleV26.body(p.ink)
            .copyWith(fontWeight: FontWeight.w700, height: 1.5),
      ),
      const SizedBox(height: 6),
      Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: Color.lerp(p.accent, p.surface, 0.9)!,
          borderRadius: _petal(14),
          border: Border.all(color: p.hairline),
        ),
        child: SingleChildScrollView(
          child: SelectableText(
            content,
            key: previewKey,
            style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.8),
          ),
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// 1. Eleven-room live scene island — eleven rooms, balanced 6 + 5
// ---------------------------------------------------------------------------

/// Balanced row sizes for the eleven-room island grid: eleven
/// rooms are exactly ٦ + ٥ (never ٦ + ٤ or a ragged last row),
/// fewer rooms split over two balanced rows (١٠ → ٦+٥، ٩ → ٥+٤،
/// ٧ → ٤+٣), six or fewer sit in one row, more than eleven spread
/// over balanced rows of at most six (١٢ → ٦+٦، ١٧ → ٦+٦+٥).
/// Pure.
List<int> sukoonElevenRoomRowSizesV60(int roomCount) {
  if (roomCount <= 0) return const <int>[];
  if (roomCount <= 6) return <int>[roomCount];
  if (roomCount <= 11) {
    final int first = (roomCount + 1) ~/ 2;
    return <int>[first, roomCount - first];
  }
  final int rowCount = (roomCount + 5) ~/ 6;
  final int base = roomCount ~/ rowCount;
  final int extra = roomCount % rowCount;
  return <int>[
    for (int row = 0; row < rowCount; row++) base + (row < extra ? 1 : 0),
  ];
}

/// All rooms' live transition state at one minute, from
/// [sukoonElevenRoomTransitionV60] — normally eleven rooms laid out
/// ٦ + ٥, but the computation is honest for any count. Room and
/// per-room state types are the v56 ones
/// ([SukoonRoomSceneV56] / [SukoonRoomTransitionStateV56]).
class SukoonElevenRoomTransitionV60 {
  const SukoonElevenRoomTransitionV60({
    required this.states,
    required this.nowMinute,
  });

  /// Per-room state, in input order.
  final List<SukoonRoomTransitionStateV56> states;

  /// The minute of day the state was computed at (wrapped ٠–١٤٣٩).
  final int nowMinute;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV56> get roomStates => states;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV56> get transitions => states;

  /// Alias of [states].
  List<SukoonRoomTransitionStateV56> get perRoom => states;

  /// Balanced row sizes for the island grid (١١ → [٦، ٥]).
  List<int> get rowSizes => sukoonElevenRoomRowSizesV60(states.length);

  /// The states grouped into island rows (eleven rooms: two rows
  /// of six and five, in input order).
  List<List<SukoonRoomTransitionStateV56>> get rows {
    final List<List<SukoonRoomTransitionStateV56>> out =
        <List<SukoonRoomTransitionStateV56>>[];
    int start = 0;
    for (final int size in rowSizes) {
      out.add(
        List<SukoonRoomTransitionStateV56>.unmodifiable(
          states.sublist(start, start + size),
        ),
      );
      start += size;
    }
    return List<List<SukoonRoomTransitionStateV56>>.unmodifiable(out);
  }

  /// How many rooms are inside their ramp right now.
  int get transitioningCount =>
      states.where((SukoonRoomTransitionStateV56 s) => s.inTransition).length;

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
              (double a, SukoonRoomTransitionStateV56 e) => a + e.progress,
            ) /
            states.length;

  /// Room finishing soonest among those transitioning, else null.
  SukoonRoomTransitionStateV56? get finishingSoonest {
    SukoonRoomTransitionStateV56? best;
    for (final SukoonRoomTransitionStateV56 e in states) {
      if (!e.inTransition) continue;
      if (best == null || e.remainingMinutes < best.remainingMinutes) best = e;
    }
    return best;
  }

  /// Arabic summary: all together / some / none (pending or done).
  String get summary {
    if (states.isEmpty) return 'لا غرف بعد';
    if (allTogether) {
      return states.length == 11
          ? 'الغرف الإحدى عشرة تنتقل الآن معًا'
          : 'كل الغرف تنتقل الآن معًا';
    }
    if (anyTransitioning) {
      final String names = <String>[
        for (final SukoonRoomTransitionStateV56 s in states)
          if (s.inTransition) s.room.name,
      ].join(' و');
      return 'تنتقل ${_arDigits(transitioningCount)} من '
          '${_arDigits(states.length)} غرف الآن — $names';
    }
    final List<SukoonRoomTransitionStateV56> pending =
        <SukoonRoomTransitionStateV56>[
          for (final SukoonRoomTransitionStateV56 s in states)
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
      other is SukoonElevenRoomTransitionV60 &&
      other.nowMinute == nowMinute &&
      _listEq(other.states, states);

  @override
  int get hashCode => Object.hash(nowMinute, Object.hashAll(states));

  @override
  String toString() =>
      'SukoonElevenRoomTransitionV60(now: $nowMinute, '
      'transitioning: $transitioningCount/${states.length}, '
      'rows: $rowSizes, allTogether: $allTogether)';
}

/// The simultaneous live state of [rooms] at [nowMinute] (minute of
/// day, wrapped into ٠–١٤٣٩) — the v56 ramp math, eleven-room
/// framing: each room ramps linearly from `fromTemp` to `toTemp`
/// over `[startMinute, startMinute + durationMinutes)`, midnight
/// wrap honoured, duration ≤ ٠ an instant switch. Pure: same
/// input, same result.
SukoonElevenRoomTransitionV60 sukoonElevenRoomTransitionV60({
  required List<SukoonRoomSceneV56> rooms,
  required int nowMinute,
}) {
  final SukoonSevenRoomTransitionV56 base = sukoonSevenRoomTransitionV56(
    rooms: rooms,
    nowMinute: nowMinute,
  );
  return SukoonElevenRoomTransitionV60(
    states: base.states,
    nowMinute: base.nowMinute,
  );
}

/// Arabic one-line summary of the eleven rooms at [nowMinute]:
/// «الغرف الإحدى عشرة تنتقل الآن معًا» / some named / none pending or
/// done. Pure helper over [sukoonElevenRoomTransitionV60].
String sukoonElevenRoomSummaryV60({
  required List<SukoonRoomSceneV56> rooms,
  required int nowMinute,
}) => sukoonElevenRoomTransitionV60(rooms: rooms, nowMinute: nowMinute).summary;

/// Eleven rooms' live transitions inside ONE black island, laid
/// out in a BALANCED ٦ + ٥ two-row grid.
///
/// The island (٩٢٪ width, centred, never clipped) puts the compact
/// room cells in two balanced rows of six and five under the
/// [SukoonElevenRoomTransitionV60.summary] header: abbreviated
/// name, «٢٣٫٠° ٧٥٪» and its own sage progress bar per cell, so
/// eleven rooms stay compact with no clipping. Each cell is a
/// ≥٤٨px tap target in both dimensions at phone widths (tap,
/// Enter/Space; semantics button + selected, full «صباح ← عمل»
/// line in semantics) firing [onRoomTap] with the room index; the
/// tapped cell stays selected and the island names that room IN
/// FULL in its selected line, with scene, temperature, percent
/// and state. Honest for fewer/more than eleven rooms — rows stay
/// balanced ([sukoonElevenRoomRowSizesV60]), so eleven is exactly
/// ٦ + ٥.
class SukoonElevenRoomLiveIslandV60 extends StatefulWidget {
  const SukoonElevenRoomLiveIslandV60({
    super.key,
    required this.rooms,
    required this.nowMinute,
    this.onRoomTap,
    this.dark = false,
  });

  /// The rooms transitioning (normally eleven, shown ٦ + ٥).
  final List<SukoonRoomSceneV56> rooms;

  /// Minute of day carrying the live island.
  final int nowMinute;

  /// Fires with the tapped room's index in [rooms].
  final ValueChanged<int>? onRoomTap;
  final bool dark;

  @override
  State<SukoonElevenRoomLiveIslandV60> createState() =>
      _SukoonElevenRoomLiveIslandV60State();
}

class _SukoonElevenRoomLiveIslandV60State
    extends State<SukoonElevenRoomLiveIslandV60> {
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
    () => FocusNode(debugLabel: 'SukoonElevenRoomLiveIslandV60-$index'),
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

  String _stateText(SukoonRoomTransitionStateV56 s) {
    if (s.inTransition) {
      return '${_minutesText(s.remainingMinutes)} حتى ${s.room.toScene}';
    }
    if (s.isPending) return 'يبدأ بعد ${_minutesText(s.minutesToStart)}';
    return 'اكتمل — ${s.room.toScene}';
  }

  /// One compact room cell in the balanced ٦ + ٥ island grid:
  /// abbreviated name, temperature + percent, sage progress bar.
  /// Full name/scene/state stay in semantics and the selected line.
  Widget _roomCell(
    SukoonV28Palette p,
    int index,
    SukoonRoomTransitionStateV56 s, {
    int rowSize = 6,
  }) {
    final bool selected = index == _selected;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.28)!;
    final String state = _stateText(s);
    final String percent = '${_arDigits((s.progress * 100).round())}٪';
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '${s.line}، اكتمل $percent، $state${selected ? '، محددة' : ''}',
      onTap: () => _tap(index),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(index),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(index, node, event),
          child: GestureDetector(
            key: ValueKey<String>('eleven-room-cell-v60-$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _tap(index),
            child: Container(
              constraints: const BoxConstraints(minHeight: 82, minWidth: 48),
              padding: const EdgeInsetsDirectional.fromSTEB(3, 6, 3, 6),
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
                        size: 6,
                        color: s.inTransition ? p.seed : mutedOnIsland,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          key: ValueKey<String>('eleven-room-line-v60-$index'),
                          sukoonAbbreviateRoomLabelV56(
                            s.room.name,
                            maxRunes: rowSize >= 6 ? 5 : (rowSize >= 5 ? 7 : 8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(p.onIsland)
                              .copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                height: 1.5,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    key: ValueKey<String>('eleven-room-state-v60-$index'),
                    '${_fmtTemp(s.currentTemp)}°',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.caption(p.accent).copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      height: 1.4,
                    ),
                  ),
                  Text(
                    percent,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.caption(mutedOnIsland).copyWith(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    key: ValueKey<String>('eleven-room-progress-v60-$index'),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// One balanced row of room cells (eleven rooms = ٦, then ٥).
  Widget _cellsRow(
    SukoonV28Palette p,
    List<SukoonRoomTransitionStateV56> states,
    int rowIndex,
    int start,
    int size,
  ) {
    return Row(
      key: ValueKey<String>('eleven-room-cells-row-v60-$rowIndex'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = start; i < start + size; i++) ...<Widget>[
          if (i > start) const SizedBox(width: 2),
          Expanded(child: _roomCell(p, i, states[i], rowSize: size)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonElevenRoomTransitionV60 result = sukoonElevenRoomTransitionV60(
      rooms: widget.rooms,
      nowMinute: widget.nowMinute,
    );
    if (_selected >= result.states.length && result.states.isNotEmpty) {
      _selected = result.states.length - 1;
    }
    final String islandLabel = <String>[
      result.summary,
      for (final SukoonRoomTransitionStateV56 s in result.states)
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
            key: const ValueKey<String>('eleven-room-island-v60'),
            padding: const EdgeInsetsDirectional.fromSTEB(6, 12, 6, 12),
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
                        key: const ValueKey<String>('eleven-room-summary-v60'),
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
                      key: const ValueKey<String>('eleven-room-clock-v60'),
                      'الآن ${_fmtMinute(widget.nowMinute)}',
                      maxLines: 1,
                      style: SukoonTypeScaleV26.caption(p.accent)
                          .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                    ),
                  ],
                ),
                if (result.states.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 6),
                  Semantics(
                    liveRegion: true,
                    label:
                        'الغرفة المحددة: '
                        '${result.states[_selected].line}، اكتمل '
                        '${_arDigits((result.states[_selected].progress * 100).round())}٪، '
                        '${_stateText(result.states[_selected])}',
                    child: ExcludeSemantics(
                      child: Text(
                        key: const ValueKey<String>('eleven-room-selected-v60'),
                        'المحددة: ${result.states[_selected].line} · '
                        '${_arDigits((result.states[_selected].progress * 100).round())}٪ — '
                        '${_stateText(result.states[_selected])}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SukoonTypeScaleV26.caption(p.accent)
                            .copyWith(fontWeight: FontWeight.w800, height: 1.5),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (result.states.isEmpty)
                  Text(
                    'لا غرف بعد — أضف غرفة لترى انتقالها هنا',
                    style: SukoonTypeScaleV26.body(p.onIsland),
                  )
                else
                  // Balanced rows: eleven rooms are exactly ٦ + ٥.
                  for (
                    int row = 0, start = 0;
                    row < result.rowSizes.length;
                    start += result.rowSizes[row], row++
                  ) ...<Widget>[
                    if (row > 0) const SizedBox(height: 6),
                    _cellsRow(
                      p,
                      result.states,
                      row,
                      start,
                      result.rowSizes[row],
                    ),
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
// 2. Range compare export bundle + README/CHANGELOG/CONTRIBUTING/SECURITY/
//    CODE_OF_CONDUCT/SUPPORT/GOVERNANCE
// ---------------------------------------------------------------------------

/// FNV-1a 32-bit fingerprint of [content] as 8 hex digits.
/// Deterministic integrity tag for the manifest — NOT a
/// cryptographic signature; it catches accidental corruption or
/// casual tampering, and anyone can recompute it.
String sukoonBundleChecksumV60(String content) =>
    sukoonBundleChecksumV56(content);

/// UTF-8 byte length of [content] (what a host file will weigh).
int sukoonBundleBytesV60(String content) => sukoonBundleBytesV56(content);

/// A self-describing export bundle of exactly TEN files:
/// Arabic `README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`,
/// `SECURITY.md`, then `data.csv`, `report.md` and
/// `manifest.json` — handed to the host adapter in ONE callback.
/// [manifestJson] is exactly the manifest file's content, kept
/// beside [files] so hosts can read it without searching.
class SukoonExportBundleGovernanceV60 {
  const SukoonExportBundleGovernanceV60({
    required this.files,
    required this.manifestJson,
  });

  /// Exactly ten files from [sukoonCompareBundleGovernanceV60], in
  /// the order README, CHANGELOG, CONTRIBUTING, SECURITY,
  /// CODE_OF_CONDUCT, SUPPORT, GOVERNANCE, `data.csv`,
  /// `report.md`, `manifest.json`.
  final List<SukoonBundleFileV56> files;

  /// The manifest document, identical to the manifest file's content.
  final String manifestJson;

  SukoonBundleFileV56 _byName(String name) =>
      files.firstWhere((SukoonBundleFileV56 f) => f.name == name);

  /// The Arabic `README.md` explaining the bundle.
  SukoonBundleFileV56 get readme => _byName('README.md');

  /// The Arabic `CHANGELOG.md` recording this bundle.
  SukoonBundleFileV56 get changelog => _byName('CHANGELOG.md');

  /// The Arabic `CONTRIBUTING.md`: how to contribute / verify.
  SukoonBundleFileV56 get contributing => _byName('CONTRIBUTING.md');

  /// The Arabic `SECURITY.md`: integrity-not-signature + reporting.
  SukoonBundleFileV56 get security => _byName('SECURITY.md');

  /// The Arabic `CODE_OF_CONDUCT.md`: respectful participation.
  SukoonBundleFileV56 get codeOfConduct => _byName('CODE_OF_CONDUCT.md');

  /// The Arabic `SUPPORT.md`: how to get help / report an issue.
  SukoonBundleFileV56 get support => _byName('SUPPORT.md');

  /// The Arabic `GOVERNANCE.md`: who decides what, and the roles.
  SukoonBundleFileV56 get governance => _byName('GOVERNANCE.md');

  /// The `data.csv` file (`text/csv`).
  SukoonBundleFileV56 get csv => _byName('data.csv');

  /// The `report.md` comparison file (`text/markdown`).
  SukoonBundleFileV56 get report => _byName('report.md');

  /// Alias of [report].
  SukoonBundleFileV56 get markdown => report;

  /// Alias of [report].
  SukoonBundleFileV56 get comparisonMarkdown => report;

  /// The `manifest.json` file (`application/json`).
  SukoonBundleFileV56 get manifest => _byName('manifest.json');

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
    for (final SukoonBundleFileV56 file in files) file.name,
  ];

  /// «README.md + CHANGELOG.md + CONTRIBUTING.md + SECURITY.md +
  /// data.csv + report.md + manifest.json».
  String get joinedNames => filenames.join(' + ');

  /// Total content length across all files, in characters.
  int get totalChars =>
      files.fold(0, (int sum, SukoonBundleFileV56 f) => sum + f.content.length);

  @override
  bool operator ==(Object other) =>
      other is SukoonExportBundleGovernanceV60 &&
      other.manifestJson == manifestJson &&
      _listEq(other.files, files);

  @override
  int get hashCode => Object.hash(manifestJson, Object.hashAll(files));

  @override
  String toString() =>
      'SukoonExportBundleGovernanceV60($joinedNames, $totalChars chars)';
}

/// Verify a bundle against its own manifest: all ten files are
/// present and listed, every listed file exists with matching
/// byte size and FNV-1a fingerprint (a tampered or missing
/// GOVERNANCE.md is caught exactly like a tampered CSV — the
/// manifest fingerprints cover GOVERNANCE too), shares sum to
/// ١٠٠٠٠ when anything is in range. The FNV-1a fingerprint is an
/// integrity tag, NOT a cryptographic signature: it proves the
/// files match this manifest, never who produced them. Pure:
/// reads the bundle only, writes nothing. Returns Arabic issue
/// lines; empty means intact.
List<String> sukoonVerifyBundleManifestV60(
  SukoonExportBundleGovernanceV60 bundle,
) {
  final List<String> issues = <String>[];
  final Map<String, Object?> manifest = bundle.manifestMap;
  if (manifest.isEmpty) return <String>['البيان غير قابل للقراءة'];
  final Object? filesRaw = manifest['files'];
  if (filesRaw is! List) return <String>['البيان بلا قائمة ملفات'];
  for (final String doc in const <String>[
    'README.md',
    'CHANGELOG.md',
    'CONTRIBUTING.md',
    'SECURITY.md',
    'CODE_OF_CONDUCT.md',
    'SUPPORT.md',
    'GOVERNANCE.md',
    'data.csv',
    'report.md',
    'manifest.json',
  ]) {
    final bool inFiles = bundle.files.any(
      (SukoonBundleFileV56 f) => f.name == doc,
    );
    final bool inManifest = filesRaw.any(
      (Object? e) => e is Map && e['name'] == doc,
    );
    if (!inFiles) issues.add('ملف مفقود: $doc');
    if (!inManifest) issues.add('البيان لا يذكر $doc');
  }
  final Set<String> seen = <String>{};
  for (final Object? entry in filesRaw) {
    if (entry is! Map) continue;
    final String name = '${entry['name']}';
    if (!seen.add(name)) issues.add('البيان يكرر $name');
    final SukoonBundleFileV56? file = bundle.files
        .where((SukoonBundleFileV56 f) => f.name == name)
        .firstOrNull;
    if (file == null) {
      if (!issues.contains('ملف مفقود: $name')) {
        issues.add('ملف مفقود: $name');
      }
      continue;
    }
    if (entry['self'] == true) continue;
    if (entry['bytes'] != sukoonBundleBytesV60(file.content)) {
      issues.add('حجم مختلف: $name');
    }
    if (entry['checksum'] != sukoonBundleChecksumV60(file.content)) {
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
/// ten-file, self-describing bundle.
///
/// Files, in order: `README.md` (Arabic: what each file is, the
/// range, the periods, the honest limits of the FNV fingerprint,
/// plus the anti-slop skill path `skills/design-director-pro/`),
/// `CHANGELOG.md` (Arabic: the [version] entry recording this
/// bundle, plus host [changelogEntries]), `CONTRIBUTING.md`
/// (Arabic: how to contribute / verify, plus host
/// [contributingEntries]), `SECURITY.md` (Arabic: the FNV-1a
/// fingerprint is an integrity tag, NOT a cryptographic
/// signature — what it catches, what it cannot prove, and how
/// to report a security problem, to [securityContact] when the
/// host supplies one, plus host [securityEntries]),
/// `CODE_OF_CONDUCT.md` (Arabic: respectful participation),
/// `SUPPORT.md` (Arabic: how to get help / report an issue),
/// `GOVERNANCE.md` (Arabic: who decides what, the roles —
/// bundle owner, reviewer, contributor, user — how a decision
/// is proposed, reviewed, approved and recorded, to
/// [governanceContact] when the host supplies one, plus host
/// [governanceEntries]), `data.csv`
/// (machine headers, Latin digits), `report.md` (Arabic table)
/// and `manifest.json` — all agreeing on the per-period counts
/// inside the range and their basis-point shares (summing to
/// exactly ١٠٠٠٠ whenever anything is in range). The manifest
/// fingerprints the first nine files, GOVERNANCE.md included, so
/// [sukoonVerifyBundleManifestV60] catches a tampered or missing
/// GOVERNANCE.md. Deterministic: no timestamp, no randomness —
/// same input, same bundle, byte for byte. The library writes no
/// files; the host adapter callback receives the bundle and
/// saves it.
///
/// Throws [ArgumentError] when [rangeEnd] < [rangeStart] or when
/// [title] is blank.
SukoonExportBundleGovernanceV60 sukoonCompareBundleGovernanceV60({
  required String title,
  required List<SukoonPeriodDataV49> periods,
  required double rangeStart,
  required double rangeEnd,
  required String unit,
  String version = '60.0.0',
  List<String> changelogEntries = const <String>[],
  List<String> contributingEntries = const <String>[],
  List<String> securityEntries = const <String>[],
  String? securityContact,
  List<String> codeOfConductEntries = const <String>[],
  String? codeOfConductContact,
  List<String> supportEntries = const <String>[],
  String? supportContact,
  List<String> governanceEntries = const <String>[],
  String? governanceContact,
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
  final String cleanTitle = title.trim();
  final String cleanVersion = version.trim();
  final String periodNames = periods
      .map((SukoonPeriodDataV49 e) => e.label)
      .join('، ');

  const String csvName = 'data.csv';
  const String mdName = 'report.md';
  const String manifestName = 'manifest.json';
  const String readmeName = 'README.md';
  const String changelogName = 'CHANGELOG.md';
  const String contributingName = 'CONTRIBUTING.md';
  const String securityName = 'SECURITY.md';
  const String codeOfConductName = 'CODE_OF_CONDUCT.md';
  const String supportName = 'SUPPORT.md';
  const String governanceName = 'GOVERNANCE.md';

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
    ..writeln('# $cleanTitle')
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
  final StringBuffer readme = StringBuffer()
    ..writeln('# حزمة مقارنة الفترات — $cleanTitle')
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
      '- `CHANGELOG.md` — سجل تغييرات عربي: ما تحتويه هذه الحزمة '
      'في هذا الإصدار، وبنود إضافية من التطبيق المضيف إن وُجدت.',
    )
    ..writeln(
      '- `CONTRIBUTING.md` — دليل مساهمة عربي: كيف تساهم في هذه '
      'الحزمة أو تصحّحها، وكيف تتحقق منها ببيانها قبل الاعتماد '
      'عليها.',
    )
    ..writeln(
      '- `SECURITY.md` — سياسة أمان عربية: بصمة FNV-1a وسم سلامة '
      'لا توقيع رقمي، وما تكشفه وما لا تثبته، وكيف تُبلّغ عن '
      'مشكلة أمان.',
    )
    ..writeln(
      '- `CODE_OF_CONDUCT.md` — مدونة سلوك عربية: مشاركة محترمة '
      'وإبلاغ وإنفاذ.',
    )
    ..writeln(
      '- `SUPPORT.md` — دعم عربي: كيف تحصل على مساعدة، وكيف '
      'تُبلّغ عن مشكلة، ولماذا بصمة FNV-1a وسم سلامة لا توقيع.',
    )
    ..writeln(
      '- `GOVERNANCE.md` — حوكمة عربية: من يقرّر ماذا، والأدوار '
      '(مسؤول الحزمة والمراجع والمساهم والمستخدم)، وكيف يُقترح '
      'القرار ويُراجع ويُعتمد ويُوثَّق.',
    )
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
      'البيان لا يبصم نفسه، لكنه يبصم هذا الـREADME وسجل '
      'التغييرات ودليل المساهمة وسياسة الأمان ومدونة السلوك '
      'وملف الدعم وملف الحوكمة وملفي البيانات، '
      'فأي عبث بأيٍّ منها يظهر عند التحقق. التفاصيل وطريقة '
      'الإبلاغ في `SECURITY.md`، وخطوات التحقق والمساهمة في '
      '`CONTRIBUTING.md`.',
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

  final StringBuffer changelog = StringBuffer()
    ..writeln('# سجل التغييرات — $cleanTitle')
    ..writeln()
    ..writeln(
      'كل ما تغيّر في حزم المقارنة المُصدَّرة من مكتبة Sukoon UI، '
      'الأحدث أولًا. بلا طابع زمني: الإصدار هو المرجع.',
    )
    ..writeln()
    ..writeln('## الإصدار ${_arDigits(cleanVersion)}')
    ..writeln()
    ..writeln('- حزمة مقارنة فترات: النطاق $rangeText.')
    ..writeln('- الفترات: $periodNames (${_arDigits(periods.length)} فترات).')
    ..writeln(
      '- داخل النطاق: ${_arDigits(totalInRange)} من '
      '${_arDigits(totalValues)} قيمة، والحصص بنقاط الأساس '
      'مجموعها ${_arDigits(shareTotal)}.',
    )
    ..writeln(
      '- الملفات العشرة: `README.md` و`CHANGELOG.md` و'
      '`CONTRIBUTING.md` و`SECURITY.md` و`CODE_OF_CONDUCT.md` و'
      '`SUPPORT.md` و`GOVERNANCE.md` و`$csvName` و`$mdName` و'
      '`$manifestName` — '
      'البيان يبصم التسعة الأولى ببصمة FNV-1a (وسم سلامة، '
      'ليست توقيعًا رقميًا)، ومنها ملفا الدعم والحوكمة.',
    );
  for (final String entry in changelogEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) changelog.writeln('- $clean');
  }
  final String changelogContent = changelog.toString();

  final StringBuffer contributing = StringBuffer()
    ..writeln('# المساهمة في حزمة المقارنة — $cleanTitle')
    ..writeln()
    ..writeln(
      'شكرًا لاهتمامك. هذه الحزمة مولّدة حتميًا من مكتبة Sukoon UI '
      '(الإصدار ${_arDigits(cleanVersion)}): النطاق $rangeText، '
      'والفترات $periodNames. اقرأ `README.md` أولًا، ثم اتبع '
      'هذا الدليل للمساهمة أو التحقق، واقرأ `SECURITY.md` قبل '
      'أي إبلاغ أمني.',
    )
    ..writeln()
    ..writeln('## كيف تساهم')
    ..writeln()
    ..writeln(
      '١. صحّح المصدر لا الحزمة: أسماء الفترات والقيم والنطاق '
      'تُصحَّح في التطبيق المضيف ثم تُعاد توليد الحزمة، فتتفق '
      'الملفات العشرة من جديد. لا تعدّل `$csvName` أو `$mdName` '
      'يدويًا وتترك البيان قديمًا.',
    )
    ..writeln(
      '٢. اقترح بنودًا جديدة عبر التطبيق المضيف: بنود سجل '
      'التغييرات وبنود المساهمة والأمان الإضافية تمرّ كمدخلات '
      'عند التوليد، فتظهر في ملفاتها وتبقى مبصومة.',
    )
    ..writeln(
      '٣. أبلغ عن أي اختلاف تجده بين الملفات (عدد لا يطابق '
      'البيان، حصة لا تجمع ١٠٠٠٠، اسم فترة خاطئ) مع ذكر النطاق '
      'والإصدار أعلاه، فهما مرجع الحزمة بلا طابع زمني. أما '
      'المشكلات الأمنية فتُبلَّغ كما في `SECURITY.md` لا علنًا.',
    )
    ..writeln(
      '٤. أي واجهة تُبنى على هذه البيانات تتبع مهارة مكافحة '
      'السلوب المدمجة عند `skills/design-director-pro/` — ابدأ '
      'من `skills/design-director-pro/SKILL.md`: أسطح صلبة '
      'هادئة، زجاج وظيفي فقط، لون مميز واحد، بلا توهج ولا '
      'تدرّج ولا إيموجي كأيقونات، عربي RTL أولًا، وبوابة '
      'التدقيق ٥/٣٠ كحد أقصى.',
    )
    ..writeln()
    ..writeln('## كيف تتحقق من الحزمة')
    ..writeln()
    ..writeln(
      '١. تأكد أن الملفات العشرة موجودة: `README.md` و'
      '`CHANGELOG.md` و`CONTRIBUTING.md` و`SECURITY.md` و'
      '`CODE_OF_CONDUCT.md` و`SUPPORT.md` و`GOVERNANCE.md` و'
      '`$csvName` و`$mdName` و`$manifestName`.',
    )
    ..writeln(
      '٢. قارن كل ملف مذكور في `$manifestName` بحجمه وبصمته '
      'FNV-1a (٣٢ بت) المسجّلين فيه — البيان يبصم التسعة الأولى '
      'ومنها `SECURITY.md` و`GOVERNANCE.md` وهذا الدليل، ولا '
      'يبصم نفسه. أي '
      'اختلاف يعني تلفًا أو تعديلًا بعد التوليد: أعد التوليد '
      'من المصدر بدل إصلاح البصمة يدويًا.',
    )
    ..writeln(
      '٣. اجمع حصص الفترات بنقاط الأساس في البيان: مجموعها '
      '١٠٠٠٠ متى وُجدت قيم داخل النطاق (هنا '
      '${_arDigits(shareTotal)}، وداخل النطاق '
      '${_arDigits(totalInRange)} من ${_arDigits(totalValues)}).',
    )
    ..writeln(
      '٤. بصراحة: بصمة FNV-1a وسم سلامة يكشف التلف والتعديل '
      'العرضي، وهي ليست توقيعًا رقميًا ولا تثبت مصدر الملف '
      'ولا تمنع تعديلًا مقصودًا يعيد حسابها والبيان معًا. '
      'للتفاصيل وطريقة الإبلاغ اقرأ `SECURITY.md`.',
    );
  for (final String entry in contributingEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) contributing.writeln('- $clean');
  }
  final String contributingContent = contributing.toString();

  final String contact = (securityContact ?? '').trim();
  final StringBuffer security = StringBuffer()
    ..writeln('# سياسة الأمان — $cleanTitle')
    ..writeln()
    ..writeln(
      'هذه الحزمة مولّدة حتميًا من مكتبة Sukoon UI (الإصدار '
      '${_arDigits(cleanVersion)}): النطاق $rangeText، والفترات '
      '$periodNames. هذا الملف يشرح بصراحة ما تفعله بصمة '
      'التحقق في الحزمة وما لا تفعله، وكيف تُبلّغ عن مشكلة '
      'أمان إن وجدتها.',
    )
    ..writeln()
    ..writeln('## البصمة وسم سلامة — ليست توقيعًا رقميًا')
    ..writeln()
    ..writeln(
      'كل ملف في الحزمة عدا `$manifestName` نفسه مسجّل في البيان '
      'بحجمه وبصمته FNV-1a بطول ٣٢ بت — ومنه هذا الملف '
      '`SECURITY.md` نفسه، فحذفه أو تعديله يظهر عند التحقق '
      'كأي ملف آخر. هذه البصمة وسم سلامة (integrity) فقط:',
    )
    ..writeln()
    ..writeln(
      '- تكشف: التلف العرضي، والنقل الناقص، والتعديل الذي لم '
      'يُحدَّث معه البيان — أي اختلاف في الحجم أو البصمة يعني '
      'أن الملف لا يطابق ما وُلّد.',
    )
    ..writeln(
      '- لا تثبت: مصدر الملف ولا هوية من أنشأه. ليست توقيعًا '
      'رقميًا (signature) ولا تشفيرًا، ولا تعتمد على مفتاح '
      'سري، فأي شخص يستطيع إعادة حسابها بعد تعديل مقصود '
      'وتحديث البيان معًا، وعندها يمرّ التحقق رغم التعديل.',
    )
    ..writeln(
      '- لا تحمي: سرية البيانات؛ ملفات الحزمة نصية مقروءة كما '
      'هي، فلا تضع فيها ما لا يجوز نشره، واعتمد على قناة '
      'تسليم التطبيق المضيف وصلاحياته للثقة بالمصدر والسرية.',
    )
    ..writeln()
    ..writeln('## إن اختلف التحقق')
    ..writeln()
    ..writeln(
      '١. لا تعتمد على الحزمة ولا «تصلّح» بصمتها يدويًا؛ اختلاف '
      'البصمة أو الحجم أو غياب ملف (ومنها `SECURITY.md`) يعني '
      'أنها ليست كما وُلّدت.',
    )
    ..writeln(
      '٢. أعد توليد الحزمة من المصدر في التطبيق المضيف بنفس '
      'النطاق والفترات والإصدار، وقارن؛ الحزمة حتمية بلا طابع '
      'زمني، فالأصلية تُعاد بايتًا ببايت.',
    )
    ..writeln(
      '٣. إن تكرر الاختلاف من نفس قناة التسليم، عاملها كمشكلة '
      'أمان وأبلغ عنها كما يلي بدل مشاركة الحزمة المعدّلة.',
    )
    ..writeln()
    ..writeln('## الإبلاغ عن مشكلة أمان')
    ..writeln()
    ..writeln(
      contact.isEmpty
          ? 'أبلغ عبر قناة الدعم الخاصة بالتطبيق المضيف الذي '
                'سلّمك الحزمة، لا في مكان عام، حتى لا تُستغل '
                'المشكلة قبل إصلاحها.'
          : 'أبلغ إلى: $contact — لا في مكان عام، حتى لا '
                'تُستغل المشكلة قبل إصلاحها.',
    )
    ..writeln()
    ..writeln(
      'اذكر في بلاغك: عنوان الحزمة وإصدارها ($cleanVersion) '
      'ونطاقها ($rangeText)، والملف المختلف أو المفقود، '
      'وخطوات إعادة الإنتاج، وما توقعته مقابل ما حدث. لا '
      'ترفق بيانات سرية لا حاجة لها في البلاغ، ولا تنشر '
      'التفاصيل علنًا قبل أن يردّ عليك المسؤول عن التطبيق '
      'المضيف أو تُصلَح المشكلة.',
    );
  for (final String entry in securityEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) security.writeln('- $clean');
  }
  final String securityContent = security.toString();

  final String conductContact = (codeOfConductContact ?? '').trim();
  final StringBuffer conduct = StringBuffer()
    ..writeln('# مدونة السلوك — $cleanTitle')
    ..writeln()
    ..writeln(
      'هذه الحزمة ($cleanVersion) تُشارك باحترام: نناقش الأرقام '
      'والأفكار لا الأشخاص، ونرحّب بالمبتدئين والأسئلة، ونصحّح '
      'الخطأ بلطف وبدليل.',
    )
    ..writeln()
    ..writeln('## التزاماتنا')
    ..writeln()
    ..writeln('- لغة محترمة خالية من الإهانة والتمييز والتحرش.')
    ..writeln('- نقد للعمل لا لصاحبه، مع سبب واقتراح بديل عند الإمكان.')
    ..writeln('- احترام الخصوصية: لا بيانات شخصية في التقارير أو الأمثلة.')
    ..writeln('- الإبلاغ عن مشكلة أمنية يكون كما في `SECURITY.md` لا علنًا.')
    ..writeln()
    ..writeln('## الإبلاغ والإنفاذ')
    ..writeln()
    ..writeln(
      conductContact.isEmpty
          ? 'أبلغ مسؤول الحزمة عن أي تجاوز؛ يُراجع البلاغ بسرية '
                'ويُتخذ إجراء متناسب من تنبيه إلى إبعاد من المشاركة.'
          : 'أبلغ عن أي تجاوز إلى $conductContact؛ يُراجع البلاغ '
                'بسرية ويُتخذ إجراء متناسب من تنبيه إلى إبعاد.',
    );
  for (final String entry in codeOfConductEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) conduct.writeln('- $clean');
  }
  final String codeOfConductContent = conduct.toString();

  final String helpContact = (supportContact ?? '').trim();
  final StringBuffer supportDoc = StringBuffer()
    ..writeln('# الدعم — $cleanTitle')
    ..writeln()
    ..writeln(
      'تحتاج مساعدة في هذه الحزمة (الإصدار '
      '${_arDigits(cleanVersion)}، النطاق $rangeText، الفترات '
      '$periodNames)؟ هذا الملف يشرح كيف تحصل على مساعدة وكيف '
      'تُبلّغ عن مشكلة، بلا وعود لا نملكها.',
    )
    ..writeln()
    ..writeln('## كيف تحصل على مساعدة')
    ..writeln()
    ..writeln(
      '١. ابدأ بـ`README.md`: يشرح كل ملف والنطاق والفترات. '
      'وللمساهمة أو التحقق اقرأ `CONTRIBUTING.md`، ولمن يقرّر '
      'ماذا والأدوار اقرأ `GOVERNANCE.md`، وللأمان '
      '`SECURITY.md`، وللمشاركة المحترمة `CODE_OF_CONDUCT.md`.',
    )
    ..writeln(
      helpContact.isEmpty
          ? '٢. إن لم تجد جوابك، تواصل مع قناة دعم التطبيق '
                'المضيف الذي سلّمك الحزمة، واذكر عنوانها '
                'وإصدارها ونطاقها كما أعلاه.'
          : '٢. إن لم تجد جوابك، راسل الدعم على: $helpContact — '
                'واذكر عنوان الحزمة وإصدارها ونطاقها كما أعلاه.',
    )
    ..writeln(
      '٣. لا ترسل بيانات سرية لا حاجة لها؛ ملفات الحزمة نصية '
      'مقروءة كما هي، فلا تشارك منها ما لا يجوز نشره.',
    )
    ..writeln()
    ..writeln('## كيف تُبلّغ عن مشكلة')
    ..writeln()
    ..writeln(
      'اذكر في بلاغك: عنوان الحزمة وإصدارها ($cleanVersion) '
      'ونطاقها ($rangeText)، والملف المختلف أو المفقود، '
      'وخطوات إعادة الإنتاج، وما توقعته مقابل ما حدث. '
      'المشكلات الأمنية تُبلَّغ كما في `SECURITY.md` لا علنًا، '
      'وتجاوزات السلوك كما في `CODE_OF_CONDUCT.md`.',
    )
    ..writeln()
    ..writeln('## بصمة التحقق — بصراحة')
    ..writeln()
    ..writeln(
      'بصمة FNV-1a في `$manifestName` وسم سلامة (integrity) '
      'يكشف التلف أو التعديل العرضي عند المقارنة بالبيان، '
      'وهي ليست توقيعًا رقميًا (signature) ولا تثبت مصدر '
      'الملف: أي شخص يستطيع إعادة حسابها بعد تعديل مقصود. '
      'البيان يبصم هذا الملف `SUPPORT.md` نفسه وملف الحوكمة '
      '`GOVERNANCE.md`، فحذف أيٍّ منهما أو تعديله يظهر عند '
      'التحقق كأي ملف آخر؛ إن اختلف التحقق '
      'أعد توليد الحزمة من المصدر بدل إصلاح البصمة يدويًا.',
    );
  for (final String entry in supportEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) supportDoc.writeln('- $clean');
  }
  final String supportContent = supportDoc.toString();

  final String govContact = (governanceContact ?? '').trim();
  final StringBuffer governanceDoc = StringBuffer()
    ..writeln('# الحوكمة — $cleanTitle')
    ..writeln()
    ..writeln(
      'من يقرّر ماذا في هذه الحزمة (الإصدار '
      '${_arDigits(cleanVersion)}، النطاق $rangeText، الفترات '
      '$periodNames)؟ هذا الملف يشرح الأدوار وطريقة اتخاذ القرار '
      'بوضوح، حتى لا يُتخذ قرار مهم بصمت أو بلا مسؤول معروف.',
    )
    ..writeln()
    ..writeln('## الأدوار')
    ..writeln()
    ..writeln(
      '- مسؤول الحزمة: صاحب القرار الأخير في النطاق والإصدار '
      'والنشر؛ يعتمد التغييرات ويتحمّل مسؤوليتها، ولا يفوّض '
      'الاعتماد دون أن يسمّي المفوَّض إليه.',
    )
    ..writeln(
      '- المراجع: يفحص الأرقام والملفات قبل الاعتماد — الحصص '
      'تجمع ١٠٠٠٠، والبيان يطابق الملفات، ولا اختلاف بين '
      '`data.csv` و`report.md` — ويرفض ما لا يستطيع التحقق منه.',
    )
    ..writeln(
      '- المساهم: يقترح ويصحّح في المصدر كما في '
      '`CONTRIBUTING.md`، ولا يعدّل الحزمة المولّدة يدويًا.',
    )
    ..writeln(
      '- المستخدم: يقرأ ويتحقق ويُبلّغ كما في `SUPPORT.md`؛ '
      'بلاغه عن اختلاف قرارٌ يستحق ردًا موثّقًا لا تجاهلًا.',
    )
    ..writeln()
    ..writeln('## كيف يُتخذ القرار')
    ..writeln()
    ..writeln(
      '١. اقتراح مكتوب: ما الذي سيتغيّر ولماذا، ومن يتأثر به — '
      'تغيير النطاق أو الفترات أو الإصدار لا يتم بلا اقتراح.',
    )
    ..writeln(
      '٢. مراجعة: يفحص المراجع الاقتراح على المصدر والأرقام، '
      'ويذكر اعتراضه بدليل إن وجد، لا بانطباع.',
    )
    ..writeln(
      '٣. اعتماد: يقرّر مسؤول الحزمة قبولًا أو رفضًا أو تأجيلًا '
      'مع السبب؛ وعند الخلاف يُحسم بالأدلة القابلة للتحقق '
      '(إعادة التوليد والمقارنة بالبيان) قبل الأذواق، فإن '
      'تساوت الأدلة حسم مسؤول الحزمة ووثّق السبب.',
    )
    ..writeln(
      '٤. توثيق وتنفيذ: يُكتب القرار في `CHANGELOG.md` عند '
      'إعادة التوليد من المصدر، فتتفق الملفات العشرة من جديد '
      'ويبصم البيان هذا الملف `GOVERNANCE.md` نفسه كبقية '
      'الملفات؛ قرار لا يظهر في السجل لم يحدث رسميًا.',
    )
    ..writeln()
    ..writeln('## حدود هذه الحوكمة وبصمة التحقق — بصراحة')
    ..writeln()
    ..writeln(
      govContact.isEmpty
          ? 'أسئلة الحوكمة والاعتراض على قرار تُرفع إلى مسؤول '
                'الحزمة عبر قناة التطبيق المضيف الذي سلّمك '
                'الحزمة، مع ذكر عنوانها وإصدارها ونطاقها.'
          : 'أسئلة الحوكمة والاعتراض على قرار تُرفع إلى: '
                '$govContact — مع ذكر عنوان الحزمة وإصدارها '
                'ونطاقها.',
    )
    ..writeln()
    ..writeln(
      'بصمة FNV-1a في `$manifestName` وسم سلامة (integrity) '
      'يكشف التلف أو التعديل العرضي عند المقارنة بالبيان، '
      'وهي ليست توقيعًا رقميًا (signature) ولا تثبت من قرّر '
      'أو من أنشأ الملف: أي شخص يستطيع إعادة حسابها بعد '
      'تعديل مقصود. الحوكمة هنا اتفاق موثّق بين الأدوار، '
      'لا حماية تقنية؛ والبيان يبصم هذا الملف نفسه، فحذفه أو '
      'تعديله يظهر عند التحقق كأي ملف آخر.',
    );
  for (final String entry in governanceEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) governanceDoc.writeln('- $clean');
  }
  final String governanceContent = governanceDoc.toString();

  Map<String, Object?> fileEntry(String name, String mime, String content) =>
      <String, Object?>{
        'name': name,
        'mime': mime,
        'bytes': sukoonBundleBytesV60(content),
        'checksum': sukoonBundleChecksumV60(content),
      };
  // Insertion-ordered map + fixed indent: byte-stable output.
  final Map<String, Object?> manifest = <String, Object?>{
    'schema': 'sukoon.compare-bundle/60',
    'title': cleanTitle,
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
    'checksumNote': 'integrity tag only, not a cryptographic signature',
    'readme': readmeName,
    'changelog': changelogName,
    'contributing': contributingName,
    'security': securityName,
    'codeOfConduct': codeOfConductName,
    'support': supportName,
    'governance': governanceName,
    'version': cleanVersion,
    'files': <Map<String, Object?>>[
      fileEntry(readmeName, 'text/markdown', readmeContent),
      fileEntry(changelogName, 'text/markdown', changelogContent),
      fileEntry(contributingName, 'text/markdown', contributingContent),
      fileEntry(securityName, 'text/markdown', securityContent),
      fileEntry(codeOfConductName, 'text/markdown', codeOfConductContent),
      fileEntry(supportName, 'text/markdown', supportContent),
      fileEntry(governanceName, 'text/markdown', governanceContent),
      fileEntry(csvName, 'text/csv', csvContent),
      fileEntry(mdName, 'text/markdown', mdContent),
      // The manifest cannot fingerprint itself; hosts verify the
      // other nine files — SECURITY.md, CODE_OF_CONDUCT.md,
      // SUPPORT.md and GOVERNANCE.md included — against it (see
      // sukoonVerifyBundleManifestV60).
      <String, Object?>{
        'name': manifestName,
        'mime': 'application/json',
        'self': true,
      },
    ],
  };
  final String manifestJson =
      '${const JsonEncoder.withIndent('  ').convert(manifest)}\n';

  return SukoonExportBundleGovernanceV60(
    files: List<SukoonBundleFileV56>.unmodifiable(<SukoonBundleFileV56>[
      SukoonBundleFileV56(
        name: readmeName,
        mime: 'text/markdown',
        content: readmeContent,
      ),
      SukoonBundleFileV56(
        name: changelogName,
        mime: 'text/markdown',
        content: changelogContent,
      ),
      SukoonBundleFileV56(
        name: contributingName,
        mime: 'text/markdown',
        content: contributingContent,
      ),
      SukoonBundleFileV56(
        name: securityName,
        mime: 'text/markdown',
        content: securityContent,
      ),
      SukoonBundleFileV56(
        name: codeOfConductName,
        mime: 'text/markdown',
        content: codeOfConductContent,
      ),
      SukoonBundleFileV56(
        name: supportName,
        mime: 'text/markdown',
        content: supportContent,
      ),
      SukoonBundleFileV56(
        name: governanceName,
        mime: 'text/markdown',
        content: governanceContent,
      ),
      SukoonBundleFileV56(name: csvName, mime: 'text/csv', content: csvContent),
      SukoonBundleFileV56(
        name: mdName,
        mime: 'text/markdown',
        content: mdContent,
      ),
      SukoonBundleFileV56(
        name: manifestName,
        mime: 'application/json',
        content: manifestJson,
      ),
    ]),
    manifestJson: manifestJson,
  );
}

/// Dual-seed range compare (up to four periods) exporting a
/// self-describing ten-file bundle with Arabic README +
/// CHANGELOG + CONTRIBUTING + SECURITY + CODE_OF_CONDUCT +
/// SUPPORT + GOVERNANCE.
///
/// Solid calm surface: the range readout, one ledger row per period
/// (label, count inside the range, sage share bar), and a dual-seed
/// track — seeds never cross (one step of daylight), drag or
/// keyboard arrows (each seed its own semantics slider, RTL
/// honoured). The button opens the sheet: a draft range with ±
/// steppers, the counts/shares table (summing to ١٠٠٠٠), the ten
/// filenames, the README + CHANGELOG + CONTRIBUTING + SECURITY +
/// CODE_OF_CONDUCT + SUPPORT + GOVERNANCE + manifest previews with the verify verdict, and ONE export
/// button that builds [sukoonCompareBundleGovernanceV60] from the
/// draft and hands it to the host adapter [onExport] in a single
/// call. «تأكيد» applies the draft range to the surface, «إلغاء»
/// discards it. The library writes no files; the FNV-1a
/// fingerprints are integrity tags, NOT cryptographic signatures.
class SukoonRangeCompareBundleGovernanceV60 extends StatefulWidget {
  const SukoonRangeCompareBundleGovernanceV60({
    super.key,
    this.title = 'مقارنة الفترات',
    required this.periods,
    required this.min,
    required this.max,
    required this.unit,
    required this.onExport,
    this.securityContact,
    this.codeOfConductContact,
    this.supportContact,
    this.governanceContact,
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

  /// Host adapter receiving each exported ten-file bundle —
  /// README, CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT,
  /// SUPPORT, GOVERNANCE, `data.csv`, `report.md` and
  /// `manifest.json` together, in one call.
  /// Saving/sharing them is the host's job; the library itself
  /// writes no files.
  final ValueChanged<SukoonExportBundleGovernanceV60> onExport;

  /// Optional reporting contact written into `SECURITY.md`.
  final String? securityContact;

  /// Optional reporting contact written into `CODE_OF_CONDUCT.md`.
  final String? codeOfConductContact;

  /// Optional help contact written into `SUPPORT.md`.
  final String? supportContact;

  /// Optional governance contact written into `GOVERNANCE.md`.
  final String? governanceContact;
  final bool dark;

  /// Basis-point shares, largest remainder — see
  /// [sukoonCompareBundleGovernanceV60].
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareBundleGovernanceV60> createState() =>
      _SukoonRangeCompareBundleGovernanceV60State();
}

class _SukoonRangeCompareBundleGovernanceV60State
    extends State<SukoonRangeCompareBundleGovernanceV60> {
  late double _start;
  late double _end;
  SukoonExportBundleGovernanceV60? _lastBundle;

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
  void didUpdateWidget(SukoonRangeCompareBundleGovernanceV60 old) {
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
          builder: (BuildContext sheetContext) =>
              _RangeBundleGovernanceSheetBody(
                title: widget.title,
                initialStart: _start,
                initialEnd: _end,
                periods: _periods,
                min: widget.min,
                max: widget.max,
                step: _step,
                unit: widget.unit,
                securityContact: widget.securityContact,
                codeOfConductContact: widget.codeOfConductContact,
                supportContact: widget.supportContact,
                governanceContact: widget.governanceContact,
                dark: widget.dark,
                clampSpan: _clampedSpan,
                onExport: (SukoonExportBundleGovernanceV60 bundle) {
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
      key: const ValueKey<String>('range-compare-bundle-governance-v60'),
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
        _RangeTrackV60(
          trackKey: const ValueKey<String>('range-compare-track-v60'),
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
                          key: ValueKey<String>('range-compare-count-v60-$i'),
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
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v60'),
          label: 'قارن وصدّر حزمة عشرة ملفات مع حوكمة عربية',
          semanticLabel:
              'فتح ورقة مقارنة الفترات وتصدير حزمة README وCHANGELOG '
              'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE '
              'وdata.csv '
              'وreport.md ومانيفست JSON',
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
                  'range-compare-bundle-filenames-v60',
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
class _RangeTrackV60 extends StatefulWidget {
  const _RangeTrackV60({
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
  State<_RangeTrackV60> createState() => _RangeTrackV60State();
}

class _RangeTrackV60State extends State<_RangeTrackV60> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV60');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV60');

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
                    key: ValueKey<String>('range-compare-seed-v60-$index'),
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

/// Sheet body: draft range steppers, counts/shares table, ten
/// filenames, README/CHANGELOG/CONTRIBUTING/SECURITY/CODE_OF_CONDUCT/
/// SUPPORT/GOVERNANCE/manifest previews, verify verdict, one export button, confirm / cancel.
class _RangeBundleGovernanceSheetBody extends StatefulWidget {
  const _RangeBundleGovernanceSheetBody({
    required this.title,
    required this.initialStart,
    required this.initialEnd,
    required this.periods,
    required this.min,
    required this.max,
    required this.step,
    required this.unit,
    required this.securityContact,
    required this.codeOfConductContact,
    required this.supportContact,
    required this.governanceContact,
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
  final String? securityContact;
  final String? codeOfConductContact;
  final String? supportContact;
  final String? governanceContact;
  final bool dark;
  final (double, double) Function(double, double, {int? seed}) clampSpan;
  final ValueChanged<SukoonExportBundleGovernanceV60> onExport;

  @override
  State<_RangeBundleGovernanceSheetBody> createState() =>
      _RangeBundleGovernanceSheetBodyState();
}

class _RangeBundleGovernanceSheetBodyState
    extends State<_RangeBundleGovernanceSheetBody> {
  late double _start = widget.initialStart;
  late double _end = widget.initialEnd;
  SukoonExportBundleGovernanceV60? _exported;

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

  SukoonExportBundleGovernanceV60 _bundle() => sukoonCompareBundleGovernanceV60(
    title: widget.title,
    periods: widget.periods,
    rangeStart: _start,
    rangeEnd: _end,
    unit: widget.unit,
    securityContact: widget.securityContact,
    codeOfConductContact: widget.codeOfConductContact,
    supportContact: widget.supportContact,
    governanceContact: widget.governanceContact,
  );

  void _export() {
    final SukoonExportBundleGovernanceV60 bundle = _bundle();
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-down-v60'),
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-up-v60'),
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
    final SukoonExportBundleGovernanceV60 preview = _bundle();
    final List<String> issues = sukoonVerifyBundleManifestV60(preview);
    final String verifyText = issues.isEmpty
        ? 'التحقق من البيان: سليم — بصمات الملفات التسعة، ومنها '
              'GOVERNANCE.md، مطابقة (وسم سلامة، لا توقيع رقمي)'
        : 'التحقق من البيان: ${issues.join('؛ ')}';

    return _sheetShell(
      bodyKey: const ValueKey<String>('range-compare-sheet-v60'),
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
                  key: ValueKey<String>('range-sheet-count-v60-$i'),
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
          label: 'ملفات الحزمة العشرة: ${preview.joinedNames}',
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('range-sheet-filenames-v60'),
              preview.joinedNames,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.caption(p.accent)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          label: verifyText,
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('range-sheet-verify-v60'),
              verifyText,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.accent)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'README.md — شرح الحزمة بالعربية',
          previewKey: const ValueKey<String>('range-sheet-readme-v60'),
          content: preview.readme.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CHANGELOG.md — سجل التغييرات بالعربية',
          previewKey: const ValueKey<String>('range-sheet-changelog-v60'),
          content: preview.changelog.content,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CONTRIBUTING.md — المساهمة والتحقق بالعربية',
          previewKey: const ValueKey<String>('range-sheet-contributing-v60'),
          content: preview.contributing.content,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'SECURITY.md — الأمان: سلامة لا توقيع، والإبلاغ',
          previewKey: const ValueKey<String>('range-sheet-security-v60'),
          content: preview.security.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CODE_OF_CONDUCT.md — مدونة السلوك بالعربية',
          previewKey: const ValueKey<String>('range-sheet-conduct-v60'),
          content: preview.codeOfConduct.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'SUPPORT.md — الدعم: مساعدة وإبلاغ بالعربية',
          previewKey: const ValueKey<String>('range-sheet-support-v60'),
          content: preview.support.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'GOVERNANCE.md — الحوكمة: من يقرّر والأدوار بالعربية',
          previewKey: const ValueKey<String>('range-sheet-governance-v60'),
          content: preview.governance.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'manifest.json — البيان وبصمات الملفات',
          previewKey: const ValueKey<String>('range-sheet-manifest-v60'),
          content: preview.manifestJson,
          maxHeight: 180,
        ),
        const SizedBox(height: 12),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-sheet-export-v60'),
          label: 'تصدير الحزمة العشرة مع الحوكمة',
          semanticLabel:
              'تصدير حزمة README وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE '
              'وdata.csv وreport.md ومانيفست JSON إلى التطبيق المضيف',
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
                key: const ValueKey<String>('range-sheet-exported-v60'),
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
                buttonKey: const ValueKey<String>('range-sheet-cancel-v60'),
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
                buttonKey: const ValueKey<String>('range-sheet-confirm-v60'),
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
// 3. Room schedule merge — learns per (room, slot, weekday, season, weather,
//    time bucket), isolated
// ---------------------------------------------------------------------------

/// Arabic weekday names, [DateTime.monday] (١) … [DateTime.sunday]
/// (٧) — the merge learner's day dimension.
const List<String> sukoonWeekdayNamesArV60 = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// Season dimension for per-(room, slot, weekday, season, weather, time bucket, time bucket)
/// learning: winter choices never teach summer.
enum SukoonSeasonV60 { winter, spring, summer, autumn }

/// Arabic season name: «الشتاء» / «الربيع» / «الصيف» / «الخريف».
String sukoonSeasonNameArV60(SukoonSeasonV60 season) => switch (season) {
  SukoonSeasonV60.winter => 'الشتاء',
  SukoonSeasonV60.spring => 'الربيع',
  SukoonSeasonV60.summer => 'الصيف',
  SukoonSeasonV60.autumn => 'الخريف',
};

/// Season of a calendar [month] (wrapped ١–١٢, northern
/// hemisphere meteorological seasons): ١٢/١/٢ شتاء، ٣–٥ ربيع،
/// ٦–٨ صيف، ٩–١١ خريف. Pure.
SukoonSeasonV60 sukoonSeasonForMonthV60(int month) {
  final int m = ((month - 1) % 12 + 12) % 12 + 1;
  if (m == 12 || m <= 2) return SukoonSeasonV60.winter;
  if (m <= 5) return SukoonSeasonV60.spring;
  if (m <= 8) return SukoonSeasonV60.summer;
  return SukoonSeasonV60.autumn;
}

/// Weather dimension for per-(room, slot, weekday, season,
/// weather) learning: rainy choices never teach clear ones.
enum SukoonWeatherV60 { clear, cloudy, rain, heat, cold }

/// Arabic weather name: «صافٍ» / «غائم» / «ممطر» / «حار» / «بارد».
String sukoonWeatherNameArV60(SukoonWeatherV60 weather) => switch (weather) {
  SukoonWeatherV60.clear => 'صافٍ',
  SukoonWeatherV60.cloudy => 'غائم',
  SukoonWeatherV60.rain => 'ممطر',
  SukoonWeatherV60.heat => 'حار',
  SukoonWeatherV60.cold => 'بارد',
};

/// Time-of-day bucket dimension for per-(room, slot, weekday,
/// season, weather, time bucket) learning: dawn choices never
/// teach the evening, even in the same room, slot, day, season
/// and weather — there is no fallback across time bucket,
/// weather, season, day, slot or room
enum SukoonTimeBucketV60 { dawn, morning, noon, afternoon, evening, night }

/// Arabic time-bucket names in enum order: «الفجر» / «الصباح» /
/// «الظهيرة» / «العصر» / «المساء» / «الليل».
const List<String> sukoonTimeBucketNamesArV60 = <String>[
  'الفجر',
  'الصباح',
  'الظهيرة',
  'العصر',
  'المساء',
  'الليل',
];

/// Arabic name of [bucket]: «الفجر» / «الصباح» / «الظهيرة» /
/// «العصر» / «المساء» / «الليل».
String sukoonTimeBucketNameArV60(SukoonTimeBucketV60 bucket) =>
    sukoonTimeBucketNamesArV60[bucket.index];

/// The time bucket of a minute of day (wrapped into ٠–١٤٣٩):
/// الفجر ٤:٠٠–٦:٥٩، الصباح ٧:٠٠–١٠:٥٩، الظهيرة ١١:٠٠–١٣:٥٩،
/// العصر ١٤:٠٠–١٦:٥٩، المساء ١٧:٠٠–٢٠:٥٩، الليل ٢١:٠٠–٣:٥٩.
/// Pure — derive the bucket from the host's clock minute and pass
/// it to the learner / merge, so each bucket learns alone.
SukoonTimeBucketV60 sukoonTimeBucketForMinuteV60(int minute) {
  final int m = ((minute % 1440) + 1440) % 1440;
  if (m >= 240 && m < 420) return SukoonTimeBucketV60.dawn;
  if (m >= 420 && m < 660) return SukoonTimeBucketV60.morning;
  if (m >= 660 && m < 840) return SukoonTimeBucketV60.noon;
  if (m >= 840 && m < 1020) return SukoonTimeBucketV60.afternoon;
  if (m >= 1020 && m < 1260) return SukoonTimeBucketV60.evening;
  return SukoonTimeBucketV60.night;
}

/// Wrap any weekday integer into ١–٧ ([DateTime.monday] …
/// [DateTime.sunday]): ٨ → ١، ٠ → ٧. Pure.
int sukoonNormalizeWeekdayV60(int weekday) => ((weekday - 1) % 7 + 7) % 7 + 1;

/// Arabic name of [weekday] (wrapped into ١–٧): ١ → «الاثنين» …
/// ٧ → «الأحد».
String sukoonWeekdayNameArV60(int weekday) =>
    sukoonWeekdayNamesArV60[sukoonNormalizeWeekdayV60(weekday) - 1];

/// One recorded manual merge choice, kept in the per
/// (room, slot, weekday, season, weather, time bucket, time bucket) history of [SukoonMergeLearnerV60].
class SukoonMergeChoiceRecordV60 {
  const SukoonMergeChoiceRecordV60({
    required this.roomName,
    required this.label,
    required this.minute,
    required this.weekday,
    required this.season,
    required this.weather,
    required this.timeBucket,
    required this.resolution,
    this.atMinute,
  });

  /// Room the choice was made for — history never crosses rooms.
  final String roomName;

  /// Slot label chosen on, e.g. «صباحًا».
  final String label;

  /// Slot minute of day.
  final int minute;

  /// Weekday the choice belongs to, ١–٧ (Mon–Sun) — history never
  /// crosses days either.
  final int weekday;

  /// Season the choice belongs to — history never crosses seasons.
  final SukoonSeasonV60 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV60 weather;

  /// Time bucket the choice belongs to — history never crosses
  /// buckets either.
  final SukoonTimeBucketV60 timeBucket;

  /// What the user explicitly chose.
  final SukoonConflictResolutionV56 resolution;

  /// Minute of day the choice was made, when supplied.
  final int? atMinute;

  /// Arabic weekday name, e.g. «السبت».
  String get weekdayName => sukoonWeekdayNameArV60(weekday);

  /// Arabic season name, e.g. «الصيف».
  String get seasonName => sukoonSeasonNameArV60(season);

  /// Arabic weather name, e.g. «ممطر».
  String get weatherName => sukoonWeatherNameArV60(weather);

  /// Arabic time-bucket name, e.g. «المساء».
  String get timeBucketName => sukoonTimeBucketNameArV60(timeBucket);

  /// Arabic ledger line: «النوم · صباحًا ٧:٠٠ · يوم السبت ·
  /// استخدام المصدر».
  String get line =>
      '$roomName · $label ${_fmtMinute(minute)} · يوم $weekdayName · '
      'في $seasonName · طقس $weatherName · وقت $timeBucketName · '
      '${resolution == SukoonConflictResolutionV56.keepTarget ? 'إبقاء الهدف' : 'استخدام المصدر'}';

  @override
  bool operator ==(Object other) =>
      other is SukoonMergeChoiceRecordV60 &&
      other.roomName == roomName &&
      other.label == label &&
      other.minute == minute &&
      other.weekday == weekday &&
      other.season == season &&
      other.weather == weather &&
      other.timeBucket == timeBucket &&
      other.resolution == resolution &&
      other.atMinute == atMinute;

  @override
  int get hashCode => Object.hash(
    roomName,
    label,
    minute,
    weekday,
    season,
    weather,
    timeBucket,
    timeBucket,
    resolution,
    atMinute,
  );

  @override
  String toString() => 'SukoonMergeChoiceRecordV60($line)';
}

/// Learns the user's merge preference PER (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET)
/// from their own manual conflict choices — separate counts,
/// confidence and history for every (room, slot = label + minute
/// of day, weekday ١–٧, season, weather, time bucket) sextuple. Nothing else is learned (no
/// temperatures, no network), and one sextuple's choices NEVER
/// teach another: there is no fallback across time bucket,
/// weather, season, day, slot or room
/// behind a suggestion — Saturday morning in the bedroom says
/// nothing about Sunday morning, Saturday evening, or the living
/// room.
///
/// Feed it every explicit chip choice through [recordManualChoice]
/// with its room, slot label, minute, weekday, season, weather
/// and time bucket (the learn sheet
/// does this on confirm; cancelling records nothing).
/// [suggestResolution] answers only from that exact sextuple;
/// [confidencePermilleForRoomSlotDaySeasonWeatherTime] is the leading share ×١٠٠٠
/// in that sextuple. The learner only ever SUGGESTS:
/// [sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60] applies a
/// suggestion only at ≥٦٠٠‰ confidence in that same room + slot
/// + day + season + weather + time bucket and always explains
/// itself, naming all six.
class SukoonMergeLearnerV60 {
  SukoonMergeLearnerV60();

  /// Sextuple key → [keepTarget, useSource].
  final Map<String, List<int>> _bySextuple = <String, List<int>>{};

  /// Sextuple key → (roomName, label, minute, weekday), first-seen.
  final Map<
    String,
    (
      String,
      String,
      int,
      int,
      SukoonSeasonV60,
      SukoonWeatherV60,
      SukoonTimeBucketV60,
    )
  >
  _sextupleMeta =
      <
        String,
        (
          String,
          String,
          int,
          int,
          SukoonSeasonV60,
          SukoonWeatherV60,
          SukoonTimeBucketV60,
        )
      >{};
  final List<SukoonMergeChoiceRecordV60> _history =
      <SukoonMergeChoiceRecordV60>[];
  int? _lastAtMinute;

  /// Slot identity key: `label@minuteOfDay` (minute wrapped).
  static String slotKeyFor(String label, int minute) =>
      SukoonMergeLearnerPerRoomSlotV56.slotKeyFor(label, minute);

  /// Sextuple identity key: `room|label@minute|weekday|season|weather|bucket` (minute and
  /// weekday wrapped) — the ONLY key learning is stored under.
  static String keyFor({
    required String roomName,
    required String label,
    required int minute,
    required int weekday,
    required SukoonSeasonV60 season,
    required SukoonWeatherV60 weather,
    required SukoonTimeBucketV60 timeBucket,
  }) =>
      '$roomName|${slotKeyFor(label, minute)}|'
      '${sukoonNormalizeWeekdayV60(weekday)}|${season.name}|'
      '${weather.name}|${timeBucket.name}';

  /// Rooms with at least one recorded choice, in first-seen order.
  List<String> get learnedRooms => List<String>.unmodifiable(<String>{
    for (final (String room, _, _, _, _, _, _) in _sextupleMeta.values) room,
  });

  /// Weekdays (١–٧) learned for [roomName], first-seen order.
  List<int> learnedWeekdaysForRoom(String roomName) => List<int>.unmodifiable(
    <int>{
      for (final (String room, _, _, int day, _, _, _) in _sextupleMeta.values)
        if (room == roomName) day,
    },
  );

  /// Slot keys (`label@minute`) learned in [roomName] on
  /// [weekday] only, first-seen.
  List<String> learnedSlotsForRoomDaySeasonWeatherTime(
    String roomName,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final int day = sukoonNormalizeWeekdayV60(weekday);
    return List<String>.unmodifiable(<String>{
      for (final (
            String room,
            String label,
            int minute,
            int d,
            SukoonSeasonV60 seasonOf,
            SukoonWeatherV60 weatherOf,
            SukoonTimeBucketV60 bucketOf,
          )
          in _sextupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket)
          slotKeyFor(label, minute),
    });
  }

  /// Time buckets learned for [roomName] on [weekday] in [season]
  /// and [weather], first-seen — other buckets never leak in.
  List<SukoonTimeBucketV60> learnedTimeBucketsForRoomDaySeasonWeather(
    String roomName,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
  ) {
    final int day = sukoonNormalizeWeekdayV60(weekday);
    return List<SukoonTimeBucketV60>.unmodifiable(<SukoonTimeBucketV60>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV60 seasonOf,
            SukoonWeatherV60 weatherOf,
            SukoonTimeBucketV60 bucketOf,
          )
          in _sextupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather)
          bucketOf,
    });
  }

  /// All manual choices recorded, every room, slot, day and bucket.
  int get totalChoices => _history.length;

  /// Minute of day of the last recorded choice, when supplied.
  int? get lastAtMinute => _lastAtMinute;

  /// Every recorded choice, chronological (all sextuples).
  List<SukoonMergeChoiceRecordV60> get history =>
      List<SukoonMergeChoiceRecordV60>.unmodifiable(_history);

  /// History of exactly one sextuple — other buckets, days, slots and rooms
  /// never leak in.
  List<SukoonMergeChoiceRecordV60> historyForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final int day = sukoonNormalizeWeekdayV60(weekday);
    return List<SukoonMergeChoiceRecordV60>.unmodifiable(
      _history.where(
        (SukoonMergeChoiceRecordV60 r) =>
            r.roomName == roomName &&
            slotKeyFor(r.label, r.minute) == slotKeyFor(label, minute) &&
            r.weekday == day &&
            r.season == season &&
            r.weather == weather &&
            r.timeBucket == timeBucket,
      ),
    );
  }

  /// [roomName]'s history on [weekday] only (all its slots that
  /// day), chronological.
  List<SukoonMergeChoiceRecordV60> historyForRoomDaySeasonWeatherTime(
    String roomName,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final int day = sukoonNormalizeWeekdayV60(weekday);
    return List<SukoonMergeChoiceRecordV60>.unmodifiable(
      _history.where(
        (SukoonMergeChoiceRecordV60 r) =>
            r.roomName == roomName &&
            r.weekday == day &&
            r.season == season &&
            r.weather == weather &&
            r.timeBucket == timeBucket,
      ),
    );
  }

  List<int>? _counts(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) =>
      _bySextuple[keyFor(
        roomName: roomName,
        label: label,
        minute: minute,
        weekday: weekday,
        season: season,
        weather: weather,
        timeBucket: timeBucket,
      )];

  /// Keep-target choices for exactly this (room, slot, day, season, weather, bucket).
  int keepTargetCountForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) =>
      _counts(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
      )?[0] ??
      0;

  /// Use-source choices for exactly this (room, slot, day, season, weather, bucket).
  int useSourceCountForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) =>
      _counts(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
      )?[1] ??
      0;

  /// All choices for exactly this (room, slot, day, season, weather, bucket).
  int totalChoicesForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) =>
      keepTargetCountForRoomSlotDaySeasonWeatherTime(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
      ) +
      useSourceCountForRoomSlotDaySeasonWeatherTime(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
      );

  static SukoonConflictResolutionV56? _preferred(int keep, int use) {
    if (keep == use) return null;
    return keep > use
        ? SukoonConflictResolutionV56.keepTarget
        : SukoonConflictResolutionV56.useSource;
  }

  static int _confidence(int keep, int use) {
    final int total = keep + use;
    if (total == 0) return 0;
    final int lead = keep > use ? keep : use;
    return (lead * 1000 / total).round();
  }

  /// The learned preference for exactly this (room, slot, day, season, weather, bucket);
  /// null when that sextuple has no choices or is tied — a tie
  /// teaches nothing, and other buckets'/days'/slots'/rooms' choices never
  /// count.
  SukoonConflictResolutionV56?
  preferredResolutionForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) => _preferred(
    keepTargetCountForRoomSlotDaySeasonWeatherTime(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
    ),
    useSourceCountForRoomSlotDaySeasonWeatherTime(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
    ),
  );

  /// Leading share of this sextuple's choices, per mille (٠ with no
  /// choices there, ٥٠٠ on an even tie, ١٠٠٠ unanimous).
  int confidencePermilleForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) => _confidence(
    keepTargetCountForRoomSlotDaySeasonWeatherTime(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
    ),
    useSourceCountForRoomSlotDaySeasonWeatherTime(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
    ),
  );

  /// Confidence behind [suggestResolution] for [conflict] in
  /// [roomName] on [weekday]: that exact sextuple's record only.
  int confidencePermilleFor({
    required String roomName,
    required SukoonMergeConflictV56 conflict,
    required int weekday,
    required SukoonSeasonV60 season,
    required SukoonWeatherV60 weather,
    required SukoonTimeBucketV60 timeBucket,
  }) => confidencePermilleForRoomSlotDaySeasonWeatherTime(
    roomName,
    conflict.label,
    conflict.minute,
    weekday,
    season,
    weather,
    timeBucket,
  );

  /// Record one explicit manual [resolution] for slot [label] at
  /// [minute] in room [roomName] on [weekday] (١–٧, wrapped);
  /// [atMinute] optionally stamps when the choice was made. This
  /// is the ONLY way the learner learns, and it teaches that
  /// (room, slot, day, season, weather, bucket) sextuple only.
  void recordManualChoice({
    required String roomName,
    required String label,
    required int minute,
    required int weekday,
    required SukoonSeasonV60 season,
    required SukoonWeatherV60 weather,
    required SukoonTimeBucketV60 timeBucket,
    required SukoonConflictResolutionV56 resolution,
    int? atMinute,
  }) {
    final int minuteOfDay = ((minute % 1440) + 1440) % 1440;
    final int day = sukoonNormalizeWeekdayV60(weekday);
    final String key = keyFor(
      roomName: roomName,
      label: label,
      minute: minuteOfDay,
      weekday: day,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
    );
    final List<int> counts = _bySextuple.putIfAbsent(key, () => <int>[0, 0]);
    _sextupleMeta.putIfAbsent(
      key,
      () => (roomName, label, minuteOfDay, day, season, weather, timeBucket),
    );
    counts[resolution == SukoonConflictResolutionV56.keepTarget ? 0 : 1]++;
    _history.add(
      SukoonMergeChoiceRecordV60(
        roomName: roomName,
        label: label,
        minute: minuteOfDay,
        weekday: day,
        season: season,
        weather: weather,
        timeBucket: timeBucket,
        resolution: resolution,
        atMinute: atMinute == null ? null : ((atMinute % 1440) + 1440) % 1440,
      ),
    );
    if (atMinute != null) {
      _lastAtMinute = ((atMinute % 1440) + 1440) % 1440;
    }
  }

  /// The resolution this learner suggests for [conflict] in
  /// [roomName] on [weekday]: that exact sextuple's record only;
  /// null when it has none or is tied. No fallback across day,
  /// slot or room.
  SukoonConflictResolutionV56? suggestResolution({
    required String roomName,
    required SukoonMergeConflictV56 conflict,
    required int weekday,
    required SukoonSeasonV60 season,
    required SukoonWeatherV60 weather,
    required SukoonTimeBucketV60 timeBucket,
  }) => preferredResolutionForRoomSlotDaySeasonWeatherTime(
    roomName,
    conflict.label,
    conflict.minute,
    weekday,
    season,
    weather,
    timeBucket,
  );

  /// Arabic explanation of what was learned for one sextuple,
  /// naming the room, the slot and the day: counts, the
  /// preference and its confidence — or honestly that this
  /// sextuple has learned nothing yet / its record is tied.
  String explanationArForRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final String slot = '$label ${_fmtMinute(minute)}';
    final String day = sukoonWeekdayNameArV60(weekday);
    final String seasonName = sukoonSeasonNameArV60(season);
    final String weatherName = sukoonWeatherNameArV60(weather);
    final String timeBucketName = sukoonTimeBucketNameArV60(timeBucket);
    final int total = totalChoicesForRoomSlotDaySeasonWeatherTime(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
    );
    if (total == 0) {
      return 'لم يتعلّم دمج غرفة «$roomName» لخانة «$slot» يوم '
          '$day في $seasonName بطقس $weatherName في وقت $timeBucketName بعد — '
          'اختر يدويًا وسيتذكّر ميلك فيها وحدها، لا في وقت أو طقس أو '
          'موسم أو يوم أو خانة أو غرفة أخرى';
    }
    final SukoonConflictResolutionV56? preferred =
        preferredResolutionForRoomSlotDaySeasonWeatherTime(
          roomName,
          label,
          minute,
          weekday,
          season,
          weather,
          timeBucket,
        );
    final String counts =
        'في غرفة «$roomName» لخانة «$slot» يوم $day في $seasonName '
        'بطقس $weatherName في وقت $timeBucketName من '
        '${_arDigits(total)} اختيارات يدوية: إبقاء الهدف '
        '${_arDigits(keepTargetCountForRoomSlotDaySeasonWeatherTime(roomName, label, minute, weekday, season, weather, timeBucket))} '
        'مقابل استخدام المصدر '
        '${_arDigits(useSourceCountForRoomSlotDaySeasonWeatherTime(roomName, label, minute, weekday, season, weather, timeBucket))}';
    if (preferred == null) {
      return 'تعلّم الدمج $counts — تعادل في هذه الغرفة وهذه '
          'الخانة وهذا اليوم وهذا الموسم وهذا الطقس وهذا الوقت، فلا ميل '
          'بعد وتحسم القواعد المعلنة';
    }
    final String side = preferred == SukoonConflictResolutionV56.keepTarget
        ? 'إبقاء الهدف'
        : 'استخدام المصدر';
    return 'تعلّم الدمج $counts — يميل في «$roomName» لخانة '
        '«$slot» يوم $day في $seasonName بطقس $weatherName في وقت '
        '$timeBucketName إلى $side بثقة '
        '${_arDigits(confidencePermilleForRoomSlotDaySeasonWeatherTime(roomName, label, minute, weekday, season, weather, timeBucket))} '
        'بالألف';
  }

  /// Arabic explanation for [roomName] on [weekday]: each learned
  /// slot that day named separately, or honestly that this room
  /// has learned nothing that day and bucket yet (other days and
  /// buckets never leak in).
  String explanationArForRoomDaySeasonWeatherTime(
    String roomName,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final int day = sukoonNormalizeWeekdayV60(weekday);
    final List<(String, int)> slots = <(String, int)>[
      for (final (
            String room,
            String label,
            int minute,
            int d,
            SukoonSeasonV60 seasonOf,
            SukoonWeatherV60 weatherOf,
            SukoonTimeBucketV60 bucketOf,
          )
          in _sextupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket)
          (label, minute),
    ];
    if (slots.isEmpty) {
      return 'لم يتعلّم دمج غرفة «$roomName» يوم '
          '${sukoonWeekdayNameArV60(day)} في '
          '${sukoonSeasonNameArV60(season)} بطقس '
          '${sukoonWeatherNameArV60(weather)} في وقت '
          '${sukoonTimeBucketNameArV60(timeBucket)} بعد — كل خانة في '
          'ذلك اليوم والوقت تتعلّم من اختياراتك فيها وحدها';
    }
    return <String>[
      for (final (String label, int minute) in slots)
        explanationArForRoomSlotDaySeasonWeatherTime(
          roomName,
          label,
          minute,
          day,
          season,
          weather,
          timeBucket,
        ),
    ].join('؛ ');
  }

  /// Arabic overview naming every learned (room, slot, day, season, weather, bucket).
  String get explanationAr {
    if (_sextupleMeta.isEmpty) {
      return 'لم يتعلّم الدمج بعد في أي غرفة أو خانة أو يوم — '
          'كل سداسية تتعلّم من اختياراتك فيها وحدها';
    }
    return <String>[
      for (final (
            String room,
            String label,
            int minute,
            int day,
            SukoonSeasonV60 season,
            SukoonWeatherV60 weather,
            SukoonTimeBucketV60 timeBucket,
          )
          in _sextupleMeta.values)
        explanationArForRoomSlotDaySeasonWeatherTime(
          room,
          label,
          minute,
          day,
          season,
          weather,
          timeBucket,
        ),
    ].join('؛ ');
  }

  /// Forget one sextuple's choices; every other day, slot and room
  /// keeps theirs.
  void clearRoomSlotDaySeasonWeatherTime(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final String key = keyFor(
      roomName: roomName,
      label: label,
      minute: minute,
      weekday: weekday,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
    );
    _bySextuple.remove(key);
    _sextupleMeta.remove(key);
    final int day = sukoonNormalizeWeekdayV60(weekday);
    _history.removeWhere(
      (SukoonMergeChoiceRecordV60 r) =>
          r.roomName == roomName &&
          slotKeyFor(r.label, r.minute) == slotKeyFor(label, minute) &&
          r.weekday == day &&
          r.season == season &&
          r.weather == weather &&
          r.timeBucket == timeBucket,
    );
  }

  /// Forget [roomName]'s choices on [weekday] only (all its slots
  /// that day and bucket); other buckets, days and rooms keep theirs.
  void clearRoomDaySeasonWeatherTime(
    String roomName,
    int weekday,
    SukoonSeasonV60 season,
    SukoonWeatherV60 weather,
    SukoonTimeBucketV60 timeBucket,
  ) {
    final int day = sukoonNormalizeWeekdayV60(weekday);
    final List<String> keys = <String>[
      for (final MapEntry<
            String,
            (
              String,
              String,
              int,
              int,
              SukoonSeasonV60,
              SukoonWeatherV60,
              SukoonTimeBucketV60,
            )
          >
          e
          in _sextupleMeta.entries)
        if (e.value.$1 == roomName &&
            e.value.$4 == day &&
            e.value.$5 == season &&
            e.value.$6 == weather &&
            e.value.$7 == timeBucket)
          e.key,
    ];
    for (final String key in keys) {
      _bySextuple.remove(key);
      _sextupleMeta.remove(key);
    }
    _history.removeWhere(
      (SukoonMergeChoiceRecordV60 r) =>
          r.roomName == roomName &&
          r.weekday == day &&
          r.season == season &&
          r.weather == weather &&
          r.timeBucket == timeBucket,
    );
  }

  /// Forget [roomName]'s recorded choices (all slots, all days);
  /// other rooms keep theirs.
  void clearRoom(String roomName) {
    final List<String> keys = <String>[
      for (final MapEntry<
            String,
            (
              String,
              String,
              int,
              int,
              SukoonSeasonV60,
              SukoonWeatherV60,
              SukoonTimeBucketV60,
            )
          >
          e
          in _sextupleMeta.entries)
        if (e.value.$1 == roomName) e.key,
    ];
    for (final String key in keys) {
      _bySextuple.remove(key);
      _sextupleMeta.remove(key);
    }
    _history.removeWhere(
      (SukoonMergeChoiceRecordV60 r) => r.roomName == roomName,
    );
  }

  /// Forget every recorded choice in every sextuple.
  void clear() {
    _bySextuple.clear();
    _sextupleMeta.clear();
    _history.clear();
    _lastAtMinute = null;
  }
}

/// The result of [sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60]: the
/// merged schedule (inside [result]), one explained decision per
/// conflict, and how many conflicts the learned preference
/// decided ([learnedCount]).
class SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60 {
  const SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60({
    required this.result,
    required this.decisions,
    required this.learnedCount,
    this.roomName = '',
    this.weekday = DateTime.monday,
    this.season = SukoonSeasonV60.winter,
    this.weather = SukoonWeatherV60.clear,
    this.timeBucket = SukoonTimeBucketV60.morning,
  });

  /// Target room this merge (and its learning) belongs to.
  final String roomName;

  /// Weekday this merge belongs to, ١–٧ (Mon–Sun).
  final int weekday;

  /// Season this merge belongs to.
  final SukoonSeasonV60 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV60 weather;

  /// Time bucket this merge belongs to — history never crosses
  /// buckets either.
  final SukoonTimeBucketV60 timeBucket;

  /// Arabic weekday name, e.g. «السبت».
  String get weekdayName => sukoonWeekdayNameArV60(weekday);

  /// Arabic season name, e.g. «الصيف».
  String get seasonName => sukoonSeasonNameArV60(season);

  /// Arabic weather name, e.g. «ممطر».
  String get weatherName => sukoonWeatherNameArV60(weather);

  /// Arabic time-bucket name, e.g. «المساء».
  String get timeBucketName => sukoonTimeBucketNameArV60(timeBucket);

  /// The underlying merge: merged slots, conflicts, counts.
  final SukoonScheduleMergeConflictsResultV56 result;

  /// One decision per conflict, in conflict order: learned,
  /// manual, or auto-rule — each with its Arabic reason.
  final List<SukoonMergeAutoDecisionV56> decisions;

  /// Conflicts decided by the (room, slot, day, season, weather, bucket) learned
  /// preference (≥٦٠٠‰ in that same sextuple).
  final int learnedCount;

  /// Alias of `result.merged`.
  List<SukoonScheduleSlotV56> get merged => result.merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV56> get mergedSlots => result.merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV56> get slots => result.merged;

  /// Alias of `result.conflicts`.
  List<SukoonMergeConflictV56> get conflicts => result.conflicts;

  /// Conflicts decided by the announced auto rules.
  int get autoCount => decisions
      .where(
        (SukoonMergeAutoDecisionV56 d) =>
            d.rule != SukoonMergeAutoRuleV56.learnedPreference &&
            d.rule != SukoonMergeAutoRuleV56.manualChoice,
      )
      .length;

  /// Conflicts decided by an explicit manual resolution.
  int get manualCount => decisions
      .where(
        (SukoonMergeAutoDecisionV56 d) =>
            d.rule == SukoonMergeAutoRuleV56.manualChoice,
      )
      .length;

  /// Arabic one-liner for the surface, naming day, season,
  /// weather and time bucket.
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا يوم $weekdayName '
      'في $seasonName بطقس $weatherName في وقت $timeBucketName: '
      'تعلّم ${_arDigits(learnedCount)} · '
      'قواعد ${_arDigits(autoCount)} · '
      'يدوي ${_arDigits(manualCount)}';
}

/// Merge [source] into [target] for room [roomName] on [weekday]
/// (١–٧, Mon–Sun), letting [learner]'s PER (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET)
/// learned preference decide the conflicts it is confident about
/// in that same sextuple.
///
/// Per conflict, in order: an explicit entry in [resolutions]
/// (manual) always wins; else the learner's suggestion for
/// [roomName] AND that conflict's slot (label + minute) AND
/// [weekday], [season], [weather] and [timeBucket] applies when
/// its confidence in that same sextuple is
/// ≥٦٠٠‰ — reported as a
/// [SukoonMergeAutoRuleV56.learnedPreference] decision whose
/// written Arabic reason names all six — the room, the slot, the
/// day, the season, the weather and the time bucket — plus the
/// side, the confidence and that sextuple's counts; else the
/// announced auto [options] rules decide exactly as in
/// [sukoonScheduleMergeAutoV56]. Choices recorded for other
/// buckets, days, slots or rooms never influence this merge —
/// no fallback of any kind. Nothing is silently overwritten:
/// every conflict yields one explained decision. Pure with
/// respect to the learner — this function reads it, never records
/// into it (recording is the sheet's confirm step; cancelling the
/// sheet teaches nothing).
SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60({
  required List<SukoonScheduleSlotV56> target,
  required List<SukoonScheduleSlotV56> source,
  required SukoonMergeLearnerV60 learner,
  required String roomName,
  required int weekday,
  required SukoonSeasonV60 season,
  required SukoonWeatherV60 weather,
  required SukoonTimeBucketV60 timeBucket,
  SukoonMergeAutoOptionsV56 options = const SukoonMergeAutoOptionsV56(),
  Map<String, SukoonConflictResolutionV56> resolutions =
      const <String, SukoonConflictResolutionV56>{},
}) {
  final int day = sukoonNormalizeWeekdayV60(weekday);
  final String dayName = sukoonWeekdayNameArV60(day);
  final String seasonName = sukoonSeasonNameArV60(season);
  final String weatherName = sukoonWeatherNameArV60(weather);
  final String timeBucketName = sukoonTimeBucketNameArV60(timeBucket);
  final SukoonScheduleMergeConflictsResultV56 probe =
      sukoonScheduleMergeConflictsV56(
        source: source,
        target: target,
        roomName: roomName,
      );
  final Map<String, SukoonConflictResolutionV56> effective =
      <String, SukoonConflictResolutionV56>{...resolutions};
  final Map<String, SukoonMergeAutoDecisionV56> decided =
      <String, SukoonMergeAutoDecisionV56>{};
  int learnedCount = 0;
  for (final SukoonMergeConflictV56 c in probe.conflicts) {
    final SukoonConflictResolutionV56? manual =
        resolutions[c.key] ?? resolutions[c.label];
    if (manual != null) {
      decided[c.key] = SukoonMergeAutoDecisionV56(
        conflict: c.copyWith(resolution: manual),
        rule: SukoonMergeAutoRuleV56.manualChoice,
        reasonAr:
            'اختيارك اليدوي لهذا التعارض في غرفة «$roomName» '
            'لخانة «${c.label} ${c.target.timeLabel}» يوم $dayName في '
            '$seasonName بطقس $weatherName في وقت $timeBucketName',
        roomName: roomName,
      );
      continue;
    }
    final SukoonConflictResolutionV56? suggestion = learner.suggestResolution(
      roomName: roomName,
      conflict: c,
      weekday: day,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
    );
    final int confidence = learner.confidencePermilleFor(
      roomName: roomName,
      conflict: c,
      weekday: day,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
    );
    if (suggestion == null || confidence < 600) continue;
    effective[c.key] = suggestion;
    learnedCount++;
    final String side = suggestion == SukoonConflictResolutionV56.keepTarget
        ? 'إبقاء الهدف'
        : 'استخدام المصدر';
    decided[c.key] = SukoonMergeAutoDecisionV56(
      conflict: c.copyWith(resolution: suggestion),
      rule: SukoonMergeAutoRuleV56.learnedPreference,
      reasonAr:
          'تعلّم في غرفة «$roomName» لخانة '
          '«${c.label} ${c.target.timeLabel}» يوم $dayName في '
          '$seasonName بطقس $weatherName في وقت $timeBucketName من '
          'اختياراتك فيها ذلك اليوم والوقت: تميل إلى $side بثقة '
          '${_arDigits(confidence)} بالألف '
          '(${_arDigits(learner.keepTargetCountForRoomSlotDaySeasonWeatherTime(roomName, c.label, c.minute, day, season, weather, timeBucket))} '
          'إبقاء مقابل '
          '${_arDigits(learner.useSourceCountForRoomSlotDaySeasonWeatherTime(roomName, c.label, c.minute, day, season, weather, timeBucket))} '
          'استخدام في هذه الغرفة وهذه الخانة وهذا اليوم وهذا الموسم '
          'وهذا الطقس وهذا الوقت)',
      roomName: roomName,
    );
  }
  final SukoonScheduleMergeAutoResultV56 auto = sukoonScheduleMergeAutoV56(
    source: source,
    target: target,
    options: options,
    resolutions: effective,
    roomName: roomName,
  );
  for (final SukoonMergeAutoDecisionV56 d in auto.decisions) {
    decided[d.conflict.key] = d;
  }
  return SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60(
    result: auto.result,
    decisions: List<SukoonMergeAutoDecisionV56>.unmodifiable(
      <SukoonMergeAutoDecisionV56>[
        for (final SukoonMergeConflictV56 c in probe.conflicts)
          if (decided[c.key] != null) decided[c.key]!,
      ],
    ),
    learnedCount: learnedCount,
    roomName: roomName,
    weekday: day,
    season: season,
    weather: weather,
    timeBucket: timeBucket,
  );
}

/// Room schedule merge that learns PER (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET) from
/// manual choices.
///
/// Solid calm surface naming the target [roomName] and [weekday]:
/// what the learner has learned in this room that day, slot by
/// slot ([SukoonMergeLearnerV60.explanationArForRoomDaySeasonWeatherTime]),
/// conflict / addition / learned counts for this merge, and
/// «مراجعة الدمج والتعلّم» opening the sheet. The sheet lists
/// every conflict (target line vs source line) pre-decided by
/// that sextuple's learned preference (≥٦٠٠‰, reason naming the
/// room, the slot and the day) or the announced auto rules —
/// each with its Arabic reason — and per-conflict choice chips
/// «إبقاء الهدف» / «استخدام المصدر» (≥٤٨px, keyboard-focusable,
/// semantics selected) to override; manual always wins.
/// «تأكيد الدمج» records ONLY the chips the user actually
/// touched into [learner] under [roomName], that slot and
/// [weekday] (defaults never teach — no self-reinforcing loop),
/// applies through [onApply] exactly once; «إلغاء» discards and
/// nothing fires or is learned.
class SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60
    extends StatefulWidget {
  const SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60({
    super.key,
    required this.target,
    required this.source,
    required this.learner,
    required this.roomName,
    required this.weekday,
    required this.season,
    required this.weather,
    required this.timeBucket,
    required this.onApply,
    this.sourceRoomName,
    this.dark = false,
  });

  /// Target room slots (kept unless a conflict resolves away).
  final List<SukoonScheduleSlotV56> target;

  /// Source room slots being merged in.
  final List<SukoonScheduleSlotV56> source;

  /// The per (room, slot, weekday, season, weather, time bucket)
  /// learner: read for this
  /// sextuple's suggestions, written on confirm with the user's
  /// explicit chip choices only, under [roomName], that slot,
  /// [weekday], [season], [weather] and [timeBucket].
  final SukoonMergeLearnerV60 learner;

  /// Target room name — learning, confidence and reasons are
  /// scoped to this room, each slot, [weekday], [season],
  /// [weather] and [timeBucket] alone.
  final String roomName;

  /// Weekday this merge belongs to, ١–٧ (Mon–Sun, wrapped).
  final int weekday;
  final SukoonSeasonV60 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV60 weather;

  /// Time bucket this merge belongs to — learning, confidence and
  /// reasons are scoped to this bucket alone (derive it with
  /// [sukoonTimeBucketForMinuteV60]).
  final SukoonTimeBucketV60 timeBucket;

  /// Optional source room name, shown on the surface when given.
  final String? sourceRoomName;

  /// Fires once per confirmed merge with the full learn result
  /// (merged slots inside `result`, explained decisions,
  /// learnedCount, weekday).
  final ValueChanged<
    SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
  >
  onApply;
  final bool dark;

  @override
  State<SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60>
  createState() =>
      _SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60State();
}

class _SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60State
    extends
        State<SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60> {
  SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60?
  _lastApplied;

  int get _day => sukoonNormalizeWeekdayV60(widget.weekday);
  String get _dayName => sukoonWeekdayNameArV60(_day);

  SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
  get _preview => sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
    target: widget.target,
    source: widget.source,
    learner: widget.learner,
    roomName: widget.roomName,
    weekday: _day,
    season: widget.season,
    weather: widget.weather,
    timeBucket: widget.timeBucket,
  );

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60?
    result =
        await showModalBottomSheet<
          SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
        >(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0x00000000),
          builder: (BuildContext sheetContext) => _MergeLearnDaySheetBody(
            target: widget.target,
            source: widget.source,
            learner: widget.learner,
            roomName: widget.roomName,
            weekday: _day,
            season: widget.season,
            weather: widget.weather,
            timeBucket: widget.timeBucket,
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
    final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
    preview = _preview;
    final String summary =
        'يوم $_dayName في ${sukoonSeasonNameArV60(widget.season)} '
        'بطقس ${sukoonWeatherNameArV60(widget.weather)} في وقت '
        '${sukoonTimeBucketNameArV60(widget.timeBucket)} · تعارضات '
        '${_arDigits(preview.conflicts.length)} · '
        'يُضاف ${_arDigits(preview.result.addedCount)} · '
        'سيحسم التعلّم ${_arDigits(preview.learnedCount)}';

    return Container(
      key: const ValueKey<String>('room-schedule-merge-learn-day-v60'),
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
                  widget.sourceRoomName == null
                      ? 'دمج جدول غرفة «${widget.roomName}» يوم $_dayName '
                            'بتعلّم اختياراتك لكل خانة فيه'
                      : 'دمج جدول «${widget.sourceRoomName}» في غرفة '
                            '«${widget.roomName}» يوم $_dayName بتعلّم '
                            'اختياراتك لكل خانة فيه',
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
            label: widget.learner.explanationArForRoomDaySeasonWeatherTime(
              widget.roomName,
              _day,
              widget.season,
              widget.weather,
              widget.timeBucket,
            ),
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'merge-learn-day-surface-explanation-v60',
                ),
                widget.learner.explanationArForRoomDaySeasonWeatherTime(
                  widget.roomName,
                  _day,
                  widget.season,
                  widget.weather,
                  widget.timeBucket,
                ),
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
                key: const ValueKey<String>('merge-learn-day-summary-v60'),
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
            buttonKey: const ValueKey<String>('merge-learn-day-open-v60'),
            label: 'مراجعة الدمج والتعلّم ليوم $_dayName',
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
                  'طُبّق الدمج يوم $_dayName: أُضيف '
                  '${_arDigits(_lastApplied!.result.addedCount)} '
                  'وتغيّر ${_arDigits(_lastApplied!.result.changedCount)}، '
                  '${_lastApplied!.summaryAr}',
              child: ExcludeSemantics(
                child: Text(
                  key: const ValueKey<String>('merge-learn-day-applied-v60'),
                  'طُبّق الدمج يوم $_dayName: أُضيف '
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

/// Sheet body: learned explanation for this (room, day),
/// per-conflict reasons + choice chips, confirm records touched
/// chips under (room, slot, weekday, season, weather, time bucket, time bucket) and applies, cancel
/// discards and teaches nothing. Returns the learn result, or
/// null on cancel.
class _MergeLearnDaySheetBody extends StatefulWidget {
  const _MergeLearnDaySheetBody({
    required this.target,
    required this.source,
    required this.learner,
    required this.roomName,
    required this.weekday,
    required this.season,
    required this.weather,
    required this.timeBucket,
    required this.dark,
  });

  final List<SukoonScheduleSlotV56> target;
  final List<SukoonScheduleSlotV56> source;
  final SukoonMergeLearnerV60 learner;
  final String roomName;
  final int weekday;
  final SukoonSeasonV60 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV60 weather;
  final SukoonTimeBucketV60 timeBucket;
  final bool dark;

  @override
  State<_MergeLearnDaySheetBody> createState() =>
      _MergeLearnDaySheetBodyState();
}

class _MergeLearnDaySheetBodyState extends State<_MergeLearnDaySheetBody> {
  late final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60
  _preview = sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeV60(
    target: widget.target,
    source: widget.source,
    learner: widget.learner,
    roomName: widget.roomName,
    weekday: widget.weekday,
    season: widget.season,
    weather: widget.weather,
    timeBucket: widget.timeBucket,
  );
  late final Map<String, SukoonConflictResolutionV56> _resolutions =
      <String, SukoonConflictResolutionV56>{
        for (final SukoonMergeAutoDecisionV56 d in _preview.decisions)
          d.conflict.key: d.conflict.resolution,
      };
  final Set<String> _touched = <String>{};

  String get _dayName => sukoonWeekdayNameArV60(widget.weekday);

  SukoonMergeAutoDecisionV56? _decisionFor(SukoonMergeConflictV56 conflict) {
    for (final SukoonMergeAutoDecisionV56 d in _preview.decisions) {
      if (d.conflict.key == conflict.key) return d;
    }
    return null;
  }

  void _choose(SukoonMergeConflictV56 conflict, SukoonConflictResolutionV56 r) {
    // Even re-tapping the pre-decided side is an explicit manual
    // choice and is recorded on confirm — under this day and bucket only.
    setState(() {
      _resolutions[conflict.key] = r;
      _touched.add(conflict.key);
    });
    HapticFeedback.selectionClick();
  }

  void _confirm() {
    for (final SukoonMergeConflictV56 conflict in _preview.conflicts) {
      if (!_touched.contains(conflict.key)) continue;
      widget.learner.recordManualChoice(
        roomName: widget.roomName,
        label: conflict.label,
        minute: conflict.minute,
        weekday: widget.weekday,
        season: widget.season,
        weather: widget.weather,
        timeBucket: widget.timeBucket,
        resolution: _resolutions[conflict.key]!,
      );
    }
    // Untouched conflicts keep their preview decision (learned or
    // auto) — defaults are not manual choices; touched ones are
    // reported as the manual choice they were.
    final SukoonScheduleMergeConflictsResultV56 result =
        sukoonScheduleMergeConflictsV56(
          source: widget.source,
          target: widget.target,
          resolutions: _resolutions,
          roomName: widget.roomName,
        );
    final List<SukoonMergeAutoDecisionV56> decisions =
        <SukoonMergeAutoDecisionV56>[
          for (final SukoonMergeConflictV56 conflict in _preview.conflicts)
            if (_touched.contains(conflict.key))
              SukoonMergeAutoDecisionV56(
                conflict: conflict.copyWith(
                  resolution: _resolutions[conflict.key],
                ),
                rule: SukoonMergeAutoRuleV56.manualChoice,
                reasonAr:
                    'اختيارك اليدوي — سُجّل الآن ليتعلّم دمج غرفة '
                    '«${widget.roomName}» لخانة '
                    '«${conflict.label} ${conflict.target.timeLabel}» '
                    'يوم $_dayName في '
                    '${sukoonSeasonNameArV60(widget.season)} بطقس '
                    '${sukoonWeatherNameArV60(widget.weather)} في وقت '
                    '${sukoonTimeBucketNameArV60(widget.timeBucket)} ميلك '
                    'فيها ذلك اليوم والوقت وحدهما',
                roomName: widget.roomName,
              )
            else
              _decisionFor(conflict)!,
        ];
    Navigator.of(context).pop(
      SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimeResultV60(
        result: result,
        decisions: List<SukoonMergeAutoDecisionV56>.unmodifiable(decisions),
        learnedCount: decisions
            .where(
              (SukoonMergeAutoDecisionV56 d) =>
                  d.rule == SukoonMergeAutoRuleV56.learnedPreference,
            )
            .length,
        roomName: widget.roomName,
        weekday: widget.weekday,
        season: widget.season,
        weather: widget.weather,
        timeBucket: widget.timeBucket,
      ),
    );
  }

  Widget _choiceChip(
    SukoonV28Palette p, {
    required int index,
    required SukoonMergeConflictV56 conflict,
    required SukoonConflictResolutionV56 resolution,
    required String label,
  }) {
    final bool selected = _resolutions[conflict.key] == resolution;
    return Expanded(
      child: _SeedButton(
        buttonKey: ValueKey<String>(
          'merge-learn-day-chip-v60-$index-'
          '${resolution == SukoonConflictResolutionV56.keepTarget ? 'keep' : 'source'}',
        ),
        label: label,
        semanticLabel:
            '$label لخانة ${conflict.label} ${conflict.target.timeLabel} '
            'في غرفة ${widget.roomName} يوم $_dayName'
            '${selected ? '، محدد' : ''}',
        background: selected ? p.buttonBackground : p.surface,
        foreground: selected ? p.buttonForeground : p.muted,
        borderColor: selected ? p.buttonBackground : p.hairline,
        selected: selected,
        dark: widget.dark,
        onTap: () => _choose(conflict, resolution),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final String summary =
        'يوم $_dayName في ${sukoonSeasonNameArV60(widget.season)} '
        'بطقس ${sukoonWeatherNameArV60(widget.weather)} في وقت '
        '${sukoonTimeBucketNameArV60(widget.timeBucket)} · تعارضات '
        '${_arDigits(_preview.conflicts.length)} · '
        'يُضاف ${_arDigits(_preview.result.addedCount)} · '
        'حسمه التعلّم ${_arDigits(_preview.learnedCount)}';
    return _sheetShell(
      bodyKey: const ValueKey<String>('merge-learn-day-sheet-v60'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'دمج غرفة «${widget.roomName}» يوم $_dayName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SukoonTypeScaleV26.title(p.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          label: widget.learner.explanationArForRoomDaySeasonWeatherTime(
            widget.roomName,
            widget.weekday,
            widget.season,
            widget.weather,
            widget.timeBucket,
          ),
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('merge-learn-day-explanation-v60'),
              widget.learner.explanationArForRoomDaySeasonWeatherTime(
                widget.roomName,
                widget.weekday,
                widget.season,
                widget.weather,
                widget.timeBucket,
              ),
              maxLines: 4,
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
              key: const ValueKey<String>('merge-learn-day-sheet-summary-v60'),
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (_preview.conflicts.isEmpty)
          Text(
            key: const ValueKey<String>('merge-learn-day-none-v60'),
            'لا تعارضات يوم $_dayName — يُضاف '
            '${_arDigits(_preview.result.addedCount)} فقط',
            style: SukoonTypeScaleV26.body(p.ink)
                .copyWith(fontWeight: FontWeight.w700, height: 1.8),
          )
        else
          for (int i = 0; i < _preview.conflicts.length; i++) ...<Widget>[
            if (i > 0) ...<Widget>[
              const SizedBox(height: 10),
              Container(height: 1, color: p.hairline),
              const SizedBox(height: 10),
            ],
            Text(
              key: ValueKey<String>('merge-learn-day-title-v60-$i'),
              'خانة ${_preview.conflicts[i].label} '
              '${_preview.conflicts[i].target.timeLabel} — يوم $_dayName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.ink)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
            const SizedBox(height: 4),
            Text(
              key: ValueKey<String>('merge-learn-day-target-v60-$i'),
              'الهدف: ${_preview.conflicts[i].target.line}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted),
            ),
            Text(
              key: ValueKey<String>('merge-learn-day-source-v60-$i'),
              'المصدر: ${_preview.conflicts[i].source.line}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted),
            ),
            if (_decisionFor(_preview.conflicts[i]) != null) ...<Widget>[
              const SizedBox(height: 4),
              Semantics(
                liveRegion: true,
                label: _decisionFor(_preview.conflicts[i])!.reasonAr,
                child: ExcludeSemantics(
                  child: Text(
                    key: ValueKey<String>('merge-learn-day-reason-v60-$i'),
                    _decisionFor(_preview.conflicts[i])!.reasonAr,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.caption(p.accent)
                        .copyWith(fontWeight: FontWeight.w700, height: 1.8),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                _choiceChip(
                  p,
                  index: i,
                  conflict: _preview.conflicts[i],
                  resolution: SukoonConflictResolutionV56.keepTarget,
                  label: 'إبقاء الهدف',
                ),
                const SizedBox(width: 10),
                _choiceChip(
                  p,
                  index: i,
                  conflict: _preview.conflicts[i],
                  resolution: SukoonConflictResolutionV56.useSource,
                  label: 'استخدام المصدر',
                ),
              ],
            ),
          ],
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: _SeedButton(
                buttonKey: const ValueKey<String>('merge-learn-day-cancel-v60'),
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
                buttonKey: const ValueKey<String>(
                  'merge-learn-day-confirm-v60',
                ),
                label: 'تأكيد الدمج',
                semanticLabel:
                    'تأكيد دمج غرفة ${widget.roomName} يوم $_dayName '
                    'وتسجيل اختياراتك اليدوية لهذا اليوم وحده',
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
// 4. Undo island — thirteen stages, always-visible counter naming the stage
// ---------------------------------------------------------------------------

/// Compact stage thresholds for [SukoonUndoSwipePreview13V60]:
/// one stage per ٣٠px of drag, thirteen stages by ٣٩٠px — tighter
/// than gen-20's ٣٣px steps so thirteen stages fit a phone swipe.
const List<double> sukoonUndoStageThresholdsV60 = <double>[
  30,
  60,
  90,
  120,
  150,
  180,
  210,
  240,
  270,
  300,
  330,
  360,
  390,
];

/// Arabic ordinal stage names, index = stage count ٠–١٣:
/// «لا مرحلة»، «الأولى» … «العاشرة» … «الثالثة عشرة».
const List<String> sukoonUndoStageOrdinalNamesArV60 = <String>[
  'لا مرحلة',
  'الأولى',
  'الثانية',
  'الثالثة',
  'الرابعة',
  'الخامسة',
  'السادسة',
  'السابعة',
  'الثامنة',
  'التاسعة',
  'العاشرة',
  'الحادية عشرة',
  'الثانية عشرة',
  'الثالثة عشرة',
];

/// Steps previewed at drag distance [absDx] with [available]
/// steps existing: approaching the first threshold previews one
/// (so the finger sees what is coming), past it the count is the
/// number of compact thresholds passed, capped by thirteen and by
/// what actually exists. Pure — the island commits exactly this
/// count on release.
int sukoonUndoPreviewStepsV60({required double absDx, required int available}) {
  if (available <= 0) return 0;
  int wanted = 1;
  for (final double threshold in sukoonUndoStageThresholdsV60) {
    if (absDx > threshold) wanted++;
  }
  if (wanted > 1) wanted--;
  return math.min(math.min(wanted, 13), available);
}

/// Arabic name of the current [stage] (٠–١٣) for the counter
/// chip: the abbreviated [actionLabel] of the deepest previewed
/// stage when given («حذف»), else its ordinal («الثالثة»); stage
/// ٠ is «جاهز». Pure.
String sukoonUndoStageNameV60(int stage, {String? actionLabel}) {
  final int clamped = stage.clamp(0, 13);
  if (clamped == 0) return 'جاهز';
  final String label = (actionLabel ?? '').trim();
  if (label.isNotEmpty) return sukoonAbbreviateActionLabelV56(label);
  return sukoonUndoStageOrdinalNamesArV60[clamped];
}

/// Counter chip text naming the current stage inside itself:
/// «٠/١٣ · جاهز» at rest, «٣/١٣ · حذف» while previewing three
/// stages whose deepest is a delete, «١٣/١٣ · فتح» at the
/// cap. Pure.
String sukoonUndoCounterTextV60({required int stage, String? actionLabel}) {
  final int clamped = stage.clamp(0, 13);
  return '${_arDigits(clamped)}/١٣ · '
      '${sukoonUndoStageNameV60(clamped, actionLabel: actionLabel)}';
}

/// The undo island that previews one to THIRTEEN stages before
/// committing, with an always-visible counter that names the
/// current stage.
///
/// Swipe toward the reading end to preview undo stages, the
/// reverse swipe previews redo: compact thresholds
/// ٣٠ / ٦٠ / ٩٠ / ١٢٠ / ١٥٠ / ١٨٠ / ٢١٠ / ٢٤٠ / ٢٧٠ / ٣٠٠ / ٣٣٠ / ٣٦٠ / ٣٩٠px
/// grow the preview one stage at a time (abbreviated action
/// names, capped by what exists), releasing past ٣٠px commits
/// EXACTLY the previewed count through [onUndoSteps] /
/// [onRedoSteps], releasing short of it cancels. The counter
/// chip is always visible — «٠/١٣ · جاهز» at rest — and names
/// the current stage inside itself («٣/١٣ · حذف»), updating live
/// during the drag, with semantics «المرحلة ٣ من ١٣: حذف». The
/// visual offset is clamped ([maxOffsetPx]) so a ٤٠٠px+ swipe
/// never pushes the ٩٢٪ island into clipping. RTL and LTR both
/// honoured; keyboard arrows commit one step each way; the
/// تراجع / إعادة buttons are ≥٤٨px targets.
class SukoonUndoSwipePreview13V60 extends StatefulWidget {
  const SukoonUndoSwipePreview13V60({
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

  /// Past this drag distance, releasing commits one previewed stage.
  static const double commitThreshold = 30;

  /// All thirteen compact stage thresholds, in order (٣٠px steps).
  static const List<double> stageThresholds = sukoonUndoStageThresholdsV60;

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  /// Visual offset cap in px: the island never translates further,
  /// so a ٤٠٠px+ swipe cannot push it into clipping.
  static const double maxOffsetPx = 256 * 0.08;

  @override
  State<SukoonUndoSwipePreview13V60> createState() =>
      _SukoonUndoSwipePreview13V60State();
}

class _SukoonUndoSwipePreview13V60State
    extends State<SukoonUndoSwipePreview13V60> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview13V60');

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
    // Measured drag may run past the thirteen-stage threshold; the
    // VISUAL offset is capped separately in build.
    return (global.dx - start.dx).clamp(-640, 640);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    // The previewed count is computed BEFORE resetting the drag,
    // so release commits exactly what the counter was showing.
    final bool towardEnd = rtl ? dx < 0 : dx > 0;
    final int steps = sukoonUndoPreviewStepsV60(
      absDx: dx.abs(),
      available: towardEnd ? _undoTargets.length : _redoTargets.length,
    );
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview13V60.commitThreshold) return;
    _commit(undo: towardEnd, steps: steps);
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

  /// Compact preview: verb + count + ABBREVIATED names joined
  /// «، », so all thirteen stages fit the island without clipping.
  String _previewText(bool towardEnd, int steps) {
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? _undoTargets
        : _redoTargets;
    if (targets.isEmpty) {
      return towardEnd ? 'لا إجراء للتراجع' : 'لا إجراء للإعادة';
    }
    final String names = <String>[
      for (int i = 0; i < steps && i < targets.length; i++)
        sukoonAbbreviateActionLabelV56(targets[i].label),
    ].join('، ');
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

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 13
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 13).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview13V60.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview13V60.commitThreshold;
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? undoTargets
        : redoTargets;
    final int steps = sukoonUndoPreviewStepsV60(
      absDx: _dragDx.abs(),
      available: targets.length,
    );
    final String previewText = showPreview
        ? _previewText(towardEnd, steps)
        : '';
    final String previewHint = !showPreview
        ? ''
        : (pastThreshold ? 'اترك للتأكيد' : 'اسحب أكثر للتأكيد');
    // Always-visible counter chip naming the current stage:
    // «٠/١٣ · جاهز» at rest, «٣/١٣ · حذف» mid-drag — the name is
    // the deepest previewed stage's action.
    final int counterStage = showPreview ? steps : 0;
    final String? counterAction = counterStage > 0 && targets.isNotEmpty
        ? targets[math.min(counterStage, targets.length) - 1].label
        : null;
    final String counterText = sukoonUndoCounterTextV60(
      stage: counterStage,
      actionLabel: counterAction,
    );
    final String counterSemantics =
        'المرحلة ${_arDigits(counterStage)} من ١٣: '
        '${sukoonUndoStageNameV60(counterStage, actionLabel: counterAction)}';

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
              '${showPreview ? '، $previewText، $counterSemantics، '
                        '$previewHint' : '، $counterSemantics'}',
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: GestureDetector(
              key: const ValueKey<String>('undo-swipe-preview13-v60'),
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
                // Offset clamped: a thirteen-stage swipe never pushes the
                // ٩٢٪ island into clipping.
                offset: Offset(
                  (_dragDx.clamp(-256, 256) * 0.08).clamp(
                    -SukoonUndoSwipePreview13V60.maxOffsetPx,
                    SukoonUndoSwipePreview13V60.maxOffsetPx,
                  ),
                  0,
                ),
                child: Container(
                  key: const ValueKey<String>('undo-swipe13-island-v60'),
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
                                    'undo-swipe13-headline-v60',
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
                                    'undo-swipe13-subline-v60',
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
                          const SizedBox(width: 10),
                          Semantics(
                            liveRegion: true,
                            label: counterSemantics,
                            child: ExcludeSemantics(
                              child: Container(
                                key: const ValueKey<String>(
                                  'undo-swipe13-counter-v60',
                                ),
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                alignment: Alignment.center,
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  10,
                                  4,
                                  10,
                                  4,
                                ),
                                decoration: BoxDecoration(
                                  color: showPreview && pastThreshold
                                      ? previewFill
                                      : quietButton,
                                  borderRadius: _petal(12),
                                  border: Border.all(
                                    color: showPreview && pastThreshold
                                        ? p.seed
                                        : quietBorder,
                                  ),
                                ),
                                child: Text(
                                  key: const ValueKey<String>(
                                    'undo-swipe13-counter-text-v60',
                                  ),
                                  counterText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: SukoonTypeScaleV26.body(p.onIsland)
                                      .copyWith(
                                        fontWeight: FontWeight.w800,
                                        height: 1.5,
                                      ),
                                ),
                              ),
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
                                      'undo-swipe13-row-v60-$i',
                                    ),
                                    sukoonAbbreviateActionLabelV56(
                                      mini[i].label,
                                    ),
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
                      // Mini stage dots: thirteen seeds, filled to the
                      // previewed stage — a glanceable depth gauge.
                      ExcludeSemantics(
                        child: Row(
                          key: const ValueKey<String>(
                            'undo-swipe13-mini-dots-v60',
                          ),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            for (int i = 1; i <= 13; i++) ...<Widget>[
                              if (i > 1) const SizedBox(width: 5),
                              SukoonSeedMarkV26(
                                size: i == counterStage ? 10 : 6,
                                color: i <= counterStage
                                    ? p.seed
                                    : mutedOnIsland,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (showPreview)
                        Container(
                          key: const ValueKey<String>(
                            'undo-swipe13-preview-strip-v60',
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
                                    'undo-swipe13-preview-text-v60',
                                  ),
                                  previewText,
                                  maxLines: 3,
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
                                  'undo-swipe13-preview-hint-v60',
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
                          'اسحب للمعاينة — أبعد لثلاث عشرة مرحلة',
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
                                'undo-swipe13-undo-v60',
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
                                'undo-swipe13-redo-v60',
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
// Audit — the gen-21 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v60 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the eleven-room island, the
/// undo island and the two sheets are the functional-glass
/// surfaces), one sage accent (gold seed is a micro shape), every
/// state present, smallest target 48, body line-height 1.8.
/// [passes] is the ship gate (audit ≤ ٥/٣٠).
abstract final class SukoonControlAuditV60 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'جزيرة انتقال حي لإحدى عشرة غرفة في صفين متوازنين (ست وخمس خلايا)',
    'نطاق مقارنة أربع فترات بتصدير حزمة عشرة ملفات مع حوكمة عربية ومانيفست',
    'دمج جدول غرف يتعلّم لكل غرفة وخانة ويوم وموسم وطقس ووقت على حدة ويفسّر قراره بأسمائها الستة',
    'جزيرة تراجع بمعاينة مدمجة حتى ثلاث عشرة مرحلة وعدّاد ظاهر يسمّي المرحلة',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المعيشة: صباح ← عمل · ٢٣٫٠° — الغرف الإحدى عشرة تنتقل الآن معًا',
      'تم تصدير الحزمة: README.md + CHANGELOG.md + CONTRIBUTING.md + '
          'SECURITY.md + CODE_OF_CONDUCT.md + SUPPORT.md + '
          'GOVERNANCE.md + data.csv + report.md + manifest.json',
      'تعلّم في غرفة «النوم» لخانة «صباحًا ٧:٠٠» يوم السبت في الصيف '
          'بطقس حار في وقت الصباح: تميل إلى إبقاء الهدف بثقة ٨٠٠ بالألف',
      'التراجع ١٣ خطوة (١٣/١٣ · فتح): حفظ، تصدير، أرشفة، ضغط، '
          'تسمية، حذف، نقل، إنشاء، إعدادات، حرارة، فتح، بدء، إغلاق',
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

  /// Live audit verdict for the gen-21 controls composition.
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
