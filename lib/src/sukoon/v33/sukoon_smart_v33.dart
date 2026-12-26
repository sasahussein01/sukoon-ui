// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v33 (smart) — the morning delay learns from how the
/// user actually reacted to it, the duet becomes karaoke and a DAW
/// project, and the silent audience gets a real seat map with a
/// camera-scan seam into the door ledger.
///
/// Three linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no camera, no recording, no socket, no
/// network, no timers — every clock is injected or passed in, so
/// results are deterministic and testable):
///
///  * [SukoonMorningDelayLearnerV33] — v32 delayed the morning
///    summary by sleep debt under a fixed cap. This learns the
///    *personal* cap from the user's reactions to past delays
///    (kept / undone / complained / opened early), with recency
///    decay, a stated confidence, and an Arabic explanation. The
///    suggested cap never exceeds the hard cap and never lands
///    the summary after ١١:٠٠. Urgent items are not part of any
///    delay: they deliver immediately, always.
///    [SukoonIslandVoiceSchedulerV33] turns a summary plan into a
///    pure schedule — when the island pill shows, when the voice
///    summary is due, and how quiet hours are respected — behind
///    [SukoonIslandVoiceScheduleAdapterV33], the seam a host
///    scheduler/TTS plugs into (the bundled mock schedules
///    nothing and says so).
///  * [SukoonDuetKaraokeBuilderV33] — v32 aligned a duet from its
///    LRC lyrics. This turns that alignment into karaoke: line
///    timing from the aligned sections, word timing distributed
///    inside each line (labelled estimated, never measured), the
///    current line/word at any position, and a sung permille.
///    [SukoonDawProjectBuilderV33] exports the same alignment as
///    a DAW project: a JSON manifest plus deterministic
///    Reaper-style `.rpp` text and a generic text form — tracks
///    with offsets/gains, a marker per segment. Audio is the
///    host's samples only; a track with none is listed with its
///    problem and exports no item.
///  * [SukoonAudienceSeatMapV33] — v32 issued a ticket for one
///    allocated seat. This is the room itself: rows of seats in
///    available / held / sold / blocked states, pick (hold) with
///    expiry, release, sale, a best-contiguous-seats finder with
///    a stated scoring rule, and prices in exact piastres (integers,
///    never floats). [SukoonTicketCameraAdapterV33] is the seam a
///    host camera plugs into (the bundled mock scans nothing and
///    says so); its scans feed v32's check-in ledger unchanged.
///
/// Honest limits, stated where they bite: word timing inside a
/// line is an estimate from the line's span, not a measurement.
/// A learned cap is only as good as the reactions recorded; with
/// too little evidence the learner says so and keeps the current
/// cap instead of inventing one. Prices are exact because they
/// are integer piastres; a ticket checksum still detects edits,
/// it is not a signature (see v32).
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

/// Version stamp for v33 smart artifacts.
const String sukoonSmartV33Version = '33.0.0';

// Palette (file-local, mirrors v27–v32 anti-slop tokens) ---------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _gold = Color(0xFFC9A86A);
const Color _hairline = Color(0xFFD8D2BE);
const Color _surface = Color(0xFFFBF8EE);
const Color _heldFill = Color(0xFFE7DFC8);
const Color _soldFill = Color(0xFF3E5C48);
const Color _blockedFill = Color(0xFFE3E0D4);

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
        Text(value, style: _body(15, FontWeight.w800, _ink)),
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

/// Shared audit description for the v33 smart ledgers, same
/// geometry as v28–v32: varied 4px-grid spacing, one hero tile
/// (no equal siblings), two radii, the full type scale, nothing
/// centred, zero decorative glass — functional glass only where
/// a surface floats over host content — one sage accent (gold
/// seed is a micro-mark), flat nesting, body line-height 1.8,
/// tap targets ≥ 48. Feed it to `SukoonSlopAudit.check`.
SukoonSlopAuditInput sukoonSmartAuditInputV33(List<String> copyLines) =>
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
// 1. Morning delay learning: a personal cap from real reactions
// ===========================================================================

/// How the user reacted to one morning's delayed summary. Each
/// reaction is evidence about the delay that was applied that
/// morning — the learner reads nothing else into it.
enum SukoonMorningDelayReactionV33 {
  /// The delayed summary landed and the user left it as it was:
  /// that delay was acceptable, at least that morning.
  kept,

  /// The user undid the delay (moved the summary back earlier):
  /// that delay was too much.
  undone,

  /// The user complained about the late summary: the strongest
  /// signal that the delay overshot.
  complained,

  /// The user opened the summary before its delayed time: they
  /// wanted it sooner than the delay allowed.
  openedEarly,
}

extension SukoonMorningDelayReactionV33X on SukoonMorningDelayReactionV33 {
  String get labelAr => switch (this) {
    SukoonMorningDelayReactionV33.kept => 'خلّاه زي ما هو',
    SukoonMorningDelayReactionV33.undone => 'رجّع الوقت بدري',
    SukoonMorningDelayReactionV33.complained => 'اشتكى من التأخير',
    SukoonMorningDelayReactionV33.openedEarly => 'فتح الملخص بدري',
  };

  /// True when the reaction says the delay was acceptable.
  bool get isAccepting => this == SukoonMorningDelayReactionV33.kept;

  /// Evidence weight of one reaction before recency decay. A
  /// complaint outweighs a quiet keep; opening early is the
  /// softest negative because it can also mean a busy morning.
  double get baseWeight => switch (this) {
    SukoonMorningDelayReactionV33.kept => 1,
    SukoonMorningDelayReactionV33.openedEarly => 0.8,
    SukoonMorningDelayReactionV33.undone => 1.2,
    SukoonMorningDelayReactionV33.complained => 1.6,
  };

  /// The cap this reaction votes for, given the delay that was
  /// applied: a keep votes for that delay; negatives vote below
  /// it, complaints furthest below. Never negative.
  int targetCapMinutes(int appliedDelayMinutes) {
    final int d = math.max(0, appliedDelayMinutes);
    return switch (this) {
      SukoonMorningDelayReactionV33.kept => d,
      SukoonMorningDelayReactionV33.openedEarly => math.max(0, d - 15),
      SukoonMorningDelayReactionV33.undone => math.max(0, d - 15),
      SukoonMorningDelayReactionV33.complained => math.max(0, d - 30),
    };
  }
}

/// One recorded morning: the delay that was applied and how the
/// user reacted to it. The host records these; the learner only
/// reads them.
@immutable
class SukoonMorningDelayObservationV33 {
  const SukoonMorningDelayObservationV33({
    required this.at,
    required this.delayMinutes,
    required this.reaction,
    this.channelLabelAr,
  });

  /// When the delayed summary landed (or would have).
  final DateTime at;

  /// Delay that was applied that morning, minutes (≥ 0).
  final int delayMinutes;
  final SukoonMorningDelayReactionV33 reaction;

  /// Which channel's summary, display only.
  final String? channelLabelAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'at': at.toIso8601String(),
    'delayMinutes': delayMinutes,
    'reaction': reaction.name,
    'channelLabelAr': channelLabelAr,
  };

  factory SukoonMorningDelayObservationV33.fromJson(
    Map<String, Object?> json,
  ) => SukoonMorningDelayObservationV33(
    at: DateTime.parse(json['at']! as String),
    delayMinutes: (json['delayMinutes']! as num).toInt(),
    reaction: SukoonMorningDelayReactionV33.values.byName(
      json['reaction']! as String,
    ),
    channelLabelAr: json['channelLabelAr'] as String?,
  );
}

/// Whether a personal cap could honestly be learned.
enum SukoonMorningCapStatusV33 {
  /// Enough decayed evidence: the cap is learned from reactions.
  learned,

  /// Too little (or too old) evidence: the current cap stands,
  /// labelled as not-yet-learned instead of dressed up.
  insufficientEvidence,
}

extension SukoonMorningCapStatusV33X on SukoonMorningCapStatusV33 {
  String get labelAr => switch (this) {
    SukoonMorningCapStatusV33.learned => 'الحد متعلّم من ردود فعلك',
    SukoonMorningCapStatusV33.insufficientEvidence =>
      'لسه مفيش ردود فعل كفاية للتعلم',
  };
}

/// The learner's suggestion: a personal delay cap in minutes,
/// how sure it is, and why — in Arabic the host can show as-is.
///
/// Invariants, whatever the evidence: [suggestedCapMinutes] never
/// exceeds [hardCapMinutes], and when a base time was given the
/// summary under this cap never lands after [latestMinuteOfDay]
/// (default ١١:٠٠). Urgent items ignore the cap entirely.
@immutable
class SukoonMorningCapSuggestionV33 {
  const SukoonMorningCapSuggestionV33({
    required this.status,
    required this.suggestedCapMinutes,
    required this.hardCapMinutes,
    required this.latestMinuteOfDay,
    required this.baseMinuteOfDay,
    required this.confidencePermille,
    required this.evidenceWeight,
    required this.observationsCounted,
    required this.observationsIgnored,
    required this.acceptingWeight,
    required this.negativeWeight,
    required this.cappedByHardCap,
    required this.cappedByLatest,
    required this.explanationAr,
  });

  final SukoonMorningCapStatusV33 status;

  /// Personal cap on the morning delay, minutes, rounded to the
  /// nearest five. 0 means: do not delay this user's summary.
  final int suggestedCapMinutes;

  /// The ceiling no suggestion may cross.
  final int hardCapMinutes;

  /// Latest minute of day the summary may land (660 = 11:00).
  final int latestMinuteOfDay;

  /// Personal summary time the cap was checked against, when the
  /// host gave one; null when only the cap itself was learned.
  final int? baseMinuteOfDay;

  /// 0..1000. Grows with decayed evidence and with agreement
  /// between reactions; disagreement lowers it, honestly.
  final int confidencePermille;

  /// Total decayed evidence weight behind the suggestion.
  final double evidenceWeight;

  /// Observations that contributed (past, in-window).
  final int observationsCounted;

  /// Observations set aside (future-dated), never silently used.
  final int observationsIgnored;

  /// Decayed weight of accepting vs negative reactions.
  final double acceptingWeight;
  final double negativeWeight;

  /// True when the evidence wanted a cap above the hard cap.
  final bool cappedByHardCap;

  /// True when the ١١:٠٠ landing limit held the cap back.
  final bool cappedByLatest;
  final String explanationAr;

  bool get learned => status == SukoonMorningCapStatusV33.learned;

  /// Latest landing minute under this cap, when a base is known.
  int? get latestLandingMinuteOfDay => baseMinuteOfDay == null
      ? null
      : math.min(baseMinuteOfDay! + suggestedCapMinutes, latestMinuteOfDay);

  String get capLabelAr => suggestedCapMinutes == 0
      ? 'من غير تأخير'
      : 'لحد ${_arabicDigits(suggestedCapMinutes)} دقيقة تأخير';

  String get confidenceLabelAr =>
      'ثقة ${_arabicDigits((confidencePermille / 10).round())}٪';

  List<String> get copyLines => <String>[
    'حد تأخير ملخص الصبح',
    'الحد الشخصي: $capLabelAr',
    explanationAr,
    'الحالة: ${status.labelAr}',
    'الثقة: $confidenceLabelAr',
    'الحد الأقصى الصلب: ${_arabicDigits(hardCapMinutes)} دقيقة',
    'الملخص ما يوصلش بعد ${_clockLabel(latestMinuteOfDay)}',
    'العاجل بيوصلك فورًا مهما كان الحد',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'status': status.name,
    'suggestedCapMinutes': suggestedCapMinutes,
    'hardCapMinutes': hardCapMinutes,
    'latestMinuteOfDay': latestMinuteOfDay,
    'baseMinuteOfDay': baseMinuteOfDay,
    'confidencePermille': confidencePermille,
    'evidenceWeight': _round3(evidenceWeight),
    'observationsCounted': observationsCounted,
    'observationsIgnored': observationsIgnored,
    'acceptingWeight': _round3(acceptingWeight),
    'negativeWeight': _round3(negativeWeight),
    'cappedByHardCap': cappedByHardCap,
    'cappedByLatest': cappedByLatest,
    'explanationAr': explanationAr,
  };

  factory SukoonMorningCapSuggestionV33.fromJson(Map<String, Object?> json) =>
      SukoonMorningCapSuggestionV33(
        status: SukoonMorningCapStatusV33.values.byName(
          json['status']! as String,
        ),
        suggestedCapMinutes: (json['suggestedCapMinutes']! as num).toInt(),
        hardCapMinutes: (json['hardCapMinutes']! as num).toInt(),
        latestMinuteOfDay: (json['latestMinuteOfDay']! as num).toInt(),
        baseMinuteOfDay: (json['baseMinuteOfDay'] as num?)?.toInt(),
        confidencePermille: (json['confidencePermille']! as num).toInt(),
        evidenceWeight: (json['evidenceWeight']! as num).toDouble(),
        observationsCounted: (json['observationsCounted']! as num).toInt(),
        observationsIgnored: (json['observationsIgnored']! as num).toInt(),
        acceptingWeight: (json['acceptingWeight']! as num).toDouble(),
        negativeWeight: (json['negativeWeight']! as num).toDouble(),
        cappedByHardCap: json['cappedByHardCap']! as bool,
        cappedByLatest: json['cappedByLatest']! as bool,
        explanationAr: json['explanationAr']! as String,
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample suggestion through the real learner (labelled sample
  /// data in the demo): keeps at ٣٠, one complaint at ٤٥.
  factory SukoonMorningCapSuggestionV33.demo() =>
      const SukoonMorningDelayLearnerV33().suggest(
        now: DateTime(2026, 12, 26, 8),
        baseHour: 7,
        baseMinute: 30,
        observations: <SukoonMorningDelayObservationV33>[
          for (int i = 1; i <= 4; i++)
            SukoonMorningDelayObservationV33(
              at: DateTime(2026, 12, 26 - i, 8),
              delayMinutes: 30,
              reaction: SukoonMorningDelayReactionV33.kept,
            ),
          SukoonMorningDelayObservationV33(
            at: DateTime(2026, 12, 21, 8, 15),
            delayMinutes: 45,
            reaction: SukoonMorningDelayReactionV33.complained,
          ),
        ],
      );
}

/// Whether one item delivers now or waits for the summary. The
/// urgent branch is unconditional: no cap, no quiet hours, no
/// schedule plan may hold an urgent item back.
@immutable
class SukoonMorningDeliveryDecisionV33 {
  const SukoonMorningDeliveryDecisionV33({
    required this.urgent,
    required this.deliverImmediately,
    required this.summaryMinuteOfDay,
    required this.reasonAr,
  });

  final bool urgent;
  final bool deliverImmediately;

  /// When a non-urgent item lands with the summary, when known.
  final int? summaryMinuteOfDay;
  final String reasonAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'urgent': urgent,
    'deliverImmediately': deliverImmediately,
    'summaryMinuteOfDay': summaryMinuteOfDay,
    'reasonAr': reasonAr,
  };
}

/// Learns a personal morning-delay cap from recorded reactions.
///
/// Rule (stated, inspectable): each observation votes for a cap
/// (see [SukoonMorningDelayReactionV33X.targetCapMinutes]) with a
/// weight of its reaction's base weight decayed by age —
/// half-life [halfLifeDays], so last month's mornings count for
/// less than this week's. The suggested cap is the weighted mean
/// vote, rounded to the nearest five minutes, then clamped by
/// the hard cap and, when a base time is given, by the room left
/// before [latestMinuteOfDay] (١١:٠٠ by default). Confidence
/// grows with total decayed evidence and shrinks when reactions
/// disagree. Below [minEvidenceWeight] of decayed evidence the
/// learner refuses to pretend: it keeps the host's current cap
/// (or a stated default) and says evidence is insufficient.
///
/// Future-dated observations are ignored and counted as ignored —
/// a clock mistake must not teach the cap. This suggests; the
/// host applies (or not), exactly as with v31/v32 suggestions.
class SukoonMorningDelayLearnerV33 {
  const SukoonMorningDelayLearnerV33({
    this.hardCapMinutes = 45,
    this.latestMinuteOfDay = 11 * 60,
    this.halfLifeDays = 14,
    this.minEvidenceWeight = 1.5,
    this.defaultCapMinutes = 15,
  });

  /// Ceiling no learned cap may cross, minutes.
  final int hardCapMinutes;

  /// Latest minute of day the summary may land (660 = 11:00).
  final int latestMinuteOfDay;

  /// Days for an observation's weight to halve.
  final double halfLifeDays;

