// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v35 (smart) — the v34 week simulation becomes one
/// voice + island plan the user may apply (or not), karaoke words
/// are auto-aligned to onset timestamps from the host's own
/// recording, and seat prices move dynamically inside published
/// floor/ceiling bounds with a waitlist that only ever offers
/// truly adjacent seats.
///
/// Three linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no recording, no TTS engine, no
/// socket, no network, no timers, no file-system reads — every
/// clock is injected or passed in, so results are deterministic
/// and testable):
///
///  * [SukoonMorningVoiceIslandPlannerV35] — takes the v34 week
///    simulation result and builds ONE plan object for the whole
///    week: per morning, the island live-pill timeline (show,
///    summary lands, voice due/deferred/skipped, hide — with
///    states) and the voice summary slot, scheduled through
///    v33's quiet-aware scheduler. Voice never speaks inside
///    quiet hours: it is deferred to the end of quiet, or
///    skipped for that morning when quiet would push it past
///    ١١:٠٠, and either outcome is declared in Arabic with the
///    numbers. The plan is a prediction built on a simulation:
///    [SukoonMorningVoiceIslandPlanV35.applied] is false until
///    the user explicitly applies it, and the dispatcher refuses
///    to hand an unapplied plan to any TTS adapter. Speaking is
///    the host's, through [SukoonHostTtsAdapterV35]; the bundled
///    [SukoonMockTtsAdapterV35] records requests and declares, in
///    Arabic, that it simulated and spoke nothing. Urgent items
///    bypass plan, pill, voice slot and quiet hours alike,
///    always — in the plan, in the dispatcher, and as a constant
///    no reading of the plan can talk itself out of.
///  * [SukoonKaraokeAutoAlignerV35] — the host supplies onset
///    timestamps (integer milliseconds, from its own recording
///    analysis) plus lyrics lines with spans. Words are matched
///    to onsets by dynamic programming (monotonic, one onset per
///    word at most, distance-capped), outliers far from every
///    expected word start are rejected and reported, and every
///    word is declared measured-from-onset or estimated
///    (interpolated between anchors, or proportional when a line
///    has no anchor) with a per-mille confidence that is a stated
///    heuristic, not a probability. The DAW export carries a
///    marker per word — JSON, Reaper-style `.rpp`, generic text,
///    deterministic byte-for-byte — and no audio item anywhere:
///    this library invents no audio and records none.
///  * [SukoonDynamicSeatPricingV35] — per v34 price zone, a
///    published floor and ceiling in exact integer piastres. The
///    price moves by a stated integer rule (zone occupancy read
///    from the v33 seat map, waitlist length and time to event
///    stated by the host), is stepped, then clamped to the
///    bounds LAST, so it can never land above the ceiling or
///    below the floor; every reprice — changed or not — is
///    recorded in a ledger and explained in Arabic with its
///    inputs and its bound check. [SukoonAdjacentSeatWaitlistV35]
///    is the queue for parties who must sit together: only a
///    contiguous block in one row counts (enough scattered seats
///    is honestly "not adjacent yet"), offers hold real seats on
///    the map at the current dynamic price with an expiry, the
///    offered total is locked even if the price later moves, and
///    promotion follows fair join order among parties that fit.
///
/// Honest limits, stated where they bite: a plan built on a week
/// simulation is a prediction from assumed reactions, not a
/// promise about the user, and applying it schedules nothing by
/// itself — the host's adapter does that, or does not. Onsets are
/// only as honest as the host's recording analysis; alignment
/// matches numbers to words, it cannot hear whether an onset was
/// really that word, and confidence is a distance heuristic, not
/// a measured probability. A dynamic price inside declared bounds
/// is still a price the host chose to move; the bounds, the rule
/// and every change are published here so the move is auditable,
/// not so it is automatically fair. Prices stay exact because
/// they are integer piastres throughout; times are integer
/// minutes/milliseconds; confidence is integer per-mille.
///
/// Design: calm identity (docs/ANTI_SLOP.md). Solid surfaces, one
/// sage accent, gold only as the seed micro-mark, ledger rows,
/// Arabic body line-height 1.8, never letter-spaced Arabic.
/// Glass appears only where it is functional. No glow, no blobs,
/// no gradient text, no emoji icons, no hype copy, no fake
/// metrics — every number below is computed from its inputs.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v31/sukoon_smart_v31.dart';
import '../v33/sukoon_smart_v33.dart';
import '../v34/sukoon_smart_v34.dart';

/// Version stamp for v35 smart artifacts.
const String sukoonSmartV35Version = '35.0.0';

// Palette (file-local, mirrors v27–v34 anti-slop tokens) ---------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _gold = Color(0xFFC9A86A);
const Color _hairline = Color(0xFFD8D2BE);
const Color _surface = Color(0xFFFBF8EE);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

/// Arabic body: line-height 1.8, no letter-spacing, ever.
TextStyle _body(double size, FontWeight w, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: w,
  color: c,
  height: 1.8,
);

TextStyle _title(double size, Color c) => TextStyle(
  fontFamilyFallback: _fontFallback,
  fontSize: size,
  fontWeight: FontWeight.w800,
  color: c,
  height: 1.35,
);

BorderRadiusDirectional _petal(double r) => BorderRadiusDirectional.only(
  topStart: Radius.circular(r),
  topEnd: Radius.circular(r),
  bottomStart: Radius.circular(r),
  bottomEnd: Radius.circular(r * 0.3),
);

String _arabicDigits(int v) {
  final String sign = v < 0 ? '−' : '';
  return '$sign${v.abs().toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join()}';
}

/// Minute-of-day label through v31's Arabic clock.
String _clockLabel(int minuteOfDay) {
  final int m = ((minuteOfDay % 1440) + 1440) % 1440;
  return sukoonArabicClockLabel(m ~/ 60, m % 60);
}

/// Per-mille as an Arabic percent: 850 → «٨٥٪» (integer math,
/// rounded half up from per-mille to percent).
String _percentLabel(int permille) => '${_arabicDigits((permille + 5) ~/ 10)}٪';

/// Milliseconds as Arabic seconds with up to 3 decimals, integer
/// math only: 12345 → «١٢٫٣٤٥».
String _secondsLabel(int ms) {
  final int whole = ms ~/ 1000;
  final int frac = (ms % 1000).abs();
  if (frac == 0) return _arabicDigits(whole);
  String fracText = frac.toString().padLeft(3, '0');
  while (fracText.endsWith('0')) {
    fracText = fracText.substring(0, fracText.length - 1);
  }
  final String fracAr = fracText
      .split('')
      .map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)])
      .join();
  return '${_arabicDigits(whole)}٫$fracAr';
}

class _Seed extends StatelessWidget {
  const _Seed();
  @override
  Widget build(BuildContext context) => Container(
    width: 7,
    height: 7,
    decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: _petal(28),
      border: Border.all(color: _hairline),
    ),
    child: child,
  );
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.index,
    required this.label,
    required this.value,
    this.note,
    this.last = false,
  });
  final String index;
  final String label;
  final String value;
  final String? note;
  final bool last;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: last ? null : const Border(bottom: BorderSide(color: _hairline)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 36,
          child: Text(index, style: _body(12.5, FontWeight.w800, _gold)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(label, style: _body(15, FontWeight.w700, _ink)),
              if (note != null)
                Text(note!, style: _body(13, FontWeight.w500, _muted)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: _body(15, FontWeight.w800, _ink),
          ),
        ),
      ],
    ),
  );
}

class _CardHead extends StatelessWidget {
  const _CardHead({required this.kickerAr, required this.titleAr, this.noteAr});
  final String kickerAr;
  final String titleAr;
  final String? noteAr;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Row(
        children: <Widget>[
          const _Seed(),
          const SizedBox(width: 8),
          Text(kickerAr, style: _body(12.5, FontWeight.w700, _sage)),
        ],
      ),
      const SizedBox(height: 4),
      Text(titleAr, style: _title(22, _ink)),
      if (noteAr != null)
        Text(noteAr!, style: _body(14, FontWeight.w500, _muted)),
      const SizedBox(height: 8),
    ],
  );
}

/// A solid sage text action. No pill chrome, no glow: a word the
/// host wires up, in the ledger voice.
class _TextAction extends StatelessWidget {
  const _TextAction({required this.labelAr, required this.onTap});
  final String labelAr;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(labelAr, style: _body(14, FontWeight.w800, _sage)),
    ),
  );
}

/// A calm solid meter: hairline track, sage fill, gold seed at the
/// end of the fill. [fraction] is clamped 0..1.
class _Meter extends StatelessWidget {
  const _Meter({required this.fraction});
  final double fraction;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double w = constraints.maxWidth;
      final double fill = w * fraction.clamp(0.0, 1.0);
      return SizedBox(
        height: 10,
        child: Stack(
          children: <Widget>[
            PositionedDirectional(
              start: 0,
              top: 4,
              child: Container(width: w, height: 2, color: _hairline),
            ),
            PositionedDirectional(
              start: 0,
              top: 3,
              child: Container(
                width: fill,
                height: 4,
                decoration: BoxDecoration(
                  color: _sage,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            if (fill > 0)
              PositionedDirectional(
                start: math.max(0, fill - 7),
                top: 1.5,
                child: const _Seed(),
              ),
          ],
        ),
      );
    },
  );
}

/// Shared audit description for the v35 smart ledgers, same
/// geometry as v28–v34: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — functional glass only where
/// a surface floats over host content — one sage accent (gold
/// seed is a micro-mark), flat nesting, body line-height 1.8,
/// tap targets ≥ 48. Feed it to `SukoonSlopAudit.check`.
SukoonSlopAuditInput sukoonSmartAuditInputV35(List<String> copyLines) =>
    SukoonSlopAuditInput(
      copyLines: copyLines,
      spacings: const <double>[20, 24, 12, 28, 8, 20],
      cardHeights: const <double>[152],
      radii: const <double>[30, 20],
      typeSizes: SukoonTypeScaleV26.sizes,
      centeredBlocks: 0,
      totalBlocks: 6,
      functionalGlassCount: 1,
      minTapTarget: 48,
    );

// ===========================================================================
// 1. Week simulation -> one voice + island plan (prediction, unapplied)
// ===========================================================================

/// The user's quiet hours as minutes of day. A window whose start
/// equals its end is no quiet at all; a start after the end wraps
/// past midnight (٢٢:٠٠ → ٧:٠٠). Integer minutes throughout.
@immutable
class SukoonQuietHoursV35 {
  const SukoonQuietHoursV35({
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
  });

  final int startMinuteOfDay;
  final int endMinuteOfDay;

  int get _start => ((startMinuteOfDay % 1440) + 1440) % 1440;
  int get _end => ((endMinuteOfDay % 1440) + 1440) % 1440;

  bool get isNone => _start == _end;

  /// Length of the quiet window in minutes; 0 when there is none.
  int get lengthMinutes {
    if (isNone) return 0;
    return _start < _end ? _end - _start : 1440 - _start + _end;
  }

  bool isQuietAt(int minuteOfDay) {
    if (isNone) return false;
    final int m = ((minuteOfDay % 1440) + 1440) % 1440;
    if (_start < _end) return m >= _start && m < _end;
    return m >= _start || m < _end;
  }

  String get labelAr => isNone
      ? 'مفيش ساعات هدوء'
      : 'من ${_clockLabel(_start)} لـ${_clockLabel(_end)} '
            '(${_arabicDigits(lengthMinutes)} دقيقة)';

  Map<String, Object?> toJson() => <String, Object?>{
    'startMinuteOfDay': _start,
    'endMinuteOfDay': _end,
    'lengthMinutes': lengthMinutes,
  };

  factory SukoonQuietHoursV35.fromJson(Map<String, Object?> json) =>
      SukoonQuietHoursV35(
        startMinuteOfDay: (json['startMinuteOfDay']! as num).toInt(),
        endMinuteOfDay: (json['endMinuteOfDay']! as num).toInt(),
      );
}

/// What happens to one morning's voice summary in the plan.
enum SukoonVoiceDispositionV35 {
  /// Speaks at its slot, outside quiet hours.
  scheduled,

  /// Its slot fell in quiet hours; moved to the end of quiet.
  deferredByQuiet,

  /// Quiet would have pushed it past ١١:٠٠; skipped that morning,
  /// declared — the written summary still lands.
  skippedByQuiet,

  /// Voice is switched off in the plan.
  disabled,
}

extension SukoonVoiceDispositionV35X on SukoonVoiceDispositionV35 {
  String get labelAr => switch (this) {
    SukoonVoiceDispositionV35.scheduled => 'الصوت في وقته',
    SukoonVoiceDispositionV35.deferredByQuiet => 'الصوت اتأجل لنهاية الهدوء',
    SukoonVoiceDispositionV35.skippedByQuiet =>
      'الصوت اتلغى النهاردة عشان الهدوء',
    SukoonVoiceDispositionV35.disabled => 'الصوت مقفول',
  };

  bool get willSpeak =>
      this == SukoonVoiceDispositionV35.scheduled ||
      this == SukoonVoiceDispositionV35.deferredByQuiet;
}

/// One beat on a morning's island/voice timeline.
enum SukoonMorningTimelineKindV35 {
  islandShow,
  summaryLands,
  voiceDue,
  voiceDeferred,
  voiceSkipped,
  islandHide,

  /// Urgent items that morning: immediate, outside the timeline's
  /// quiet rules — present so the bypass is visible, not implied.
  urgentImmediate,
}

extension SukoonMorningTimelineKindV35X on SukoonMorningTimelineKindV35 {
  String get labelAr => switch (this) {
    SukoonMorningTimelineKindV35.islandShow => 'حبة الجزيرة تظهر',
    SukoonMorningTimelineKindV35.summaryLands => 'الملخص يوصل',
    SukoonMorningTimelineKindV35.voiceDue => 'الملخص بالصوت',
    SukoonMorningTimelineKindV35.voiceDeferred => 'الصوت مستني نهاية الهدوء',
    SukoonMorningTimelineKindV35.voiceSkipped => 'الصوت اتلغى النهاردة',
    SukoonMorningTimelineKindV35.islandHide => 'حبة الجزيرة تختفي',
    SukoonMorningTimelineKindV35.urgentImmediate => 'عاجل — فورًا',
  };
}

/// The island pill's state at one minute of one planned morning.
enum SukoonIslandPillStateV35 {
  /// Island switched off in the plan.
  disabled,

  /// Before the pill is due.
  waiting,

  /// Pill showing (silently — it is visual, even in quiet).
  showing,

  /// Summary landed, voice held by quiet hours, pill still up.
  quietHold,

  /// Voice slot reached (the host's TTS does the speaking).
  voiceDue,

  /// Pill hidden and voice done or skipped: morning over.
  done,
}

extension SukoonIslandPillStateV35X on SukoonIslandPillStateV35 {
  String get labelAr => switch (this) {
    SukoonIslandPillStateV35.disabled => 'الجزيرة مقفولة',
    SukoonIslandPillStateV35.waiting => 'لسه بدري على الملخص',
    SukoonIslandPillStateV35.showing => 'حبة الجزيرة ظاهرة',
    SukoonIslandPillStateV35.quietHold => 'الصوت مستني نهاية الهدوء',
    SukoonIslandPillStateV35.voiceDue => 'وقت الملخص بالصوت',
    SukoonIslandPillStateV35.done => 'ملخص الصبح خلص',
  };
}

/// One timeline beat: when, what, and the Arabic why. Every beat
/// of a simulation-built plan is a forecast beat.
@immutable
class SukoonMorningTimelineEventV35 {
  const SukoonMorningTimelineEventV35({
    required this.dayIndex,
    required this.date,
    required this.minuteOfDay,
    required this.kind,
    required this.explanationAr,
  });

  /// 1..7 within the planned week.
  final int dayIndex;
  final DateTime date;

  /// Minute of day on the clock face; null only for the urgent
  /// beat, which has no slot because it never waits for one.
  final int? minuteOfDay;
  final SukoonMorningTimelineKindV35 kind;
  final String explanationAr;

  bool get isForecast => true;
  String get labelAr => kind.labelAr;
  String get timeLabelAr =>
      minuteOfDay == null ? 'فورًا' : _clockLabel(minuteOfDay!);

  Map<String, Object?> toJson() => <String, Object?>{
    'dayIndex': dayIndex,
    'date': date.toIso8601String(),
    'minuteOfDay': minuteOfDay,
    'kind': kind.name,
    'isForecast': isForecast,
    'explanationAr': explanationAr,
  };
}

/// One planned morning inside the week plan: the simulation's
/// landing time turned into an island timeline plus a voice slot
/// that respects quiet hours. [isForecast] is always true and
/// [explanationAr] says so: the landing came from assumed
/// reactions, so this morning has not happened either.
@immutable
class SukoonMorningVoiceIslandDayPlanV35 {
  const SukoonMorningVoiceIslandDayPlanV35({
    required this.dayIndex,
    required this.date,
    required this.summaryMinuteOfDay,
    required this.islandShowMinuteOfDay,
    required this.islandHideMinuteOfDay,
    required this.voiceMinuteOfDay,
    required this.voiceDisposition,
    required this.islandDelayedByQuiet,
    required this.capBeforeMinutes,
    required this.capAfterMinutes,
    required this.urgentCount,
    required this.voiceTextAr,
    required this.events,
    required this.explanationAr,
  });

  /// 1..7 within the planned week.
  final int dayIndex;
  final DateTime date;

  /// When the summary lands that morning (simulation forecast).
  final int summaryMinuteOfDay;

  /// Island pill show/hide minutes; null when island is off.
  final int? islandShowMinuteOfDay;
  final int? islandHideMinuteOfDay;

  /// When the voice summary is due; null when voice is off or
  /// quiet hours skipped it for this morning.
  final int? voiceMinuteOfDay;
  final SukoonVoiceDispositionV35 voiceDisposition;

  /// True when the pill's lead time fell in quiet hours, so it
  /// shows with the summary instead of before it.
  final bool islandDelayedByQuiet;

