// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v34 (smart) — the learned morning cap is tied to the
/// summary's actual time and can be rehearsed for a week before
/// anything is applied, karaoke accepts the host's measured word
/// timing (and says when it fell back to an estimate), the DAW
/// export links the host's real audio files by reference, and the
/// seat room gains price zones, a fair waitlist for sold-out
/// rooms, and batch entry scanning at the door.
///
/// Three linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no camera, no recording, no socket, no
/// network, no timers, no file-system reads — every clock is
/// injected or passed in, so results are deterministic and
/// testable):
///
///  * [SukoonMorningCapLinkerV34] — v33 learned a personal cap
///    from reactions. This links that cap to the summary's
///    *actual* scheduled time: the effective cap is the learned
///    cap held to the room left before ١١:٠٠ from that real time,
///    so a later summary honestly gets less delay room.
///    [SukoonMorningWeekSimulatorV34] rehearses seven mornings of
///    assumed reactions against that actual time and forecasts
///    how the cap would move. A simulation applies nothing: it
///    mutates no observation, schedules nothing, and every day it
///    returns is labelled a forecast. Urgent items deliver
///    immediately in the plan and in every simulated morning,
///    always, and no landing the cap controls passes ١١:٠٠.
///  * [SukoonMeasuredKaraokeBuilderV34] — v33 distributed word
///    timing inside a line and labelled it estimated. This takes
///    the host's measured word timing per line, validates it
///    (count, text, finite, inside the line, strictly monotonic
///    and non-overlapping, monotonic across lines too), and only
///    then calls it measured. A line that fails any check keeps
///    the estimated timing, labelled as a fallback with the
///    Arabic reason — a bad measurement never silently becomes
///    truth. [SukoonDawAudioLinkerV34] links host audio file
///    references to a v33 DAW project: JSON, Reaper-style `.rpp`
///    and generic text, deterministic byte-for-byte. An item is
///    exported only for a track with a linked host file and a
///    known length; no file is invented, and a reference is not
///    proof the file exists — existence is the host's to check,
///    this library reads no disk.
///  * [SukoonSeatPriceZonePlannerV34] — price zones over the v33
///    seat map (row/seat ranges, exact piastres, first declared
///    zone wins an overlap and the overlap is reported), with
///    per-zone counts, sold-out state and exact quotes.
///    [SukoonSeatWaitlistV34] is the queue for when the room (or
///    a zone) is sold out: fair join order, offers that hold real
///    seats on the map and expire, promotion of the next in line
///    on decline/expiry/cancel, accept confirming the sale.
///    [SukoonBatchEntryScannerV34] judges a batch of door scans
///    through v32's check-in ledger unchanged — duplicates
///    (in-batch or already in), tampered and malformed payloads
///    are rejected with Arabic reasons, and the report is a
///    partial-success report: good tickets in a bad batch still
///    enter, in input order.
///
/// Honest limits, stated where they bite: a week simulation is a
/// forecast from assumed reactions, not a promise about the
/// user. Measured word timing is only as honest as the host's
/// measurement; validation catches shape errors, not a confidently
/// wrong clock. A linked audio path is a reference the host gave,
/// never verified here. Prices stay exact because they are
/// integer piastres; a ticket checksum still detects edits, it is
/// not a signature (see v32).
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
import '../v32/sukoon_smart_v32.dart';
import '../v33/sukoon_smart_v33.dart';

/// Version stamp for v34 smart artifacts.
const String sukoonSmartV34Version = '34.0.0';

// Palette (file-local, mirrors v27–v33 anti-slop tokens) ---------------------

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

/// One-decimal Arabic number: 2.5 → «٢٫٥», 3.0 → «٣».
String _arabicDecimal(double v) {
  final String fixed = v.toStringAsFixed(1);
  final List<String> parts = fixed.split('.');
  final int whole = int.parse(parts[0]);
  if (parts[1] == '0') return _arabicDigits(whole);
  return '${_arabicDigits(whole)}٫${_arabicDigits(int.parse(parts[1]))}';
}

double _round3(double v) => (v * 1000).round() / 1000;

/// Minute-of-day label through v31's Arabic clock.
String _clockLabel(int minuteOfDay) {
  final int m = ((minuteOfDay % 1440) + 1440) % 1440;
  return sukoonArabicClockLabel(m ~/ 60, m % 60);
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

/// Shared audit description for the v34 smart ledgers, same
/// geometry as v28–v33: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — functional glass only where
/// a surface floats over host content — one sage accent (gold
/// seed is a micro-mark), flat nesting, body line-height 1.8,
/// tap targets ≥ 48. Feed it to `SukoonSlopAudit.check`.
SukoonSlopAuditInput sukoonSmartAuditInputV34(List<String> copyLines) =>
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
// 1. Morning cap linked to the actual summary time + week simulation
// ===========================================================================

/// The summary's actual scheduled time, as the host really has it
/// (not a round guess): hour/minute plus where the host read it
/// from, so the cap link below is auditable.
@immutable
class SukoonActualSummaryTimeV34 {
  const SukoonActualSummaryTimeV34({
    required this.hour,
    required this.minute,
    this.sourceLabelAr = 'وقت الملخص الفعلي عند المضيف',
  });

  factory SukoonActualSummaryTimeV34.fromDateTime(
    DateTime at, {
    String sourceLabelAr = 'وقت الملخص الفعلي عند المضيف',
  }) => SukoonActualSummaryTimeV34(
    hour: at.hour,
    minute: at.minute,
    sourceLabelAr: sourceLabelAr,
  );

  final int hour;
  final int minute;
  final String sourceLabelAr;

  /// Minute of day, normalised the same way v33 normalises a base.
  int get minuteOfDay => ((hour % 24) + 24) % 24 * 60 + minute.clamp(0, 59);

  String get labelAr => _clockLabel(minuteOfDay);

  Map<String, Object?> toJson() => <String, Object?>{
    'hour': hour,
    'minute': minute,
    'minuteOfDay': minuteOfDay,
    'sourceLabelAr': sourceLabelAr,
  };

  factory SukoonActualSummaryTimeV34.fromJson(Map<String, Object?> json) =>
      SukoonActualSummaryTimeV34(
        hour: (json['hour']! as num).toInt(),
        minute: (json['minute']! as num).toInt(),
        sourceLabelAr:
            json['sourceLabelAr'] as String? ?? 'وقت الملخص الفعلي عند المضيف',
      );
}

/// A learned cap held against the actual summary time: what delay
/// room really exists this morning, what delay may actually be
/// used, and where the summary lands.
///
/// Invariants: [effectiveDelayMinutes] never exceeds the learned
/// cap, the hard cap, or the room before
/// [SukoonMorningCapSuggestionV33.latestMinuteOfDay] (١١:٠٠ by
/// default), so when the actual time itself is not already past
/// that limit, [landingMinuteOfDay] never passes it. When the
/// host's actual time already sits past the limit, the delay is
/// zero and [summaryAlreadyPastLatest] says so — the plan adds
/// nothing and does not pretend it can move the host's time
/// earlier. Urgent items ignore all of this and deliver
/// immediately, always (see [decideDelivery]).
@immutable
class SukoonLinkedMorningCapPlanV34 {
  const SukoonLinkedMorningCapPlanV34({
    required this.suggestion,
    required this.actualSummaryTime,
    required this.requestedDelayMinutes,
    required this.effectiveCapMinutes,
    required this.effectiveDelayMinutes,
    required this.roomBeforeLatestMinutes,
    required this.cappedByLearnedCap,
    required this.cappedByLatest,
    required this.summaryAlreadyPastLatest,
    required this.explanationAr,
  });

  final SukoonMorningCapSuggestionV33 suggestion;
  final SukoonActualSummaryTimeV34 actualSummaryTime;

  /// Delay the morning wanted (e.g. from sleep debt), before caps.
  final int requestedDelayMinutes;

  /// The cap that actually binds at the actual summary time:
  /// learned cap ∩ hard cap ∩ room before ١١:٠٠.
  final int effectiveCapMinutes;

  /// Delay that may actually be used: requested ∩ effective cap.
  final int effectiveDelayMinutes;

  /// Minutes between the actual summary time and ١١:٠٠ (0 when the
  /// actual time is at or past it).
  final int roomBeforeLatestMinutes;

  /// True when the learned/hard cap held the delay back.
  final bool cappedByLearnedCap;

  /// True when the ١١:٠٠ room held the delay back.
  final bool cappedByLatest;

  /// True when the host's actual time is already past ١١:٠٠; the
  /// plan then delays by zero and says so instead of hiding it.
  final bool summaryAlreadyPastLatest;
  final String explanationAr;

  int get actualMinuteOfDay => actualSummaryTime.minuteOfDay;
  int get landingMinuteOfDay => actualMinuteOfDay + effectiveDelayMinutes;
  String get landingLabelAr => _clockLabel(landingMinuteOfDay);
  int get latestMinuteOfDay => suggestion.latestMinuteOfDay;

  /// Delivery decision for one item under this linked plan. The
  /// urgent branch reads no cap, no room and no clock: urgent
  /// delivers immediately, unconditionally.
  SukoonMorningDeliveryDecisionV33 decideDelivery({required bool urgent}) {
    if (urgent) {
      return const SukoonMorningDeliveryDecisionV33(
        urgent: true,
        deliverImmediately: true,
        summaryMinuteOfDay: null,
        reasonAr:
            'ده عاجل، فبيوصلك فورًا — حد التأخير المرتبط بوقت '
            'الملخص الفعلي وساعات الهدوء ما بيأخروش العاجل أبدًا.',
      );
    }
    return SukoonMorningDeliveryDecisionV33(
      urgent: false,
      deliverImmediately: false,
      summaryMinuteOfDay: landingMinuteOfDay,
      reasonAr:
          'ده مش عاجل، فهيوصلك مع ملخص الصبح الساعة '
          '$landingLabelAr — التأخير على الملخص بس، والعاجل '
          'بيوصلك فورًا.',
    );
  }

  List<String> get copyLines => <String>[
    'حد التأخير ووقت الملخص الفعلي',
    'الملخص فعليًا ${actualSummaryTime.labelAr} '
        '(${actualSummaryTime.sourceLabelAr})',
    'الحد الفعلي: ${_arabicDigits(effectiveCapMinutes)} دقيقة',
    'التأخير المستخدم: ${_arabicDigits(effectiveDelayMinutes)} دقيقة',
    'الوصول: $landingLabelAr',
    explanationAr,
    'الملخص ما يوصلش بعد ${_clockLabel(latestMinuteOfDay)} '
        'بسبب التأخير',
    'العاجل بيوصلك فورًا مهما كان الحد',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'suggestion': suggestion.toJson(),
    'actualSummaryTime': actualSummaryTime.toJson(),
    'requestedDelayMinutes': requestedDelayMinutes,
    'effectiveCapMinutes': effectiveCapMinutes,
    'effectiveDelayMinutes': effectiveDelayMinutes,
    'landingMinuteOfDay': landingMinuteOfDay,
    'roomBeforeLatestMinutes': roomBeforeLatestMinutes,
    'cappedByLearnedCap': cappedByLearnedCap,
    'cappedByLatest': cappedByLatest,
    'summaryAlreadyPastLatest': summaryAlreadyPastLatest,
    'explanationAr': explanationAr,
  };

  factory SukoonLinkedMorningCapPlanV34.fromJson(Map<String, Object?> json) =>
      SukoonLinkedMorningCapPlanV34(
        suggestion: SukoonMorningCapSuggestionV33.fromJson(
          json['suggestion']! as Map<String, Object?>,
        ),
        actualSummaryTime: SukoonActualSummaryTimeV34.fromJson(
          json['actualSummaryTime']! as Map<String, Object?>,
        ),
        requestedDelayMinutes: (json['requestedDelayMinutes']! as num).toInt(),
        effectiveCapMinutes: (json['effectiveCapMinutes']! as num).toInt(),
        effectiveDelayMinutes: (json['effectiveDelayMinutes']! as num).toInt(),
        roomBeforeLatestMinutes: (json['roomBeforeLatestMinutes']! as num)
            .toInt(),
        cappedByLearnedCap: json['cappedByLearnedCap']! as bool,
        cappedByLatest: json['cappedByLatest']! as bool,
        summaryAlreadyPastLatest: json['summaryAlreadyPastLatest']! as bool,
        explanationAr: json['explanationAr']! as String,
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample plan through the real linker (labelled sample data in
  /// the demo): v33's demo cap against a ٠٧:٤٥ actual summary.
  factory SukoonLinkedMorningCapPlanV34.demo() =>
      const SukoonMorningCapLinkerV34().linkSuggestion(
        suggestion: SukoonMorningCapSuggestionV33.demo(),
        actualSummaryTime: const SukoonActualSummaryTimeV34(
          hour: 7,
          minute: 45,
          sourceLabelAr: 'بيانات تجريبية للعرض',
        ),
        requestedDelayMinutes: 40,
      );
}

/// Links a v33 learned cap to the actual summary time. The link
/// only ever tightens: a summary that actually lands late leaves
/// less room before ١١:٠٠, and the effective cap says exactly how
/// much. This suggests a plan; the host applies it (or not).
class SukoonMorningCapLinkerV34 {
  const SukoonMorningCapLinkerV34({
    this.learner = const SukoonMorningDelayLearnerV33(),
  });

  final SukoonMorningDelayLearnerV33 learner;

  /// Learn from [observations] with the actual time as the base,
  /// then link. Equivalent to learning blind and linking after —
  /// the actual time is in the suggestion from the start.
  SukoonLinkedMorningCapPlanV34 link({
    required List<SukoonMorningDelayObservationV33> observations,
    required DateTime now,
    required SukoonActualSummaryTimeV34 actualSummaryTime,
    required int requestedDelayMinutes,
    int? currentCapMinutes,
  }) {
    final SukoonMorningCapSuggestionV33 suggestion = learner.suggest(
      observations: observations,
      now: now,
      baseHour: actualSummaryTime.hour,
      baseMinute: actualSummaryTime.minute,
      currentCapMinutes: currentCapMinutes,
    );
    return linkSuggestion(
      suggestion: suggestion,
      actualSummaryTime: actualSummaryTime,
      requestedDelayMinutes: requestedDelayMinutes,
    );
  }

  /// Link an already-learned [suggestion] (perhaps learned
  /// without a base, or against an older summary time) to the
  /// actual time now. The effective cap is recomputed from the
  /// real time, never trusted from the suggestion's old base.
  SukoonLinkedMorningCapPlanV34 linkSuggestion({
    required SukoonMorningCapSuggestionV33 suggestion,
    required SukoonActualSummaryTimeV34 actualSummaryTime,
    required int requestedDelayMinutes,
  }) {
    final int actual = actualSummaryTime.minuteOfDay;
    final int latest = suggestion.latestMinuteOfDay;
    final int room = math.max(0, latest - actual);
    final int learnedCap = math.min(
      math.max(0, suggestion.suggestedCapMinutes),
      math.max(0, suggestion.hardCapMinutes),
    );
    final int effectiveCap = math.min(learnedCap, room);
    final int requested = math.max(0, requestedDelayMinutes);
    final int effectiveDelay = math.min(requested, effectiveCap);
    final bool pastLatest = actual > latest;
    // When the suggestion was learned against this same actual
    // time, learnedCap already equals the room; the ١١:٠٠ limit
    // is still the binding one, so ties go to cappedByLatest.
    final bool cappedByCap = requested > learnedCap && learnedCap < room;
    final bool cappedByLatest = requested > room && room <= learnedCap;

    final StringBuffer why = StringBuffer()
      ..write(
        'الملخص فعليًا ${actualSummaryTime.labelAr} '
        '(${actualSummaryTime.sourceLabelAr})، والحد المتعلّم '
        '${_arabicDigits(suggestion.suggestedCapMinutes)} دقيقة '
        'بثقة ${_arabicDigits((suggestion.confidencePermille / 10).round())}٪. '
        'المسافة من الوقت الفعلي لآخر حد '
        '(${_clockLabel(latest)}) هي ${_arabicDigits(room)} '
        'دقيقة، فالحد الفعلي اللي يربط التأخير هو '
        '${_arabicDigits(effectiveCap)} دقيقة. ',
      );
    if (pastLatest) {
      why.write(
        'وقت الملخص الفعلي نفسه بعد آخر حد أصلًا، فالتأخير صفر — '
        'مش هنزود عليه، ومش هنمثل إننا نقدر نقدّم وقتك. '
        'غيّر وقت الملخص نفسه لو عايزه قبل ${_clockLabel(latest)}. ',
      );
    } else if (effectiveDelay == requested) {
      why.write(
        'التأخير المطلوب ${_arabicDigits(requested)} دقيقة '
        'داخل الحد، فالملخص يوصل '
        '${_clockLabel(actual + effectiveDelay)}. ',
      );
    } else if (cappedByLatest) {
      why.write(
        'التأخير المطلوب ${_arabicDigits(requested)} دقيقة '
        'كان هيعدّي بالملخص بعد ${_clockLabel(latest)}، '
        'فوقفنا التأخير عند ${_arabicDigits(effectiveDelay)} '
        'دقيقة والوصول ${_clockLabel(actual + effectiveDelay)} '
        'بالظبط. ',
      );
    } else {
      why.write(
        'التأخير المطلوب ${_arabicDigits(requested)} دقيقة '
        'أكبر من حدك الشخصي، فوقفنا عند '
        '${_arabicDigits(effectiveDelay)} دقيقة والوصول '
        '${_clockLabel(actual + effectiveDelay)}. ',
      );
    }
    why.write('والعاجل بيوصلك فورًا مهما كان الحد — التأخير على الملخص بس.');

    return SukoonLinkedMorningCapPlanV34(
      suggestion: suggestion,
      actualSummaryTime: actualSummaryTime,
      requestedDelayMinutes: requested,
      effectiveCapMinutes: effectiveCap,
      effectiveDelayMinutes: effectiveDelay,
      roomBeforeLatestMinutes: room,
      cappedByLearnedCap: cappedByCap,
      cappedByLatest: cappedByLatest,
      summaryAlreadyPastLatest: pastLatest,
      explanationAr: why.toString(),
    );
  }
}

/// One assumed morning in a week simulation: the delay that
/// morning would want, how the user is assumed to react to the
/// delay actually used, and how many urgent items that morning
/// carries (all immediate, in simulation as in life). The actual
/// summary time may move per day; null keeps the week's time.
@immutable
class SukoonMorningWeekScenarioDayV34 {
  const SukoonMorningWeekScenarioDayV34({
    required this.assumedReaction,
    required this.requestedDelayMinutes,
    this.actualSummaryTime,
    this.urgentCount = 0,
    this.labelAr,
  });

  final SukoonMorningDelayReactionV33 assumedReaction;
  final int requestedDelayMinutes;
  final SukoonActualSummaryTimeV34? actualSummaryTime;
  final int urgentCount;
  final String? labelAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'assumedReaction': assumedReaction.name,
    'requestedDelayMinutes': requestedDelayMinutes,
    'actualSummaryTime': actualSummaryTime?.toJson(),
    'urgentCount': urgentCount,
    'labelAr': labelAr,
  };
}

/// One forecast morning. [isForecast] is always true and
/// [explanationAr] says so in Arabic: this day has not happened,
/// its reaction is assumed, and nothing was applied.
@immutable
class SukoonMorningWeekSimDayV34 {
  const SukoonMorningWeekSimDayV34({
    required this.dayIndex,
    required this.date,
    required this.actualSummaryTime,
    required this.capBeforeMinutes,
    required this.requestedDelayMinutes,
    required this.effectiveDelayMinutes,
    required this.landingMinuteOfDay,
    required this.assumedReaction,
    required this.capAfterMinutes,
    required this.confidenceAfterPermille,
    required this.urgentCount,
    required this.summaryAlreadyPastLatest,
    required this.explanationAr,
  });

  /// 1..7 within the simulated week.
  final int dayIndex;

  /// The morning's date (actual summary time on that date).
  final DateTime date;
  final SukoonActualSummaryTimeV34 actualSummaryTime;

  /// Learned cap in force that morning, from real observations
  /// plus the simulated mornings before it.
  final int capBeforeMinutes;
  final int requestedDelayMinutes;

  /// Delay the cap would allow that morning (never past ١١:٠٠
  /// from the actual time, unless that time is already past it).
  final int effectiveDelayMinutes;
  final int landingMinuteOfDay;
  final SukoonMorningDelayReactionV33 assumedReaction;

  /// Cap the learner would suggest after this assumed reaction.
  final int capAfterMinutes;
  final int confidenceAfterPermille;

  /// Urgent items assumed that morning; every one immediate.
  final int urgentCount;
  final bool summaryAlreadyPastLatest;
  final String explanationAr;

  bool get isForecast => true;
  bool get urgentDeliverImmediately => true;
  String get landingLabelAr => _clockLabel(landingMinuteOfDay);
  int get capChangeMinutes => capAfterMinutes - capBeforeMinutes;

  Map<String, Object?> toJson() => <String, Object?>{
    'dayIndex': dayIndex,
    'date': date.toIso8601String(),
    'isForecast': isForecast,
    'actualSummaryTime': actualSummaryTime.toJson(),
    'capBeforeMinutes': capBeforeMinutes,
    'requestedDelayMinutes': requestedDelayMinutes,
    'effectiveDelayMinutes': effectiveDelayMinutes,
    'landingMinuteOfDay': landingMinuteOfDay,
    'assumedReaction': assumedReaction.name,
    'capAfterMinutes': capAfterMinutes,
    'confidenceAfterPermille': confidenceAfterPermille,
    'urgentCount': urgentCount,
    'urgentDeliverImmediately': urgentDeliverImmediately,
    'summaryAlreadyPastLatest': summaryAlreadyPastLatest,
    'explanationAr': explanationAr,
  };
}

/// A week of forecast mornings. [applied] is always false: the
/// simulation changed no cap, recorded no observation and
/// scheduled nothing — it is a rehearsal the host may show, then
/// discard. [forecastLabelAr] is the label to show with it.
@immutable
class SukoonMorningWeekSimulationV34 {
  const SukoonMorningWeekSimulationV34({
    required this.days,
    required this.startingCapMinutes,
    required this.endingCapMinutes,
    required this.realObservationsCounted,
    required this.explanationAr,
  });

  final List<SukoonMorningWeekSimDayV34> days;
  final int startingCapMinutes;
  final int endingCapMinutes;

  /// Real observations the forecast started from (unchanged).
  final int realObservationsCounted;
  final String explanationAr;

  bool get applied => false;
  bool get isForecast => true;
  String get forecastLabelAr =>
      'محاكاة وتوقع — ما اتطبقش حاجة، وردود الفعل مفترضة';
  int get totalUrgentImmediate =>
      days.fold(0, (int s, SukoonMorningWeekSimDayV34 d) => s + d.urgentCount);
  int get capChangeMinutes => endingCapMinutes - startingCapMinutes;

  List<String> get copyLines => <String>[
    'محاكاة أسبوع لحد تأخير الصبح',
    forecastLabelAr,
    explanationAr,
    for (final SukoonMorningWeekSimDayV34 d in days)
      'اليوم ${_arabicDigits(d.dayIndex)}: حد '
          '${_arabicDigits(d.capBeforeMinutes)} ← '
          '${_arabicDigits(d.capAfterMinutes)} دقيقة، الوصول '
          '${d.landingLabelAr} (توقع)',
    'العاجل بيوصلك فورًا في كل يوم من المحاكاة',
    'الملخص ما يوصلش بعد ١١:٠٠ بسبب التأخير',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'applied': applied,
    'isForecast': isForecast,
    'forecastLabelAr': forecastLabelAr,
    'startingCapMinutes': startingCapMinutes,
    'endingCapMinutes': endingCapMinutes,
    'realObservationsCounted': realObservationsCounted,
    'totalUrgentImmediate': totalUrgentImmediate,
    'explanationAr': explanationAr,
    'days': days.map((SukoonMorningWeekSimDayV34 d) => d.toJson()).toList(),
  };

  String exportJson() => jsonEncode(toJson());

  /// Sample simulation through the real simulator (labelled
  /// sample data in the demo): a week of keeps, then complaints.
  factory SukoonMorningWeekSimulationV34.demo() =>
      const SukoonMorningWeekSimulatorV34().simulateWeek(
        observations: <SukoonMorningDelayObservationV33>[
          for (int i = 1; i <= 4; i++)
            SukoonMorningDelayObservationV33(
              at: DateTime(2026, 12, 26 - i, 8),
              delayMinutes: 30,
              reaction: SukoonMorningDelayReactionV33.kept,
            ),
        ],
        firstMorning: DateTime(2026, 12, 27),
        actualSummaryTime: const SukoonActualSummaryTimeV34(
          hour: 7,
          minute: 45,
          sourceLabelAr: 'بيانات تجريبية للعرض',
        ),
        scenario: const <SukoonMorningWeekScenarioDayV34>[
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.kept,
            requestedDelayMinutes: 30,
            urgentCount: 1,
          ),
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.kept,
            requestedDelayMinutes: 30,
          ),
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.openedEarly,
            requestedDelayMinutes: 35,
          ),
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.complained,
            requestedDelayMinutes: 40,
            urgentCount: 2,
          ),
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.undone,
            requestedDelayMinutes: 30,
          ),
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.kept,
            requestedDelayMinutes: 20,
          ),
          SukoonMorningWeekScenarioDayV34(
            assumedReaction: SukoonMorningDelayReactionV33.kept,
            requestedDelayMinutes: 20,
          ),
        ],
      );
}