  /// Decayed evidence needed before the cap counts as learned.
  final double minEvidenceWeight;

  /// Cap kept while evidence is insufficient and the host has no
  /// current cap to keep.
  final int defaultCapMinutes;

  /// Recency decay for an observation [ageDays] old: 1 today,
  /// 0.5 at one half-life, approaching 0 for old mornings.
  double decayForAgeDays(double ageDays) {
    if (ageDays <= 0) return 1;
    if (halfLifeDays <= 0) return 0;
    return math.pow(0.5, ageDays / halfLifeDays).toDouble();
  }

  /// Room for delay before the latest landing time, minutes.
  /// Zero when the base already sits at or past the limit — the
  /// cap may never push a summary past ١١:٠٠, and a base past
  /// the limit is the host's time, not ours to advance.
  int roomBeforeLatest(int baseMinuteOfDay) =>
      math.max(0, latestMinuteOfDay - baseMinuteOfDay);

  SukoonMorningCapSuggestionV33 suggest({
    required List<SukoonMorningDelayObservationV33> observations,
    required DateTime now,
    int? baseHour,
    int baseMinute = 0,
    int? currentCapMinutes,
  }) {
    final int hard = math.max(0, hardCapMinutes);
    final int? base = baseHour == null
        ? null
        : ((baseHour % 24) + 24) % 24 * 60 + baseMinute.clamp(0, 59);
    final int room = base == null ? hard : roomBeforeLatest(base);
    final int ceiling = math.min(hard, room);

    double evidence = 0;
    double accepting = 0;
    double negative = 0;
    double weightedVote = 0;
    double weightedVoteSq = 0;
    int counted = 0;
    int ignored = 0;
    for (final SukoonMorningDelayObservationV33 o in observations) {
      if (o.at.isAfter(now)) {
        ignored++;
        continue;
      }
      final double ageDays = now.difference(o.at).inMinutes / (60 * 24);
      final double w = o.reaction.baseWeight * decayForAgeDays(ageDays);
      if (w <= 0) {
        ignored++;
        continue;
      }
      final int vote = o.reaction.targetCapMinutes(o.delayMinutes);
      evidence += w;
      weightedVote += w * vote;
      weightedVoteSq += w * vote * vote;
      if (o.reaction.isAccepting) {
        accepting += w;
      } else {
        negative += w;
      }
      counted++;
    }

    if (evidence < minEvidenceWeight || counted == 0) {
      final int kept = (currentCapMinutes ?? defaultCapMinutes).clamp(
        0,
        ceiling,
      );
      final int confidence = evidence <= 0
          ? 0
          : (1000 * evidence / (evidence + 2.5) * 0.5).round();
      return SukoonMorningCapSuggestionV33(
        status: SukoonMorningCapStatusV33.insufficientEvidence,
        suggestedCapMinutes: kept,
        hardCapMinutes: hard,
        latestMinuteOfDay: latestMinuteOfDay,
        baseMinuteOfDay: base,
        confidencePermille: confidence.clamp(0, 1000),
        evidenceWeight: evidence,
        observationsCounted: counted,
        observationsIgnored: ignored,
        acceptingWeight: accepting,
        negativeWeight: negative,
        cappedByHardCap: false,
        cappedByLatest: base != null && room < hard && kept >= room,
        explanationAr:
            'لسه مفيش ردود فعل كفاية عشان نتعلّم حد تأخير شخصي — '
            'اللي اتسجل ${_arabicDigits(counted)} صباح بوزن '
            '${_arabicDecimal(evidence)} بعد ما القديم بيخف، '
            'والمحتاجينه ${_arabicDecimal(minEvidenceWeight)} على '
            'الأقل. فهنفضل على حد ${_arabicDigits(kept)} دقيقة '
            'لحد ما ردود فعلك تبان، ومش هنخمّن. والعاجل بيوصلك '
            'فورًا مهما كان الحد.',
      );
    }

    final double mean = weightedVote / evidence;
    final double variance = math.max(
      0,
      weightedVoteSq / evidence - mean * mean,
    );
    final double spread = math.sqrt(variance);
    final int rounded = (mean / 5).round() * 5;
    final bool cappedHard = rounded > hard;
    final bool cappedLatest = base != null && rounded > room && room <= hard;
    final int suggested = rounded.clamp(0, ceiling);
    final double evidenceFactor = evidence / (evidence + 2.5);
    final double agreement = 1 - math.min(1, spread / 30);
    final int confidence = (1000 * evidenceFactor * (0.5 + 0.5 * agreement))
        .round()
        .clamp(0, 1000);

    final StringBuffer why = StringBuffer()
      ..write(
        'اتعلمنا الحد من ${_arabicDigits(counted)} صباح مسجل: '
        'ردود قبول بوزن ${_arabicDecimal(accepting)} وردود رفض '
        'بوزن ${_arabicDecimal(negative)}، والقديم بيخف كل '
        '${_arabicDigits(halfLifeDays.round())} يوم. ',
      );
    if (suggested == 0) {
      why.write(
        'ردود فعلك بتقول إن التأخير نفسه مش مرحّب بيه، فالحد '
        'الشخصي صفر — الملخص يوصل في وقته من غير تأخير. ',
      );
    } else {
      why.write(
        'فالحد الشخصي المقترح ${_arabicDigits(suggested)} دقيقة '
        'بثقة ${_arabicDigits((confidence / 10).round())}٪. ',
      );
    }
    if (cappedHard) {
      why.write(
        'ردود فعلك كانت تسمح بأكتر، بس وقفنا عند الحد الصلب '
        '${_arabicDigits(hard)} دقيقة. ',
      );
    }
    if (cappedLatest) {
      why.write(
        'ووقفنا كمان عند آخر حد للملخص (${_clockLabel(latestMinuteOfDay)}) '
        'عشان ما يوصلش الضهر. ',
      );
    }
    if (ignored > 0) {
      why.write(
        'وتجاهلنا ${_arabicDigits(ignored)} سجل بتاريخ في '
        'المستقبل عشان ما يعلّمش الحد غلط. ',
      );
    }
    why.write('والعاجل بيوصلك فورًا مهما كان الحد — التأخير على الملخص بس.');

    return SukoonMorningCapSuggestionV33(
      status: SukoonMorningCapStatusV33.learned,
      suggestedCapMinutes: suggested,
      hardCapMinutes: hard,
      latestMinuteOfDay: latestMinuteOfDay,
      baseMinuteOfDay: base,
      confidencePermille: confidence,
      evidenceWeight: evidence,
      observationsCounted: counted,
      observationsIgnored: ignored,
      acceptingWeight: accepting,
      negativeWeight: negative,
      cappedByHardCap: cappedHard,
      cappedByLatest: cappedLatest,
      explanationAr: why.toString(),
    );
  }

  /// The shift a v32 sleep-linked [plan] may actually use under
  /// a learned [suggestion]: the plan's shift, held to the
  /// personal cap and to the room before ١١:٠٠. Never negative,
  /// never past the latest landing.
  int cappedShiftForPlan(
    SukoonSleepLinkedSummaryPlanV32 plan,
    SukoonMorningCapSuggestionV33 suggestion,
  ) {
    int shift = math.min(plan.shiftMinutes, suggestion.suggestedCapMinutes);
    shift = math.min(shift, math.max(0, hardCapMinutes));
    final int? baseHour = plan.baseHour;
    if (baseHour != null) {
      final int base = baseHour * 60 + (plan.baseMinute ?? 0);
      shift = math.min(shift, roomBeforeLatest(base));
    }
    return math.max(0, shift);
  }

  /// Delivery decision for one item. Urgent delivers immediately
  /// under every cap and every schedule — that branch reads no
  /// other input, so nothing can accidentally hold it back.
  SukoonMorningDeliveryDecisionV33 decideDelivery({
    required bool urgent,
    SukoonSleepLinkedSummaryPlanV32? plan,
    SukoonMorningCapSuggestionV33? suggestion,
  }) {
    if (urgent) {
      return const SukoonMorningDeliveryDecisionV33(
        urgent: true,
        deliverImmediately: true,
        summaryMinuteOfDay: null,
        reasonAr:
            'ده عاجل، فبيوصلك فورًا — حد التأخير ووقت الملخص '
            'وساعات الهدوء ما بيأخروش العاجل أبدًا.',
      );
    }
    int? landing;
    if (plan != null && plan.baseHour != null) {
      final int base = plan.baseHour! * 60 + (plan.baseMinute ?? 0);
      final int shift = suggestion == null
          ? plan.shiftMinutes
          : cappedShiftForPlan(plan, suggestion);
      landing = math.min(base + shift, latestMinuteOfDay);
      if (base > latestMinuteOfDay) landing = base;
    }
    return SukoonMorningDeliveryDecisionV33(
      urgent: false,
      deliverImmediately: false,
      summaryMinuteOfDay: landing,
      reasonAr: landing == null
          ? 'ده مش عاجل، فهيستنى ملخص الصبح في وقته الشخصي.'
          : 'ده مش عاجل، فهيوصلك مع ملخص الصبح الساعة '
                '${_clockLabel(landing)} — التأخير على الملخص بس.',
    );
  }
}

// ===========================================================================
// 1b. Island + voice schedule plan (pure plan, host adapter seam)
// ===========================================================================

/// Where a morning is in its island/voice schedule at one minute.
enum SukoonIslandVoicePhaseV33 {
  /// Before the island pill is due.
  waiting,

  /// The island pill is showing (silently, if in quiet hours).
  islandPill,

  /// The voice summary is due now.
  voiceDue,

  /// Summary landed but voice is held by quiet hours.
  quietHold,

  /// Pill hidden and voice done or skipped: morning over.
  done,
}

extension SukoonIslandVoicePhaseV33X on SukoonIslandVoicePhaseV33 {
  String get labelAr => switch (this) {
    SukoonIslandVoicePhaseV33.waiting => 'لسه بدري على الملخص',
    SukoonIslandVoicePhaseV33.islandPill => 'حبة الجزيرة ظاهرة',
    SukoonIslandVoicePhaseV33.voiceDue => 'وقت الملخص بالصوت',
    SukoonIslandVoicePhaseV33.quietHold => 'الصوت مستني نهاية الهدوء',
    SukoonIslandVoicePhaseV33.done => 'ملخص الصبح خلص',
  };
}

/// One morning's island + voice schedule, as a pure plan: when
/// the island pill shows and hides, when the voice summary is
/// due, and how quiet hours bent those times. The plan performs
/// nothing — a host adapter schedules/notifies/speaks, or not.
///
/// Quiet respect, stated: the pill is visual and may show during
/// quiet hours, but it never leads into them early — if its lead
/// time falls in quiet, it shows at the summary time instead.
/// Voice never speaks in quiet hours: it defers to the end of
/// quiet, and if that would land after the latest summary time
/// (١١:٠٠) it is skipped for the morning and says so. Urgent
/// items bypass pill, voice and quiet alike, immediately.
@immutable
class SukoonIslandVoiceSchedulePlanV33 {
  const SukoonIslandVoiceSchedulePlanV33({
    required this.channelLabelAr,
    required this.summaryMinuteOfDay,
    required this.islandShowMinuteOfDay,
    required this.islandHideMinuteOfDay,
    required this.voiceMinuteOfDay,
    required this.quietStartMinuteOfDay,
    required this.quietEndMinuteOfDay,
    required this.islandEnabled,
    required this.voiceEnabled,
    required this.voiceDeferredByQuiet,
    required this.voiceSkippedByQuiet,
    required this.islandDelayedByQuiet,
    required this.explanationAr,
  });

  final String channelLabelAr;

  /// When the summary itself lands (v32 plan, personal cap held).
  final int summaryMinuteOfDay;

  /// Island pill show/hide minutes; null when island is off.
  final int? islandShowMinuteOfDay;
  final int? islandHideMinuteOfDay;

  /// When the voice summary is due; null when voice is off or
  /// quiet hours pushed it past the latest summary time.
  final int? voiceMinuteOfDay;

  /// Quiet window as given (may wrap past midnight).
  final int quietStartMinuteOfDay;
  final int quietEndMinuteOfDay;
  final bool islandEnabled;
  final bool voiceEnabled;
  final bool voiceDeferredByQuiet;
  final bool voiceSkippedByQuiet;
  final bool islandDelayedByQuiet;
  final String explanationAr;

  /// Urgent always bypasses this whole plan. A constant, so no
  /// host reading of the plan can talk itself out of it.
  bool get urgentBypassesAll => true;

  bool get hasVoice => voiceMinuteOfDay != null;
  bool get hasIsland => islandShowMinuteOfDay != null;

  /// Is [minuteOfDay] inside the quiet window? A window whose
  /// start equals its end is no quiet at all; a start after the
  /// end wraps past midnight (٢٢:٠٠ → ٧:٠٠).
  bool isQuietAt(int minuteOfDay) {
    final int m = ((minuteOfDay % 1440) + 1440) % 1440;
    final int s = ((quietStartMinuteOfDay % 1440) + 1440) % 1440;
    final int e = ((quietEndMinuteOfDay % 1440) + 1440) % 1440;
    if (s == e) return false;
    if (s < e) return m >= s && m < e;
    return m >= s || m < e;
  }

  /// Schedule phase at [minuteOfDay] (same morning; minutes are
  /// compared on the clock face, no date arithmetic invented).
  SukoonIslandVoicePhaseV33 phaseAt(int minuteOfDay) {
    final int m = ((minuteOfDay % 1440) + 1440) % 1440;
    final int? voice = voiceMinuteOfDay;
    if (voice != null && m >= voice && m < voice + 15) {
      return SukoonIslandVoicePhaseV33.voiceDue;
    }
    if (voiceDeferredByQuiet &&
        voice != null &&
        m >= summaryMinuteOfDay &&
        m < voice) {
      return SukoonIslandVoicePhaseV33.quietHold;
    }
    final int? show = islandShowMinuteOfDay;
    final int? hide = islandHideMinuteOfDay;
    if (show != null && hide != null && m >= show && m < hide) {
      return SukoonIslandVoicePhaseV33.islandPill;
    }
    final int end = math.max(
      hide ?? summaryMinuteOfDay,
      voice == null ? summaryMinuteOfDay : voice + 15,
    );
    if (m >= end) return SukoonIslandVoicePhaseV33.done;
    if (m >= summaryMinuteOfDay && voice == null) {
      return SukoonIslandVoicePhaseV33.done;
    }
    return SukoonIslandVoicePhaseV33.waiting;
  }

  String get summaryLabelAr => _clockLabel(summaryMinuteOfDay);
  String get islandLabelAr => islandShowMinuteOfDay == null
      ? 'الجزيرة مقفولة'
      : 'من ${_clockLabel(islandShowMinuteOfDay!)} لـ'
            '${_clockLabel(islandHideMinuteOfDay ?? islandShowMinuteOfDay!)}';
  String get voiceLabelAr => voiceMinuteOfDay == null
      ? (voiceEnabled ? 'الصوت اتلغى النهاردة عشان الهدوء' : 'الصوت مقفول')
      : _clockLabel(voiceMinuteOfDay!);
  String get quietLabelAr =>
      'من ${_clockLabel(quietStartMinuteOfDay)} لـ${_clockLabel(quietEndMinuteOfDay)}';

  List<String> get copyLines => <String>[
    'جدول الجزيرة والصوت — $channelLabelAr',
    'الملخص: $summaryLabelAr',
    explanationAr,
    'حبة الجزيرة: $islandLabelAr',
    'الملخص بالصوت: $voiceLabelAr',
    'ساعات الهدوء: $quietLabelAr',
    'العاجل بيوصلك فورًا بره الجدول ده كله',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'channelLabelAr': channelLabelAr,
    'summaryMinuteOfDay': summaryMinuteOfDay,
    'islandShowMinuteOfDay': islandShowMinuteOfDay,
    'islandHideMinuteOfDay': islandHideMinuteOfDay,
    'voiceMinuteOfDay': voiceMinuteOfDay,
    'quietStartMinuteOfDay': quietStartMinuteOfDay,
    'quietEndMinuteOfDay': quietEndMinuteOfDay,
    'islandEnabled': islandEnabled,
    'voiceEnabled': voiceEnabled,
    'voiceDeferredByQuiet': voiceDeferredByQuiet,
    'voiceSkippedByQuiet': voiceSkippedByQuiet,
    'islandDelayedByQuiet': islandDelayedByQuiet,
    'urgentBypassesAll': urgentBypassesAll,
    'explanationAr': explanationAr,
  };