  /// The simulation's cap before/after this morning (forecast).
  final int capBeforeMinutes;
  final int capAfterMinutes;

  /// Urgent items assumed that morning; every one immediate,
  /// bypassing pill, voice slot and quiet hours alike.
  final int urgentCount;

  /// The text the host wants spoken that morning, when it gave
  /// one. Null means the plan holds the slot but invents no
  /// words: the host supplies the summary text, or nothing is
  /// dispatched for this day and that is reported.
  final String? voiceTextAr;

  /// This morning's timeline beats, in clock order (the urgent
  /// beat, having no slot, sorts first).
  final List<SukoonMorningTimelineEventV35> events;
  final String explanationAr;

  bool get isForecast => true;

  /// Urgent always bypasses this day plan. A constant, so no host
  /// reading of the plan can talk itself out of it.
  bool get urgentBypassesAll => true;

  String get summaryLabelAr => _clockLabel(summaryMinuteOfDay);
  String get islandLabelAr => islandShowMinuteOfDay == null
      ? 'الجزيرة مقفولة'
      : 'من ${_clockLabel(islandShowMinuteOfDay!)} لـ'
            '${_clockLabel(islandHideMinuteOfDay ?? islandShowMinuteOfDay!)}';
  String get voiceLabelAr => voiceMinuteOfDay == null
      ? voiceDisposition.labelAr
      : _clockLabel(voiceMinuteOfDay!);

  /// Pill state at [minuteOfDay] on this morning's clock face.
  SukoonIslandPillStateV35 pillStateAt(int minuteOfDay) {
    final int m = ((minuteOfDay % 1440) + 1440) % 1440;
    final int? show = islandShowMinuteOfDay;
    final int? hide = islandHideMinuteOfDay;
    final int? voice = voiceMinuteOfDay;
    if (show == null && voice == null) {
      return m >= summaryMinuteOfDay
          ? SukoonIslandPillStateV35.done
          : SukoonIslandPillStateV35.waiting;
    }
    if (voice != null && m >= voice && m < voice + 15) {
      return SukoonIslandPillStateV35.voiceDue;
    }
    if (voiceDisposition == SukoonVoiceDispositionV35.deferredByQuiet &&
        voice != null &&
        m >= summaryMinuteOfDay &&
        m < voice) {
      return SukoonIslandPillStateV35.quietHold;
    }
    if (show != null && hide != null && m >= show && m < hide) {
      return SukoonIslandPillStateV35.showing;
    }
    final int end = math.max(
      hide ?? summaryMinuteOfDay,
      voice == null ? summaryMinuteOfDay : voice + 15,
    );
    if (m >= end) return SukoonIslandPillStateV35.done;
    if (show == null && m >= summaryMinuteOfDay && voice == null) {
      return SukoonIslandPillStateV35.done;
    }
    if (show == null && voice != null && m >= summaryMinuteOfDay) {
      return SukoonIslandPillStateV35.quietHold;
    }
    return SukoonIslandPillStateV35.waiting;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'dayIndex': dayIndex,
    'date': date.toIso8601String(),
    'isForecast': isForecast,
    'summaryMinuteOfDay': summaryMinuteOfDay,
    'islandShowMinuteOfDay': islandShowMinuteOfDay,
    'islandHideMinuteOfDay': islandHideMinuteOfDay,
    'voiceMinuteOfDay': voiceMinuteOfDay,
    'voiceDisposition': voiceDisposition.name,
    'islandDelayedByQuiet': islandDelayedByQuiet,
    'capBeforeMinutes': capBeforeMinutes,
    'capAfterMinutes': capAfterMinutes,
    'urgentCount': urgentCount,
    'urgentBypassesAll': urgentBypassesAll,
    'voiceTextAr': voiceTextAr,
    'events': events
        .map((SukoonMorningTimelineEventV35 e) => e.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };
}

/// What applying (or refusing to apply) a plan did.
@immutable
class SukoonMorningPlanApplyResultV35 {
  const SukoonMorningPlanApplyResultV35({
    required this.success,
    required this.applied,
    required this.reasonAr,
  });

  final bool success;

  /// The plan's applied state after the call.
  final bool applied;
  final String reasonAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'success': success,
    'applied': applied,
    'reasonAr': reasonAr,
  };
}

/// ONE plan object for the whole simulated week: seven mornings
/// of island pill timelines and voice slots, built from the v34
/// simulation result.
///
/// The plan is a prediction. [applied] starts false and only the
/// user's explicit [applyByUser] flips it; building, reading or
/// exporting the plan applies nothing, schedules nothing and
/// speaks nothing. Even applied, the plan performs nothing by
/// itself — a host TTS/scheduler adapter acts on it, or not.
/// [predictionLabelAr] is the label to show with it, always.
class SukoonMorningVoiceIslandPlanV35 {
  SukoonMorningVoiceIslandPlanV35({
    required this.channelLabelAr,
    required this.days,
    required this.quietHours,
    required this.voiceEnabled,
    required this.islandEnabled,
    required this.startingCapMinutes,
    required this.endingCapMinutes,
    required this.explanationAr,
  });

  final String channelLabelAr;
  final List<SukoonMorningVoiceIslandDayPlanV35> days;
  final SukoonQuietHoursV35 quietHours;
  final bool voiceEnabled;
  final bool islandEnabled;

  /// The simulation's cap at the week's start/end (forecast).
  final int startingCapMinutes;
  final int endingCapMinutes;
  final String explanationAr;

  bool _applied = false;
  DateTime? _appliedAt;

  /// False until the user applies the plan. A simulation-built
  /// plan that nobody applied must never reach a TTS adapter —
  /// the dispatcher enforces exactly that.
  bool get applied => _applied;
  DateTime? get appliedAt => _appliedAt;
  bool get isPrediction => true;
  String get predictionLabelAr =>
      'خطة متوقعة من محاكاة — ما اتطبقتش لسه، وردود الفعل مفترضة';

  /// Urgent always bypasses the whole plan. A constant.
  bool get urgentBypassesAll => true;

  int get voiceScheduledDays => days
      .where(
        (SukoonMorningVoiceIslandDayPlanV35 d) =>
            d.voiceDisposition == SukoonVoiceDispositionV35.scheduled,
      )
      .length;
  int get voiceDeferredDays => days
      .where(
        (SukoonMorningVoiceIslandDayPlanV35 d) =>
            d.voiceDisposition == SukoonVoiceDispositionV35.deferredByQuiet,
      )
      .length;
  int get voiceSkippedDays => days
      .where(
        (SukoonMorningVoiceIslandDayPlanV35 d) =>
            d.voiceDisposition == SukoonVoiceDispositionV35.skippedByQuiet,
      )
      .length;
  int get totalUrgentImmediate => days.fold(
    0,
    (int s, SukoonMorningVoiceIslandDayPlanV35 d) => s + d.urgentCount,
  );

  /// The whole week's beats, day by day in clock order.
  List<SukoonMorningTimelineEventV35> get timeline =>
      <SukoonMorningTimelineEventV35>[
        for (final SukoonMorningVoiceIslandDayPlanV35 d in days) ...d.events,
      ];

  SukoonMorningVoiceIslandDayPlanV35? dayPlan(int dayIndex) {
    for (final SukoonMorningVoiceIslandDayPlanV35 d in days) {
      if (d.dayIndex == dayIndex) return d;
    }
    return null;
  }

  /// The user applies the plan. This flips [applied] and records
  /// when; it still schedules and speaks nothing — dispatch to a
  /// host adapter is a separate, visible step. Applying twice
  /// refuses: a second apply would pretend a new decision.
  SukoonMorningPlanApplyResultV35 applyByUser({required DateTime at}) {
    if (_applied) {
      return SukoonMorningPlanApplyResultV35(
        success: false,
        applied: true,
        reasonAr:
            'الخطة متطبقة أصلًا من قبل كده — تطبيق تاني مش هيغيّر '
            'حاجة، ولو عايز خطة جديدة اعمل محاكاة جديدة.',
      );
    }
    _applied = true;
    _appliedAt = at;
    return SukoonMorningPlanApplyResultV35(
      success: true,
      applied: true,
      reasonAr:
          'طبّقت خطة الأسبوع بنفسك: ${_arabicDigits(days.length)} '
          'صباح، الصوت هيتكلم ${_arabicDigits(voiceScheduledDays)} '
          'يوم في وقته و${_arabicDigits(voiceDeferredDays)} يوم بعد '
          'نهاية الهدوء'
          '${voiceSkippedDays > 0 ? '، و${_arabicDigits(voiceSkippedDays)} يوم الصوت ملغي عشان الهدوء' : ''}. '
          'التطبيق نفسه ما جدوَلش ولا نطق حاجة — الجدولة والنطق على '
          'التطبيق المضيف. والعاجل بيوصلك فورًا بره الخطة كلها.',
    );
  }

  List<String> get copyLines => <String>[
    'خطة صوت وجزيرة لأسبوع — $channelLabelAr',
    predictionLabelAr,
    explanationAr,
    for (final SukoonMorningVoiceIslandDayPlanV35 d in days)
      'اليوم ${_arabicDigits(d.dayIndex)} (توقع): ملخص '
          '${d.summaryLabelAr}، جزيرة ${d.islandLabelAr}، صوت '
          '${d.voiceLabelAr}',
    'ساعات الهدوء: ${quietHours.labelAr}',
    'العاجل بيوصلك فورًا بره الخطة دي كلها',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'channelLabelAr': channelLabelAr,
    'applied': applied,
    'appliedAt': _appliedAt?.toIso8601String(),
    'isPrediction': isPrediction,
    'predictionLabelAr': predictionLabelAr,
    'quietHours': quietHours.toJson(),
    'voiceEnabled': voiceEnabled,
    'islandEnabled': islandEnabled,
    'startingCapMinutes': startingCapMinutes,
    'endingCapMinutes': endingCapMinutes,
    'voiceScheduledDays': voiceScheduledDays,
    'voiceDeferredDays': voiceDeferredDays,
    'voiceSkippedDays': voiceSkippedDays,
    'totalUrgentImmediate': totalUrgentImmediate,
    'urgentBypassesAll': urgentBypassesAll,
    'explanationAr': explanationAr,
    'days': days
        .map((SukoonMorningVoiceIslandDayPlanV35 d) => d.toJson())
        .toList(),
  };

  String exportJson() => jsonEncode(toJson());

  /// Sample plan through the real planner (labelled sample data
  /// in the demo): the v34 demo simulation, quiet until ٨:٣٠ so
  /// the deferral shows, sample voice texts supplied by the demo
  /// host. Unapplied, like every fresh plan.
  factory SukoonMorningVoiceIslandPlanV35.demo() =>
      const SukoonMorningVoiceIslandPlannerV35().planFromSimulation(
        simulation: SukoonMorningWeekSimulationV34.demo(),
        channelLabelAr: 'عروض المتجر',
        quietHours: const SukoonQuietHoursV35(
          startMinuteOfDay: 22 * 60,
          endMinuteOfDay: 8 * 60 + 30,
        ),
        voiceTextsAr: const <String?>[
          'ملخص صباح اليوم الأول — نص تجريبي للعرض',
          'ملخص صباح اليوم التاني — نص تجريبي للعرض',
          'ملخص صباح اليوم التالت — نص تجريبي للعرض',
          'ملخص صباح اليوم الرابع — نص تجريبي للعرض',
          'ملخص صباح اليوم الخامس — نص تجريبي للعرض',
          'ملخص صباح اليوم السادس — نص تجريبي للعرض',
          'ملخص صباح اليوم السابع — نص تجريبي للعرض',
        ],
      );
}

/// Builds the one week plan from a v34 simulation result.
///
/// Rule (stated, inspectable): each simulated morning's landing
/// minute is handed to v33's quiet-aware island/voice scheduler
/// unchanged — pill lead, voice delay, quiet deferral and the
/// ١١:٠٠ voice-skip are v33's stated rules, reused, not
/// reinvented. This planner wraps the seven results into one
/// plan object with a timeline of beats per morning, the voice
/// disposition declared per morning, and the simulation's
/// forecast label carried through. It mutates nothing in the
/// simulation and applies nothing.
class SukoonMorningVoiceIslandPlannerV35 {
  const SukoonMorningVoiceIslandPlannerV35({
    this.scheduler = const SukoonIslandVoiceSchedulerV33(),
  });

  final SukoonIslandVoiceSchedulerV33 scheduler;

  SukoonMorningVoiceIslandPlanV35 planFromSimulation({
    required SukoonMorningWeekSimulationV34 simulation,
    required String channelLabelAr,
    SukoonQuietHoursV35 quietHours = const SukoonQuietHoursV35(
      startMinuteOfDay: 22 * 60,
      endMinuteOfDay: 7 * 60,
    ),
    bool voiceEnabled = true,
    bool islandEnabled = true,
    List<String?>? voiceTextsAr,
  }) {
    if (simulation.days.isEmpty) {
      throw ArgumentError(
        'مفيش صباحات في المحاكاة أصلًا عشان نعمل منها خطة صوت '
        'وجزيرة — الخطة من غير أيام تبقى كلام فاضي.',
      );
    }
    if (voiceTextsAr != null && voiceTextsAr.length != simulation.days.length) {
      throw ArgumentError(
        'نصوص الصوت لازم تبقى نص لكل صباح في المحاكاة — وصلنا '
        '${_arabicDigits(voiceTextsAr.length)} نص لـ'
        '${_arabicDigits(simulation.days.length)} صباح.',
      );
    }
    final List<SukoonMorningVoiceIslandDayPlanV35> days =
        <SukoonMorningVoiceIslandDayPlanV35>[];
    for (int i = 0; i < simulation.days.length; i++) {
      final SukoonMorningWeekSimDayV34 sim = simulation.days[i];
      final SukoonIslandVoiceSchedulePlanV33 slot = scheduler.plan(
        channelLabelAr: channelLabelAr,
        summaryMinuteOfDay: sim.landingMinuteOfDay,
        quietStartMinuteOfDay: quietHours.startMinuteOfDay,
        quietEndMinuteOfDay: quietHours.endMinuteOfDay,
        islandEnabled: islandEnabled,
        voiceEnabled: voiceEnabled,
      );
      final SukoonVoiceDispositionV35 disposition = !voiceEnabled
          ? SukoonVoiceDispositionV35.disabled
          : slot.voiceSkippedByQuiet
          ? SukoonVoiceDispositionV35.skippedByQuiet
          : slot.voiceDeferredByQuiet
          ? SukoonVoiceDispositionV35.deferredByQuiet
          : SukoonVoiceDispositionV35.scheduled;
      final String? text = voiceTextsAr == null ? null : voiceTextsAr[i];
      final List<SukoonMorningTimelineEventV35> events =
          <SukoonMorningTimelineEventV35>[
            if (sim.urgentCount > 0)
              SukoonMorningTimelineEventV35(
                dayIndex: sim.dayIndex,
                date: sim.date,
                minuteOfDay: null,
                kind: SukoonMorningTimelineKindV35.urgentImmediate,
                explanationAr:
                    'فيه ${_arabicDigits(sim.urgentCount)} عاجل اليوم '
                    'ده — بيوصلوا فورًا، بره الجزيرة والصوت وساعات '
                    'الهدوء كلها.',
              ),
            if (slot.islandShowMinuteOfDay != null)
              SukoonMorningTimelineEventV35(
                dayIndex: sim.dayIndex,
                date: sim.date,
                minuteOfDay: slot.islandShowMinuteOfDay,
                kind: SukoonMorningTimelineKindV35.islandShow,
                explanationAr: slot.islandDelayedByQuiet
                    ? 'حبة الجزيرة تظهر ${_clockLabel(slot.islandShowMinuteOfDay!)} '
                          'مع الملخص نفسه، مش قبله، عشان ما تدخلش بدري '
                          'على ساعات الهدوء (${quietHours.labelAr}).'
                    : 'حبة الجزيرة تظهر ${_clockLabel(slot.islandShowMinuteOfDay!)}، '
                          'قبل الملخص، من غير صوت.',
              ),
            SukoonMorningTimelineEventV35(
              dayIndex: sim.dayIndex,
              date: sim.date,
              minuteOfDay: slot.summaryMinuteOfDay,
              kind: SukoonMorningTimelineKindV35.summaryLands,
              explanationAr:
                  'الملخص المكتوب يوصل ${slot.summaryLabelAr} '
                  '(توقع المحاكاة، حد التأخير '
                  '${_arabicDigits(sim.capBeforeMinutes)} دقيقة).',
            ),
            if (disposition == SukoonVoiceDispositionV35.deferredByQuiet)
              SukoonMorningTimelineEventV35(
                dayIndex: sim.dayIndex,
                date: sim.date,
                minuteOfDay: slot.summaryMinuteOfDay,
                kind: SukoonMorningTimelineKindV35.voiceDeferred,
                explanationAr:
                    'الصوت كان هيبقى في ساعات الهدوء '
                    '(${quietHours.labelAr}) فاستنى لنهايتها — الصوت '
                    'ما بيتكلمش في الهدوء.',
              ),
            if (slot.voiceMinuteOfDay != null)
              SukoonMorningTimelineEventV35(
                dayIndex: sim.dayIndex,
                date: sim.date,
                minuteOfDay: slot.voiceMinuteOfDay,
                kind: SukoonMorningTimelineKindV35.voiceDue,
                explanationAr:
                    disposition == SukoonVoiceDispositionV35.deferredByQuiet
                    ? 'الملخص بالصوت ${slot.voiceLabelAr}، بعد نهاية '
                          'ساعات الهدوء على طول.'
                    : 'الملخص بالصوت ${slot.voiceLabelAr}.',
              ),
            if (disposition == SukoonVoiceDispositionV35.skippedByQuiet)
              SukoonMorningTimelineEventV35(
                dayIndex: sim.dayIndex,
                date: sim.date,
                minuteOfDay: slot.summaryMinuteOfDay,
                kind: SukoonMorningTimelineKindV35.voiceSkipped,
                explanationAr:
                    'الصوت اتلغى النهاردة: ساعات الهدوء '
                    '(${quietHours.labelAr}) كانت هتأخره بره وقت '
                    'ملخص الصبح (${_clockLabel(scheduler.latestMinuteOfDay)})، '
                    'وملخص صوت يوصل الضهر مش ملخص صبح. الملخص '
                    'المكتوب واصل في وقته.',
              ),
            if (slot.islandHideMinuteOfDay != null)
              SukoonMorningTimelineEventV35(
                dayIndex: sim.dayIndex,
                date: sim.date,
                minuteOfDay: slot.islandHideMinuteOfDay,
                kind: SukoonMorningTimelineKindV35.islandHide,
                explanationAr:
                    'حبة الجزيرة تختفي '
                    '${_clockLabel(slot.islandHideMinuteOfDay!)}.',
              ),
          ]..sort((
            SukoonMorningTimelineEventV35 a,
            SukoonMorningTimelineEventV35 b,
          ) {
            final int am = a.minuteOfDay ?? -1;
            final int bm = b.minuteOfDay ?? -1;
            if (am != bm) return am.compareTo(bm);
            return a.kind.index.compareTo(b.kind.index);
          });
      days.add(
        SukoonMorningVoiceIslandDayPlanV35(
          dayIndex: sim.dayIndex,
          date: sim.date,
          summaryMinuteOfDay: slot.summaryMinuteOfDay,
          islandShowMinuteOfDay: slot.islandShowMinuteOfDay,
          islandHideMinuteOfDay: slot.islandHideMinuteOfDay,
          voiceMinuteOfDay: slot.voiceMinuteOfDay,
          voiceDisposition: disposition,
          islandDelayedByQuiet: slot.islandDelayedByQuiet,
          capBeforeMinutes: sim.capBeforeMinutes,
          capAfterMinutes: sim.capAfterMinutes,
          urgentCount: sim.urgentCount,
          voiceTextAr: (text == null || text.trim().isEmpty) ? null : text,
          events: List<SukoonMorningTimelineEventV35>.unmodifiable(events),
          explanationAr:
              'توقع لليوم ${_arabicDigits(sim.dayIndex)}: الملخص '
              '${slot.summaryLabelAr}، الجزيرة ${slot.islandLabelAr}، '
              'والصوت ${slot.voiceLabelAr} — ${disposition.labelAr}. '
              '${sim.urgentCount > 0 ? 'وفيه ${_arabicDigits(sim.urgentCount)} عاجل بيوصلوا فورًا بره الخطة. ' : ''}'
              'ده توقع من محاكاة، ما اتطبقش حاجة.',
        ),
      );
    }
    final int deferred = days
        .where(
          (SukoonMorningVoiceIslandDayPlanV35 d) =>
              d.voiceDisposition == SukoonVoiceDispositionV35.deferredByQuiet,
        )
        .length;
    final int skipped = days
        .where(
          (SukoonMorningVoiceIslandDayPlanV35 d) =>
              d.voiceDisposition == SukoonVoiceDispositionV35.skippedByQuiet,
        )
        .length;
    return SukoonMorningVoiceIslandPlanV35(
      channelLabelAr: channelLabelAr,
      days: List<SukoonMorningVoiceIslandDayPlanV35>.unmodifiable(days),
      quietHours: quietHours,
      voiceEnabled: voiceEnabled,
      islandEnabled: islandEnabled,
      startingCapMinutes: simulation.startingCapMinutes,
      endingCapMinutes: simulation.endingCapMinutes,
      explanationAr:
          'خطة واحدة لأسبوع «$channelLabelAr» من محاكاة حد التأخير: '
          '${_arabicDigits(days.length)} صباح، كل صباح بخط جزيرة '
          'ووقت صوت. ساعات الهدوء ${quietHours.labelAr}: الصوت '
          'اتأجل لنهايتها ${_arabicDigits(deferred)} يوم'
          '${skipped > 0 ? ' واتلغى ${_arabicDigits(skipped)} يوم عشان الهدوء كان هيعدّيه بره ١١:٠٠' : ''}. '
          'دي خطة متوقعة من ردود فعل مفترضة — ما اتطبقتش، وما '
          'اتجدوّلتش، وما اتنطقتش. طبّقها بنفسك لو عجبتك، '
          'والعاجل بيوصلك فورًا بره الخطة كلها مهما كانت الساعة.',
    );
  }
}

/// One request handed to the host's TTS: speak [textAr] at the
/// planned slot. This library writes the request; it speaks
/// nothing and owns no voice.
@immutable
class SukoonTtsRequestV35 {
  const SukoonTtsRequestV35({
    required this.requestId,
    required this.textAr,
    required this.dayIndex,
    required this.scheduledMinuteOfDay,
    required this.urgent,
    required this.isForecast,
    this.languageTag = 'ar-EG',
  });