/// Rehearses a week of reaction-based cap adjustment against the
/// actual summary time, without applying anything.
///
/// Rule (stated, inspectable): each simulated morning, the cap is
/// re-learned by the v33 learner from the real observations plus
/// the simulated mornings so far (recency decay included, so the
/// forecast ages evidence exactly as real mornings would), linked
/// to that day's actual summary time, and the requested delay is
/// held to it and to the room before ١١:٠٠. The assumed reaction
/// is then recorded against the delay that would have been used —
/// in the simulation's private copy only. The caller's
/// observation list is never mutated, no cap is stored, nothing
/// is scheduled: [SukoonMorningWeekSimulationV34.applied] is
/// false and every day is labelled a forecast.
class SukoonMorningWeekSimulatorV34 {
  const SukoonMorningWeekSimulatorV34({
    this.learner = const SukoonMorningDelayLearnerV33(),
  });

  final SukoonMorningDelayLearnerV33 learner;

  SukoonMorningWeekSimulationV34 simulateWeek({
    required List<SukoonMorningDelayObservationV33> observations,
    required DateTime firstMorning,
    required SukoonActualSummaryTimeV34 actualSummaryTime,
    required List<SukoonMorningWeekScenarioDayV34> scenario,
    int? currentCapMinutes,
  }) {
    if (scenario.length != 7) {
      throw ArgumentError(
        'محاكاة الأسبوع محتاجة ٧ صباحات مفترضة بالظبط — وصلنا '
        '${_arabicDigits(scenario.length)}. ادّي رد فعل مفترض '
        'وتأخير مطلوب لكل يوم من السبعة.',
      );
    }
    final SukoonMorningCapLinkerV34 linker = SukoonMorningCapLinkerV34(
      learner: learner,
    );
    // Private working copy: simulated mornings land here only.
    final List<SukoonMorningDelayObservationV33> working =
        List<SukoonMorningDelayObservationV33>.of(observations);
    final List<SukoonMorningWeekSimDayV34> days =
        <SukoonMorningWeekSimDayV34>[];
    int? startingCap;
    int realCounted = 0;

    for (int i = 0; i < 7; i++) {
      final SukoonMorningWeekScenarioDayV34 assumed = scenario[i];
      final SukoonActualSummaryTimeV34 actual =
          assumed.actualSummaryTime ?? actualSummaryTime;
      final DateTime date = DateTime(
        firstMorning.year,
        firstMorning.month,
        firstMorning.day + i,
        actual.hour,
        actual.minute,
      );
      final SukoonLinkedMorningCapPlanV34 plan = linker.link(
        observations: working,
        now: date,
        actualSummaryTime: actual,
        requestedDelayMinutes: assumed.requestedDelayMinutes,
        currentCapMinutes: currentCapMinutes,
      );
      startingCap ??= plan.suggestion.suggestedCapMinutes;
      if (i == 0) realCounted = plan.suggestion.observationsCounted;
      final DateTime landingAt = date.add(
        Duration(minutes: plan.effectiveDelayMinutes),
      );
      working.add(
        SukoonMorningDelayObservationV33(
          at: landingAt,
          delayMinutes: plan.effectiveDelayMinutes,
          reaction: assumed.assumedReaction,
          channelLabelAr: 'محاكاة — رد فعل مفترض',
        ),
      );
      final SukoonMorningCapSuggestionV33 after = learner.suggest(
        observations: working,
        now: landingAt,
        baseHour: actual.hour,
        baseMinute: actual.minute,
        currentCapMinutes: currentCapMinutes,
      );
      final int urgent = math.max(0, assumed.urgentCount);
      days.add(
        SukoonMorningWeekSimDayV34(
          dayIndex: i + 1,
          date: date,
          actualSummaryTime: actual,
          capBeforeMinutes: plan.suggestion.suggestedCapMinutes,
          requestedDelayMinutes: plan.requestedDelayMinutes,
          effectiveDelayMinutes: plan.effectiveDelayMinutes,
          landingMinuteOfDay: plan.landingMinuteOfDay,
          assumedReaction: assumed.assumedReaction,
          capAfterMinutes: after.suggestedCapMinutes,
          confidenceAfterPermille: after.confidencePermille,
          urgentCount: urgent,
          summaryAlreadyPastLatest: plan.summaryAlreadyPastLatest,
          explanationAr:
              'توقع محاكاة لليوم ${_arabicDigits(i + 1)}'
              '${assumed.labelAr == null ? '' : ' (${assumed.labelAr})'}: '
              'الملخص فعليًا ${actual.labelAr}، الحد قبل اليوم '
              '${_arabicDigits(plan.suggestion.suggestedCapMinutes)} '
              'دقيقة، فالتأخير المستخدم '
              '${_arabicDigits(plan.effectiveDelayMinutes)} من '
              '${_arabicDigits(plan.requestedDelayMinutes)} مطلوبة '
              'والوصول ${plan.landingLabelAr}'
              '${plan.summaryAlreadyPastLatest ? ' — وقت الملخص نفسه بعد ١١:٠٠ فالتأخير صفر' : '، من غير ما يعدّي ١١:٠٠'}. '
              'لو رد فعلك كان «${assumed.assumedReaction.labelAr}» '
              'فالحد المتوقع بعده '
              '${_arabicDigits(after.suggestedCapMinutes)} دقيقة '
              'بثقة ${_arabicDigits((after.confidencePermille / 10).round())}٪. '
              '${urgent > 0 ? 'وفيه ${_arabicDigits(urgent)} عاجل اليوم ده — بيوصلوا فورًا، المحاكاة ما بتأخرهمش. ' : ''}'
              'ده توقع بس — ما اتطبقش حاجة.',
        ),
      );
    }

    final int start = startingCap ?? 0;
    final int end = days.last.capAfterMinutes;
    return SukoonMorningWeekSimulationV34(
      days: List<SukoonMorningWeekSimDayV34>.unmodifiable(days),
      startingCapMinutes: start,
      endingCapMinutes: end,
      realObservationsCounted: realCounted,
      explanationAr:
          'محاكاة أسبوع كامل على وقت الملخص الفعلي '
          '${actualSummaryTime.labelAr}: بدأنا من '
          '${_arabicDigits(realCounted)} صباح حقيقي مسجل وحد '
          '${_arabicDigits(start)} دقيقة، وبردود الفعل المفترضة '
          'الحد المتوقع آخر الأسبوع ${_arabicDigits(end)} '
          'دقيقة. كل يوم معلّم إنه توقع، وردود الفعل مفترضة من '
          'عندك — المحاكاة ما طبّقتش حاجة، ما سجلتش ملاحظة، '
          'وما جدوّلتش ملخص. العاجل بيوصلك فورًا في كل يوم، '
          'والتأخير ما بيعدّيش بالملخص بعد ١١:٠٠.',
    );
  }
}