  factory SukoonIslandVoiceSchedulePlanV33.fromJson(
    Map<String, Object?> json,
  ) => SukoonIslandVoiceSchedulePlanV33(
    channelLabelAr: json['channelLabelAr']! as String,
    summaryMinuteOfDay: (json['summaryMinuteOfDay']! as num).toInt(),
    islandShowMinuteOfDay: (json['islandShowMinuteOfDay'] as num?)?.toInt(),
    islandHideMinuteOfDay: (json['islandHideMinuteOfDay'] as num?)?.toInt(),
    voiceMinuteOfDay: (json['voiceMinuteOfDay'] as num?)?.toInt(),
    quietStartMinuteOfDay: (json['quietStartMinuteOfDay']! as num).toInt(),
    quietEndMinuteOfDay: (json['quietEndMinuteOfDay']! as num).toInt(),
    islandEnabled: json['islandEnabled']! as bool,
    voiceEnabled: json['voiceEnabled']! as bool,
    voiceDeferredByQuiet: json['voiceDeferredByQuiet']! as bool,
    voiceSkippedByQuiet: json['voiceSkippedByQuiet']! as bool,
    islandDelayedByQuiet: json['islandDelayedByQuiet']! as bool,
    explanationAr: json['explanationAr']! as String,
  );

  String exportJson() => jsonEncode(toJson());

  /// Sample plan through the real scheduler (labelled sample
  /// data in the demo): ٨:٠٠ summary, quiet until ٧:٣٠.
  factory SukoonIslandVoiceSchedulePlanV33.demo() =>
      const SukoonIslandVoiceSchedulerV33().plan(
        channelLabelAr: 'عروض المتجر',
        summaryMinuteOfDay: 8 * 60,
        quietStartMinuteOfDay: 22 * 60,
        quietEndMinuteOfDay: 7 * 60 + 30,
      );
}

/// Builds [SukoonIslandVoiceSchedulePlanV33] from a summary
/// landing time — directly, or from a v32 sleep-linked plan held
/// to a learned personal cap.
class SukoonIslandVoiceSchedulerV33 {
  const SukoonIslandVoiceSchedulerV33({
    this.islandLeadMinutes = 10,
    this.islandHoldMinutes = 20,
    this.voiceDelayMinutes = 2,
    this.latestMinuteOfDay = 11 * 60,
  });

  /// Pill shows this long before the summary (quiet permitting).
  final int islandLeadMinutes;

  /// Pill stays this long after the summary lands.
  final int islandHoldMinutes;

  /// Voice follows the summary by this long (quiet permitting).
  final int voiceDelayMinutes;

  /// Voice never lands after this minute (660 = 11:00); quiet
  /// pushing past it skips the voice for the morning.
  final int latestMinuteOfDay;

  SukoonIslandVoiceSchedulePlanV33 plan({
    required String channelLabelAr,
    required int summaryMinuteOfDay,
    int quietStartMinuteOfDay = 22 * 60,
    int quietEndMinuteOfDay = 7 * 60,
    bool islandEnabled = true,
    bool voiceEnabled = true,
  }) {
    final int summary = ((summaryMinuteOfDay % 1440) + 1440) % 1440;
    final int qStart = ((quietStartMinuteOfDay % 1440) + 1440) % 1440;
    final int qEnd = ((quietEndMinuteOfDay % 1440) + 1440) % 1440;

    bool quietAt(int m) {
      final int mm = ((m % 1440) + 1440) % 1440;
      if (qStart == qEnd) return false;
      if (qStart < qEnd) return mm >= qStart && mm < qEnd;
      return mm >= qStart || mm < qEnd;
    }

    // Island pill: lead in, unless the lead falls in quiet — then
    // it shows silently at the summary time, never early into a
    // quiet room.
    int? show;
    int? hide;
    bool islandDelayed = false;
    if (islandEnabled) {
      final int leadAt = summary - math.max(0, islandLeadMinutes);
      if (leadAt < summary && quietAt(leadAt) && !quietAt(summary)) {
        show = summary;
        islandDelayed = true;
      } else if (leadAt < summary && quietAt(leadAt) && quietAt(summary)) {
        show = summary;
        islandDelayed = true;
      } else {
        show = math.max(0, leadAt);
      }
      hide = math.min(1439, summary + math.max(0, islandHoldMinutes));
      if (hide <= show) hide = math.min(1439, show + 1);
    }

    // Voice: after the summary, never inside quiet. Defer to
    // quiet end; past the latest summary time, skip honestly.
    int? voice;
    bool deferred = false;
    bool skipped = false;
    if (voiceEnabled) {
      int due = summary + math.max(0, voiceDelayMinutes);
      if (quietAt(due)) {
        deferred = true;
        // Next quiet end at or after due, on the clock face.
        due = qEnd;
        if (due <= summary && qStart > qEnd) {
          // Wrapped window ending this morning: qEnd is the end.
          due = qEnd;
        }
        if (due < summary) {
          // Quiet ends before the summary even lands on the clock
          // face (evening quiet): voice cannot precede summary.
          due = summary + math.max(0, voiceDelayMinutes);
          deferred = quietAt(due);
          if (deferred) {
            skipped = true;
            voice = null;
          }
        }
      }
      if (!skipped && voice == null) {
        if (due > latestMinuteOfDay && summary <= latestMinuteOfDay) {
          skipped = true;
          deferred = false;
          voice = null;
        } else {
          voice = due;
        }
      }
    }

    final StringBuffer why = StringBuffer()
      ..write('ملخص «$channelLabelAr» هيوصل ${_clockLabel(summary)}. ');
    if (!islandEnabled) {
      why.write('حبة الجزيرة مقفولة، فمفيش ظهور قبل الملخص. ');
    } else if (islandDelayed) {
      why.write(
        'حبة الجزيرة هتظهر ${_clockLabel(show!)} مع الملخص نفسه، '
        'مش قبله، عشان ما تدخلش بدري على ساعات الهدوء '
        '(${_clockLabel(qStart)} لـ${_clockLabel(qEnd)}). ',
      );
    } else {
      why.write(
        'حبة الجزيرة هتظهر ${_clockLabel(show!)}، قبل الملخص بـ'
        '${_arabicDigits(math.max(0, islandLeadMinutes))} دقيقة، '
        'وتختفي ${_clockLabel(hide!)}. ',
      );
    }
    if (!voiceEnabled) {
      why.write('الملخص بالصوت مقفول. ');
    } else if (skipped) {
      why.write(
        'والصوت اتلغى النهاردة: ساعات الهدوء كانت هتأخره بره وقت ملخص الصبح '
        '(${_clockLabel(latestMinuteOfDay)})، وملخص صوت يوصل '
        'الضهر مش ملخص صبح. الملخص المكتوب واصل في وقته. ',
      );
    } else if (deferred) {
      why.write(
        'والملخص بالصوت هيتأخر لحد ${_clockLabel(voice!)}، نهاية '
        'ساعات الهدوء — الصوت ما بيتكلمش في الهدوء. ',
      );
    } else {
      why.write('والملخص بالصوت الساعة ${_clockLabel(voice!)}. ');
    }
    why.write('والعاجل بره الجدول ده كله: بيوصلك فورًا مهما كانت الساعة.');

    return SukoonIslandVoiceSchedulePlanV33(
      channelLabelAr: channelLabelAr,
      summaryMinuteOfDay: summary,
      islandShowMinuteOfDay: show,
      islandHideMinuteOfDay: hide,
      voiceMinuteOfDay: voice,
      quietStartMinuteOfDay: qStart,
      quietEndMinuteOfDay: qEnd,
      islandEnabled: islandEnabled,
      voiceEnabled: voiceEnabled,
      voiceDeferredByQuiet: deferred && voice != null,
      voiceSkippedByQuiet: skipped,
      islandDelayedByQuiet: islandDelayed,
      explanationAr: why.toString(),
    );
  }

  /// Plans from a v32 sleep-linked [summaryPlan], optionally held
  /// to a learned [cap]. A plan with no time invents none: this
  /// throws [ArgumentError] with an Arabic reason, because a
  /// schedule around an unknown summary time would be fiction.
  SukoonIslandVoiceSchedulePlanV33 planForSummary(
    SukoonSleepLinkedSummaryPlanV32 summaryPlan, {
    SukoonMorningCapSuggestionV33? cap,
    SukoonMorningDelayLearnerV33 learner = const SukoonMorningDelayLearnerV33(),
    int quietStartMinuteOfDay = 22 * 60,
    int quietEndMinuteOfDay = 7 * 60,
    bool islandEnabled = true,
    bool voiceEnabled = true,
  }) {
    if (summaryPlan.baseHour == null || summaryPlan.adjustedHour == null) {
      throw ArgumentError(
        'مفيش وقت ملخص معروف لسه عشان نعمل جدول جزيرة وصوت — '
        '${summaryPlan.explanationAr}',
      );
    }
    final int base = summaryPlan.baseHour! * 60 + (summaryPlan.baseMinute ?? 0);
    final int shift = cap == null
        ? summaryPlan.shiftMinutes
        : learner.cappedShiftForPlan(summaryPlan, cap);
    int landing = base + shift;
    if (base <= latestMinuteOfDay) {
      landing = math.min(landing, latestMinuteOfDay);
    }
    return plan(
      channelLabelAr: summaryPlan.channelLabelAr,
      summaryMinuteOfDay: landing,
      quietStartMinuteOfDay: quietStartMinuteOfDay,
      quietEndMinuteOfDay: quietEndMinuteOfDay,
      islandEnabled: islandEnabled,
      voiceEnabled: voiceEnabled,
    );
  }
}

/// What a host scheduler reports back after being handed a plan.
@immutable
class SukoonIslandVoiceScheduleResultV33 {
  const SukoonIslandVoiceScheduleResultV33({
    required this.scheduled,
    required this.simulated,
    required this.adapterId,
    required this.explanationAr,
  });

  /// True only when a real host scheduler accepted the plan.
  /// The bundled mock never claims this.
  final bool scheduled;

  /// True when nothing was scheduled and this is a rehearsal.
  final bool simulated;
  final String adapterId;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'scheduled': scheduled,
    'simulated': simulated,
    'adapterId': adapterId,
    'explanationAr': explanationAr,
  };
}

/// The seam between this library and the host's scheduler: the
/// host implements island display, notifications and voice. This
/// library writes the plan; it schedules and speaks nothing.
abstract interface class SukoonIslandVoiceScheduleAdapterV33 {
  Future<SukoonIslandVoiceScheduleResultV33> schedule(
    SukoonIslandVoiceSchedulePlanV33 plan,
  );
}

/// Reference adapter for tests and demos: records every plan and
/// reports, honestly, that it scheduled nothing.
class SukoonMockIslandVoiceScheduleAdapterV33
    implements SukoonIslandVoiceScheduleAdapterV33 {
  SukoonMockIslandVoiceScheduleAdapterV33();

  final List<SukoonIslandVoiceSchedulePlanV33> plans =
      <SukoonIslandVoiceSchedulePlanV33>[];

  @override
  Future<SukoonIslandVoiceScheduleResultV33> schedule(
    SukoonIslandVoiceSchedulePlanV33 plan,
  ) async {
    plans.add(plan);
    return SukoonIslandVoiceScheduleResultV33(
      scheduled: false,
      simulated: true,
      adapterId: 'mock',
      explanationAr:
          'ده محوّل تجريبي: سجّل جدول «${plan.channelLabelAr}» '
          '(ملخص ${plan.summaryLabelAr}، صوت ${plan.voiceLabelAr}) '
          'وما جدوَلش حاجة فعلًا. الجدولة والنطق على التطبيق '
          'المضيف.',
    );
  }
}

// ===========================================================================
// 2. Duet karaoke from the alignment (+ DAW project export)
// ===========================================================================

/// One karaoke word: its span on the reference timeline. Word
/// timing inside a line is distributed by word length — an
/// estimate from the line's measured span, labelled as such on
/// the line, never presented as a measurement.
@immutable
class SukoonKaraokeWordV33 {
  const SukoonKaraokeWordV33({
    required this.text,
    required this.startMs,
    required this.endMs,
    required this.lineIndex,
    required this.wordIndex,
    required this.sectionId,
  });

  final String text;
  final double startMs;
  final double endMs;
  final int lineIndex;

  /// Index inside its line.
  final int wordIndex;
  final String sectionId;

  double get durationMs => math.max(0, endMs - startMs);

  Map<String, Object?> toJson() => <String, Object?>{
    'text': text,
    'startMs': _round3(startMs),
    'endMs': _round3(endMs),
    'lineIndex': lineIndex,
    'wordIndex': wordIndex,
    'sectionId': sectionId,
  };

  factory SukoonKaraokeWordV33.fromJson(Map<String, Object?> json) =>
      SukoonKaraokeWordV33(
        text: json['text']! as String,
        startMs: (json['startMs']! as num).toDouble(),
        endMs: (json['endMs']! as num).toDouble(),
        lineIndex: (json['lineIndex']! as num).toInt(),
        wordIndex: (json['wordIndex']! as num).toInt(),
        sectionId: json['sectionId']! as String,
      );
}

/// One karaoke line: text, span, its words, and the section it
/// belongs to with that section's alignment offset, so a host
/// singing the guest side can shift by [sectionOffsetMs].
@immutable
class SukoonKaraokeLineV33 {
  const SukoonKaraokeLineV33({
    required this.index,
    required this.sectionId,
    required this.sectionLabelAr,
    required this.text,
    required this.startMs,
    required this.endMs,
    required this.words,
    required this.sectionOffsetMs,
    required this.wordTimingEstimated,
  });

  final int index;
  final String sectionId;
  final String sectionLabelAr;
  final String text;
  final double startMs;
  final double endMs;
  final List<SukoonKaraokeWordV33> words;

  /// The section's local guest offset from the alignment (guest
  /// minus reference, ms); 0 when the section had no fit.
  final double sectionOffsetMs;

  /// Always true from this builder: words are distributed inside
  /// the line, not measured. Kept as a field so a host with real
  /// word timing can say so in the same shape.
  final bool wordTimingEstimated;

  double get durationMs => math.max(0, endMs - startMs);

  Map<String, Object?> toJson() => <String, Object?>{
    'index': index,
    'sectionId': sectionId,
    'sectionLabelAr': sectionLabelAr,
    'text': text,
    'startMs': _round3(startMs),
    'endMs': _round3(endMs),
    'sectionOffsetMs': _round3(sectionOffsetMs),
    'wordTimingEstimated': wordTimingEstimated,
    'words': words.map((SukoonKaraokeWordV33 w) => w.toJson()).toList(),
  };

  factory SukoonKaraokeLineV33.fromJson(Map<String, Object?> json) =>
      SukoonKaraokeLineV33(
        index: (json['index']! as num).toInt(),
        sectionId: json['sectionId']! as String,
        sectionLabelAr: json['sectionLabelAr']! as String,
        text: json['text']! as String,
        startMs: (json['startMs']! as num).toDouble(),
        endMs: (json['endMs']! as num).toDouble(),
        sectionOffsetMs: (json['sectionOffsetMs']! as num).toDouble(),
        wordTimingEstimated: json['wordTimingEstimated']! as bool,
        words: <SukoonKaraokeWordV33>[
          for (final Object? row in json['words']! as List<Object?>)
            SukoonKaraokeWordV33.fromJson(row! as Map<String, Object?>),
        ],
      );
}

/// Where a playback position sits in the karaoke track.
enum SukoonKaraokePhaseV33 {
  /// Before the first line starts.
  beforeFirst,

  /// Inside a line (a word may be current).
  singing,

  /// Between lines: previous sung, next not started.
  betweenLines,

  /// At or after the last line's end.
  finished,

  /// The track has no lines at all.
  empty,
}

extension SukoonKaraokePhaseV33X on SukoonKaraokePhaseV33 {
  String get labelAr => switch (this) {
    SukoonKaraokePhaseV33.beforeFirst => 'لسه ما بدأش الغنا',
    SukoonKaraokePhaseV33.singing => 'بيتغنى دلوقتي',
    SukoonKaraokePhaseV33.betweenLines => 'بين سطرين',
    SukoonKaraokePhaseV33.finished => 'الأغنية خلصت',
    SukoonKaraokePhaseV33.empty => 'مفيش كلمات أصلًا',
  };
}