  final String requestId;
  final String textAr;

  /// 1..7 for a planned morning; 0 for an urgent request, which
  /// belongs to no morning plan.
  final int dayIndex;

  /// Planned slot; null for urgent, which is immediate and waits
  /// for no slot, quiet hours included.
  final int? scheduledMinuteOfDay;
  final bool urgent;

  /// True when the slot came from the simulation-built plan.
  final bool isForecast;
  final String languageTag;

  String get slotLabelAr =>
      urgent ? 'فورًا — عاجل' : _clockLabel(scheduledMinuteOfDay ?? 0);

  Map<String, Object?> toJson() => <String, Object?>{
    'requestId': requestId,
    'textAr': textAr,
    'dayIndex': dayIndex,
    'scheduledMinuteOfDay': scheduledMinuteOfDay,
    'urgent': urgent,
    'isForecast': isForecast,
    'languageTag': languageTag,
  };
}

/// What a host TTS adapter reports back for one request.
@immutable
class SukoonTtsSpeakResultV35 {
  const SukoonTtsSpeakResultV35({
    required this.requestId,
    required this.spoken,
    required this.simulated,
    required this.adapterId,
    required this.explanationAr,
  });

  final String requestId;

  /// True only when a real host TTS accepted/spoke the request.
  /// The bundled mock never claims this.
  final bool spoken;

  /// True when nothing was spoken and this was a rehearsal.
  final bool simulated;
  final String adapterId;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'requestId': requestId,
    'spoken': spoken,
    'simulated': simulated,
    'adapterId': adapterId,
    'explanationAr': explanationAr,
  };
}

/// The seam between this library and the host's text-to-speech:
/// the host implements speaking (and cancelling) with its own
/// engine, voice and permissions. This library writes requests;
/// it synthesises no audio.
abstract interface class SukoonHostTtsAdapterV35 {
  Future<SukoonTtsSpeakResultV35> speak(SukoonTtsRequestV35 request);
  Future<SukoonTtsSpeakResultV35> cancel(String requestId);
}

/// Reference adapter for tests and demos: records every request
/// and declares, honestly, that it simulated and spoke nothing.
class SukoonMockTtsAdapterV35 implements SukoonHostTtsAdapterV35 {
  SukoonMockTtsAdapterV35();

  final List<SukoonTtsRequestV35> requests = <SukoonTtsRequestV35>[];
  final List<String> cancelledIds = <String>[];

  @override
  Future<SukoonTtsSpeakResultV35> speak(SukoonTtsRequestV35 request) async {
    requests.add(request);
    return SukoonTtsSpeakResultV35(
      requestId: request.requestId,
      spoken: false,
      simulated: true,
      adapterId: 'mock-tts',
      explanationAr:
          'ده محوّل صوت تجريبي — محاكاة بس: سجّل طلب نطق '
          '«${request.textAr}» (${request.slotLabelAr}) وما نطقش '
          'حاجة فعلًا. النطق الحقيقي على محرك الصوت بتاع التطبيق '
          'المضيف.',
    );
  }

  @override
  Future<SukoonTtsSpeakResultV35> cancel(String requestId) async {
    cancelledIds.add(requestId);
    return SukoonTtsSpeakResultV35(
      requestId: requestId,
      spoken: false,
      simulated: true,
      adapterId: 'mock-tts',
      explanationAr:
          'محاكاة إلغاء: سجّلنا إلغاء الطلب «$requestId» وما كانش '
          'فيه صوت شغال أصلًا عشان يقف.',
    );
  }
}

/// What dispatching a plan to a TTS adapter did, day by day —
/// including the days it honestly did not dispatch, and why.
@immutable
class SukoonMorningPlanDispatchResultV35 {
  const SukoonMorningPlanDispatchResultV35({
    required this.dispatched,
    required this.requests,
    required this.results,
    required this.skippedAr,
    required this.reasonAr,
  });

  /// False when the plan was unapplied and nothing was sent.
  final bool dispatched;
  final List<SukoonTtsRequestV35> requests;
  final List<SukoonTtsSpeakResultV35> results;

  /// Arabic reasons for mornings not dispatched (voice skipped
  /// by quiet, voice off, or no host text for that morning).
  final List<String> skippedAr;
  final String reasonAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'dispatched': dispatched,
    'requests': requests.map((SukoonTtsRequestV35 r) => r.toJson()).toList(),
    'results': results.map((SukoonTtsSpeakResultV35 r) => r.toJson()).toList(),
    'skippedAr': skippedAr,
    'reasonAr': reasonAr,
  };
}

/// Hands an applied plan's voice slots to a host TTS adapter.
///
/// The gate is the point: an unapplied plan — a prediction the
/// user never accepted — is refused whole, and the adapter hears
/// nothing. Applied, each morning whose voice will speak and
/// whose host text exists becomes one request at its slot;
/// skipped/disabled/textless mornings are reported in Arabic,
/// never silently dropped and never given invented words.
/// Urgent speech goes through [dispatchUrgent], which consults
/// no plan and no quiet hours: urgent always delivers.
class SukoonMorningPlanDispatcherV35 {
  const SukoonMorningPlanDispatcherV35();

  Future<SukoonMorningPlanDispatchResultV35> dispatchVoice(
    SukoonMorningVoiceIslandPlanV35 plan,
    SukoonHostTtsAdapterV35 adapter,
  ) async {
    if (!plan.applied) {
      return const SukoonMorningPlanDispatchResultV35(
        dispatched: false,
        requests: <SukoonTtsRequestV35>[],
        results: <SukoonTtsSpeakResultV35>[],
        skippedAr: <String>[],
        reasonAr:
            'الخطة دي لسه متوقعة وما اتطبقتش، فما بعتنا أي طلب '
            'نطق — محاكاة ما بتتكلمش باسمك. طبّق الخطة بنفسك '
            'الأول لو عايز الصوت يشتغل عليها.',
      );
    }
    final List<SukoonTtsRequestV35> requests = <SukoonTtsRequestV35>[];
    final List<SukoonTtsSpeakResultV35> results = <SukoonTtsSpeakResultV35>[];
    final List<String> skipped = <String>[];
    for (final SukoonMorningVoiceIslandDayPlanV35 day in plan.days) {
      if (!day.voiceDisposition.willSpeak || day.voiceMinuteOfDay == null) {
        skipped.add(
          'اليوم ${_arabicDigits(day.dayIndex)}: ما اتبعتش طلب '
          'نطق — ${day.voiceDisposition.labelAr}.',
        );
        continue;
      }
      final String? text = day.voiceTextAr;
      if (text == null) {
        skipped.add(
          'اليوم ${_arabicDigits(day.dayIndex)}: وقت الصوت '
          '${day.voiceLabelAr} محجوز بس المضيف ما ادّاش نص '
          'للملخص، فما اخترعناش كلمات وما بعتنا حاجة.',
        );
        continue;
      }
      final SukoonTtsRequestV35 request = SukoonTtsRequestV35(
        requestId: 'morning-voice-day-${day.dayIndex}',
        textAr: text,
        dayIndex: day.dayIndex,
        scheduledMinuteOfDay: day.voiceMinuteOfDay,
        urgent: false,
        isForecast: true,
      );
      requests.add(request);
      results.add(await adapter.speak(request));
    }
    return SukoonMorningPlanDispatchResultV35(
      dispatched: true,
      requests: List<SukoonTtsRequestV35>.unmodifiable(requests),
      results: List<SukoonTtsSpeakResultV35>.unmodifiable(results),
      skippedAr: List<String>.unmodifiable(skipped),
      reasonAr:
          'بعتنا ${_arabicDigits(requests.length)} طلب نطق من '
          '${_arabicDigits(plan.days.length)} صباح للمحوّل، '
          'وسيبنا ${_arabicDigits(skipped.length)} صباح بأسباب '
          'مكتوبة. اللي نطق فعلًا أو لأ ده كلام المحوّل نفسه في '
          'نتايجه — احنا ما بننطقش.',
    );
  }

  /// Urgent speech: immediate, no plan, no quiet hours, no slot.
  /// This path exists so "urgent always delivers" is code, not a
  /// promise in a comment.
  Future<SukoonTtsSpeakResultV35> dispatchUrgent({
    required String textAr,
    required SukoonHostTtsAdapterV35 adapter,
    String requestId = 'urgent-voice',
  }) {
    return adapter.speak(
      SukoonTtsRequestV35(
        requestId: requestId,
        textAr: textAr,
        dayIndex: 0,
        scheduledMinuteOfDay: null,
        urgent: true,
        isForecast: false,
      ),
    );
  }
}

// ===========================================================================
// 2. Karaoke auto-alignment from host onset timestamps + DAW word markers
// ===========================================================================

/// One lyrics line as the host states it: text plus its span on
/// the recording's timeline, integer milliseconds. Words are the
/// whitespace-separated tokens of [text], in order.
@immutable
class SukoonLyricsLineInputV35 {
  const SukoonLyricsLineInputV35({
    required this.text,
    required this.startMs,
    required this.endMs,
    this.sectionId = 'main',
    this.sectionLabelAr = 'الجزء الرئيسي',
  });

  final String text;
  final int startMs;
  final int endMs;
  final String sectionId;
  final String sectionLabelAr;

  List<String> get words => text
      .trim()
      .split(RegExp(r'\s+'))
      .where((String w) => w.isNotEmpty)
      .toList();

  bool get isWellFormed => words.isNotEmpty && startMs >= 0 && endMs > startMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'text': text,
    'startMs': startMs,
    'endMs': endMs,
    'sectionId': sectionId,
    'sectionLabelAr': sectionLabelAr,
  };
}

/// One onset timestamp from the host's own recording analysis:
/// "something started here", integer milliseconds, optionally
/// with the host's strength for it in per-mille. This library
/// records nothing and analyses no audio — onsets arrive as
/// numbers the host measured, and are labelled that way.
@immutable
class SukoonHostOnsetV35 {
  const SukoonHostOnsetV35({
    required this.atMs,
    this.strengthPermille,
    this.sourceLabelAr,
  });

  final int atMs;

  /// Host-stated onset strength 0..1000, when it has one. Used
  /// only to temper confidence; never invented when absent.
  final int? strengthPermille;

  /// How the host found it (energy, spectral flux, manual…),
  /// display only.
  final String? sourceLabelAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'atMs': atMs,
    'strengthPermille': strengthPermille,
    'sourceLabelAr': sourceLabelAr,
  };
}

/// Where one aligned word's start came from, honestly labelled.
enum SukoonAlignedWordSourceV35 {
  /// Matched to a host onset by the alignment: measured, as far
  /// as the host's onset measurement is honest.
  measuredOnset,

  /// No onset matched; start interpolated/shifted from measured
  /// anchor words in the same line. An estimate.
  estimatedInterpolated,

  /// No anchor in the line at all; start distributed by word
  /// length inside the line span. An estimate.
  estimatedProportional,
}

extension SukoonAlignedWordSourceV35X on SukoonAlignedWordSourceV35 {
  String get labelAr => switch (this) {
    SukoonAlignedWordSourceV35.measuredOnset => 'مقاس من بداية صوت',
    SukoonAlignedWordSourceV35.estimatedInterpolated => 'تقدير بين كلمات مقاسة',
    SukoonAlignedWordSourceV35.estimatedProportional => 'تقدير بتوزيع السطر',
  };

  bool get isMeasured => this == SukoonAlignedWordSourceV35.measuredOnset;
}

/// One aligned word: integer-millisecond span, its declared
/// source, and a per-mille confidence. Confidence is a stated
/// distance/anchor heuristic (see the aligner), not a measured
/// probability that the word really starts here.
@immutable
class SukoonAlignedWordV35 {
  const SukoonAlignedWordV35({
    required this.text,
    required this.lineIndex,
    required this.wordIndex,
    required this.startMs,
    required this.endMs,
    required this.expectedStartMs,
    required this.source,
    required this.confidencePermille,
    required this.matchedOnsetMs,
    required this.explanationAr,
  });

  final String text;
  final int lineIndex;
  final int wordIndex;
  final int startMs;
  final int endMs;

  /// Where length-proportional distribution expected this word;
  /// the yardstick match distance was measured against.
  final int expectedStartMs;
  final SukoonAlignedWordSourceV35 source;

  /// 0..1000, heuristic — see [SukoonKaraokeAutoAlignerV35].
  final int confidencePermille;

  /// The host onset this word matched; null when estimated.
  final int? matchedOnsetMs;
  final String explanationAr;

  int get durationMs => math.max(0, endMs - startMs);
  bool get isMeasured => source.isMeasured;

  /// |matched onset − expected start|; null when estimated.
  int? get matchDistanceMs =>
      matchedOnsetMs == null ? null : (matchedOnsetMs! - expectedStartMs).abs();

  Map<String, Object?> toJson() => <String, Object?>{
    'text': text,
    'lineIndex': lineIndex,
    'wordIndex': wordIndex,
    'startMs': startMs,
    'endMs': endMs,
    'expectedStartMs': expectedStartMs,
    'source': source.name,
    'confidencePermille': confidencePermille,
    'matchedOnsetMs': matchedOnsetMs,
    'matchDistanceMs': matchDistanceMs,
    'explanationAr': explanationAr,
  };
}

