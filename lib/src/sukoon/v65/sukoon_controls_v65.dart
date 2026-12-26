// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v65 — controls, generation twenty-six.
///
/// Each editor grows one dimension again: the live scene island now
/// carries SIXTEEN rooms in a ٨+٨ two-row grid
/// ([sukoonSixteenRoomTransitionV65] / [sukoonSixteenRoomSummaryV65]
/// compute every room's progress / current temperature /
/// in-transition state at one minute; each cell is a ≥٤٨px tap
/// target at phone widths with abbreviated name, temperature,
/// percent and its own sage progress bar, and tapping a cell names
/// that room IN FULL in the island's selected line); the
/// four-period range compare exports a self-describing FIFTEEN-file
/// BUNDLE — Arabic `README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`,
/// `SECURITY.md`, `CODE_OF_CONDUCT.md`, `SUPPORT.md`,
/// `GOVERNANCE.md`, the commented `FUNDING.yml` funding template,
/// the commented `CITATION.cff` citation template, the
/// `AUTHORS.md` authors template, a `NOTICE.md`
/// attribution / third-party notices template (Arabic guidance,
/// attribution and third-party license lines commented out with
/// clearly-marked placeholders — NO invented names or licenses —
/// and the honest note that the FNV-1a fingerprint is an
/// integrity tag, not a signature) and now a `THIRD_PARTY.md`
/// third-party components template (Arabic guidance, component /
/// version / license lines commented out — NO invented components
/// or licenses), plus `data.csv`, `report.md`
/// and `manifest.json` whose FNV-1a fingerprints cover THIRD_PARTY.md
/// too ([sukoonCompareBundleThirdPartyV65], deterministic: no
/// timestamp, no randomness; [sukoonVerifyBundleManifestV65]
/// catches a tampered or missing THIRD_PARTY.md exactly like any
/// other file) through one
/// host-adapter callback, the library itself writing no files; the
/// room schedule merge LEARNS PER (ROOM, SLOT, WEEKDAY, SEASON,
/// WEATHER, TIME BUCKET, PRESENCE, LIGHTING, ACTIVITY, MOOD, ENERGY)
/// ([SukoonMergeLearnerV65] /
/// [sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65]:
/// separate confidence and history for each (room, slot = label +
/// minute, weekday, season, weather, time bucket — dawn / morning
/// / noon / afternoon / evening / night — presence — home / away /
/// guests / sleeping — lighting — daylight / warm / dim / dark /
/// bright — activity — rest / work / exercise / cooking /
/// reading / gaming — and mood — calm / focused / tired /
/// joyful / stressed, see [SukoonMoodV65]) and energy — low /
/// steady / high / peak, see [SukoonEnergyV65]) undecuple, fully
/// isolated — no fallback across energy, mood, activity, lighting, presence,
/// time bucket, weather, season, day, slot or room (stressed
/// never inherits calm, low energy never inherits peak) — a learned preference at ≥٦٠٠‰ confidence in
/// that same undecuple decides with a written Arabic reason naming
/// all eleven, manual choices always win, cancelling teaches
/// nothing, otherwise the announced auto rules decide) with a
/// choice sheet before anything is applied; and the undo island
/// previews one to EIGHTEEN stages on compact ٢٤px thresholds with
/// a counter chip that is ALWAYS visible («٠/١٨» … «١٨/١٨»),
/// eighteen mini stage seed-dots filled to the previewed depth,
/// and itself NAMES the current stage («٣/١٨ · حذف» — the deepest
/// previewed stage inside the counter), committing exactly the
/// previewed count, redo the reverse swipe, RTL/LTR and keyboard
/// honoured, the visual offset clamped so the island never clips.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV65] re-verifies the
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

/// Version stamp for v65 controls (generation twenty-six).
const String sukoonControlsV65Version = '65.0.0';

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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV65');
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
/// SUPPORT / GOVERNANCE / FUNDING / CITATION / manifest).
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
// 1. Sixteen-room live scene island — sixteen rooms, balanced 8 + 8
// ---------------------------------------------------------------------------

/// Balanced row sizes for the sixteen-room island grid: sixteen
/// rooms are exactly ٨ + ٨ (never a ragged last row), fewer rooms
/// split over two balanced rows (١٤ → ٨+٨، ١٣ → ٧+٦، ١٢ → ٦+٦،
/// ١١ → ٦+٥، ٩ → ٥+٤), eight or fewer sit in one row, more than
/// sixteen spread over balanced rows of at most eight
/// (٢٤ → ٨+٨+٨).
/// Pure.
List<int> sukoonSixteenRoomRowSizesV65(int roomCount) {
  if (roomCount <= 0) return const <int>[];
  if (roomCount <= 8) return <int>[roomCount];
  if (roomCount <= 16) {
    final int first = (roomCount + 1) ~/ 2;
    return <int>[first, roomCount - first];
  }
  final int rowCount = (roomCount + 7) ~/ 8;
  final int base = roomCount ~/ rowCount;
  final int extra = roomCount % rowCount;
  return <int>[
    for (int row = 0; row < rowCount; row++) base + (row < extra ? 1 : 0),
  ];
}