/// The karaoke cursor at one position: current line/word, the
/// next line, progress inside the line, and how much of the song
/// is sung — in permille of words, so it is exact and testable.
@immutable
class SukoonKaraokePositionV33 {
  const SukoonKaraokePositionV33({
    required this.positionMs,
    required this.phase,
    required this.lineIndex,
    required this.wordIndex,
    required this.line,
    required this.word,
    required this.nextLine,
    required this.lineProgressPermille,
    required this.sungPermille,
    required this.wordsSung,
    required this.totalWords,
    required this.statusAr,
  });

  final double positionMs;
  final SukoonKaraokePhaseV33 phase;

  /// Current line index; -1 before the first line, the last
  /// line's index once finished, -1 when empty.
  final int lineIndex;

  /// Current word index inside [line]; -1 when no word is
  /// current (before/between/after).
  final int wordIndex;
  final SukoonKaraokeLineV33? line;
  final SukoonKaraokeWordV33? word;
  final SukoonKaraokeLineV33? nextLine;

  /// 0..1000 through the current line; 0 outside a line, 1000
  /// once finished.
  final int lineProgressPermille;

  /// 0..1000 of all words sung, counting the current word's
  /// elapsed fraction. 0 before the first word, 1000 at the end.
  final int sungPermille;

  /// Words fully sung at this position.
  final int wordsSung;
  final int totalWords;
  final String statusAr;

  String get sungLabelAr =>
      'اتغنى ${_arabicDigits((sungPermille / 10).round())}٪ '
      '(${_arabicDigits(wordsSung)} من ${_arabicDigits(totalWords)} كلمة)';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'positionMs': _round3(positionMs),
    'phase': phase.name,
    'lineIndex': lineIndex,
    'wordIndex': wordIndex,
    'lineProgressPermille': lineProgressPermille,
    'sungPermille': sungPermille,
    'wordsSung': wordsSung,
    'totalWords': totalWords,
    'statusAr': statusAr,
  };
}

/// A whole karaoke track built from an alignment: ordered lines
/// with word timing, ready for a host player to query per frame
/// with [positionAt]. Pure lookup — no player, no clock of its
/// own; the host feeds positions in.
@immutable
class SukoonKaraokeTrackV33 {
  const SukoonKaraokeTrackV33({
    required this.titleAr,
    required this.lines,
    required this.durationMs,
    required this.explanationAr,
    required this.warningsAr,
  });

  final String titleAr;
  final List<SukoonKaraokeLineV33> lines;

  /// End of the last line (or the host's song duration when it
  /// is longer); 0 when there are no lines.
  final double durationMs;
  final String explanationAr;
  final List<String> warningsAr;

  bool get isEmpty => lines.isEmpty;
  int get totalWords =>
      lines.fold(0, (int s, SukoonKaraokeLineV33 l) => s + l.words.length);

  /// The line current at [positionMs], or null before the first
  /// line / between lines / when empty. The last line stays
  /// current at its exact end instant only through [positionAt]'s
  /// finished phase; here, at/after its end is null.
  SukoonKaraokeLineV33? lineAt(double positionMs) {
    for (final SukoonKaraokeLineV33 l in lines) {
      if (positionMs >= l.startMs && positionMs < l.endMs) return l;
    }
    return null;
  }

  /// The word current at [positionMs], or null outside words.
  SukoonKaraokeWordV33? wordAt(double positionMs) {
    final SukoonKaraokeLineV33? line = lineAt(positionMs);
    if (line == null) return null;
    for (final SukoonKaraokeWordV33 w in line.words) {
      if (positionMs >= w.startMs && positionMs < w.endMs) return w;
    }
    return null;
  }

  /// Full cursor at [positionMs]: phase, line/word, next line,
  /// line progress and sung permille.
  SukoonKaraokePositionV33 positionAt(double positionMs) {
    final int total = totalWords;
    if (lines.isEmpty) {
      return SukoonKaraokePositionV33(
        positionMs: positionMs,
        phase: SukoonKaraokePhaseV33.empty,
        lineIndex: -1,
        wordIndex: -1,
        line: null,
        word: null,
        nextLine: null,
        lineProgressPermille: 0,
        sungPermille: 0,
        wordsSung: 0,
        totalWords: 0,
        statusAr:
            'مفيش كلمات في التراك ده — الكاراوكي محتاج كلمات '
            'متزامنة من عندك، واحنا ما بنخترعش كلمات.',
      );
    }
    final SukoonKaraokeLineV33 first = lines.first;
    final SukoonKaraokeLineV33 last = lines.last;
    if (positionMs < first.startMs) {
      return SukoonKaraokePositionV33(
        positionMs: positionMs,
        phase: SukoonKaraokePhaseV33.beforeFirst,
        lineIndex: -1,
        wordIndex: -1,
        line: null,
        word: null,
        nextLine: first,
        lineProgressPermille: 0,
        sungPermille: 0,
        wordsSung: 0,
        totalWords: total,
        statusAr:
            'لسه ما بدأش الغنا — أول سطر «${first.text}» عند '
            '${_arabicDecimal(first.startMs / 1000)} ثانية.',
      );
    }
    if (positionMs >= last.endMs) {
      return SukoonKaraokePositionV33(
        positionMs: positionMs,
        phase: SukoonKaraokePhaseV33.finished,
        lineIndex: last.index,
        wordIndex: -1,
        line: last,
        word: null,
        nextLine: null,
        lineProgressPermille: 1000,
        sungPermille: total == 0 ? 0 : 1000,
        wordsSung: total,
        totalWords: total,
        statusAr:
            'الأغنية خلصت — اتغنى ${_arabicDigits(total)} كلمة '
            'من ${_arabicDigits(total)}.',
      );
    }
    // Words fully sung + current-word fraction, across all lines.
    int sung = 0;
    double sungFraction = 0;
    SukoonKaraokeLineV33? current;
    SukoonKaraokeWordV33? currentWord;
    SukoonKaraokeLineV33? next;
    for (final SukoonKaraokeLineV33 l in lines) {
      if (positionMs >= l.endMs) {
        sung += l.words.length;
        sungFraction += l.words.length;
        continue;
      }
      if (positionMs >= l.startMs) {
        current = l;
        for (final SukoonKaraokeWordV33 w in l.words) {
          if (positionMs >= w.endMs) {
            sung++;
            sungFraction += 1;
          } else if (positionMs >= w.startMs) {
            currentWord = w;
            sungFraction += w.durationMs <= 0
                ? 0
                : (positionMs - w.startMs) / w.durationMs;
          }
        }
      } else {
        next ??= l;
      }
    }
    if (current == null) {
      // Between lines: next is the first line still ahead.
      final SukoonKaraokeLineV33 upcoming = next ?? last;
      return SukoonKaraokePositionV33(
        positionMs: positionMs,
        phase: SukoonKaraokePhaseV33.betweenLines,
        lineIndex: upcoming.index - 1,
        wordIndex: -1,
        line: null,
        word: null,
        nextLine: upcoming,
        lineProgressPermille: 0,
        sungPermille: total == 0
            ? 0
            : (1000 * sungFraction / total).round().clamp(0, 1000),
        wordsSung: sung,
        totalWords: total,
        statusAr:
            'بين سطرين — اللي جاي «${upcoming.text}» '
            '(${upcoming.sectionLabelAr}) عند '
            '${_arabicDecimal(upcoming.startMs / 1000)} ثانية.',
      );
    }
    final SukoonKaraokeLineV33 line = current;
    final int linePermille = line.durationMs <= 0
        ? 1000
        : (1000 * (positionMs - line.startMs) / line.durationMs).round().clamp(
            0,
            1000,
          );
    final SukoonKaraokeLineV33? following = line.index + 1 < lines.length
        ? lines[line.index + 1]
        : null;
    return SukoonKaraokePositionV33(
      positionMs: positionMs,
      phase: SukoonKaraokePhaseV33.singing,
      lineIndex: line.index,
      wordIndex: currentWord?.wordIndex ?? -1,
      line: line,
      word: currentWord,
      nextLine: following,
      lineProgressPermille: linePermille,
      sungPermille: total == 0
          ? 0
          : (1000 * sungFraction / total).round().clamp(0, 1000),
      wordsSung: sung,
      totalWords: total,
      statusAr:
          'بيتغنى دلوقتي من ${line.sectionLabelAr}: «${line.text}»'
          '${currentWord == null ? '' : ' — الكلمة الحالية «${currentWord.text}»'}.',
    );
  }

  List<String> get copyLines => <String>[
    'كاراوكي الدويتو — $titleAr',
    explanationAr,
    for (final SukoonKaraokeLineV33 l in lines)
      '${l.sectionLabelAr}: ${l.text}',
    ...warningsAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'titleAr': titleAr,
    'durationMs': _round3(durationMs),
    'explanationAr': explanationAr,
    'warningsAr': warningsAr,
    'lines': lines.map((SukoonKaraokeLineV33 l) => l.toJson()).toList(),
  };

  factory SukoonKaraokeTrackV33.fromJson(Map<String, Object?> json) =>
      SukoonKaraokeTrackV33(
        titleAr: json['titleAr']! as String,
        durationMs: (json['durationMs']! as num).toDouble(),
        explanationAr: json['explanationAr']! as String,
        warningsAr: <String>[
          for (final Object? w in json['warningsAr']! as List<Object?>)
            w! as String,
        ],
        lines: <SukoonKaraokeLineV33>[
          for (final Object? row in json['lines']! as List<Object?>)
            SukoonKaraokeLineV33.fromJson(row! as Map<String, Object?>),
        ],
      );

  String exportJson() => jsonEncode(toJson());

  /// Sample track through the real builder (labelled sample data
  /// in the demo): the v32 demo alignment as karaoke.
  factory SukoonKaraokeTrackV33.demo() => const SukoonDuetKaraokeBuilderV33()
      .build(alignment: SukoonLyricsAlignmentV32.demo());
}

/// Builds karaoke from a v32 lyrics alignment (or parsed lyrics
/// alone). Line spans come from the LRC stamps: a line runs from
/// its stamp to the next line's stamp, the last line of a section
/// to the section's end. Words split the line span in proportion
/// to their length (longer words get more time), with the last
/// word ending exactly at the line end. That distribution is an
/// estimate and every line says so; a host with measured word
/// timing should feed its own lines in the same shape.
///
/// The alignment contributes each section's local guest offset
/// per line, and its honesty: an alignment with insufficient
/// data still yields karaoke on the reference timeline, with a
/// warning that guest offsets are not trustworthy yet.
class SukoonDuetKaraokeBuilderV33 {
  const SukoonDuetKaraokeBuilderV33({this.minLineMs = 400});

  /// A line shorter than this is stretched to it when the next
  /// stamp allows, so words stay singable; never past the next
  /// line's start.
  final double minLineMs;

  SukoonKaraokeTrackV33 build({
    required SukoonLyricsAlignmentV32 alignment,
    double? songDurationMs,
  }) {
    final Map<String, double> offsets = <String, double>{
      for (final SukoonDuetSegmentAlignment s in alignment.segmented.segments)
        s.segment.id: s.localOffsetMs,
    };
    final List<String> warnings = <String>[
      ...alignment.parsed.warningsAr,
      if (!alignment.sufficientData)
        'المحاذاة نفسها لسه بياناتها قليلة، فإزاحات الضيف لكل '
            'جزء مش موثوقة لسه — الكاراوكي شغال على خط الأساسي.',
    ];
    return _build(
      parsed: alignment.parsed,
      offsetsBySection: offsets,
      songDurationMs: songDurationMs,
      warnings: warnings,
    );
  }

  /// Karaoke from parsed lyrics without an alignment: offsets
  /// are honestly zero and the track says no fit was used.
  SukoonKaraokeTrackV33 buildFromParsed(
    SukoonParsedLyricsV32 parsed, {
    double? songDurationMs,
  }) => _build(
    parsed: parsed,
    offsetsBySection: const <String, double>{},
    songDurationMs: songDurationMs,
    warnings: <String>[
      ...parsed.warningsAr,
      'الكاراوكي ده من الكلمات بس، من غير محاذاة دويتو — '
          'إزاحات الضيف صفر لحد ما تتعمل محاذاة.',
    ],
  );

  SukoonKaraokeTrackV33 _build({
    required SukoonParsedLyricsV32 parsed,
    required Map<String, double> offsetsBySection,
    required double? songDurationMs,
    required List<String> warnings,
  }) {
    final List<SukoonLyricLineV32> flat = parsed.lines;
    final Map<String, SukoonLyricSectionV32> sectionById =
        <String, SukoonLyricSectionV32>{
          for (final SukoonLyricSectionV32 s in parsed.sections) s.id: s,
        };
    final List<SukoonKaraokeLineV33> lines = <SukoonKaraokeLineV33>[];
    for (int i = 0; i < flat.length; i++) {
      final SukoonLyricLineV32 raw = flat[i];
      final SukoonLyricSectionV32? section = sectionById[raw.sectionId];
      double end;
      if (i + 1 < flat.length) {
        end = flat[i + 1].atMs;
      } else if (section != null && section.endMs > raw.atMs) {
        end = section.endMs;
      } else if (songDurationMs != null && songDurationMs > raw.atMs) {
        end = songDurationMs;
      } else {
        end = raw.atMs + math.max(minLineMs, 2000);
      }
      if (end <= raw.atMs) end = raw.atMs + math.max(minLineMs, 1);
      // Stretch very short lines toward minLineMs, never into
      // the next line.
      if (end - raw.atMs < minLineMs) {
        final double ceiling = i + 1 < flat.length
            ? flat[i + 1].atMs
            : raw.atMs + minLineMs;
        end = math.min(raw.atMs + minLineMs, math.max(end, ceiling));
        if (end <= raw.atMs) end = raw.atMs + minLineMs;
      }
      final List<String> words = raw.text
          .split(RegExp(r'\s+'))
          .where((String w) => w.isNotEmpty)
          .toList();
      final List<SukoonKaraokeWordV33> timed = <SukoonKaraokeWordV33>[];
      if (words.isNotEmpty) {
        final List<int> weights = <int>[
          for (final String w in words) math.max(1, w.runes.length),
        ];
        final int totalWeight = weights.fold(0, (int a, int b) => a + b);
        double cursor = raw.atMs;
        for (int wi = 0; wi < words.length; wi++) {
          final double wordEnd = wi == words.length - 1
              ? end
              : cursor + (end - raw.atMs) * weights[wi] / totalWeight;
          timed.add(
            SukoonKaraokeWordV33(
              text: words[wi],
              startMs: cursor,
              endMs: wordEnd,
              lineIndex: i,
              wordIndex: wi,
              sectionId: raw.sectionId,
            ),
          );
          cursor = wordEnd;
        }
      }
      lines.add(
        SukoonKaraokeLineV33(
          index: i,
          sectionId: raw.sectionId,
          sectionLabelAr: section?.labelAr ?? 'جزء',
          text: raw.text,
          startMs: raw.atMs,
          endMs: end,
          words: List<SukoonKaraokeWordV33>.unmodifiable(timed),
          sectionOffsetMs: offsetsBySection[raw.sectionId] ?? 0,
          wordTimingEstimated: true,
        ),
      );
    }
    final double duration = lines.isEmpty
        ? 0
        : math.max(lines.last.endMs, songDurationMs ?? 0);
    final int wordsTotal = lines.fold(
      0,
      (int s, SukoonKaraokeLineV33 l) => s + l.words.length,
    );
    return SukoonKaraokeTrackV33(
      titleAr: parsed.title ?? 'دويتو',
      lines: List<SukoonKaraokeLineV33>.unmodifiable(lines),
      durationMs: duration,
      explanationAr: lines.isEmpty
          ? 'مفيش سطور كلمات متزامنة، فمفيش كاراوكي يتبني — '
                'هات كلمات LRC أو محاذاة فيها سطور.'
          : 'كاراوكي ${_arabicDigits(lines.length)} سطر و'
                '${_arabicDigits(wordsTotal)} كلمة على الخط الأساسي. '
                'توقيت السطور من ختمات الكلمات والمحاذاة، وتوقيت '
                'الكلمات جوه السطر متوزع على طولها — تقدير معلن، '
                'مش قياس.',
      warningsAr: List<String>.unmodifiable(warnings),
    );
  }
}

/// What a DAW marker marks.
enum SukoonDawMarkerKindV33 { section, line }

extension SukoonDawMarkerKindV33X on SukoonDawMarkerKindV33 {
  String get labelAr => switch (this) {
    SukoonDawMarkerKindV33.section => 'بداية جزء',
    SukoonDawMarkerKindV33.line => 'بداية سطر',
  };
}