/// Why an onset did not become a word start.
enum SukoonRejectedOnsetReasonV35 {
  /// Farther than the match cap from every expected word start:
  /// an outlier (a drum hit, a breath, another voice…).
  outlierFarFromWords,

  /// Near some word, but the optimal matching gave that word a
  /// better onset (or none): a spare onset, reported, not used.
  unusedSpare,

  /// Same millisecond as an onset already kept.
  duplicate,

  /// Negative, or past the host-stated recording duration.
  outsideRecording,

  /// Host strength below the aligner's stated floor.
  tooWeak,
}

extension SukoonRejectedOnsetReasonV35X on SukoonRejectedOnsetReasonV35 {
  String get labelAr => switch (this) {
    SukoonRejectedOnsetReasonV35.outlierFarFromWords => 'بعيدة عن كل الكلمات',
    SukoonRejectedOnsetReasonV35.unusedSpare => 'زيادة عن الحاجة',
    SukoonRejectedOnsetReasonV35.duplicate => 'مكررة',
    SukoonRejectedOnsetReasonV35.outsideRecording => 'بره التسجيل',
    SukoonRejectedOnsetReasonV35.tooWeak => 'أضعف من الحد المعلن',
  };
}

/// An onset the alignment refused or did not use, with the
/// Arabic reason and the numbers behind it.
@immutable
class SukoonRejectedOnsetV35 {
  const SukoonRejectedOnsetV35({
    required this.atMs,
    required this.reason,
    required this.nearestExpectedDistanceMs,
    required this.explanationAr,
  });

  final int atMs;
  final SukoonRejectedOnsetReasonV35 reason;

  /// Distance to the nearest expected word start, when computed.
  final int? nearestExpectedDistanceMs;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'atMs': atMs,
    'reason': reason.name,
    'nearestExpectedDistanceMs': nearestExpectedDistanceMs,
    'explanationAr': explanationAr,
  };
}

/// Per-line alignment counts, so a half-measured song reads as
/// half-measured line by line, not as a single blended claim.
@immutable
class SukoonAlignedLineReportV35 {
  const SukoonAlignedLineReportV35({
    required this.lineIndex,
    required this.text,
    required this.wordCount,
    required this.measuredCount,
    required this.estimatedCount,
    required this.meanConfidencePermille,
  });

  final int lineIndex;
  final String text;
  final int wordCount;
  final int measuredCount;
  final int estimatedCount;

  /// Integer mean of the line's word confidences (heuristic).
  final int meanConfidencePermille;

  bool get allMeasured => wordCount > 0 && estimatedCount == 0;

  String get labelAr =>
      'سطر ${_arabicDigits(lineIndex + 1)}: '
      '${_arabicDigits(measuredCount)} كلمة مقاسة و'
      '${_arabicDigits(estimatedCount)} تقدير من '
      '${_arabicDigits(wordCount)}، ثقة متوسطة '
      '${_percentLabel(meanConfidencePermille)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'lineIndex': lineIndex,
    'text': text,
    'wordCount': wordCount,
    'measuredCount': measuredCount,
    'estimatedCount': estimatedCount,
    'meanConfidencePermille': meanConfidencePermille,
  };
}

/// A karaoke alignment built from host onsets: every word
/// declared measured or estimated, every refused onset reported,
/// and DAW exports carrying a marker per word.
///
/// The exports contain markers and facts only — no audio item,
/// no file reference, nothing recorded or invented here. Same
/// inputs, byte-identical outputs: ordering is fixed (time, then
/// line, then word) and numbers are formatted at fixed precision
/// from integer milliseconds.
@immutable
class SukoonAutoAlignedKaraokeV35 {
  const SukoonAutoAlignedKaraokeV35({
    required this.titleAr,
    required this.lines,
    required this.words,
    required this.lineReports,
    required this.rejectedOnsets,
    required this.hostOnsetCount,
    required this.recordingLabelAr,
    required this.issuesAr,
    required this.explanationAr,
  });

  final String titleAr;
  final List<SukoonLyricsLineInputV35> lines;
  final List<SukoonAlignedWordV35> words;
  final List<SukoonAlignedLineReportV35> lineReports;
  final List<SukoonRejectedOnsetV35> rejectedOnsets;

  /// Onsets the host actually supplied (before any rejection).
  final int hostOnsetCount;

  /// The host's label for its recording, when it gave one. A
  /// label is a claim by the host; no file is read or verified.
  final String? recordingLabelAr;
  final List<String> issuesAr;
  final String explanationAr;

  int get measuredWordCount =>
      words.where((SukoonAlignedWordV35 w) => w.isMeasured).length;
  int get estimatedWordCount => words.length - measuredWordCount;
  bool get allMeasured => words.isNotEmpty && estimatedWordCount == 0;

  /// Integer mean word confidence (heuristic), 0 when no words.
  int get meanConfidencePermille => words.isEmpty
      ? 0
      : words.fold(
              0,
              (int s, SukoonAlignedWordV35 w) => s + w.confidencePermille,
            ) ~/
            words.length;

  List<SukoonAlignedWordV35> wordsOfLine(int lineIndex) => words
      .where((SukoonAlignedWordV35 w) => w.lineIndex == lineIndex)
      .toList();

  /// The same alignment as a v33 karaoke track, for hosts already
  /// playing v33 tracks. A line's `wordTimingEstimated` is false
  /// only when every word in it measured; one estimated word
  /// keeps the whole line declared estimated there, while this
  /// result keeps the per-word truth.
  SukoonKaraokeTrackV33 toKaraokeTrackV33() {
    final List<SukoonKaraokeLineV33> outLines = <SukoonKaraokeLineV33>[];
    for (int i = 0; i < lines.length; i++) {
      final SukoonLyricsLineInputV35 line = lines[i];
      final List<SukoonAlignedWordV35> lineWords = wordsOfLine(i);
      outLines.add(
        SukoonKaraokeLineV33(
          index: i,
          sectionId: line.sectionId,
          sectionLabelAr: line.sectionLabelAr,
          text: line.text,
          startMs: line.startMs.toDouble(),
          endMs: line.endMs.toDouble(),
          words: List<SukoonKaraokeWordV33>.unmodifiable(<SukoonKaraokeWordV33>[
            for (final SukoonAlignedWordV35 w in lineWords)
              SukoonKaraokeWordV33(
                text: w.text,
                startMs: w.startMs.toDouble(),
                endMs: w.endMs.toDouble(),
                lineIndex: i,
                wordIndex: w.wordIndex,
                sectionId: line.sectionId,
              ),
          ]),
          sectionOffsetMs: 0,
          wordTimingEstimated: lineWords.any(
            (SukoonAlignedWordV35 w) => !w.isMeasured,
          ),
        ),
      );
    }
    return SukoonKaraokeTrackV33(
      titleAr: titleAr,
      lines: List<SukoonKaraokeLineV33>.unmodifiable(outLines),
      durationMs: lines.isEmpty ? 0 : lines.last.endMs.toDouble(),
      explanationAr: explanationAr,
      warningsAr: List<String>.unmodifiable(issuesAr),
    );
  }

  List<String> get copyLines => <String>[
    'كاراوكي بمحاذاة تلقائية — $titleAr',
    explanationAr,
    for (final SukoonAlignedLineReportV35 r in lineReports) r.labelAr,
    for (final SukoonRejectedOnsetV35 r in rejectedOnsets) r.explanationAr,
    ...issuesAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'format': 'sukoon-auto-aligned-karaoke',
    'titleAr': titleAr,
    'recordingLabelAr': recordingLabelAr,
    'hostOnsetCount': hostOnsetCount,
    'measuredWordCount': measuredWordCount,
    'estimatedWordCount': estimatedWordCount,
    'meanConfidencePermille': meanConfidencePermille,
    'explanationAr': explanationAr,
    'issuesAr': issuesAr,
    'lines': lines.map((SukoonLyricsLineInputV35 l) => l.toJson()).toList(),
    'lineReports': lineReports
        .map((SukoonAlignedLineReportV35 r) => r.toJson())
        .toList(),
    'words': words.map((SukoonAlignedWordV35 w) => w.toJson()).toList(),
    'rejectedOnsets': rejectedOnsets
        .map((SukoonRejectedOnsetV35 r) => r.toJson())
        .toList(),
  };

  /// JSON manifest with word markers, deterministic key order.
  String exportJson() => jsonEncode(toJson());

  static String _sec(int ms) => (ms / 1000).toStringAsFixed(3);
  static String _quote(String s) =>
      '"${s.replaceAll('"', "'").replaceAll('\n', ' ')}"';

  /// Words in marker order: time, then line, then word.
  List<SukoonAlignedWordV35> get _markerWords {
    final List<SukoonAlignedWordV35> out = List<SukoonAlignedWordV35>.of(words)
      ..sort((SukoonAlignedWordV35 a, SukoonAlignedWordV35 b) {
        if (a.startMs != b.startMs) return a.startMs.compareTo(b.startMs);
        if (a.lineIndex != b.lineIndex) {
          return a.lineIndex.compareTo(b.lineIndex);
        }
        return a.wordIndex.compareTo(b.wordIndex);
      });
    return out;
  }

  /// Reaper-style `.rpp` text: one MARKER per line start and per
  /// word start (label carries the word, its declared source and
  /// its confidence per-mille), then a comment stating there is
  /// no audio item — the host's recording stays the host's.
  String exportRpp() {
    final StringBuffer b = StringBuffer()
      ..writeln('<REAPER_PROJECT 0.1 "Sukoon UI v35" 0')
      ..writeln('  RIPPLE 0')
      ..writeln('  GROUPOVERRIDE 0 0 0')
      ..writeln('  AUTOXFADE 1');
    int marker = 0;
    for (int i = 0; i < lines.length; i++) {
      marker++;
      b.writeln(
        '  MARKER $marker ${_sec(lines[i].startMs)} '
        '${_quote('سطر ${i + 1}: ${lines[i].text}')} 0',
      );
    }
    for (final SukoonAlignedWordV35 w in _markerWords) {
      marker++;
      b.writeln(
        '  MARKER $marker ${_sec(w.startMs)} '
        '${_quote('${w.text} [${w.source.name} ${w.confidencePermille}/1000]')} 0',
      );
    }
    b
      ..writeln(
        '  ; word markers only — no audio item: the recording is '
        'the host\'s, nothing was recorded or invented here',
      )
      ..writeln('>');
    return b.toString();
  }

  /// Generic plain-text form: one `key=value` fact per line,
  /// words and rejected onsets in fixed order.
  String exportText() {
    final StringBuffer b = StringBuffer()
      ..writeln('sukoon-auto-aligned-karaoke version=$sukoonSmartV35Version')
      ..writeln('title=$titleAr')
      ..writeln('recordingLabel=${recordingLabelAr ?? ''}')
      ..writeln('hostOnsetCount=$hostOnsetCount')
      ..writeln('measuredWordCount=$measuredWordCount')
      ..writeln('estimatedWordCount=$estimatedWordCount');
    for (int i = 0; i < lines.length; i++) {
      b.writeln(
        'line index=$i startMs=${lines[i].startMs} '
        'endMs=${lines[i].endMs} text=${lines[i].text}',
      );
    }
    for (final SukoonAlignedWordV35 w in _markerWords) {
      b.writeln(
        'word line=${w.lineIndex} index=${w.wordIndex} '
        'startMs=${w.startMs} endMs=${w.endMs} '
        'source=${w.source.name} '
        'confidencePermille=${w.confidencePermille} '
        'matchedOnsetMs=${w.matchedOnsetMs ?? ''} text=${w.text}',
      );
    }
    for (final SukoonRejectedOnsetV35 r in rejectedOnsets) {
      b.writeln(
        'rejectedOnset atMs=${r.atMs} reason=${r.reason.name} '
        'nearestExpectedDistanceMs=${r.nearestExpectedDistanceMs ?? ''}',
      );
    }
    for (final String issue in issuesAr) {
      b.writeln('warning=$issue');
    }
    return b.toString();
  }

  /// Sample alignment through the real aligner (labelled sample
  /// data in the demo): two lines, onsets near most words, one
  /// word with no onset (estimated), one far outlier (rejected).
  factory SukoonAutoAlignedKaraokeV35.demo() =>
      const SukoonKaraokeAutoAlignerV35().align(
        titleAr: 'أغنية تجريبية للعرض',
        recordingLabelAr: 'تسجيل تجريبي للعرض — بيانات عينة',
        recordingDurationMs: 12000,
        lines: const <SukoonLyricsLineInputV35>[
          SukoonLyricsLineInputV35(
            text: 'يا سكون الليل هادي',
            startMs: 1000,
            endMs: 5000,
          ),
          SukoonLyricsLineInputV35(
            text: 'والقمر فوقنا بيغني',
            startMs: 6000,
            endMs: 10000,
          ),
        ],
        onsets: const <SukoonHostOnsetV35>[
          SukoonHostOnsetV35(atMs: 1010, strengthPermille: 900),
          SukoonHostOnsetV35(atMs: 1620, strengthPermille: 850),
          SukoonHostOnsetV35(atMs: 2680, strengthPermille: 880),
          SukoonHostOnsetV35(atMs: 3850, strengthPermille: 820),
          // No onset for the second line's middle word on purpose:
          // it stays estimated, declared.
          SukoonHostOnsetV35(atMs: 6020, strengthPermille: 910),
          SukoonHostOnsetV35(atMs: 8720, strengthPermille: 860),
          // A far outlier (a clap between lines): rejected.
          SukoonHostOnsetV35(atMs: 5450, strengthPermille: 700),
        ],
      );
}

/// Auto-aligns lyrics words to host onset timestamps.
///
/// Method (stated, inspectable, integer milliseconds throughout):
/// each word's expected start is its length-proportional place
/// inside its line span. Host onsets are cleaned first —
/// outside the recording, below the stated strength floor,
/// exact duplicates, and outliers farther than
/// [maxMatchDistanceMs] from every expected word start (or
/// outside every line span) are rejected and reported, never
/// silently dropped. The surviving onsets are matched to words
/// by dynamic programming: monotonic (words and onsets both keep
/// their order), at most one onset per word and one word per
/// onset, a match allowed only inside the word's line and within
/// [maxMatchDistanceMs] of its expected start, cost = match
/// distance, skipping a word costs [maxMatchDistanceMs], skipping
/// an onset costs half that. Ties break toward matching, then
/// toward skipping the onset — deterministic.
///
/// A matched word starts at its onset: measured, as far as the
/// host's onset is honest. An unmatched word is estimated —
/// interpolated between measured anchors in its line, shifted by
/// the nearest anchor at the line's edges, or purely
/// proportional when the line has no anchor — and declared so.
/// Confidence per-mille is a heuristic, stated here so nobody
/// mistakes it for a probability: a matched word scores
/// ١٠٠٠ − (distance × ٧٠٠ ÷ cap), tempered by host strength when
/// given (× (٦٠٠ + strength × ٤٠٠ ÷ ١٠٠٠) ÷ ١٠٠٠); an estimated
/// word scores ٤٥٠ between two anchors, ٣٥٠ beside one anchor,
/// ٢٥٠ with none. This library hears nothing: if the host's
/// onset was a drum, the alignment cannot know, and the outlier
/// report is where such onsets are meant to land.
class SukoonKaraokeAutoAlignerV35 {
  const SukoonKaraokeAutoAlignerV35({
    this.maxMatchDistanceMs = 600,
    this.minStrengthPermille = 0,
  });

  /// Farthest an onset may sit from a word's expected start and
  /// still match it; farther is an outlier.
  final int maxMatchDistanceMs;

  /// Host onsets stated weaker than this are rejected as too
  /// weak. 0 (default) rejects none on strength.
  final int minStrengthPermille;