/// All rooms' live transition state at one minute, from
/// [sukoonSixteenRoomTransitionV65] — normally sixteen rooms laid out
/// ٨ + ٨, but the computation is honest for any count. Room and
/// per-room state types are the v56 ones
/// ([SukoonRoomSceneV56] / [SukoonRoomTransitionStateV56]).
class SukoonSixteenRoomTransitionV65 {
  const SukoonSixteenRoomTransitionV65({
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

  /// Balanced row sizes for the island grid (١٦ → [٨، ٨]).
  List<int> get rowSizes => sukoonSixteenRoomRowSizesV65(states.length);

  /// The states grouped into island rows (sixteen rooms: two rows
  /// of eight and eight, in input order).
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
      return states.length == 16
          ? 'الغرف الست عشرة تنتقل الآن معًا'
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
      other is SukoonSixteenRoomTransitionV65 &&
      other.nowMinute == nowMinute &&
      _listEq(other.states, states);

  @override
  int get hashCode => Object.hash(nowMinute, Object.hashAll(states));

  @override
  String toString() =>
      'SukoonSixteenRoomTransitionV65(now: $nowMinute, '
      'transitioning: $transitioningCount/${states.length}, '
      'rows: $rowSizes, allTogether: $allTogether)';
}

/// The simultaneous live state of [rooms] at [nowMinute] (minute of
/// day, wrapped into ٠–١٤٣٩) — the v56 ramp math, sixteen-room
/// framing: each room ramps linearly from `fromTemp` to `toTemp`
/// over `[startMinute, startMinute + durationMinutes)`, midnight
/// wrap honoured, duration ≤ ٠ an instant switch. Pure: same
/// input, same result.
SukoonSixteenRoomTransitionV65 sukoonSixteenRoomTransitionV65({
  required List<SukoonRoomSceneV56> rooms,
  required int nowMinute,
}) {
  final SukoonSevenRoomTransitionV56 base = sukoonSevenRoomTransitionV56(
    rooms: rooms,
    nowMinute: nowMinute,
  );
  return SukoonSixteenRoomTransitionV65(
    states: base.states,
    nowMinute: base.nowMinute,
  );
}

/// Arabic one-line summary of the sixteen rooms at [nowMinute]:
/// «الغرف الست عشرة تنتقل الآن معًا» / some named / none pending or
/// done. Pure helper over [sukoonSixteenRoomTransitionV65].
String sukoonSixteenRoomSummaryV65({
  required List<SukoonRoomSceneV56> rooms,
  required int nowMinute,
}) =>
    sukoonSixteenRoomTransitionV65(rooms: rooms, nowMinute: nowMinute).summary;

/// Sixteen rooms' live transitions inside ONE black island, laid
/// out in a BALANCED ٨ + ٨ two-row grid.
///
/// The island (٩٢٪ width, centred, never clipped — growing toward
/// the full available width when eight cells need it, so each
/// stays ≥٤٨px at phone widths) puts the compact room cells in
/// two balanced rows of eight and eight under the
/// [SukoonSixteenRoomTransitionV65.summary] header: abbreviated
/// name (shorter in the eight-wide row, so nothing clips),
/// «٢٣٫٠° ٧٥٪» and its own sage progress bar per cell, so sixteen
/// rooms stay compact with no clipping. Each cell is a ≥٤٨px tap
/// target in both dimensions at phone widths (tap, Enter/Space;
/// semantics button + selected, full «صباح ← عمل» line in
/// semantics) firing [onRoomTap] with the room index; the tapped
/// cell stays selected and the island names that room IN FULL in
/// its selected line, with scene, temperature, percent and state.
/// Honest for fewer/more than sixteen rooms — rows stay balanced
/// ([sukoonSixteenRoomRowSizesV65]), so sixteen is exactly ٨ + ٨.
class SukoonSixteenRoomLiveIslandV65 extends StatefulWidget {
  const SukoonSixteenRoomLiveIslandV65({
    super.key,
    required this.rooms,
    required this.nowMinute,
    this.onRoomTap,
    this.dark = false,
  });

  /// The rooms transitioning (normally sixteen, shown ٨ + ٨).
  final List<SukoonRoomSceneV56> rooms;

  /// Minute of day carrying the live island.
  final int nowMinute;

  /// Fires with the tapped room's index in [rooms].
  final ValueChanged<int>? onRoomTap;
  final bool dark;

  @override
  State<SukoonSixteenRoomLiveIslandV65> createState() =>
      _SukoonSixteenRoomLiveIslandV65State();
}

class _SukoonSixteenRoomLiveIslandV65State
    extends State<SukoonSixteenRoomLiveIslandV65> {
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
    () => FocusNode(debugLabel: 'SukoonSixteenRoomLiveIslandV65-$index'),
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

  /// One compact room cell in the balanced ٨ + ٨ island grid:
  /// abbreviated name, temperature + percent, sage progress bar.
  /// Full name/scene/state stay in semantics and the selected line.
  Widget _roomCell(
    SukoonV28Palette p,
    int index,
    SukoonRoomTransitionStateV56 s, {
    int rowSize = 8,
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
            key: ValueKey<String>('sixteen-room-cell-v65-$index'),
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
                          key: ValueKey<String>('sixteen-room-line-v65-$index'),
                          sukoonAbbreviateRoomLabelV56(
                            s.room.name,
                            maxRunes: rowSize >= 7
                                ? 4
                                : (rowSize >= 6 ? 5 : (rowSize >= 5 ? 7 : 8)),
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
                    key: ValueKey<String>('sixteen-room-state-v65-$index'),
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
                    key: ValueKey<String>('sixteen-room-progress-v65-$index'),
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

  /// One balanced row of room cells (sixteen rooms = ٨, then ٧).
  Widget _cellsRow(
    SukoonV28Palette p,
    List<SukoonRoomTransitionStateV56> states,
    int rowIndex,
    int start,
    int size,
    double cellGap,
  ) {
    return Row(
      key: ValueKey<String>('sixteen-room-cells-row-v65-$rowIndex'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = start; i < start + size; i++) ...<Widget>[
          if (i > start) SizedBox(width: cellGap),
          Expanded(child: _roomCell(p, i, states[i], rowSize: size)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonSixteenRoomTransitionV65 result =
        sukoonSixteenRoomTransitionV65(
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

    // Eight cells across need ٨×٤٨px: at phone widths the island
    // grows past its usual ٩٢٪ (up to the full available width)
    // and drops its inter-cell gaps, so every cell stays a ≥٤٨px
    // tap target instead of shrinking below it.
    final int widestRow = result.rowSizes.isEmpty
        ? 1
        : result.rowSizes.reduce(math.max);
    final double cellGap = widestRow >= 8 ? 0 : 1;
    final double islandPad = widestRow >= 8 ? 1 : 4;
    return Align(
      alignment: Alignment.center,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // +٢ for the island's own ١px border on both sides.
          final double needed =
              widestRow * 48 + (widestRow - 1) * cellGap + islandPad * 2 + 2;
          final double available = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : needed / 0.92;
          final double islandWidth = math.min(
            available,
            math.max(available * 0.92, needed),
          );
          return SizedBox(
            width: islandWidth,
            child: Semantics(
              container: true,
              liveRegion: true,
              label: islandLabel,
              child: Container(
                key: const ValueKey<String>('sixteen-room-island-v65'),
                padding: EdgeInsetsDirectional.fromSTEB(
                  islandPad,
                  12,
                  islandPad,
                  12,
                ),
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
                            key: const ValueKey<String>(
                              'sixteen-room-summary-v65',
                            ),
                            result.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                SukoonTypeScaleV26.caption(
                                  Color.lerp(p.onIsland, p.island, 0.2)!,
                                ).copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.5,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          key: const ValueKey<String>('sixteen-room-clock-v65'),
                          'الآن ${_fmtMinute(widget.nowMinute)}',
                          maxLines: 1,
                          style: SukoonTypeScaleV26.caption(
                            p.accent,
                          ).copyWith(fontWeight: FontWeight.w800, height: 1.5),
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
                            key: const ValueKey<String>(
                              'sixteen-room-selected-v65',
                            ),
                            'المحددة: ${result.states[_selected].line} · '
                            '${_arDigits((result.states[_selected].progress * 100).round())}٪ — '
                            '${_stateText(result.states[_selected])}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: SukoonTypeScaleV26.caption(p.accent)
                                .copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.5,
                                ),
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
                      // Balanced rows: sixteen rooms are exactly ٨ + ٨.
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
                          cellGap,
                        ),
                      ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Range compare export bundle + README/CHANGELOG/CONTRIBUTING/SECURITY/
//    CODE_OF_CONDUCT/SUPPORT/GOVERNANCE/FUNDING/CITATION/AUTHORS/NOTICE
// ---------------------------------------------------------------------------

/// FNV-1a 32-bit fingerprint of [content] as 8 hex digits.
/// Deterministic integrity tag for the manifest — NOT a
/// cryptographic signature; it catches accidental corruption or
/// casual tampering, and anyone can recompute it.
String sukoonBundleChecksumV65(String content) =>
    sukoonBundleChecksumV56(content);

/// UTF-8 byte length of [content] (what a host file will weigh).
int sukoonBundleBytesV65(String content) => sukoonBundleBytesV56(content);

/// A self-describing export bundle of exactly FIFTEEN files:
/// Arabic `README.md`, `CHANGELOG.md`, `CONTRIBUTING.md`,
/// `SECURITY.md`, `CODE_OF_CONDUCT.md`, `SUPPORT.md`,
/// `GOVERNANCE.md`, the commented `FUNDING.yml` template, the
/// commented `CITATION.cff` citation template, then `data.csv`,
/// `report.md` and `manifest.json` — handed to the host adapter
/// in ONE callback.
/// [manifestJson] is exactly the manifest file's content, kept
/// beside [files] so hosts can read it without searching.
class SukoonExportBundleThirdPartyV65 {
  const SukoonExportBundleThirdPartyV65({
    required this.files,
    required this.manifestJson,
  });

  /// Exactly fifteen files from [sukoonCompareBundleThirdPartyV65], in
  /// the order README, CHANGELOG, CONTRIBUTING, SECURITY,
  /// CODE_OF_CONDUCT, SUPPORT, GOVERNANCE, `FUNDING.yml`,
  /// `CITATION.cff`, `AUTHORS.md`, `NOTICE.md`, `THIRD_PARTY.md`, `data.csv`,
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

  /// The `FUNDING.yml` GitHub funding template: Arabic comments,
  /// every platform key commented out — no invented accounts.
  SukoonBundleFileV56 get funding => _byName('FUNDING.yml');

  /// The `CITATION.cff` citation template: Arabic comments,
  /// authors / DOI / ORCID commented out with clearly-marked
  /// placeholders — no invented authors or identifiers.
  SukoonBundleFileV56 get citation => _byName('CITATION.cff');

  /// The `AUTHORS.md` authors template: Arabic guidance, author
  /// and email lines commented out with clearly-marked
  /// placeholders — no invented authors or emails.
  SukoonBundleFileV56 get authors => _byName('AUTHORS.md');

  /// The `NOTICE.md` attribution / third-party notices template:
  /// Arabic guidance, attribution and third-party license lines
  /// commented out with clearly-marked placeholders — no
  /// invented names or licenses.
  SukoonBundleFileV56 get notice => _byName('NOTICE.md');

  /// The `THIRD_PARTY.md` third-party components template:
  /// Arabic guidance, component / version / license lines
  /// commented out with clearly-marked placeholders — no
  /// invented components or licenses.
  SukoonBundleFileV56 get thirdParty => _byName('THIRD_PARTY.md');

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
      other is SukoonExportBundleThirdPartyV65 &&
      other.manifestJson == manifestJson &&
      _listEq(other.files, files);

  @override
  int get hashCode => Object.hash(manifestJson, Object.hashAll(files));

  @override
  String toString() =>
      'SukoonExportBundleThirdPartyV65($joinedNames, $totalChars chars)';
}

/// Verify a bundle against its own manifest: all fifteen files are
/// present and listed, every listed file exists with matching
/// byte size and FNV-1a fingerprint (a tampered or missing
/// THIRD_PARTY.md is caught exactly like a tampered CSV — the
/// manifest fingerprints cover THIRD_PARTY.md too), shares sum to
/// ١٠٠٠٠ when anything is in range. The FNV-1a fingerprint is an
/// integrity tag, NOT a cryptographic signature: it proves the
/// files match this manifest, never who produced them. Pure:
/// reads the bundle only, writes nothing. Returns Arabic issue
/// lines; empty means intact.
List<String> sukoonVerifyBundleManifestV65(
  SukoonExportBundleThirdPartyV65 bundle,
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
    'FUNDING.yml',
    'CITATION.cff',
    'AUTHORS.md',
    'NOTICE.md',
    'THIRD_PARTY.md',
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
    if (entry['bytes'] != sukoonBundleBytesV65(file.content)) {
      issues.add('حجم مختلف: $name');
    }
    if (entry['checksum'] != sukoonBundleChecksumV65(file.content)) {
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
/// fifteen-file, self-describing bundle.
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
/// [governanceEntries]), `FUNDING.yml` (GitHub funding format as
/// a commented template: Arabic comments explaining how to
/// enable it in `.github/FUNDING.yml`, every platform key
/// commented out with clearly-marked placeholder examples — no
/// invented real accounts — plus host [fundingEntries] as Arabic
/// comments, and the honest note that FNV-1a is an integrity
/// tag, not a signature), `CITATION.cff` (Citation File Format
/// as a commented template: Arabic comments explaining how to
/// fill it, `cff-version` and the bundle [title] / [version]
/// filled from real inputs, authors / DOI / ORCID / licence
/// commented out with clearly-marked placeholders — no invented
/// authors, DOI or ORCID — plus host [citationEntries] as Arabic
/// comments), `AUTHORS.md` (Arabic authors template, author /
/// email lines commented out — no invented authors or emails,
/// plus host [authorsEntries] as Arabic comments), `NOTICE.md`
/// (Arabic attribution / third-party notices template:
/// attribution and third-party license lines commented out with
/// clearly-marked placeholders — no invented names or licenses,
/// plus host [noticeEntries] as Arabic comments, and the honest
/// note that FNV-1a is an integrity tag, not a signature),
/// `data.csv`
/// (machine headers, Latin digits), `report.md` (Arabic table)
/// and `manifest.json` — all agreeing on the per-period counts
/// inside the range and their basis-point shares (summing to
/// exactly ١٠٠٠٠ whenever anything is in range). The manifest
/// fingerprints the first fourteen files, THIRD_PARTY.md included, so
/// [sukoonVerifyBundleManifestV65] catches a tampered or missing
/// THIRD_PARTY.md. Deterministic: no timestamp, no randomness —
/// same input, same bundle, byte for byte. The library writes no
/// files; the host adapter callback receives the bundle and
/// saves it.
///
/// Throws [ArgumentError] when [rangeEnd] < [rangeStart] or when
/// [title] is blank.
SukoonExportBundleThirdPartyV65 sukoonCompareBundleThirdPartyV65({
  required String title,
  required List<SukoonPeriodDataV49> periods,
  required double rangeStart,
  required double rangeEnd,
  required String unit,
  String version = '65.0.0',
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
  List<String> fundingEntries = const <String>[],
  List<String> citationEntries = const <String>[],
  List<String> authorsEntries = const <String>[],
  List<String> noticeEntries = const <String>[],
  List<String> thirdPartyEntries = const <String>[],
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
  const String fundingName = 'FUNDING.yml';
  const String citationName = 'CITATION.cff';
  const String authorsName = 'AUTHORS.md';
  const String noticeName = 'NOTICE.md';
  const String thirdPartyName = 'THIRD_PARTY.md';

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
      '- `FUNDING.yml` — قالب تمويل GitHub بتعليقات عربية: كل '
      'مفاتيح المنصات معلّقة بأمثلة مكانية واضحة، بلا أي حساب '
      'حقيقي مخترع؛ فعّل ما تملكه فقط كما يشرح الملف.',
    )
    ..writeln(
      '- `CITATION.cff` — قالب اقتباس (Citation File Format) '
      'بتعليقات عربية: المؤلفون ومعرّف DOI وORCID معلّقة بأمثلة '
      'مكانية واضحة، بلا أي مؤلف أو معرّف مخترع؛ املأ بياناتك '
      'الحقيقية فقط كما يشرح الملف.',
    )
    ..writeln(
      '- `AUTHORS.md` — قالب مؤلفين بالعربية: أسطر المؤلفين '
      'والبريد معلّقة داخل تعليقات بأمثلة مكانية واضحة، بلا أي '
      'مؤلف أو بريد مخترع؛ املأ بياناتك الحقيقية فقط كما يشرح الملف.',
    )
    ..writeln(
      '- `NOTICE.md` — إشعارات نسبة وإسناد بالعربية: أين تُوثَّق '
      'نسبة العمل وإشعارات المكونات الخارجية وتراخيصها كما هي '
      'من مصادرها، بأسطر معلّقة وأمثلة مكانية واضحة، بلا أي اسم '
      'أو ترخيص مخترع.',
    )
    ..writeln(
      '- `THIRD_PARTY.md` — سجل مكونات خارجية بالعربية: أين '
      'تُوثَّق المكونات الخارجية وإصداراتها وتراخيصها ومصادرها، '
      'بأسطر معلّقة وأمثلة مكانية واضحة، بلا أي مكوّن أو ترخيص '
      'مخترع.',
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
      'وملف الدعم وملف الحوكمة وقالب التمويل وقالب الاقتباس وقالب المؤلفين وملف الإشعارات وملف المكونات الخارجية وملفي البيانات، '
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
      '- الملفات الخمسة عشر: `README.md` و`CHANGELOG.md` و'
      '`CONTRIBUTING.md` و`SECURITY.md` و`CODE_OF_CONDUCT.md` و'
      '`SUPPORT.md` و`GOVERNANCE.md` و`FUNDING.yml` و`CITATION.cff` و`AUTHORS.md` و`NOTICE.md` و`THIRD_PARTY.md` و`$csvName` و'
      '`$mdName` و'
      '`$manifestName` — '
      'البيان يبصم الأربعة عشر الأولى ببصمة FNV-1a (وسم سلامة، '
      'ليست توقيعًا رقميًا)، ومنها ملفات الحوكمة والإشعارات والمكونات الخارجية وقوالب التمويل والاقتباس والمؤلفين.',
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
      'الملفات الخمسة عشر من جديد. لا تعدّل `$csvName` أو `$mdName` '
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
      '١. تأكد أن الملفات الخمسة عشر موجودة: `README.md` و'
      '`CHANGELOG.md` و`CONTRIBUTING.md` و`SECURITY.md` و'
      '`CODE_OF_CONDUCT.md` و`SUPPORT.md` و`GOVERNANCE.md` و'
      '`FUNDING.yml` و`CITATION.cff` و`AUTHORS.md` و`NOTICE.md` و`THIRD_PARTY.md` و'
      '`$csvName` و`$mdName` و`$manifestName`.',
    )
    ..writeln(
      '٢. قارن كل ملف مذكور في `$manifestName` بحجمه وبصمته '
      'FNV-1a (٣٢ بت) المسجّلين فيه — البيان يبصم الأربعة عشر الأولى '
      'ومنها `SECURITY.md` و`GOVERNANCE.md` و`FUNDING.yml` و`CITATION.cff` و`AUTHORS.md` و`NOTICE.md` و`THIRD_PARTY.md` وهذا الدليل، ولا '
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
      'ماذا والأدوار اقرأ `GOVERNANCE.md`، ولدعم المشروع ماليًا '
      'اقرأ تعليقات `FUNDING.yml`، وللأمان '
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
      '`GOVERNANCE.md` وقالب التمويل `FUNDING.yml`، فحذف أيٍّ منها أو تعديله يظهر عند '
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
      'إعادة التوليد من المصدر، فتتفق الملفات الأربعة عشر من جديد '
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
      'تعديل مقصود. وقالب التمويل `FUNDING.yml` لا يفعّل أي '
      'حساب بنفسه: مفاتيحه معلّقة حتى يملأها مسؤول الحزمة '
      'بحسابات يملكها فعلًا. الحوكمة هنا اتفاق موثّق بين الأدوار، '
      'لا حماية تقنية؛ والبيان يبصم هذا الملف نفسه، فحذفه أو '
      'تعديله يظهر عند التحقق كأي ملف آخر.',
    );
  for (final String entry in governanceEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) governanceDoc.writeln('- $clean');
  }
  final String governanceContent = governanceDoc.toString();

  final StringBuffer fundingDoc = StringBuffer()
    ..writeln('# قالب تمويل GitHub — $cleanTitle')
    ..writeln('#')
    ..writeln(
      '# هذا الملف قالب فقط: كل مفاتيح المنصات أدناه معلّقة '
      '(تبدأ بـ#) بأمثلة مكانية واضحة، ولا يوجد فيه أي حساب '
      'حقيقي — المكتبة لا تخترع حسابات تمويل لأحد.',
    )
    ..writeln(
      '# للتفعيل: انسخ هذا الملف إلى ‎.github/FUNDING.yml‎ في '
      'مستودعك على GitHub، ثم أزل علامة # عن المنصة التي تملك '
      'حسابًا عليها فعلًا وضع اسم حسابك الحقيقي مكان المثال، '
      'واحذف أو اترك معلّقًا كل ما لا تملكه. عندها يعرض GitHub '
      'زر «Sponsor» في صفحة المستودع.',
    )
    ..writeln(
      '# تنبيه بصراحة: بصمة FNV-1a في manifest.json وسم سلامة '
      '(integrity) يكشف التلف أو التعديل العرضي عند المقارنة '
      'بالبيان، وهي ليست توقيعًا رقميًا (signature) ولا تثبت '
      'مصدر هذا الملف ولا هوية صاحبه؛ تحقق بنفسك من الحساب '
      'قبل أي دعم مالي.',
    )
    ..writeln(
      '# الإصدار ${_arDigits(cleanVersion)} — النطاق $rangeText — '
      'الفترات $periodNames.',
    )
    ..writeln('#')
    ..writeln(
      '# أمثلة مكانية فقط — استبدلها بحساباتك الحقيقية أو اتركها معلّقة:',
    )
    ..writeln('# github: [اسم-مستخدم-غيت-هب]')
    ..writeln('# patreon: اسم-حساب-باتريون')
    ..writeln('# open_collective: اسم-المجموعة')
    ..writeln('# ko_fi: اسم-حساب-كو-في')
    ..writeln('# tidelift: منصة/اسم-الحزمة')
    ..writeln('# community_bridge: اسم-المشروع')
    ..writeln('# liberapay: اسم-الحساب')
    ..writeln('# issuehunt: اسم-المستخدم')
    ..writeln('# otechie: اسم-المستخدم')
    ..writeln('# lfx_crowdfunding: اسم-المشروع')
    ..writeln('# polar: اسم-المستخدم')
    ..writeln('# buy_me_a_coffee: اسم-الحساب')
    ..writeln('# thanks_dev: اسم-المستخدم')
    ..writeln('# custom: ["https://example.invalid/رابط-دعمك"]');
  for (final String entry in fundingEntries) {
    final String clean = entry.trim().replaceAll('\n', ' ');
    if (clean.isNotEmpty) fundingDoc.writeln('# $clean');
  }
  final String fundingContent = fundingDoc.toString();

  final StringBuffer citationDoc = StringBuffer()
    ..writeln('# قالب اقتباس CITATION.cff — $cleanTitle')
    ..writeln('#')
    ..writeln(
      '# هذا الملف قالب فقط بصيغة Citation File Format: يشرح كيف '
      'يُقتبس هذا العمل، لكنه لا يخترع مؤلفين ولا معرّفات — كل '
      'بيانات المؤلفين وDOI وORCID أدناه معلّقة (تبدأ بـ#) '
      'بأمثلة مكانية واضحة، ولا يوجد فيها أي اسم أو معرّف حقيقي.',
    )
    ..writeln(
      '# للتفعيل: ضع هذا الملف باسم CITATION.cff في جذر مستودعك، '
      'ثم أزل علامة # عن المؤلفين وضع أسماء المؤلفين الحقيقيين '
      'فقط، وأضف DOI أو ORCID فقط إن كانا موجودين فعلًا لديك — '
      'لا تخترع معرّفًا أبدًا، فالمعرّف المخترع يقود لعمل غيرك. '
      'عندها يعرض GitHub زر «Cite this repository».',
    )
    ..writeln(
      '# تنبيه بصراحة: بصمة FNV-1a في manifest.json وسم سلامة '
      '(integrity) يكشف التلف أو التعديل العرضي عند المقارنة '
      'بالبيان، وهي ليست توقيعًا رقميًا (signature) ولا تثبت '
      'مصدر هذا الملف ولا هوية مؤلفيه.',
    )
    ..writeln(
      '# الإصدار ${_arDigits(cleanVersion)} — النطاق $rangeText — '
      'الفترات $periodNames.',
    )
    ..writeln('cff-version: 1.2.0')
    ..writeln('# رسالة الاقتباس — عدّلها بما يناسب عملك الحقيقي:')
    ..writeln('message: "إذا استخدمت هذا العمل، فاقتبسه كما في هذا الملف."')
    ..writeln('title: "${cleanTitle.replaceAll('"', "'")}"')
    ..writeln('version: "$cleanVersion"')
    ..writeln('#')
    ..writeln(
      '# المؤلفون — أمثلة مكانية فقط، استبدلها بالمؤلفين '
      'الحقيقيين أو اتركها معلّقة:',
    )
    ..writeln('# authors:')
    ..writeln('#   - family-names: "اسم-العائلة"')
    ..writeln('#     given-names: "الاسم-الأول"')
    ..writeln('#     orcid: "https://orcid.org/ضع-معرّف-ORCID-الخاص-بك-هنا"')
    ..writeln('#')
    ..writeln('# معرّفات وروابط — فقط إن وُجدت فعلًا، وإلا اتركها معلّقة:')
    ..writeln('# doi: "ضع-معرّف-DOI-الخاص-بك-هنا-إن-وجد"')
    ..writeln('# repository-code: "https://example.invalid/رابط-المستودع"')
    ..writeln('# license: "ضع-معرّف-الترخيص-هنا"')
    ..writeln('# date-released: "ضع-تاريخ-الإصدار-هنا-بصيغة-YYYY-MM-DD"');
  for (final String entry in citationEntries) {
    final String clean = entry.trim().replaceAll('\n', ' ');
    if (clean.isNotEmpty) citationDoc.writeln('# $clean');
  }
  final String citationContent = citationDoc.toString();

  final StringBuffer authorsDoc = StringBuffer()
    ..writeln('# المؤلفون — $cleanTitle')
    ..writeln()
    ..writeln(
      'هذا الملف قالب فقط: يشرح كيف تُوثَّق أسماء مؤلفي هذا العمل '
      'ومساهميه، لكنه لا يخترع مؤلفين ولا عناوين بريد — كل أسطر '
      'الأسماء والبريد أدناه معلّقة داخل تعليقات HTML بأمثلة '
      'مكانية واضحة، ولا يوجد فيها أي اسم أو بريد حقيقي.',
    )
    ..writeln()
    ..writeln('## كيف تفعّله')
    ..writeln()
    ..writeln(
      'استبدل كل مثال مكاني ببيانات مؤلف حقيقي تعرفه ووافق على '
      'النشر، ثم أخرج السطر من التعليق. لا تخترع اسمًا أو بريدًا '
      'أبدًا، ولا تنشر بريد أحد دون إذنه — البريد المخترع أو '
      'المنشور بلا إذن يضرّ صاحبه ويضلّل القارئ. إن لم يكن هناك '
      'مؤلفون بعد، اترك القالب كما هو معلّقًا.',
    )
    ..writeln()
    ..writeln('## المؤلفون')
    ..writeln()
    ..writeln('<!-- - الاسم: ضع-اسم-المؤلف-هنا -->')
    ..writeln('<!--   البريد: ضع-بريد-المؤلف-هنا-بإذنه -->')
    ..writeln('<!--   الدور: ضع-دور-المؤلف-هنا -->')
    ..writeln()
    ..writeln('## المساهمون')
    ..writeln()
    ..writeln('<!-- - الاسم: ضع-اسم-المساهم-هنا -->')
    ..writeln('<!--   المساهمة: ضع-وصف-المساهمة-هنا -->')
    ..writeln()
    ..writeln('## تنبيه بصراحة')
    ..writeln()
    ..writeln(
      'بصمة FNV-1a في `manifest.json` وسم سلامة (integrity) يكشف '
      'التلف أو التعديل العرضي عند المقارنة بالبيان، وهي ليست '
      'توقيعًا رقميًا (signature) ولا تثبت مصدر هذا الملف ولا '
      'هوية مؤلفيه.',
    )
    ..writeln()
    ..writeln(
      'الإصدار ${_arDigits(cleanVersion)} — النطاق $rangeText — '
      'الفترات $periodNames.',
    );
  for (final String entry in authorsEntries) {
    final String clean = entry
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll('--', '—');
    if (clean.isNotEmpty) authorsDoc.writeln('<!-- $clean -->');
  }
  final String authorsContent = authorsDoc.toString();

  final StringBuffer noticeDoc = StringBuffer()
    ..writeln('# الإشعارات والنسبة — $cleanTitle')
    ..writeln()
    ..writeln(
      'هذا الملف مكان إشعارات النسبة والإسناد (attribution) '
      'وإشعارات المكونات الخارجية (third-party notices) لهذا '
      'العمل: من يُنسب إليه العمل، وأي مكونات خارجية دخلت فيه، '
      'وما إشعاراتها وتراخيصها كما وردت من مصادرها. لكنه قالب '
      'فقط: لا يخترع أسماء ولا تراخيص ولا إشعارات — كل أسطر '
      'النسبة والمكونات والتراخيص أدناه معلّقة داخل تعليقات '
      'HTML بأمثلة مكانية واضحة، ولا يوجد فيها أي اسم أو ترخيص '
      'حقيقي.',
    )
    ..writeln()
    ..writeln('## كيف تفعّله')
    ..writeln()
    ..writeln(
      'استبدل كل مثال مكاني ببيانات حقيقية تعرفها: انسب العمل '
      'لأصحابه الحقيقيين فقط، وانسخ إشعار كل مكوّن خارجي '
      'وترخيصه حرفيًا من ملف ترخيصه الأصلي كما يطلب ذلك '
      'الترخيص، ثم أخرج الأسطر من التعليق. لا تخترع اسمًا أو '
      'ترخيصًا أبدًا، ولا تحذف إشعارًا يطلب ترخيصُه إبقاءه — '
      'الإشعار المخترع أو المحذوف يضلّل القارئ وقد يخالف '
      'الترخيص نفسه. إن لم توجد مكونات خارجية بعد، اترك القالب '
      'كما هو معلّقًا.',
    )
    ..writeln()
    ..writeln('## نسبة العمل')
    ..writeln()
    ..writeln('<!-- - يُنسب هذا العمل إلى: ضع-اسم-صاحب-العمل-هنا -->')
    ..writeln('<!--   ملاحظة النسبة: ضع-نص-الإسناد-المطلوب-هنا -->')
    ..writeln()
    ..writeln('## إشعارات المكونات الخارجية')
    ..writeln()
    ..writeln('<!-- - المكوّن: ضع-اسم-المكوّن-الخارجي-هنا -->')
    ..writeln('<!--   الترخيص: انسخ-اسم-الترخيص-ونص-إشعاره-من-مصدره-هنا -->')
    ..writeln('<!--   المصدر: ضع-رابط-المصدر-الأصلي-هنا -->')
    ..writeln()
    ..writeln('## تنبيه بصراحة')
    ..writeln()
    ..writeln(
      'هذا الملف لا يمنح ترخيصًا ولا يغيّر تراخيص المكونات ولا '
      'يحلّ محل ملفات تراخيصها الأصلية — عند أي تعارض يقدَّم '
      'نص الترخيص الأصلي. وبصمة FNV-1a في `manifest.json` وسم '
      'سلامة (integrity) يكشف التلف أو التعديل العرضي عند '
      'المقارنة بالبيان، وهي ليست توقيعًا رقميًا (signature) '
      'ولا تثبت مصدر هذا الملف ولا صحة إشعاراته.',
    )
    ..writeln()
    ..writeln(
      'الإصدار ${_arDigits(cleanVersion)} — النطاق $rangeText — '
      'الفترات $periodNames.',
    );
  for (final String entry in noticeEntries) {
    final String clean = entry
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll('--', '—');
    if (clean.isNotEmpty) noticeDoc.writeln('<!-- $clean -->');
  }
  final String noticeContent = noticeDoc.toString();

  final StringBuffer thirdPartyDoc = StringBuffer()
    ..writeln('# المكونات الخارجية — $cleanTitle')
    ..writeln()
    ..writeln(
      'هذا الملف سجل المكونات الخارجية (third-party components) '
      'التي دخلت في هذا العمل: اسم كل مكوّن وإصداره وترخيصه '
      'ومصدره، حتى يعرف القارئ ما الذي جاء من خارج العمل وما '
      'شروطه. لكنه قالب فقط: لا يخترع مكونات ولا إصدارات ولا '
      'تراخيص — كل أسطر المكونات أدناه معلّقة داخل تعليقات '
      'HTML بأمثلة مكانية واضحة، ولا يوجد فيها أي مكوّن أو '
      'ترخيص حقيقي.',
    )
    ..writeln()
    ..writeln('## كيف تفعّله')
    ..writeln()
    ..writeln(
      'لكل مكوّن خارجي تستخدمه فعلًا، انسخ اسمه وإصداره واسم '
      'ترخيصه حرفيًا من ملف ترخيصه أو بيانه الأصلي، وضع رابط '
      'مصدره الأصلي، ثم أخرج الأسطر من التعليق. لا تخترع '
      'مكوّنًا أو إصدارًا أو ترخيصًا أبدًا، ولا تحذف مكوّنًا '
      'ما زال مستخدمًا — السجل الناقص أو المخترع يضلّل القارئ '
      'وقد يخالف التراخيص نفسها. إن لم توجد مكونات خارجية '
      'بعد، اترك القالب كما هو معلّقًا. إشعارات النسبة '
      'والإسناد مكانها NOTICE.md، وهذا الملف سجل المكونات.',
    )
    ..writeln()
    ..writeln('## سجل المكونات')
    ..writeln()
    ..writeln('<!-- - المكوّن: ضع-اسم-المكوّن-الخارجي-هنا -->')
    ..writeln('<!--   الإصدار: ضع-رقم-الإصدار-المستخدم-هنا -->')
    ..writeln('<!--   الترخيص: انسخ-اسم-الترخيص-من-مصدره-هنا -->')
    ..writeln('<!--   المصدر: ضع-رابط-المصدر-الأصلي-هنا -->')
    ..writeln()
    ..writeln('## تنبيه بصراحة')
    ..writeln()
    ..writeln(
      'هذا الملف لا يمنح ترخيصًا ولا يغيّر تراخيص المكونات ولا '
      'يحلّ محل ملفات تراخيصها الأصلية — عند أي تعارض يقدَّم '
      'نص الترخيص الأصلي. وبصمة FNV-1a في `manifest.json` وسم '
      'سلامة (integrity) يكشف التلف أو التعديل العرضي عند '
      'المقارنة بالبيان، وهي ليست توقيعًا رقميًا (signature) '
      'ولا تثبت مصدر هذا الملف ولا صحة سجله.',
    )
    ..writeln()
    ..writeln(
      'الإصدار ${_arDigits(cleanVersion)} — النطاق $rangeText — '
      'الفترات $periodNames.',
    );
  for (final String entry in thirdPartyEntries) {
    final String clean = entry
        .trim()
        .replaceAll('\n', ' ')
        .replaceAll('--', '—');
    if (clean.isNotEmpty) thirdPartyDoc.writeln('<!-- $clean -->');
  }
  final String thirdPartyContent = thirdPartyDoc.toString();

  Map<String, Object?> fileEntry(String name, String mime, String content) =>
      <String, Object?>{
        'name': name,
        'mime': mime,
        'bytes': sukoonBundleBytesV65(content),
        'checksum': sukoonBundleChecksumV65(content),
      };
  // Insertion-ordered map + fixed indent: byte-stable output.
  final Map<String, Object?> manifest = <String, Object?>{
    'schema': 'sukoon.compare-bundle/65',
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
    'funding': fundingName,
    'citation': citationName,
    'authors': authorsName,
    'notice': noticeName,
    'thirdParty': thirdPartyName,
    'version': cleanVersion,
    'files': <Map<String, Object?>>[
      fileEntry(readmeName, 'text/markdown', readmeContent),
      fileEntry(changelogName, 'text/markdown', changelogContent),
      fileEntry(contributingName, 'text/markdown', contributingContent),
      fileEntry(securityName, 'text/markdown', securityContent),
      fileEntry(codeOfConductName, 'text/markdown', codeOfConductContent),
      fileEntry(supportName, 'text/markdown', supportContent),
      fileEntry(governanceName, 'text/markdown', governanceContent),
      fileEntry(fundingName, 'text/yaml', fundingContent),
      fileEntry(citationName, 'text/yaml', citationContent),
      fileEntry(authorsName, 'text/markdown', authorsContent),
      fileEntry(noticeName, 'text/markdown', noticeContent),
      fileEntry(thirdPartyName, 'text/markdown', thirdPartyContent),
      fileEntry(csvName, 'text/csv', csvContent),
      fileEntry(mdName, 'text/markdown', mdContent),
      // The manifest cannot fingerprint itself; hosts verify the
      // other fourteen files — SECURITY.md, CODE_OF_CONDUCT.md,
      // SUPPORT.md, GOVERNANCE.md, FUNDING.yml, CITATION.cff,
      // AUTHORS.md, NOTICE.md and THIRD_PARTY.md included — against it (see
      // sukoonVerifyBundleManifestV65).
      <String, Object?>{
        'name': manifestName,
        'mime': 'application/json',
        'self': true,
      },
    ],
  };
  final String manifestJson =
      '${const JsonEncoder.withIndent('  ').convert(manifest)}\n';

  return SukoonExportBundleThirdPartyV65(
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
      SukoonBundleFileV56(
        name: fundingName,
        mime: 'text/yaml',
        content: fundingContent,
      ),
      SukoonBundleFileV56(
        name: citationName,
        mime: 'text/yaml',
        content: citationContent,
      ),
      SukoonBundleFileV56(
        name: authorsName,
        mime: 'text/markdown',
        content: authorsContent,
      ),
      SukoonBundleFileV56(
        name: noticeName,
        mime: 'text/markdown',
        content: noticeContent,
      ),
      SukoonBundleFileV56(
        name: thirdPartyName,
        mime: 'text/markdown',
        content: thirdPartyContent,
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
/// self-describing fifteen-file bundle with Arabic README +
/// CHANGELOG + CONTRIBUTING + SECURITY + CODE_OF_CONDUCT +
/// SUPPORT + GOVERNANCE + FUNDING + CITATION + AUTHORS + NOTICE + THIRD_PARTY.
///
/// Solid calm surface: the range readout, one ledger row per period
/// (label, count inside the range, sage share bar), and a dual-seed
/// track — seeds never cross (one step of daylight), drag or
/// keyboard arrows (each seed its own semantics slider, RTL
/// honoured). The button opens the sheet: a draft range with ±
/// steppers, the counts/shares table (summing to ١٠٠٠٠), the
/// fourteen filenames, the README + CHANGELOG + CONTRIBUTING +
/// SECURITY + CODE_OF_CONDUCT + SUPPORT + GOVERNANCE + FUNDING +
/// CITATION + AUTHORS + NOTICE + THIRD_PARTY + manifest
/// previews with the verify verdict, and ONE export
/// button that builds [sukoonCompareBundleThirdPartyV65] from the
/// draft and hands it to the host adapter [onExport] in a single
/// call. «تأكيد» applies the draft range to the surface, «إلغاء»
/// discards it. The library writes no files; the FNV-1a
/// fingerprints are integrity tags, NOT cryptographic signatures.
class SukoonRangeCompareBundleThirdPartyV65 extends StatefulWidget {
  const SukoonRangeCompareBundleThirdPartyV65({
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
    this.fundingEntries = const <String>[],
    this.citationEntries = const <String>[],
    this.authorsEntries = const <String>[],
    this.noticeEntries = const <String>[],
    this.thirdPartyEntries = const <String>[],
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

  /// Host adapter receiving each exported fifteen-file bundle —
  /// README, CHANGELOG, CONTRIBUTING, SECURITY, CODE_OF_CONDUCT,
  /// SUPPORT, GOVERNANCE, `FUNDING.yml`, `CITATION.cff`, `AUTHORS.md`,
  /// `NOTICE.md`,
  /// `data.csv`, `report.md` and `manifest.json` together, in
  /// one call.
  /// Saving/sharing them is the host's job; the library itself
  /// writes no files.
  final ValueChanged<SukoonExportBundleThirdPartyV65> onExport;

  /// Optional reporting contact written into `SECURITY.md`.
  final String? securityContact;

  /// Optional reporting contact written into `CODE_OF_CONDUCT.md`.
  final String? codeOfConductContact;

  /// Optional help contact written into `SUPPORT.md`.
  final String? supportContact;

  /// Optional governance contact written into `GOVERNANCE.md`.
  final String? governanceContact;

  /// Optional Arabic comment lines appended to `FUNDING.yml`
  /// (still a commented template — no account is enabled).
  final List<String> fundingEntries;

  /// Optional Arabic comment lines appended to `CITATION.cff`
  /// (still a commented template — no author is invented).
  final List<String> citationEntries;

  /// Optional Arabic comment lines appended to `AUTHORS.md`
  /// (still a commented template — no author is invented).
  final List<String> authorsEntries;

  /// Optional Arabic comment lines appended to `NOTICE.md`
  /// (still a commented template — no name or license invented).
  final List<String> noticeEntries;

  /// Optional Arabic comment lines appended to `THIRD_PARTY.md`
  /// (still a commented template — no component or license
  /// invented).
  final List<String> thirdPartyEntries;
  final bool dark;

  /// Basis-point shares, largest remainder — see
  /// [sukoonCompareBundleThirdPartyV65].
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareBundleThirdPartyV65> createState() =>
      _SukoonRangeCompareBundleThirdPartyV65State();
}

class _SukoonRangeCompareBundleThirdPartyV65State
    extends State<SukoonRangeCompareBundleThirdPartyV65> {
  late double _start;
  late double _end;
  SukoonExportBundleThirdPartyV65? _lastBundle;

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
  void didUpdateWidget(SukoonRangeCompareBundleThirdPartyV65 old) {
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
              _RangeBundleThirdPartySheetBody(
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
                fundingEntries: widget.fundingEntries,
                citationEntries: widget.citationEntries,
                authorsEntries: widget.authorsEntries,
                noticeEntries: widget.noticeEntries,
                thirdPartyEntries: widget.thirdPartyEntries,
                dark: widget.dark,
                clampSpan: _clampedSpan,
                onExport: (SukoonExportBundleThirdPartyV65 bundle) {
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
      key: const ValueKey<String>('range-compare-bundle-third-party-v65'),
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
        _RangeTrackV65(
          trackKey: const ValueKey<String>('range-compare-track-v65'),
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
                          key: ValueKey<String>('range-compare-count-v65-$i'),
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
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v65'),
          label: 'قارن وصدّر حزمة خمسة عشر ملفًا مع قوالب اقتباس ومؤلفين وإشعارات ومكونات خارجية',
          semanticLabel:
              'فتح ورقة مقارنة الفترات وتصدير حزمة README وCHANGELOG '
              'وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE '
              'وFUNDING.yml وCITATION.cff وAUTHORS.md وNOTICE.md وTHIRD_PARTY.md وdata.csv '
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
                  'range-compare-bundle-filenames-v65',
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
class _RangeTrackV65 extends StatefulWidget {
  const _RangeTrackV65({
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
  State<_RangeTrackV65> createState() => _RangeTrackV65State();
}

class _RangeTrackV65State extends State<_RangeTrackV65> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV65');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV65');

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
                    key: ValueKey<String>('range-compare-seed-v65-$index'),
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
/// SUPPORT/GOVERNANCE/FUNDING/CITATION/manifest previews, verify verdict, one export button, confirm / cancel.
class _RangeBundleThirdPartySheetBody extends StatefulWidget {
  const _RangeBundleThirdPartySheetBody({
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
    required this.fundingEntries,
    required this.citationEntries,
    required this.authorsEntries,
    required this.noticeEntries,
    required this.thirdPartyEntries,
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
  final List<String> fundingEntries;

  /// Optional Arabic comment lines appended to `CITATION.cff`
  /// (still a commented template — no author is invented).
  final List<String> citationEntries;

  /// Optional Arabic comment lines appended to `AUTHORS.md`
  /// (still a commented template — no author is invented).
  final List<String> authorsEntries;

  /// Optional Arabic comment lines appended to `NOTICE.md`
  /// (still a commented template — no name or license invented).
  final List<String> noticeEntries;

  /// Optional Arabic comment lines appended to `THIRD_PARTY.md`
  /// (still a commented template — no component or license
  /// invented).
  final List<String> thirdPartyEntries;
  final bool dark;
  final (double, double) Function(double, double, {int? seed}) clampSpan;
  final ValueChanged<SukoonExportBundleThirdPartyV65> onExport;

  @override
  State<_RangeBundleThirdPartySheetBody> createState() =>
      _RangeBundleThirdPartySheetBodyState();
}

class _RangeBundleThirdPartySheetBodyState
    extends State<_RangeBundleThirdPartySheetBody> {
  late double _start = widget.initialStart;
  late double _end = widget.initialEnd;
  SukoonExportBundleThirdPartyV65? _exported;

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

  SukoonExportBundleThirdPartyV65 _bundle() => sukoonCompareBundleThirdPartyV65(
    title: widget.title,
    periods: widget.periods,
    rangeStart: _start,
    rangeEnd: _end,
    unit: widget.unit,
    securityContact: widget.securityContact,
    codeOfConductContact: widget.codeOfConductContact,
    supportContact: widget.supportContact,
    governanceContact: widget.governanceContact,
    fundingEntries: widget.fundingEntries,
    citationEntries: widget.citationEntries,
    authorsEntries: widget.authorsEntries,
    noticeEntries: widget.noticeEntries,
    thirdPartyEntries: widget.thirdPartyEntries,
  );

  void _export() {
    final SukoonExportBundleThirdPartyV65 bundle = _bundle();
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-down-v65'),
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-up-v65'),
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
    final SukoonExportBundleThirdPartyV65 preview = _bundle();
    final List<String> issues = sukoonVerifyBundleManifestV65(preview);
    final String verifyText = issues.isEmpty
        ? 'التحقق من البيان: سليم — بصمات الملفات الثلاثة عشر، ومنها '
              'CITATION.cff وAUTHORS.md وNOTICE.md وTHIRD_PARTY.md، مطابقة (وسم سلامة، لا توقيع رقمي)'
        : 'التحقق من البيان: ${issues.join('؛ ')}';

    return _sheetShell(
      bodyKey: const ValueKey<String>('range-compare-sheet-v65'),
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
                  key: ValueKey<String>('range-sheet-count-v65-$i'),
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
          label: 'ملفات الحزمة الأربعة عشر: ${preview.joinedNames}',
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('range-sheet-filenames-v65'),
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
              key: const ValueKey<String>('range-sheet-verify-v65'),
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
          previewKey: const ValueKey<String>('range-sheet-readme-v65'),
          content: preview.readme.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CHANGELOG.md — سجل التغييرات بالعربية',
          previewKey: const ValueKey<String>('range-sheet-changelog-v65'),
          content: preview.changelog.content,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CONTRIBUTING.md — المساهمة والتحقق بالعربية',
          previewKey: const ValueKey<String>('range-sheet-contributing-v65'),
          content: preview.contributing.content,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'SECURITY.md — الأمان: سلامة لا توقيع، والإبلاغ',
          previewKey: const ValueKey<String>('range-sheet-security-v65'),
          content: preview.security.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CODE_OF_CONDUCT.md — مدونة السلوك بالعربية',
          previewKey: const ValueKey<String>('range-sheet-conduct-v65'),
          content: preview.codeOfConduct.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'SUPPORT.md — الدعم: مساعدة وإبلاغ بالعربية',
          previewKey: const ValueKey<String>('range-sheet-support-v65'),
          content: preview.support.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'GOVERNANCE.md — الحوكمة: من يقرّر والأدوار بالعربية',
          previewKey: const ValueKey<String>('range-sheet-governance-v65'),
          content: preview.governance.content,
          maxHeight: 150,
        ),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'FUNDING.yml — قالب تمويل GitHub بتعليقات عربية',
          previewKey: const ValueKey<String>('range-sheet-funding-v65'),
          content: preview.funding.content,
        ),
        const SizedBox(height: 10),
        const SizedBox(height: 8),
        _docPreview(
          p,
          title: 'CITATION.cff — قالب اقتباس بتعليقات عربية',
          previewKey: const ValueKey<String>('range-sheet-citation-v65'),
          content: preview.citation.content,
        ),
        const SizedBox(height: 10),
        _docPreview(
          p,
          title: 'AUTHORS.md — قالب مؤلفين بالعربية',
          previewKey: const ValueKey<String>('range-sheet-authors-v65'),
          content: preview.authors.content,
        ),
        const SizedBox(height: 10),
        _docPreview(
          p,
          title: 'NOTICE.md — إشعارات النسبة والمكونات الخارجية بالعربية',
          previewKey: const ValueKey<String>('range-sheet-notice-v65'),
          content: preview.notice.content,
        ),
        const SizedBox(height: 10),
        _docPreview(
          p,
          title: 'THIRD_PARTY.md — سجل المكونات الخارجية بالعربية',
          previewKey: const ValueKey<String>('range-sheet-third-party-v65'),
          content: preview.thirdParty.content,
        ),
        const SizedBox(height: 12),
        _docPreview(
          p,
          title: 'manifest.json — البيان وبصمات الملفات',
          previewKey: const ValueKey<String>('range-sheet-manifest-v65'),
          content: preview.manifestJson,
          maxHeight: 180,
        ),
        const SizedBox(height: 12),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-sheet-export-v65'),
          label: 'تصدير الحزمة الخمسة عشر مع الاقتباس والمؤلفين والإشعارات والمكونات الخارجية',
          semanticLabel:
              'تصدير حزمة README وCHANGELOG وCONTRIBUTING وSECURITY وCODE_OF_CONDUCT وSUPPORT وGOVERNANCE وFUNDING.yml وCITATION.cff وAUTHORS.md وNOTICE.md وTHIRD_PARTY.md '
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
                key: const ValueKey<String>('range-sheet-exported-v65'),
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
                buttonKey: const ValueKey<String>('range-sheet-cancel-v65'),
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
                buttonKey: const ValueKey<String>('range-sheet-confirm-v65'),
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
//    time bucket, presence, lighting, activity, mood, energy), isolated
// ---------------------------------------------------------------------------

/// Arabic weekday names, [DateTime.monday] (١) … [DateTime.sunday]
/// (٧) — the merge learner's day dimension.
const List<String> sukoonWeekdayNamesArV65 = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// Season dimension for per-(room, slot, weekday, season, weather, time bucket, presence, lighting, activity, mood, energy)
/// learning: winter choices never teach summer.
enum SukoonSeasonV65 { winter, spring, summer, autumn }

/// Arabic season name: «الشتاء» / «الربيع» / «الصيف» / «الخريف».
String sukoonSeasonNameArV65(SukoonSeasonV65 season) => switch (season) {
  SukoonSeasonV65.winter => 'الشتاء',
  SukoonSeasonV65.spring => 'الربيع',
  SukoonSeasonV65.summer => 'الصيف',
  SukoonSeasonV65.autumn => 'الخريف',
};

/// Season of a calendar [month] (wrapped ١–١٢, northern
/// hemisphere meteorological seasons): ١٢/١/٢ شتاء، ٣–٥ ربيع،
/// ٦–٨ صيف، ٩–١١ خريف. Pure.
SukoonSeasonV65 sukoonSeasonForMonthV65(int month) {
  final int m = ((month - 1) % 12 + 12) % 12 + 1;
  if (m == 12 || m <= 2) return SukoonSeasonV65.winter;
  if (m <= 5) return SukoonSeasonV65.spring;
  if (m <= 8) return SukoonSeasonV65.summer;
  return SukoonSeasonV65.autumn;
}

/// Weather dimension for per-(room, slot, weekday, season,
/// weather) learning: rainy choices never teach clear ones.
enum SukoonWeatherV65 { clear, cloudy, rain, heat, cold }

/// Arabic weather name: «صافٍ» / «غائم» / «ممطر» / «حار» / «بارد».
String sukoonWeatherNameArV65(SukoonWeatherV65 weather) => switch (weather) {
  SukoonWeatherV65.clear => 'صافٍ',
  SukoonWeatherV65.cloudy => 'غائم',
  SukoonWeatherV65.rain => 'ممطر',
  SukoonWeatherV65.heat => 'حار',
  SukoonWeatherV65.cold => 'بارد',
};

/// Time-of-day bucket dimension for per-(room, slot, weekday,
/// season, weather, time bucket, presence, lighting, activity, mood, energy) learning: dawn choices never
/// teach the evening, even in the same room, slot, day, season
/// and weather — there is no fallback across energy, mood, activity, lighting, presence, time bucket,
/// weather, season, day, slot or room
enum SukoonTimeBucketV65 { dawn, morning, noon, afternoon, evening, night }

/// Arabic time-bucket names in enum order: «الفجر» / «الصباح» /
/// «الظهيرة» / «العصر» / «المساء» / «الليل».
const List<String> sukoonTimeBucketNamesArV65 = <String>[
  'الفجر',
  'الصباح',
  'الظهيرة',
  'العصر',
  'المساء',
  'الليل',
];

/// Arabic name of [bucket]: «الفجر» / «الصباح» / «الظهيرة» /
/// «العصر» / «المساء» / «الليل».
String sukoonTimeBucketNameArV65(SukoonTimeBucketV65 bucket) =>
    sukoonTimeBucketNamesArV65[bucket.index];

/// The time bucket of a minute of day (wrapped into ٠–١٤٣٩):
/// الفجر ٤:٠٠–٦:٥٩، الصباح ٧:٠٠–١٠:٥٩، الظهيرة ١١:٠٠–١٣:٥٩،
/// العصر ١٤:٠٠–١٦:٥٩، المساء ١٧:٠٠–٢٠:٥٩، الليل ٢١:٠٠–٣:٥٩.
/// Pure — derive the bucket from the host's clock minute and pass
/// it to the learner / merge, so each bucket learns alone.
SukoonTimeBucketV65 sukoonTimeBucketForMinuteV65(int minute) {
  final int m = ((minute % 1440) + 1440) % 1440;
  if (m >= 240 && m < 420) return SukoonTimeBucketV65.dawn;
  if (m >= 420 && m < 660) return SukoonTimeBucketV65.morning;
  if (m >= 660 && m < 840) return SukoonTimeBucketV65.noon;
  if (m >= 840 && m < 1020) return SukoonTimeBucketV65.afternoon;
  if (m >= 1020 && m < 1260) return SukoonTimeBucketV65.evening;
  return SukoonTimeBucketV65.night;
}

/// Presence dimension for per-(room, slot, weekday, season,
/// weather, time bucket, presence, lighting, activity, mood, energy) learning: who is home decides
/// what the schedule should do, so each presence learns alone —
/// guests never inherit what home learned, sleeping never
/// inherits away, and there is no fallback across presence, time
/// bucket, weather, season, day, slot or room.
enum SukoonPresenceV65 { home, away, guests, sleeping }

/// Arabic presence names in enum order: «في المنزل» / «خارج
/// المنزل» / «يوجد ضيوف» / «نوم».
const List<String> sukoonPresenceNamesArV65 = <String>[
  'في المنزل',
  'خارج المنزل',
  'يوجد ضيوف',
  'نوم',
];

/// Arabic name of [presence]: «في المنزل» / «خارج المنزل» /
/// «يوجد ضيوف» / «نوم».
String sukoonPresenceNameArV65(SukoonPresenceV65 presence) =>
    sukoonPresenceNamesArV65[presence.index];

/// Lighting dimension for per-(room, slot, weekday, season,
/// weather, time bucket, presence, lighting, activity, mood, energy) learning: the light
/// in the room decides what the schedule should do, so each
/// lighting learns alone — dim never inherits what daylight
/// learned, dark never inherits bright, and there is no fallback
/// across mood, activity, lighting, presence, time bucket, weather, season, day,
/// slot or room.
enum SukoonLightingV65 { daylight, warm, dim, dark, bright }

/// Arabic lighting names in enum order: «ضوء النهار» / «إضاءة
/// دافئة» / «إضاءة خافتة» / «مظلم» / «إضاءة ساطعة».
const List<String> sukoonLightingNamesArV65 = <String>[
  'ضوء النهار',
  'إضاءة دافئة',
  'إضاءة خافتة',
  'مظلم',
  'إضاءة ساطعة',
];

/// Arabic name of [lighting]: «ضوء النهار» / «إضاءة دافئة» /
/// «إضاءة خافتة» / «مظلم» / «إضاءة ساطعة».
String sukoonLightingNameArV65(SukoonLightingV65 lighting) =>
    sukoonLightingNamesArV65[lighting.index];

/// Activity dimension for per-(room, slot, weekday, season,
/// weather, time bucket, presence, lighting, activity, mood, energy) learning:
/// what the room is being used for decides what the schedule
/// should do, so each activity learns alone — cooking never
/// inherits what rest learned, gaming never inherits work, and
/// there is no fallback across energy, mood, activity, lighting, presence, time
/// bucket, weather, season, day, slot or room.
enum SukoonActivityV65 { rest, work, exercise, cooking, reading, gaming }

/// Arabic activity names in enum order: «راحة» / «عمل» / «رياضة» /
/// «طبخ» / «قراءة» / «لعب».
const List<String> sukoonActivityNamesArV65 = <String>[
  'راحة',
  'عمل',
  'رياضة',
  'طبخ',
  'قراءة',
  'لعب',
];

/// Arabic name of [activity]: «راحة» / «عمل» / «رياضة» / «طبخ» /
/// «قراءة» / «لعب».
String sukoonActivityNameArV65(SukoonActivityV65 activity) =>
    sukoonActivityNamesArV65[activity.index];

/// Mood dimension for per-(room, slot, weekday, season, weather,
/// time bucket, presence, lighting, activity, mood, energy) learning:
/// how the user feels decides what the schedule should do, so
/// each mood learns alone — stressed never inherits what calm
/// learned, tired never inherits joyful, and there is no
/// fallback across mood, activity, lighting, presence, time
/// bucket, weather, season, day, slot or room.
enum SukoonMoodV65 { calm, focused, tired, joyful, stressed }

/// Arabic mood names in enum order: «هادئ» / «مركّز» / «متعب» /
/// «مبتهج» / «متوتر».
const List<String> sukoonMoodNamesArV65 = <String>[
  'هادئ',
  'مركّز',
  'متعب',
  'مبتهج',
  'متوتر',
];

/// Arabic name of [mood]: «هادئ» / «مركّز» / «متعب» / «مبتهج» /
/// «متوتر».
String sukoonMoodNameArV65(SukoonMoodV65 mood) =>
    sukoonMoodNamesArV65[mood.index];

/// Energy dimension for per-(room, slot, weekday, season, weather,
/// time bucket, presence, lighting, activity, mood, energy)
/// learning: how much energy the user has decides what the
/// schedule should do, so each energy level learns alone — low
/// never inherits what peak learned, steady never inherits high,
/// and there is no fallback across energy, mood, activity,
/// lighting, presence, time bucket, weather, season, day, slot
/// or room.
enum SukoonEnergyV65 { low, steady, high, peak }

/// Arabic energy names in enum order: «منخفضة» / «مستقرة» /
/// «عالية» / «قصوى».
const List<String> sukoonEnergyNamesArV65 = <String>[
  'منخفضة',
  'مستقرة',
  'عالية',
  'قصوى',
];

/// Arabic name of [energy]: «منخفضة» / «مستقرة» / «عالية» /
/// «قصوى».
String sukoonEnergyNameArV65(SukoonEnergyV65 energy) =>
    sukoonEnergyNamesArV65[energy.index];

/// Wrap any weekday integer into ١–٧ ([DateTime.monday] …
/// [DateTime.sunday]): ٨ → ١، ٠ → ٧. Pure.
int sukoonNormalizeWeekdayV65(int weekday) => ((weekday - 1) % 7 + 7) % 7 + 1;

/// Arabic name of [weekday] (wrapped into ١–٧): ١ → «الاثنين» …
/// ٧ → «الأحد».
String sukoonWeekdayNameArV65(int weekday) =>
    sukoonWeekdayNamesArV65[sukoonNormalizeWeekdayV65(weekday) - 1];

/// One recorded manual merge choice, kept in the per
/// (room, slot, weekday, season, weather, time bucket, presence, lighting, activity, mood, energy) history of [SukoonMergeLearnerV65].
class SukoonMergeChoiceRecordV65 {
  const SukoonMergeChoiceRecordV65({
    required this.roomName,
    required this.label,
    required this.minute,
    required this.weekday,
    required this.season,
    required this.weather,
    required this.timeBucket,
    required this.presence,
    required this.lighting,
    required this.activity,
    required this.mood,
    required this.energy,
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
  final SukoonSeasonV65 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV65 weather;

  /// Time bucket the choice belongs to — history never crosses
  /// buckets either.
  final SukoonTimeBucketV65 timeBucket;

  /// Presence this belongs to — history never crosses presence:
  /// guests never inherit what home learned.
  final SukoonPresenceV65 presence;

  /// Lighting this belongs to — history never crosses lighting:
  /// dim never inherits what daylight learned.
  final SukoonLightingV65 lighting;

  /// Activity this belongs to — history never crosses activity:
  /// cooking never inherits what rest learned.
  final SukoonActivityV65 activity;

  /// Mood this belongs to — history never crosses mood:
  /// stressed never inherits what calm learned.
  final SukoonMoodV65 mood;

  /// Energy this belongs to — history never crosses energy:
  /// low never inherits what peak learned.
  final SukoonEnergyV65 energy;

  /// What the user explicitly chose.
  final SukoonConflictResolutionV56 resolution;

  /// Minute of day the choice was made, when supplied.
  final int? atMinute;

  /// Arabic weekday name, e.g. «السبت».
  String get weekdayName => sukoonWeekdayNameArV65(weekday);

  /// Arabic season name, e.g. «الصيف».
  String get seasonName => sukoonSeasonNameArV65(season);

  /// Arabic weather name, e.g. «ممطر».
  String get weatherName => sukoonWeatherNameArV65(weather);

  /// Arabic time-bucket name, e.g. «المساء».
  String get timeBucketName => sukoonTimeBucketNameArV65(timeBucket);

  /// Arabic presence name, e.g. «يوجد ضيوف».
  String get presenceName => sukoonPresenceNameArV65(presence);

  /// Arabic lighting name, e.g. «إضاءة خافتة».
  String get lightingName => sukoonLightingNameArV65(lighting);

  /// Arabic activity name, e.g. «طبخ».
  String get activityName => sukoonActivityNameArV65(activity);

  /// Arabic mood name, e.g. «هادئ».
  String get moodName => sukoonMoodNameArV65(mood);

  /// Arabic energy name, e.g. «مستقرة».
  String get energyName => sukoonEnergyNameArV65(energy);

  /// Arabic ledger line: «النوم · صباحًا ٧:٠٠ · يوم السبت ·
  /// استخدام المصدر».
  String get line =>
      '$roomName · $label ${_fmtMinute(minute)} · يوم $weekdayName · '
      'في $seasonName · طقس $weatherName · وقت $timeBucketName · '
      'حضور $presenceName · إضاءة $lightingName · نشاط $activityName · '
      '${resolution == SukoonConflictResolutionV56.keepTarget ? 'إبقاء الهدف' : 'استخدام المصدر'}';

  @override
  bool operator ==(Object other) =>
      other is SukoonMergeChoiceRecordV65 &&
      other.roomName == roomName &&
      other.label == label &&
      other.minute == minute &&
      other.weekday == weekday &&
      other.season == season &&
      other.weather == weather &&
      other.timeBucket == timeBucket &&
      other.presence == presence &&
      other.lighting == lighting &&
      other.activity == activity &&
      other.mood == mood &&
      other.energy == energy &&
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
    presence,
    lighting,
    activity,
    mood,
    energy,
    resolution,
    atMinute,
  );

  @override
  String toString() => 'SukoonMergeChoiceRecordV65($line)';
}

/// Learns the user's merge preference PER (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET, PRESENCE, LIGHTING, ACTIVITY, MOOD, ENERGY)
/// from their own manual conflict choices — separate counts,
/// confidence and history for every (room, slot = label + minute
/// of day, weekday ١–٧, season, weather, time bucket, presence, lighting, activity, mood, energy) undecuple. Nothing else is learned (no
/// temperatures, no network), and one undecuple's choices NEVER
/// teach another: there is no fallback across energy, mood, activity, lighting, presence, time bucket,
/// weather, season, day, slot or room
/// behind a suggestion — Saturday morning in the bedroom says
/// nothing about Sunday morning, Saturday evening, or the living
/// room.
///
/// Feed it every explicit chip choice through [recordManualChoice]
/// with its room, slot label, minute, weekday, season, weather,
/// time bucket, presence, lighting, activity, mood and energy (the learn sheet
/// does this on confirm; cancelling records nothing).
/// [suggestResolution] answers only from that exact undecuple;
/// [confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy]
/// is the leading share ×١٠٠٠
/// in that undecuple. The learner only ever SUGGESTS:
/// [sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65] applies a
/// suggestion only at ≥٦٠٠‰ confidence in that same room + slot
/// + day + season + weather + time bucket + presence and always
/// explains
/// itself, naming all ten.
class SukoonMergeLearnerV65 {
  SukoonMergeLearnerV65();

  /// Undecuple key → [keepTarget, useSource].
  final Map<String, List<int>> _byUndecuple = <String, List<int>>{};

  /// Undecuple key → (roomName, label, minute, weekday), first-seen.
  final Map<
    String,
    (
      String,
      String,
      int,
      int,
      SukoonSeasonV65,
      SukoonWeatherV65,
      SukoonTimeBucketV65,
      SukoonPresenceV65,
      SukoonLightingV65,
      SukoonActivityV65,
      SukoonMoodV65,
      SukoonEnergyV65,
    )
  >
  _undecupleMeta =
      <
        String,
        (
          String,
          String,
          int,
          int,
          SukoonSeasonV65,
          SukoonWeatherV65,
          SukoonTimeBucketV65,
          SukoonPresenceV65,
          SukoonLightingV65,
          SukoonActivityV65,
          SukoonMoodV65,
          SukoonEnergyV65,
        )
      >{};
  final List<SukoonMergeChoiceRecordV65> _history =
      <SukoonMergeChoiceRecordV65>[];
  int? _lastAtMinute;

  /// Slot identity key: `label@minuteOfDay` (minute wrapped).
  static String slotKeyFor(String label, int minute) =>
      SukoonMergeLearnerPerRoomSlotV56.slotKeyFor(label, minute);

  /// Undecuple identity key:
  /// `room|label@minute|weekday|season|weather|bucket|presence`
  /// (minute and
  /// weekday wrapped) — the ONLY key learning is stored under.
  static String keyFor({
    required String roomName,
    required String label,
    required int minute,
    required int weekday,
    required SukoonSeasonV65 season,
    required SukoonWeatherV65 weather,
    required SukoonTimeBucketV65 timeBucket,
    required SukoonPresenceV65 presence,
    required SukoonLightingV65 lighting,
    required SukoonActivityV65 activity,
    required SukoonMoodV65 mood,
    required SukoonEnergyV65 energy,
  }) =>
      '$roomName|${slotKeyFor(label, minute)}|'
      '${sukoonNormalizeWeekdayV65(weekday)}|${season.name}|'
      '${weather.name}|${timeBucket.name}|${presence.name}|${lighting.name}|'
      '${activity.name}|${mood.name}|${energy.name}';

  /// Rooms with at least one recorded choice, in first-seen order.
  List<String> get learnedRooms => List<String>.unmodifiable(<String>{
    for (final (String room, _, _, _, _, _, _, _, _, _, _, _)
        in _undecupleMeta.values)
      room,
  });

  /// Weekdays (١–٧) learned for [roomName], first-seen order.
  List<int> learnedWeekdaysForRoom(String roomName) =>
      List<int>.unmodifiable(<int>{
        for (final (String room, _, _, int day, _, _, _, _, _, _, _, _)
            in _undecupleMeta.values)
          if (room == roomName) day,
      });

  /// Slot keys (`label@minute`) learned in [roomName] on
  /// [weekday] only, first-seen.
  List<String>
  learnedSlotsForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<String>.unmodifiable(<String>{
      for (final (
            String room,
            String label,
            int minute,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 lightingOf,
            SukoonActivityV65 activityOf,
            SukoonMoodV65 moodOf,
            SukoonEnergyV65 energyOf,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket &&
            presenceOf == presence &&
            lightingOf == lighting &&
            activityOf == activity &&
            moodOf == mood &&
            energyOf == energy)
          slotKeyFor(label, minute),
    });
  }

  /// Time buckets learned for [roomName] on [weekday] in [season]
  /// and [weather], first-seen — other buckets never leak in.
  List<SukoonTimeBucketV65> learnedTimeBucketsForRoomDaySeasonWeather(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonTimeBucketV65>.unmodifiable(<SukoonTimeBucketV65>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 _,
            SukoonLightingV65 _,
            SukoonActivityV65 _,
            SukoonMoodV65 _,
            SukoonEnergyV65 _,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather)
          bucketOf,
    });
  }

  /// Presences learned for [roomName] on [weekday] in [season],
  /// [weather] and [timeBucket], first-seen — other presences
  /// never leak in (guests never inherit home).
  List<SukoonPresenceV65> learnedPresencesForRoomDaySeasonWeatherTime(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonPresenceV65>.unmodifiable(<SukoonPresenceV65>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 _,
            SukoonActivityV65 _,
            SukoonMoodV65 _,
            SukoonEnergyV65 _,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket)
          presenceOf,
    });
  }

  /// Lightings learned for [roomName] on [weekday] in [season],
  /// [weather], [timeBucket] and [presence], first-seen — other
  /// lightings never leak in (dim never inherits daylight).
  List<SukoonLightingV65> learnedLightingsForRoomDaySeasonWeatherTimePresence(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonLightingV65>.unmodifiable(<SukoonLightingV65>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 lightingOf,
            SukoonActivityV65 _,
            SukoonMoodV65 _,
            SukoonEnergyV65 _,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket &&
            presenceOf == presence)
          lightingOf,
    });
  }

  /// Activities learned for [roomName] on [weekday] in [season],
  /// [weather], [timeBucket], [presence] and [lighting],
  /// first-seen — other activities never leak in (cooking never
  /// inherits rest).
  List<SukoonActivityV65>
  learnedActivitiesForRoomDaySeasonWeatherTimePresenceLighting(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonActivityV65>.unmodifiable(<SukoonActivityV65>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 lightingOf,
            SukoonActivityV65 activityOf,
            SukoonMoodV65 _,
            SukoonEnergyV65 _,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket &&
            presenceOf == presence &&
            lightingOf == lighting)
          activityOf,
    });
  }

  /// Moods learned for [roomName] on [weekday] in [season],
  /// [weather], [timeBucket], [presence], [lighting] and
  /// [activity], first-seen — other moods never leak in
  /// (stressed never inherits calm).
  List<SukoonMoodV65>
  learnedMoodsForRoomDaySeasonWeatherTimePresenceLightingActivity(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonMoodV65>.unmodifiable(<SukoonMoodV65>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 lightingOf,
            SukoonActivityV65 activityOf,
            SukoonMoodV65 moodOf,
            SukoonEnergyV65 _,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket &&
            presenceOf == presence &&
            lightingOf == lighting &&
            activityOf == activity)
          moodOf,
    });
  }

  /// Energies learned for [roomName] on [weekday] in [season],
  /// [weather], [timeBucket], [presence], [lighting], [activity]
  /// and [mood], first-seen — other energies never leak in
  /// (low never inherits peak).
  List<SukoonEnergyV65>
  learnedEnergiesForRoomDaySeasonWeatherTimePresenceLightingActivityMood(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonEnergyV65>.unmodifiable(<SukoonEnergyV65>{
      for (final (
            String room,
            String _,
            int _,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 lightingOf,
            SukoonActivityV65 activityOf,
            SukoonMoodV65 moodOf,
            SukoonEnergyV65 energyOf,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket &&
            presenceOf == presence &&
            lightingOf == lighting &&
            activityOf == activity &&
            moodOf == mood)
          energyOf,
    });
  }

  /// All manual choices recorded, every room, slot, day and bucket.
  int get totalChoices => _history.length;

  /// Minute of day of the last recorded choice, when supplied.
  int? get lastAtMinute => _lastAtMinute;

  /// Every recorded choice, chronological (all undecuples).
  List<SukoonMergeChoiceRecordV65> get history =>
      List<SukoonMergeChoiceRecordV65>.unmodifiable(_history);

  /// History of exactly one undecuple — other buckets, days, slots and rooms
  /// never leak in.
  List<SukoonMergeChoiceRecordV65>
  historyForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonMergeChoiceRecordV65>.unmodifiable(
      _history.where(
        (SukoonMergeChoiceRecordV65 r) =>
            r.roomName == roomName &&
            slotKeyFor(r.label, r.minute) == slotKeyFor(label, minute) &&
            r.weekday == day &&
            r.season == season &&
            r.weather == weather &&
            r.timeBucket == timeBucket &&
            r.presence == presence &&
            r.lighting == lighting &&
            r.activity == activity &&
            r.mood == mood &&
            r.energy == energy,
      ),
    );
  }

  /// [roomName]'s history on [weekday] only (all its slots that
  /// day), chronological.
  List<SukoonMergeChoiceRecordV65>
  historyForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    return List<SukoonMergeChoiceRecordV65>.unmodifiable(
      _history.where(
        (SukoonMergeChoiceRecordV65 r) =>
            r.roomName == roomName &&
            r.weekday == day &&
            r.season == season &&
            r.weather == weather &&
            r.timeBucket == timeBucket &&
            r.presence == presence &&
            r.lighting == lighting &&
            r.activity == activity &&
            r.mood == mood &&
            r.energy == energy,
      ),
    );
  }

  List<int>? _counts(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) =>
      _byUndecuple[keyFor(
        roomName: roomName,
        label: label,
        minute: minute,
        weekday: weekday,
        season: season,
        weather: weather,
        timeBucket: timeBucket,
        presence: presence,
        lighting: lighting,
        activity: activity,
        mood: mood,
        energy: energy,
      )];

  /// Keep-target choices for exactly this (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy).
  int
  keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) =>
      _counts(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
      )?[0] ??
      0;

  /// Use-source choices for exactly this (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy).
  int
  useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) =>
      _counts(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
      )?[1] ??
      0;

  /// All choices for exactly this (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy).
  int
  totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) =>
      keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
      ) +
      useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
        roomName,
        label,
        minute,
        weekday,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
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

  /// The learned preference for exactly this (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy);
  /// null when that undecuple has no choices or is tied — a tie
  /// teaches nothing, and other presences'/buckets'/days'/slots'/rooms' choices never
  /// count.
  SukoonConflictResolutionV56?
  preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) => _preferred(
    keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
      presence,
      lighting,
      activity,
      mood,
      energy,
    ),
    useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
      presence,
      lighting,
      activity,
      mood,
      energy,
    ),
  );

  /// Leading share of this undecuple's choices, per mille (٠ with no
  /// choices there, ٥٠٠ on an even tie, ١٠٠٠ unanimous).
  int
  confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) => _confidence(
    keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
      presence,
      lighting,
      activity,
      mood,
      energy,
    ),
    useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
      roomName,
      label,
      minute,
      weekday,
      season,
      weather,
      timeBucket,
      presence,
      lighting,
      activity,
      mood,
      energy,
    ),
  );

  /// Confidence behind [suggestResolution] for [conflict] in
  /// [roomName] on [weekday]: that exact undecuple's record only.
  int confidencePermilleFor({
    required String roomName,
    required SukoonMergeConflictV56 conflict,
    required int weekday,
    required SukoonSeasonV65 season,
    required SukoonWeatherV65 weather,
    required SukoonTimeBucketV65 timeBucket,
    required SukoonPresenceV65 presence,
    required SukoonLightingV65 lighting,
    required SukoonActivityV65 activity,
    required SukoonMoodV65 mood,
    required SukoonEnergyV65 energy,
  }) =>
      confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
        roomName,
        conflict.label,
        conflict.minute,
        weekday,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
      );

  /// Record one explicit manual [resolution] for slot [label] at
  /// [minute] in room [roomName] on [weekday] (١–٧, wrapped);
  /// [atMinute] optionally stamps when the choice was made. This
  /// is the ONLY way the learner learns, and it teaches that
  /// (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy) undecuple
  /// only.
  void recordManualChoice({
    required String roomName,
    required String label,
    required int minute,
    required int weekday,
    required SukoonSeasonV65 season,
    required SukoonWeatherV65 weather,
    required SukoonTimeBucketV65 timeBucket,
    required SukoonPresenceV65 presence,
    required SukoonLightingV65 lighting,
    required SukoonActivityV65 activity,
    required SukoonMoodV65 mood,
    required SukoonEnergyV65 energy,
    required SukoonConflictResolutionV56 resolution,
    int? atMinute,
  }) {
    final int minuteOfDay = ((minute % 1440) + 1440) % 1440;
    final int day = sukoonNormalizeWeekdayV65(weekday);
    final String key = keyFor(
      roomName: roomName,
      label: label,
      minute: minuteOfDay,
      weekday: day,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
      presence: presence,
      lighting: lighting,
      activity: activity,
      mood: mood,
      energy: energy,
    );
    final List<int> counts = _byUndecuple.putIfAbsent(key, () => <int>[0, 0]);
    _undecupleMeta.putIfAbsent(
      key,
      () => (
        roomName,
        label,
        minuteOfDay,
        day,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
      ),
    );
    counts[resolution == SukoonConflictResolutionV56.keepTarget ? 0 : 1]++;
    _history.add(
      SukoonMergeChoiceRecordV65(
        roomName: roomName,
        label: label,
        minute: minuteOfDay,
        weekday: day,
        season: season,
        weather: weather,
        timeBucket: timeBucket,
        presence: presence,
        lighting: lighting,
        activity: activity,
        mood: mood,
        energy: energy,
        resolution: resolution,
        atMinute: atMinute == null ? null : ((atMinute % 1440) + 1440) % 1440,
      ),
    );
    if (atMinute != null) {
      _lastAtMinute = ((atMinute % 1440) + 1440) % 1440;
    }
  }

  /// The resolution this learner suggests for [conflict] in
  /// [roomName] on [weekday]: that exact undecuple's record only;
  /// null when it has none or is tied. No fallback across day,
  /// slot or room.
  SukoonConflictResolutionV56? suggestResolution({
    required String roomName,
    required SukoonMergeConflictV56 conflict,
    required int weekday,
    required SukoonSeasonV65 season,
    required SukoonWeatherV65 weather,
    required SukoonTimeBucketV65 timeBucket,
    required SukoonPresenceV65 presence,
    required SukoonLightingV65 lighting,
    required SukoonActivityV65 activity,
    required SukoonMoodV65 mood,
    required SukoonEnergyV65 energy,
  }) =>
      preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
        roomName,
        conflict.label,
        conflict.minute,
        weekday,
        season,
        weather,
        timeBucket,
        presence,
        lighting,
        activity,
        mood,
        energy,
      );

  /// Arabic explanation of what was learned for one undecuple,
  /// naming the room, the slot and the day: counts, the
  /// preference and its confidence — or honestly that this
  /// undecuple has learned nothing yet / its record is tied.
  String
  explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final String slot = '$label ${_fmtMinute(minute)}';
    final String day = sukoonWeekdayNameArV65(weekday);
    final String seasonName = sukoonSeasonNameArV65(season);
    final String weatherName = sukoonWeatherNameArV65(weather);
    final String timeBucketName = sukoonTimeBucketNameArV65(timeBucket);
    final String presenceName = sukoonPresenceNameArV65(presence);
    final String lightingName = sukoonLightingNameArV65(lighting);
    final String activityName = sukoonActivityNameArV65(activity);
    final String moodName = sukoonMoodNameArV65(mood);
    final String energyName = sukoonEnergyNameArV65(energy);
    final int total =
        totalChoicesForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
          roomName,
          label,
          minute,
          weekday,
          season,
          weather,
          timeBucket,
          presence,
          lighting,
          activity,
          mood,
          energy,
        );
    if (total == 0) {
      return 'لم يتعلّم دمج غرفة «$roomName» لخانة «$slot» يوم '
          '$day في $seasonName بطقس $weatherName في وقت $timeBucketName '
          'بحضور $presenceName بإضاءة $lightingName بنشاط $activityName بمزاج $moodName بطاقة $energyName بعد — '
          'اختر يدويًا وسيتذكّر ميلك فيها وحدها، لا في مزاج أو نشاط أو إضاءة أو حضور أو وقت أو طقس أو '
          'موسم أو يوم أو خانة أو غرفة أخرى';
    }
    final SukoonConflictResolutionV56? preferred =
        preferredResolutionForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
          roomName,
          label,
          minute,
          weekday,
          season,
          weather,
          timeBucket,
          presence,
          lighting,
          activity,
          mood,
          energy,
        );
    final String counts =
        'في غرفة «$roomName» لخانة «$slot» يوم $day في $seasonName '
        'بطقس $weatherName في وقت $timeBucketName بحضور $presenceName بإضاءة $lightingName بنشاط $activityName بمزاج $moodName بطاقة $energyName من '
        '${_arDigits(total)} اختيارات يدوية: إبقاء الهدف '
        '${_arDigits(keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(roomName, label, minute, weekday, season, weather, timeBucket, presence, lighting, activity, mood, energy))} '
        'مقابل استخدام المصدر '
        '${_arDigits(useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(roomName, label, minute, weekday, season, weather, timeBucket, presence, lighting, activity, mood, energy))}';
    if (preferred == null) {
      return 'تعلّم الدمج $counts — تعادل في هذه الغرفة وهذه '
          'الخانة وهذا اليوم وهذا الموسم وهذا الطقس وهذا الوقت وهذا الحضور وهذه الإضاءة وهذا النشاط وهذا المزاج، فلا ميل '
          'بعد وتحسم القواعد المعلنة';
    }
    final String side = preferred == SukoonConflictResolutionV56.keepTarget
        ? 'إبقاء الهدف'
        : 'استخدام المصدر';
    return 'تعلّم الدمج $counts — يميل في «$roomName» لخانة '
        '«$slot» يوم $day في $seasonName بطقس $weatherName في وقت '
        '$timeBucketName بحضور $presenceName بإضاءة $lightingName بنشاط $activityName بمزاج $moodName بطاقة $energyName إلى $side بثقة '
        '${_arDigits(confidencePermilleForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(roomName, label, minute, weekday, season, weather, timeBucket, presence, lighting, activity, mood, energy))} '
        'بالألف';
  }

  /// Arabic explanation for [roomName] on [weekday]: each learned
  /// slot that day named separately, or honestly that this room
  /// has learned nothing that day and bucket yet (other days and
  /// buckets never leak in).
  String
  explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    final List<(String, int)> slots = <(String, int)>[
      for (final (
            String room,
            String label,
            int minute,
            int d,
            SukoonSeasonV65 seasonOf,
            SukoonWeatherV65 weatherOf,
            SukoonTimeBucketV65 bucketOf,
            SukoonPresenceV65 presenceOf,
            SukoonLightingV65 lightingOf,
            SukoonActivityV65 activityOf,
            SukoonMoodV65 moodOf,
            SukoonEnergyV65 energyOf,
          )
          in _undecupleMeta.values)
        if (room == roomName &&
            d == day &&
            seasonOf == season &&
            weatherOf == weather &&
            bucketOf == timeBucket &&
            presenceOf == presence &&
            lightingOf == lighting &&
            activityOf == activity &&
            moodOf == mood &&
            energyOf == energy)
          (label, minute),
    ];
    if (slots.isEmpty) {
      return 'لم يتعلّم دمج غرفة «$roomName» يوم '
          '${sukoonWeekdayNameArV65(day)} في '
          '${sukoonSeasonNameArV65(season)} بطقس '
          '${sukoonWeatherNameArV65(weather)} في وقت '
          '${sukoonTimeBucketNameArV65(timeBucket)} بحضور '
          '${sukoonPresenceNameArV65(presence)} بإضاءة '
          '${sukoonLightingNameArV65(lighting)} بنشاط '
          '${sukoonActivityNameArV65(activity)} بمزاج '
          '${sukoonMoodNameArV65(mood)} بطاقة '
          '${sukoonEnergyNameArV65(energy)} بعد — كل خانة في '
          'ذلك اليوم والوقت والحضور والإضاءة والنشاط والمزاج والطاقة تتعلّم من اختياراتك فيها وحدها';
    }
    return <String>[
      for (final (String label, int minute) in slots)
        explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
          roomName,
          label,
          minute,
          day,
          season,
          weather,
          timeBucket,
          presence,
          lighting,
          activity,
          mood,
          energy,
        ),
    ].join('؛ ');
  }

  /// Arabic overview naming every learned (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy).
  String get explanationAr {
    if (_undecupleMeta.isEmpty) {
      return 'لم يتعلّم الدمج بعد في أي غرفة أو خانة أو يوم — '
          'كل أحد عشر تتعلّم من اختياراتك فيها وحدها';
    }
    return <String>[
      for (final (
            String room,
            String label,
            int minute,
            int day,
            SukoonSeasonV65 season,
            SukoonWeatherV65 weather,
            SukoonTimeBucketV65 timeBucket,
            SukoonPresenceV65 presence,
            SukoonLightingV65 lighting,
            SukoonActivityV65 activity,
            SukoonMoodV65 mood,
            SukoonEnergyV65 energy,
          )
          in _undecupleMeta.values)
        explanationArForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
          room,
          label,
          minute,
          day,
          season,
          weather,
          timeBucket,
          presence,
          lighting,
          activity,
          mood,
          energy,
        ),
    ].join('؛ ');
  }