/// One DAW marker: a section start (always) or a line start
/// (when the host asks). Times are on the reference timeline.
@immutable
class SukoonDawMarkerV33 {
  const SukoonDawMarkerV33({
    required this.id,
    required this.labelAr,
    required this.atMs,
    required this.kind,
    required this.sectionId,
  });

  final String id;
  final String labelAr;
  final double atMs;
  final SukoonDawMarkerKindV33 kind;
  final String sectionId;

  double get atSeconds => atMs / 1000;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'atMs': _round3(atMs),
    'kind': kind.name,
    'sectionId': sectionId,
  };

  factory SukoonDawMarkerV33.fromJson(Map<String, Object?> json) =>
      SukoonDawMarkerV33(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        atMs: (json['atMs']! as num).toDouble(),
        kind: SukoonDawMarkerKindV33.values.byName(json['kind']! as String),
        sectionId: json['sectionId']! as String,
      );
}

/// One DAW track: the v32 multitrack facts (offset, gain, pan,
/// backing samples) in project shape. [hasHostSamples] is the
/// honesty bit — a track without host samples is listed with
/// its [problemAr] and exports no audio item anywhere.
@immutable
class SukoonDawTrackV33 {
  const SukoonDawTrackV33({
    required this.id,
    required this.labelAr,
    required this.fileName,
    required this.offsetMs,
    required this.driftRatio,
    required this.gainDb,
    required this.pan,
    required this.startMs,
    required this.endMs,
    required this.sampleRate,
    required this.channels,
    required this.frameCount,
    required this.hasHostSamples,
    required this.problemAr,
  });

  factory SukoonDawTrackV33.fromMultitrack(SukoonMultitrackTrackV32 t) =>
      SukoonDawTrackV33(
        id: t.id,
        labelAr: t.labelAr,
        fileName: t.fileName,
        offsetMs: t.offsetMs,
        driftRatio: t.driftRatio,
        gainDb: t.gainDb,
        pan: t.pan,
        startMs: t.startMs,
        endMs: t.endMs,
        sampleRate: t.sampleRate,
        channels: t.channels,
        frameCount: t.frameCount,
        hasHostSamples: t.sufficientData,
        problemAr: t.problemAr,
      );

  final String id;
  final String labelAr;
  final String fileName;

  /// Shift to apply on the reference timeline (negative = earlier).
  final double offsetMs;
  final double driftRatio;
  final double gainDb;

  /// −1..+1, 0 = centre.
  final double pan;
  final double? startMs;
  final double? endMs;
  final int sampleRate;
  final int channels;
  final int frameCount;
  final bool hasHostSamples;
  final String? problemAr;

  double get gainLinear => math.pow(10, gainDb / 20).toDouble();
  double get durationMs => sampleRate <= 0 ? 0 : frameCount * 1000 / sampleRate;

  /// Where the track's item sits in the project: its window start
  /// (or 0) shifted by the alignment offset, never before zero —
  /// a DAW item cannot start before the project does; the part
  /// that would is trimmed by the host, and [offsetMs] still
  /// records the true shift.
  double get itemPositionMs => math.max(0, (startMs ?? 0) + offsetMs);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'fileName': fileName,
    'offsetMs': _round3(offsetMs),
    'driftRatio': driftRatio,
    'gainDb': _round3(gainDb),
    'gainLinear': _round3(gainLinear),
    'pan': _round3(pan),
    'startMs': startMs == null ? null : _round3(startMs!),
    'endMs': endMs == null ? null : _round3(endMs!),
    'itemPositionMs': _round3(itemPositionMs),
    'sampleRate': sampleRate,
    'channels': channels,
    'frameCount': frameCount,
    'hasHostSamples': hasHostSamples,
    'problemAr': problemAr,
  };

  factory SukoonDawTrackV33.fromJson(Map<String, Object?> json) =>
      SukoonDawTrackV33(
        id: json['id']! as String,
        labelAr: json['labelAr']! as String,
        fileName: json['fileName']! as String,
        offsetMs: (json['offsetMs']! as num).toDouble(),
        driftRatio: (json['driftRatio']! as num).toDouble(),
        gainDb: (json['gainDb']! as num).toDouble(),
        pan: (json['pan']! as num).toDouble(),
        startMs: (json['startMs'] as num?)?.toDouble(),
        endMs: (json['endMs'] as num?)?.toDouble(),
        sampleRate: (json['sampleRate']! as num).toInt(),
        channels: (json['channels']! as num).toInt(),
        frameCount: (json['frameCount']! as num).toInt(),
        hasHostSamples: json['hasHostSamples']! as bool,
        problemAr: json['problemAr'] as String?,
      );
}

/// A DAW project exported from a duet alignment: tracks with
/// offsets/gains, a marker per segment, and three deterministic
/// serialisations of the same facts — JSON manifest, Reaper-style
/// `.rpp` text, and a generic plain-text form for hosts that
/// parse neither. Same inputs, byte-identical outputs: ordering
/// is fixed and numbers are formatted at fixed precision.
///
/// Tempo is the host's to state: with no [tempoBpm] the exports
/// carry no tempo line rather than an invented 120.
@immutable
class SukoonDawProjectV33 {
  const SukoonDawProjectV33({
    required this.titleAr,
    required this.sampleRate,
    required this.tempoBpm,
    required this.tracks,
    required this.markers,
    required this.explanationAr,
    required this.warningsAr,
  });

  final String titleAr;

  /// Project sample rate from the host samples; 0 when no track
  /// has samples yet (exports then state none).
  final int sampleRate;

  /// Host-stated tempo, or null — never invented.
  final double? tempoBpm;
  final List<SukoonDawTrackV33> tracks;
  final List<SukoonDawMarkerV33> markers;
  final String explanationAr;
  final List<String> warningsAr;

  int get exportableTracks =>
      tracks.where((SukoonDawTrackV33 t) => t.hasHostSamples).length;

  List<String> get copyLines => <String>[
    'مشروع DAW — $titleAr',
    explanationAr,
    for (final SukoonDawTrackV33 t in tracks)
      '${t.labelAr}: إزاحة ${t.offsetMs.round()} مللي ثانية، '
          'كسب ${_arabicDecimal(t.gainDb)} ديسيبل',
    for (final SukoonDawMarkerV33 m in markers)
      'علامة ${m.labelAr} عند ${_arabicDecimal(m.atMs / 1000)} ثانية',
    ...warningsAr,
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'format': 'sukoon-daw-project',
    'titleAr': titleAr,
    'sampleRate': sampleRate,
    'tempoBpm': tempoBpm,
    'tracks': tracks.map((SukoonDawTrackV33 t) => t.toJson()).toList(),
    'markers': markers.map((SukoonDawMarkerV33 m) => m.toJson()).toList(),
    'explanationAr': explanationAr,
    'warningsAr': warningsAr,
  };

  factory SukoonDawProjectV33.fromJson(Map<String, Object?> json) =>
      SukoonDawProjectV33(
        titleAr: json['titleAr']! as String,
        sampleRate: (json['sampleRate']! as num).toInt(),
        tempoBpm: (json['tempoBpm'] as num?)?.toDouble(),
        tracks: <SukoonDawTrackV33>[
          for (final Object? row in json['tracks']! as List<Object?>)
            SukoonDawTrackV33.fromJson(row! as Map<String, Object?>),
        ],
        markers: <SukoonDawMarkerV33>[
          for (final Object? row in json['markers']! as List<Object?>)
            SukoonDawMarkerV33.fromJson(row! as Map<String, Object?>),
        ],
        explanationAr: json['explanationAr']! as String,
        warningsAr: <String>[
          for (final Object? w in json['warningsAr']! as List<Object?>)
            w! as String,
        ],
      );

  /// JSON manifest, deterministic key order as built above.
  String exportJson() => jsonEncode(toJson());

  static String _sec(double ms) => (ms / 1000).toStringAsFixed(3);
  static String _num(double v) => v.toStringAsFixed(6);
  static String _quote(String s) => '"${s.replaceAll('"', "'")}"';

  /// Reaper-style `.rpp` text: project header, markers, then one
  /// track node per track with VOLPAN (linear gain, pan) and,
  /// only for tracks backed by host samples, an ITEM pointing at
  /// the host's file name at its shifted position. A track with
  /// no samples gets a comment saying so — no phantom item.
  String exportRpp() {
    final StringBuffer b = StringBuffer()
      ..writeln('<REAPER_PROJECT 0.1 "Sukoon UI v33" 0')
      ..writeln('  RIPPLE 0')
      ..writeln('  GROUPOVERRIDE 0 0 0')
      ..writeln('  AUTOXFADE 1');
    if (sampleRate > 0) b.writeln('  SAMPLERATE $sampleRate 0 0');
    if (tempoBpm != null) {
      b.writeln('  TEMPO ${tempoBpm!.toStringAsFixed(3)} 4 4');
    }
    for (int i = 0; i < markers.length; i++) {
      final SukoonDawMarkerV33 m = markers[i];
      b.writeln('  MARKER ${i + 1} ${_sec(m.atMs)} ${_quote(m.labelAr)} 0');
    }
    for (final SukoonDawTrackV33 t in tracks) {
      b
        ..writeln('  <TRACK')
        ..writeln('    NAME ${_quote(t.labelAr)}')
        ..writeln('    VOLPAN ${_num(t.gainLinear)} ${_num(t.pan)} -1 -1 1')
        ..writeln('    MUTESOLO 0 0 0');
      if (t.hasHostSamples) {
        final double lengthMs = t.endMs != null && t.startMs != null
            ? math.max(0, t.endMs! - t.startMs!)
            : t.durationMs;
        b
          ..writeln('    <ITEM')
          ..writeln('      POSITION ${_sec(t.itemPositionMs)}')
          ..writeln('      LENGTH ${_sec(lengthMs)}')
          ..writeln('      NAME ${_quote(t.fileName)}')
          ..writeln('      SOFFS 0')
          ..writeln('      <SOURCE WAVE')
          ..writeln('        FILE ${_quote(t.fileName)}')
          ..writeln('      >')
          ..writeln('    >');
      } else {
        b.writeln(
          '    ; no host samples for track ${t.id} yet — '
          'item omitted, nothing invented',
        );
      }
      b.writeln('  >');
    }
    b.writeln('>');
    return b.toString();
  }

  /// Generic plain-text form: one `key=value` fact per line,
  /// tracks and markers in fixed order, for hosts that parse
  /// neither JSON nor .rpp.
  String exportText() {
    final StringBuffer b = StringBuffer()
      ..writeln('sukoon-daw-project version=$sukoonSmartV33Version')
      ..writeln('title=$titleAr')
      ..writeln('sampleRate=$sampleRate');
    if (tempoBpm != null) {
      b.writeln('tempoBpm=${tempoBpm!.toStringAsFixed(3)}');
    }
    for (final SukoonDawMarkerV33 m in markers) {
      b.writeln(
        'marker id=${m.id} kind=${m.kind.name} '
        'atMs=${m.atMs.toStringAsFixed(3)} label=${m.labelAr}',
      );
    }
    for (final SukoonDawTrackV33 t in tracks) {
      b.writeln(
        'track id=${t.id} file=${t.fileName} '
        'offsetMs=${t.offsetMs.toStringAsFixed(3)} '
        'driftRatio=${t.driftRatio.toStringAsFixed(6)} '
        'gainDb=${t.gainDb.toStringAsFixed(3)} '
        'pan=${t.pan.toStringAsFixed(3)} '
        'positionMs=${t.itemPositionMs.toStringAsFixed(3)} '
        'hasHostSamples=${t.hasHostSamples}',
      );
    }
    for (final String w in warningsAr) {
      b.writeln('warning=$w');
    }
    return b.toString();
  }

  /// Sample project through the real builder (labelled sample
  /// data in the demo): demo alignment, no host samples, so the
  /// tracks honestly report nothing to place yet.
  factory SukoonDawProjectV33.demo() => const SukoonDawProjectBuilderV33()
      .build(alignment: SukoonLyricsAlignmentV32.demo());
}

/// Builds a [SukoonDawProjectV33] from a lyrics alignment. Tracks
/// come from a v32 multitrack manifest — the host's own when
/// given, else one built here with section tracks — so offsets
/// and gains are the alignment's numbers, not new guesses.
/// Markers land at every segment start, plus every line start
/// when [includeLineMarkers]. Sample rate is read from the host
/// samples actually present; with none, it stays 0 and the
/// exports state no rate.
class SukoonDawProjectBuilderV33 {
  const SukoonDawProjectBuilderV33({
    this.manifestBuilder = const SukoonMultitrackManifestBuilderV32(),
  });

  final SukoonMultitrackManifestBuilderV32 manifestBuilder;

  SukoonDawProjectV33 build({
    required SukoonLyricsAlignmentV32 alignment,
    SukoonMultitrackManifestV32? manifest,
    SukoonPcmSamples? referenceSamples,
    SukoonPcmSamples? guestSamples,
    double referenceGainDb = 0,
    double guestGainDb = -1,
    double referencePan = 0,
    double guestPan = 0,
    double? tempoBpm,
    bool includeLineMarkers = false,
  }) {
    final SukoonMultitrackManifestV32 m =
        manifest ??
        manifestBuilder.build(
          alignment: alignment,
          referenceSamples: referenceSamples,
          guestSamples: guestSamples,
          referenceGainDb: referenceGainDb,
          guestGainDb: guestGainDb,
          referencePan: referencePan,
          guestPan: guestPan,
          includeSectionTracks: true,
        );
    final List<SukoonDawTrackV33> tracks = <SukoonDawTrackV33>[
      for (final SukoonMultitrackTrackV32 t in m.tracks)
        SukoonDawTrackV33.fromMultitrack(t),
    ];
    final List<SukoonDawMarkerV33> markers =
        <SukoonDawMarkerV33>[
          for (final SukoonLyricSectionV32 s in alignment.parsed.sections)
            SukoonDawMarkerV33(
              id: 'marker-${s.id}',
              labelAr: s.labelAr,
              atMs: s.startMs,
              kind: SukoonDawMarkerKindV33.section,
              sectionId: s.id,
            ),
          if (includeLineMarkers)
            for (int i = 0; i < alignment.parsed.lines.length; i++)
              SukoonDawMarkerV33(
                id: 'marker-line-${i + 1}',
                labelAr: alignment.parsed.lines[i].text,
                atMs: alignment.parsed.lines[i].atMs,
                kind: SukoonDawMarkerKindV33.line,
                sectionId: alignment.parsed.lines[i].sectionId,
              ),
        ]..sort((SukoonDawMarkerV33 a, SukoonDawMarkerV33 b) {
          final int byTime = a.atMs.compareTo(b.atMs);
          if (byTime != 0) return byTime;
          final int byKind = a.kind.index.compareTo(b.kind.index);
          if (byKind != 0) return byKind;
          return a.id.compareTo(b.id);
        });

    final List<String> warnings = <String>[...m.warningsAr];
    int sampleRate = 0;
    for (final SukoonDawTrackV33 t in tracks) {
      if (t.hasHostSamples && t.sampleRate > 0) {
        if (sampleRate == 0) {
          sampleRate = t.sampleRate;
        } else if (sampleRate != t.sampleRate) {
          warnings.add(
            'معدلات عينات التراكات مختلفة '
            '(${_arabicDigits(sampleRate)} و'
            '${_arabicDigits(t.sampleRate)}) — المشروع على '
            '${_arabicDigits(sampleRate)}، والتحويل على المضيف.',
          );
        }
      }
    }
    if (sampleRate == 0) {
      warnings.add(
        'مفيش عينات صوت من عندك لسه، فمعدل عينات المشروع مش '
        'معروف ومش هنخمّنه — البيان والعلامات جاهزين.',
      );
    }
    if (tempoBpm == null) {
      warnings.add(
        'الإيقاع مش مذكور من عندك، فالمشروع من غير سرعة — '
        'مش هنخترع ١٢٠.',
      );
    }
    final int exportable = tracks
        .where((SukoonDawTrackV33 t) => t.hasHostSamples)
        .length;
    return SukoonDawProjectV33(
      titleAr: m.titleAr,
      sampleRate: sampleRate,
      tempoBpm: tempoBpm,
      tracks: List<SukoonDawTrackV33>.unmodifiable(tracks),
      markers: List<SukoonDawMarkerV33>.unmodifiable(markers),
      explanationAr:
          'مشروع DAW فيه ${_arabicDigits(tracks.length)} تراك و'
          '${_arabicDigits(markers.length)} علامة على بدايات '
          'الأجزاء، بإزاحات وكسب من المحاذاة نفسها. اللي وراه '
          'عينات صوت حقيقية من عندك ${_arabicDigits(exportable)} '
          'من ${_arabicDigits(tracks.length)} — الباقي مذكور '
          'بمشكلته ومش هيتحط له عنصر صوت وهمي.',
      warningsAr: List<String>.unmodifiable(warnings),
    );
  }
}

