// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v56 — controls, generation seventeen.
///
/// Each editor grows one dimension: the live scene island now
/// carries SEVEN rooms in TWO ROWS (four + three compact cells,
/// [sukoonSevenRoomTransitionV56] computes every room's progress /
/// current temperature / in-transition state at one minute and
/// says whether all seven are transitioning together; long room
/// names abbreviated on the cell so nothing clips, and tapping a
/// cell names that room in full in the island); the four-period
/// range compare exports a self-describing BUNDLE — an Arabic
/// `README.md` explaining the files, an Arabic `CHANGELOG.md`
/// recording what this bundle contains, and now an Arabic
/// `CONTRIBUTING.md` explaining how to contribute to / verify the
/// bundle, plus CSV + Markdown + `manifest.json` whose checksums
/// cover README, CHANGELOG and CONTRIBUTING too
/// ([sukoonCompareBundleContributingV56], deterministic: no
/// timestamp, no randomness; [sukoonVerifyBundleManifestV56]
/// catches a tampered README, CHANGELOG or CONTRIBUTING; the
/// FNV-1a checksum is an integrity tag, NOT a cryptographic
/// signature) through one host-adapter callback, the library
/// itself writing no files; the room schedule merge LEARNS PER
/// ROOM + SLOT ([SukoonMergeLearnerPerRoomSlotV56] /
/// [sukoonScheduleMergeLearnPerRoomSlotV56]: separate confidence
/// and history for each (room, slot) pair, a learned preference
/// at ≥٦٠٠‰ confidence IN THAT ROOM AND SLOT decides with a
/// written Arabic reason naming the room and the slot, manual
/// choices always win, cancelling teaches nothing, otherwise the
/// announced auto rules decide) with a choice sheet before
/// anything is applied; and the undo island previews one to NINE
/// steps on compact thresholds ٤٨ / ٩٦ / ١٤٤ / ١٩٢ / ٢٤٠ / ٢٨٨ /
/// ٣٣٦ / ٣٨٤ / ٤٣٢px with ABBREVIATED action labels and a visible
/// counter chip («٥/٩») that updates during the drag, committing
/// exactly the previewed steps.
///
/// Anti-slop, unchanged: calm solid surfaces (functional glass only on
/// the islands and the sheets), one sage accent, the gold seed as a
/// micro shape only, no glow, no gradient, no gradient text, no emoji
/// icons, petal corner (three generous corners, one tight bottom-end
/// notch trailing the reading direction), Arabic RTL first, body
/// line-height 1.8, no letter-spacing on Arabic, every tap target at
/// least 48 logical px. [SukoonControlAuditV56] re-verifies the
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

/// Version stamp for v56 controls (generation seventeen).
const String sukoonControlsV56Version = '56.0.0';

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

/// Abbreviated room label for the seven-room island cells: names
/// up to [maxRunes] runes pass through; longer names drop a
/// leading «غرفة » and, if still long, clip with «…» so the two
/// compact rows (four + three cells) never clip the island. The
/// full name stays in semantics and in the island's selected-room
/// line.
String sukoonAbbreviateRoomLabelV56(String name, {int maxRunes = 9}) {
  String label = name.trim();
  if (label.runes.length > maxRunes && label.startsWith('غرفة ')) {
    label = label.substring('غرفة '.length).trim();
  }
  final List<int> runes = label.runes.toList();
  if (runes.length <= maxRunes) return label;
  final String firstWord = label.split(RegExp(r'\s+')).first;
  if (firstWord.runes.length < maxRunes) return '$firstWord…';
  return '${String.fromCharCodes(runes.take(maxRunes - 1))}…';
}