  /// Forget one undecuple's choices; every other day, slot and room
  /// keeps theirs.
  void clearRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    String label,
    int minute,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final String key = keyFor(
      roomName: roomName,
      label: label,
      minute: minute,
      weekday: weekday,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
      presence: presence,
      lighting: lighting,
      activity: activity,
      mood: mood,
      energy: energy,
    );
    _byUndecuple.remove(key);
    _undecupleMeta.remove(key);
    final int day = sukoonNormalizeWeekdayV65(weekday);
    _history.removeWhere(
      (SukoonMergeChoiceRecordV65 r) =>
          r.roomName == roomName &&
          slotKeyFor(r.label, r.minute) == slotKeyFor(label, minute) &&
          r.weekday == day &&
          r.season == season &&
          r.weather == weather &&
          r.timeBucket == timeBucket &&
          r.presence == presence &&
          r.lighting == lighting &&
          r.activity == activity &&
          r.mood == mood &&
          r.energy == energy,
    );
  }

  /// Forget [roomName]'s choices on [weekday] only (all its slots
  /// that day and bucket); other buckets, days and rooms keep theirs.
  void clearRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
    String roomName,
    int weekday,
    SukoonSeasonV65 season,
    SukoonWeatherV65 weather,
    SukoonTimeBucketV65 timeBucket,
    SukoonPresenceV65 presence,
    SukoonLightingV65 lighting,
    SukoonActivityV65 activity,
    SukoonMoodV65 mood,
    SukoonEnergyV65 energy,
  ) {
    final int day = sukoonNormalizeWeekdayV65(weekday);
    final List<String> keys = <String>[
      for (final MapEntry<
            String,
            (
              String,
              String,
              int,
              int,
              SukoonSeasonV65,
              SukoonWeatherV65,
              SukoonTimeBucketV65,
              SukoonPresenceV65,
              SukoonLightingV65,
              SukoonActivityV65,
              SukoonMoodV65,
              SukoonEnergyV65,
            )
          >
          e
          in _undecupleMeta.entries)
        if (e.value.$1 == roomName &&
            e.value.$4 == day &&
            e.value.$5 == season &&
            e.value.$6 == weather &&
            e.value.$7 == timeBucket &&
            e.value.$8 == presence &&
            e.value.$9 == lighting &&
            e.value.$10 == activity &&
            e.value.$11 == mood &&
            e.value.$12 == energy)
          e.key,
    ];
    for (final String key in keys) {
      _byUndecuple.remove(key);
      _undecupleMeta.remove(key);
    }
    _history.removeWhere(
      (SukoonMergeChoiceRecordV65 r) =>
          r.roomName == roomName &&
          r.weekday == day &&
          r.season == season &&
          r.weather == weather &&
          r.timeBucket == timeBucket &&
          r.presence == presence &&
          r.lighting == lighting &&
          r.activity == activity &&
          r.mood == mood &&
          r.energy == energy,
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
              SukoonSeasonV65,
              SukoonWeatherV65,
              SukoonTimeBucketV65,
              SukoonPresenceV65,
              SukoonLightingV65,
              SukoonActivityV65,
              SukoonMoodV65,
              SukoonEnergyV65,
            )
          >
          e
          in _undecupleMeta.entries)
        if (e.value.$1 == roomName) e.key,
    ];
    for (final String key in keys) {
      _byUndecuple.remove(key);
      _undecupleMeta.remove(key);
    }
    _history.removeWhere(
      (SukoonMergeChoiceRecordV65 r) => r.roomName == roomName,
    );
  }

  /// Forget every recorded choice in every undecuple.
  void clear() {
    _byUndecuple.clear();
    _undecupleMeta.clear();
    _history.clear();
    _lastAtMinute = null;
  }
}