// ===========================================================================
// 3. Audience seat map + camera-scan seam into the check-in ledger
// ===========================================================================

/// Exact money label from integer piastres: 12550 → «١٢٥ جنيه
/// و٥٠ قرش», 50 → «٥٠ قرش», 0 → «٠ قرش». Integer arithmetic
/// only — a price in this file is never a float.
String sukoonPiastresLabelArV33(int piastres) {
  final String sign = piastres < 0 ? '−' : '';
  final int abs = piastres.abs();
  final int pounds = abs ~/ 100;
  final int rest = abs % 100;
  if (pounds == 0) return '$sign${_arabicDigits(rest)} قرش';
  if (rest == 0) return '$sign${_arabicDigits(pounds)} جنيه';
  return '$sign${_arabicDigits(pounds)} جنيه و${_arabicDigits(rest)} قرش';
}

/// The state of one seat in the room.
enum SukoonSeatStateV33 {
  /// Free to pick.
  available,

  /// Picked and held for a holder until an expiry; then it
  /// returns to available on its own (checked at every action).
  held,

  /// Sold. Terminal here — refunds are the host's business.
  sold,

  /// Not sellable (broken, reserved for crew, sightline). The
  /// host blocks and unblocks; nobody picks a blocked seat.
  blocked,
}

extension SukoonSeatStateV33X on SukoonSeatStateV33 {
  String get labelAr => switch (this) {
    SukoonSeatStateV33.available => 'متاح',
    SukoonSeatStateV33.held => 'محجوز مؤقتًا',
    SukoonSeatStateV33.sold => 'مباع',
    SukoonSeatStateV33.blocked => 'مقفول',
  };
}

/// One seat cell: where it is, its state, its exact price in
/// piastres, and who holds it (held/sold) until when (held).
@immutable
class SukoonSeatCellV33 {
  const SukoonSeatCellV33({
    required this.row,
    required this.seat,
    required this.state,
    required this.pricePiastres,
    this.sectionLabelAr,
    this.holderId,
    this.holdExpiresAt,
  }) : assert(row >= 1, 'row is 1-based'),
       assert(seat >= 1, 'seat is 1-based'),
       assert(pricePiastres >= 0, 'price is exact piastres, never negative');

  final int row;
  final int seat;
  final SukoonSeatStateV33 state;

  /// Exact price, integer piastres (100 = ١ جنيه).
  final int pricePiastres;
  final String? sectionLabelAr;

  /// Who holds/owns the seat; null when available/blocked.
  final String? holderId;

  /// Hold expiry; set exactly when [state] is held.
  final DateTime? holdExpiresAt;

  String get key => 'r${row}s$seat';

  /// The v32 assignment for this seat — tickets and the door
  /// ledger speak that type, so the map hands it over directly.
  SukoonSeatAssignmentV32 get assignment => SukoonSeatAssignmentV32(
    row: row,
    seat: seat,
    sectionLabelAr: sectionLabelAr,
  );

  String get labelAr => assignment.labelAr;
  String get priceLabelAr => sukoonPiastresLabelArV33(pricePiastres);
  bool get isAvailable => state == SukoonSeatStateV33.available;

  SukoonSeatCellV33 copyWith({
    SukoonSeatStateV33? state,
    String? holderId,
    bool clearHolder = false,
    DateTime? holdExpiresAt,
    bool clearHoldExpiry = false,
  }) => SukoonSeatCellV33(
    row: row,
    seat: seat,
    state: state ?? this.state,
    pricePiastres: pricePiastres,
    sectionLabelAr: sectionLabelAr,
    holderId: clearHolder ? null : (holderId ?? this.holderId),
    holdExpiresAt: clearHoldExpiry
        ? null
        : (holdExpiresAt ?? this.holdExpiresAt),
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'row': row,
    'seat': seat,
    'state': state.name,
    'pricePiastres': pricePiastres,
    'sectionLabelAr': sectionLabelAr,
    'holderId': holderId,
    'holdExpiresAt': holdExpiresAt?.toIso8601String(),
  };

  factory SukoonSeatCellV33.fromJson(Map<String, Object?> json) {
    final int row = (json['row']! as num).toInt();
    final int seat = (json['seat']! as num).toInt();
    final int price = (json['pricePiastres']! as num).toInt();
    if (row < 1 || seat < 1 || price < 0) {
      throw FormatException(
        'بيانات مقعد مش سليمة: صف ${_arabicDigits(row)} مقعد '
        '${_arabicDigits(seat)} بسعر ${_arabicDigits(price)} قرش.',
      );
    }
    return SukoonSeatCellV33(
      row: row,
      seat: seat,
      state: SukoonSeatStateV33.values.byName(json['state']! as String),
      pricePiastres: price,
      sectionLabelAr: json['sectionLabelAr'] as String?,
      holderId: json['holderId'] as String?,
      holdExpiresAt: json['holdExpiresAt'] == null
          ? null
          : DateTime.parse(json['holdExpiresAt']! as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonSeatCellV33 &&
      other.row == row &&
      other.seat == seat &&
      other.state == state &&
      other.pricePiastres == pricePiastres &&
      other.sectionLabelAr == sectionLabelAr &&
      other.holderId == holderId &&
      other.holdExpiresAt == holdExpiresAt;

  @override
  int get hashCode => Object.hash(
    row,
    seat,
    state,
    pricePiastres,
    sectionLabelAr,
    holderId,
    holdExpiresAt,
  );
}

/// How one row of the room is built: how many seats, at what
/// exact price, and which seats start blocked.
@immutable
class SukoonSeatRowSpecV33 {
  const SukoonSeatRowSpecV33({
    required this.row,
    required this.seatCount,
    required this.pricePiastres,
    this.blockedSeats = const <int>{},
    this.sectionLabelAr,
  }) : assert(row >= 1, 'row is 1-based'),
       assert(seatCount >= 1, 'a row has at least one seat'),
       assert(pricePiastres >= 0, 'price is exact piastres');

  final int row;
  final int seatCount;
  final int pricePiastres;
  final Set<int> blockedSeats;
  final String? sectionLabelAr;
}

/// What a seat-map action did, or why it refused.
enum SukoonSeatActionOutcomeV33 {
  held,
  released,
  sold,
  blocked,
  unblocked,
  rejected,
}

extension SukoonSeatActionOutcomeV33X on SukoonSeatActionOutcomeV33 {
  String get labelAr => switch (this) {
    SukoonSeatActionOutcomeV33.held => 'اتحجز مؤقتًا',
    SukoonSeatActionOutcomeV33.released => 'اتحرر',
    SukoonSeatActionOutcomeV33.sold => 'اتباع',
    SukoonSeatActionOutcomeV33.blocked => 'اتقفل',
    SukoonSeatActionOutcomeV33.unblocked => 'اتفتح',
    SukoonSeatActionOutcomeV33.rejected => 'اترفض',
  };
}

/// The outcome of one seat-map action. Actions are all-or-nothing:
/// a pick of four seats where one is sold holds none of them and
/// says which seat refused and why.
@immutable
class SukoonSeatActionResultV33 {
  const SukoonSeatActionResultV33({
    required this.outcome,
    required this.reasonAr,
    required this.seats,
    required this.totalPiastres,
    this.holdExpiresAt,
  });

  final SukoonSeatActionOutcomeV33 outcome;
  final String reasonAr;

  /// Seats the action touched (empty on rejection).
  final List<SukoonSeatCellV33> seats;

  /// Exact total of [seats], integer piastres.
  final int totalPiastres;
  final DateTime? holdExpiresAt;

  bool get success => outcome != SukoonSeatActionOutcomeV33.rejected;
  String get totalLabelAr => sukoonPiastresLabelArV33(totalPiastres);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'outcome': outcome.name,
    'reasonAr': reasonAr,
    'seats': seats.map((SukoonSeatCellV33 s) => s.toJson()).toList(),
    'totalPiastres': totalPiastres,
    'holdExpiresAt': holdExpiresAt?.toIso8601String(),
  };
}

/// A contiguous block of seats in one row, as found by the
/// best-seats finder, with the exact total and why it won.
@immutable
class SukoonSeatBlockV33 {
  const SukoonSeatBlockV33({
    required this.seats,
    required this.totalPiastres,
    required this.explanationAr,
  });

  final List<SukoonSeatCellV33> seats;
  final int totalPiastres;
  final String explanationAr;

  int get row => seats.first.row;
  int get firstSeat => seats.first.seat;
  int get lastSeat => seats.last.seat;
  String get totalLabelAr => sukoonPiastresLabelArV33(totalPiastres);
  String get labelAr =>
      'صف ${_arabicDigits(row)} · مقاعد ${_arabicDigits(firstSeat)}'
      '–${_arabicDigits(lastSeat)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'seats': seats.map((SukoonSeatCellV33 s) => s.toJson()).toList(),
    'totalPiastres': totalPiastres,
    'explanationAr': explanationAr,
  };
}

/// Best-seats outcome: a block, or an honest none with the
/// reason (room full, no contiguous run, price ceiling).
@immutable
class SukoonBestSeatsResultV33 {
  const SukoonBestSeatsResultV33({required this.block, required this.reasonAr});

  final SukoonSeatBlockV33? block;
  final String reasonAr;