  SukoonAutoAlignedKaraokeV35 align({
    required String titleAr,
    required List<SukoonLyricsLineInputV35> lines,
    required List<SukoonHostOnsetV35> onsets,
    String? recordingLabelAr,
    int? recordingDurationMs,
  }) {
    if (maxMatchDistanceMs <= 0) {
      throw ArgumentError(
        'حد مسافة المطابقة لازم يبقى أكبر من صفر مللي ثانية — '
        'وصلنا ${_arabicDigits(maxMatchDistanceMs)}.',
      );
    }
    if (lines.isEmpty) {
      throw ArgumentError(
        'المحاذاة محتاجة سطر كلمات واحد على الأقل بحدود وقت — '
        'من غير كلمات مفيش حاجة تتحاذى.',
      );
    }
    for (int i = 0; i < lines.length; i++) {
      final SukoonLyricsLineInputV35 line = lines[i];
      if (!line.isWellFormed) {
        throw ArgumentError(
          'سطر ${_arabicDigits(i + 1)} مش سليم: «${line.text}» من '
          '${_arabicDigits(line.startMs)} لـ'
          '${_arabicDigits(line.endMs)} مللي ثانية — محتاج كلمات '
          'ونهاية بعد البداية.',
        );
      }
      if (i > 0 && line.startMs < lines[i - 1].endMs) {
        throw ArgumentError(
          'سطر ${_arabicDigits(i + 1)} بيبدأ قبل ما السطر اللي '
          'قبله يخلص — السطور لازم تمشي لقدام من غير تداخل عشان '
          'الكلمات ما تتزاحمش.',
        );
      }
    }

    // Expected word starts: length-proportional inside the line,
    // strictly increasing by construction.
    final List<({String text, int lineIndex, int wordIndex, int expectedMs})>
    flat = <({String text, int lineIndex, int wordIndex, int expectedMs})>[];
    final List<String> issues = <String>[];
    for (int li = 0; li < lines.length; li++) {
      final SukoonLyricsLineInputV35 line = lines[li];
      final List<String> words = line.words;
      final int span = line.endMs - line.startMs;
      if (span < words.length * 40) {
        issues.add(
          'سطر ${_arabicDigits(li + 1)} ضيق: '
          '${_arabicDigits(span)} مللي ثانية لـ'
          '${_arabicDigits(words.length)} كلمة — التوقعات '
          'متزاحمة، راجع حدود السطر.',
        );
      }
      final List<int> weights = <int>[
        for (final String w in words) w.runes.length + 1,
      ];
      final int totalWeight = weights.fold(0, (int s, int w) => s + w);
      int cumulative = 0;
      int previous = line.startMs - 1;
      for (int wi = 0; wi < words.length; wi++) {
        int expected = line.startMs + span * cumulative ~/ totalWeight;
        if (expected <= previous) expected = previous + 1;
        if (expected >= line.endMs) expected = line.endMs - 1;
        previous = expected;
        cumulative += weights[wi];
        flat.add((
          text: words[wi],
          lineIndex: li,
          wordIndex: wi,
          expectedMs: expected,
        ));
      }
    }

    // Clean host onsets; every refusal is reported with numbers.
    final List<SukoonRejectedOnsetV35> rejected = <SukoonRejectedOnsetV35>[];
    final List<SukoonHostOnsetV35> usable = <SukoonHostOnsetV35>[];
    for (final SukoonHostOnsetV35 onset in onsets) {
      if (onset.atMs < 0 ||
          (recordingDurationMs != null && onset.atMs > recordingDurationMs)) {
        rejected.add(
          SukoonRejectedOnsetV35(
            atMs: onset.atMs,
            reason: SukoonRejectedOnsetReasonV35.outsideRecording,
            nearestExpectedDistanceMs: null,
            explanationAr:
                'بداية صوت عند ${_arabicDigits(onset.atMs)} مللي '
                'ثانية بره التسجيل'
                '${recordingDurationMs == null ? '' : ' اللي طوله ${_arabicDigits(recordingDurationMs)} مللي ثانية'}'
                ' — اترفضت.',
          ),
        );
        continue;
      }
      if (onset.strengthPermille != null &&
          onset.strengthPermille! < minStrengthPermille) {
        rejected.add(
          SukoonRejectedOnsetV35(
            atMs: onset.atMs,
            reason: SukoonRejectedOnsetReasonV35.tooWeak,
            nearestExpectedDistanceMs: null,
            explanationAr:
                'بداية صوت عند ${_secondsLabel(onset.atMs)} ثانية '
                'قوتها ${_percentLabel(onset.strengthPermille!)}، '
                'أضعف من الحد المعلن '
                '${_percentLabel(minStrengthPermille)} — اترفضت.',
          ),
        );
        continue;
      }
      usable.add(onset);
    }
    // Exact duplicates: keep the strongest statement of that
    // millisecond, report the rest.
    final Map<int, SukoonHostOnsetV35> byMs = <int, SukoonHostOnsetV35>{};
    for (final SukoonHostOnsetV35 onset in usable) {
      final SukoonHostOnsetV35? kept = byMs[onset.atMs];
      if (kept == null) {
        byMs[onset.atMs] = onset;
        continue;
      }
      final int keptStrength = kept.strengthPermille ?? -1;
      final int newStrength = onset.strengthPermille ?? -1;
      if (newStrength > keptStrength) byMs[onset.atMs] = onset;
      rejected.add(
        SukoonRejectedOnsetV35(
          atMs: onset.atMs,
          reason: SukoonRejectedOnsetReasonV35.duplicate,
          nearestExpectedDistanceMs: null,
          explanationAr:
              'بداية صوت مكررة عند ${_secondsLabel(onset.atMs)} '
              'ثانية — خدنا واحدة بس، الكلمة الواحدة ليها بداية '
              'واحدة.',
        ),
      );
    }
    // Outliers: outside every line, or farther than the cap from
    // every expected word start.
    final List<SukoonHostOnsetV35> candidates = <SukoonHostOnsetV35>[];
    final List<SukoonHostOnsetV35> deduped = byMs.values.toList()
      ..sort(
        (SukoonHostOnsetV35 a, SukoonHostOnsetV35 b) =>
            a.atMs.compareTo(b.atMs),
      );
    for (final SukoonHostOnsetV35 onset in deduped) {
      int nearest = 1 << 62;
      for (final word in flat) {
        final int d = (onset.atMs - word.expectedMs).abs();
        if (d < nearest) nearest = d;
      }
      final bool insideLine = lines.any(
        (SukoonLyricsLineInputV35 l) =>
            onset.atMs >= l.startMs && onset.atMs < l.endMs,
      );
      if (!insideLine || nearest > maxMatchDistanceMs) {
        rejected.add(
          SukoonRejectedOnsetV35(
            atMs: onset.atMs,
            reason: SukoonRejectedOnsetReasonV35.outlierFarFromWords,
            nearestExpectedDistanceMs: nearest,
            explanationAr:
                'بداية صوت عند ${_secondsLabel(onset.atMs)} ثانية '
                '${insideLine ? 'أقرب كلمة متوقعة على بعد ${_arabicDigits(nearest)} مللي ثانية، بره حد المطابقة ${_arabicDigits(maxMatchDistanceMs)}' : 'بره حدود كل السطور'}'
                ' — دي غالبًا مش بداية كلمة (طبلة، نَفَس، صوت '
                'تاني) فاترفضت ومش هتتحسب قياس.',
          ),
        );
        continue;
      }
      candidates.add(onset);
    }

    // Dynamic-programming matching: words × candidate onsets.
    final int wCount = flat.length;
    final int oCount = candidates.length;
    if (wCount * oCount > 9000000) {
      throw ArgumentError(
        'المحاذاة دي كبيرة على مرة واحدة: '
        '${_arabicDigits(wCount)} كلمة × '
        '${_arabicDigits(oCount)} بداية صوت — قسّمها على أجزاء '
        'الأغنية وحاذي كل جزء لوحده.',
      );
    }
    final int skipWordCost = maxMatchDistanceMs;
    final int skipOnsetCost = maxMatchDistanceMs ~/ 2;
    bool matchable(int wi, int oi) {
      final word = flat[wi];
      final SukoonHostOnsetV35 onset = candidates[oi];
      final SukoonLyricsLineInputV35 line = lines[word.lineIndex];
      return onset.atMs >= line.startMs &&
          onset.atMs < line.endMs &&
          (onset.atMs - word.expectedMs).abs() <= maxMatchDistanceMs;
    }

    // dp[wi][oi] = cheapest cost matching first wi words against
    // first oi onsets. choice: 0 match, 1 skip onset, 2 skip word.
    final List<List<int>> dp = List<List<int>>.generate(
      wCount + 1,
      (_) => List<int>.filled(oCount + 1, 0),
    );
    final List<List<int>> choice = List<List<int>>.generate(
      wCount + 1,
      (_) => List<int>.filled(oCount + 1, 0),
    );
    for (int wi = 1; wi <= wCount; wi++) {
      dp[wi][0] = wi * skipWordCost;
      choice[wi][0] = 2;
    }
    for (int oi = 1; oi <= oCount; oi++) {
      dp[0][oi] = oi * skipOnsetCost;
      choice[0][oi] = 1;
    }
    for (int wi = 1; wi <= wCount; wi++) {
      for (int oi = 1; oi <= oCount; oi++) {
        int best = dp[wi][oi - 1] + skipOnsetCost;
        int bestChoice = 1;
        final int skipWord = dp[wi - 1][oi] + skipWordCost;
        if (skipWord < best) {
          best = skipWord;
          bestChoice = 2;
        }
        if (matchable(wi - 1, oi - 1)) {
          final int distance =
              (candidates[oi - 1].atMs - flat[wi - 1].expectedMs).abs();
          final int match = dp[wi - 1][oi - 1] + distance;
          // Ties break toward matching: a real onset at equal
          // cost is evidence, skipping it is not.
          if (match <= best) {
            best = match;
            bestChoice = 0;
          }
        }
        dp[wi][oi] = best;
        choice[wi][oi] = bestChoice;
      }
    }
    final Map<int, SukoonHostOnsetV35> matchedByWord =
        <int, SukoonHostOnsetV35>{};
    final Set<int> usedOnsets = <int>{};
    int wi = wCount;
    int oi = oCount;
    while (wi > 0 || oi > 0) {
      if (wi > 0 && oi > 0 && choice[wi][oi] == 0) {
        matchedByWord[wi - 1] = candidates[oi - 1];
        usedOnsets.add(oi - 1);
        wi--;
        oi--;
      } else if (oi > 0 && (wi == 0 || choice[wi][oi] == 1)) {
        oi--;
      } else {
        wi--;
      }
    }
    for (int i = 0; i < oCount; i++) {
      if (usedOnsets.contains(i)) continue;
      final SukoonHostOnsetV35 onset = candidates[i];
      int nearest = 1 << 62;
      for (final word in flat) {
        final int d = (onset.atMs - word.expectedMs).abs();
        if (d < nearest) nearest = d;
      }
      rejected.add(
        SukoonRejectedOnsetV35(
          atMs: onset.atMs,
          reason: SukoonRejectedOnsetReasonV35.unusedSpare,
          nearestExpectedDistanceMs: nearest,
          explanationAr:
              'بداية صوت عند ${_secondsLabel(onset.atMs)} ثانية '
              'قريبة من كلمة (أقرب توقع على بعد '
              '${_arabicDigits(nearest)} مللي ثانية) بس المطابقة '
              'الأمثل ادّت الكلمة بداية أنسب — دي زيادة، مذكورة '
              'ومش مستخدمة.',
        ),
      );
    }
    rejected.sort((SukoonRejectedOnsetV35 a, SukoonRejectedOnsetV35 b) {
      if (a.atMs != b.atMs) return a.atMs.compareTo(b.atMs);
      return a.reason.index.compareTo(b.reason.index);
    });

    // Word starts: matched = onset; estimated = anchored
    // interpolation/shift, or proportional with no anchor.
    final List<int> starts = List<int>.filled(wCount, 0);
    final List<SukoonAlignedWordSourceV35> sources =
        List<SukoonAlignedWordSourceV35>.filled(
          wCount,
          SukoonAlignedWordSourceV35.estimatedProportional,
        );
    final List<int> confidences = List<int>.filled(wCount, 250);
    int flatIndex = 0;
    for (int li = 0; li < lines.length; li++) {
      final SukoonLyricsLineInputV35 line = lines[li];
      final int lineWordCount = line.words.length;
      final List<int> lineFlat = <int>[
        for (int k = 0; k < lineWordCount; k++) flatIndex + k,
      ];
      final List<int> anchors = <int>[
        for (final int fi in lineFlat)
          if (matchedByWord.containsKey(fi)) fi,
      ];
      for (final int fi in lineFlat) {
        final SukoonHostOnsetV35? onset = matchedByWord[fi];
        if (onset != null) {
          starts[fi] = onset.atMs;
          sources[fi] = SukoonAlignedWordSourceV35.measuredOnset;
          final int distance = (onset.atMs - flat[fi].expectedMs).abs();
          int confidence = 1000 - distance * 700 ~/ maxMatchDistanceMs;
          final int? strength = onset.strengthPermille;
          if (strength != null) {
            final int clamped = strength.clamp(0, 1000);
            confidence = confidence * (600 + clamped * 400 ~/ 1000) ~/ 1000;
          }
          confidences[fi] = confidence.clamp(0, 1000);
          continue;
        }
        if (anchors.isEmpty) {
          starts[fi] = flat[fi].expectedMs;
          sources[fi] = SukoonAlignedWordSourceV35.estimatedProportional;
          confidences[fi] = 250;
          continue;
        }
        sources[fi] = SukoonAlignedWordSourceV35.estimatedInterpolated;
        int? before;
        int? after;
        for (final int anchor in anchors) {
          if (anchor < fi) before = anchor;
          if (anchor > fi && after == null) after = anchor;
        }
        if (before != null && after != null) {
          final int aStart = matchedByWord[before]!.atMs;
          final int bStart = matchedByWord[after]!.atMs;
          final int aExpected = flat[before].expectedMs;
          final int bExpected = flat[after].expectedMs;
          final int denom = math.max(1, bExpected - aExpected);
          int start =
              aStart +
              (flat[fi].expectedMs - aExpected) * (bStart - aStart) ~/ denom;
          if (start <= aStart) start = aStart + 1;
          if (start >= bStart) start = bStart - 1;
          starts[fi] = start;
          confidences[fi] = 450;
        } else {
          final int anchor = (before ?? after)!;
          final int shift =
              matchedByWord[anchor]!.atMs - flat[anchor].expectedMs;
          int start = flat[fi].expectedMs + shift;
          if (start < line.startMs) start = line.startMs;
          if (start >= line.endMs) start = line.endMs - 1;
          if (before != null && start <= matchedByWord[before]!.atMs) {
            start = matchedByWord[before]!.atMs + 1;
          }
          if (after != null && start >= matchedByWord[after]!.atMs) {
            start = matchedByWord[after]!.atMs - 1;
          }
          starts[fi] = start;
          confidences[fi] = 350;
        }
      }
      flatIndex += lineWordCount;
    }

    final List<SukoonAlignedWordV35> words = <SukoonAlignedWordV35>[];
    for (int i = 0; i < wCount; i++) {
      final word = flat[i];
      final SukoonLyricsLineInputV35 line = lines[word.lineIndex];
      final bool lastInLine =
          i + 1 >= wCount || flat[i + 1].lineIndex != word.lineIndex;
      int end = lastInLine ? line.endMs : starts[i + 1];
      if (end <= starts[i]) end = starts[i] + 1;
      final SukoonHostOnsetV35? onset = matchedByWord[i];
      words.add(
        SukoonAlignedWordV35(
          text: word.text,
          lineIndex: word.lineIndex,
          wordIndex: word.wordIndex,
          startMs: starts[i],
          endMs: end,
          expectedStartMs: word.expectedMs,
          source: sources[i],
          confidencePermille: confidences[i],
          matchedOnsetMs: onset?.atMs,
          explanationAr: onset != null
              ? '«${word.text}» بدايتها مقاسة من بداية صوت عند '
                    '${_secondsLabel(onset.atMs)} ثانية، على بعد '
                    '${_arabicDigits((onset.atMs - word.expectedMs).abs())} '
                    'مللي ثانية من توقعها — ثقة '
                    '${_percentLabel(confidences[i])} (حساب مسافة '
                    'معلن، مش احتمال مقاس).'
              : '«${word.text}» مالهاش بداية صوت مطابقة، فبدايتها '
                    '${_secondsLabel(starts[i])} ثانية '
                    '${sources[i].labelAr} — تقدير معلن بثقة '
                    '${_percentLabel(confidences[i])}، مش قياس.',
        ),
      );
    }

    final List<SukoonAlignedLineReportV35> reports =
        <SukoonAlignedLineReportV35>[
          for (int li = 0; li < lines.length; li++)
            () {
              final List<SukoonAlignedWordV35> lineWords = words
                  .where((SukoonAlignedWordV35 w) => w.lineIndex == li)
                  .toList();
              final int measured = lineWords
                  .where((SukoonAlignedWordV35 w) => w.isMeasured)
                  .length;
              return SukoonAlignedLineReportV35(
                lineIndex: li,
                text: lines[li].text,
                wordCount: lineWords.length,
                measuredCount: measured,
                estimatedCount: lineWords.length - measured,
                meanConfidencePermille: lineWords.isEmpty
                    ? 0
                    : lineWords.fold(
                            0,
                            (int s, SukoonAlignedWordV35 w) =>
                                s + w.confidencePermille,
                          ) ~/
                          lineWords.length,
              );
            }(),
        ];
    final int measuredTotal = words
        .where((SukoonAlignedWordV35 w) => w.isMeasured)
        .length;
    final int outlierCount = rejected
        .where(
          (SukoonRejectedOnsetV35 r) =>
              r.reason == SukoonRejectedOnsetReasonV35.outlierFarFromWords,
        )
        .length;
    if (onsets.isEmpty) {
      issues.add(
        'المضيف ما ادّاش أي بداية صوت — كل الكلمات تقدير معلن، '
        'ومفيش قياس اتخترع.',
      );
    }
    return SukoonAutoAlignedKaraokeV35(
      titleAr: titleAr,
      lines: List<SukoonLyricsLineInputV35>.unmodifiable(lines),
      words: List<SukoonAlignedWordV35>.unmodifiable(words),
      lineReports: List<SukoonAlignedLineReportV35>.unmodifiable(reports),
      rejectedOnsets: List<SukoonRejectedOnsetV35>.unmodifiable(rejected),
      hostOnsetCount: onsets.length,
      recordingLabelAr: recordingLabelAr,
      issuesAr: List<String>.unmodifiable(issues),
      explanationAr:
          'حاذينا ${_arabicDigits(words.length)} كلمة على '
          '${_arabicDigits(onsets.length)} بداية صوت من تسجيل '
          'المضيف${recordingLabelAr == null ? '' : ' («$recordingLabelAr»)'}: '
          '${_arabicDigits(measuredTotal)} كلمة مقاسة من بداية '
          'صوت، و${_arabicDigits(words.length - measuredTotal)} '
          'تقدير معلن، واترفضت ${_arabicDigits(rejected.length)} '
          'بداية صوت (منها ${_arabicDigits(outlierCount)} بعيدة '
          'عن كل الكلمات) بأسباب مكتوبة. احنا ما سجلناش ولا '
          'سمعنا حاجة — الأرقام من عندك، والمحاذاة حساب معلن.',
    );
  }
}

// ===========================================================================
// 3. Dynamic seat pricing inside declared bounds + adjacent-seat waitlist
// ===========================================================================

/// Published price bounds for one v34 zone: the dynamic price
/// may move, but never below [floorPiastres] and never above
/// [ceilingPiastres] — exact integer piastres, declared up front
/// so a buyer can check any price against them.
@immutable
class SukoonDynamicPriceBoundsV35 {
  const SukoonDynamicPriceBoundsV35({
    required this.zoneId,
    required this.basePiastres,
    required this.floorPiastres,
    required this.ceilingPiastres,
  });

  final String zoneId;