/// The result of [sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65]: the
/// merged schedule (inside [result]), one explained decision per
/// conflict, and how many conflicts the learned preference
/// decided ([learnedCount]).
class SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65 {
  const SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65({
    required this.result,
    required this.decisions,
    required this.learnedCount,
    this.roomName = '',
    this.weekday = DateTime.monday,
    this.season = SukoonSeasonV65.winter,
    this.weather = SukoonWeatherV65.clear,
    this.timeBucket = SukoonTimeBucketV65.morning,
    this.presence = SukoonPresenceV65.home,
    this.lighting = SukoonLightingV65.daylight,
    this.activity = SukoonActivityV65.rest,
    this.mood = SukoonMoodV65.calm,
    this.energy = SukoonEnergyV65.steady,
  });

  /// Target room this merge (and its learning) belongs to.
  final String roomName;

  /// Weekday this merge belongs to, ١–٧ (Mon–Sun).
  final int weekday;

  /// Season this merge belongs to.
  final SukoonSeasonV65 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV65 weather;

  /// Time bucket this merge belongs to — history never crosses
  /// buckets either.
  final SukoonTimeBucketV65 timeBucket;

  /// Presence this belongs to — history never crosses presence:
  /// guests never inherit what home learned.
  final SukoonPresenceV65 presence;