  bool get found => block != null;
}

/// The room itself: rows of seats with states, holds that expire,
/// exact-piastre prices, and a best-contiguous finder.
///
/// Every action first expires holds whose time has come (at the
/// injected/passed clock — no timers), then judges. Actions are
/// all-or-nothing and holder-checked: only the holder releases
/// or buys their held seats, and a sold seat never moves again
/// here. This is one room's map in memory; persistence and
/// multi-device truth are the host's, with JSON round-trip below.
class SukoonAudienceSeatMapV33 {
  SukoonAudienceSeatMapV33({
    required this.roomId,
    required List<SukoonSeatRowSpecV33> rows,
    this.roomLabelAr = 'قاعة المستمعين',
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    if (roomId.trim().isEmpty) {
      throw ArgumentError('خريطة المقاعد محتاجة أوضة — من غيرها مفيش مقاعد.');
    }
    if (rows.isEmpty) {
      throw ArgumentError('خريطة المقاعد محتاجة صف واحد على الأقل.');
    }
    final Set<int> seenRows = <int>{};
    for (final SukoonSeatRowSpecV33 spec in rows) {
      if (!seenRows.add(spec.row)) {
        throw ArgumentError(
          'الصف ${_arabicDigits(spec.row)} مكرر في خريطة المقاعد.',
        );
      }
      for (int seat = 1; seat <= spec.seatCount; seat++) {
        final SukoonSeatCellV33 cell = SukoonSeatCellV33(
          row: spec.row,
          seat: seat,
          state: spec.blockedSeats.contains(seat)
              ? SukoonSeatStateV33.blocked
              : SukoonSeatStateV33.available,
          pricePiastres: spec.pricePiastres,
          sectionLabelAr: spec.sectionLabelAr,
        );
        _cells[cell.key] = cell;
      }
    }
  }

  SukoonAudienceSeatMapV33._restored({
    required this.roomId,
    required this.roomLabelAr,
    required DateTime Function() clock,
    required Map<String, SukoonSeatCellV33> cells,
  }) : _clock = clock {
    _cells.addAll(cells);
  }

  /// A rectangular room: [rowCount] rows of [seatsPerRow], front
  /// rows priced by [pricePiastresForRow] when given.
  factory SukoonAudienceSeatMapV33.grid({
    required String roomId,
    required int rowCount,
    required int seatsPerRow,
    int pricePiastres = 10000,
    int Function(int row)? pricePiastresForRow,
    Set<String> blockedKeys = const <String>{},
    String roomLabelAr = 'قاعة المستمعين',
    DateTime Function()? clock,
  }) {
    if (rowCount < 1 || seatsPerRow < 1) {
      throw ArgumentError(
        'القاعة محتاجة صفوف ومقاعد أكبر من صفر — وصلنا '
        '${_arabicDigits(rowCount)} صف و${_arabicDigits(seatsPerRow)} '
        'مقعد في الصف.',
      );
    }
    return SukoonAudienceSeatMapV33(
      roomId: roomId,
      roomLabelAr: roomLabelAr,
      clock: clock,
      rows: <SukoonSeatRowSpecV33>[
        for (int row = 1; row <= rowCount; row++)
          SukoonSeatRowSpecV33(
            row: row,
            seatCount: seatsPerRow,
            pricePiastres: pricePiastresForRow?.call(row) ?? pricePiastres,
            blockedSeats: <int>{
              for (int seat = 1; seat <= seatsPerRow; seat++)
                if (blockedKeys.contains('r${row}s$seat')) seat,
            },
          ),
      ],
    );
  }

  final String roomId;
  final String roomLabelAr;
  final DateTime Function() _clock;
  final Map<String, SukoonSeatCellV33> _cells = <String, SukoonSeatCellV33>{};

  /// All seats, row then seat order.
  List<SukoonSeatCellV33> get seats {
    final List<SukoonSeatCellV33> out = _cells.values.toList()
      ..sort((SukoonSeatCellV33 a, SukoonSeatCellV33 b) {
        final int byRow = a.row.compareTo(b.row);
        return byRow != 0 ? byRow : a.seat.compareTo(b.seat);
      });
    return List<SukoonSeatCellV33>.unmodifiable(out);
  }

  List<int> get rowNumbers {
    final Set<int> rows = <int>{for (final SukoonSeatCellV33 c in seats) c.row};
    return rows.toList()..sort();
  }

  List<SukoonSeatCellV33> seatsInRow(int row) =>
      seats.where((SukoonSeatCellV33 c) => c.row == row).toList();

  int get capacity => _cells.length;
  int countOf(SukoonSeatStateV33 state) =>
      _cells.values.where((SukoonSeatCellV33 c) => c.state == state).length;
  int get availableCount => countOf(SukoonSeatStateV33.available);
  int get heldCount => countOf(SukoonSeatStateV33.held);
  int get soldCount => countOf(SukoonSeatStateV33.sold);
  int get blockedCount => countOf(SukoonSeatStateV33.blocked);

  /// Exact revenue of sold seats, integer piastres.
  int get soldTotalPiastres => _cells.values
      .where((SukoonSeatCellV33 c) => c.state == SukoonSeatStateV33.sold)
      .fold(0, (int s, SukoonSeatCellV33 c) => s + c.pricePiastres);

  SukoonSeatCellV33? cellAt(int row, int seat) => _cells['r${row}s$seat'];

  /// Seats currently held or sold by [holderId].
  List<SukoonSeatCellV33> seatsOf(String holderId) =>
      seats.where((SukoonSeatCellV33 c) => c.holderId == holderId).toList();

  /// Returns expired holds to available. Called at the start of
  /// every action; also public so a host can sweep on its own
  /// schedule. Returns the seats that came back.
  List<SukoonSeatCellV33> expireHolds({DateTime? at}) {
    final DateTime when = at ?? _clock();
    final List<SukoonSeatCellV33> freed = <SukoonSeatCellV33>[];
    for (final SukoonSeatCellV33 cell in seats) {
      if (cell.state == SukoonSeatStateV33.held &&
          cell.holdExpiresAt != null &&
          !when.isBefore(cell.holdExpiresAt!)) {
        final SukoonSeatCellV33 back = cell.copyWith(
          state: SukoonSeatStateV33.available,
          clearHolder: true,
          clearHoldExpiry: true,
        );
        _cells[cell.key] = back;
        freed.add(back);
      }
    }
    return freed;
  }

  SukoonSeatActionResultV33 _reject(String reasonAr) =>
      SukoonSeatActionResultV33(
        outcome: SukoonSeatActionOutcomeV33.rejected,
        reasonAr: reasonAr,
        seats: const <SukoonSeatCellV33>[],
        totalPiastres: 0,
      );

  /// Resolves requested (row, seat) pairs to cells, or the first
  /// refusal reason. Duplicates in one request refuse the whole
  /// action — picking the same seat twice is a host bug, stated.
  (List<SukoonSeatCellV33>?, String?) _resolve(List<(int, int)> requested) {
    if (requested.isEmpty) {
      return (null, 'مفيش مقاعد مطلوبة أصلًا — اختار مقعد واحد على الأقل.');
    }
    final Set<String> seen = <String>{};
    final List<SukoonSeatCellV33> cells = <SukoonSeatCellV33>[];
    for (final (int row, int seat) in requested) {
      final String key = 'r${row}s$seat';
      if (!seen.add(key)) {
        return (
          null,
          'المقعد صف ${_arabicDigits(row)} مقعد '
              '${_arabicDigits(seat)} مطلوب مرتين في نفس الطلب.',
        );
      }
      final SukoonSeatCellV33? cell = _cells[key];
      if (cell == null) {
        return (
          null,
          'مفيش مقعد صف ${_arabicDigits(row)} مقعد '
              '${_arabicDigits(seat)} في «$roomLabelAr» أصلًا.',
        );
      }
      cells.add(cell);
    }
    return (cells, null);
  }

  /// Picks seats: holds them for [holderId] until [holdMinutes]
  /// from now (or [at]). All-or-nothing — one unavailable seat
  /// refuses the whole pick and names it. Re-picking your own
  /// held seat extends its hold.
  SukoonSeatActionResultV33 pick(
    List<(int, int)> requested, {
    required String holderId,
    int holdMinutes = 10,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    expireHolds(at: when);
    if (holderId.trim().isEmpty) {
      return _reject('الحجز محتاج صاحب — من غيره المقعد ما يتحجزش لحد.');
    }
    if (holdMinutes <= 0) {
      return _reject(
        'مدة الحجز لازم تبقى أكبر من صفر دقيقة — وصلنا '
        '${_arabicDigits(holdMinutes)}.',
      );
    }
    final (List<SukoonSeatCellV33>? cells, String? problem) = _resolve(
      requested,
    );
    if (cells == null) return _reject(problem!);
    for (final SukoonSeatCellV33 cell in cells) {
      final bool ownHold =
          cell.state == SukoonSeatStateV33.held && cell.holderId == holderId;
      if (!cell.isAvailable && !ownHold) {
        return _reject(
          'المقعد ${cell.labelAr} ${cell.state.labelAr}، فمش '
          'هيتحجز — ومفيش مقعد من الطلب اتحجز، الطلب كله وقف.',
        );
      }
    }
    final DateTime expiry = when.add(Duration(minutes: holdMinutes));
    final List<SukoonSeatCellV33> held = <SukoonSeatCellV33>[];
    for (final SukoonSeatCellV33 cell in cells) {
      final SukoonSeatCellV33 next = cell.copyWith(
        state: SukoonSeatStateV33.held,
        holderId: holderId,
        holdExpiresAt: expiry,
      );
      _cells[cell.key] = next;
      held.add(next);
    }
    final int total = held.fold(
      0,
      (int s, SukoonSeatCellV33 c) => s + c.pricePiastres,
    );
    return SukoonSeatActionResultV33(
      outcome: SukoonSeatActionOutcomeV33.held,
      reasonAr:
          'اتحجز ${_arabicDigits(held.length)} مقعد لحد '
          '${_clockLabel(expiry.hour * 60 + expiry.minute)} بإجمالي '
          '${sukoonPiastresLabelArV33(total)} — لو ما اتأكدش '
          'الشرا قبلها، المقاعد ترجع متاحة لوحدها.',
      seats: List<SukoonSeatCellV33>.unmodifiable(held),
      totalPiastres: total,
      holdExpiresAt: expiry,
    );
  }

  /// Alias reading as the hold it is; same rules as [pick].
  SukoonSeatActionResultV33 hold(
    List<(int, int)> requested, {
    required String holderId,
    int holdMinutes = 10,
    DateTime? at,
  }) => pick(requested, holderId: holderId, holdMinutes: holdMinutes, at: at);

  /// Releases held seats back to available. Only the holder
  /// releases their own hold; sold/blocked seats refuse.
  SukoonSeatActionResultV33 release(
    List<(int, int)> requested, {
    required String holderId,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    expireHolds(at: when);
    final (List<SukoonSeatCellV33>? cells, String? problem) = _resolve(
      requested,
    );
    if (cells == null) return _reject(problem!);
    for (final SukoonSeatCellV33 cell in cells) {
      if (cell.state != SukoonSeatStateV33.held) {
        return _reject(
          'المقعد ${cell.labelAr} ${cell.state.labelAr}، فمفيش '
          'حجز يتحرر منه.',
        );
      }
      if (cell.holderId != holderId) {
        return _reject(
          'المقعد ${cell.labelAr} محجوز لحد تاني — صاحب الحجز '
          'بس هو اللي يحرره.',
        );
      }
    }
    final List<SukoonSeatCellV33> freed = <SukoonSeatCellV33>[];
    for (final SukoonSeatCellV33 cell in cells) {
      final SukoonSeatCellV33 next = cell.copyWith(
        state: SukoonSeatStateV33.available,
        clearHolder: true,
        clearHoldExpiry: true,
      );
      _cells[cell.key] = next;
      freed.add(next);
    }
    return SukoonSeatActionResultV33(
      outcome: SukoonSeatActionOutcomeV33.released,
      reasonAr:
          'اتحرر ${_arabicDigits(freed.length)} مقعد ورجع متاح '
          'لأي حد يختاره.',
      seats: List<SukoonSeatCellV33>.unmodifiable(freed),
      totalPiastres: freed.fold(
        0,
        (int s, SukoonSeatCellV33 c) => s + c.pricePiastres,
      ),
    );
  }

  /// Confirms the sale of seats [holderId] holds (or, with
  /// [allowDirectSale], available seats bought outright at the
  /// door). Exact total in piastres; a seat held by someone else
  /// or already sold refuses the whole sale.
  SukoonSeatActionResultV33 confirmSale(
    List<(int, int)> requested, {
    required String holderId,
    bool allowDirectSale = false,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    expireHolds(at: when);
    if (holderId.trim().isEmpty) {
      return _reject('البيع محتاج مشتري — من غيره المقعد ما يتباعش لحد.');
    }
    final (List<SukoonSeatCellV33>? cells, String? problem) = _resolve(
      requested,
    );
    if (cells == null) return _reject(problem!);
    for (final SukoonSeatCellV33 cell in cells) {
      final bool ownHold =
          cell.state == SukoonSeatStateV33.held && cell.holderId == holderId;
      final bool direct =
          allowDirectSale && cell.state == SukoonSeatStateV33.available;
      if (!ownHold && !direct) {
        return _reject(
          cell.state == SukoonSeatStateV33.held
              ? 'المقعد ${cell.labelAr} محجوز لحد تاني لحد '
                    '${cell.holdExpiresAt == null ? 'ما يخلص حجزه' : _clockLabel(cell.holdExpiresAt!.hour * 60 + cell.holdExpiresAt!.minute)} — '
                    'البيع وقف كله.'
              : 'المقعد ${cell.labelAr} ${cell.state.labelAr}، '
                    'فمش هيتباع — البيع وقف كله ومفيش مقعد اتباع.',
        );
      }
    }
    final List<SukoonSeatCellV33> sold = <SukoonSeatCellV33>[];
    for (final SukoonSeatCellV33 cell in cells) {
      final SukoonSeatCellV33 next = cell.copyWith(
        state: SukoonSeatStateV33.sold,
        holderId: holderId,
        clearHoldExpiry: true,
      );
      _cells[cell.key] = next;
      sold.add(next);
    }
    final int total = sold.fold(
      0,
      (int s, SukoonSeatCellV33 c) => s + c.pricePiastres,
    );
    return SukoonSeatActionResultV33(
      outcome: SukoonSeatActionOutcomeV33.sold,
      reasonAr:
          'اتباع ${_arabicDigits(sold.length)} مقعد بإجمالي '
          '${sukoonPiastresLabelArV33(total)} بالظبط — السعر '
          'بالقرش، من غير كسور ولا تقريب.',
      seats: List<SukoonSeatCellV33>.unmodifiable(sold),
      totalPiastres: total,
    );
  }

  /// Host action: block available seats (crew, sightline). Held
  /// or sold seats refuse — blocking never steals a seat back.
  SukoonSeatActionResultV33 block(List<(int, int)> requested, {DateTime? at}) {
    expireHolds(at: at ?? _clock());
    final (List<SukoonSeatCellV33>? cells, String? problem) = _resolve(
      requested,
    );
    if (cells == null) return _reject(problem!);
    for (final SukoonSeatCellV33 cell in cells) {
      if (!cell.isAvailable) {
        return _reject(
          'المقعد ${cell.labelAr} ${cell.state.labelAr} — القفل '
          'على المتاح بس، ومش هنسحب مقعد من حد.',
        );
      }
    }
    final List<SukoonSeatCellV33> blocked = <SukoonSeatCellV33>[];
    for (final SukoonSeatCellV33 cell in cells) {
      final SukoonSeatCellV33 next = cell.copyWith(
        state: SukoonSeatStateV33.blocked,
      );
      _cells[cell.key] = next;
      blocked.add(next);
    }
    return SukoonSeatActionResultV33(
      outcome: SukoonSeatActionOutcomeV33.blocked,
      reasonAr: 'اتقفل ${_arabicDigits(blocked.length)} مقعد عن البيع.',
      seats: List<SukoonSeatCellV33>.unmodifiable(blocked),
      totalPiastres: 0,
    );
  }

  /// Host action: return blocked seats to available.
  SukoonSeatActionResultV33 unblock(
    List<(int, int)> requested, {
    DateTime? at,
  }) {
    expireHolds(at: at ?? _clock());
    final (List<SukoonSeatCellV33>? cells, String? problem) = _resolve(
      requested,
    );
    if (cells == null) return _reject(problem!);
    for (final SukoonSeatCellV33 cell in cells) {
      if (cell.state != SukoonSeatStateV33.blocked) {
        return _reject(
          'المقعد ${cell.labelAr} ${cell.state.labelAr} أصلًا — '
          'الفتح على المقفول بس.',
        );
      }
    }
    final List<SukoonSeatCellV33> opened = <SukoonSeatCellV33>[];
    for (final SukoonSeatCellV33 cell in cells) {
      final SukoonSeatCellV33 next = cell.copyWith(
        state: SukoonSeatStateV33.available,
      );
      _cells[cell.key] = next;
      opened.add(next);
    }
    return SukoonSeatActionResultV33(
      outcome: SukoonSeatActionOutcomeV33.unblocked,
      reasonAr: 'اتفتح ${_arabicDigits(opened.length)} مقعد ورجع متاح.',
      seats: List<SukoonSeatCellV33>.unmodifiable(opened),
      totalPiastres: opened.fold(
        0,
        (int s, SukoonSeatCellV33 c) => s + c.pricePiastres,
      ),
    );
  }

  /// Best contiguous block of [count] available seats in one row.
  ///
  /// Scoring, stated and deterministic: nearest row to
  /// [preferredRow] (default the front-third row), then most
  /// centred in its row, then cheapest exact total, then lowest
  /// row and seat — so ties always resolve the same way.
  /// [maxTotalPiastres] filters blocks over the ceiling. Expired
  /// holds are freed first, so a just-expired run can win.
  SukoonBestSeatsResultV33 findBestContiguous(
    int count, {
    int? preferredRow,
    int? maxTotalPiastres,
    DateTime? at,
  }) {
    expireHolds(at: at ?? _clock());
    if (count < 1) {
      return SukoonBestSeatsResultV33(
        block: null,
        reasonAr:
            'عدد المقاعد لازم يبقى واحد على الأقل — وصلنا '
            '${_arabicDigits(count)}.',
      );
    }
    final List<int> rows = rowNumbers;
    final int preferred = preferredRow ?? math.max(1, (rows.length / 3).ceil());
    SukoonSeatBlockV33? best;
    (int, double, int, int, int)? bestScore;
    bool anyRun = false;
    for (final int row in rows) {
      final List<SukoonSeatCellV33> inRow = seatsInRow(row);
      final double rowCentre = inRow.isEmpty
          ? 0
          : (inRow.first.seat + inRow.last.seat) / 2;
      for (int start = 0; start + count <= inRow.length; start++) {
        final List<SukoonSeatCellV33> run = inRow.sublist(start, start + count);
        bool contiguous = true;
        for (int i = 0; i < run.length; i++) {
          if (!run[i].isAvailable || run[i].seat != run.first.seat + i) {
            contiguous = false;
            break;
          }
        }
        if (!contiguous) continue;
        anyRun = true;
        final int total = run.fold(
          0,
          (int s, SukoonSeatCellV33 c) => s + c.pricePiastres,
        );
        if (maxTotalPiastres != null && total > maxTotalPiastres) continue;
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
          best = SukoonSeatBlockV33(
            seats: List<SukoonSeatCellV33>.unmodifiable(run),
            totalPiastres: total,
            explanationAr:
                'أحسن ${_arabicDigits(count)} مقاعد جنب بعض: صف '
                '${_arabicDigits(row)} مقاعد '
                '${_arabicDigits(run.first.seat)}–'
                '${_arabicDigits(run.last.seat)} بإجمالي '
                '${sukoonPiastresLabelArV33(total)}. اخترناهم لأن '
                'الصف الأقرب للصف المفضل '
                '(${_arabicDigits(preferred)})، والمقاعد الأقرب '
                'لوسط الصف، وبعدين الأرخص.',
          );
        }
      }
    }
    if (best == null) {
      return SukoonBestSeatsResultV33(
        block: null,
        reasonAr: anyRun
            ? 'فيه مقاعد جنب بعض، بس كلها فوق سقف '
                  '${sukoonPiastresLabelArV33(maxTotalPiastres ?? 0)} '
                  'اللي حددته — ارفع السقف أو قلّل العدد.'
            : 'مفيش ${_arabicDigits(count)} مقاعد متاحة جنب بعض '
                  'في صف واحد دلوقتي — المتاح '
                  '${_arabicDigits(availableCount)} مقعد متفرق. '
                  'جرّب عدد أصغر أو استنى حجز يخلص.',
      );
    }
    return SukoonBestSeatsResultV33(block: best, reasonAr: best.explanationAr);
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

  /// Issues a v32 seat ticket for a sold seat on this map — the
  /// map is the sale truth, the ticket is what the door scans.
  /// Throws [ArgumentError] (Arabic) when the seat is not sold
  /// (or not sold to [holderId] when given).
  SukoonSeatTicketV32 issueTicket({
    required int row,
    required int seat,
    required String ticketId,
    String? holderId,
    String holderLabelAr = 'مستمع صامت',
    required DateTime issuedAt,
    required DateTime expiresAt,
    String nonce = '',
  }) {
    final SukoonSeatCellV33? cell = cellAt(row, seat);
    if (cell == null) {
      throw ArgumentError(
        'مفيش مقعد صف ${_arabicDigits(row)} مقعد '
        '${_arabicDigits(seat)} في «$roomLabelAr» عشان نطلع له تذكرة.',
      );
    }
    if (cell.state != SukoonSeatStateV33.sold) {
      throw ArgumentError(
        'المقعد ${cell.labelAr} ${cell.state.labelAr} — التذكرة '
        'بتطلع للمقعد المباع بس.',
      );
    }
    if (holderId != null && cell.holderId != holderId) {
      throw ArgumentError(
        'المقعد ${cell.labelAr} مباع لحد تاني — التذكرة لصاحبه بس.',
      );
    }
    return SukoonSeatTicketV32.issue(
      ticketId: ticketId,
      roomId: roomId,
      holderLabelAr: holderLabelAr,
      seat: cell.assignment,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      nonce: nonce,
    );
  }

  String get summaryAr =>
      '«$roomLabelAr»: ${_arabicDigits(capacity)} مقعد — '
      '${_arabicDigits(availableCount)} متاح، '
      '${_arabicDigits(heldCount)} محجوز مؤقتًا، '
      '${_arabicDigits(soldCount)} مباع، '
      '${_arabicDigits(blockedCount)} مقفول. إيراد المباع '
      '${sukoonPiastresLabelArV33(soldTotalPiastres)} بالظبط.';

  List<String> get copyLines => <String>[
    'خريطة مقاعد — $roomLabelAr',
    summaryAr,
    for (final SukoonSeatStateV33 s in SukoonSeatStateV33.values)
      '${s.labelAr}: ${_arabicDigits(countOf(s))} مقعد',
    'الأسعار بالقرش بالظبط، من غير كسور',
  ];

  SukoonSlopAuditInput get auditInput => sukoonSmartAuditInputV33(copyLines);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'roomId': roomId,
    'roomLabelAr': roomLabelAr,
    'seats': seats.map((SukoonSeatCellV33 c) => c.toJson()).toList(),
  };

  factory SukoonAudienceSeatMapV33.fromJson(
    Map<String, Object?> json, {
    DateTime Function()? clock,
  }) {
    final Map<String, SukoonSeatCellV33> cells = <String, SukoonSeatCellV33>{};
    for (final Object? row in json['seats']! as List<Object?>) {
      final SukoonSeatCellV33 cell = SukoonSeatCellV33.fromJson(
        row! as Map<String, Object?>,
      );
      if (cells.containsKey(cell.key)) {
        throw FormatException('المقعد ${cell.labelAr} مكرر في بيانات الخريطة.');
      }
      cells[cell.key] = cell;
    }
    if (cells.isEmpty) {
      throw const FormatException('بيانات خريطة المقاعد فاضية.');
    }
    return SukoonAudienceSeatMapV33._restored(
      roomId: json['roomId']! as String,
      roomLabelAr: json['roomLabelAr'] as String? ?? 'قاعة المستمعين',
      clock: clock ?? DateTime.now,
      cells: cells,
    );
  }

  String exportJson() => jsonEncode(toJson());

  static SukoonAudienceSeatMapV33 decode(
    String source, {
    DateTime Function()? clock,
  }) => SukoonAudienceSeatMapV33.fromJson(
    jsonDecode(source) as Map<String, Object?>,
    clock: clock,
  );

  /// Sample map (labelled sample data in the demo): ٤ صفوف × ٨،
  /// front rows dearer, two seats blocked, a couple sold/held
  /// through the real actions.
  factory SukoonAudienceSeatMapV33.demo() {
    final DateTime now = DateTime(2026, 12, 26, 18);
    final SukoonAudienceSeatMapV33 map = SukoonAudienceSeatMapV33.grid(
      roomId: 'demo-room',
      rowCount: 4,
      seatsPerRow: 8,
      pricePiastresForRow: (int row) => row <= 2 ? 15000 : 10000,
      blockedKeys: const <String>{'r1s1', 'r4s8'},
      clock: () => now,
    );
    map.pick(
      const <(int, int)>[(2, 4), (2, 5)],
      holderId: 'demo-holder',
      at: now,
    );
    map.confirmSale(
      const <(int, int)>[(2, 4), (2, 5)],
      holderId: 'demo-holder',
      at: now,
    );
    map.pick(const <(int, int)>[(3, 3)], holderId: 'demo-waiting', at: now);
    return map;
  }
}

/// One camera scan of a ticket code, as the host's camera saw
/// it. The payload is judged by the v32 ledger, never here —
/// a scan is just a string with a time and a source.
@immutable
class SukoonTicketScanV33 {
  const SukoonTicketScanV33({
    required this.payload,
    required this.scannedAt,
    this.sourceLabelAr = 'كاميرا الباب',
    this.confidencePermille,
  });

  final String payload;
  final DateTime scannedAt;
  final String sourceLabelAr;

  /// Host decoder confidence 0..1000, when it reports one. It
  /// never overrides verification: a confident scan of a forged
  /// ticket is still refused by the ledger.
  final int? confidencePermille;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'payload': payload,
    'scannedAt': scannedAt.toIso8601String(),
    'sourceLabelAr': sourceLabelAr,
    'confidencePermille': confidencePermille,
  };

  factory SukoonTicketScanV33.fromJson(Map<String, Object?> json) =>
      SukoonTicketScanV33(
        payload: json['payload']! as String,
        scannedAt: DateTime.parse(json['scannedAt']! as String),
        sourceLabelAr: json['sourceLabelAr'] as String? ?? 'كاميرا الباب',
        confidencePermille: (json['confidencePermille'] as num?)?.toInt(),
      );
}

/// The seam between this library and the host's camera: the host
/// implements scanning (platform camera, ML kit, its own
/// decoder). This library opens no camera and decodes no image;
/// it judges payloads through the v32 check-in ledger. A null
/// return means no code was read — cancelled, timed out, or an
/// empty frame — and nothing is checked in on a null.
abstract interface class SukoonTicketCameraAdapterV33 {
  Future<SukoonTicketScanV33?> scanOnce();
}

/// Reference adapter for tests and demos: hands back queued
/// payloads in order, then null, and says it is a mock. It scans
/// nothing; payloads are exactly what the host queued.
class SukoonMockTicketCameraAdapterV33 implements SukoonTicketCameraAdapterV33 {
  SukoonMockTicketCameraAdapterV33({
    List<String> payloads = const <String>[],
    DateTime Function()? clock,
    this.sourceLabelAr = 'كاميرا تجريبية',
  }) : _queue = List<String>.of(payloads),
       _clock = clock ?? DateTime.now;

  final List<String> _queue;
  final DateTime Function() _clock;
  final String sourceLabelAr;

  /// How many times a scan was asked for.
  int scanCalls = 0;

  int get queuedCount => _queue.length;

  void queuePayload(String payload) => _queue.add(payload);

  @override
  Future<SukoonTicketScanV33?> scanOnce() async {
    scanCalls++;
    if (_queue.isEmpty) return null;
    return SukoonTicketScanV33(
      payload: _queue.removeAt(0),
      scannedAt: _clock(),
      sourceLabelAr: sourceLabelAr,
    );
  }
}

/// One scan judged by the door ledger: the scan, the v32 result
/// (null when there was no scan), and an Arabic line for the
/// door host that covers both.
@immutable
class SukoonTicketScanCheckInV33 {
  const SukoonTicketScanCheckInV33({
    required this.scan,
    required this.result,
    required this.explanationAr,
  });

  final SukoonTicketScanV33? scan;
  final SukoonCheckInResultV32? result;
  final String explanationAr;

  bool get accepted => result?.accepted ?? false;
  bool get hadScan => scan != null;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV33Version,
    'scan': scan?.toJson(),
    'accepted': accepted,
    'outcome': result?.outcome.name,
    'explanationAr': explanationAr,
  };
}

/// Feeds camera scans into v32's offline check-in ledger. The
/// ledger's rules judge every scan unchanged — expiry, tamper,
/// room, seat, duplicates — so a camera changes how a payload
/// arrives, never whether it is believed.
class SukoonSeatScanCheckInServiceV33 {
  const SukoonSeatScanCheckInServiceV33({
    required this.ledger,
    required this.camera,
  });