/// Abbreviated action label for the nine-stage undo island:
/// known long forms shorten («إعادة تسمية» → «تسمية»، «إنشاء ملف»
/// → «إنشاء») and anything else keeps its first word, clipped to
/// seven runes — nine stages fit one compact preview line. The
/// full label stays in the headline and semantics.
String sukoonAbbreviateActionLabelV56(String label) {
  const Map<String, String> known = <String, String>{
    'إعادة تسمية': 'تسمية',
    'إنشاء ملف': 'إنشاء',
    'إنشاء مجلد': 'إنشاء',
    'نقل مجلد': 'نقل',
    'نقل ملف': 'نقل',
    'حذف ملف': 'حذف',
    'حذف مجلد': 'حذف',
    'ضغط أرشيف': 'ضغط',
    'أرشفة صور': 'أرشفة',
    'تصدير نسخة': 'تصدير',
    'حفظ نسخة': 'حفظ',
    'تعديل إعدادات': 'إعدادات',
    'تغيير درجة الحرارة': 'حرارة',
  };
  final String trimmed = label.trim();
  final String? short = known[trimmed];
  if (short != null) return short;
  final String first = trimmed.split(RegExp(r'\s+')).first;
  final List<int> runes = first.runes.toList();
  if (runes.length <= 7) return first;
  return '${String.fromCharCodes(runes.take(6))}…';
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
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonSeedButtonV56');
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
// 1. Seven-room live scene island — seven rooms, two rows (4 + 3)
// ---------------------------------------------------------------------------

/// One room's single scene transition for
/// [SukoonSevenRoomLiveIslandV56]: from [fromScene] at [fromTemp]°
/// to [toScene] at [toTemp]°, starting at [startMinute] (minute of
/// day, ٠–١٤٣٩) and ramping linearly over [durationMinutes].
class SukoonRoomSceneV56 {
  const SukoonRoomSceneV56({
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

  SukoonRoomSceneV56 copyWith({
    String? name,
    String? fromScene,
    String? toScene,
    double? fromTemp,
    double? toTemp,
    int? startMinute,
    int? durationMinutes,
  }) => SukoonRoomSceneV56(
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
      other is SukoonRoomSceneV56 &&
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
      'SukoonRoomSceneV56($name, $fromScene→$toScene, '
      '$fromTemp°→$toTemp°, start $startMinute, $durationMinutes min)';
}

/// One room's live transition state at a minute, from
/// [sukoonSevenRoomTransitionV56].
class SukoonRoomTransitionStateV56 {
  const SukoonRoomTransitionStateV56({
    required this.room,
    required this.progress,
    required this.currentTemp,
    required this.inTransition,
    required this.elapsedMinutes,
    required this.remainingMinutes,
    required this.minutesToStart,
  });

  /// The room this state describes.
  final SukoonRoomSceneV56 room;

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

  /// True once the ramp has fully landed on [SukoonRoomSceneV56.toScene].
  bool get isDone => progress >= 1 && !inTransition;

  /// True before the ramp starts.
  bool get isPending => progress <= 0 && !inTransition;

  /// Arabic one-liner: «المعيشة: صباح ← عمل · ٢٣٫٠°».
  String get line =>
      '${room.name}: ${room.fromScene} ← ${room.toScene} · '
      '${_fmtTemp(currentTemp)}°';

  /// Abbreviated-name variant of [line] for the seven-room island:
  /// «الأطفال: لعب ← مذاكرة · ٢١٫٥°» with long names shortened by
  /// [sukoonAbbreviateRoomLabelV56] so the row never clips.
  String get shortLine =>
      '${sukoonAbbreviateRoomLabelV56(room.name)}: '
      '${room.fromScene} ← ${room.toScene} · ${_fmtTemp(currentTemp)}°';

  @override
  bool operator ==(Object other) =>
      other is SukoonRoomTransitionStateV56 &&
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
      'SukoonRoomTransitionStateV56(${room.name}, '
      'progress: $progress, temp: $currentTemp, '
      'inTransition: $inTransition)';
}

/// All rooms' live transition state at one minute, from
/// [sukoonSevenRoomTransitionV56] — normally seven rooms, but the
/// computation is honest for any count.
class SukoonSevenRoomTransitionV56 {
  const SukoonSevenRoomTransitionV56({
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
      return states.length == 7
          ? 'الغرف السبع تنتقل الآن معًا'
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
      other is SukoonSevenRoomTransitionV56 &&
      other.nowMinute == nowMinute &&
      _listEq(other.states, states);

  @override
  int get hashCode => Object.hash(nowMinute, Object.hashAll(states));

  @override
  String toString() =>
      'SukoonSevenRoomTransitionV56(now: $nowMinute, '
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
SukoonSevenRoomTransitionV56 sukoonSevenRoomTransitionV56({
  required List<SukoonRoomSceneV56> rooms,
  required int nowMinute,
}) {
  final int now = ((nowMinute % 1440) + 1440) % 1440;
  final List<SukoonRoomTransitionStateV56> states =
      <SukoonRoomTransitionStateV56>[];
  for (final SukoonRoomSceneV56 room in rooms) {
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
      SukoonRoomTransitionStateV56(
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
  return SukoonSevenRoomTransitionV56(
    states: List<SukoonRoomTransitionStateV56>.unmodifiable(states),
    nowMinute: now,
  );
}

/// Seven rooms' live transitions inside ONE black island, laid
/// out in TWO ROWS (four cells + three cells).
///
/// The island (٩٢٪ width, centred, never clipped) puts the compact
/// room cells in two rows under the
/// [SukoonSevenRoomTransitionV56.summary] header: abbreviated name,
/// «٢٣٫٠° · ٧٥٪» and its own sage progress bar per cell, so seven
/// rooms stay compact with no clipping. Each cell is a ≥٤٨px tap
/// target (tap, Enter/Space; semantics button + selected, full
/// «صباح ← عمل» line in semantics) firing [onRoomTap] with the
/// room index; the tapped cell stays selected and the island
/// names that room IN FULL with its scene line and state. Honest
/// for fewer/more than seven rooms — cells chunk four per row,
/// so seven is exactly ٤ + ٣.
class SukoonSevenRoomLiveIslandV56 extends StatefulWidget {
  const SukoonSevenRoomLiveIslandV56({
    super.key,
    required this.rooms,
    required this.nowMinute,
    this.onRoomTap,
    this.dark = false,
  });

  /// The rooms transitioning (normally seven, shown ٤ + ٣).
  final List<SukoonRoomSceneV56> rooms;

  /// Minute of day carrying the live island.
  final int nowMinute;

  /// Fires with the tapped room's index in [rooms].
  final ValueChanged<int>? onRoomTap;
  final bool dark;

  @override
  State<SukoonSevenRoomLiveIslandV56> createState() =>
      _SukoonSevenRoomLiveIslandV56State();
}

class _SukoonSevenRoomLiveIslandV56State
    extends State<SukoonSevenRoomLiveIslandV56> {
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
    () => FocusNode(debugLabel: 'SukoonSevenRoomLiveIslandV56-$index'),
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

  /// One compact room cell in the two-row (٤ + ٣) island grid:
  /// abbreviated name, temperature + percent, sage progress bar.
  /// Full name/scene/state stay in semantics and the selected line.
  Widget _roomCell(
    SukoonV28Palette p,
    int index,
    SukoonRoomTransitionStateV56 s,
  ) {
    final bool selected = index == _selected;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.28)!;
    final String state = _stateText(s);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '${s.line}، $state${selected ? '، محددة' : ''}',
      onTap: () => _tap(index),
      child: ExcludeSemantics(
        child: Focus(
          focusNode: _focusFor(index),
          onKeyEvent: (FocusNode node, KeyEvent event) =>
              _onRoomKey(index, node, event),
          child: GestureDetector(
            key: ValueKey<String>('seven-room-row-v56-$index'),
            behavior: HitTestBehavior.opaque,
            onTap: () => _tap(index),
            child: Container(
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 6, 6),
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
                          key: ValueKey<String>('seven-room-line-v56-$index'),
                          sukoonAbbreviateRoomLabelV56(
                            s.room.name,
                            maxRunes: 8,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SukoonTypeScaleV26.caption(
                            p.onIsland,
                          ).copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    key: ValueKey<String>('seven-room-state-v56-$index'),
                    '${_fmtTemp(s.currentTemp)}° '
                    '${_arDigits((s.progress * 100).round())}٪',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SukoonTypeScaleV26.caption(p.accent).copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    key: ValueKey<String>('seven-room-progress-v56-$index'),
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

  /// One row of up to four room cells (seven rooms = ٤ + ٣).
  Widget _cellsRow(
    SukoonV28Palette p,
    List<SukoonRoomTransitionStateV56> states,
    int start,
  ) {
    final int end = start + 4 > states.length ? states.length : start + 4;
    return Row(
      key: ValueKey<String>('seven-room-cells-row-v56-${start ~/ 4}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (int i = start; i < end; i++) ...<Widget>[
          if (i > start) const SizedBox(width: 6),
          Expanded(child: _roomCell(p, i, states[i])),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonV28Palette p = SukoonV28Palette.of(widget.dark);
    final SukoonSevenRoomTransitionV56 result = sukoonSevenRoomTransitionV56(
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
            key: const ValueKey<String>('seven-room-island-v56'),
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
                        key: const ValueKey<String>('seven-room-summary-v56'),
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
                      key: const ValueKey<String>('seven-room-clock-v56'),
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
                        '${result.states[_selected].line}، '
                        '${_stateText(result.states[_selected])}',
                    child: ExcludeSemantics(
                      child: Text(
                        key: const ValueKey<String>('seven-room-selected-v56'),
                        'المحددة: ${result.states[_selected].line} — '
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
                  // Two rows for seven rooms: four cells, then three.
                  for (
                    int start = 0;
                    start < result.states.length;
                    start += 4
                  ) ...<Widget>[
                    if (start > 0) const SizedBox(height: 6),
                    _cellsRow(p, result.states, start),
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
// 2. Range compare export bundle + README + CHANGELOG + CONTRIBUTING
// ---------------------------------------------------------------------------

/// One named file inside a [SukoonExportBundleContributingV56]: [name]
/// (e.g. `sukoon-compare.csv`), [mime] (e.g. `text/csv`) and its
/// full text [content]. The library only describes files; the host
/// app decides where they go — the library writes no files itself.
class SukoonBundleFileV56 {
  const SukoonBundleFileV56({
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

  SukoonBundleFileV56 copyWith({String? name, String? mime, String? content}) =>
      SukoonBundleFileV56(
        name: name ?? this.name,
        mime: mime ?? this.mime,
        content: content ?? this.content,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBundleFileV56 &&
      other.name == name &&
      other.mime == mime &&
      other.content == content;

  @override
  int get hashCode => Object.hash(name, mime, content);

  @override
  String toString() =>
      'SukoonBundleFileV56($name, $mime, ${content.length} chars)';
}

/// FNV-1a 32-bit checksum of [content] as 8 hex digits.
/// Deterministic integrity tag for the manifest — NOT a
/// cryptographic signature; it catches accidental corruption.
String sukoonBundleChecksumV56(String content) {
  int hash = 0x811c9dc5;
  for (final int byte in utf8.encode(content)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// UTF-8 byte length of [content] (what a host file will weigh).
int sukoonBundleBytesV56(String content) => utf8.encode(content).length;

/// Verify a bundle against its own manifest: `README.md`,
/// `CHANGELOG.md` and `CONTRIBUTING.md` are present and listed,
/// every listed file exists with matching byte size and checksum
/// (a tampered README, CHANGELOG or CONTRIBUTING is caught
/// exactly like a tampered CSV — the manifest checksums cover
/// CONTRIBUTING too), shares sum to ١٠٠٠٠ when anything is in
/// range. The FNV-1a checksum is an integrity tag, NOT a
/// cryptographic signature. Pure: reads the bundle only, writes
/// nothing. Returns Arabic issue lines; empty means intact.
List<String> sukoonVerifyBundleManifestV56(
  SukoonExportBundleContributingV56 bundle,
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
  for (final Object? entry in filesRaw) {
    if (entry is! Map) continue;
    final String name = '${entry['name']}';
    final SukoonBundleFileV56? file = bundle.files
        .where((SukoonBundleFileV56 f) => f.name == name)
        .firstOrNull;
    if (file == null) {
      issues.add('ملف مفقود: $name');
      continue;
    }
    if (entry['self'] == true) continue;
    if (entry['bytes'] != sukoonBundleBytesV56(file.content)) {
      issues.add('حجم مختلف: $name');
    }
    if (entry['checksum'] != sukoonBundleChecksumV56(file.content)) {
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
/// explaining the bundle, an Arabic `CHANGELOG.md` recording what
/// it contains, an Arabic `CONTRIBUTING.md` explaining how to
/// contribute to / verify the bundle, the same comparison as
/// CSV + Markdown, and `manifest.json` — handed to the host
/// adapter in ONE callback. [manifestJson] is exactly the manifest file's
/// content, kept beside [files] so hosts can read it without
/// searching the list.
class SukoonExportBundleContributingV56 {
  const SukoonExportBundleContributingV56({
    required this.files,
    required this.manifestJson,
  });

  /// Exactly six files from [sukoonCompareBundleContributingV56]:
  /// `README.md` first, then `CHANGELOG.md`, `CONTRIBUTING.md`,
  /// CSV, Markdown, and the JSON manifest.
  final List<SukoonBundleFileV56> files;

  /// The manifest document, identical to the manifest file's content.
  final String manifestJson;

  /// The CSV file (`text/csv`).
  SukoonBundleFileV56 get csv =>
      files.firstWhere((SukoonBundleFileV56 f) => f.mime == 'text/csv');

  /// The Arabic `README.md` explaining the bundle.
  SukoonBundleFileV56 get readme =>
      files.firstWhere((SukoonBundleFileV56 f) => f.name == 'README.md');

  /// The Arabic `CHANGELOG.md` recording this bundle.
  SukoonBundleFileV56 get changelog =>
      files.firstWhere((SukoonBundleFileV56 f) => f.name == 'CHANGELOG.md');

  /// The Arabic `CONTRIBUTING.md`: how to contribute / verify.
  SukoonBundleFileV56 get contributing =>
      files.firstWhere((SukoonBundleFileV56 f) => f.name == 'CONTRIBUTING.md');

  /// The comparison Markdown file (not README/CHANGELOG/CONTRIBUTING).
  SukoonBundleFileV56 get markdown => files.firstWhere(
    (SukoonBundleFileV56 f) =>
        f.mime == 'text/markdown' &&
        f.name != 'README.md' &&
        f.name != 'CHANGELOG.md' &&
        f.name != 'CONTRIBUTING.md',
  );

  /// Alias of [markdown].
  SukoonBundleFileV56 get comparisonMarkdown => markdown;

  /// The JSON manifest file (`application/json`).
  SukoonBundleFileV56 get manifest =>
      files.firstWhere((SukoonBundleFileV56 f) => f.mime == 'application/json');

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

  /// «README.md + CHANGELOG.md + CONTRIBUTING.md +
  /// sukoon-compare.csv + sukoon-compare.md + manifest.json».
  String get joinedNames => filenames.join(' + ');

  /// Total content length across all files, in characters.
  int get totalChars =>
      files.fold(0, (int sum, SukoonBundleFileV56 f) => sum + f.content.length);

  @override
  bool operator ==(Object other) =>
      other is SukoonExportBundleContributingV56 &&
      other.manifestJson == manifestJson &&
      _listEq(other.files, files);

  @override
  int get hashCode => Object.hash(manifestJson, Object.hashAll(files));

  @override
  String toString() =>
      'SukoonExportBundleContributingV56($joinedNames, $totalChars chars)';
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
/// six-file, self-describing bundle.
///
/// Files: `README.md` (`text/markdown`, Arabic: what each file is,
/// the range, the periods, and the honest limits of the FNV
/// checksum — an integrity tag, NOT a cryptographic signature —
/// plus the anti-slop skill path `skills/design-director-pro/`),
/// `CHANGELOG.md` (`text/markdown`, Arabic: the [version] entry
/// recording this bundle's range, periods and files, plus any
/// host [changelogEntries] bullets), `CONTRIBUTING.md`
/// (`text/markdown`, Arabic: how to contribute to this bundle —
/// what may be corrected, what must be regenerated rather than
/// hand-edited — and how to verify it against the manifest,
/// plus any host [contributingEntries] bullets),
/// `[baseName].csv` (`text/csv`, machine headers, Latin digits),
/// `[baseName].md` (`text/markdown`, Arabic table) and
/// `manifest.json` (`application/json`) — all agreeing on the
/// per-period counts inside the range and their basis-point
/// shares (summing to exactly ١٠٠٠٠ whenever anything is in
/// range). The manifest carries the title, unit, range,
/// period/total counts, shares and the file list — README,
/// CHANGELOG and CONTRIBUTING included, each with its byte size
/// and checksum, so [sukoonVerifyBundleManifestV56] catches a
/// tampered README, CHANGELOG or CONTRIBUTING. Deterministic:
/// no timestamp, no randomness — same input, same bundle, byte
/// for byte. The library writes no files; the host adapter
/// callback receives the bundle and saves it.
///
/// [baseName] is trimmed, a trailing `.csv` / `.md` / `.json` is
/// stripped so extensions never double, and path-hostile characters
/// (`/ \ : * ? " < > |`) become `-`. Throws [ArgumentError] when
/// [rangeEnd] < [rangeStart], when [title] is blank, or when nothing
/// usable remains of [baseName].
SukoonExportBundleContributingV56 sukoonCompareBundleContributingV56({
  required String title,
  required List<SukoonPeriodDataV49> periods,
  required double rangeStart,
  required double rangeEnd,
  required String unit,
  String baseName = 'sukoon-compare',
  String version = '56.0.0',
  List<String> changelogEntries = const <String>[],
  List<String> contributingEntries = const <String>[],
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
      '- `CHANGELOG.md` — سجل تغييرات عربي: ما تحتويه هذه الحزمة '
      'في هذا الإصدار، وبنود إضافية من التطبيق المضيف إن وُجدت.',
    )
    ..writeln(
      '- `CONTRIBUTING.md` — دليل مساهمة عربي: كيف تساهم في هذه '
      'الحزمة أو تصحّحها، وكيف تتحقق منها ببيانها قبل الاعتماد '
      'عليها.',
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
      'التغييرات ودليل المساهمة وملفي البيانات، فأي عبث بأيٍّ '
      'منها يظهر عند التحقق. خطوات التحقق والمساهمة في '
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
  const String changelogName = 'CHANGELOG.md';
  final StringBuffer changelog = StringBuffer()
    ..writeln('# سجل التغييرات — ${title.trim()}')
    ..writeln()
    ..writeln(
      'كل ما تغيّر في حزم المقارنة المُصدَّرة من مكتبة Sukoon UI، '
      'الأحدث أولًا. بلا طابع زمني: الإصدار هو المرجع.',
    )
    ..writeln()
    ..writeln('## الإصدار ${_arDigits(version.trim())}')
    ..writeln()
    ..writeln('- حزمة مقارنة فترات: النطاق $rangeText.')
    ..writeln(
      '- الفترات: '
      '${periods.map((SukoonPeriodDataV49 e) => e.label).join('، ')} '
      '(${_arDigits(periods.length)} فترات).',
    )
    ..writeln(
      '- داخل النطاق: ${_arDigits(totalInRange)} من '
      '${_arDigits(totalValues)} قيمة، والحصص بنقاط الأساس '
      'مجموعها ${_arDigits(shareTotal)}.',
    )
    ..writeln(
      '- الملفات: `README.md` و`CHANGELOG.md` و`CONTRIBUTING.md` '
      'و`$csvName` و`$mdName` و`$manifestName` — البيان يبصم '
      'الخمسة الأولى ببصمة FNV-1a (وسم سلامة، ليست توقيعًا '
      'رقميًا)، ومنها دليل المساهمة نفسه.',
    );
  for (final String entry in changelogEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) changelog.writeln('- $clean');
  }
  final String changelogContent = changelog.toString();
  const String contributingName = 'CONTRIBUTING.md';
  final StringBuffer contributing = StringBuffer()
    ..writeln('# المساهمة في حزمة المقارنة — ${title.trim()}')
    ..writeln()
    ..writeln(
      'شكرًا لاهتمامك. هذه الحزمة مولّدة حتميًا من مكتبة Sukoon UI '
      '(الإصدار ${_arDigits(version.trim())}): النطاق $rangeText، '
      'والفترات '
      '${periods.map((SukoonPeriodDataV49 e) => e.label).join('، ')}. '
      'اقرأ `README.md` أولًا، ثم اتبع هذا الدليل للمساهمة أو '
      'التحقق.',
    )
    ..writeln()
    ..writeln('## كيف تساهم')
    ..writeln()
    ..writeln(
      '١. صحّح المصدر لا الحزمة: أسماء الفترات والقيم والنطاق '
      'تُصحَّح في التطبيق المضيف ثم تُعاد توليد الحزمة، فتتفق '
      'الملفات الستة من جديد. لا تعدّل `$csvName` أو `$mdName` '
      'يدويًا وتترك البيان قديمًا.',
    )
    ..writeln(
      '٢. اقترح بنودًا جديدة عبر التطبيق المضيف: بنود سجل '
      'التغييرات وبنود المساهمة الإضافية تمرّ كمدخلات عند '
      'التوليد، فتظهر في `CHANGELOG.md` وهنا وتبقى مبصومة.',
    )
    ..writeln(
      '٣. أبلغ عن أي اختلاف تجده بين الملفات (عدد لا يطابق '
      'البيان، حصة لا تجمع ١٠٠٠٠، اسم فترة خاطئ) مع ذكر النطاق '
      'والإصدار أعلاه، فهما مرجع الحزمة بلا طابع زمني.',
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
      '١. تأكد أن الملفات الستة موجودة: `README.md` و'
      '`CHANGELOG.md` و`CONTRIBUTING.md` و`$csvName` و`$mdName` '
      'و`$manifestName`.',
    )
    ..writeln(
      '٢. قارن كل ملف مذكور في `$manifestName` بحجمه وبصمته '
      'FNV-1a (٣٢ بت) المسجّلين فيه — البيان يبصم الخمسة الأولى '
      'ومنها هذا الدليل نفسه، ولا يبصم نفسه. أي اختلاف يعني '
      'تلفًا أو تعديلًا بعد التوليد: أعد التوليد من المصدر '
      'بدل إصلاح البصمة يدويًا.',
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
      'للثقة بالمصدر اعتمد على قناة تسليم التطبيق المضيف.',
    );
  for (final String entry in contributingEntries) {
    final String clean = entry.trim();
    if (clean.isNotEmpty) contributing.writeln('- $clean');
  }
  final String contributingContent = contributing.toString();
  // Insertion-ordered map + fixed indent: byte-stable output.
  final Map<String, Object?> manifest = <String, Object?>{
    'schema': 'sukoon.compare-bundle/56',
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
    'changelog': changelogName,
    'contributing': contributingName,
    'version': version.trim(),
    'files': <Map<String, Object?>>[
      <String, Object?>{
        'name': readmeName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV56(readmeContent),
        'checksum': sukoonBundleChecksumV56(readmeContent),
      },
      <String, Object?>{
        'name': changelogName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV56(changelogContent),
        'checksum': sukoonBundleChecksumV56(changelogContent),
      },
      <String, Object?>{
        'name': contributingName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV56(contributingContent),
        'checksum': sukoonBundleChecksumV56(contributingContent),
      },
      <String, Object?>{
        'name': csvName,
        'mime': 'text/csv',
        'bytes': sukoonBundleBytesV56(csvContent),
        'checksum': sukoonBundleChecksumV56(csvContent),
      },
      <String, Object?>{
        'name': mdName,
        'mime': 'text/markdown',
        'bytes': sukoonBundleBytesV56(mdContent),
        'checksum': sukoonBundleChecksumV56(mdContent),
      },
      // The manifest cannot checksum itself; hosts verify the
      // README, CHANGELOG, CONTRIBUTING and the two data files
      // against it (see sukoonVerifyBundleManifestV56).
      <String, Object?>{
        'name': manifestName,
        'mime': 'application/json',
        'self': true,
      },
    ],
  };
  final String manifestJson =
      '${const JsonEncoder.withIndent('  ').convert(manifest)}\n';

  return SukoonExportBundleContributingV56(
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
/// self-describing bundle with Arabic README + CHANGELOG +
/// CONTRIBUTING.
///
/// Solid calm surface: the range readout, one ledger row per period
/// (label, count inside the range, sage share bar), and a dual-seed
/// track — seeds never cross (one step of daylight), drag or
/// keyboard arrows (each seed its own semantics slider, RTL
/// honoured). The button opens the sheet: a draft range with ±
/// steppers, the counts/shares table (summing to ١٠٠٠٠), the six
/// filenames, the README + CHANGELOG + CONTRIBUTING + manifest
/// previews, and ONE export
/// button that
/// builds [sukoonCompareBundleContributingV56] from the draft and hands it
/// to the host adapter [onExport] in a single call. «تأكيد» applies
/// the draft range to the surface, «إلغاء» discards it. The library
/// writes no files.
class SukoonRangeCompareBundleContributingV56 extends StatefulWidget {
  const SukoonRangeCompareBundleContributingV56({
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

  /// Host adapter receiving each exported bundle — README,
  /// CHANGELOG, CONTRIBUTING, CSV, Markdown and manifest
  /// together, in one call.
  /// Saving/sharing them is the host's job; the library itself
  /// writes no files.
  final ValueChanged<SukoonExportBundleContributingV56> onExport;
  final bool dark;

  /// Basis-point shares, largest remainder — see
  /// [sukoonCompareBundleContributingV56].
  static List<int> sharesBasisPoints(List<int> counts) =>
      _sharesBasisPoints(counts);

  @override
  State<SukoonRangeCompareBundleContributingV56> createState() =>
      _SukoonRangeCompareBundleContributingV56State();
}

class _SukoonRangeCompareBundleContributingV56State
    extends State<SukoonRangeCompareBundleContributingV56> {
  late double _start;
  late double _end;
  SukoonExportBundleContributingV56? _lastBundle;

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
  void didUpdateWidget(SukoonRangeCompareBundleContributingV56 old) {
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
              _RangeBundleContributingSheetBody(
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
                onExport: (SukoonExportBundleContributingV56 bundle) {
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
      key: const ValueKey<String>('range-compare-bundle-contributing-v56'),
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
        _RangeTrackV56(
          trackKey: const ValueKey<String>('range-compare-track-v56'),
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
                          key: ValueKey<String>('range-compare-count-v56-$i'),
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
          buttonKey: const ValueKey<String>('range-compare-sheet-button-v56'),
          label: 'قارن وصدّر حزمة مع README وسجل تغييرات ومساهمة',
          semanticLabel:
              'فتح ورقة مقارنة الفترات وتصدير حزمة README وCHANGELOG '
              'وCONTRIBUTING وCSV وMarkdown ومانيفست JSON',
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
                  'range-compare-bundle-filenames-v56',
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
class _RangeTrackV56 extends StatefulWidget {
  const _RangeTrackV56({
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
  State<_RangeTrackV56> createState() => _RangeTrackV56State();
}

class _RangeTrackV56State extends State<_RangeTrackV56> {
  int _active = 0;
  final FocusNode _focusStart = FocusNode(debugLabel: 'SukoonRangeStartV56');
  final FocusNode _focusEnd = FocusNode(debugLabel: 'SukoonRangeEndV56');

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
                    key: ValueKey<String>('range-compare-seed-v56-$index'),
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
class _RangeBundleContributingSheetBody extends StatefulWidget {
  const _RangeBundleContributingSheetBody({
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
  final ValueChanged<SukoonExportBundleContributingV56> onExport;

  @override
  State<_RangeBundleContributingSheetBody> createState() =>
      _RangeBundleContributingSheetBodyState();
}

class _RangeBundleContributingSheetBodyState
    extends State<_RangeBundleContributingSheetBody> {
  late double _start = widget.initialStart;
  late double _end = widget.initialEnd;
  SukoonExportBundleContributingV56? _exported;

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

  SukoonExportBundleContributingV56 _bundle() =>
      sukoonCompareBundleContributingV56(
        title: widget.title,
        periods: widget.periods,
        rangeStart: _start,
        rangeEnd: _end,
        unit: widget.unit,
      );

  void _export() {
    final SukoonExportBundleContributingV56 bundle = _bundle();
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-down-v56'),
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
          buttonKey: ValueKey<String>('range-sheet-seed$seed-up-v56'),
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
    final SukoonExportBundleContributingV56 preview = _bundle();

    return _sheetShell(
      bodyKey: const ValueKey<String>('range-compare-sheet-v56'),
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
                  key: ValueKey<String>('range-sheet-count-v56-$i'),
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
              key: const ValueKey<String>('range-sheet-filenames-v56'),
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
              key: const ValueKey<String>('range-sheet-readme-v56'),
              style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'CHANGELOG.md — سجل التغييرات بالعربية',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SukoonTypeScaleV26.body(p.ink)
              .copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(maxHeight: 120),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Color.lerp(p.accent, p.surface, 0.9)!,
            borderRadius: _petal(14),
            border: Border.all(color: p.hairline),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              preview.changelog.content,
              key: const ValueKey<String>('range-sheet-changelog-v56'),
              style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'CONTRIBUTING.md — المساهمة والتحقق بالعربية',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SukoonTypeScaleV26.body(p.ink)
              .copyWith(fontWeight: FontWeight.w700, height: 1.5),
        ),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(maxHeight: 120),
          padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: Color.lerp(p.accent, p.surface, 0.9)!,
            borderRadius: _petal(14),
            border: Border.all(color: p.hairline),
          ),
          child: SingleChildScrollView(
            child: SelectableText(
              preview.contributing.content,
              key: const ValueKey<String>('range-sheet-contributing-v56'),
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
              key: const ValueKey<String>('range-sheet-manifest-v56'),
              style: SukoonTypeScaleV26.caption(p.ink).copyWith(height: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SeedButton(
          buttonKey: const ValueKey<String>('range-sheet-export-v56'),
          label: 'تصدير الحزمة مع README وسجل التغييرات ومساهمة',
          semanticLabel:
              'تصدير حزمة README وCHANGELOG وCONTRIBUTING وCSV '
              'وMarkdown ومانيفست JSON إلى التطبيق المضيف',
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
                key: const ValueKey<String>('range-sheet-exported-v56'),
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
                buttonKey: const ValueKey<String>('range-sheet-cancel-v56'),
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
                buttonKey: const ValueKey<String>('range-sheet-confirm-v56'),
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
// 3. Room schedule merge — conflicts, auto rules, per room+slot learning
// ---------------------------------------------------------------------------

/// One schedule slot for [SukoonRoomScheduleMergeLearnPerRoomSlotV56]:
/// Arabic [label], [minute] of day (٠–١٤٣٩), [enabled] and target
/// [temp] °C.
class SukoonScheduleSlotV56 {
  const SukoonScheduleSlotV56({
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

  SukoonScheduleSlotV56 copyWith({
    String? label,
    int? minute,
    bool? enabled,
    double? temp,
  }) => SukoonScheduleSlotV56(
    label: label ?? this.label,
    minute: minute ?? this.minute,
    enabled: enabled ?? this.enabled,
    temp: temp ?? this.temp,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonScheduleSlotV56 &&
      other.label == label &&
      other.minute == minute &&
      other.enabled == enabled &&
      other.temp == temp;

  @override
  int get hashCode => Object.hash(label, minute, enabled, temp);

  @override
  String toString() =>
      'SukoonScheduleSlotV56($label, $minute, enabled: $enabled, '
      'temp: $temp)';
}

/// How one merge conflict is resolved: keep the target room's slot
/// (the default — merging never silently overwrites) or take the
/// source room's slot instead.
enum SukoonConflictResolutionV56 { keepTarget, useSource }

/// One conflict between a source and a target slot that share label
/// + minute but differ in enabled and/or temp, from
/// [sukoonScheduleMergeConflictsV56]. [resolution] is the choice
/// that was (or will be) applied — [SukoonConflictResolutionV56
/// .keepTarget] unless explicitly resolved otherwise.
class SukoonMergeConflictV56 {
  const SukoonMergeConflictV56({
    required this.label,
    required this.source,
    required this.target,
    this.resolution = SukoonConflictResolutionV56.keepTarget,
    this.roomName = '',
  });

  /// The shared slot label.
  final String label;

  /// The source room's version of the slot.
  final SukoonScheduleSlotV56 source;

  /// The target room's version of the slot.
  final SukoonScheduleSlotV56 target;

  /// The resolution applied to this conflict.
  final SukoonConflictResolutionV56 resolution;

  /// Target room this conflict belongs to ('' when unnamed) — the
  /// per room+slot learner keys its history/confidence by it
  /// together with this conflict's slot label + minute.
  final String roomName;

  /// Alias of [label].
  String get slotLabel => label;

  /// Alias of [source].
  SukoonScheduleSlotV56 get sourceSlot => source;

  /// Alias of [target].
  SukoonScheduleSlotV56 get targetSlot => target;

  /// The shared minute of day.
  int get minute => target.minuteOfDay;

  /// Resolution-map key: `label@minute` (the bare label also works
  /// as a key in [sukoonScheduleMergeConflictsV56]).
  String get key => '$label@$minute';

  /// The slot that lands in the merged schedule.
  SukoonScheduleSlotV56 get resolvedSlot =>
      resolution == SukoonConflictResolutionV56.useSource ? source : target;

  SukoonMergeConflictV56 copyWith({
    String? label,
    SukoonScheduleSlotV56? source,
    SukoonScheduleSlotV56? target,
    SukoonConflictResolutionV56? resolution,
    String? roomName,
  }) => SukoonMergeConflictV56(
    label: label ?? this.label,
    source: source ?? this.source,
    target: target ?? this.target,
    resolution: resolution ?? this.resolution,
    roomName: roomName ?? this.roomName,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonMergeConflictV56 &&
      other.label == label &&
      other.source == source &&
      other.target == target &&
      other.resolution == resolution &&
      other.roomName == roomName;

  @override
  int get hashCode => Object.hash(label, source, target, resolution, roomName);

  @override
  String toString() =>
      'SukoonMergeConflictV56($label@$minute, resolution: $resolution)';
}

/// The result of [sukoonScheduleMergeConflictsV56]: the merged
/// schedule, every conflict found (with the resolution applied),
/// and the added / changed counts.
class SukoonScheduleMergeConflictsResultV56 {
  const SukoonScheduleMergeConflictsResultV56({
    required this.merged,
    required this.conflicts,
    required this.addedSlots,
    required this.changedSlots,
  });

  /// Merged schedule: target order (conflicts resolved in place),
  /// then source-only additions in source order.
  final List<SukoonScheduleSlotV56> merged;

  /// Every conflict found, each carrying its applied resolution.
  final List<SukoonMergeConflictV56> conflicts;

  /// Source-only slots appended to the target.
  final List<SukoonScheduleSlotV56> addedSlots;

  /// Target slots actually replaced (conflicts resolved useSource).
  final List<SukoonScheduleSlotV56> changedSlots;

  /// Alias of [merged].
  List<SukoonScheduleSlotV56> get mergedSlots => merged;

  /// Alias of [merged].
  List<SukoonScheduleSlotV56> get slots => merged;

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
      other is SukoonScheduleMergeConflictsResultV56 &&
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
      'SukoonScheduleMergeConflictsResultV56(added: $addedCount, '
      'changed: $changedCount, conflicts: $conflictCount)';
}

/// Merge [source] slots INTO [target] slots, surfacing conflicts
/// instead of silently picking a side.
///
/// Slots match by label + minute-of-day. Source-only slots are
/// appended (added); target-only and identical slots are kept. A
/// matched pair differing in `enabled` and/or `temp` is a
/// [SukoonMergeConflictV56]: by default the target wins
/// ([SukoonConflictResolutionV56.keepTarget] — merging never
/// silently overwrites), and an explicit entry in [resolutions]
/// applies instead. Resolution keys are `label@minute` (exact) or
/// the bare `label` (every conflict with that label); the exact key
/// wins. Duplicate label+minute keys inside one list collapse to
/// the first occurrence. Pure: same input, same result.
SukoonScheduleMergeConflictsResultV56 sukoonScheduleMergeConflictsV56({
  required List<SukoonScheduleSlotV56> source,
  required List<SukoonScheduleSlotV56> target,
  Map<String, SukoonConflictResolutionV56> resolutions =
      const <String, SukoonConflictResolutionV56>{},
  String roomName = '',
}) {
  String keyOf(SukoonScheduleSlotV56 slot) =>
      '${slot.label}@${slot.minuteOfDay}';

  final List<SukoonScheduleSlotV56> merged = <SukoonScheduleSlotV56>[];
  final Map<String, int> indexByKey = <String, int>{};
  for (final SukoonScheduleSlotV56 slot in target) {
    final String key = keyOf(slot);
    if (indexByKey.containsKey(key)) continue;
    indexByKey[key] = merged.length;
    merged.add(slot);
  }

  final List<SukoonMergeConflictV56> conflicts = <SukoonMergeConflictV56>[];
  final List<SukoonScheduleSlotV56> added = <SukoonScheduleSlotV56>[];
  final List<SukoonScheduleSlotV56> changed = <SukoonScheduleSlotV56>[];
  final Set<String> seenSourceKeys = <String>{};
  for (final SukoonScheduleSlotV56 slot in source) {
    final String key = keyOf(slot);
    if (!seenSourceKeys.add(key)) continue;
    final int? at = indexByKey[key];
    if (at == null) {
      indexByKey[key] = merged.length;
      merged.add(slot);
      added.add(slot);
      continue;
    }
    final SukoonScheduleSlotV56 existing = merged[at];
    if (existing.enabled == slot.enabled && existing.temp == slot.temp) {
      continue; // Identical where it matters: no conflict.
    }
    final SukoonConflictResolutionV56 resolution =
        resolutions[key] ??
        resolutions[slot.label] ??
        SukoonConflictResolutionV56.keepTarget;
    final SukoonMergeConflictV56 conflict = SukoonMergeConflictV56(
      label: slot.label,
      source: slot,
      target: existing,
      resolution: resolution,
      roomName: roomName,
    );
    conflicts.add(conflict);
    if (resolution == SukoonConflictResolutionV56.useSource) {
      merged[at] = slot;
      changed.add(slot);
    }
  }

  return SukoonScheduleMergeConflictsResultV56(
    merged: List<SukoonScheduleSlotV56>.unmodifiable(merged),
    conflicts: List<SukoonMergeConflictV56>.unmodifiable(conflicts),
    addedSlots: List<SukoonScheduleSlotV56>.unmodifiable(added),
    changedSlots: List<SukoonScheduleSlotV56>.unmodifiable(changed),
  );
}

/// Automatic conflict rules for [sukoonScheduleMergeAutoV56],
/// applied in order; every decision is reported with its rule
/// name so nothing is silently overwritten.
enum SukoonMergeAutoRuleV56 {
  /// Enabled beats disabled (a live slot is never switched off
  /// by a merge).
  enabledWins,

  /// Otherwise the cooler target wins in summer mode / warmer
  /// in winter mode — see [SukoonMergeAutoOptionsV56.preferCooler].
  temperaturePreference,

  /// Otherwise keep the target (the v52 default).
  keepTarget,

  /// A preference learned PER ROOM + SLOT from the user's own
  /// manual choices in that room and slot
  /// ([SukoonMergeLearnerPerRoomSlotV56]) at ≥٦٠٠‰ confidence
  /// in that room + slot.
  learnedPreference,

  /// The user's explicit manual choice for this conflict.
  manualChoice,
}

class SukoonMergeAutoOptionsV56 {
  const SukoonMergeAutoOptionsV56({
    this.enabledWins = true,
    this.preferCooler = true,
    this.tempEpsilon = 0.01,
  });
  final bool enabledWins;
  final bool preferCooler;
  final double tempEpsilon;
}

/// One auto-resolved conflict with the rule that decided it.
class SukoonMergeAutoDecisionV56 {
  const SukoonMergeAutoDecisionV56({
    required this.conflict,
    required this.rule,
    required this.reasonAr,
    this.roomName = '',
  });
  final SukoonMergeConflictV56 conflict;
  final SukoonMergeAutoRuleV56 rule;

  /// Written Arabic reason; learned decisions name the room.
  final String reasonAr;

  /// Target room the decision belongs to ('' when unnamed).
  final String roomName;
}

class SukoonScheduleMergeAutoResultV56 {
  const SukoonScheduleMergeAutoResultV56({
    required this.result,
    required this.decisions,
  });
  final SukoonScheduleMergeConflictsResultV56 result;
  final List<SukoonMergeAutoDecisionV56> decisions;
  int get autoResolvedCount => decisions.length;
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا تلقائيًا بقواعد معلنة';
}

/// Merge with automatic, explained conflict rules. Manual
/// [resolutions] always win over the rules. Pure.
SukoonScheduleMergeAutoResultV56 sukoonScheduleMergeAutoV56({
  required List<SukoonScheduleSlotV56> source,
  required List<SukoonScheduleSlotV56> target,
  SukoonMergeAutoOptionsV56 options = const SukoonMergeAutoOptionsV56(),
  Map<String, SukoonConflictResolutionV56> resolutions =
      const <String, SukoonConflictResolutionV56>{},
  String roomName = '',
}) {
  // First pass with defaults to enumerate conflicts.
  final SukoonScheduleMergeConflictsResultV56 probe =
      sukoonScheduleMergeConflictsV56(
        source: source,
        target: target,
        roomName: roomName,
      );
  final Map<String, SukoonConflictResolutionV56> effective =
      <String, SukoonConflictResolutionV56>{...resolutions};
  final List<SukoonMergeAutoDecisionV56> decisions =
      <SukoonMergeAutoDecisionV56>[];
  for (final SukoonMergeConflictV56 c in probe.conflicts) {
    if (effective.containsKey(c.key) || effective.containsKey(c.label)) {
      continue; // Manual choice wins, not an auto decision.
    }
    final SukoonConflictResolutionV56 resolution;
    final SukoonMergeAutoRuleV56 rule;
    final String reason;
    if (options.enabledWins && c.source.enabled != c.target.enabled) {
      resolution = c.source.enabled
          ? SukoonConflictResolutionV56.useSource
          : SukoonConflictResolutionV56.keepTarget;
      rule = SukoonMergeAutoRuleV56.enabledWins;
      reason = 'المفعّل يكسب: لا يُطفأ موعد حي بالدمج';
    } else if ((c.source.temp - c.target.temp).abs() > options.tempEpsilon) {
      final bool sourcePreferred = options.preferCooler
          ? c.source.temp < c.target.temp
          : c.source.temp > c.target.temp;
      resolution = sourcePreferred
          ? SukoonConflictResolutionV56.useSource
          : SukoonConflictResolutionV56.keepTarget;
      rule = SukoonMergeAutoRuleV56.temperaturePreference;
      reason = options.preferCooler
          ? 'الأبرد يكسب حسب قاعدة الصيف المعلنة'
          : 'الأدفأ يكسب حسب قاعدة الشتاء المعلنة';
    } else {
      resolution = SukoonConflictResolutionV56.keepTarget;
      rule = SukoonMergeAutoRuleV56.keepTarget;
      reason = 'لا فرق مؤثر: يبقى الهدف';
    }
    effective[c.key] = resolution;
    decisions.add(
      SukoonMergeAutoDecisionV56(
        conflict: c.copyWith(resolution: resolution),
        rule: rule,
        reasonAr: reason,
        roomName: roomName,
      ),
    );
  }
  return SukoonScheduleMergeAutoResultV56(
    result: sukoonScheduleMergeConflictsV56(
      source: source,
      target: target,
      resolutions: effective,
      roomName: roomName,
    ),
    decisions: List<SukoonMergeAutoDecisionV56>.unmodifiable(decisions),
  );
}

/// One recorded manual merge choice, kept in the per room+slot history
/// of [SukoonMergeLearnerPerRoomSlotV56].
class SukoonMergeChoiceRecordV56 {
  const SukoonMergeChoiceRecordV56({
    required this.roomName,
    required this.label,
    required this.minute,
    required this.resolution,
    this.atMinute,
  });

  /// Room the choice was made for — history never crosses rooms.
  final String roomName;

  /// Slot label chosen on, e.g. «صباحًا».
  final String label;

  /// Slot minute of day.
  final int minute;

  /// What the user explicitly chose.
  final SukoonConflictResolutionV56 resolution;

  /// Minute of day the choice was made, when supplied.
  final int? atMinute;

  /// Arabic ledger line: «النوم · صباحًا ٧:٠٠ · استخدام المصدر».
  String get line =>
      '$roomName · $label ${_fmtMinute(minute)} · '
      '${resolution == SukoonConflictResolutionV56.keepTarget ? 'إبقاء الهدف' : 'استخدام المصدر'}';

  @override
  bool operator ==(Object other) =>
      other is SukoonMergeChoiceRecordV56 &&
      other.roomName == roomName &&
      other.label == label &&
      other.minute == minute &&
      other.resolution == resolution &&
      other.atMinute == atMinute;

  @override
  int get hashCode =>
      Object.hash(roomName, label, minute, resolution, atMinute);

  @override
  String toString() => 'SukoonMergeChoiceRecordV56($line)';
}

/// Learns the user's merge preference PER ROOM + SLOT from their
/// own manual conflict choices — separate counts, confidence and
/// history for every (room, slot) pair, where a slot is its
/// label + minute of day («صباحًا ٧:٠٠»). Nothing else is learned
/// (no temperatures, no network), and one room's or one slot's
/// choices NEVER teach another room or another slot: there is no
/// room-wide or label-only fallback behind a suggestion.
///
/// Feed it every explicit chip choice through [recordManualChoice]
/// with its room, slot label and minute (the learn sheet does
/// this on confirm; cancelling records nothing).
/// [suggestResolution] answers only from that exact room + slot;
/// [confidencePermilleForRoomSlot] is the leading share ×١٠٠٠ in
/// that room + slot. The learner only ever SUGGESTS:
/// [sukoonScheduleMergeLearnPerRoomSlotV56] applies a suggestion
/// only at ≥٦٠٠‰ confidence in that room + slot and always
/// explains itself, naming the room and the slot.
class SukoonMergeLearnerPerRoomSlotV56 {
  SukoonMergeLearnerPerRoomSlotV56();

  /// roomName → [keepTarget, useSource] (aggregate, for totals).
  final Map<String, List<int>> _byRoom = <String, List<int>>{};

  /// roomName → slotKey (`label@minute`) → [keepTarget, useSource].
  final Map<String, Map<String, List<int>>> _byRoomSlot =
      <String, Map<String, List<int>>>{};

  /// roomName → slotKey → (label, minute), for explanations.
  final Map<String, Map<String, (String, int)>> _slotMeta =
      <String, Map<String, (String, int)>>{};
  final List<SukoonMergeChoiceRecordV56> _history =
      <SukoonMergeChoiceRecordV56>[];
  int? _lastAtMinute;

  /// Slot identity key: `label@minuteOfDay` (minute wrapped).
  static String slotKeyFor(String label, int minute) =>
      '$label@${((minute % 1440) + 1440) % 1440}';

  /// Rooms with at least one recorded choice, in first-seen order.
  List<String> get learnedRooms => List<String>.unmodifiable(_byRoom.keys);

  /// Slot keys (`label@minute`) learned in [roomName], first-seen.
  List<String> learnedSlotsForRoom(String roomName) =>
      List<String>.unmodifiable(
        _byRoomSlot[roomName]?.keys ?? const <String>[],
      );

  /// All manual choices recorded, every room and slot.
  int get totalChoices => _history.length;

  /// Minute of day of the last recorded choice, when supplied.
  int? get lastAtMinute => _lastAtMinute;

  /// Every recorded choice, chronological (all rooms/slots).
  List<SukoonMergeChoiceRecordV56> get history =>
      List<SukoonMergeChoiceRecordV56>.unmodifiable(_history);

  /// [roomName]'s own history only, chronological.
  List<SukoonMergeChoiceRecordV56> historyForRoom(String roomName) =>
      List<SukoonMergeChoiceRecordV56>.unmodifiable(
        _history.where(
          (SukoonMergeChoiceRecordV56 r) => r.roomName == roomName,
        ),
      );

  /// History of exactly one slot ([label] at [minute]) in
  /// [roomName] only — other slots/rooms never leak in.
  List<SukoonMergeChoiceRecordV56> historyForRoomSlot(
    String roomName,
    String label,
    int minute,
  ) => List<SukoonMergeChoiceRecordV56>.unmodifiable(
    _history.where(
      (SukoonMergeChoiceRecordV56 r) =>
          r.roomName == roomName &&
          slotKeyFor(r.label, r.minute) == slotKeyFor(label, minute),
    ),
  );

  /// Keep-target choices recorded in [roomName] (all its slots).
  int keepTargetCountForRoom(String roomName) => _byRoom[roomName]?[0] ?? 0;

  /// Use-source choices recorded in [roomName] (all its slots).
  int useSourceCountForRoom(String roomName) => _byRoom[roomName]?[1] ?? 0;

  /// All choices recorded in [roomName] (all its slots).
  int totalChoicesForRoom(String roomName) =>
      keepTargetCountForRoom(roomName) + useSourceCountForRoom(roomName);

  List<int>? _slotCounts(String roomName, String label, int minute) =>
      _byRoomSlot[roomName]?[slotKeyFor(label, minute)];

  /// Keep-target choices for exactly this slot in [roomName].
  int keepTargetCountForRoomSlot(String roomName, String label, int minute) =>
      _slotCounts(roomName, label, minute)?[0] ?? 0;

  /// Use-source choices for exactly this slot in [roomName].
  int useSourceCountForRoomSlot(String roomName, String label, int minute) =>
      _slotCounts(roomName, label, minute)?[1] ?? 0;

  /// All choices for exactly this slot in [roomName].
  int totalChoicesForRoomSlot(String roomName, String label, int minute) =>
      keepTargetCountForRoomSlot(roomName, label, minute) +
      useSourceCountForRoomSlot(roomName, label, minute);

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

  /// The learned preference for exactly this slot in [roomName];
  /// null when that room + slot has no choices or is tied — a tie
  /// teaches nothing, and other slots'/rooms' choices never count.
  SukoonConflictResolutionV56? preferredResolutionForRoomSlot(
    String roomName,
    String label,
    int minute,
  ) => _preferred(
    keepTargetCountForRoomSlot(roomName, label, minute),
    useSourceCountForRoomSlot(roomName, label, minute),
  );

  /// Leading share of this room + slot's choices, per mille (٠
  /// with no choices there, ٥٠٠ on an even tie, ١٠٠٠ unanimous).
  int confidencePermilleForRoomSlot(
    String roomName,
    String label,
    int minute,
  ) => _confidence(
    keepTargetCountForRoomSlot(roomName, label, minute),
    useSourceCountForRoomSlot(roomName, label, minute),
  );

  /// Confidence behind [suggestResolution] for [conflict] in
  /// [roomName]: that exact room + slot's record only.
  int confidencePermilleFor({
    required String roomName,
    required SukoonMergeConflictV56 conflict,
  }) =>
      confidencePermilleForRoomSlot(roomName, conflict.label, conflict.minute);

  /// Record one explicit manual [resolution] for slot [label] at
  /// [minute] in room [roomName]; [atMinute] optionally stamps
  /// when the choice was made. This is the ONLY way the learner
  /// learns, and it teaches that room + slot only.
  void recordManualChoice({
    required String roomName,
    required String label,
    required int minute,
    required SukoonConflictResolutionV56 resolution,
    int? atMinute,
  }) {
    final int minuteOfDay = ((minute % 1440) + 1440) % 1440;
    final List<int> roomCounts = _byRoom.putIfAbsent(
      roomName,
      () => <int>[0, 0],
    );
    final String slotKey = slotKeyFor(label, minuteOfDay);
    final List<int> slotCounts = _byRoomSlot
        .putIfAbsent(roomName, () => <String, List<int>>{})
        .putIfAbsent(slotKey, () => <int>[0, 0]);
    _slotMeta
        .putIfAbsent(roomName, () => <String, (String, int)>{})
        .putIfAbsent(slotKey, () => (label, minuteOfDay));
    final int side = resolution == SukoonConflictResolutionV56.keepTarget
        ? 0
        : 1;
    roomCounts[side]++;
    slotCounts[side]++;
    _history.add(
      SukoonMergeChoiceRecordV56(
        roomName: roomName,
        label: label,
        minute: minuteOfDay,
        resolution: resolution,
        atMinute: atMinute == null ? null : ((atMinute % 1440) + 1440) % 1440,
      ),
    );
    if (atMinute != null) {
      _lastAtMinute = ((atMinute % 1440) + 1440) % 1440;
    }
  }

  /// The resolution this learner suggests for [conflict] in
  /// [roomName]: that exact room + slot's record only; null when
  /// it has none or is tied. No room-wide/label-only fallback.
  SukoonConflictResolutionV56? suggestResolution({
    required String roomName,
    required SukoonMergeConflictV56 conflict,
  }) =>
      preferredResolutionForRoomSlot(roomName, conflict.label, conflict.minute);

  /// Arabic explanation of what was learned for one slot in
  /// [roomName], naming the room and the slot: counts, the
  /// preference and its confidence — or honestly that this room +
  /// slot has learned nothing yet / its record is tied.
  String explanationArForRoomSlot(String roomName, String label, int minute) {
    final String slot = '$label ${_fmtMinute(minute)}';
    final int total = totalChoicesForRoomSlot(roomName, label, minute);
    if (total == 0) {
      return 'لم يتعلّم دمج غرفة «$roomName» لخانة «$slot» بعد — '
          'اختر يدويًا في تعارضها وسيتذكّر ميلك فيها وحدها';
    }
    final SukoonConflictResolutionV56? preferred =
        preferredResolutionForRoomSlot(roomName, label, minute);
    final String counts =
        'في غرفة «$roomName» لخانة «$slot» من ${_arDigits(total)} '
        'اختيارات يدوية: إبقاء الهدف '
        '${_arDigits(keepTargetCountForRoomSlot(roomName, label, minute))} '
        'مقابل استخدام المصدر '
        '${_arDigits(useSourceCountForRoomSlot(roomName, label, minute))}';
    if (preferred == null) {
      return 'تعلّم الدمج $counts — تعادل في هذه الغرفة وهذه '
          'الخانة، فلا ميل بعد وتحسم القواعد المعلنة';
    }
    final String side = preferred == SukoonConflictResolutionV56.keepTarget
        ? 'إبقاء الهدف'
        : 'استخدام المصدر';
    return 'تعلّم الدمج $counts — يميل في «$roomName» لخانة '
        '«$slot» إلى $side بثقة '
        '${_arDigits(confidencePermilleForRoomSlot(roomName, label, minute))} '
        'بالألف';
  }

  /// Arabic explanation for [roomName]: each learned slot in that
  /// room named separately (learning is per room + slot), or
  /// honestly that this room has learned nothing yet.
  String explanationArForRoom(String roomName) {
    final Map<String, (String, int)>? slots = _slotMeta[roomName];
    if (slots == null || slots.isEmpty) {
      return 'لم يتعلّم دمج غرفة «$roomName» بعد — كل خانة فيها '
          'تتعلّم من اختياراتك في تلك الخانة وحدها';
    }
    return <String>[
      for (final (String label, int minute) in slots.values)
        explanationArForRoomSlot(roomName, label, minute),
    ].join('؛ ');
  }

  /// Arabic overview naming every learned room (and its slots).
  String get explanationAr {
    if (_byRoom.isEmpty) {
      return 'لم يتعلّم الدمج بعد في أي غرفة — كل غرفة وكل خانة '
          'تتعلّم من اختياراتك فيها وحدها';
    }
    return <String>[
      for (final String room in _byRoom.keys) explanationArForRoom(room),
    ].join('؛ ');
  }

  /// Forget one slot's choices in [roomName]; other slots and
  /// rooms keep theirs.
  void clearRoomSlot(String roomName, String label, int minute) {
    final String slotKey = slotKeyFor(label, minute);
    final List<int>? counts = _byRoomSlot[roomName]?.remove(slotKey);
    _slotMeta[roomName]?.remove(slotKey);
    if (counts != null) {
      final List<int>? roomCounts = _byRoom[roomName];
      if (roomCounts != null) {
        roomCounts[0] -= counts[0];
        roomCounts[1] -= counts[1];
        if (roomCounts[0] + roomCounts[1] <= 0) _byRoom.remove(roomName);
      }
    }
    _history.removeWhere(
      (SukoonMergeChoiceRecordV56 r) =>
          r.roomName == roomName && slotKeyFor(r.label, r.minute) == slotKey,
    );
  }

  /// Forget [roomName]'s recorded choices (all its slots); other
  /// rooms keep theirs.
  void clearRoom(String roomName) {
    _byRoom.remove(roomName);
    _byRoomSlot.remove(roomName);
    _slotMeta.remove(roomName);
    _history.removeWhere(
      (SukoonMergeChoiceRecordV56 r) => r.roomName == roomName,
    );
  }

  /// Forget every recorded choice in every room and slot.
  void clear() {
    _byRoom.clear();
    _byRoomSlot.clear();
    _slotMeta.clear();
    _history.clear();
    _lastAtMinute = null;
  }
}

/// The result of [sukoonScheduleMergeLearnPerRoomSlotV56]: the merged
/// schedule (inside [result]), one explained decision per
/// conflict, and how many conflicts the learned preference
/// decided ([learnedCount]).
class SukoonScheduleMergeLearnPerRoomSlotResultV56 {
  const SukoonScheduleMergeLearnPerRoomSlotResultV56({
    required this.result,
    required this.decisions,
    required this.learnedCount,
    this.roomName = '',
  });

  /// Target room this merge (and its learning) belongs to.
  final String roomName;

  /// The underlying merge: merged slots, conflicts, counts.
  final SukoonScheduleMergeConflictsResultV56 result;

  /// One decision per conflict, in conflict order: learned,
  /// manual, or auto-rule — each with its Arabic reason.
  final List<SukoonMergeAutoDecisionV56> decisions;

  /// Conflicts decided by the room+slot learned preference (≥٦٠٠‰).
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

  /// Arabic one-liner for the surface.
  String get summaryAr =>
      'حُلّ ${_arDigits(decisions.length)} تعارضًا: '
      'تعلّم ${_arDigits(learnedCount)} · '
      'قواعد ${_arDigits(autoCount)} · '
      'يدوي ${_arDigits(manualCount)}';
}

/// Merge [source] into [target] for room [roomName], letting
/// [learner]'s PER ROOM + SLOT learned preference decide the
/// conflicts it is confident about in that room and slot.
///
/// Per conflict, in order: an explicit entry in [resolutions]
/// (manual) always wins; else the learner's suggestion for
/// [roomName] AND that conflict's slot (label + minute) applies
/// when its confidence in that room + slot is ≥٦٠٠‰ — reported
/// as a [SukoonMergeAutoRuleV56.learnedPreference] decision
/// whose written Arabic reason names the room, the slot, the
/// side, the confidence and that room + slot's counts; else the
/// announced auto [options] rules decide exactly as in
/// [sukoonScheduleMergeAutoV56]. Choices recorded for other
/// rooms or other slots never influence this merge. Nothing is
/// silently overwritten:
/// every conflict yields one explained decision. Pure with
/// respect to the learner — this function reads it, never records
/// into it (recording is the sheet's confirm step; cancelling the
/// sheet teaches nothing).
SukoonScheduleMergeLearnPerRoomSlotResultV56
sukoonScheduleMergeLearnPerRoomSlotV56({
  required List<SukoonScheduleSlotV56> target,
  required List<SukoonScheduleSlotV56> source,
  required SukoonMergeLearnerPerRoomSlotV56 learner,
  required String roomName,
  SukoonMergeAutoOptionsV56 options = const SukoonMergeAutoOptionsV56(),
  Map<String, SukoonConflictResolutionV56> resolutions =
      const <String, SukoonConflictResolutionV56>{},
}) {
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
            'لخانة «${c.label} ${c.target.timeLabel}»',
        roomName: roomName,
      );
      continue;
    }
    final SukoonConflictResolutionV56? suggestion = learner.suggestResolution(
      roomName: roomName,
      conflict: c,
    );
    final int confidence = learner.confidencePermilleFor(
      roomName: roomName,
      conflict: c,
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
          '«${c.label} ${c.target.timeLabel}» من اختياراتك فيها: '
          'تميل إلى $side بثقة ${_arDigits(confidence)} بالألف '
          '(${_arDigits(learner.keepTargetCountForRoomSlot(roomName, c.label, c.minute))} '
          'إبقاء مقابل '
          '${_arDigits(learner.useSourceCountForRoomSlot(roomName, c.label, c.minute))} '
          'استخدام في هذه الغرفة وهذه الخانة)',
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
  return SukoonScheduleMergeLearnPerRoomSlotResultV56(
    result: auto.result,
    decisions: List<SukoonMergeAutoDecisionV56>.unmodifiable(
      <SukoonMergeAutoDecisionV56>[
        for (final SukoonMergeConflictV56 c in probe.conflicts)
          if (decided[c.key] != null) decided[c.key]!,
      ],
    ),
    learnedCount: learnedCount,
    roomName: roomName,
  );
}

/// Room schedule merge that learns PER ROOM + SLOT from manual
/// choices.
///
/// Solid calm surface naming the target [roomName]: what the
/// learner has learned in this room, slot by slot
/// ([SukoonMergeLearnerPerRoomSlotV56.explanationArForRoom]),
/// conflict / addition / learned counts for this merge, and
/// «مراجعة الدمج والتعلّم» opening the sheet. The sheet lists
/// every conflict (target line vs source line) pre-decided by
/// that room + slot's learned preference (≥٦٠٠‰, reason naming
/// the room and the slot) or the announced auto rules — each
/// with its Arabic reason — and per-conflict choice chips
/// «إبقاء الهدف» / «استخدام المصدر» (≥٤٨px, keyboard-focusable,
/// semantics selected) to override; manual always wins.
/// «تأكيد الدمج» records ONLY the chips the user actually
/// touched into [learner] under [roomName] and that slot
/// (defaults never teach — no self-reinforcing loop), applies
/// through [onApply] exactly once; «إلغاء» discards and nothing
/// fires or is learned.
class SukoonRoomScheduleMergeLearnPerRoomSlotV56 extends StatefulWidget {
  const SukoonRoomScheduleMergeLearnPerRoomSlotV56({
    super.key,
    required this.target,
    required this.source,
    required this.learner,
    required this.roomName,
    required this.onApply,
    this.sourceRoomName,
    this.dark = false,
  });

  /// Target room slots (kept unless a conflict resolves away).
  final List<SukoonScheduleSlotV56> target;

  /// Source room slots being merged in.
  final List<SukoonScheduleSlotV56> source;

  /// The per room+slot learner: read for this room's slot
  /// suggestions, written on confirm with the user's explicit
  /// chip choices only, under [roomName] and that slot.
  final SukoonMergeLearnerPerRoomSlotV56 learner;

  /// Target room name — learning, confidence and reasons are
  /// scoped to this room and each slot alone.
  final String roomName;

  /// Optional source room name, shown on the surface when given.
  final String? sourceRoomName;

  /// Fires once per confirmed merge with the full learn result
  /// (merged slots inside `result`, explained decisions,
  /// learnedCount).
  final ValueChanged<SukoonScheduleMergeLearnPerRoomSlotResultV56> onApply;
  final bool dark;

  @override
  State<SukoonRoomScheduleMergeLearnPerRoomSlotV56> createState() =>
      _SukoonRoomScheduleMergeLearnPerRoomSlotV56State();
}

class _SukoonRoomScheduleMergeLearnPerRoomSlotV56State
    extends State<SukoonRoomScheduleMergeLearnPerRoomSlotV56> {
  SukoonScheduleMergeLearnPerRoomSlotResultV56? _lastApplied;

  SukoonScheduleMergeLearnPerRoomSlotResultV56 get _preview =>
      sukoonScheduleMergeLearnPerRoomSlotV56(
        target: widget.target,
        source: widget.source,
        learner: widget.learner,
        roomName: widget.roomName,
      );

  Future<void> _openSheet() async {
    HapticFeedback.selectionClick();
    final SukoonScheduleMergeLearnPerRoomSlotResultV56? result =
        await showModalBottomSheet<
          SukoonScheduleMergeLearnPerRoomSlotResultV56
        >(
          context: context,
          isScrollControlled: true,
          backgroundColor: const Color(0x00000000),
          builder: (BuildContext sheetContext) => _MergeLearnSheetBody(
            target: widget.target,
            source: widget.source,
            learner: widget.learner,
            roomName: widget.roomName,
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
    final SukoonScheduleMergeLearnPerRoomSlotResultV56 preview = _preview;
    final String summary =
        'تعارضات ${_arDigits(preview.conflicts.length)} · '
        'يُضاف ${_arDigits(preview.result.addedCount)} · '
        'سيحسم التعلّم ${_arDigits(preview.learnedCount)}';

    return Container(
      key: const ValueKey<String>('room-schedule-merge-learn-v56'),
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
                      ? 'دمج جدول غرفة «${widget.roomName}» بتعلّم '
                            'اختياراتك لكل خانة فيها'
                      : 'دمج جدول «${widget.sourceRoomName}» في غرفة '
                            '«${widget.roomName}» بتعلّم اختياراتك لكل خانة فيها',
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
            label: widget.learner.explanationArForRoom(widget.roomName),
            child: ExcludeSemantics(
              child: Text(
                key: const ValueKey<String>(
                  'merge-learn-surface-explanation-v56',
                ),
                widget.learner.explanationArForRoom(widget.roomName),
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
                key: const ValueKey<String>('merge-learn-summary-v56'),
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
            buttonKey: const ValueKey<String>('merge-learn-open-v56'),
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
                  key: const ValueKey<String>('merge-learn-applied-v56'),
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
    required this.roomName,
    required this.dark,
  });

  final List<SukoonScheduleSlotV56> target;
  final List<SukoonScheduleSlotV56> source;
  final SukoonMergeLearnerPerRoomSlotV56 learner;
  final String roomName;
  final bool dark;

  @override
  State<_MergeLearnSheetBody> createState() => _MergeLearnSheetBodyState();
}

class _MergeLearnSheetBodyState extends State<_MergeLearnSheetBody> {
  late final SukoonScheduleMergeLearnPerRoomSlotResultV56 _preview =
      sukoonScheduleMergeLearnPerRoomSlotV56(
        target: widget.target,
        source: widget.source,
        learner: widget.learner,
        roomName: widget.roomName,
      );
  late final Map<String, SukoonConflictResolutionV56> _resolutions =
      <String, SukoonConflictResolutionV56>{
        for (final SukoonMergeAutoDecisionV56 d in _preview.decisions)
          d.conflict.key: d.conflict.resolution,
      };
  final Set<String> _touched = <String>{};

  SukoonMergeAutoDecisionV56? _decisionFor(SukoonMergeConflictV56 conflict) {
    for (final SukoonMergeAutoDecisionV56 d in _preview.decisions) {
      if (d.conflict.key == conflict.key) return d;
    }
    return null;
  }

  void _choose(SukoonMergeConflictV56 conflict, SukoonConflictResolutionV56 r) {
    // Even re-tapping the pre-decided side is an explicit manual
    // choice and is recorded on confirm.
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
        resolution: _resolutions[conflict.key]!,
      );
    }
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
                    'ميلك فيها',
                roomName: widget.roomName,
              )
            else
              _decisionFor(conflict)!,
        ];
    Navigator.of(context).pop(
      SukoonScheduleMergeLearnPerRoomSlotResultV56(
        result: result,
        decisions: List<SukoonMergeAutoDecisionV56>.unmodifiable(decisions),
        learnedCount: decisions
            .where(
              (SukoonMergeAutoDecisionV56 d) =>
                  d.rule == SukoonMergeAutoRuleV56.learnedPreference,
            )
            .length,
        roomName: widget.roomName,
      ),
    );
  }

  Widget _conflictRow(
    SukoonV28Palette p,
    int index,
    SukoonMergeConflictV56 conflict,
  ) {
    final SukoonConflictResolutionV56 chosen =
        _resolutions[conflict.key] ?? SukoonConflictResolutionV56.keepTarget;
    final bool touched = _touched.contains(conflict.key);
    final String reason = touched
        ? 'اختيار يدوي — سيُسجّل للتعلّم عند التأكيد'
        : (_decisionFor(conflict)?.reasonAr ?? '');
    Widget chip(
      SukoonConflictResolutionV56 resolution,
      String label,
      String keySuffix,
    ) {
      final bool selected = chosen == resolution;
      return Expanded(
        child: _SeedButton(
          buttonKey: ValueKey<String>(
            'merge-learn-conflict-$index-$keySuffix-v56',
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
                  key: ValueKey<String>('merge-learn-title-v56-$index'),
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
            key: ValueKey<String>('merge-learn-target-v56-$index'),
            'الهدف: ${conflict.target.line}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
          ),
          Text(
            key: ValueKey<String>('merge-learn-source-v56-$index'),
            'المصدر: ${conflict.source.line}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SukoonTypeScaleV26.caption(p.muted).copyWith(height: 1.5),
          ),
          if (reason.isNotEmpty) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              key: ValueKey<String>('merge-learn-reason-v56-$index'),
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
                SukoonConflictResolutionV56.keepTarget,
                'إبقاء الهدف',
                'keep',
              ),
              const SizedBox(width: 10),
              chip(
                SukoonConflictResolutionV56.useSource,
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
    final SukoonScheduleMergeConflictsResultV56 result =
        sukoonScheduleMergeConflictsV56(
          source: widget.source,
          target: widget.target,
          resolutions: _resolutions,
          roomName: widget.roomName,
        );

    return _sheetShell(
      bodyKey: const ValueKey<String>('merge-learn-sheet-v56'),
      p: p,
      children: <Widget>[
        Row(
          children: <Widget>[
            SukoonSeedMarkV26(size: 9, color: p.seed),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'دمج جدول غرفة «${widget.roomName}» بتعلّم اختياراتك لكل خانة فيها',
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
          label: widget.learner.explanationArForRoom(widget.roomName),
          child: ExcludeSemantics(
            child: Text(
              key: const ValueKey<String>('merge-learn-explanation-v56'),
              widget.learner.explanationArForRoom(widget.roomName),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: SukoonTypeScaleV26.body(p.muted)
                  .copyWith(fontWeight: FontWeight.w700, height: 1.8),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          key: const ValueKey<String>('merge-learn-sheet-summary-v56'),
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
            key: const ValueKey<String>('merge-learn-none-v56'),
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
                buttonKey: const ValueKey<String>('merge-learn-cancel-v56'),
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
                buttonKey: const ValueKey<String>('merge-learn-confirm-v56'),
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
// 4. Undo swipe preview — nine compact stages, counter chip
// ---------------------------------------------------------------------------

/// The undo island that previews one to NINE steps before
/// committing, on compact ٤٨px-spaced thresholds, with
/// ABBREVIATED action labels and a visible COUNTER chip.
///
/// ٩٢٪ width black island, mini history of the last nine entries
/// (undone struck through, labels abbreviated by
/// [sukoonAbbreviateActionLabelV56]), «تراجع» / «إعادة» buttons
/// for one step, and a counter chip («٠/٩» at rest) that updates
/// during the drag to the previewed stage count («٥/٩» …
/// «٩/٩», semantics «المرحلة ٥ من ٩»). Swiping toward the reading
/// end (leftward in RTL, rightward in LTR) previews undo; toward
/// the reading start previews redo. The compact preview line
/// names the steps it would take in short form — one past ٤٨px,
/// then one more each ٤٨px: ٩٦ / ١٤٤ / ١٩٢ / ٢٤٠ / ٢٨٨ / ٣٣٦ /
/// ٣٨٤ / ٤٣٢ for nine («التراجع ٩ خطوات: حفظ، تصدير، أرشفة، …»,
/// most recent first) — always capped by what actually exists.
/// Releasing past ٤٨px commits exactly the previewed steps
/// through [onUndoSteps] / [onRedoSteps], once, with the count.
/// Releasing at or below ٤٨px cancels and nothing fires. The
/// island's visual offset is capped (٢٥٦ × ٠٫٠٨px) so it never
/// clips, however far the finger travels. Keyboard arrows
/// commit one step in their
/// reading direction. The island holds no history state;
/// [entries] (chronological, last = most recent) is the parent's
/// truth. Full labels stay in the headline and semantics.
class SukoonUndoSwipePreview9V56 extends StatefulWidget {
  const SukoonUndoSwipePreview9V56({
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

  /// Past this drag distance, the preview grows to eight steps.
  static const double eightStepThreshold = 384;

  /// Past this drag distance, the preview grows to nine steps.
  static const double nineStepThreshold = 432;

  /// All nine compact stage thresholds, in order (٤٨px steps).
  static const List<double> stageThresholds = <double>[
    commitThreshold,
    twoStepThreshold,
    threeStepThreshold,
    fourStepThreshold,
    fiveStepThreshold,
    sixStepThreshold,
    sevenStepThreshold,
    eightStepThreshold,
    nineStepThreshold,
  ];

  /// Drag distance at which the preview strip appears.
  static const double previewThreshold = 12;

  /// Visual offset cap in px: the island never translates further,
  /// so a ٤٣٢px+ swipe cannot push it into clipping.
  static const double maxOffsetPx = 256 * 0.08;

  @override
  State<SukoonUndoSwipePreview9V56> createState() =>
      _SukoonUndoSwipePreview9V56State();
}

class _SukoonUndoSwipePreview9V56State
    extends State<SukoonUndoSwipePreview9V56> {
  double _dragDx = 0;
  bool _dragging = false;
  Offset? _dragStartGlobal;
  final FocusNode _focus = FocusNode(debugLabel: 'SukoonUndoSwipePreview9V56');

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
  /// (٤٨ / ٩٦ / ١٤٤ / ١٩٢ / ٢٤٠ / ٢٨٨ / ٣٣٦ / ٣٨٤ / ٤٣٢), one
  /// named while approaching the first so the finger sees what is
  /// coming, capped by what actually exists (at most nine).
  int _previewSteps(double absDx, int available) {
    if (available <= 0) return 0;
    int wanted = 1;
    for (final double threshold in SukoonUndoSwipePreview9V56.stageThresholds) {
      if (absDx > threshold) wanted++;
    }
    // Approaching (≤٤٨) previews one; past ٤٨ the count is the
    // number of thresholds passed, at most nine.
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
    // Measured drag may run past the nine-step threshold; the
    // VISUAL offset is capped separately in build.
    return (global.dx - start.dx).clamp(-640, 640);
  }

  void _onDragEnd(bool rtl) {
    final double dx = _dragDx;
    setState(() {
      _dragDx = 0;
      _dragging = false;
    });
    if (dx.abs() <= SukoonUndoSwipePreview9V56.commitThreshold) return;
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

  /// Compact preview: verb + count + ABBREVIATED names joined
  /// «، », so all nine stages fit the island without clipping.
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

    final List<SukoonUndoEntryV49> mini = widget.entries.length <= 9
        ? widget.entries.reversed.toList()
        : widget.entries.sublist(widget.entries.length - 9).reversed.toList();

    final Color quietButton = Color.lerp(p.island, p.onIsland, 0.14)!;
    final Color quietBorder = Color.lerp(p.island, p.onIsland, 0.32)!;
    final Color mutedOnIsland = Color.lerp(p.onIsland, p.island, 0.38)!;
    final Color previewFill = Color.lerp(p.island, p.accent, 0.45)!;

    final bool showPreview =
        _dragging &&
        _dragDx.abs() >= SukoonUndoSwipePreview9V56.previewThreshold;
    final bool towardEnd = rtl ? _dragDx < 0 : _dragDx > 0;
    final bool pastThreshold =
        _dragDx.abs() > SukoonUndoSwipePreview9V56.commitThreshold;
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
    // Visible counter chip: previewed stage count out of nine,
    // «٠/٩» at rest, updating live during the drag.
    final int counterSteps = showPreview ? steps : 0;
    final String counterText = '${_arDigits(counterSteps)}/٩';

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
              '${showPreview ? '، $previewText، المرحلة '
                        '${_arDigits(counterSteps)} من ٩، $previewHint' : ''}',
          child: Focus(
            focusNode: _focus,
            onKeyEvent: _onKey,
            child: GestureDetector(
              key: const ValueKey<String>('undo-swipe-preview9-v56'),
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
                // Offset capped: a nine-stage swipe never pushes the
                // ٩٢٪ island into clipping.
                offset: Offset(
                  (_dragDx.clamp(-256, 256) * 0.08).clamp(
                    -SukoonUndoSwipePreview9V56.maxOffsetPx,
                    SukoonUndoSwipePreview9V56.maxOffsetPx,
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
                                    'undo-swipe9-headline-v56',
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
                                    'undo-swipe9-subline-v56',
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
                            label: 'المرحلة ${_arDigits(counterSteps)} من ٩',
                            child: ExcludeSemantics(
                              child: Container(
                                key: const ValueKey<String>(
                                  'undo-swipe9-counter-v56',
                                ),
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
                                    'undo-swipe9-counter-text-v56',
                                  ),
                                  counterText,
                                  maxLines: 1,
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
                                      'undo-swipe9-row-v56-$i',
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
                      if (showPreview)
                        Container(
                          key: const ValueKey<String>(
                            'undo-swipe9-preview-strip-v56',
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
                                    'undo-swipe9-preview-text-v56',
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
                                  'undo-swipe9-preview-hint-v56',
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
                          'اسحب لمعاينة التراجع أو الإعادة — أبعد لتسع خطوات',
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
                                'undo-swipe9-undo-v56',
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
                                'undo-swipe9-redo-v56',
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
// Audit — the gen-17 controls composition, re-verified in code
// ---------------------------------------------------------------------------

/// The v56 controls described for `SukoonSlopAudit.check`: four named
/// pieces, varied spacing and radii, the v26 type scale, zero
/// gradients/shadows/decorative glass (the seven-room island, the
/// undo island and the two sheets are the functional-glass
/// surfaces), one sage accent (gold seed is a micro shape), every
/// state present, smallest target 48, body line-height 1.8.
/// [passes] is the ship gate (audit ≤ ٥/٣٠).
abstract final class SukoonControlAuditV56 {
  /// Every control in the library, Arabic names for docs and demo.
  static const List<String> controlNames = <String>[
    'جزيرة انتقال حي لسبع غرف في صفين (أربع وثلاث خلايا) بأسماء مختصرة',
    'نطاق مقارنة أربع فترات بتصدير حزمة مع README وسجل تغييرات ودليل مساهمة عربي ومانيفست',
    'دمج جدول غرف يتعلّم لكل غرفة وخانة على حدة ويفسّر قراره باسميهما',
    'جزيرة تراجع بمعاينة مدمجة حتى تسع خطوات وعدّاد مراحل ظاهر',
  ];

  /// The composition as audit numbers + specific copy.
  static const SukoonSlopAuditInput auditInput = SukoonSlopAuditInput(
    copyLines: <String>[
      'المعيشة: صباح ← عمل · ٢٣٫٠° — الغرف السبع تنتقل الآن معًا',
      'تم تصدير الحزمة: README.md + CHANGELOG.md + CONTRIBUTING.md + '
          'sukoon-compare.csv + sukoon-compare.md + manifest.json',
      'تعلّم في غرفة «النوم» لخانة «صباحًا ٧:٠٠»: تميل إلى إبقاء '
          'الهدف بثقة ٨٠٠ بالألف',
      'التراجع ٩ خطوات (٩/٩): حفظ، تصدير، أرشفة، ضغط، تسمية، حذف، نقل، إنشاء، إعدادات',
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

  /// Live audit verdict for the gen-17 controls composition.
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