  /// Lighting this belongs to — history never crosses lighting:
  /// dim never inherits what daylight learned.
  final SukoonLightingV65 lighting;

  /// Activity this belongs to — history never crosses activity:
  /// cooking never inherits what rest learned.
  final SukoonActivityV65 activity;

  /// Mood this belongs to — history never crosses mood:
  /// stressed never inherits what calm learned.
  final SukoonMoodV65 mood;

  /// Energy this belongs to — history never crosses energy:
  /// low never inherits what peak learned.
  final SukoonEnergyV65 energy;

  /// Arabic weekday name, e.g. «السبت».
  String get weekdayName => sukoonWeekdayNameArV65(weekday);

  /// Arabic season name, e.g. «الصيف».
  String get seasonName => sukoonSeasonNameArV65(season);

  /// Arabic weather name, e.g. «ممطر».
  String get weatherName => sukoonWeatherNameArV65(weather);

  /// Arabic time-bucket name, e.g. «المساء».
  String get timeBucketName => sukoonTimeBucketNameArV65(timeBucket);

  /// Arabic presence name, e.g. «يوجد ضيوف».
  String get presenceName => sukoonPresenceNameArV65(presence);

  /// Arabic lighting name, e.g. «إضاءة خافتة».
  String get lightingName => sukoonLightingNameArV65(lighting);