  /// The zone's published starting price; the engine requires it
  /// to equal the v34 zone price, so "base" is never a second,
  /// hidden price.
  final int basePiastres;
  final int floorPiastres;
  final int ceilingPiastres;

  bool get isWellFormed =>
      zoneId.trim().isNotEmpty &&
      floorPiastres >= 0 &&
      floorPiastres <= basePiastres &&
      basePiastres <= ceilingPiastres;

  /// Clamp LAST, after every adjustment and rounding: this is
  /// the whole never-above-ceiling guarantee, in one place.
  int clampPrice(int piastres) =>
      piastres.clamp(floorPiastres, ceilingPiastres);

  bool contains(int piastres) =>
      piastres >= floorPiastres && piastres <= ceilingPiastres;

  String get labelAr =>
      'من ${sukoonPiastresLabelArV33(floorPiastres)} لـ'
      '${sukoonPiastresLabelArV33(ceilingPiastres)}، والأساس '
      '${sukoonPiastresLabelArV33(basePiastres)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'zoneId': zoneId,
    'basePiastres': basePiastres,
    'floorPiastres': floorPiastres,
    'ceilingPiastres': ceilingPiastres,
  };

  factory SukoonDynamicPriceBoundsV35.fromJson(Map<String, Object?> json) =>
      SukoonDynamicPriceBoundsV35(
        zoneId: json['zoneId']! as String,
        basePiastres: (json['basePiastres']! as num).toInt(),
        floorPiastres: (json['floorPiastres']! as num).toInt(),
        ceilingPiastres: (json['ceilingPiastres']! as num).toInt(),
      );
}

/// Which published bound, if any, caught a reprice.
enum SukoonPriceBoundHitV35 { none, floor, ceiling }

extension SukoonPriceBoundHitV35X on SukoonPriceBoundHitV35 {
  String get labelAr => switch (this) {
    SukoonPriceBoundHitV35.none => 'جوه الحدود المعلنة',
    SukoonPriceBoundHitV35.floor => 'وقف عند الحد الأدنى المعلن',
    SukoonPriceBoundHitV35.ceiling => 'وقف عند الحد الأقصى المعلن',
  };
}

/// One recorded reprice: inputs, arithmetic, bound check and the
/// Arabic explanation with the numbers. Unchanged reprices are
/// recorded too — a ledger with gaps is not a ledger.
@immutable
class SukoonDynamicPriceChangeV35 {
  const SukoonDynamicPriceChangeV35({
    required this.zoneId,
    required this.zoneLabelAr,
    required this.at,
    required this.previousPiastres,
    required this.newPiastres,
    required this.rawPiastres,
    required this.steppedPiastres,
    required this.bounds,
    required this.occupancyPermille,
    required this.waitlistLength,
    required this.minutesToEvent,
    required this.boundHit,
    required this.explanationAr,
  });

  final String zoneId;
  final String zoneLabelAr;
  final DateTime at;
  final int previousPiastres;
  final int newPiastres;

  /// Base + adjustments, before stepping and clamping.
  final int rawPiastres;

  /// After rounding to the price step, before clamping.
  final int steppedPiastres;
  final SukoonDynamicPriceBoundsV35 bounds;

  /// Zone occupancy (sold + held) per-mille, read from the map.
  final int occupancyPermille;

  /// Host-stated demand inputs for this reprice.
  final int waitlistLength;
  final int minutesToEvent;
  final SukoonPriceBoundHitV35 boundHit;
  final String explanationAr;

  bool get changed => newPiastres != previousPiastres;
  int get deltaPiastres => newPiastres - previousPiastres;

  /// The bound check, as a fact a test (or a buyer) can verify.
  bool get withinBounds => bounds.contains(newPiastres);
  bool get neverAboveCeiling => newPiastres <= bounds.ceilingPiastres;

  String get newPriceLabelAr => sukoonPiastresLabelArV33(newPiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'zoneId': zoneId,
    'zoneLabelAr': zoneLabelAr,
    'at': at.toIso8601String(),
    'previousPiastres': previousPiastres,
    'newPiastres': newPiastres,
    'rawPiastres': rawPiastres,
    'steppedPiastres': steppedPiastres,
    'bounds': bounds.toJson(),
    'occupancyPermille': occupancyPermille,
    'waitlistLength': waitlistLength,
    'minutesToEvent': minutesToEvent,
    'boundHit': boundHit.name,
    'changed': changed,
    'withinBounds': withinBounds,
    'explanationAr': explanationAr,
  };
}

/// An exact quote at current dynamic prices, or the Arabic
/// refusal (unknown seat, duplicate seat, empty request).
@immutable
class SukoonDynamicQuoteV35 {
  const SukoonDynamicQuoteV35({
    required this.success,
    required this.lines,
    required this.totalPiastres,
    required this.reasonAr,
  });

  final bool success;

  /// Per-seat lines at the price that applies right now.
  final List<SukoonSeatZoneQuoteLineV34> lines;
  final int totalPiastres;
  final String reasonAr;

  String get totalLabelAr => sukoonPiastresLabelArV33(totalPiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'success': success,
    'totalPiastres': totalPiastres,
    'reasonAr': reasonAr,
    'lines': lines.map((SukoonSeatZoneQuoteLineV34 l) => l.toJson()).toList(),
  };
}

/// Dynamic prices over a v34 zone plan, inside declared bounds.
///
/// Rule (stated, inspectable, integer piastres throughout):
/// occupancy adjustment = base × (occupancy‰ − ٥٠٠) ÷ ٢٠٠٠
/// (at most ±٢٥٪ of base, occupancy read live from the seat
/// map); waitlist adjustment = base × min(waitlist, ٢٠) ÷ ٢٠٠
/// (at most +١٠٪); time adjustment = +٥٪ of base inside the last
/// day before the event, −٥٪ more than thirty days out, else 0.
/// Raw = base + adjustments, rounded to the nearest
/// [stepPiastres], then clamped to [floor, ceiling] LAST — so no
/// adjustment, rounding or input can land a price above the
/// published ceiling or below the floor. Zones without declared
/// bounds keep their v34 price and are labelled fixed; dynamic
/// pricing never reaches a zone nobody bounded.
///
/// This is one room's prices in memory; publishing the bounds to
/// buyers and persisting the ledger are the host's. The bounds
/// make moves auditable, not automatically fair — the host chose
/// them, and every change here shows its inputs.
class SukoonDynamicSeatPricingV35 {
  SukoonDynamicSeatPricingV35({
    required this.zonePlan,
    required List<SukoonDynamicPriceBoundsV35> bounds,
    this.stepPiastres = 100,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (stepPiastres <= 0) {
      throw ArgumentError(
        'خطوة السعر لازم تبقى أكبر من صفر قرش — وصلنا '
        '${_arabicDigits(stepPiastres)}.',
      );
    }
    for (final SukoonDynamicPriceBoundsV35 b in bounds) {
      if (!b.isWellFormed) {
        throw ArgumentError(
          'حدود سعر منطقة «${b.zoneId}» مش سليمة: أساس '
          '${_arabicDigits(b.basePiastres)} وحد أدنى '
          '${_arabicDigits(b.floorPiastres)} وأقصى '
          '${_arabicDigits(b.ceilingPiastres)} قرش — لازم الأدنى '
          '≤ الأساس ≤ الأقصى ومفيش سعر سالب.',
        );
      }
      final SukoonSeatPriceZoneV34? zone = zonePlan.zoneById(b.zoneId);
      if (zone == null) {
        throw ArgumentError(
          'حدود سعر لمنطقة «${b.zoneId}» مش موجودة في خطة '
          'المناطق — سعر متحرك لمنطقة وهمية مش هيتحرك.',
        );
      }
      if (zone.pricePiastres != b.basePiastres) {
        throw ArgumentError(
          'أساس سعر منطقة «${zone.labelAr}» المعلن '
          '${_arabicDigits(b.basePiastres)} قرش مش زي سعر '
          'المنطقة نفسه ${_arabicDigits(zone.pricePiastres)} قرش '
          '— الأساس لازم يبقى السعر المنشور، مش سعر تاني مستخبي.',
        );
      }
      if (_bounds.containsKey(b.zoneId)) {
        throw ArgumentError(
          'حدود سعر منطقة «${b.zoneId}» مكررة — حدود واحدة '
          'معلنة لكل منطقة عشان المشتري يعرف يقارن.',
        );
      }
      _bounds[b.zoneId] = b;
      _current[b.zoneId] = b.basePiastres;
    }
  }

  final SukoonSeatPriceZonePlanV34 zonePlan;

  /// Prices round to the nearest multiple of this many piastres
  /// before clamping (default ١٠٠ = one pound).
  final int stepPiastres;
  final DateTime Function() _clock;
  final Map<String, SukoonDynamicPriceBoundsV35> _bounds =
      <String, SukoonDynamicPriceBoundsV35>{};
  final Map<String, int> _current = <String, int>{};
  final List<SukoonDynamicPriceChangeV35> _history =
      <SukoonDynamicPriceChangeV35>[];

  SukoonAudienceSeatMapV33 get seatMap => zonePlan.seatMap;

  List<SukoonDynamicPriceBoundsV35> get bounds =>
      List<SukoonDynamicPriceBoundsV35>.unmodifiable(_bounds.values);

  /// Every reprice ever recorded here, in order.
  List<SukoonDynamicPriceChangeV35> get history =>
      List<SukoonDynamicPriceChangeV35>.unmodifiable(_history);

  SukoonDynamicPriceBoundsV35? boundsFor(String zoneId) => _bounds[zoneId];
  bool isDynamic(String zoneId) => _bounds.containsKey(zoneId);

  /// Current price of a zone: its dynamic price when bounded,
  /// else its fixed v34 price. Null for an unknown zone.
  int? currentPricePiastres(String zoneId) {
    final int? dynamic = _current[zoneId];
    if (dynamic != null) return dynamic;
    return zonePlan.zoneById(zoneId)?.pricePiastres;
  }

  /// The price that applies to a seat right now: its zone's
  /// current dynamic (or fixed) price, else the map's price.
  int priceForCell(SukoonSeatCellV33 cell) {
    final SukoonSeatPriceZoneV34? zone = zonePlan.zoneForCell(cell);
    if (zone == null) return cell.pricePiastres;
    return currentPricePiastres(zone.id) ?? zone.pricePiastres;
  }

  /// Zone occupancy per-mille, read live from the map:
  /// (sold + held) × ١٠٠٠ ÷ seats, integer division.
  int occupancyPermilleFor(String zoneId) {
    final SukoonSeatZoneSummaryV34 summary = zonePlan.summaryFor(zoneId);
    if (summary.seatCount == 0) return 0;
    return (summary.soldCount + summary.heldCount) * 1000 ~/ summary.seatCount;
  }

  /// Reprices one bounded zone from live occupancy plus the
  /// host-stated waitlist length and minutes to event. Records
  /// and returns the change — including when nothing moved.
  /// Refuses (throws, Arabic) for a zone with no declared bounds:
  /// an unbounded dynamic price is exactly what this prevents.
  SukoonDynamicPriceChangeV35 reprice({
    required String zoneId,
    required int waitlistLength,
    required int minutesToEvent,
    DateTime? at,
  }) {
    final SukoonDynamicPriceBoundsV35? bounds = _bounds[zoneId];
    final SukoonSeatPriceZoneV34? zone = zonePlan.zoneById(zoneId);
    if (bounds == null || zone == null) {
      throw ArgumentError(
        'منطقة «$zoneId» مالهاش حدود سعر معلنة، فمفيش سعر '
        'متحرك ليها — اعلن حد أدنى وأقصى الأول، والسعر ما '
        'يتحركش بره إعلان.',
      );
    }
    final DateTime when = at ?? _clock();
    final int base = bounds.basePiastres;
    final int occupancy = occupancyPermilleFor(zoneId);
    final int waitlist = math.max(0, waitlistLength);
    final int occupancyAdj = base * (occupancy - 500) ~/ 2000;
    final int waitlistAdj = base * math.min(waitlist, 20) ~/ 200;
    final int timeAdj = minutesToEvent < 0
        ? 0
        : minutesToEvent <= 1440
        ? base ~/ 20
        : minutesToEvent >= 43200
        ? -(base ~/ 20)
        : 0;
    final int raw = base + occupancyAdj + waitlistAdj + timeAdj;
    // Round to the nearest step, halves away from zero, integer
    // math; then clamp LAST so rounding can never cross a bound.
    final int stepped = raw >= 0
        ? ((raw + stepPiastres ~/ 2) ~/ stepPiastres) * stepPiastres
        : -(((-raw) + stepPiastres ~/ 2) ~/ stepPiastres) * stepPiastres;
    final int next = bounds.clampPrice(stepped);
    final SukoonPriceBoundHitV35 boundHit = stepped > bounds.ceilingPiastres
        ? SukoonPriceBoundHitV35.ceiling
        : stepped < bounds.floorPiastres
        ? SukoonPriceBoundHitV35.floor
        : SukoonPriceBoundHitV35.none;
    final int previous = _current[zoneId]!;
    final SukoonDynamicPriceChangeV35 change = SukoonDynamicPriceChangeV35(
      zoneId: zoneId,
      zoneLabelAr: zone.labelAr,
      at: when,
      previousPiastres: previous,
      newPiastres: next,
      rawPiastres: raw,
      steppedPiastres: stepped,
      bounds: bounds,
      occupancyPermille: occupancy,
      waitlistLength: waitlist,
      minutesToEvent: minutesToEvent,
      boundHit: boundHit,
      explanationAr:
          'سعر منطقة «${zone.labelAr}» '
          '${next == previous ? 'فضل زي ما هو' : 'اتحرك من ${sukoonPiastresLabelArV33(previous)} لـ'}'
          '${next == previous ? ' ${sukoonPiastresLabelArV33(next)}' : sukoonPiastresLabelArV33(next)}: '
          'أساس ${sukoonPiastresLabelArV33(base)}، إشغال المنطقة '
          '${_percentLabel(occupancy)} '
          '(${occupancyAdj >= 0 ? '+' : '−'}${sukoonPiastresLabelArV33(occupancyAdj.abs())})، '
          'انتظار ${_arabicDigits(waitlist)} '
          '(+${sukoonPiastresLabelArV33(waitlistAdj)})، '
          'وفاضل ${_arabicDigits(minutesToEvent)} دقيقة على '
          'الحدث (${timeAdj >= 0 ? '+' : '−'}${sukoonPiastresLabelArV33(timeAdj.abs())})، '
          'فالخام ${sukoonPiastresLabelArV33(raw)} وبعد التقريب '
          'لأقرب ${sukoonPiastresLabelArV33(stepPiastres)} بقى '
          '${sukoonPiastresLabelArV33(stepped)}. فحص الحدود: '
          'المعلن ${bounds.labelAr} — السعر النهائي '
          '${sukoonPiastresLabelArV33(next)} ${boundHit.labelAr}، '
          'وما يعدّيش الحد الأقصى أبدًا.',
    );
    _current[zoneId] = next;
    _history.add(change);
    return change;
  }

  /// Exact quote for requested seats at current prices.
  SukoonDynamicQuoteV35 quote(List<(int, int)> requested) {
    SukoonDynamicQuoteV35 refuse(String reasonAr) => SukoonDynamicQuoteV35(
      success: false,
      lines: const <SukoonSeatZoneQuoteLineV34>[],
      totalPiastres: 0,
      reasonAr: reasonAr,
    );
    if (requested.isEmpty) {
      return refuse(
        'مفيش مقاعد في طلب التسعير أصلًا — اختار مقعد واحد على الأقل.',
      );
    }
    final Set<String> seen = <String>{};
    final List<SukoonSeatZoneQuoteLineV34> lines =
        <SukoonSeatZoneQuoteLineV34>[];
    for (final (int row, int seat) in requested) {
      if (!seen.add('r${row}s$seat')) {
        return refuse(
          'المقعد صف ${_arabicDigits(row)} مقعد '
          '${_arabicDigits(seat)} مطلوب مرتين في نفس التسعير.',
        );
      }
      final SukoonSeatCellV33? cell = seatMap.cellAt(row, seat);
      if (cell == null) {
        return refuse(
          'مفيش مقعد صف ${_arabicDigits(row)} مقعد '
          '${_arabicDigits(seat)} في «${seatMap.roomLabelAr}» '
          'أصلًا عشان يتسعّر.',
        );
      }
      final SukoonSeatPriceZoneV34? zone = zonePlan.zoneForCell(cell);
      lines.add(
        SukoonSeatZoneQuoteLineV34(
          row: row,
          seat: seat,
          zoneId: zone?.id,
          zoneLabelAr: zone?.labelAr,
          pricePiastres: priceForCell(cell),
        ),
      );
    }
    final int total = lines.fold(
      0,
      (int s, SukoonSeatZoneQuoteLineV34 l) => s + l.pricePiastres,
    );
    return SukoonDynamicQuoteV35(
      success: true,
      lines: List<SukoonSeatZoneQuoteLineV34>.unmodifiable(lines),
      totalPiastres: total,
      reasonAr:
          'تسعير ${_arabicDigits(lines.length)} مقعد بإجمالي '
          '${sukoonPiastresLabelArV33(total)} بالظبط بالأسعار '
          'الحالية — كل مقعد بسعر منطقته المتحرك جوه حدوده '
          'المعلنة، واللي بره المناطق بسعر الخريطة.',
    );
  }

  String get summaryAr {
    final List<String> parts = <String>[
      for (final SukoonSeatPriceZoneV34 zone in zonePlan.zones)
        if (_bounds.containsKey(zone.id))
          '«${zone.labelAr}» دلوقتي '
              '${sukoonPiastresLabelArV33(_current[zone.id]!)} '
              '(حدودها ${_bounds[zone.id]!.labelAr}، إشغال '
              '${_percentLabel(occupancyPermilleFor(zone.id))})'
        else
          '«${zone.labelAr}» ثابتة عند ${zone.priceLabelAr} '
              '(مالهاش حدود معلنة فما بتتحركش)',
    ];
    return 'أسعار «${seatMap.roomLabelAr}» المتحركة: '
        '${parts.join('؛ ')}. اتسجلت '
        '${_arabicDigits(_history.length)} إعادة تسعير، وكل '
        'واحدة بأسبابها وفحص حدودها.';
  }

  List<String> get copyLines => <String>[
    'أسعار مقاعد متحركة بحدود معلنة — ${seatMap.roomLabelAr}',
    summaryAr,
    for (final SukoonDynamicPriceChangeV35 c in _history) c.explanationAr,
    'السعر ما يعدّيش الحد الأقصى المعلن أبدًا',
    'الأسعار بالقرش بالظبط، من غير كسور',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'roomId': seatMap.roomId,
    'stepPiastres': stepPiastres,
    'bounds': bounds
        .map((SukoonDynamicPriceBoundsV35 b) => b.toJson())
        .toList(),
    'currentPricesPiastres': <String, Object?>{
      for (final SukoonSeatPriceZoneV34 z in zonePlan.zones)
        z.id: currentPricePiastres(z.id),
    },
    'history': _history
        .map((SukoonDynamicPriceChangeV35 c) => c.toJson())
        .toList(),
    'summaryAr': summaryAr,
  };

  String exportJson() => jsonEncode(toJson());

  /// Sample pricing through the real engine (labelled sample data
  /// in the demo): demo room and zones, front zone bounded and
  /// repriced once with a stated waitlist.
  factory SukoonDynamicSeatPricingV35.demo() {
    final DateTime now = DateTime(2026, 12, 26, 18);
    final SukoonDynamicSeatPricingV35 pricing = SukoonDynamicSeatPricingV35(
      zonePlan: SukoonSeatPriceZonePlanV34.demo(),
      clock: () => now,
      bounds: const <SukoonDynamicPriceBoundsV35>[
        SukoonDynamicPriceBoundsV35(
          zoneId: 'front',
          basePiastres: 20000,
          floorPiastres: 16000,
          ceilingPiastres: 26000,
        ),
        SukoonDynamicPriceBoundsV35(
          zoneId: 'back',
          basePiastres: 12000,
          floorPiastres: 9000,
          ceilingPiastres: 15000,
        ),
      ],
    );
    pricing.reprice(zoneId: 'front', waitlistLength: 6, minutesToEvent: 2880);
    pricing.reprice(zoneId: 'back', waitlistLength: 0, minutesToEvent: 2880);
    return pricing;
  }
}

/// A live adjacent-seat offer: a real contiguous block held on
/// the map for one entry until [expiresAt], at the dynamic price
/// of the offer moment. [totalPiastres] is locked: if the price
/// moves while the offer lives, accepting still pays the offered
/// total — the buyer was quoted a number, not a moving target.
@immutable
class SukoonAdjacentSeatOfferV35 {
  const SukoonAdjacentSeatOfferV35({
    required this.entryId,
    required this.holderId,
    required this.seats,
    required this.totalPiastres,
    required this.ceilingTotalPiastres,
    required this.offeredAt,
    required this.expiresAt,
    this.zoneId,
  });