// ===========================================================================
// 2. Measured karaoke word timing + DAW export with linked audio files
// ===========================================================================

/// Where one line's word timing came from, honestly labelled.
enum SukoonWordTimingSourceV34 {
  /// Host-measured timing that passed every validation check.
  measured,

  /// Host sent timing for this line but it failed validation, so
  /// the v33 estimated distribution stands, labelled a fallback.
  estimatedFallback,

  /// Host sent no timing for this line; v33's estimate stands.
  estimatedNoData,
}

extension SukoonWordTimingSourceV34X on SukoonWordTimingSourceV34 {
  String get labelAr => switch (this) {
    SukoonWordTimingSourceV34.measured => 'قياس حقيقي من المضيف',
    SukoonWordTimingSourceV34.estimatedFallback =>
      'تقدير احتياطي — القياس ما عدّاش التحقق',
    SukoonWordTimingSourceV34.estimatedNoData => 'تقدير — مفيش قياس للسطر ده',
  };

  bool get isMeasured => this == SukoonWordTimingSourceV34.measured;
}

/// One host-measured word: which line/word it claims to time and
/// its span on the reference timeline. [text] is optional; when
/// given it must match the line's word, or the line falls back.
@immutable
class SukoonMeasuredWordTimingV34 {
  const SukoonMeasuredWordTimingV34({
    required this.lineIndex,
    required this.wordIndex,
    required this.startMs,
    required this.endMs,
    this.text,
    this.sourceLabelAr,
  });

  final int lineIndex;
  final int wordIndex;
  final double startMs;
  final double endMs;
  final String? text;

  /// How the host measured it (forced alignment, manual taps…),
  /// display only — validation judges the numbers, not the claim.
  final String? sourceLabelAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'lineIndex': lineIndex,
    'wordIndex': wordIndex,
    'startMs': _round3(startMs),
    'endMs': _round3(endMs),
    'text': text,
    'sourceLabelAr': sourceLabelAr,
  };

  factory SukoonMeasuredWordTimingV34.fromJson(Map<String, Object?> json) =>
      SukoonMeasuredWordTimingV34(
        lineIndex: (json['lineIndex']! as num).toInt(),
        wordIndex: (json['wordIndex']! as num).toInt(),
        startMs: (json['startMs']! as num).toDouble(),
        endMs: (json['endMs']! as num).toDouble(),
        text: json['text'] as String?,
        sourceLabelAr: json['sourceLabelAr'] as String?,
      );
}

/// The verdict for one line: measured, or estimated with the
/// Arabic reasons the measurement was refused.
@immutable
class SukoonKaraokeLineTimingReportV34 {
  const SukoonKaraokeLineTimingReportV34({
    required this.lineIndex,
    required this.source,
    required this.expectedWordCount,
    required this.measuredWordCount,
    required this.issuesAr,
  });

  final int lineIndex;
  final SukoonWordTimingSourceV34 source;
  final int expectedWordCount;
  final int measuredWordCount;
  final List<String> issuesAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'lineIndex': lineIndex,
    'source': source.name,
    'expectedWordCount': expectedWordCount,
    'measuredWordCount': measuredWordCount,
    'issuesAr': issuesAr,
  };
}

/// A karaoke track after measured timing was applied line by
/// line: the track itself (measured lines carry
/// `wordTimingEstimated: false`, the rest stay estimated), the
/// per-line reports, and every issue in Arabic.
@immutable
class SukoonMeasuredKaraokeResultV34 {
  const SukoonMeasuredKaraokeResultV34({
    required this.track,
    required this.reports,
    required this.issuesAr,
    required this.explanationAr,
  });

  final SukoonKaraokeTrackV33 track;
  final List<SukoonKaraokeLineTimingReportV34> reports;
  final List<String> issuesAr;
  final String explanationAr;

  int get measuredLineCount => reports
      .where(
        (SukoonKaraokeLineTimingReportV34 r) =>
            r.source == SukoonWordTimingSourceV34.measured,
      )
      .length;
  int get estimatedLineCount => reports.length - measuredLineCount;
  bool get allMeasured => reports.isNotEmpty && estimatedLineCount == 0;

  SukoonKaraokeLineTimingReportV34? reportForLine(int lineIndex) {
    for (final SukoonKaraokeLineTimingReportV34 r in reports) {
      if (r.lineIndex == lineIndex) return r;
    }
    return null;
  }

  List<String> get copyLines => <String>[
    'كاراوكي بقياس كلمات — ${track.titleAr}',
    explanationAr,
    for (final SukoonKaraokeLineTimingReportV34 r in reports)
      'سطر ${_arabicDigits(r.lineIndex + 1)}: ${r.source.labelAr}',
    ...issuesAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'measuredLineCount': measuredLineCount,
    'estimatedLineCount': estimatedLineCount,
    'explanationAr': explanationAr,
    'issuesAr': issuesAr,
    'reports': reports
        .map((SukoonKaraokeLineTimingReportV34 r) => r.toJson())
        .toList(),
    'track': track.toJson(),
  };

  String exportJson() => jsonEncode(toJson());

  /// Sample result through the real builder (labelled sample data
  /// in the demo): demo track, first line measured, one line
  /// deliberately non-monotonic so the fallback shows.
  factory SukoonMeasuredKaraokeResultV34.demo() {
    final SukoonKaraokeTrackV33 track = SukoonKaraokeTrackV33.demo();
    final List<SukoonMeasuredWordTimingV34> measured =
        <SukoonMeasuredWordTimingV34>[];
    if (track.lines.isNotEmpty) {
      final SukoonKaraokeLineV33 first = track.lines.first;
      for (int i = 0; i < first.words.length; i++) {
        final SukoonKaraokeWordV33 w = first.words[i];
        measured.add(
          SukoonMeasuredWordTimingV34(
            lineIndex: first.index,
            wordIndex: i,
            text: w.text,
            startMs: w.startMs,
            endMs: w.endMs,
            sourceLabelAr: 'بيانات تجريبية للعرض',
          ),
        );
      }
    }
    if (track.lines.length > 1 && track.lines[1].words.length > 1) {
      final SukoonKaraokeLineV33 second = track.lines[1];
      for (int i = 0; i < second.words.length; i++) {
        final SukoonKaraokeWordV33 w = second.words[i];
        measured.add(
          SukoonMeasuredWordTimingV34(
            lineIndex: second.index,
            wordIndex: i,
            text: w.text,
            // Deliberately backwards: the demo shows the refusal.
            startMs: second.endMs - (w.startMs - second.startMs),
            endMs: second.endMs - (w.startMs - second.startMs) + 100,
            sourceLabelAr: 'بيانات تجريبية للعرض',
          ),
        );
      }
    }
    return const SukoonMeasuredKaraokeBuilderV34().applyMeasured(
      track: track,
      measured: measured,
    );
  }
}

/// Applies host-measured word timing to a v33 karaoke track, line
/// by line, with stated validation.
///
/// A line's measurement is accepted only when all of these hold:
/// one timing per word of the line (no partial, no duplicates),
/// word text matches when given, every span is finite with
/// start < end, spans sit inside the line's span (within
/// [toleranceMs]), starts and ends are strictly increasing and
/// non-overlapping inside the line (monotonic — a word never
/// starts before the previous word ended), and the line does not
/// start before the previous accepted measured line ended
/// (monotonic across lines). Gaps between words are fine; a
/// pause is real singing. Any failure keeps the v33 estimated
/// words for that line and reports the Arabic reason — fallback
/// is per line, so one bad line never poisons measured neighbours
/// (except through the across-lines monotonic rule, which is the
/// point of it).
class SukoonMeasuredKaraokeBuilderV34 {
  const SukoonMeasuredKaraokeBuilderV34({this.toleranceMs = 1});

  /// Slack for floating-point stamps at line edges / word seams.
  final double toleranceMs;

  /// Karaoke from a v32 alignment plus measured timing, in one
  /// call: v33 builds the estimated track, this upgrades lines.
  SukoonMeasuredKaraokeResultV34 build({
    required SukoonLyricsAlignmentV32 alignment,
    required List<SukoonMeasuredWordTimingV34> measured,
    double? songDurationMs,
  }) {
    final SukoonKaraokeTrackV33 track = const SukoonDuetKaraokeBuilderV33()
        .build(alignment: alignment, songDurationMs: songDurationMs);
    return applyMeasured(track: track, measured: measured);
  }

  SukoonMeasuredKaraokeResultV34 applyMeasured({
    required SukoonKaraokeTrackV33 track,
    required List<SukoonMeasuredWordTimingV34> measured,
  }) {
    final double tol = math.max(0, toleranceMs);
    final Map<int, List<SukoonMeasuredWordTimingV34>> byLine =
        <int, List<SukoonMeasuredWordTimingV34>>{};
    final List<String> globalIssues = <String>[];
    final Set<int> knownLines = <int>{
      for (final SukoonKaraokeLineV33 l in track.lines) l.index,
    };
    for (final SukoonMeasuredWordTimingV34 m in measured) {
      if (!knownLines.contains(m.lineIndex)) {
        globalIssues.add(
          'قياس لسطر ${_arabicDigits(m.lineIndex + 1)} مش موجود '
          'في التراك أصلًا — اتجاهل، ومفيش سطر اتخترع عشانه.',
        );
        continue;
      }
      byLine
          .putIfAbsent(m.lineIndex, () => <SukoonMeasuredWordTimingV34>[])
          .add(m);
    }

    final List<SukoonKaraokeLineV33> outLines = <SukoonKaraokeLineV33>[];
    final List<SukoonKaraokeLineTimingReportV34> reports =
        <SukoonKaraokeLineTimingReportV34>[];
    double? lastMeasuredEndMs;

    for (final SukoonKaraokeLineV33 line in track.lines) {
      final List<SukoonMeasuredWordTimingV34>? sent = byLine[line.index];
      if (sent == null || sent.isEmpty) {
        outLines.add(line);
        reports.add(
          SukoonKaraokeLineTimingReportV34(
            lineIndex: line.index,
            source: SukoonWordTimingSourceV34.estimatedNoData,
            expectedWordCount: line.words.length,
            measuredWordCount: 0,
            issuesAr: const <String>[],
          ),
        );
        continue;
      }
      final List<String> issues = <String>[];
      final List<SukoonMeasuredWordTimingV34> sorted =
          List<SukoonMeasuredWordTimingV34>.of(sent)..sort(
            (SukoonMeasuredWordTimingV34 a, SukoonMeasuredWordTimingV34 b) =>
                a.wordIndex.compareTo(b.wordIndex),
          );
      final Set<int> seenWords = <int>{};
      for (final SukoonMeasuredWordTimingV34 m in sorted) {
        if (!seenWords.add(m.wordIndex)) {
          issues.add(
            'سطر ${_arabicDigits(line.index + 1)}: الكلمة '
            '${_arabicDigits(m.wordIndex + 1)} جالها قياسين — '
            'مش هنختار واحد منهم بالحظ.',
          );
        }
        if (m.wordIndex < 0 || m.wordIndex >= line.words.length) {
          issues.add(
            'سطر ${_arabicDigits(line.index + 1)}: قياس لكلمة '
            'رقم ${_arabicDigits(m.wordIndex + 1)} والسطر فيه '
            '${_arabicDigits(line.words.length)} كلمة بس.',
          );
        }
      }
      if (sorted.length != line.words.length) {
        issues.add(
          'سطر ${_arabicDigits(line.index + 1)}: القياس غطى '
          '${_arabicDigits(sorted.length)} كلمة من '
          '${_arabicDigits(line.words.length)} — القياس الجزئي '
          'مش بيتلزق على تقدير، السطر كله يفضل تقدير معلن.',
        );
      }
      if (issues.isEmpty) {
        for (int i = 0; i < sorted.length; i++) {
          final SukoonMeasuredWordTimingV34 m = sorted[i];
          final SukoonKaraokeWordV33 word = line.words[m.wordIndex];
          if (m.text != null && m.text!.trim() != word.text.trim()) {
            issues.add(
              'سطر ${_arabicDigits(line.index + 1)} كلمة '
              '${_arabicDigits(m.wordIndex + 1)}: القياس مكتوب '
              'عليه «${m.text}» والسطر كلمته «${word.text}» — '
              'ده قياس كلمات تانية.',
            );
          }
          if (!m.startMs.isFinite || !m.endMs.isFinite) {
            issues.add(
              'سطر ${_arabicDigits(line.index + 1)} كلمة '
              '${_arabicDigits(m.wordIndex + 1)}: وقت القياس '
              'مش رقم سليم.',
            );
            continue;
          }
          if (m.endMs <= m.startMs) {
            issues.add(
              'سطر ${_arabicDigits(line.index + 1)} كلمة '
              '${_arabicDigits(m.wordIndex + 1)} «${word.text}»: '
              'نهايتها قبل بدايتها أو زيها — مفيش كلمة بتتغنى '
              'في صفر وقت.',
            );
          }
          if (m.startMs < line.startMs - tol || m.endMs > line.endMs + tol) {
            issues.add(
              'سطر ${_arabicDigits(line.index + 1)} كلمة '
              '${_arabicDigits(m.wordIndex + 1)} «${word.text}»: '
              'قياسها بره حدود السطر '
              '(${_arabicDecimal(line.startMs / 1000)}–'
              '${_arabicDecimal(line.endMs / 1000)} ثانية).',
            );
          }
          if (i > 0) {
            final SukoonMeasuredWordTimingV34 prev = sorted[i - 1];
            if (m.startMs <= prev.startMs || m.endMs <= prev.endMs) {
              issues.add(
                'سطر ${_arabicDigits(line.index + 1)}: توقيت '
                'الكلمات مش ماشي لقدام — كلمة '
                '${_arabicDigits(m.wordIndex + 1)} بتبدأ أو '
                'بتنتهي قبل اللي قبلها، فالقياس مرفوض كله.',
              );
            } else if (m.startMs < prev.endMs - tol) {
              issues.add(
                'سطر ${_arabicDigits(line.index + 1)}: كلمة '
                '${_arabicDigits(m.wordIndex + 1)} بتبدأ قبل ما '
                'اللي قبلها تخلص — كلمتين في نفس الوقت مش قياس '
                'غنا.',
              );
            }
          }
        }
        if (issues.isEmpty &&
            lastMeasuredEndMs != null &&
            sorted.first.startMs < lastMeasuredEndMs - tol) {
          issues.add(
            'سطر ${_arabicDigits(line.index + 1)}: قياسه بيبدأ '
            'قبل ما قياس السطر اللي قبله يخلص — الترتيب العام '
            'لازم يفضل ماشي لقدام.',
          );
        }
      }

      if (issues.isNotEmpty) {
        outLines.add(line);
        reports.add(
          SukoonKaraokeLineTimingReportV34(
            lineIndex: line.index,
            source: SukoonWordTimingSourceV34.estimatedFallback,
            expectedWordCount: line.words.length,
            measuredWordCount: sent.length,
            issuesAr: List<String>.unmodifiable(issues),
          ),
        );
        continue;
      }

      final List<SukoonKaraokeWordV33> words = <SukoonKaraokeWordV33>[
        for (final SukoonMeasuredWordTimingV34 m in sorted)
          SukoonKaraokeWordV33(
            text: line.words[m.wordIndex].text,
            startMs: m.startMs.clamp(line.startMs, line.endMs),
            endMs: m.endMs.clamp(line.startMs, line.endMs),
            lineIndex: line.index,
            wordIndex: m.wordIndex,
            sectionId: line.sectionId,
          ),
      ];
      lastMeasuredEndMs = sorted.last.endMs;
      outLines.add(
        SukoonKaraokeLineV33(
          index: line.index,
          sectionId: line.sectionId,
          sectionLabelAr: line.sectionLabelAr,
          text: line.text,
          startMs: line.startMs,
          endMs: line.endMs,
          words: List<SukoonKaraokeWordV33>.unmodifiable(words),
          sectionOffsetMs: line.sectionOffsetMs,
          wordTimingEstimated: false,
        ),
      );
      reports.add(
        SukoonKaraokeLineTimingReportV34(
          lineIndex: line.index,
          source: SukoonWordTimingSourceV34.measured,
          expectedWordCount: line.words.length,
          measuredWordCount: sent.length,
          issuesAr: const <String>[],
        ),
      );
    }

    final int measuredLines = reports
        .where(
          (SukoonKaraokeLineTimingReportV34 r) =>
              r.source == SukoonWordTimingSourceV34.measured,
        )
        .length;
    final int fallbackLines = reports
        .where(
          (SukoonKaraokeLineTimingReportV34 r) =>
              r.source == SukoonWordTimingSourceV34.estimatedFallback,
        )
        .length;
    final int noDataLines = reports.length - measuredLines - fallbackLines;
    final List<String> allIssues = <String>[
      ...globalIssues,
      for (final SukoonKaraokeLineTimingReportV34 r in reports) ...r.issuesAr,
    ];
    final SukoonKaraokeTrackV33 upgraded = SukoonKaraokeTrackV33(
      titleAr: track.titleAr,
      lines: List<SukoonKaraokeLineV33>.unmodifiable(outLines),
      durationMs: track.durationMs,
      explanationAr:
          'كاراوكي ${_arabicDigits(outLines.length)} سطر: '
          '${_arabicDigits(measuredLines)} سطر بتوقيت كلمات '
          'مقاس من المضيف وعدّى التحقق، و'
          '${_arabicDigits(fallbackLines + noDataLines)} سطر '
          'بتوقيت تقديري معلن. القياس اللي ما عدّاش التحقق '
          'ما اتسماش قياس.',
      warningsAr: List<String>.unmodifiable(<String>[
        ...track.warningsAr,
        if (fallbackLines > 0)
          '${_arabicDigits(fallbackLines)} سطر قياسه اترفض '
              'ورجع للتقدير — الأسباب مكتوبة سطر سطر.',
      ]),
    );
    return SukoonMeasuredKaraokeResultV34(
      track: upgraded,
      reports: List<SukoonKaraokeLineTimingReportV34>.unmodifiable(reports),
      issuesAr: List<String>.unmodifiable(allIssues),
      explanationAr:
          'طبقنا قياس الكلمات سطر سطر: '
          '${_arabicDigits(measuredLines)} سطر قياس حقيقي، '
          '${_arabicDigits(fallbackLines)} سطر رجع لتقدير '
          'احتياطي عشان قياسه ما عدّاش التحقق، و'
          '${_arabicDigits(noDataLines)} سطر من غير قياس أصلًا '
          'ففضل تقدير معلن. التحقق: عدد الكلمات ونصها، جوه '
          'حدود السطر، وماشي لقدام من غير تداخل جوه السطر '
          'وبين السطور.',
    );
  }
}