  /// Arabic activity name, e.g. «طبخ».
  String get activityName => sukoonActivityNameArV65(activity);

  /// Arabic mood name, e.g. «هادئ».
  String get moodName => sukoonMoodNameArV65(mood);

  /// Arabic energy name, e.g. «مستقرة».
  String get energyName => sukoonEnergyNameArV65(energy);

  /// The underlying merge: merged slots, conflicts, counts.
  final SukoonScheduleMergeConflictsResultV56 result;

  /// One decision per conflict, in conflict order: learned,
  /// manual, or auto-rule — each with its Arabic reason.
  final List<SukoonMergeAutoDecisionV56> decisions;

  /// Conflicts decided by the (room, slot, day, season, weather, bucket, presence, lighting, activity, mood, energy) learned
  /// preference (≥٦٠٠‰ in that same undecuple).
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
  /// weather, time bucket, presence, lighting, activity, mood and energy.
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا يوم $weekdayName '
      'في $seasonName بطقس $weatherName في وقت $timeBucketName '
      'بحضور $presenceName بإضاءة $lightingName بنشاط $activityName بمزاج $moodName بطاقة $energyName: '
      'تعلّم ${_arDigits(learnedCount)} · '
      'قواعد ${_arDigits(autoCount)} · '
      'يدوي ${_arDigits(manualCount)}';
}