  final String entryId;
  final String holderId;

  /// The contiguous block, in seat order, one row.
  final List<SukoonSeatCellV33> seats;

  /// Exact locked total at offer-time dynamic prices.
  final int totalPiastres;

  /// Party size × the zone ceiling (or the total itself when the
  /// block spans fixed-price seats): the bound the total was
  /// checked against, so "never above ceiling" is verifiable
  /// per offer, not just per seat.
  final int ceilingTotalPiastres;
  final DateTime offeredAt;
  final DateTime expiresAt;
  final String? zoneId;

  List<(int, int)> get seatPairs => <(int, int)>[
    for (final SukoonSeatCellV33 c in seats) (c.row, c.seat),
  ];
  String get totalLabelAr => sukoonPiastresLabelArV33(totalPiastres);
  String get seatsLabelAr =>
      seats.map((SukoonSeatCellV33 c) => c.labelAr).join('، ');

  /// Adjacent means one row, consecutive seat numbers, no gaps.
  bool get isAdjacent {
    if (seats.isEmpty) return false;
    for (int i = 1; i < seats.length; i++) {
      if (seats[i].row != seats.first.row ||
          seats[i].seat != seats.first.seat + i) {
        return false;
      }
    }
    return true;
  }

  bool get withinCeiling => totalPiastres <= ceilingTotalPiastres;
  bool isExpiredAt(DateTime at) => !at.isBefore(expiresAt);

  Map<String, Object?> toJson() => <String, Object?>{
    'entryId': entryId,
    'holderId': holderId,
    'seats': seats.map((SukoonSeatCellV33 c) => c.key).toList(),
    'isAdjacent': isAdjacent,
    'totalPiastres': totalPiastres,
    'ceilingTotalPiastres': ceilingTotalPiastres,
    'withinCeiling': withinCeiling,
    'offeredAt': offeredAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'zoneId': zoneId,
  };
}

/// One party waiting for adjacent seats. Managed by
/// [SukoonAdjacentSeatWaitlistV35]: [status] (the v34 waitlist
/// status vocabulary, reused) and [offer] move only through its
/// actions.
class SukoonAdjacentWaitlistEntryV35 {
  SukoonAdjacentWaitlistEntryV35({
    required this.entryId,
    required this.holderId,
    required this.partySize,
    required this.joinedAt,
    required this.sequence,
    this.zoneId,
    this.maxTotalPiastres,
  });

  final String entryId;
  final String holderId;

  /// Seats needed, all adjacent — the whole point of this queue.
  final int partySize;
  final DateTime joinedAt;

  /// Join order tiebreak: fair order is joinedAt, then sequence.
  final int sequence;
  final String? zoneId;

  /// Exact price ceiling for the whole party, when stated.
  final int? maxTotalPiastres;

  SukoonWaitlistEntryStatusV34 status = SukoonWaitlistEntryStatusV34.waiting;
  SukoonAdjacentSeatOfferV35? offer;

  bool get isActive => status.isActive;

  Map<String, Object?> toJson() => <String, Object?>{
    'entryId': entryId,
    'holderId': holderId,
    'partySize': partySize,
    'joinedAt': joinedAt.toIso8601String(),
    'sequence': sequence,
    'zoneId': zoneId,
    'maxTotalPiastres': maxTotalPiastres,
    'status': status.name,
    'offer': offer?.toJson(),
  };
}

/// What one adjacent-waitlist action did, including any offers it
/// promoted for the next in line — promotion is reported, never
/// silent.
@immutable
class SukoonAdjacentWaitlistResultV35 {
  const SukoonAdjacentWaitlistResultV35({
    required this.success,
    required this.reasonAr,
    this.entry,
    this.offer,
    this.promotedOffers = const <SukoonAdjacentSeatOfferV35>[],
  });

  final bool success;
  final String reasonAr;
  final SukoonAdjacentWaitlistEntryV35? entry;
  final SukoonAdjacentSeatOfferV35? offer;
  final List<SukoonAdjacentSeatOfferV35> promotedOffers;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'success': success,
    'reasonAr': reasonAr,
    'entry': entry?.toJson(),
    'offer': offer?.toJson(),
    'promotedOffers': promotedOffers
        .map((SukoonAdjacentSeatOfferV35 o) => o.toJson())
        .toList(),
  };
}