/// A host audio file reference for one DAW track: the path the
/// host says its recording lives at, plus whatever facts the host
/// states about it. This library never opens the file — a
/// reference is a claim by the host, labelled as such in exports.
@immutable
class SukoonDawAudioFileRefV34 {
  const SukoonDawAudioFileRefV34({
    required this.trackId,
    required this.filePath,
    this.durationMs,
    this.sampleRate,
    this.channels,
    this.sizeBytes,
    this.formatLabel,
  });

  final String trackId;

  /// Host path, absolute or relative to the project — exported
  /// verbatim (quote-escaped in `.rpp`), never resolved here.
  final String filePath;

  /// Host-stated length; with no track samples this is what lets
  /// an item have an honest length at all.
  final double? durationMs;
  final int? sampleRate;
  final int? channels;
  final int? sizeBytes;

  /// e.g. `wav` — host-stated, not sniffed from the file.
  final String? formatLabel;

  String get fileName {
    final String p = filePath.trim();
    final int slash = math.max(p.lastIndexOf('/'), p.lastIndexOf(r'\'));
    return slash < 0 ? p : p.substring(slash + 1);
  }

  bool get isAbsolutePath {
    final String p = filePath.trim();
    return p.startsWith('/') ||
        p.startsWith(r'\') ||
        RegExp(r'^[A-Za-z]:[\\/]').hasMatch(p);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'trackId': trackId,
    'filePath': filePath,
    'fileName': fileName,
    'isAbsolutePath': isAbsolutePath,
    'durationMs': durationMs == null ? null : _round3(durationMs!),
    'sampleRate': sampleRate,
    'channels': channels,
    'sizeBytes': sizeBytes,
    'formatLabel': formatLabel,
  };

  factory SukoonDawAudioFileRefV34.fromJson(Map<String, Object?> json) =>
      SukoonDawAudioFileRefV34(
        trackId: json['trackId']! as String,
        filePath: json['filePath']! as String,
        durationMs: (json['durationMs'] as num?)?.toDouble(),
        sampleRate: (json['sampleRate'] as num?)?.toInt(),
        channels: (json['channels'] as num?)?.toInt(),
        sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
        formatLabel: json['formatLabel'] as String?,
      );
}

/// Whether one DAW track can honestly export an audio item.
enum SukoonDawLinkStatusV34 {
  /// Linked host file + known length: an item is exported.
  linkedExportable,

  /// Linked host file, but no length anywhere (no samples, no
  /// window, no stated duration): listed, no item invented.
  linkedNoLength,

  /// No host file reference: listed with its problem, no item —
  /// even when v33 knew a file name, a name is not a file.
  unlinked,

  /// The reference itself was unusable (empty path…).
  invalidRef,
}

extension SukoonDawLinkStatusV34X on SukoonDawLinkStatusV34 {
  String get labelAr => switch (this) {
    SukoonDawLinkStatusV34.linkedExportable => 'ملف مربوط وجاهز للتصدير',
    SukoonDawLinkStatusV34.linkedNoLength => 'ملف مربوط بس طوله مش معروف',
    SukoonDawLinkStatusV34.unlinked => 'من غير ملف من المضيف',
    SukoonDawLinkStatusV34.invalidRef => 'مرجع ملف مش سليم',
  };
}

/// One DAW track with its linked file (or its honest lack of one).
@immutable
class SukoonDawLinkedTrackV34 {
  const SukoonDawLinkedTrackV34({
    required this.track,
    required this.fileRef,
    required this.status,
    required this.itemLengthMs,
    required this.problemAr,
  });

  final SukoonDawTrackV33 track;
  final SukoonDawAudioFileRefV34? fileRef;
  final SukoonDawLinkStatusV34 status;

  /// Item length when exportable, from the track window, its
  /// host samples, or the reference's stated duration — in that
  /// order, never guessed.
  final double? itemLengthMs;
  final String? problemAr;

  bool get exportable => status == SukoonDawLinkStatusV34.linkedExportable;

  Map<String, Object?> toJson() => <String, Object?>{
    'track': track.toJson(),
    'fileRef': fileRef?.toJson(),
    'linkStatus': status.name,
    'itemLengthMs': itemLengthMs == null ? null : _round3(itemLengthMs!),
    'problemAr': problemAr,
  };
}

/// A v33 DAW project with host audio files linked by reference:
/// the same three deterministic serialisations (JSON / `.rpp` /
/// text), now with real file paths on the items that have them
/// and an honest comment on the tracks that do not. Same inputs,
/// byte-identical outputs: link order is sorted before judging,
/// track/marker order is the project's, numbers are fixed
/// precision. No audio is invented and no path is checked against
/// a disk — the exports say the references are the host's.
@immutable
class SukoonLinkedDawProjectV34 {
  const SukoonLinkedDawProjectV34({
    required this.project,
    required this.linkedTracks,
    required this.issuesAr,
    required this.explanationAr,
  });

  final SukoonDawProjectV33 project;
  final List<SukoonDawLinkedTrackV34> linkedTracks;
  final List<String> issuesAr;
  final String explanationAr;

  int get exportableTracks =>
      linkedTracks.where((SukoonDawLinkedTrackV34 t) => t.exportable).length;
  int get linkedTracksCount => linkedTracks
      .where((SukoonDawLinkedTrackV34 t) => t.fileRef != null)
      .length;

  SukoonDawLinkedTrackV34? linkedTrack(String trackId) {
    for (final SukoonDawLinkedTrackV34 t in linkedTracks) {
      if (t.track.id == trackId) return t;
    }
    return null;
  }

  List<String> get copyLines => <String>[
    'مشروع DAW بملفات مربوطة — ${project.titleAr}',
    explanationAr,
    for (final SukoonDawLinkedTrackV34 t in linkedTracks)
      '${t.track.labelAr}: ${t.status.labelAr}'
          '${t.fileRef == null ? '' : ' — ${t.fileRef!.filePath}'}',
    ...issuesAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'format': 'sukoon-daw-project-linked',
    'fileReferencesVerifiedOnDisk': false,
    'project': project.toJson(),
    'linkedTracks': linkedTracks
        .map((SukoonDawLinkedTrackV34 t) => t.toJson())
        .toList(),
    'issuesAr': issuesAr,
    'explanationAr': explanationAr,
  };

  String exportJson() => jsonEncode(toJson());

  static String _sec(double ms) => (ms / 1000).toStringAsFixed(3);
  static String _num(double v) => v.toStringAsFixed(6);
  static String _quote(String s) => '"${s.replaceAll('"', "'")}"';

  /// Reaper-style `.rpp`: like v33's, except an ITEM exists only
  /// for a linked, exportable track and its FILE is the host's
  /// linked path verbatim. Unlinked tracks get a comment, never
  /// a phantom item pointing at a name nobody gave us a file for.
  String exportRpp() {
    final SukoonDawProjectV33 p = project;
    final StringBuffer b = StringBuffer()
      ..writeln('<REAPER_PROJECT 0.1 "Sukoon UI v34" 0')
      ..writeln('  RIPPLE 0')
      ..writeln('  GROUPOVERRIDE 0 0 0')
      ..writeln('  AUTOXFADE 1')
      ..writeln(
        '  ; audio file references are host-supplied and were '
        'not verified on disk',
      );
    if (p.sampleRate > 0) b.writeln('  SAMPLERATE ${p.sampleRate} 0 0');
    if (p.tempoBpm != null) {
      b.writeln('  TEMPO ${p.tempoBpm!.toStringAsFixed(3)} 4 4');
    }
    for (int i = 0; i < p.markers.length; i++) {
      final SukoonDawMarkerV33 m = p.markers[i];
      b.writeln('  MARKER ${i + 1} ${_sec(m.atMs)} ${_quote(m.labelAr)} 0');
    }
    for (final SukoonDawLinkedTrackV34 lt in linkedTracks) {
      final SukoonDawTrackV33 t = lt.track;
      b
        ..writeln('  <TRACK')
        ..writeln('    NAME ${_quote(t.labelAr)}')
        ..writeln('    VOLPAN ${_num(t.gainLinear)} ${_num(t.pan)} -1 -1 1')
        ..writeln('    MUTESOLO 0 0 0');
      if (lt.exportable) {
        b
          ..writeln('    <ITEM')
          ..writeln('      POSITION ${_sec(t.itemPositionMs)}')
          ..writeln('      LENGTH ${_sec(lt.itemLengthMs!)}')
          ..writeln('      NAME ${_quote(lt.fileRef!.fileName)}')
          ..writeln('      SOFFS 0')
          ..writeln('      <SOURCE WAVE')
          ..writeln('        FILE ${_quote(lt.fileRef!.filePath)}')
          ..writeln('      >')
          ..writeln('    >');
      } else {
        b.writeln(
          '    ; no linked host audio file for track ${t.id} '
          '(${lt.status.name}) — item omitted, nothing invented',
        );
      }
      b.writeln('  >');
    }
    b.writeln('>');
    return b.toString();
  }

  /// Generic plain-text form: one `key=value` fact per line,
  /// tracks in project order, link facts beside track facts.
  String exportText() {
    final SukoonDawProjectV33 p = project;
    final StringBuffer b = StringBuffer()
      ..writeln('sukoon-daw-project-linked version=$sukoonSmartV34Version')
      ..writeln('title=${p.titleAr}')
      ..writeln('sampleRate=${p.sampleRate}')
      ..writeln('fileReferencesVerifiedOnDisk=false');
    if (p.tempoBpm != null) {
      b.writeln('tempoBpm=${p.tempoBpm!.toStringAsFixed(3)}');
    }
    for (final SukoonDawMarkerV33 m in p.markers) {
      b.writeln(
        'marker id=${m.id} kind=${m.kind.name} '
        'atMs=${m.atMs.toStringAsFixed(3)} label=${m.labelAr}',
      );
    }
    for (final SukoonDawLinkedTrackV34 lt in linkedTracks) {
      final SukoonDawTrackV33 t = lt.track;
      b.writeln(
        'track id=${t.id} linkStatus=${lt.status.name} '
        'file=${lt.fileRef?.filePath ?? ''} '
        'offsetMs=${t.offsetMs.toStringAsFixed(3)} '
        'gainDb=${t.gainDb.toStringAsFixed(3)} '
        'pan=${t.pan.toStringAsFixed(3)} '
        'positionMs=${t.itemPositionMs.toStringAsFixed(3)} '
        'lengthMs=${lt.itemLengthMs?.toStringAsFixed(3) ?? ''} '
        'hasHostSamples=${t.hasHostSamples}',
      );
    }
    for (final String issue in issuesAr) {
      b.writeln('issue=$issue');
    }
    return b.toString();
  }

  /// Sample linked project through the real linker (labelled
  /// sample data in the demo): demo project, one host file
  /// reference with a stated duration, the rest honestly unlinked.
  factory SukoonLinkedDawProjectV34.demo() {
    final SukoonDawProjectV33 project = SukoonDawProjectV33.demo();
    return const SukoonDawAudioLinkerV34().link(
      project: project,
      fileRefs: <SukoonDawAudioFileRefV34>[
        if (project.tracks.isNotEmpty)
          SukoonDawAudioFileRefV34(
            trackId: project.tracks.first.id,
            filePath: 'audio/reference-demo.wav',
            durationMs: 32000,
            sampleRate: 48000,
            channels: 2,
            formatLabel: 'wav',
          ),
      ],
    );
  }
}

/// Links host audio file references to a DAW project's tracks.
///
/// Rules, stated: references are sorted (track, then path) before
/// judging, so input order never changes the export; the first
/// reference per track wins and duplicates are reported; a
/// reference to an unknown track is reported and ignored; an
/// empty path is invalid. An item exports only when a valid
/// reference exists *and* a length is known from the track
/// window, its host samples, or the reference's stated duration.
/// A stated sample rate that disagrees with the project's is
/// reported, not silently converted.
class SukoonDawAudioLinkerV34 {
  const SukoonDawAudioLinkerV34();

  SukoonLinkedDawProjectV34 link({
    required SukoonDawProjectV33 project,
    required List<SukoonDawAudioFileRefV34> fileRefs,
  }) {
    final List<SukoonDawAudioFileRefV34> sorted =
        List<SukoonDawAudioFileRefV34>.of(fileRefs)
          ..sort((SukoonDawAudioFileRefV34 a, SukoonDawAudioFileRefV34 b) {
            final int byTrack = a.trackId.compareTo(b.trackId);
            return byTrack != 0 ? byTrack : a.filePath.compareTo(b.filePath);
          });
    final Set<String> trackIds = <String>{
      for (final SukoonDawTrackV33 t in project.tracks) t.id,
    };
    final Map<String, SukoonDawAudioFileRefV34> chosen =
        <String, SukoonDawAudioFileRefV34>{};
    final List<String> issues = <String>[];
    for (final SukoonDawAudioFileRefV34 ref in sorted) {
      if (!trackIds.contains(ref.trackId)) {
        issues.add(
          'مرجع ملف «${ref.filePath}» لتراك «${ref.trackId}» '
          'مش موجود في المشروع — اتجاهل، ومفيش تراك اتخترع.',
        );
        continue;
      }
      if (chosen.containsKey(ref.trackId)) {
        issues.add(
          'تراك «${ref.trackId}» جاله أكتر من مرجع ملف — '
          'خدنا «${chosen[ref.trackId]!.filePath}» وسيبنا '
          '«${ref.filePath}» عشان التصدير يفضل ثابت.',
        );
        continue;
      }
      chosen[ref.trackId] = ref;
    }

    final List<SukoonDawLinkedTrackV34> linked = <SukoonDawLinkedTrackV34>[];
    for (final SukoonDawTrackV33 t in project.tracks) {
      final SukoonDawAudioFileRefV34? ref = chosen[t.id];
      if (ref == null) {
        linked.add(
          SukoonDawLinkedTrackV34(
            track: t,
            fileRef: null,
            status: SukoonDawLinkStatusV34.unlinked,
            itemLengthMs: null,
            problemAr:
                t.problemAr ??
                'مفيش ملف صوت مربوط من عندك للتراك ده، فمش '
                    'هيتحط له عنصر — اسم ملف لوحده مش ملف.',
          ),
        );
        continue;
      }
      if (ref.filePath.trim().isEmpty) {
        issues.add(
          'مرجع ملف تراك «${t.id}» مساره فاضي — مرجع من غير '
          'مسار مش بيربط حاجة.',
        );
        linked.add(
          SukoonDawLinkedTrackV34(
            track: t,
            fileRef: ref,
            status: SukoonDawLinkStatusV34.invalidRef,
            itemLengthMs: null,
            problemAr: 'مسار الملف فاضي، فالتراك من غير عنصر صوت.',
          ),
        );
        continue;
      }
      if (ref.sampleRate != null &&
          ref.sampleRate! > 0 &&
          project.sampleRate > 0 &&
          ref.sampleRate != project.sampleRate) {
        issues.add(
          'معدل عينات ملف تراك «${t.id}» '
          '(${_arabicDigits(ref.sampleRate!)}) مختلف عن معدل '
          'المشروع (${_arabicDigits(project.sampleRate)}) — '
          'التصدير على معدل المشروع والتحويل على المضيف.',
        );
      }
      double? lengthMs;
      if (t.endMs != null && t.startMs != null && t.endMs! > t.startMs!) {
        lengthMs = t.endMs! - t.startMs!;
      } else if (t.hasHostSamples && t.durationMs > 0) {
        lengthMs = t.durationMs;
      } else if (ref.durationMs != null && ref.durationMs! > 0) {
        lengthMs = ref.durationMs;
      }
      if (lengthMs == null) {
        linked.add(
          SukoonDawLinkedTrackV34(
            track: t,
            fileRef: ref,
            status: SukoonDawLinkStatusV34.linkedNoLength,
            itemLengthMs: null,
            problemAr:
                'الملف «${ref.filePath}» مربوط، بس طوله مش '
                'معروف — لا عينات ولا مدة مذكورة، فمش هنخترع '
                'طول عنصر.',
          ),
        );
      } else {
        linked.add(
          SukoonDawLinkedTrackV34(
            track: t,
            fileRef: ref,
            status: SukoonDawLinkStatusV34.linkedExportable,
            itemLengthMs: lengthMs,
            problemAr: null,
          ),
        );
      }
    }

    final int exportable = linked
        .where((SukoonDawLinkedTrackV34 t) => t.exportable)
        .length;
    return SukoonLinkedDawProjectV34(
      project: project,
      linkedTracks: List<SukoonDawLinkedTrackV34>.unmodifiable(linked),
      issuesAr: List<String>.unmodifiable(issues),
      explanationAr:
          'مشروع DAW فيه ${_arabicDigits(linked.length)} تراك، '
          '${_arabicDigits(exportable)} منهم مربوط بملف صوت '
          'حقيقي من عندك وبطول معروف فهيتصدر له عنصر بمسار '
          'الملف نفسه، والباقي مذكور بمشكلته ومن غير عنصر '
          'وهمي. المسارات دي مراجع من عندك — ما اتأكدناش إن '
          'الملفات موجودة على القرص، دي مسؤولية المضيف.',
    );
  }
}

// ===========================================================================
// 3. Seat price zones + fair waitlist + batch entry scanning
// ===========================================================================

/// One price zone over the seat room: a row range (and optionally
/// a seat range inside it) at one exact price in piastres. Zones
/// are declared in order; where they overlap, the first declared
/// zone wins the seat and the overlap is reported by the planner.
@immutable
class SukoonSeatPriceZoneV34 {
  const SukoonSeatPriceZoneV34({
    required this.id,
    required this.labelAr,
    required this.pricePiastres,
    required this.rowFrom,
    required this.rowTo,
    this.seatFrom,
    this.seatTo,
  });

  final String id;
  final String labelAr;

  /// Exact price, integer piastres — never a float, never negative
  /// (a negative zone is refused by the planner, with a reason).
  final int pricePiastres;
  final int rowFrom;
  final int rowTo;

  /// Optional seat range inside the rows; null = whole rows.
  final int? seatFrom;
  final int? seatTo;

  bool covers(int row, int seat) {
    if (row < rowFrom || row > rowTo) return false;
    if (seatFrom != null && seat < seatFrom!) return false;
    if (seatTo != null && seat > seatTo!) return false;
    return true;
  }

  bool get isWellFormed =>
      id.trim().isNotEmpty &&
      pricePiastres >= 0 &&
      rowFrom >= 1 &&
      rowTo >= rowFrom &&
      (seatFrom == null || seatFrom! >= 1) &&
      (seatTo == null || seatFrom == null || seatTo! >= seatFrom!);

  String get priceLabelAr => sukoonPiastresLabelArV33(pricePiastres);
  String get rangeLabelAr =>
      'صفوف ${_arabicDigits(rowFrom)}–${_arabicDigits(rowTo)}'
      '${seatFrom == null && seatTo == null ? '' : '، مقاعد ${_arabicDigits(seatFrom ?? 1)}–${_arabicDigits(seatTo ?? 0)}'}';

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'pricePiastres': pricePiastres,
    'rowFrom': rowFrom,
    'rowTo': rowTo,
    'seatFrom': seatFrom,
    'seatTo': seatTo,
  };

  factory SukoonSeatPriceZoneV34.fromJson(Map<String, Object?> json) =>
      SukoonSeatPriceZoneV34(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        pricePiastres: (json['pricePiastres']! as num).toInt(),
        rowFrom: (json['rowFrom']! as num).toInt(),
        rowTo: (json['rowTo']! as num).toInt(),
        seatFrom: (json['seatFrom'] as num?)?.toInt(),
        seatTo: (json['seatTo'] as num?)?.toInt(),
      );
}

/// Live counts for one zone, read from the seat map at call time.
@immutable
class SukoonSeatZoneSummaryV34 {
  const SukoonSeatZoneSummaryV34({
    required this.zone,
    required this.seatCount,
    required this.availableCount,
    required this.heldCount,
    required this.soldCount,
    required this.blockedCount,
    required this.soldRevenuePiastres,
  });

  final SukoonSeatPriceZoneV34 zone;
  final int seatCount;
  final int availableCount;
  final int heldCount;
  final int soldCount;
  final int blockedCount;

  /// Exact revenue of this zone's sold seats at the zone price.
  final int soldRevenuePiastres;

  /// Sold out = the zone has seats and none is available. Held
  /// seats are not available; if a hold expires the zone reopens
  /// and the waitlist is what fills it fairly.
  bool get soldOut => seatCount > 0 && availableCount == 0;
  String get soldRevenueLabelAr =>
      sukoonPiastresLabelArV33(soldRevenuePiastres);
  String get labelAr =>
      '«${zone.labelAr}» (${zone.rangeLabelAr}) بسعر '
      '${zone.priceLabelAr}: ${_arabicDigits(availableCount)} '
      'متاح من ${_arabicDigits(seatCount)}'
      '${soldOut ? ' — خلصت' : ''}';

  Map<String, Object?> toJson() => <String, Object?>{
    'zone': zone.toJson(),
    'seatCount': seatCount,
    'availableCount': availableCount,
    'heldCount': heldCount,
    'soldCount': soldCount,
    'blockedCount': blockedCount,
    'soldOut': soldOut,
    'soldRevenuePiastres': soldRevenuePiastres,
  };
}

/// One seat's line in a zone quote.
@immutable
class SukoonSeatZoneQuoteLineV34 {
  const SukoonSeatZoneQuoteLineV34({
    required this.row,
    required this.seat,
    required this.zoneId,
    required this.zoneLabelAr,
    required this.pricePiastres,
  });

  final int row;
  final int seat;

  /// Null when the seat is outside every zone and keeps the map's
  /// own price — labelled as such, never silently zoned.
  final String? zoneId;
  final String? zoneLabelAr;
  final int pricePiastres;

  String get key => 'r${row}s$seat';
  String get priceLabelAr => sukoonPiastresLabelArV33(pricePiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'row': row,
    'seat': seat,
    'zoneId': zoneId,
    'zoneLabelAr': zoneLabelAr,
    'pricePiastres': pricePiastres,
  };
}

/// An exact quote for requested seats at zone prices, or the
/// Arabic refusal (unknown seat, duplicate seat, empty request).
@immutable
class SukoonSeatZoneQuoteV34 {
  const SukoonSeatZoneQuoteV34({
    required this.success,
    required this.lines,
    required this.totalPiastres,
    required this.reasonAr,
  });

  final bool success;
  final List<SukoonSeatZoneQuoteLineV34> lines;
  final int totalPiastres;
  final String reasonAr;

  String get totalLabelAr => sukoonPiastresLabelArV33(totalPiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'success': success,
    'totalPiastres': totalPiastres,
    'reasonAr': reasonAr,
    'lines': lines.map((SukoonSeatZoneQuoteLineV34 l) => l.toJson()).toList(),
  };
}

/// Price zones laid over a v33 seat map. The map stays the truth
/// for seat states; the plan is the truth for zone prices. A seat
/// in no zone keeps the map's price and is counted as unzoned, so
/// a half-zoned room is visible instead of quietly repriced.
class SukoonSeatPriceZonePlanV34 {
  SukoonSeatPriceZonePlanV34._({
    required this.seatMap,
    required this.zones,
    required this.issuesAr,
    required Map<String, String> assignmentBySeatKey,
  }) : _assignment = assignmentBySeatKey;

  final SukoonAudienceSeatMapV33 seatMap;

  /// Well-formed zones, in declared order (first wins overlaps).
  final List<SukoonSeatPriceZoneV34> zones;
  final List<String> issuesAr;
  final Map<String, String> _assignment;

  SukoonSeatPriceZoneV34? zoneById(String zoneId) {
    for (final SukoonSeatPriceZoneV34 z in zones) {
      if (z.id == zoneId) return z;
    }
    return null;
  }

  SukoonSeatPriceZoneV34? zoneForSeat(int row, int seat) {
    final String? id = _assignment['r${row}s$seat'];
    return id == null ? null : zoneById(id);
  }

  SukoonSeatPriceZoneV34? zoneForCell(SukoonSeatCellV33 cell) =>
      zoneForSeat(cell.row, cell.seat);

  /// The price that actually applies to a seat: its zone's exact
  /// price, or the map's own price when unzoned.
  int priceForCell(SukoonSeatCellV33 cell) =>
      zoneForCell(cell)?.pricePiastres ?? cell.pricePiastres;

  int get unzonedCount => seatMap.seats
      .where((SukoonSeatCellV33 c) => !_assignment.containsKey(c.key))
      .length;

  List<SukoonSeatCellV33> seatsInZone(String zoneId) => seatMap.seats
      .where((SukoonSeatCellV33 c) => _assignment[c.key] == zoneId)
      .toList();

  SukoonSeatZoneSummaryV34 summaryFor(String zoneId) {
    final SukoonSeatPriceZoneV34 zone = zoneById(zoneId)!;
    final List<SukoonSeatCellV33> cells = seatsInZone(zoneId);
    int count(SukoonSeatStateV33 s) =>
        cells.where((SukoonSeatCellV33 c) => c.state == s).length;
    return SukoonSeatZoneSummaryV34(
      zone: zone,
      seatCount: cells.length,
      availableCount: count(SukoonSeatStateV33.available),
      heldCount: count(SukoonSeatStateV33.held),
      soldCount: count(SukoonSeatStateV33.sold),
      blockedCount: count(SukoonSeatStateV33.blocked),
      soldRevenuePiastres: count(SukoonSeatStateV33.sold) * zone.pricePiastres,
    );
  }

  List<SukoonSeatZoneSummaryV34> get summaries => <SukoonSeatZoneSummaryV34>[
    for (final SukoonSeatPriceZoneV34 z in zones) summaryFor(z.id),
  ];

  bool isZoneSoldOut(String zoneId) =>
      zoneById(zoneId) != null && summaryFor(zoneId).soldOut;

  /// Exact total revenue at zone prices (unzoned sold seats at
  /// the map's price), integer piastres throughout.
  int get soldTotalPiastres => seatMap.seats
      .where((SukoonSeatCellV33 c) => c.state == SukoonSeatStateV33.sold)
      .fold(0, (int s, SukoonSeatCellV33 c) => s + priceForCell(c));

  SukoonSeatZoneQuoteV34 quote(List<(int, int)> requested) {
    SukoonSeatZoneQuoteV34 refuse(String reasonAr) => SukoonSeatZoneQuoteV34(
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
      final String key = 'r${row}s$seat';
      if (!seen.add(key)) {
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
      final SukoonSeatPriceZoneV34? zone = zoneForCell(cell);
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
    return SukoonSeatZoneQuoteV34(
      success: true,
      lines: List<SukoonSeatZoneQuoteLineV34>.unmodifiable(lines),
      totalPiastres: total,
      reasonAr:
          'تسعير ${_arabicDigits(lines.length)} مقعد بإجمالي '
          '${sukoonPiastresLabelArV33(total)} بالظبط — كل مقعد '
          'بسعر منطقته، واللي بره المناطق بسعر الخريطة ومعلّم '
          'إنه من غير منطقة.',
    );
  }

  String get summaryAr {
    final List<SukoonSeatZoneSummaryV34> sums = summaries;
    return 'مناطق أسعار «${seatMap.roomLabelAr}»: '
        '${sums.map((SukoonSeatZoneSummaryV34 s) => s.labelAr).join('؛ ')}'
        '${unzonedCount > 0 ? '؛ و${_arabicDigits(unzonedCount)} مقعد بره المناطق بسعر الخريطة' : ''}. '
        'إيراد المباع بأسعار المناطق '
        '${sukoonPiastresLabelArV33(soldTotalPiastres)} بالظبط.';
  }

  List<String> get copyLines => <String>[
    'مناطق أسعار المقاعد — ${seatMap.roomLabelAr}',
    summaryAr,
    for (final SukoonSeatZoneSummaryV34 s in summaries) s.labelAr,
    ...issuesAr,
    'الأسعار بالقرش بالظبط، من غير كسور',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'roomId': seatMap.roomId,
    'zones': zones.map((SukoonSeatPriceZoneV34 z) => z.toJson()).toList(),
    'summaries': summaries
        .map((SukoonSeatZoneSummaryV34 s) => s.toJson())
        .toList(),
    'unzonedCount': unzonedCount,
    'soldTotalPiastres': soldTotalPiastres,
    'issuesAr': issuesAr,
    'summaryAr': summaryAr,
  };

  String exportJson() => jsonEncode(toJson());

  /// Sample plan through the real planner (labelled sample data
  /// in the demo): demo room, front zone dearer than the back.
  factory SukoonSeatPriceZonePlanV34.demo() =>
      const SukoonSeatPriceZonePlannerV34().plan(
        seatMap: SukoonAudienceSeatMapV33.demo(),
        zones: const <SukoonSeatPriceZoneV34>[
          SukoonSeatPriceZoneV34(
            id: 'front',
            labelAr: 'قدام',
            pricePiastres: 20000,
            rowFrom: 1,
            rowTo: 2,
          ),
          SukoonSeatPriceZoneV34(
            id: 'back',
            labelAr: 'ورا',
            pricePiastres: 12000,
            rowFrom: 3,
            rowTo: 4,
          ),
        ],
      );
}

/// Lays price zones over a seat map, reporting every zone it had
/// to refuse or trim instead of quietly repricing the room.
class SukoonSeatPriceZonePlannerV34 {
  const SukoonSeatPriceZonePlannerV34();

  SukoonSeatPriceZonePlanV34 plan({
    required SukoonAudienceSeatMapV33 seatMap,
    required List<SukoonSeatPriceZoneV34> zones,
  }) {
    final List<String> issues = <String>[];
    final List<SukoonSeatPriceZoneV34> kept = <SukoonSeatPriceZoneV34>[];
    final Set<String> seenIds = <String>{};
    for (final SukoonSeatPriceZoneV34 z in zones) {
      if (!z.isWellFormed) {
        issues.add(
          'منطقة «${z.labelAr}» (${z.id}) مش سليمة — سعر '
          '${_arabicDigits(z.pricePiastres)} قرش وصفوف '
          '${_arabicDigits(z.rowFrom)}–${_arabicDigits(z.rowTo)} '
          '— اترفضت ومفيش مقعد اتسعّر بيها.',
        );
        continue;
      }
      if (!seenIds.add(z.id)) {
        issues.add(
          'منطقة «${z.id}» مكررة — خدنا الأولى وسيبنا '
          '«${z.labelAr}» عشان التسعير يفضل ثابت.',
        );
        continue;
      }
      kept.add(z);
    }
    final Map<String, String> assignment = <String, String>{};
    final Map<String, int> overlapByZone = <String, int>{};
    for (final SukoonSeatCellV33 cell in seatMap.seats) {
      for (final SukoonSeatPriceZoneV34 z in kept) {
        if (!z.covers(cell.row, cell.seat)) continue;
        if (assignment.containsKey(cell.key)) {
          overlapByZone[z.id] = (overlapByZone[z.id] ?? 0) + 1;
        } else {
          assignment[cell.key] = z.id;
        }
      }
    }
    for (final SukoonSeatPriceZoneV34 z in kept) {
      final int overlapped = overlapByZone[z.id] ?? 0;
      if (overlapped > 0) {
        issues.add(
          'منطقة «${z.labelAr}» بتتداخل مع منطقة معلنة قبلها '
          'في ${_arabicDigits(overlapped)} مقعد — الأولى '
          'كسبت المقاعد دي، والتداخل مذكور مش مستخبي.',
        );
      }
      if (!assignment.values.contains(z.id)) {
        issues.add(
          'منطقة «${z.labelAr}» (${z.rangeLabelAr}) ما غطتش '
          'أي مقعد في القاعة دي — راجع الصفوف.',
        );
      }
    }
    return SukoonSeatPriceZonePlanV34._(
      seatMap: seatMap,
      zones: List<SukoonSeatPriceZoneV34>.unmodifiable(kept),
      issuesAr: List<String>.unmodifiable(issues),
      assignmentBySeatKey: assignment,
    );
  }
}

/// Where one waitlist entry stands.
enum SukoonWaitlistEntryStatusV34 {
  waiting,
  offered,
  accepted,
  declined,
  expired,
  cancelled,
}

extension SukoonWaitlistEntryStatusV34X on SukoonWaitlistEntryStatusV34 {
  String get labelAr => switch (this) {
    SukoonWaitlistEntryStatusV34.waiting => 'مستني دوره',
    SukoonWaitlistEntryStatusV34.offered => 'معروض عليه مقاعد',
    SukoonWaitlistEntryStatusV34.accepted => 'قبل واشترى',
    SukoonWaitlistEntryStatusV34.declined => 'رفض العرض',
    SukoonWaitlistEntryStatusV34.expired => 'العرض خلص من غير رد',
    SukoonWaitlistEntryStatusV34.cancelled => 'لغى الانتظار',
  };

  bool get isActive =>
      this == SukoonWaitlistEntryStatusV34.waiting ||
      this == SukoonWaitlistEntryStatusV34.offered;
}

/// A live offer: real seats held on the map for one entry until
/// [expiresAt]. Accepting confirms their sale; declining, letting
/// it expire, or cancelling releases the hold and promotes the
/// next in line.
@immutable
class SukoonSeatWaitlistOfferV34 {
  const SukoonSeatWaitlistOfferV34({
    required this.entryId,
    required this.holderId,
    required this.seats,
    required this.totalPiastres,
    required this.offeredAt,
    required this.expiresAt,
    this.zoneId,
  });

  final String entryId;
  final String holderId;
  final List<SukoonSeatCellV33> seats;

  /// Exact total at zone prices when a zone plan is attached,
  /// else the map's prices.
  final int totalPiastres;
  final DateTime offeredAt;
  final DateTime expiresAt;
  final String? zoneId;

  List<(int, int)> get seatPairs => <(int, int)>[
    for (final SukoonSeatCellV33 c in seats) (c.row, c.seat),
  ];
  String get totalLabelAr => sukoonPiastresLabelArV33(totalPiastres);
  String get seatsLabelAr =>
      seats.map((SukoonSeatCellV33 c) => c.labelAr).join('، ');
  bool isExpiredAt(DateTime at) => !at.isBefore(expiresAt);

  Map<String, Object?> toJson() => <String, Object?>{
    'entryId': entryId,
    'holderId': holderId,
    'seats': seats.map((SukoonSeatCellV33 c) => c.key).toList(),
    'totalPiastres': totalPiastres,
    'offeredAt': offeredAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'zoneId': zoneId,
  };
}

/// One party in the queue. Managed by [SukoonSeatWaitlistV34]:
/// [status] and [offer] move only through its actions.
class SukoonSeatWaitlistEntryV34 {
  SukoonSeatWaitlistEntryV34({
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
  final int partySize;
  final DateTime joinedAt;

  /// Join order tiebreak: fair order is joinedAt, then sequence.
  final int sequence;

  /// Zone the party waits for; null = anywhere in the room.
  final String? zoneId;

  /// Exact price ceiling for the whole party, when stated.
  final int? maxTotalPiastres;

  SukoonWaitlistEntryStatusV34 status = SukoonWaitlistEntryStatusV34.waiting;
  SukoonSeatWaitlistOfferV34? offer;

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

/// What one waitlist action did, including any offers it promoted
/// for the next in line — promotion is reported, never silent.
@immutable
class SukoonWaitlistActionResultV34 {
  const SukoonWaitlistActionResultV34({
    required this.success,
    required this.reasonAr,
    this.entry,
    this.offer,
    this.promotedOffers = const <SukoonSeatWaitlistOfferV34>[],
  });

  final bool success;
  final String reasonAr;
  final SukoonSeatWaitlistEntryV34? entry;
  final SukoonSeatWaitlistOfferV34? offer;

  /// Offers made to later entries as a result of this action.
  final List<SukoonSeatWaitlistOfferV34> promotedOffers;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'success': success,
    'reasonAr': reasonAr,
    'entry': entry?.toJson(),
    'offer': offer?.toJson(),
    'promotedOffers': promotedOffers
        .map((SukoonSeatWaitlistOfferV34 o) => o.toJson())
        .toList(),
  };
}

/// The fair queue for a sold-out room (or zone), on top of the
/// v33 seat map and an optional price-zone plan.
///
/// Fairness rule, stated: entries are ordered by join time, then
/// join sequence. Promotion offers seats to the earliest waiting
/// entry whose party actually fits the seats now available (size,
/// zone, price ceiling); an earlier entry that cannot fit keeps
/// its place unpenalised and is reconsidered at every promotion,
/// so nobody loses their turn because their party is bigger —
/// and among parties that fit, first joined is first offered.
///
/// Joining is for sold-out demand: when fitting seats are
/// available right now, join refuses and says to book directly
/// (unless the host passes `allowWhenAvailable`). An offer holds
/// real seats on the map for [offerMinutes]; every action first
/// expires offers whose time has come, releases their holds and
/// promotes the next in line. This is one room's queue in memory;
/// persistence and multi-device truth are the host's.
class SukoonSeatWaitlistV34 {
  SukoonSeatWaitlistV34({
    required this.seatMap,
    this.zonePlan,
    this.offerMinutes = 15,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (offerMinutes <= 0) {
      throw ArgumentError(
        'مدة عرض الانتظار لازم تبقى أكبر من صفر دقيقة — وصلنا '
        '${_arabicDigits(offerMinutes)}.',
      );
    }
    if (zonePlan != null && !identical(zonePlan!.seatMap, seatMap)) {
      throw ArgumentError(
        'خطة مناطق الأسعار لازم تبقى على نفس خريطة المقاعد — '
        'خطة على قاعة تانية تسعّر مقاعد مش بتاعتنا.',
      );
    }
  }

  final SukoonAudienceSeatMapV33 seatMap;
  final SukoonSeatPriceZonePlanV34? zonePlan;

  /// Minutes an offer holds its seats before expiring.
  final int offerMinutes;
  final DateTime Function() _clock;
  final List<SukoonSeatWaitlistEntryV34> _entries =
      <SukoonSeatWaitlistEntryV34>[];
  int _nextSequence = 1;

  /// All entries ever, in fair order.
  List<SukoonSeatWaitlistEntryV34> get entries {
    final List<SukoonSeatWaitlistEntryV34> out =
        List<SukoonSeatWaitlistEntryV34>.of(_entries)..sort(_fairOrder);
    return List<SukoonSeatWaitlistEntryV34>.unmodifiable(out);
  }

  List<SukoonSeatWaitlistEntryV34> get waitingEntries => entries
      .where(
        (SukoonSeatWaitlistEntryV34 e) =>
            e.status == SukoonWaitlistEntryStatusV34.waiting,
      )
      .toList();

  List<SukoonSeatWaitlistEntryV34> get activeEntries =>
      entries.where((SukoonSeatWaitlistEntryV34 e) => e.isActive).toList();

  static int _fairOrder(
    SukoonSeatWaitlistEntryV34 a,
    SukoonSeatWaitlistEntryV34 b,
  ) {
    final int byTime = a.joinedAt.compareTo(b.joinedAt);
    return byTime != 0 ? byTime : a.sequence.compareTo(b.sequence);
  }

  SukoonSeatWaitlistEntryV34? entryById(String entryId) {
    for (final SukoonSeatWaitlistEntryV34 e in _entries) {
      if (e.entryId == entryId) return e;
    }
    return null;
  }

  /// 1-based place among waiting entries; null when not waiting.
  int? positionOf(String entryId) {
    final List<SukoonSeatWaitlistEntryV34> waiting = waitingEntries;
    for (int i = 0; i < waiting.length; i++) {
      if (waiting[i].entryId == entryId) return i + 1;
    }
    return null;
  }

  int _priceOf(SukoonSeatCellV33 cell) =>
      zonePlan?.priceForCell(cell) ?? cell.pricePiastres;

  /// Best contiguous available block fitting [entry]'s party,
  /// zone and ceiling, or null. Scoring mirrors v33's finder:
  /// front-third row first, then most centred, then cheapest
  /// exact total, then lowest row/seat — deterministic ties.
  List<SukoonSeatCellV33>? _fittingBlock(SukoonSeatWaitlistEntryV34 entry) {
    final List<int> rows = seatMap.rowNumbers;
    final int preferred = math.max(1, (rows.length / 3).ceil());
    List<SukoonSeatCellV33>? best;
    (int, double, int, int, int)? bestScore;
    for (final int row in rows) {
      final List<SukoonSeatCellV33> inRow = seatMap.seatsInRow(row);
      final double rowCentre = inRow.isEmpty
          ? 0
          : (inRow.first.seat + inRow.last.seat) / 2;
      for (int start = 0; start + entry.partySize <= inRow.length; start++) {
        final List<SukoonSeatCellV33> run = inRow.sublist(
          start,
          start + entry.partySize,
        );
        bool fits = true;
        for (int i = 0; i < run.length; i++) {
          final SukoonSeatCellV33 c = run[i];
          if (!c.isAvailable || c.seat != run.first.seat + i) fits = false;
          if (entry.zoneId != null &&
              zonePlan?.zoneForCell(c)?.id != entry.zoneId) {
            fits = false;
          }
        }
        if (!fits) continue;
        final int total = run.fold(
          0,
          (int s, SukoonSeatCellV33 c) => s + _priceOf(c),
        );
        if (entry.maxTotalPiastres != null && total > entry.maxTotalPiastres!) {
          continue;
        }
        final double blockCentre = (run.first.seat + run.last.seat) / 2;
        final (int, double, int, int, int) score = (
          (row - preferred).abs(),
          (blockCentre - rowCentre).abs(),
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
    (int, double, int, int, int) a,
    (int, double, int, int, int) b,
  ) {
    if (a.$1 != b.$1) return a.$1 < b.$1;
    if (a.$2 != b.$2) return a.$2 < b.$2;
    if (a.$3 != b.$3) return a.$3 < b.$3;
    if (a.$4 != b.$4) return a.$4 < b.$4;
    return a.$5 < b.$5;
  }

  /// Expires offers whose time has come: releases their holds on
  /// the map and marks the entries expired. Returns the entries
  /// that expired. Promotion is the caller's next step (every
  /// public action does both).
  List<SukoonSeatWaitlistEntryV34> _expireOffers(DateTime when) {
    final List<SukoonSeatWaitlistEntryV34> expired =
        <SukoonSeatWaitlistEntryV34>[];
    for (final SukoonSeatWaitlistEntryV34 e in _entries) {
      final SukoonSeatWaitlistOfferV34? offer = e.offer;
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

  /// Offers seats to waiting entries in fair order while fitting
  /// seats exist. Assumes expired offers already swept.
  List<SukoonSeatWaitlistOfferV34> _promote(DateTime when) {
    seatMap.expireHolds(at: when);
    final List<SukoonSeatWaitlistOfferV34> offers =
        <SukoonSeatWaitlistOfferV34>[];
    while (true) {
      SukoonSeatWaitlistEntryV34? chosen;
      List<SukoonSeatCellV33>? block;
      for (final SukoonSeatWaitlistEntryV34 e in waitingEntries) {
        final List<SukoonSeatCellV33>? fit = _fittingBlock(e);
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
        (int s, SukoonSeatCellV33 c) => s + _priceOf(c),
      );
      final SukoonSeatWaitlistOfferV34 offer = SukoonSeatWaitlistOfferV34(
        entryId: chosen.entryId,
        holderId: chosen.holderId,
        seats: List<SukoonSeatCellV33>.unmodifiable(held.seats),
        totalPiastres: total,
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

  SukoonWaitlistActionResultV34 _refuse(String reasonAr) =>
      SukoonWaitlistActionResultV34(success: false, reasonAr: reasonAr);

  /// Joins the queue. Refuses when fitting seats are available
  /// now (book directly instead), on duplicate active entry/holder,
  /// and on malformed requests — each with its Arabic reason.
  SukoonWaitlistActionResultV34 join({
    required String entryId,
    required String holderId,
    required int partySize,
    String? zoneId,
    int? maxTotalPiastres,
    bool allowWhenAvailable = false,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final List<SukoonSeatWaitlistEntryV34> expired = _expireOffers(when);
    final List<SukoonSeatWaitlistOfferV34> promoted = _promote(when);
    if (entryId.trim().isEmpty || holderId.trim().isEmpty) {
      return _refuse(
        'قائمة الانتظار محتاجة رقم وصاحب — من غيرهم مفيش دور يتحفظ لحد.',
      );
    }
    if (partySize < 1) {
      return _refuse(
        'عدد المجموعة لازم يبقى واحد على الأقل — وصلنا '
        '${_arabicDigits(partySize)}.',
      );
    }
    if (zoneId != null && zonePlan?.zoneById(zoneId) == null) {
      return _refuse(
        'منطقة «$zoneId» مش موجودة في خطة الأسعار — الانتظار '
        'لمنطقة مش موجودة مش هيوصّل لمقعد.',
      );
    }
    if (entryById(entryId) != null) {
      return _refuse('رقم الانتظار «$entryId» مستخدم قبل كده — كل دور برقمه.');
    }
    for (final SukoonSeatWaitlistEntryV34 e in activeEntries) {
      if (e.holderId == holderId) {
        return _refuse(
          'صاحب الطلب ده في القائمة أصلًا (${e.status.labelAr}) '
          '— دور واحد لكل واحد عشان الترتيب يفضل عادل.',
        );
      }
    }
    final SukoonSeatWaitlistEntryV34 entry = SukoonSeatWaitlistEntryV34(
      entryId: entryId,
      holderId: holderId,
      partySize: partySize,
      joinedAt: when,
      sequence: _nextSequence,
      zoneId: zoneId,
      maxTotalPiastres: maxTotalPiastres,
    );
    seatMap.expireHolds(at: when);
    if (!allowWhenAvailable && _fittingBlock(entry) != null) {
      return _refuse(
        'فيه مقاعد مناسبة متاحة دلوقتي'
        '${zoneId == null ? '' : ' في المنطقة دي'} — احجز '
        'مباشرة، قائمة الانتظار لما المقاعد تخلص.',
      );
    }
    _nextSequence++;
    _entries.add(entry);
    // Seats may have freed in this call's sweep; fair order means
    // earlier waiters were already promoted above, so a fitting
    // block here can only be this entry's (or nobody's).
    final List<SukoonSeatWaitlistOfferV34> mine = _promote(when);
    final SukoonSeatWaitlistOfferV34? myOffer = entry.offer;
    return SukoonWaitlistActionResultV34(
      success: true,
      entry: entry,
      offer: myOffer,
      promotedOffers: <SukoonSeatWaitlistOfferV34>[...promoted, ...mine],
      reasonAr: myOffer != null
          ? 'دخلت القائمة ولقيت مقاعد على طول: '
                '${myOffer.seatsLabelAr} بإجمالي '
                '${myOffer.totalLabelAr}، محجوزة لحد '
                '${_clockLabel(myOffer.expiresAt.hour * 60 + myOffer.expiresAt.minute)}.'
          : 'دخلت قائمة الانتظار في المركز '
                '${_arabicDigits(positionOf(entryId) ?? 0)}'
                '${zoneId == null ? '' : ' لمنطقة «${zonePlan!.zoneById(zoneId)!.labelAr}»'} '
                '— أول ما مقاعد مناسبة تفضى، العرض يروح للأقدم '
                'اللي يناسبه، ويفضل محجوز '
                '${_arabicDigits(offerMinutes)} دقيقة.'
                '${expired.isEmpty ? '' : ' وخلص عرض ${_arabicDigits(expired.length)} قبلك من غير رد.'}',
    );
  }

  /// Sweeps expired offers/holds and promotes the next in line.
  /// The host calls this when seats free up outside the queue
  /// (a release, an unblock, a hold lapsing).
  SukoonWaitlistActionResultV34 sweep({DateTime? at}) {
    final DateTime when = at ?? _clock();
    final List<SukoonSeatWaitlistEntryV34> expired = _expireOffers(when);
    final List<SukoonSeatWaitlistOfferV34> promoted = _promote(when);
    return SukoonWaitlistActionResultV34(
      success: true,
      promotedOffers: promoted,
      reasonAr:
          'اتكنس الانتظار: خلص ${_arabicDigits(expired.length)} '
          'عرض من غير رد، واتعرضت مقاعد على '
          '${_arabicDigits(promoted.length)} من اللي مستنيين '
          'بالترتيب العادل. اللي لسه مستني '
          '${_arabicDigits(waitingEntries.length)}.',
    );
  }

  /// Accepts a live offer: confirms the sale of its held seats on
  /// the map at the offered total. An expired offer refuses,
  /// releases, and promotes the next in line instead.
  SukoonWaitlistActionResultV34 accept(String entryId, {DateTime? at}) {
    final DateTime when = at ?? _clock();
    final SukoonSeatWaitlistEntryV34? entry = entryById(entryId);
    if (entry == null) {
      return _refuse('مفيش دور انتظار برقم «$entryId» أصلًا.');
    }
    final bool wasOffered =
        entry.status == SukoonWaitlistEntryStatusV34.offered;
    final List<SukoonSeatWaitlistEntryV34> expired = _expireOffers(when);
    if (wasOffered && expired.contains(entry)) {
      final List<SukoonSeatWaitlistOfferV34> promoted = _promote(when);
      return SukoonWaitlistActionResultV34(
        success: false,
        entry: entry,
        promotedOffers: promoted,
        reasonAr:
            'العرض خلص قبل ما تقبل، فالمقاعد رجعت وراحت للي '
            'بعدك في الترتيب — ادخل القائمة تاني لو لسه عايز.',
      );
    }
    final SukoonSeatWaitlistOfferV34? offer = entry.offer;
    if (entry.status != SukoonWaitlistEntryStatusV34.offered || offer == null) {
      return _refuse(
        'الدور ده ${entry.status.labelAr} — القبول على عرض '
        'حي بس.',
      );
    }
    final SukoonSeatActionResultV33 sale = seatMap.confirmSale(
      offer.seatPairs,
      holderId: entry.holderId,
      at: when,
    );
    if (!sale.success) {
      return SukoonWaitlistActionResultV34(
        success: false,
        entry: entry,
        offer: offer,
        reasonAr: 'الشرا ما تمش: ${sale.reasonAr}',
      );
    }
    entry.status = SukoonWaitlistEntryStatusV34.accepted;
    entry.offer = null;
    return SukoonWaitlistActionResultV34(
      success: true,
      entry: entry,
      offer: offer,
      reasonAr:
          'قبلت العرض واتباعت لك المقاعد ${offer.seatsLabelAr} '
          'بإجمالي ${offer.totalLabelAr} بالظبط.',
    );
  }

  /// Declines a live offer (or leaves the queue while waiting):
  /// releases any held seats and promotes the next in line.
  SukoonWaitlistActionResultV34 decline(String entryId, {DateTime? at}) =>
      _leave(entryId, SukoonWaitlistEntryStatusV34.declined, at: at);

  /// Cancels waiting/offered entry; same release + promotion.
  SukoonWaitlistActionResultV34 cancel(String entryId, {DateTime? at}) =>
      _leave(entryId, SukoonWaitlistEntryStatusV34.cancelled, at: at);

  SukoonWaitlistActionResultV34 _leave(
    String entryId,
    SukoonWaitlistEntryStatusV34 endStatus, {
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final SukoonSeatWaitlistEntryV34? entry = entryById(entryId);
    if (entry == null) {
      return _refuse('مفيش دور انتظار برقم «$entryId» أصلًا.');
    }
    _expireOffers(when);
    if (!entry.isActive) {
      return _refuse(
        'الدور ده ${entry.status.labelAr} أصلًا — مفيش حاجة '
        'تتلغي.',
      );
    }
    final SukoonSeatWaitlistOfferV34? offer = entry.offer;
    if (offer != null) {
      seatMap.release(offer.seatPairs, holderId: entry.holderId, at: when);
    }
    entry.status = endStatus;
    entry.offer = null;
    final List<SukoonSeatWaitlistOfferV34> promoted = _promote(when);
    return SukoonWaitlistActionResultV34(
      success: true,
      entry: entry,
      promotedOffers: promoted,
      reasonAr:
          '${endStatus == SukoonWaitlistEntryStatusV34.declined ? 'رفضت العرض' : 'لغيت الانتظار'}'
          '${offer == null ? '' : ' والمقاعد ${offer.seatsLabelAr} رجعت متاحة'}'
          '${promoted.isEmpty ? '.' : ' وراحت للي بعدك في الترتيب (${_arabicDigits(promoted.length)} عرض جديد).'}',
    );
  }

  String get summaryAr =>
      'قائمة انتظار «${seatMap.roomLabelAr}»: '
      '${_arabicDigits(waitingEntries.length)} مستني، '
      '${_arabicDigits(activeEntries.length - waitingEntries.length)} '
      'معروض عليه، والعرض بيقعد ${_arabicDigits(offerMinutes)} '
      'دقيقة. الترتيب بالأقدمية، والعرض للأقدم اللي المقاعد '
      'المتاحة تناسبه.';

  List<String> get copyLines => <String>[
    'قائمة انتظار المقاعد — ${seatMap.roomLabelAr}',
    summaryAr,
    for (final SukoonSeatWaitlistEntryV34 e in activeEntries)
      '${e.holderId}: ${e.status.labelAr} — مجموعة '
          '${_arabicDigits(e.partySize)}',
    if (zonePlan != null) zonePlan!.summaryAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'roomId': seatMap.roomId,
    'offerMinutes': offerMinutes,
    'summaryAr': summaryAr,
    'entries': entries
        .map((SukoonSeatWaitlistEntryV34 e) => e.toJson())
        .toList(),
  };

  String exportJson() => jsonEncode(toJson());
}

/// What one scan in a batch did at the door.
enum SukoonBatchScanOutcomeV34 {
  accepted,

  /// Same ticket already accepted earlier in this same batch.
  duplicateInBatch,

  /// Ticket/seat was already checked in before this batch.
  duplicateAlreadyCheckedIn,

  /// Checksum mismatch: edited or corrupted payload.
  rejectedTampered,

  /// Not a seat ticket at all.
  rejectedMalformed,

  rejectedExpired,
  rejectedWrongRoom,

  /// Any other verification refusal (not yet valid, wrong seat…).
  rejectedOther,

  /// No code was read for this slot (null/empty scan).
  emptyScan,
}

extension SukoonBatchScanOutcomeV34X on SukoonBatchScanOutcomeV34 {
  String get labelAr => switch (this) {
    SukoonBatchScanOutcomeV34.accepted => 'دخل',
    SukoonBatchScanOutcomeV34.duplicateInBatch => 'مكرر في نفس الدفعة',
    SukoonBatchScanOutcomeV34.duplicateAlreadyCheckedIn => 'دخل قبل الدفعة دي',
    SukoonBatchScanOutcomeV34.rejectedTampered => 'تذكرة متعدّلة',
    SukoonBatchScanOutcomeV34.rejectedMalformed => 'مش تذكرة مقعد',
    SukoonBatchScanOutcomeV34.rejectedExpired => 'تذكرة منتهية',
    SukoonBatchScanOutcomeV34.rejectedWrongRoom => 'تذكرة أوضة تانية',
    SukoonBatchScanOutcomeV34.rejectedOther => 'ما دخلش',
    SukoonBatchScanOutcomeV34.emptyScan => 'مفيش رمز اتقرى',
  };

  bool get isAccepted => this == SukoonBatchScanOutcomeV34.accepted;
  bool get isDuplicate =>
      this == SukoonBatchScanOutcomeV34.duplicateInBatch ||
      this == SukoonBatchScanOutcomeV34.duplicateAlreadyCheckedIn;
}

/// One judged scan in a batch, in input order, with the Arabic
/// reason the door host can read out as-is.
@immutable
class SukoonBatchScanEntryV34 {
  const SukoonBatchScanEntryV34({
    required this.index,
    required this.scan,
    required this.outcome,
    required this.reasonAr,
    this.ticketId,
    this.seatLabelAr,
    this.result,
  });

  /// 0-based position in the batch as handed in.
  final int index;
  final SukoonTicketScanV33? scan;
  final SukoonBatchScanOutcomeV34 outcome;
  final String reasonAr;
  final String? ticketId;
  final String? seatLabelAr;

  /// The v32 ledger result behind the judgement (null only for
  /// an empty scan, which never reaches the ledger).
  final SukoonCheckInResultV32? result;

  bool get accepted => outcome.isAccepted;

  Map<String, Object?> toJson() => <String, Object?>{
    'index': index,
    'outcome': outcome.name,
    'reasonAr': reasonAr,
    'ticketId': ticketId,
    'seatLabelAr': seatLabelAr,
    'sourceLabelAr': scan?.sourceLabelAr,
    'scannedAt': scan?.scannedAt.toIso8601String(),
  };
}

/// The batch verdict: every scan judged in order, counts exact,
/// and [partialSuccess] naming the common door reality — some
/// entered, some were refused, nobody's good ticket was held
/// hostage by a bad one ahead of it.
@immutable
class SukoonBatchEntryReportV34 {
  const SukoonBatchEntryReportV34({
    required this.entries,
    required this.gateLabelAr,
    required this.explanationAr,
  });

  final List<SukoonBatchScanEntryV34> entries;
  final String gateLabelAr;
  final String explanationAr;

  int get total => entries.length;
  int get acceptedCount =>
      entries.where((SukoonBatchScanEntryV34 e) => e.accepted).length;
  int get duplicateCount => entries
      .where((SukoonBatchScanEntryV34 e) => e.outcome.isDuplicate)
      .length;
  int get rejectedCount => total - acceptedCount - duplicateCount;
  bool get allAccepted => total > 0 && acceptedCount == total;
  bool get partialSuccess => acceptedCount > 0 && acceptedCount < total;
  bool get noneAccepted => acceptedCount == 0;

  List<SukoonBatchScanEntryV34> get acceptedEntries =>
      entries.where((SukoonBatchScanEntryV34 e) => e.accepted).toList();
  List<SukoonBatchScanEntryV34> get refusedEntries =>
      entries.where((SukoonBatchScanEntryV34 e) => !e.accepted).toList();

  List<String> get copyLines => <String>[
    'دخول دفعة عند $gateLabelAr',
    explanationAr,
    for (final SukoonBatchScanEntryV34 e in entries)
      '${_arabicDigits(e.index + 1)}: ${e.outcome.labelAr}'
          '${e.seatLabelAr == null ? '' : ' — ${e.seatLabelAr}'}',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV34(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV34Version,
    'gateLabelAr': gateLabelAr,
    'total': total,
    'acceptedCount': acceptedCount,
    'duplicateCount': duplicateCount,
    'rejectedCount': rejectedCount,
    'partialSuccess': partialSuccess,
    'allAccepted': allAccepted,
    'explanationAr': explanationAr,
    'entries': entries.map((SukoonBatchScanEntryV34 e) => e.toJson()).toList(),
  };

  String exportJson() => jsonEncode(toJson());
}

/// Judges a batch of door scans through v32's offline check-in
/// ledger, in input order, one verdict per scan.
///
/// The ledger's rules judge every scan unchanged — checksum
/// (tamper), expiry, room, duplicates — so batching changes how
/// many payloads arrive at once, never whether one is believed.
/// A refusal never stops the batch: later good tickets still
/// enter, and the report separates accepted / duplicate /
/// rejected with Arabic reasons, distinguishing a duplicate
/// inside this batch from one checked in before it. Empty slots
/// (a camera read that returned nothing) are recorded as empty
/// and check nobody in. This library opens no camera; scans come
/// from the host or its [SukoonTicketCameraAdapterV33].
class SukoonBatchEntryScannerV34 {
  const SukoonBatchEntryScannerV34({required this.ledger});

  final SukoonCheckInLedgerV32 ledger;

  SukoonBatchEntryReportV34 scanBatch(
    List<SukoonTicketScanV33?> scans, {
    String gateLabelAr = 'الباب الرئيسي',
  }) {
    final List<SukoonBatchScanEntryV34> entries = <SukoonBatchScanEntryV34>[];
    final Set<String> acceptedInBatch = <String>{};
    for (int i = 0; i < scans.length; i++) {
      final SukoonTicketScanV33? scan = scans[i];
      if (scan == null || scan.payload.trim().isEmpty) {
        entries.add(
          SukoonBatchScanEntryV34(
            index: i,
            scan: scan,
            outcome: SukoonBatchScanOutcomeV34.emptyScan,
            reasonAr:
                'المسح رقم ${_arabicDigits(i + 1)} ما قراش رمز '
                '— مفيش دخول اتسجل مكانه، والدفعة كمّلت للي بعده.',
          ),
        );
        continue;
      }
      final SukoonCheckInResultV32 result = ledger.checkIn(
        scan.payload,
        at: scan.scannedAt,
        gateLabelAr: gateLabelAr,
      );
      final SukoonSeatTicketVerificationV32? verification = result.verification;
      final String? ticketId =
          result.record?.ticketId ?? verification?.ticketId;
      final String? seatLabel =
          result.record?.seat.labelAr ?? verification?.seat?.labelAr;
      final SukoonBatchScanOutcomeV34 outcome;
      final String reason;
      if (result.accepted) {
        outcome = SukoonBatchScanOutcomeV34.accepted;
        if (ticketId != null) acceptedInBatch.add(ticketId);
        reason = 'المسح رقم ${_arabicDigits(i + 1)}: ${result.reasonAr}';
      } else if (result.outcome == SukoonCheckInOutcomeV32.duplicate) {
        final bool inBatch =
            ticketId != null && acceptedInBatch.contains(ticketId);
        outcome = inBatch
            ? SukoonBatchScanOutcomeV34.duplicateInBatch
            : SukoonBatchScanOutcomeV34.duplicateAlreadyCheckedIn;
        reason =
            'المسح رقم ${_arabicDigits(i + 1)} مكرر'
            '${inBatch ? ' في نفس الدفعة دي' : ''}: '
            '${result.reasonAr}';
      } else {
        outcome = switch (verification?.status) {
          SukoonSeatTicketStatusV32.tampered =>
            SukoonBatchScanOutcomeV34.rejectedTampered,
          SukoonSeatTicketStatusV32.malformed =>
            SukoonBatchScanOutcomeV34.rejectedMalformed,
          SukoonSeatTicketStatusV32.expired =>
            SukoonBatchScanOutcomeV34.rejectedExpired,
          SukoonSeatTicketStatusV32.wrongRoom =>
            SukoonBatchScanOutcomeV34.rejectedWrongRoom,
          _ => SukoonBatchScanOutcomeV34.rejectedOther,
        };
        reason =
            'المسح رقم ${_arabicDigits(i + 1)} اترفض '
            '(${outcome.labelAr}): ${result.reasonAr}';
      }
      entries.add(
        SukoonBatchScanEntryV34(
          index: i,
          scan: scan,
          outcome: outcome,
          reasonAr: reason,
          ticketId: ticketId,
          seatLabelAr: seatLabel,
          result: result,
        ),
      );
    }
    final int accepted = entries
        .where((SukoonBatchScanEntryV34 e) => e.accepted)
        .length;
    final int duplicates = entries
        .where((SukoonBatchScanEntryV34 e) => e.outcome.isDuplicate)
        .length;
    final int rejected = entries.length - accepted - duplicates;
    return SukoonBatchEntryReportV34(
      entries: List<SukoonBatchScanEntryV34>.unmodifiable(entries),
      gateLabelAr: gateLabelAr,
      explanationAr: entries.isEmpty
          ? 'الدفعة فاضية — مفيش مسح اتحكم عليه ومفيش دخول اتسجل.'
          : 'دفعة ${_arabicDigits(entries.length)} مسح عند '
                '$gateLabelAr: دخل ${_arabicDigits(accepted)}، '
                'مكرر ${_arabicDigits(duplicates)}، واترفض '
                '${_arabicDigits(rejected)} بأسباب عربي لكل واحد. '
                '${accepted > 0 && accepted < entries.length
                    ? 'نجاح جزئي: اللي تذكرته سليمة دخل، والرفض ما وقّفش اللي بعده.'
                    : accepted == entries.length
                    ? 'الدفعة كلها دخلت.'
                    : 'مفيش حد دخل من الدفعة دي.'}',
    );
  }

  /// Batch from raw payload strings at one door moment.
  SukoonBatchEntryReportV34 scanPayloads(
    List<String?> payloads, {
    required DateTime at,
    String gateLabelAr = 'الباب الرئيسي',
    String sourceLabelAr = 'كاميرا الباب',
  }) => scanBatch(<SukoonTicketScanV33?>[
    for (final String? p in payloads)
      p == null
          ? null
          : SukoonTicketScanV33(
              payload: p,
              scannedAt: at,
              sourceLabelAr: sourceLabelAr,
            ),
  ], gateLabelAr: gateLabelAr);

  /// Pulls [count] scans from the host camera adapter and judges
  /// them as one batch. A null read is an empty slot in the
  /// report, not a skipped guest and not an invented one.
  Future<SukoonBatchEntryReportV34> scanBatchFromCamera(
    SukoonTicketCameraAdapterV33 camera, {
    required int count,
    String gateLabelAr = 'الباب الرئيسي',
  }) async {
    final List<SukoonTicketScanV33?> scans = <SukoonTicketScanV33?>[];
    for (int i = 0; i < math.max(0, count); i++) {
      scans.add(await camera.scanOnce());
    }
    return scanBatch(scans, gateLabelAr: gateLabelAr);
  }
}

// ===========================================================================
// Widgets: ledger pieces for the week forecast, measured karaoke,
// linked DAW, zones/waitlist and the batch door report
// ===========================================================================

/// The linked cap (and week forecast, when given) as a ledger
/// panel: forecast label first, so a rehearsal can never be
/// mistaken for an applied change.
class SukoonMorningWeekCardV34 extends StatelessWidget {
  const SukoonMorningWeekCardV34({
    super.key,
    required this.plan,
    this.simulation,
    this.onApplyCap,
    this.onKeepCap,
  });

  final SukoonLinkedMorningCapPlanV34 plan;
  final SukoonMorningWeekSimulationV34? simulation;
  final VoidCallback? onApplyCap;
  final VoidCallback? onKeepCap;

  @override
  Widget build(BuildContext context) {
    final SukoonLinkedMorningCapPlanV34 p = plan;
    final SukoonMorningWeekSimulationV34? sim = simulation;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'حد التأخير ووقت الملخص الفعلي',
            titleAr:
                'الوصول ${p.landingLabelAr} من ملخص فعلي '
                '${p.actualSummaryTime.labelAr}',
            noteAr: p.explanationAr,
          ),
          _Meter(fraction: p.suggestion.confidencePermille / 1000),
          const SizedBox(height: 4),
          _LedgerRow(
            index: '01',
            label: 'الحد الفعلي',
            value: '${_arabicDigits(p.effectiveCapMinutes)} دقيقة',
            note:
                'المتعلّم ${_arabicDigits(p.suggestion.suggestedCapMinutes)} '
                'والمسافة ل١١:٠٠ ${_arabicDigits(p.roomBeforeLatestMinutes)} دقيقة',
          ),
          _LedgerRow(
            index: '02',
            label: 'التأخير المستخدم',
            value: '${_arabicDigits(p.effectiveDelayMinutes)} دقيقة',
            note:
                'من ${_arabicDigits(p.requestedDelayMinutes)} مطلوبة — '
                'العاجل بيوصلك فورًا مهما كان الحد',
            last: sim == null,
          ),
          if (sim != null) ...<Widget>[
            _LedgerRow(
              index: '03',
              label: 'محاكاة الأسبوع',
              value:
                  '${_arabicDigits(sim.startingCapMinutes)} ← '
                  '${_arabicDigits(sim.endingCapMinutes)} دقيقة',
              note: sim.forecastLabelAr,
            ),
            for (final SukoonMorningWeekSimDayV34 d in sim.days)
              _LedgerRow(
                index: '٠${_arabicDigits(d.dayIndex)}',
                label: 'اليوم ${_arabicDigits(d.dayIndex)} (توقع)',
                value: d.landingLabelAr,
                note:
                    'حد ${_arabicDigits(d.capBeforeMinutes)} ← '
                    '${_arabicDigits(d.capAfterMinutes)} دقيقة لو '
                    'رد فعلك «${d.assumedReaction.labelAr}»',
                last: d.dayIndex == sim.days.length,
              ),
          ],
          if (onApplyCap != null || onKeepCap != null)
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApplyCap != null)
                  _TextAction(labelAr: 'خليه الحد ده', onTap: onApplyCap!),
                if (onKeepCap != null)
                  _TextAction(labelAr: 'خليك على حدك', onTap: onKeepCap!),
              ],
            ),
        ],
      ),
    );
  }
}

/// Measured-vs-estimated karaoke as a ledger panel: counts first,
/// then each line's timing source with its refusal reasons.
class SukoonMeasuredKaraokeCardV34 extends StatelessWidget {
  const SukoonMeasuredKaraokeCardV34({
    super.key,
    required this.result,
    this.linkedDaw,
    this.onExportDaw,
  });

  final SukoonMeasuredKaraokeResultV34 result;
  final SukoonLinkedDawProjectV34? linkedDaw;
  final VoidCallback? onExportDaw;

  @override
  Widget build(BuildContext context) {
    final SukoonMeasuredKaraokeResultV34 r = result;
    final SukoonLinkedDawProjectV34? daw = linkedDaw;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'كاراوكي بقياس كلمات — ${r.track.titleAr}',
            titleAr:
                '${_arabicDigits(r.measuredLineCount)} سطر مقاس '
                'من ${_arabicDigits(r.reports.length)}',
            noteAr: r.explanationAr,
          ),
          _Meter(
            fraction: r.reports.isEmpty
                ? 0
                : r.measuredLineCount / r.reports.length,
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < r.reports.length; i++)
            _LedgerRow(
              index: _arabicDigits(i + 1).padLeft(2, '٠'),
              label: r.track.lines[i].text,
              value: r.reports[i].source.labelAr,
              note: r.reports[i].issuesAr.isEmpty
                  ? null
                  : r.reports[i].issuesAr.first,
              last: i == r.reports.length - 1 && daw == null,
            ),
          if (daw != null)
            _LedgerRow(
              index: 'DAW',
              label: 'مشروع بملفات مربوطة',
              value:
                  '${_arabicDigits(daw.exportableTracks)} تراك '
                  'جاهز',
              note: daw.explanationAr,
              last: onExportDaw == null,
            ),
          if (onExportDaw != null)
            _TextAction(labelAr: 'صدّر المشروع', onTap: onExportDaw!),
        ],
      ),
    );
  }
}

/// Zones + waitlist + batch report as one door ledger panel:
/// zone counts, queue order, and the last batch verdict.
class SukoonSeatZonesWaitlistCardV34 extends StatelessWidget {
  const SukoonSeatZonesWaitlistCardV34({
    super.key,
    required this.zonePlan,
    this.waitlist,
    this.batchReport,
    this.onJoinWaitlist,
  });

  final SukoonSeatPriceZonePlanV34 zonePlan;
  final SukoonSeatWaitlistV34? waitlist;
  final SukoonBatchEntryReportV34? batchReport;
  final VoidCallback? onJoinWaitlist;

  @override
  Widget build(BuildContext context) {
    final SukoonSeatPriceZonePlanV34 plan = zonePlan;
    final SukoonSeatWaitlistV34? queue = waitlist;
    final SukoonBatchEntryReportV34? batch = batchReport;
    final List<SukoonSeatZoneSummaryV34> summaries = plan.summaries;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'مناطق أسعار وقائمة انتظار',
            titleAr: plan.seatMap.roomLabelAr,
            noteAr: plan.summaryAr,
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < summaries.length; i++)
            _LedgerRow(
              index: _arabicDigits(i + 1).padLeft(2, '٠'),
              label: summaries[i].zone.labelAr,
              value: summaries[i].zone.priceLabelAr,
              note:
                  '${_arabicDigits(summaries[i].availableCount)} '
                  'متاح من ${_arabicDigits(summaries[i].seatCount)}'
                  '${summaries[i].soldOut ? ' — خلصت، الانتظار مفتوح' : ''}',
              last: i == summaries.length - 1 && queue == null && batch == null,
            ),
          if (queue != null)
            _LedgerRow(
              index: 'انتظار',
              label: 'قائمة الانتظار',
              value: '${_arabicDigits(queue.waitingEntries.length)} مستني',
              note: queue.summaryAr,
              last: batch == null,
            ),
          if (batch != null)
            _LedgerRow(
              index: 'باب',
              label: 'آخر دفعة دخول',
              value:
                  '${_arabicDigits(batch.acceptedCount)} من '
                  '${_arabicDigits(batch.total)} دخل',
              note: batch.explanationAr,
              last: onJoinWaitlist == null,
            ),
          if (onJoinWaitlist != null)
            _TextAction(labelAr: 'ادخل قائمة الانتظار', onTap: onJoinWaitlist!),
        ],
      ),
    );
  }
}