/// Merge [source] into [target] for room [roomName] on [weekday]
/// (١–٧, Mon–Sun), letting [learner]'s PER (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET, PRESENCE, LIGHTING, ACTIVITY, MOOD, ENERGY)
/// learned preference decide the conflicts it is confident about
/// in that same undecuple.
///
/// Per conflict, in order: an explicit entry in [resolutions]
/// (manual) always wins; else the learner's suggestion for
/// [roomName] AND that conflict's slot (label + minute) AND
/// [weekday], [season], [weather], [timeBucket], [presence], [lighting], [activity] and [mood] applies when
/// its confidence in that same undecuple is
/// ≥٦٠٠‰ — reported as a
/// [SukoonMergeAutoRuleV56.learnedPreference] decision whose
/// written Arabic reason names all ten — the room, the slot, the
/// day, the season, the weather and the time bucket — plus the
/// side, the confidence and that undecuple's counts; else the
/// announced auto [options] rules decide exactly as in
/// [sukoonScheduleMergeAutoV56]. Choices recorded for other
/// presences, buckets, days, slots or rooms never influence this merge —
/// no fallback of any kind. Nothing is silently overwritten:
/// every conflict yields one explained decision. Pure with
/// respect to the learner — this function reads it, never records
/// into it (recording is the sheet's confirm step; cancelling the
/// sheet teaches nothing).
SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65({
  required List<SukoonScheduleSlotV56> target,
  required List<SukoonScheduleSlotV56> source,
  required SukoonMergeLearnerV65 learner,
  required String roomName,
  required int weekday,
  required SukoonSeasonV65 season,
  required SukoonWeatherV65 weather,
  required SukoonTimeBucketV65 timeBucket,
  required SukoonPresenceV65 presence,
  required SukoonLightingV65 lighting,
  required SukoonActivityV65 activity,
  required SukoonMoodV65 mood,
  required SukoonEnergyV65 energy,
  SukoonMergeAutoOptionsV56 options = const SukoonMergeAutoOptionsV56(),
  Map<String, SukoonConflictResolutionV56> resolutions =
      const <String, SukoonConflictResolutionV56>{},
}) {
  final int day = sukoonNormalizeWeekdayV65(weekday);
  final String dayName = sukoonWeekdayNameArV65(day);
  final String seasonName = sukoonSeasonNameArV65(season);
  final String weatherName = sukoonWeatherNameArV65(weather);
  final String timeBucketName = sukoonTimeBucketNameArV65(timeBucket);
  final String presenceName = sukoonPresenceNameArV65(presence);
  final String lightingName = sukoonLightingNameArV65(lighting);
  final String activityName = sukoonActivityNameArV65(activity);
  final String moodName = sukoonMoodNameArV65(mood);
  final String energyName = sukoonEnergyNameArV65(energy);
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
            '$seasonName بطقس $weatherName في وقت $timeBucketName '
            'بحضور $presenceName بإضاءة $lightingName بنشاط $activityName بمزاج $moodName بطاقة $energyName',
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
      presence: presence,
      lighting: lighting,
      activity: activity,
      mood: mood,
      energy: energy,
    );
    final int confidence = learner.confidencePermilleFor(
      roomName: roomName,
      conflict: c,
      weekday: day,
      season: season,
      weather: weather,
      timeBucket: timeBucket,
      presence: presence,
      lighting: lighting,
      activity: activity,
      mood: mood,
      energy: energy,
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
          '$seasonName بطقس $weatherName في وقت $timeBucketName '
          'بحضور $presenceName بإضاءة $lightingName بنشاط $activityName بمزاج $moodName بطاقة $energyName من '
          'اختياراتك فيها ذلك اليوم والوقت والحضور والإضاءة والنشاط والمزاج: تميل إلى $side بثقة '
          '${_arDigits(confidence)} بالألف '
          '(${_arDigits(learner.keepTargetCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(roomName, c.label, c.minute, day, season, weather, timeBucket, presence, lighting, activity, mood, energy))} '
          'إبقاء مقابل '
          '${_arDigits(learner.useSourceCountForRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(roomName, c.label, c.minute, day, season, weather, timeBucket, presence, lighting, activity, mood, energy))} '
          'استخدام في هذه الغرفة وهذه الخانة وهذا اليوم وهذا الموسم '
          'وهذا الطقس وهذا الوقت وهذا الحضور وهذه الإضاءة وهذا النشاط وهذا المزاج)',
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
  return SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65(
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
    presence: presence,
    lighting: lighting,
    activity: activity,
    mood: mood,
    energy: energy,
  );
}

/// Room schedule merge that learns PER (ROOM, SLOT, WEEKDAY, SEASON, WEATHER, TIME BUCKET, PRESENCE, LIGHTING, ACTIVITY, MOOD, ENERGY) from
/// manual choices.
///
/// Solid calm surface naming the target [roomName] and [weekday]:
/// what the learner has learned in this room that day, slot by
/// slot ([SukoonMergeLearnerV65.explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy]),
/// conflict / addition / learned counts for this merge, and
/// «مراجعة الدمج والتعلّم» opening the sheet. The sheet lists
/// every conflict (target line vs source line) pre-decided by
/// that undecuple's learned preference (≥٦٠٠‰, reason naming the
/// room, the slot and the day) or the announced auto rules —
/// each with its Arabic reason — and per-conflict choice chips
/// «إبقاء الهدف» / «استخدام المصدر» (≥٤٨px, keyboard-focusable,
/// semantics selected) to override; manual always wins.
/// «تأكيد الدمج» records ONLY the chips the user actually
/// touched into [learner] under [roomName], that slot, [weekday] and [presence] (defaults never teach — no self-reinforcing loop),
/// applies through [onApply] exactly once; «إلغاء» discards and
/// nothing fires or is learned.
class SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65
    extends StatefulWidget {
  const SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65({
    super.key,
    required this.target,
    required this.source,
    required this.learner,
    required this.roomName,
    required this.weekday,
    required this.season,
    required this.weather,
    required this.timeBucket,
    required this.presence,
    required this.lighting,
    required this.activity,
    required this.mood,
    required this.energy,
    required this.onApply,
    this.sourceRoomName,
    this.dark = false,
  });

  /// Target room slots (kept unless a conflict resolves away).
  final List<SukoonScheduleSlotV56> target;

  /// Source room slots being merged in.
  final List<SukoonScheduleSlotV56> source;

  /// The per (room, slot, weekday, season, weather, time bucket, presence, lighting, activity, mood, energy)
  /// learner: read for this
  /// undecuple's suggestions, written on confirm with the user's
  /// explicit chip choices only, under [roomName], that slot,
  /// [weekday], [season], [weather], [timeBucket], [presence], [lighting], [activity] and [mood].
  final SukoonMergeLearnerV65 learner;

  /// Target room name — learning, confidence and reasons are
  /// scoped to this room, each slot, [weekday], [season],
  /// [weather], [timeBucket], [presence], [lighting], [activity] and [mood] alone.
  final String roomName;

  /// Weekday this merge belongs to, ١–٧ (Mon–Sun, wrapped).
  final int weekday;
  final SukoonSeasonV65 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV65 weather;

  /// Time bucket this merge belongs to — learning, confidence and
  /// reasons are scoped to this bucket alone (derive it with
  /// [sukoonTimeBucketForMinuteV65]).
  final SukoonTimeBucketV65 timeBucket;

  /// Presence this belongs to — history never crosses presence:
  /// guests never inherit what home learned.
  final SukoonPresenceV65 presence;

  /// Lighting this belongs to — history never crosses lighting:
  /// dim never inherits what daylight learned.
  final SukoonLightingV65 lighting;

  /// Activity this belongs to — history never crosses activity:
  /// cooking never inherits what rest learned.
  final SukoonActivityV65 activity;

  /// Mood this belongs to — history never crosses mood:
  /// stressed never inherits what calm learned.
  final SukoonMoodV65 mood;

  /// Energy this belongs to — history never crosses energy:
  /// low never inherits what peak learned.
  final SukoonEnergyV65 energy;

  /// Optional source room name, shown on the surface when given.
  final String? sourceRoomName;

  /// Fires once per confirmed merge with the full learn result
  /// (merged slots inside `result`, explained decisions,
  /// learnedCount, weekday).
  final ValueChanged<
    SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
  >
  onApply;
  final bool dark;

  @override
  State<
    SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65
  >
  createState() =>
      _SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65State();
}

class _SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65State
    extends
        State<
          SukoonRoomScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65
        > {
  SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65?
  _lastApplied;

  int get _day => sukoonNormalizeWeekdayV65(widget.weekday);
  String get _dayName => sukoonWeekdayNameArV65(_day);

  SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
  get _preview =>
      sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
        target: widget.target,
        source: widget.source,
        learner: widget.learner,
        roomName: widget.roomName,
        weekday: _day,
        season: widget.season,
        weather: widget.weather,
        timeBucket: widget.timeBucket,
        presence: widget.presence,
        lighting: widget.lighting,
        activity: widget.activity,
        mood: widget.mood,
        energy: widget.energy,
      );

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65?
    result =
        await showModalBottomSheet<
          SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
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
            presence: widget.presence,
            lighting: widget.lighting,
            activity: widget.activity,
            mood: widget.mood,
            energy: widget.energy,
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
    final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
    preview = _preview;
    final String summary =
        'يوم $_dayName في ${sukoonSeasonNameArV65(widget.season)} '
        'بطقس ${sukoonWeatherNameArV65(widget.weather)} في وقت '
        '${sukoonTimeBucketNameArV65(widget.timeBucket)} بحضور '
        '${sukoonPresenceNameArV65(widget.presence)} بإضاءة '
        '${sukoonLightingNameArV65(widget.lighting)} بنشاط '
        '${sukoonActivityNameArV65(widget.activity)} بمزاج '
        '${sukoonMoodNameArV65(widget.mood)} · تعارضات '
        '${_arDigits(preview.conflicts.length)} · '
        'يُضاف ${_arDigits(preview.result.addedCount)} · '
        'سيحسم التعلّم ${_arDigits(preview.learnedCount)}';

    return Container(
      key: const ValueKey<String>('room-schedule-merge-learn-day-v65'),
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
            label: widget.learner
                .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                  widget.roomName,
                  _day,
                  widget.season,
                  widget.weather,
                  widget.timeBucket,
                  widget.presence,
                  widget.lighting,
                  widget.activity,
                  widget.mood,
                  widget.energy,
                ),
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'merge-learn-day-surface-explanation-v65',
                ),
                widget.learner
                    .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                      widget.roomName,
                      _day,
                      widget.season,
                      widget.weather,
                      widget.timeBucket,
                      widget.presence,
                      widget.lighting,
                      widget.activity,
                      widget.mood,
                      widget.energy,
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
                key: const ValueKey<String>('merge-learn-day-summary-v65'),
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
            buttonKey: const ValueKey<String>('merge-learn-day-open-v65'),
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
                  key: const ValueKey<String>('merge-learn-day-applied-v65'),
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
/// chips under (room, slot, weekday, season, weather, time bucket, presence, lighting, activity, mood, energy) and applies, cancel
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
    required this.presence,
    required this.lighting,
    required this.activity,
    required this.mood,
    required this.energy,
    required this.dark,
  });

  final List<SukoonScheduleSlotV56> target;
  final List<SukoonScheduleSlotV56> source;
  final SukoonMergeLearnerV65 learner;
  final String roomName;
  final int weekday;
  final SukoonSeasonV65 season;

  /// Weather the choice/merge belongs to — history never crosses
  /// weather either.
  final SukoonWeatherV65 weather;
  final SukoonTimeBucketV65 timeBucket;

  /// Presence this belongs to — history never crosses presence:
  /// guests never inherit what home learned.
  final SukoonPresenceV65 presence;

  /// Lighting this belongs to — history never crosses lighting:
  /// dim never inherits what daylight learned.
  final SukoonLightingV65 lighting;

  /// Activity this belongs to — history never crosses activity:
  /// cooking never inherits what rest learned.
  final SukoonActivityV65 activity;

  /// Mood this belongs to — history never crosses mood:
  /// stressed never inherits what calm learned.
  final SukoonMoodV65 mood;

  /// Energy this belongs to — history never crosses energy:
  /// low never inherits what peak learned.
  final SukoonEnergyV65 energy;
  final bool dark;

  @override
  State<_MergeLearnDaySheetBody> createState() =>
      _MergeLearnDaySheetBodyState();
}