/// The fair queue for parties who must sit together, priced by
/// [SukoonDynamicSeatPricingV35] over the v34 zones and v33 map.
///
/// Adjacency is strict: one row, consecutive seat numbers, all
/// available, all inside the entry's zone when it named one.
/// Enough scattered seats is not an offer — the entry keeps
/// waiting and the reason says the seats exist but are not
/// adjacent yet. That is this queue's difference from v34's
/// general waitlist, whose vocabulary and fairness rule it
/// reuses: entries order by join time then sequence; promotion
/// offers the earliest waiting entry whose party actually fits
/// (adjacent block, zone, stated max total at current dynamic
/// prices); an earlier party that cannot fit keeps its place
/// unpenalised and is reconsidered at every promotion.
///
/// Joining refuses when an adjacent block is available right now
/// (book directly), unless the host passes `allowWhenAvailable`.
/// An offer holds the real block on the map for [offerMinutes]
/// at a locked total checked against the zone ceiling; every
/// action first expires offers whose time has come, releases
/// their holds and promotes the next in line. One room's queue
/// in memory; persistence is the host's.
class SukoonAdjacentSeatWaitlistV35 {
  SukoonAdjacentSeatWaitlistV35({
    required this.pricing,
    this.offerMinutes = 15,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (offerMinutes <= 0) {
      throw ArgumentError(
        'مدة عرض الانتظار لازم تبقى أكبر من صفر دقيقة — وصلنا '
        '${_arabicDigits(offerMinutes)}.',
      );
    }
  }

  final SukoonDynamicSeatPricingV35 pricing;
  final int offerMinutes;
  final DateTime Function() _clock;
  final List<SukoonAdjacentWaitlistEntryV35> _entries =
      <SukoonAdjacentWaitlistEntryV35>[];
  int _nextSequence = 1;

  SukoonAudienceSeatMapV33 get seatMap => pricing.seatMap;

  /// All entries ever, in fair order.
  List<SukoonAdjacentWaitlistEntryV35> get entries {
    final List<SukoonAdjacentWaitlistEntryV35> out =
        List<SukoonAdjacentWaitlistEntryV35>.of(_entries)..sort(_fairOrder);
    return List<SukoonAdjacentWaitlistEntryV35>.unmodifiable(out);
  }

  List<SukoonAdjacentWaitlistEntryV35> get waitingEntries => entries
      .where(
        (SukoonAdjacentWaitlistEntryV35 e) =>
            e.status == SukoonWaitlistEntryStatusV34.waiting,
      )
      .toList();

  List<SukoonAdjacentWaitlistEntryV35> get activeEntries =>
      entries.where((SukoonAdjacentWaitlistEntryV35 e) => e.isActive).toList();

  static int _fairOrder(
    SukoonAdjacentWaitlistEntryV35 a,
    SukoonAdjacentWaitlistEntryV35 b,
  ) {
    final int byTime = a.joinedAt.compareTo(b.joinedAt);
    return byTime != 0 ? byTime : a.sequence.compareTo(b.sequence);
  }

  SukoonAdjacentWaitlistEntryV35? entryById(String entryId) {
    for (final SukoonAdjacentWaitlistEntryV35 e in _entries) {
      if (e.entryId == entryId) return e;
    }
    return null;
  }

  /// 1-based place among waiting entries; null when not waiting.
  int? positionOf(String entryId) {
    final List<SukoonAdjacentWaitlistEntryV35> waiting = waitingEntries;
    for (int i = 0; i < waiting.length; i++) {
      if (waiting[i].entryId == entryId) return i + 1;
    }
    return null;
  }

  /// Best contiguous available block for a party, or null.
  /// Scoring (integer throughout): front-third row first, then
  /// most centred (doubled centre distance, no floats), then
  /// cheapest exact total at current dynamic prices, then lowest
  /// row/seat — deterministic ties.
  List<SukoonSeatCellV33>? findAdjacentBlock({
    required int partySize,
    String? zoneId,
    int? maxTotalPiastres,
  }) {
    if (partySize < 1) return null;
    final List<int> rows = seatMap.rowNumbers;
    final int preferred = math.max(1, (rows.length / 3).ceil());
    List<SukoonSeatCellV33>? best;
    (int, int, int, int, int)? bestScore;
    for (final int row in rows) {
      final List<SukoonSeatCellV33> inRow = seatMap.seatsInRow(row);
      if (inRow.isEmpty) continue;
      final int rowCentre2 = inRow.first.seat + inRow.last.seat;
      for (int start = 0; start + partySize <= inRow.length; start++) {
        final List<SukoonSeatCellV33> run = inRow.sublist(
          start,
          start + partySize,
        );
        bool fits = true;
        for (int i = 0; i < run.length; i++) {
          final SukoonSeatCellV33 c = run[i];
          if (!c.isAvailable || c.seat != run.first.seat + i) fits = false;
          if (zoneId != null && pricing.zonePlan.zoneForCell(c)?.id != zoneId) {
            fits = false;
          }
        }
        if (!fits) continue;
        final int total = run.fold(
          0,
          (int s, SukoonSeatCellV33 c) => s + pricing.priceForCell(c),
        );
        if (maxTotalPiastres != null && total > maxTotalPiastres) continue;
        final int blockCentre2 = run.first.seat + run.last.seat;
        final (int, int, int, int, int) score = (
          (row - preferred).abs(),
          (blockCentre2 - rowCentre2).abs(),
          total,
          row,
          run.first.seat,
        );
        if (bestScore == null || _scoreLess(score, bestScore)) {
          bestScore = score;
          best = run;
        }
      }
    }
    return best;
  }

  static bool _scoreLess(
    (int, int, int, int, int) a,
    (int, int, int, int, int) b,
  ) {
    if (a.$1 != b.$1) return a.$1 < b.$1;
    if (a.$2 != b.$2) return a.$2 < b.$2;
    if (a.$3 != b.$3) return a.$3 < b.$3;
    if (a.$4 != b.$4) return a.$4 < b.$4;
    return a.$5 < b.$5;
  }

  /// Available seats that could serve [zoneId] in total, adjacent
  /// or not — the number behind "seats exist, just not together".
  int _availableCount(String? zoneId) => seatMap.seats
      .where(
        (SukoonSeatCellV33 c) =>
            c.isAvailable &&
            (zoneId == null || pricing.zonePlan.zoneForCell(c)?.id == zoneId),
      )
      .length;

  List<SukoonAdjacentWaitlistEntryV35> _expireOffers(DateTime when) {
    final List<SukoonAdjacentWaitlistEntryV35> expired =
        <SukoonAdjacentWaitlistEntryV35>[];
    for (final SukoonAdjacentWaitlistEntryV35 e in _entries) {
      final SukoonAdjacentSeatOfferV35? offer = e.offer;
      if (e.status == SukoonWaitlistEntryStatusV34.offered &&
          offer != null &&
          offer.isExpiredAt(when)) {
        seatMap.release(offer.seatPairs, holderId: e.holderId, at: when);
        e.status = SukoonWaitlistEntryStatusV34.expired;
        e.offer = null;
        expired.add(e);
      }
    }
    return expired;
  }

  /// Offers adjacent blocks to waiting entries in fair order
  /// while fitting blocks exist. Assumes expired offers swept.
  List<SukoonAdjacentSeatOfferV35> _promote(DateTime when) {
    seatMap.expireHolds(at: when);
    final List<SukoonAdjacentSeatOfferV35> offers =
        <SukoonAdjacentSeatOfferV35>[];
    while (true) {
      SukoonAdjacentWaitlistEntryV35? chosen;
      List<SukoonSeatCellV33>? block;
      for (final SukoonAdjacentWaitlistEntryV35 e in waitingEntries) {
        final List<SukoonSeatCellV33>? fit = findAdjacentBlock(
          partySize: e.partySize,
          zoneId: e.zoneId,
          maxTotalPiastres: e.maxTotalPiastres,
        );
        if (fit != null) {
          chosen = e;
          block = fit;
          break;
        }
      }
      if (chosen == null || block == null) break;
      final List<(int, int)> pairs = <(int, int)>[
        for (final SukoonSeatCellV33 c in block) (c.row, c.seat),
      ];
      final SukoonSeatActionResultV33 held = seatMap.pick(
        pairs,
        holderId: chosen.holderId,
        holdMinutes: offerMinutes,
        at: when,
      );
      if (!held.success) break; // Map refused; do not loop on it.
      final int total = block.fold(
        0,
        (int s, SukoonSeatCellV33 c) => s + pricing.priceForCell(c),
      );
      // Ceiling check total: per seat, its zone ceiling when
      // bounded, else its current (fixed) price.
      int ceilingTotal = 0;
      for (final SukoonSeatCellV33 c in block) {
        final SukoonSeatPriceZoneV34? zone = pricing.zonePlan.zoneForCell(c);
        final SukoonDynamicPriceBoundsV35? bounds = zone == null
            ? null
            : pricing.boundsFor(zone.id);
        ceilingTotal += bounds?.ceilingPiastres ?? pricing.priceForCell(c);
      }
      final SukoonAdjacentSeatOfferV35 offer = SukoonAdjacentSeatOfferV35(
        entryId: chosen.entryId,
        holderId: chosen.holderId,
        seats: List<SukoonSeatCellV33>.unmodifiable(held.seats),
        totalPiastres: total,
        ceilingTotalPiastres: ceilingTotal,
        offeredAt: when,
        expiresAt: when.add(Duration(minutes: offerMinutes)),
        zoneId: chosen.zoneId,
      );
      chosen.status = SukoonWaitlistEntryStatusV34.offered;
      chosen.offer = offer;
      offers.add(offer);
    }
    return offers;
  }

  SukoonAdjacentWaitlistResultV35 _refuse(String reasonAr) =>
      SukoonAdjacentWaitlistResultV35(success: false, reasonAr: reasonAr);

  /// Joins the adjacent queue. Refuses when an adjacent block is
  /// available right now (book directly instead), on duplicate
  /// active entry/holder, and on malformed requests — each with
  /// its Arabic reason. Scattered available seats do NOT refuse
  /// the join: togetherness is the requirement, and the reason
  /// says so with the count.
  SukoonAdjacentWaitlistResultV35 join({
    required String entryId,
    required String holderId,
    required int partySize,
    String? zoneId,
    int? maxTotalPiastres,
    bool allowWhenAvailable = false,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final List<SukoonAdjacentWaitlistEntryV35> expired = _expireOffers(when);
    final List<SukoonAdjacentSeatOfferV35> promoted = _promote(when);
    if (entryId.trim().isEmpty || holderId.trim().isEmpty) {
      return _refuse(
        'قائمة انتظار المقاعد المتجاورة محتاجة رقم وصاحب — من '
        'غيرهم مفيش دور يتحفظ لحد.',
      );
    }
    if (partySize < 1) {
      return _refuse(
        'عدد المجموعة لازم يبقى واحد على الأقل — وصلنا '
        '${_arabicDigits(partySize)}.',
      );
    }
    if (zoneId != null && pricing.zonePlan.zoneById(zoneId) == null) {
      return _refuse(
        'منطقة «$zoneId» مش موجودة في خطة الأسعار — الانتظار '
        'لمنطقة مش موجودة مش هيوصّل لمقعد.',
      );
    }
    if (entryById(entryId) != null) {
      return _refuse('رقم الانتظار «$entryId» مستخدم قبل كده — كل دور برقمه.');
    }
    for (final SukoonAdjacentWaitlistEntryV35 e in activeEntries) {
      if (e.holderId == holderId) {
        return _refuse(
          'صاحب الطلب ده في القائمة أصلًا (${e.status.labelAr}) '
          '— دور واحد لكل واحد عشان الترتيب يفضل عادل.',
        );
      }
    }
    seatMap.expireHolds(at: when);
    final List<SukoonSeatCellV33>? fittingNow = findAdjacentBlock(
      partySize: partySize,
      zoneId: zoneId,
      maxTotalPiastres: maxTotalPiastres,
    );
    if (!allowWhenAvailable && fittingNow != null) {
      final int total = fittingNow.fold(
        0,
        (int s, SukoonSeatCellV33 c) => s + pricing.priceForCell(c),
      );
      return _refuse(
        'فيه ${_arabicDigits(partySize)} مقعد متجاور متاحين '
        'دلوقتي بإجمالي ${sukoonPiastresLabelArV33(total)} — '
        'احجز مباشرة، الانتظار لما المتجاور يخلص.',
      );
    }
    final SukoonAdjacentWaitlistEntryV35 entry = SukoonAdjacentWaitlistEntryV35(
      entryId: entryId,
      holderId: holderId,
      partySize: partySize,
      joinedAt: when,
      sequence: _nextSequence++,
      zoneId: zoneId,
      maxTotalPiastres: maxTotalPiastres,
    );
    _entries.add(entry);
    final List<SukoonAdjacentSeatOfferV35> mine = _promote(when);
    final SukoonAdjacentSeatOfferV35? myOffer = entry.offer;
    final int scattered = _availableCount(zoneId);
    return SukoonAdjacentWaitlistResultV35(
      success: true,
      entry: entry,
      offer: myOffer,
      promotedOffers: <SukoonAdjacentSeatOfferV35>[...promoted, ...mine],
      reasonAr: myOffer != null
          ? 'دخلت القائمة ولقيت مقاعد متجاورة على طول: '
                '${myOffer.seatsLabelAr} بإجمالي مقفول '
                '${myOffer.totalLabelAr}، محجوزة لحد '
                '${_clockLabel(myOffer.expiresAt.hour * 60 + myOffer.expiresAt.minute)}.'
          : 'دخلت انتظار المقاعد المتجاورة في المركز '
                '${_arabicDigits(positionOf(entryId) ?? 0)} لمجموعة '
                '${_arabicDigits(partySize)}'
                '${zoneId == null ? '' : ' في منطقة «${pricing.zonePlan.zoneById(zoneId)!.labelAr}»'}'
                ' — ${scattered >= partySize ? 'فيه ${_arabicDigits(scattered)} مقعد متاح بس مش متجاورين، فلسه مستني لحد ما ${_arabicDigits(partySize)} جنب بعض يفضوا' : 'المتاح دلوقتي ${_arabicDigits(scattered)} مقعد بس'}. '
                'العرض يروح للأقدم اللي يناسبه بلوك متجاور، '
                'ويفضل محجوز ${_arabicDigits(offerMinutes)} دقيقة '
                'بسعر مقفول وقت العرض.'
                '${expired.isEmpty ? '' : ' وخلص عرض ${_arabicDigits(expired.length)} قبلك من غير رد.'}',
    );
  }

  /// Sweeps expired offers/holds and promotes the next in line.
  /// The host calls this when seats free up outside the queue.
  SukoonAdjacentWaitlistResultV35 sweep({DateTime? at}) {
    final DateTime when = at ?? _clock();
    final List<SukoonAdjacentWaitlistEntryV35> expired = _expireOffers(when);
    final List<SukoonAdjacentSeatOfferV35> promoted = _promote(when);
    return SukoonAdjacentWaitlistResultV35(
      success: true,
      promotedOffers: promoted,
      reasonAr:
          'اتكنس انتظار المتجاور: خلص ${_arabicDigits(expired.length)} '
          'عرض من غير رد، واتعرضت بلوكات متجاورة على '
          '${_arabicDigits(promoted.length)} من اللي مستنيين '
          'بالترتيب العادل. اللي لسه مستني '
          '${_arabicDigits(waitingEntries.length)}.',
    );
  }

  /// Accepts a live offer: confirms the sale of its held block
  /// at the locked offered total, even if prices moved since.
  /// An expired offer refuses, releases, and promotes next.
  SukoonAdjacentWaitlistResultV35 accept(String entryId, {DateTime? at}) {
    final DateTime when = at ?? _clock();
    final SukoonAdjacentWaitlistEntryV35? entry = entryById(entryId);
    if (entry == null) {
      return _refuse('مفيش دور انتظار برقم «$entryId» أصلًا.');
    }
    final bool wasOffered =
        entry.status == SukoonWaitlistEntryStatusV34.offered;
    final List<SukoonAdjacentWaitlistEntryV35> expired = _expireOffers(when);
    if (wasOffered && expired.contains(entry)) {
      final List<SukoonAdjacentSeatOfferV35> promoted = _promote(when);
      return SukoonAdjacentWaitlistResultV35(
        success: false,
        entry: entry,
        promotedOffers: promoted,
        reasonAr:
            'العرض خلص قبل ما تقبل، فالبلوك المتجاور رجع وراح '
            'للي بعدك في الترتيب — ادخل القائمة تاني لو لسه عايز.',
      );
    }
    final SukoonAdjacentSeatOfferV35? offer = entry.offer;
    if (entry.status != SukoonWaitlistEntryStatusV34.offered || offer == null) {
      return _refuse(
        'الدور ده ${entry.status.labelAr} — القبول على عرض حي بس.',
      );
    }
    final SukoonSeatActionResultV33 sale = seatMap.confirmSale(
      offer.seatPairs,
      holderId: entry.holderId,
      at: when,
    );
    if (!sale.success) {
      return SukoonAdjacentWaitlistResultV35(
        success: false,
        entry: entry,
        offer: offer,
        reasonAr: 'الشرا ما تمش: ${sale.reasonAr}',
      );
    }
    entry.status = SukoonWaitlistEntryStatusV34.accepted;
    entry.offer = null;
    return SukoonAdjacentWaitlistResultV35(
      success: true,
      entry: entry,
      offer: offer,
      reasonAr:
          'قبلت العرض واتباعت لك المقاعد المتجاورة '
          '${offer.seatsLabelAr} بإجمالي مقفول '
          '${offer.totalLabelAr} بالظبط — حتى لو السعر اتحرك '
          'بعد العرض، انت دفعت اللي اتعرض عليك.',
    );
  }

  /// Declines a live offer (or leaves while waiting): releases
  /// any held block and promotes the next in line.
  SukoonAdjacentWaitlistResultV35 decline(String entryId, {DateTime? at}) =>
      _leave(entryId, SukoonWaitlistEntryStatusV34.declined, at: at);

  /// Cancels waiting/offered entry; same release + promotion.
  SukoonAdjacentWaitlistResultV35 cancel(String entryId, {DateTime? at}) =>
      _leave(entryId, SukoonWaitlistEntryStatusV34.cancelled, at: at);

  SukoonAdjacentWaitlistResultV35 _leave(
    String entryId,
    SukoonWaitlistEntryStatusV34 endStatus, {
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final SukoonAdjacentWaitlistEntryV35? entry = entryById(entryId);
    if (entry == null) {
      return _refuse('مفيش دور انتظار برقم «$entryId» أصلًا.');
    }
    _expireOffers(when);
    if (!entry.isActive) {
      return _refuse(
        'الدور ده ${entry.status.labelAr} أصلًا — مفيش حاجة تتلغي.',
      );
    }
    final SukoonAdjacentSeatOfferV35? offer = entry.offer;
    if (offer != null) {
      seatMap.release(offer.seatPairs, holderId: entry.holderId, at: when);
    }
    entry.status = endStatus;
    entry.offer = null;
    final List<SukoonAdjacentSeatOfferV35> promoted = _promote(when);
    return SukoonAdjacentWaitlistResultV35(
      success: true,
      entry: entry,
      promotedOffers: promoted,
      reasonAr:
          '${endStatus == SukoonWaitlistEntryStatusV34.declined ? 'رفضت العرض' : 'لغيت الانتظار'}'
          '${offer == null ? '' : ' والبلوك ${offer.seatsLabelAr} رجع متاح'}'
          '${promoted.isEmpty ? '.' : ' وراح للي بعدك في الترتيب (${_arabicDigits(promoted.length)} عرض جديد).'}',
    );
  }

  String get summaryAr =>
      'انتظار مقاعد متجاورة «${seatMap.roomLabelAr}»: '
      '${_arabicDigits(waitingEntries.length)} مستني، '
      '${_arabicDigits(activeEntries.length - waitingEntries.length)} '
      'معروض عليه بلوك، والعرض بيقعد '
      '${_arabicDigits(offerMinutes)} دقيقة بسعر مقفول. '
      'الترتيب بالأقدمية، والعرض للأقدم اللي بلوك متجاور '
      'يناسبه — المتفرق ما يتحسبش.';

  List<String> get copyLines => <String>[
    'انتظار مقاعد متجاورة — ${seatMap.roomLabelAr}',
    summaryAr,
    pricing.summaryAr,
    for (final SukoonAdjacentWaitlistEntryV35 e in activeEntries)
      '${e.holderId}: ${e.status.labelAr} — مجموعة '
          '${_arabicDigits(e.partySize)} عايزة تقعد جنب بعض',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV35(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV35Version,
    'roomId': seatMap.roomId,
    'offerMinutes': offerMinutes,
    'summaryAr': summaryAr,
    'entries': entries
        .map((SukoonAdjacentWaitlistEntryV35 e) => e.toJson())
        .toList(),
  };

  String exportJson() => jsonEncode(toJson());

  /// Sample queue through the real actions (labelled sample data
  /// in the demo): demo pricing, one party of three waiting for
  /// the front zone, one of two for anywhere.
  factory SukoonAdjacentSeatWaitlistV35.demo() {
    final DateTime now = DateTime(2026, 12, 26, 18);
    final SukoonAdjacentSeatWaitlistV35 queue = SukoonAdjacentSeatWaitlistV35(
      pricing: SukoonDynamicSeatPricingV35.demo(),
      clock: () => now,
    );
    queue.join(
      entryId: 'demo-adjacent-1',
      holderId: 'demo-family',
      partySize: 3,
      zoneId: 'front',
      allowWhenAvailable: true,
      at: now,
    );
    queue.join(
      entryId: 'demo-adjacent-2',
      holderId: 'demo-pair',
      partySize: 2,
      allowWhenAvailable: true,
      at: now.add(const Duration(minutes: 1)),
    );
    return queue;
  }
}

// ===========================================================================
// Ledger cards
// ===========================================================================

/// The week voice + island plan as a ledger panel: prediction
/// label first, then each morning's pill/voice times and voice
/// disposition. Apply is the user's word, wired by the host.
class SukoonMorningVoiceIslandCardV35 extends StatelessWidget {
  const SukoonMorningVoiceIslandCardV35({
    super.key,
    required this.plan,
    this.onApply,
    this.onKeepUnapplied,
  });

  final SukoonMorningVoiceIslandPlanV35 plan;
  final VoidCallback? onApply;
  final VoidCallback? onKeepUnapplied;

  @override
  Widget build(BuildContext context) {
    final SukoonMorningVoiceIslandPlanV35 p = plan;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'خطة صوت وجزيرة من محاكاة الأسبوع',
            titleAr: p.applied
                ? 'الخطة متطبقة — ${p.channelLabelAr}'
                : 'خطة متوقعة — ${p.channelLabelAr}',
            noteAr: '${p.predictionLabelAr}. ${p.explanationAr}',
          ),
          _Meter(
            fraction: p.days.isEmpty
                ? 0
                : (p.voiceScheduledDays + p.voiceDeferredDays) / p.days.length,
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < p.days.length; i++)
            _LedgerRow(
              index: '٠${_arabicDigits(p.days[i].dayIndex)}',
              label:
                  'اليوم ${_arabicDigits(p.days[i].dayIndex)} (توقع) — '
                  'ملخص ${p.days[i].summaryLabelAr}',
              value: 'صوت ${p.days[i].voiceLabelAr}',
              note:
                  'جزيرة ${p.days[i].islandLabelAr} — '
                  '${p.days[i].voiceDisposition.labelAr}'
                  '${p.days[i].urgentCount > 0 ? ' — وفيه ${_arabicDigits(p.days[i].urgentCount)} عاجل فورًا' : ''}',
              last: i == p.days.length - 1,
            ),
          _LedgerRow(
            index: 'هدوء',
            label: 'ساعات الهدوء',
            value: p.quietHours.labelAr,
            note: 'الصوت ما بيتكلمش جواها — يتأجل أو يتلغي ويتقال',
            last: onApply == null && onKeepUnapplied == null,
          ),
          if (onApply != null || onKeepUnapplied != null)
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApply != null && !p.applied)
                  _TextAction(labelAr: 'طبّق الخطة', onTap: onApply!),
                if (onKeepUnapplied != null)
                  _TextAction(
                    labelAr: 'خليها توقع بس',
                    onTap: onKeepUnapplied!,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Auto-aligned karaoke as a ledger panel: measured/estimated
/// counts first, then each line's report and refused onsets.
class SukoonAutoAlignedKaraokeCardV35 extends StatelessWidget {
  const SukoonAutoAlignedKaraokeCardV35({
    super.key,
    required this.result,
    this.onExportDaw,
  });

  final SukoonAutoAlignedKaraokeV35 result;
  final VoidCallback? onExportDaw;

  @override
  Widget build(BuildContext context) {
    final SukoonAutoAlignedKaraokeV35 r = result;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'كاراوكي بمحاذاة من بدايات صوت — ${r.titleAr}',
            titleAr:
                '${_arabicDigits(r.measuredWordCount)} كلمة مقاسة من '
                '${_arabicDigits(r.words.length)}',
            noteAr: r.explanationAr,
          ),
          _Meter(
            fraction: r.words.isEmpty
                ? 0
                : r.measuredWordCount / r.words.length,
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < r.lineReports.length; i++)
            _LedgerRow(
              index: _arabicDigits(i + 1).padLeft(2, '٠'),
              label: r.lineReports[i].text,
              value:
                  '${_arabicDigits(r.lineReports[i].measuredCount)} مقاسة / '
                  '${_arabicDigits(r.lineReports[i].estimatedCount)} تقدير',
              note:
                  'ثقة متوسطة '
                  '${_percentLabel(r.lineReports[i].meanConfidencePermille)} '
                  '(حساب معلن، مش احتمال)',
              last: i == r.lineReports.length - 1 && r.rejectedOnsets.isEmpty,
            ),
          if (r.rejectedOnsets.isNotEmpty)
            _LedgerRow(
              index: 'رفض',
              label: 'بدايات صوت اترفضت',
              value: '${_arabicDigits(r.rejectedOnsets.length)} بداية',
              note: r.rejectedOnsets.first.explanationAr,
              last: onExportDaw == null,
            ),
          if (onExportDaw != null)
            _TextAction(labelAr: 'صدّر علامات الكلمات', onTap: onExportDaw!),
        ],
      ),
    );
  }
}

/// Dynamic prices + adjacent waitlist as one ledger panel: each
/// zone's current price against its published bounds, the last
/// reprice's reason, and the queue's state.
class SukoonDynamicSeatPricingCardV35 extends StatelessWidget {
  const SukoonDynamicSeatPricingCardV35({
    super.key,
    required this.pricing,
    this.waitlist,
    this.onJoinWaitlist,
  });

  final SukoonDynamicSeatPricingV35 pricing;
  final SukoonAdjacentSeatWaitlistV35? waitlist;
  final VoidCallback? onJoinWaitlist;

  @override
  Widget build(BuildContext context) {
    final SukoonDynamicSeatPricingV35 p = pricing;
    final SukoonAdjacentSeatWaitlistV35? queue = waitlist;
    final List<SukoonSeatPriceZoneV34> zones = p.zonePlan.zones;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'أسعار متحركة بحدود معلنة',
            titleAr: p.seatMap.roomLabelAr,
            noteAr: p.summaryAr,
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < zones.length; i++)
            _LedgerRow(
              index: _arabicDigits(i + 1).padLeft(2, '٠'),
              label: zones[i].labelAr,
              value: sukoonPiastresLabelArV33(
                p.currentPricePiastres(zones[i].id) ?? zones[i].pricePiastres,
              ),
              note: p.boundsFor(zones[i].id) == null
                  ? 'ثابتة — مالهاش حدود معلنة فما بتتحركش'
                  : 'حدودها ${p.boundsFor(zones[i].id)!.labelAr} — '
                        'إشغال ${_percentLabel(p.occupancyPermilleFor(zones[i].id))}، '
                        'وما تعدّيش الحد الأقصى أبدًا',
              last: i == zones.length - 1 && queue == null,
            ),
          if (queue != null)
            _LedgerRow(
              index: 'جنب',
              label: 'انتظار مقاعد متجاورة',
              value: '${_arabicDigits(queue.waitingEntries.length)} مستني',
              note: queue.summaryAr,
              last: onJoinWaitlist == null,
            ),
          if (onJoinWaitlist != null)
            _TextAction(
              labelAr: 'ادخل انتظار المتجاور',
              onTap: onJoinWaitlist!,
            ),
        ],
      ),
    );
  }
}