  final SukoonCheckInLedgerV32 ledger;
  final SukoonTicketCameraAdapterV33 camera;

  /// Judges one already-scanned [scan] at this door.
  SukoonTicketScanCheckInV33 checkInScan(
    SukoonTicketScanV33 scan, {
    String gateLabelAr = 'الباب الرئيسي',
  }) {
    final SukoonCheckInResultV32 result = ledger.checkIn(
      scan.payload,
      at: scan.scannedAt,
      gateLabelAr: gateLabelAr,
    );
    return SukoonTicketScanCheckInV33(
      scan: scan,
      result: result,
      explanationAr: 'مسح من ${scan.sourceLabelAr}: ${result.reasonAr}',
    );
  }

  /// Asks the camera for one scan and checks it in. No scan, no
  /// check-in — the result says so instead of inventing a guest.
  Future<SukoonTicketScanCheckInV33> scanAndCheckIn({
    String gateLabelAr = 'الباب الرئيسي',
  }) async {
    final SukoonTicketScanV33? scan = await camera.scanOnce();
    if (scan == null) {
      return const SukoonTicketScanCheckInV33(
        scan: null,
        result: null,
        explanationAr:
            'الكاميرا ما قرتش رمز — مفيش دخول اتسجل. قرّب '
            'التذكرة من الكاميرا وحاول تاني.',
      );
    }
    return checkInScan(scan, gateLabelAr: gateLabelAr);
  }
}

// ===========================================================================
// Widgets: ledger pieces for the cap, the karaoke, the seat map
// ===========================================================================

/// The learned cap (and its island/voice schedule, when given)
/// as a ledger panel: cap first, then confidence, evidence and
/// the schedule times with their numbers.
class SukoonMorningCapCardV33 extends StatelessWidget {
  const SukoonMorningCapCardV33({
    super.key,
    required this.suggestion,
    this.schedule,
    this.onApplyCap,
    this.onKeepCap,
  });
  final SukoonMorningCapSuggestionV33 suggestion;
  final SukoonIslandVoiceSchedulePlanV33? schedule;
  final VoidCallback? onApplyCap;
  final VoidCallback? onKeepCap;

  @override
  Widget build(BuildContext context) {
    final SukoonMorningCapSuggestionV33 s = suggestion;
    final SukoonIslandVoiceSchedulePlanV33? p = schedule;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'حد تأخير ملخص الصبح',
            titleAr: 'الحد الشخصي: ${s.capLabelAr}',
            noteAr: s.explanationAr,
          ),
          _Meter(fraction: s.confidencePermille / 1000),
          const SizedBox(height: 4),
          _LedgerRow(
            index: '01',
            label: 'الثقة',
            value: s.confidenceLabelAr,
            note: s.status.labelAr,
          ),
          _LedgerRow(
            index: '02',
            label: 'الأدلة',
            value: '${_arabicDigits(s.observationsCounted)} صباح',
            note:
                'قبول بوزن ${_arabicDecimal(s.acceptingWeight)} · '
                'رفض بوزن ${_arabicDecimal(s.negativeWeight)}',
          ),
          _LedgerRow(
            index: '03',
            label: 'الحدود الصلبة',
            value: '${_arabicDigits(s.hardCapMinutes)} دقيقة',
            note:
                'والملخص ما يوصلش بعد ${_clockLabel(s.latestMinuteOfDay)} '
                'مهما كانت الأدلة',
            last: p == null && onApplyCap == null && onKeepCap == null,
          ),
          if (p != null) ...<Widget>[
            _LedgerRow(
              index: '04',
              label: 'حبة الجزيرة',
              value: p.islandLabelAr,
              note: 'الملخص نفسه ${p.summaryLabelAr}',
            ),
            _LedgerRow(
              index: '05',
              label: 'الملخص بالصوت',
              value: p.voiceLabelAr,
              note:
                  'ساعات الهدوء ${p.quietLabelAr} — الصوت ما '
                  'بيتكلمش فيها',
              last: onApplyCap == null && onKeepCap == null,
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

/// The karaoke cursor as a ledger panel: current line large,
/// current word and next line named, sung meter with its exact
/// permille. A DAW project, when given, adds its track/marker
/// counts and an export action the host wires up.
class SukoonKaraokeCardV33 extends StatelessWidget {
  const SukoonKaraokeCardV33({
    super.key,
    required this.track,
    required this.positionMs,
    this.dawProject,
    this.onExportDaw,
  });
  final SukoonKaraokeTrackV33 track;
  final double positionMs;
  final SukoonDawProjectV33? dawProject;
  final VoidCallback? onExportDaw;

  @override
  Widget build(BuildContext context) {
    final SukoonKaraokePositionV33 pos = track.positionAt(positionMs);
    final SukoonDawProjectV33? daw = dawProject;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'كاراوكي الدويتو — ${track.titleAr}',
            titleAr: pos.line?.text ?? pos.phase.labelAr,
            noteAr: pos.statusAr,
          ),
          _Meter(fraction: pos.sungPermille / 1000),
          const SizedBox(height: 4),
          _LedgerRow(
            index: '01',
            label: 'اتغنى',
            value: '${_arabicDigits((pos.sungPermille / 10).round())}٪',
            note:
                '${_arabicDigits(pos.wordsSung)} من '
                '${_arabicDigits(pos.totalWords)} كلمة',
          ),
          _LedgerRow(
            index: '02',
            label: 'الكلمة الحالية',
            value: pos.word?.text ?? '—',
            note: pos.line == null
                ? pos.phase.labelAr
                : 'من ${pos.line!.sectionLabelAr} · توقيت الكلمات '
                      'تقدير معلن',
          ),
          _LedgerRow(
            index: '03',
            label: 'السطر اللي جاي',
            value: pos.nextLine?.sectionLabelAr ?? '—',
            note: pos.nextLine?.text ?? 'مفيش سطر بعد ده',
            last: daw == null && onExportDaw == null,
          ),
          if (daw != null)
            _LedgerRow(
              index: '04',
              label: 'مشروع الـDAW',
              value:
                  '${_arabicDigits(daw.exportableTracks)} من '
                  '${_arabicDigits(daw.tracks.length)} تراك',
              note:
                  '${_arabicDigits(daw.markers.length)} علامة على '
                  'بدايات الأجزاء — اللي من غير عينات من عندك '
                  'مذكور بمشكلته',
              last: onExportDaw == null,
            ),
          if (onExportDaw != null)
            _TextAction(labelAr: 'صدّر مشروع الـDAW', onTap: onExportDaw!),
        ],
      ),
    );
  }
}

/// The seat map as a ledger panel: counts first, then one wrap
/// of solid seat chips per row (sage sold, sand held, hairline
/// blocked, surface available with a sage edge), each chip a
/// real tap target the host wires to [onSeatTap]. No glow, no
/// emoji — the seat number is the label.
class SukoonSeatMapCardV33 extends StatelessWidget {
  const SukoonSeatMapCardV33({
    super.key,
    required this.seatMap,
    this.onSeatTap,
    this.maxRowsShown,
  });
  final SukoonAudienceSeatMapV33 seatMap;
  final void Function(SukoonSeatCellV33 cell)? onSeatTap;

  /// Cap on rendered rows for very large rooms; the counts
  /// above always cover the whole room.
  final int? maxRowsShown;

  Color _fill(SukoonSeatStateV33 state) => switch (state) {
    SukoonSeatStateV33.available => _surface,
    SukoonSeatStateV33.held => _heldFill,
    SukoonSeatStateV33.sold => _soldFill,
    SukoonSeatStateV33.blocked => _blockedFill,
  };

  Color _inkFor(SukoonSeatStateV33 state) =>
      state == SukoonSeatStateV33.sold ? _surface : _ink;

  @override
  Widget build(BuildContext context) {
    final SukoonAudienceSeatMapV33 m = seatMap;
    final List<int> rows = m.rowNumbers;
    final int shown = maxRowsShown == null
        ? rows.length
        : math.min(rows.length, math.max(0, maxRowsShown!));
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'خريطة مقاعد — ${m.roomLabelAr}',
            titleAr:
                '${_arabicDigits(m.availableCount)} مقعد متاح من '
                '${_arabicDigits(m.capacity)}',
            noteAr: m.summaryAr,
          ),
          _Meter(fraction: m.capacity == 0 ? 0 : m.soldCount / m.capacity),
          const SizedBox(height: 4),
          _LedgerRow(
            index: '01',
            label: 'محجوز مؤقتًا',
            value: '${_arabicDigits(m.heldCount)} مقعد',
            note: 'الحجز بيخلص ويرجع متاح لوحده',
          ),
          _LedgerRow(
            index: '02',
            label: 'مباع',
            value: '${_arabicDigits(m.soldCount)} مقعد',
            note:
                'إيراد ${sukoonPiastresLabelArV33(m.soldTotalPiastres)} '
                'بالظبط',
          ),
          _LedgerRow(
            index: '03',
            label: 'مقفول',
            value: '${_arabicDigits(m.blockedCount)} مقعد',
            note: 'المقفول مش للبيع — طاقم أو رؤية محجوبة',
          ),
          const SizedBox(height: 8),
          for (int r = 0; r < shown; r++) ...<Widget>[
            Text(
              'صف ${_arabicDigits(rows[r])}',
              style: _body(13, FontWeight.w700, _sage),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final SukoonSeatCellV33 cell in m.seatsInRow(rows[r]))
                  Semantics(
                    button: onSeatTap != null,
                    label:
                        '${cell.labelAr} — ${cell.state.labelAr} — '
                        '${cell.priceLabelAr}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onSeatTap == null ? null : () => onSeatTap!(cell),
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _fill(cell.state),
                          borderRadius: _petal(12),
                          border: Border.all(
                            color: cell.isAvailable ? _sage : _hairline,
                          ),
                        ),
                        child: Text(
                          _arabicDigits(cell.seat),
                          style: _body(
                            13,
                            FontWeight.w800,
                            _inkFor(cell.state),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (shown < rows.length)
            Text(
              'و${_arabicDigits(rows.length - shown)} صف كمان في '
              'القاعة — الأعداد اللي فوق على القاعة كلها.',
              style: _body(13, FontWeight.w500, _muted),
            ),
        ],
      ),
    );
  }
}