class _MergeLearnDaySheetBodyState extends State<_MergeLearnDaySheetBody> {
  late final SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65
  _preview =
      sukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyV65(
        target: widget.target,
        source: widget.source,
        learner: widget.learner,
        roomName: widget.roomName,
        weekday: widget.weekday,
        season: widget.season,
        weather: widget.weather,
        timeBucket: widget.timeBucket,
        presence: widget.presence,
        lighting: widget.lighting,
        activity: widget.activity,
        mood: widget.mood,
        energy: widget.energy,
      );
  late final Map<String, SukoonConflictResolutionV56> _resolutions =
      <String, SukoonConflictResolutionV56>{
        for (final SukoonMergeAutoDecisionV56 d in _preview.decisions)
          d.conflict.key: d.conflict.resolution,
      };
  final Set<String> _touched = <String>{};

  String get _dayName => sukoonWeekdayNameArV65(widget.weekday);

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
        presence: widget.presence,
        lighting: widget.lighting,
        activity: widget.activity,
        mood: widget.mood,
        energy: widget.energy,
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
    final List<SukoonMergeAutoDecisionV56>
    decisions = <SukoonMergeAutoDecisionV56>[
      for (final SukoonMergeConflictV56 conflict in _preview.conflicts)
        if (_touched.contains(conflict.key))
          SukoonMergeAutoDecisionV56(
            conflict: conflict.copyWith(resolution: _resolutions[conflict.key]),
            rule: SukoonMergeAutoRuleV56.manualChoice,
            reasonAr:
                'اختيارك اليدوي — سُجّل الآن ليتعلّم دمج غرفة '
                '«${widget.roomName}» لخانة '
                '«${conflict.label} ${conflict.target.timeLabel}» '
                'يوم $_dayName في '
                '${sukoonSeasonNameArV65(widget.season)} بطقس '
                '${sukoonWeatherNameArV65(widget.weather)} في وقت '
                '${sukoonTimeBucketNameArV65(widget.timeBucket)} بحضور '
                '${sukoonPresenceNameArV65(widget.presence)} بإضاءة '
                '${sukoonLightingNameArV65(widget.lighting)} بنشاط '
                '${sukoonActivityNameArV65(widget.activity)} بمزاج '
                '${sukoonMoodNameArV65(widget.mood)} ميلك '
                'فيها ذلك اليوم والوقت والحضور والإضاءة والنشاط والمزاج وحدهم',
            roomName: widget.roomName,
          )
        else
          _decisionFor(conflict)!,
    ];
    Navigator.of(context).pop(
      SukoonScheduleMergeLearnPerRoomSlotDaySeasonWeatherTimePresenceLightingActivityMoodEnergyResultV65(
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
        presence: widget.presence,
        lighting: widget.lighting,
        activity: widget.activity,
        mood: widget.mood,
        energy: widget.energy,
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
          'merge-learn-day-chip-v65-$index-'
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
        'يوم $_dayName في ${sukoonSeasonNameArV65(widget.season)} '
        'بطقس ${sukoonWeatherNameArV65(widget.weather)} في وقت '
        '${sukoonTimeBucketNameArV65(widget.timeBucket)} بحضور '
        '${sukoonPresenceNameArV65(widget.presence)} بإضاءة '
        '${sukoonLightingNameArV65(widget.lighting)} بنشاط '
        '${sukoonActivityNameArV65(widget.activity)} بمزاج '
        '${sukoonMoodNameArV65(widget.mood)} · تعارضات '
        '${_arDigits(_preview.conflicts.length)} · '
        'يُضاف ${_arDigits(_preview.result.addedCount)} · '
        'حسمه التعلّم ${_arDigits(_preview.learnedCount)}';
    return _sheetShell(
      bodyKey: const ValueKey<String>('merge-learn-day-sheet-v65'),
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
          label: widget.learner
              .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                widget.roomName,
                widget.weekday,
                widget.season,
                widget.weather,
                widget.timeBucket,
                widget.presence,
                widget.lighting,
                widget.activity,
                widget.mood,
                widget.energy,
              ),
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('merge-learn-day-explanation-v65'),
              widget.learner
                  .explanationArForRoomDaySeasonWeatherTimePresenceLightingActivityMoodEnergy(
                    widget.roomName,
                    widget.weekday,
                    widget.season,
                    widget.weather,
                    widget.timeBucket,
                    widget.presence,
                    widget.lighting,
                    widget.activity,
                    widget.mood,
                    widget.energy,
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
              key: const ValueKey<String>('merge-learn-day-sheet-summary-v65'),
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
            key: const ValueKey<String>('merge-learn-day-none-v65'),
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
              key: ValueKey<String>('merge-learn-day-title-v65-$i'),
              'خانة ${_preview.conflicts[i].label} '
              '${_preview.conflicts[i].target.timeLabel} — يوم $_dayName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.ink)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.5),
            ),
            const SizedBox(height: 4),
            Text(
              key: ValueKey<String>('merge-learn-day-target-v65-$i'),
              'الهدف: ${_preview.conflicts[i].target.line}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted),
            ),
            Text(
              key: ValueKey<String>('merge-learn-day-source-v65-$i'),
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
                    key: ValueKey<String>('merge-learn-day-reason-v65-$i'),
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
                buttonKey: const ValueKey<String>('merge-learn-day-cancel-v65'),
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
                  'merge-learn-day-confirm-v65',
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
// 4. Undo island — eighteen stages, always-visible counter naming the stage
// ---------------------------------------------------------------------------

/// Compact stage thresholds for [SukoonUndoSwipePreview18V65]:
/// one stage per ٢٤px of drag, eighteen stages by ٤٣٢px — tighter
/// than gen-24's ٢٦px steps so eighteen stages fit a phone swipe.
const List<double> sukoonUndoStageThresholdsV65 = <double>[
  24,
  48,
  72,
  96,
  120,
  144,
  168,
  192,
  216,
  240,
  264,
  288,
  312,
  336,
  360,
  384,
  408,
  432,
];

/// Arabic ordinal stage names, index = stage count ٠–١٨:
/// «لا مرحلة»، «الأولى» … «العاشرة» … «السابعة عشرة».
const List<String> sukoonUndoStageOrdinalNamesArV65 = <String>[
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
  'الرابعة عشرة',
  'الخامسة عشرة',
  'السادسة عشرة',
  'السابعة عشرة',
  'الثامنة عشرة',
];

/// Steps previewed at drag distance [absDx] with [available]
/// steps existing: approaching the first threshold previews one
/// (so the finger sees what is coming), past it the count is the
/// number of compact thresholds passed, capped by eighteen and by
/// what actually exists. Pure — the island commits exactly this
/// count on release.
int sukoonUndoPreviewStepsV65({required double absDx, required int available}) {
  if (available <= 0) return 0;
  int wanted = 1;
  for (final double threshold in sukoonUndoStageThresholdsV65) {
    if (absDx > threshold) wanted++;
  }
  if (wanted > 1) wanted--;
  return math.min(math.min(wanted, 18), available);
}

/// Arabic name of the current [stage] (٠–١٨) for the counter
/// chip: the abbreviated [actionLabel] of the deepest previewed
/// stage when given («حذف»), else its ordinal («الثالثة»); stage
/// ٠ is «جاهز». Pure.
String sukoonUndoStageNameV65(int stage, {String? actionLabel}) {
  final int clamped = stage.clamp(0, 18);
  if (clamped == 0) return 'جاهز';
  final String label = (actionLabel ?? '').trim();
  if (label.isNotEmpty) return sukoonAbbreviateActionLabelV56(label);
  return sukoonUndoStageOrdinalNamesArV65[clamped];
}

/// Counter chip text naming the current stage inside itself:
/// «٠/١٨ · جاهز» at rest, «٣/١٨ · حذف» while previewing three
/// stages whose deepest is a delete, «١٧/١٨ · فتح» at the
/// cap. Pure.
String sukoonUndoCounterTextV65({required int stage, String? actionLabel}) {
  final int clamped = stage.clamp(0, 18);
  return '${_arDigits(clamped)}/١٨ · '
      '${sukoonUndoStageNameV65(clamped, actionLabel: actionLabel)}';
}

/// The undo island that previews one to EIGHTEEN stages before
/// committing, with an always-visible counter that names the
/// current stage.
///
/// Swipe toward the reading end to preview undo stages, the
/// reverse swipe previews redo: compact thresholds
/// ٢٤ / ٤٨ / ٧٢ / ٩٦ / ١٢٠ / ١٤٤ / ١٦٨ / ١٩٢ / ٢١٦ / ٢٤٠ / ٢٦٤ / ٢٨٨ / ٣١٢ / ٣٣٦ / ٣٦٠ / ٣٨٤ / ٤٣٢px
/// grow the preview one stage at a time (abbreviated action
/// names, capped by what exists), releasing past ٢٤px commits
/// EXACTLY the previewed count through [onUndoSteps] /
/// [onRedoSteps], releasing short of it cancels. The counter
/// chip is always visible — «٠/١٨ · جاهز» at rest — and names
/// the current stage inside itself («٣/١٨ · حذف»), updating live
/// during the drag, with semantics «المرحلة ٣ من ١٨: حذف». The
/// visual offset is clamped ([maxOffsetPx]) so a ٤٠٠px+ swipe
/// never pushes the ٩٢٪ island into clipping. RTL and LTR both
/// honoured; keyboard arrows commit one step each way; the
/// تراجع / إعادة buttons are ≥٤٨px targets.
class SukoonUndoSwipePreview18V65 extends StatefulWidget {
  const SukoonUndoSwipePreview18V65({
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
  static const double commitThreshold = 24;

  /// All eighteen compact stage thresholds, in order (٢٤px steps).
  static const List<double> stageThresholds = sukoonUndoStageThresholdsV65;

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  /// Visual offset cap in px: the island never translates further,
  /// so a ٤٠٠px+ swipe cannot push it into clipping.
  static const double maxOffsetPx = 256 * 0.08;

  @override
  State<SukoonUndoSwipePreview18V65> createState() =>
      _SukoonUndoSwipePreview18V65State();
}

class _SukoonUndoSwipePreview18V65State
    extends State<SukoonUndoSwipePreview18V65> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview18V65');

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
    // Measured drag may run past the eighteen-stage threshold; the
    // VISUAL offset is capped separately in build.
    return (global.dx - start.dx).clamp(-640, 640);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    // The previewed count is computed BEFORE resetting the drag,
    // so release commits exactly what the counter was showing.
    final bool towardEnd = rtl ? dx < 0 : dx > 0;
    final int steps = sukoonUndoPreviewStepsV65(
      absDx: dx.abs(),
      available: towardEnd ? _undoTargets.length : _redoTargets.length,
    );
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview18V65.commitThreshold) return;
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
  /// «، », so all eighteen stages fit the island without clipping.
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

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 18
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 18).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview18V65.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview18V65.commitThreshold;
    final List<SukoonUndoEntryV49> targets = towardEnd
        ? undoTargets
        : redoTargets;
    final int steps = sukoonUndoPreviewStepsV65(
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
    // «٠/١٨ · جاهز» at rest, «٣/١٨ · حذف» mid-drag — the name is
    // the deepest previewed stage's action.
    final int counterStage = showPreview ? steps : 0;
    final String? counterAction = counterStage > 0 && targets.isNotEmpty
        ? targets[math.min(counterStage, targets.length) - 1].label
        : null;
    final String counterText = sukoonUndoCounterTextV65(
      stage: counterStage,
      actionLabel: counterAction,
    );
    final String counterSemantics =
        'المرحلة ${_arDigits(counterStage)} من ١٨: '
        '${sukoonUndoStageNameV65(counterStage, actionLabel: counterAction)}';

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
              key: const ValueKey<String>('undo-swipe-preview18-v65'),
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
                // Offset clamped: a eighteen-stage swipe never pushes the
                // ٩٢٪ island into clipping.
                offset: Offset(
                  (_dragDx.clamp(-256, 256) * 0.08).clamp(
                    -SukoonUndoSwipePreview18V65.maxOffsetPx,
                    SukoonUndoSwipePreview18V65.maxOffsetPx,
                  ),
                  0,
                ),
                child: Container(
                  key: const ValueKey<String>('undo-swipe18-island-v65'),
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
                                    'undo-swipe18-headline-v65',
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
                                    'undo-swipe18-subline-v65',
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
                                  'undo-swipe18-counter-v65',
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
                                    'undo-swipe18-counter-text-v65',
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
                                      'undo-swipe18-row-v65-$i',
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
                      // Mini stage dots: eighteen seeds, filled to the
                      // previewed stage — a glanceable depth gauge.
                      ExcludeSemantics(
                        child: Row(
                          key: const ValueKey<String>(
                            'undo-swipe18-mini-dots-v65',
                          ),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            for (int i = 1; i <= 18; i++) ...<Widget>[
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
                            'undo-swipe18-preview-strip-v65',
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
                                    'undo-swipe18-preview-text-v65',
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
                                  'undo-swipe18-preview-hint-v65',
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
                          'اسحب للمعاينة — أبعد لثماني عشرة مرحلة',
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
                                'undo-swipe18-undo-v65',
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
                                'undo-swipe18-redo-v65',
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
// Audit — the gen-26 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v65 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the sixteen-room island, the
/// undo island and the two sheets are the functional-glass
/// surfaces), one sage accent (gold seed is a micro shape), every
/// state present, smallest target 48, body line-height 1.8.
/// [passes] is the ship gate (audit ≤ ٥/٣٠).
abstract final class SukoonControlAuditV65 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'جزيرة انتقال حي لست عشرة غرفة في صفين متوازنين (ثماني وثماني خلايا)',
    'نطاق مقارنة أربع فترات بتصدير حزمة خمسة عشر ملفًا مع قوالب اقتباس ومؤلفين وإشعارات ومكونات خارجية عربية ومانيفست',
    'دمج جدول غرف يتعلّم لكل غرفة وخانة ويوم وموسم وطقس ووقت وحضور وإضاءة ونشاط ومزاج وطاقة على حدة ويفسّر قراره بأسمائها الأحد عشر',
    'جزيرة تراجع بمعاينة مدمجة حتى ثماني عشرة مرحلة وعدّاد ظاهر يسمّي المرحلة',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المعيشة: صباح ← عمل · ٢٣٫٠° — الغرف الست عشرة تنتقل الآن معًا',
      'تم تصدير الحزمة: README.md + CHANGELOG.md + CONTRIBUTING.md + '
          'SECURITY.md + CODE_OF_CONDUCT.md + SUPPORT.md + '
          'GOVERNANCE.md + FUNDING.yml + CITATION.cff + AUTHORS.md + '
          'NOTICE.md + '
          'data.csv + '
          'manifest.json',
      'تعلّم في غرفة «النوم» لخانة «صباحًا ٧:٠٠» يوم السبت في الصيف '
          'بطقس حار في وقت الصباح بحضور يوجد ضيوف بإضاءة خافتة بنشاط طبخ بمزاج هادئ: تميل إلى إبقاء الهدف بثقة ٨٠٠ بالألف',
      'التراجع ١٧ خطوة (١٧/١٨ · مزامنة): حفظ، تصدير، أرشفة، ضغط، '
          'تسمية، حذف، نقل، إنشاء، إعدادات، حرارة، فتح، بدء، إغلاق، نسخ، مزامنة، حفظ، فتح',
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

  /// Live audit verdict for the gen-26 controls composition.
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
