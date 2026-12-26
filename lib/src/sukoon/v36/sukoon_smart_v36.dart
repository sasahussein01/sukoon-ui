// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v36 (smart) — the morning voice learns the user's own
/// window from how they reacted to deferrals, karaoke alignment
/// grows from one singer (v35) to many singers each with their own
/// pulses, offset and drift, and dynamic pricing (v35) only moves
/// for audience members who actually consented, inside declared
/// bounds, with an audit log anyone can export and re-read.
///
/// Three linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no recording, no TTS engine, no
/// socket, no network, no timers, no file-system reads — every
/// clock is passed in as integer minutes/days, so results are
/// deterministic and testable). Pure Dart: `dart:convert` only,
/// no Flutter, no packages — the coordinator may wrap these in
/// widgets, the logic itself needs none:
///
///  * [SukoonVoiceDelayLearnerV36] — each morning the host reports
///    how the user reacted when the voice summary was deferred
///    (accepted it, snoozed it later, dismissed it, said too
///    early / too late, played it at once). Every reaction implies
///    a preferred minute with a stated weight; older reactions
///    decay by a stated integer rule (half weight at the
///    half-life), and the learner returns ONE personal voice
///    window — centre, half-width, per-mille confidence — with
///    every contribution listed, so the window is auditable, not
///    magic. [SukoonVoiceDelayLearnerV36.propose] then schedules
///    inside that window when confidence is high enough, and
///    quiet hours are NEVER violated: a candidate inside quiet
///    is deferred to the end of quiet, or skipped for that
///    morning when quiet would push it past the latest minute
///    or across midnight, either outcome declared in Arabic.
///    Urgent items bypass window and quiet alike, always.
///  * [SukoonMultiSingerKaraokeAlignerV36] — per singer, the host
///    supplies that singer's lyric lines and that singer's own
///    onset pulses (integer milliseconds from its own recording
///    analysis). Words are matched to pulses by dynamic
///    programming (monotonic, one pulse per word at most,
///    distance-capped) independently per singer, so two singers
///    pulsing at the same millisecond never steal each other's
///    words. Each singer gets a measured offset (median pulse
///    minus expected), a drift (least-squares slope in per-mille
///    and ms-per-minute, only when the matched span is wide
///    enough to mean anything), and a per-mille confidence that
///    is a stated heuristic, not a probability. Unmatched words
///    are estimated from expected + offset + drift and labelled
///    estimated. The DAW export carries one marker track per
///    singer — JSON, generic text, Reaper-style `.rpp` —
///    deterministic byte-for-byte (singers sorted by id, fixed
///    formatting, no timestamps), and no audio item anywhere:
///    this library invents no audio and records none.
///  * [SukoonConsentedDynamicPricingV36] — declared floor/base/
///    ceiling (the cap) in exact integer piastres, published up
///    front and written as the first audit entry. The dynamic
///    price moves by a stated integer rule, is stepped, then
///    clamped LAST to the member's effective cap — the declared
///    ceiling, or the member's own lower cap when they granted
///    consent with one — so a price can never exceed the cap.
///    Consent is explicit state per audience member (not asked,
///    granted, granted with cap, declined, revoked, expired);
///    without live consent the price simply stays at the
///    declared base and the audit says why. A personal cap below
///    the declared floor is honoured by refusing the quote, not
///    by breaking either bound. Every consent transition and
///    every reprice — changed, unchanged or refused — lands in
///    an append-only audit log exportable as deterministic JSON
///    or text.
///
/// Honest limits, stated where they bite: a learned window is a
/// weighted summary of past reactions, not knowledge of the user;
/// confidence is a sample-size/spread heuristic. Pulses are only
/// as honest as the host's recording analysis; alignment matches
/// numbers to words and cannot hear whether a pulse was really
/// that singer's word. Consent recorded here is only as real as
/// the host's consent capture; the bounds, the rule and every
/// move are published so pricing is auditable, not automatically
/// fair. Money is integer piastres, times integer
/// minutes/milliseconds, confidence integer per-mille throughout.
///
/// Design: calm identity (docs/ANTI_SLOP.md). No glow, no hype
/// copy, no fake metrics — every number below is computed from
/// its inputs and explained in Arabic with the numbers.
library;

import 'dart:convert';

/// Version stamp for v36 smart artifacts.
const String sukoonSmartV36Version = '36.0.0';

// Shared integer/Arabic helpers (file-local, v27–v35 voice) ---------------

int _clampInt(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

/// Signed division rounded half away from zero, integer math only.
int _roundDiv(int numerator, int denominator) {
  assert(denominator > 0);
  if (numerator >= 0) return (numerator + denominator ~/ 2) ~/ denominator;
  return -((-numerator + denominator ~/ 2) ~/ denominator);
}

String _arabicDigits(int v) {
  final String sign = v < 0 ? '−' : '';
  return '$sign${v.abs().toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join()}';
}

/// Minute-of-day as an Arabic clock label: 465 → «٧:٤٥».
String _clockLabel(int minuteOfDay) {
  final int m = ((minuteOfDay % 1440) + 1440) % 1440;
  final int h = m ~/ 60;
  final int min = m % 60;
  return '${_arabicDigits(h)}:${_arabicDigits(min).padLeft(2, '٠')}';
}

/// Per-mille as an Arabic percent: 850 → «٨٥٪».
String _percentLabel(int permille) => '${_arabicDigits((permille + 5) ~/ 10)}٪';

/// Piastres as Arabic pounds/piastres: 12345 → «١٢٣ جنيه و٤٥ قرش».
String _piastresLabel(int piastres) {
  final int pounds = piastres ~/ 100;
  final int rest = piastres % 100;
  if (pounds == 0) return '${_arabicDigits(rest)} قرش';
  if (rest == 0) return '${_arabicDigits(pounds)} جنيه';
  return '${_arabicDigits(pounds)} جنيه و${_arabicDigits(rest)} قرش';
}

/// Milliseconds as fixed Latin seconds for DAW files: 12345 →
/// `12.345`. DAW formats are machine formats; digits stay Latin
/// and fixed-width so exports are byte-for-byte deterministic.
String _secondsFixed(int ms) {
  final int whole = ms ~/ 1000;
  final int frac = (ms % 1000).abs();
  return '$whole.${frac.toString().padLeft(3, '0')}';
}

String _escapeTextField(String s) =>
    s.replaceAll('|', '/').replaceAll('\n', ' ').replaceAll('\r', ' ');

// ===========================================================================
// 1) Morning voice delay learning
// ===========================================================================

/// The user's quiet hours as minutes of day. A window whose start
/// equals its end is no quiet at all; a start after the end wraps
/// past midnight (٢٢:٠٠ → ٧:٠٠). Integer minutes throughout.
/// Same semantics as v35, restated here so v36 stands alone.
class SukoonQuietHoursV36 {
  const SukoonQuietHoursV36({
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

  /// Minutes from [minuteOfDay] until quiet ends; 0 when not in
  /// quiet. The end minute itself is not quiet ([start, end)).
  int minutesUntilQuietEnd(int minuteOfDay) {
    if (!isQuietAt(minuteOfDay)) return 0;
    final int m = ((minuteOfDay % 1440) + 1440) % 1440;
    final int wait = (_end - m) % 1440;
    return wait == 0 ? 1440 : wait;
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

  factory SukoonQuietHoursV36.fromJson(Map<String, Object?> json) =>
      SukoonQuietHoursV36(
        startMinuteOfDay: (json['startMinuteOfDay']! as num).toInt(),
        endMinuteOfDay: (json['endMinuteOfDay']! as num).toInt(),
      );
}

/// How the user reacted when a morning voice summary was deferred
/// (or offered) at a proposed minute. Each reaction implies a
/// preferred minute by a stated offset — see
/// [SukoonVoiceDelayLearnerV36] for the exact table.
enum SukoonVoiceDeferralReactionV36 {
  /// Let it speak at the proposed minute: that minute is right.
  accepted,

  /// Snoozed it: asked for it later by a stated delay.
  snoozed,

  /// Dismissed it that morning: probably too early, weak signal.
  dismissed,

  /// Said/complained it was too early.
  tooEarly,

  /// Said/complained it was too late.
  tooLate,

  /// Played it immediately once allowed: the deferral was longer
  /// than wanted, preferred a little earlier.
  playedImmediately,
}

extension SukoonVoiceDeferralReactionV36X on SukoonVoiceDeferralReactionV36 {
  String get labelAr => switch (this) {
    SukoonVoiceDeferralReactionV36.accepted => 'قبل الصوت في وقته',
    SukoonVoiceDeferralReactionV36.snoozed => 'أجّل الصوت لقدام',
    SukoonVoiceDeferralReactionV36.dismissed => 'رفض الصوت النهاردة',
    SukoonVoiceDeferralReactionV36.tooEarly => 'قال بدري قوي',
    SukoonVoiceDeferralReactionV36.tooLate => 'قال متأخر قوي',
    SukoonVoiceDeferralReactionV36.playedImmediately =>
      'شغّله فورًا أول ما اتسمح',
  };
}

/// One morning's observed reaction, as the host reports it.
/// [dayIndex] is any host day counter (days since an epoch);
/// only differences matter, for decay.
class SukoonVoiceReactionObservationV36 {
  const SukoonVoiceReactionObservationV36({
    required this.dayIndex,
    required this.proposedMinuteOfDay,
    required this.reaction,
    this.requestedDelayMinutes,
    this.explicitPreferredMinuteOfDay,
    this.wasUrgent = false,
  });

  final int dayIndex;

  /// The minute the voice was proposed/deferred to that morning.
  final int proposedMinuteOfDay;
  final SukoonVoiceDeferralReactionV36 reaction;

  /// For [SukoonVoiceDeferralReactionV36.snoozed]: how many
  /// minutes later the user asked for. Null means the stated
  /// default of ٣٠. Clamped to ٥..١٨٠ when used, and declared.
  final int? requestedDelayMinutes;

  /// When the user stated a preferred minute outright, it wins
  /// over the reaction's implied offset, at full weight.
  final int? explicitPreferredMinuteOfDay;

  /// Urgent items bypass everything and teach nothing about the
  /// preferred window; such observations are excluded, declared.
  final bool wasUrgent;

  Map<String, Object?> toJson() => <String, Object?>{
    'dayIndex': dayIndex,
    'proposedMinuteOfDay': proposedMinuteOfDay,
    'reaction': reaction.name,
    'requestedDelayMinutes': requestedDelayMinutes,
    'explicitPreferredMinuteOfDay': explicitPreferredMinuteOfDay,
    'wasUrgent': wasUrgent,
  };

  factory SukoonVoiceReactionObservationV36.fromJson(
    Map<String, Object?> json,
  ) => SukoonVoiceReactionObservationV36(
    dayIndex: (json['dayIndex']! as num).toInt(),
    proposedMinuteOfDay: (json['proposedMinuteOfDay']! as num).toInt(),
    reaction: SukoonVoiceDeferralReactionV36.values.byName(
      json['reaction']! as String,
    ),
    requestedDelayMinutes: (json['requestedDelayMinutes'] as num?)?.toInt(),
    explicitPreferredMinuteOfDay: (json['explicitPreferredMinuteOfDay'] as num?)
        ?.toInt(),
    wasUrgent: json['wasUrgent']! as bool,
  );
}

/// One observation's contribution to the learned window: the
/// implied preferred minute, its weight before and after decay,
/// or the Arabic reason it was excluded. The ledger behind the
/// window — nothing is averaged in secret.
class SukoonVoiceLearningContributionV36 {
  const SukoonVoiceLearningContributionV36({
    required this.observationIndex,
    required this.ageDays,
    required this.preferredMinuteOfDay,
    required this.baseWeightPermille,
    required this.decayedWeightPermille,
    required this.used,
    required this.explanationAr,
  });

  final int observationIndex;

  /// `todayDayIndex - observation.dayIndex`; negative is future.
  final int ageDays;

  /// Implied preferred minute, clamped to the morning band
  /// ٤:٠٠..١٢:٠٠; null when excluded before it could imply one.
  final int? preferredMinuteOfDay;
  final int baseWeightPermille;

  /// Weight after decay; 0 when excluded.
  final int decayedWeightPermille;
  final bool used;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'observationIndex': observationIndex,
    'ageDays': ageDays,
    'preferredMinuteOfDay': preferredMinuteOfDay,
    'baseWeightPermille': baseWeightPermille,
    'decayedWeightPermille': decayedWeightPermille,
    'used': used,
    'explanationAr': explanationAr,
  };
}

/// A contiguous minute segment `[startMinute, endMinute)` of a
/// day, e.g. the part of the learned window outside quiet hours.
class SukoonMinuteSegmentV36 {
  const SukoonMinuteSegmentV36({
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
  });

  final int startMinuteOfDay;
  final int endMinuteOfDay;

  int get lengthMinutes => endMinuteOfDay - startMinuteOfDay;

  String get labelAr =>
      'من ${_clockLabel(startMinuteOfDay)} لـ${_clockLabel(endMinuteOfDay)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'startMinuteOfDay': startMinuteOfDay,
    'endMinuteOfDay': endMinuteOfDay,
    'lengthMinutes': lengthMinutes,
  };
}

/// The learned personal voice window: where morning voice belongs
/// for this user, how sure the learner is, and the full ledger.
class SukoonLearnedVoiceWindowV36 {
  const SukoonLearnedVoiceWindowV36({
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
    required this.centerMinuteOfDay,
    required this.halfWidthMinutes,
    required this.confidencePermille,
    required this.observationCount,
    required this.usedCount,
    required this.excludedCount,
    required this.effectiveWeightPermille,
    required this.meanDeviationMinutes,
    required this.contributions,
    required this.explanationAr,
  });

  final int startMinuteOfDay;
  final int endMinuteOfDay;
  final int centerMinuteOfDay;
  final int halfWidthMinutes;

  /// Stated heuristic (sample size × spread), not a probability.
  final int confidencePermille;
  final int observationCount;
  final int usedCount;
  final int excludedCount;

  /// Sum of decayed weights; ١٠٠٠ ≈ one fresh full-weight morning.
  final int effectiveWeightPermille;

  /// Weighted mean distance of preferred minutes from the centre.
  final int meanDeviationMinutes;
  final List<SukoonVoiceLearningContributionV36> contributions;
  final String explanationAr;

  bool get isLearned => usedCount > 0;

  bool contains(int minuteOfDay) {
    final int m = ((minuteOfDay % 1440) + 1440) % 1440;
    return m >= startMinuteOfDay && m <= endMinuteOfDay;
  }

  String get labelAr =>
      'من ${_clockLabel(startMinuteOfDay)} لـ${_clockLabel(endMinuteOfDay)} '
      '(المركز ${_clockLabel(centerMinuteOfDay)}، الثقة '
      '${_percentLabel(confidencePermille)})';

  /// The parts of this window that lie OUTSIDE [quiet] — where
  /// voice may actually speak. Empty means quiet covers the whole
  /// learned window; scheduling then defers past quiet or skips,
  /// it never speaks inside quiet to honour the window.
  List<SukoonMinuteSegmentV36> segmentsOutsideQuiet(SukoonQuietHoursV36 quiet) {
    final List<SukoonMinuteSegmentV36> segments = <SukoonMinuteSegmentV36>[];
    int? runStart;
    for (int m = startMinuteOfDay; m <= endMinuteOfDay; m++) {
      final bool free = !quiet.isQuietAt(m);
      if (free && runStart == null) runStart = m;
      if (!free && runStart != null) {
        segments.add(
          SukoonMinuteSegmentV36(startMinuteOfDay: runStart, endMinuteOfDay: m),
        );
        runStart = null;
      }
    }
    if (runStart != null) {
      segments.add(
        SukoonMinuteSegmentV36(
          startMinuteOfDay: runStart,
          endMinuteOfDay: endMinuteOfDay + 1,
        ),
      );
    }
    return segments;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV36Version,
    'startMinuteOfDay': startMinuteOfDay,
    'endMinuteOfDay': endMinuteOfDay,
    'centerMinuteOfDay': centerMinuteOfDay,
    'halfWidthMinutes': halfWidthMinutes,
    'confidencePermille': confidencePermille,
    'observationCount': observationCount,
    'usedCount': usedCount,
    'excludedCount': excludedCount,
    'effectiveWeightPermille': effectiveWeightPermille,
    'meanDeviationMinutes': meanDeviationMinutes,
    'isLearned': isLearned,
    'contributions': contributions
        .map((SukoonVoiceLearningContributionV36 c) => c.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };
}

/// What [SukoonVoiceDelayLearnerV36.propose] decided for one
/// morning's voice summary.
enum SukoonVoiceScheduleDispositionV36 {
  /// Speaks at the decided minute, outside quiet hours.
  scheduled,

  /// The candidate fell in quiet hours; moved to the end of
  /// quiet, still that morning and not past the latest minute.
  deferredByQuiet,

  /// Quiet would have pushed it past the latest minute or across
  /// midnight; skipped that morning, declared — never spoken
  /// inside quiet to avoid the skip.
  skippedByQuiet,

  /// Urgent: immediate, bypassing window and quiet alike.
  urgentImmediate,
}

extension SukoonVoiceScheduleDispositionV36X
    on SukoonVoiceScheduleDispositionV36 {
  String get labelAr => switch (this) {
    SukoonVoiceScheduleDispositionV36.scheduled => 'الصوت في وقته',
    SukoonVoiceScheduleDispositionV36.deferredByQuiet =>
      'الصوت اتأجل لنهاية الهدوء',
    SukoonVoiceScheduleDispositionV36.skippedByQuiet =>
      'الصوت اتلغى النهاردة عشان الهدوء',
    SukoonVoiceScheduleDispositionV36.urgentImmediate => 'عاجل — فورًا',
  };

  bool get willSpeak =>
      this != SukoonVoiceScheduleDispositionV36.skippedByQuiet;
}

/// One scheduling decision: the minute (null when skipped), how
/// it got there, and the Arabic why with the numbers.
class SukoonVoiceScheduleDecisionV36 {
  const SukoonVoiceScheduleDecisionV36({
    required this.disposition,
    required this.desiredMinuteOfDay,
    required this.candidateMinuteOfDay,
    required this.minuteOfDay,
    required this.dayOffset,
    required this.movedIntoLearnedWindow,
    required this.insideLearnedWindow,
    required this.quietViolated,
    required this.explanationAr,
  });

  final SukoonVoiceScheduleDispositionV36 disposition;

  /// What the host asked for, before window/quiet rules.
  final int desiredMinuteOfDay;

  /// After clamping into the learned window (when applied),
  /// before quiet rules.
  final int candidateMinuteOfDay;

  /// The minute voice may speak; null only when skipped.
  final int? minuteOfDay;

  /// 0 = same morning. A deferral that would cross midnight is
  /// skipped instead, so this is 0 for every speaking decision;
  /// it exists so the skip can state what it refused.
  final int dayOffset;
  final bool movedIntoLearnedWindow;
  final bool insideLearnedWindow;

  /// Always false except [SukoonVoiceScheduleDispositionV36
  /// .urgentImmediate] inside quiet — the one declared bypass.
  final bool quietViolated;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV36Version,
    'disposition': disposition.name,
    'desiredMinuteOfDay': desiredMinuteOfDay,
    'candidateMinuteOfDay': candidateMinuteOfDay,
    'minuteOfDay': minuteOfDay,
    'dayOffset': dayOffset,
    'movedIntoLearnedWindow': movedIntoLearnedWindow,
    'insideLearnedWindow': insideLearnedWindow,
    'quietViolated': quietViolated,
    'explanationAr': explanationAr,
  };
}

/// Learns a personal morning-voice window from reactions to
/// deferral, and schedules voice inside it without ever breaking
/// quiet hours.
///
/// Stated rule (inspectable, integer minutes throughout): each
/// reaction implies a preferred minute — accepted: the proposed
/// minute (weight ١٠٠٠‰); snoozed: proposed + requested delay,
/// default ٣٠, clamped ٥..١٨٠ (٩٠٠‰); too early: +٣٠ (٨٠٠‰);
/// too late: −٣٠ (٨٠٠‰); played immediately: −١٥ (٧٠٠‰);
/// dismissed: +٤٥ (٣٥٠‰, a weak signal). An explicitly stated
/// preferred minute overrides the offset at ١٠٠٠‰. Preferred
/// minutes are clamped to the morning band ٤:٠٠..١٢:٠٠. Weight
/// decays as `base × halfLife ÷ (halfLife + ageDays)` — exactly
/// half at the half-life (default ١٤ days), a quarter at three
/// half-lives — integer math, no floats. Centre is the weighted
/// mean; half-width is weighted mean deviation + ١٥, clamped
/// ١٥..٩٠. Confidence = sample factor
/// `effective × ١٠٠٠ ÷ (effective + ٣٠٠٠)` times spread factor
/// `clamp(١٠٠٠ − deviation × ١٠, ٢٠٠, ١٠٠٠)`, capped ٩٥٠‰ — a
/// stated heuristic, not a probability. Future-dated and urgent
/// observations are excluded and declared, never silently used.
///
/// Scheduling: when confidence reaches [minConfidencePermille]
/// the desired minute is clamped into the learned window; then
/// quiet rules apply LAST and absolutely — inside quiet means
/// defer to quiet's end, and if that lands past
/// [latestMinuteOfDay] (default ١١:٠٠) or across midnight the
/// voice is skipped that morning, declared. Urgent bypasses
/// window and quiet, always.
class SukoonVoiceDelayLearnerV36 {
  const SukoonVoiceDelayLearnerV36({
    this.halfLifeDays = 14,
    this.minConfidencePermille = 300,
    this.latestMinuteOfDay = 11 * 60,
    this.defaultWindowStartMinuteOfDay = 7 * 60 + 30,
    this.defaultWindowEndMinuteOfDay = 9 * 60 + 30,
  });

  final int halfLifeDays;
  final int minConfidencePermille;

  /// A quiet deferral landing after this minute is skipped.
  final int latestMinuteOfDay;
  final int defaultWindowStartMinuteOfDay;
  final int defaultWindowEndMinuteOfDay;

  static const int morningBandStartMinute = 4 * 60;
  static const int morningBandEndMinute = 12 * 60;

  /// Base weight per reaction, per-mille, before decay.
  static int baseWeightFor(SukoonVoiceDeferralReactionV36 reaction) =>
      switch (reaction) {
        SukoonVoiceDeferralReactionV36.accepted => 1000,
        SukoonVoiceDeferralReactionV36.snoozed => 900,
        SukoonVoiceDeferralReactionV36.dismissed => 350,
        SukoonVoiceDeferralReactionV36.tooEarly => 800,
        SukoonVoiceDeferralReactionV36.tooLate => 800,
        SukoonVoiceDeferralReactionV36.playedImmediately => 700,
      };

  SukoonLearnedVoiceWindowV36 learn({
    required List<SukoonVoiceReactionObservationV36> observations,
    required int todayDayIndex,
  }) {
    if (halfLifeDays <= 0) {
      throw ArgumentError(
        'عمر النصف للتعلم لازم يبقى أكبر من صفر يوم — وصلنا '
        '${_arabicDigits(halfLifeDays)}.',
      );
    }
    final List<SukoonVoiceLearningContributionV36> contributions =
        <SukoonVoiceLearningContributionV36>[];
    int effectiveWeight = 0;
    int weightedMinuteSum = 0;
    int used = 0;

    for (int i = 0; i < observations.length; i++) {
      final SukoonVoiceReactionObservationV36 obs = observations[i];
      final int ageDays = todayDayIndex - obs.dayIndex;
      final int baseWeight = obs.explicitPreferredMinuteOfDay != null
          ? 1000
          : baseWeightFor(obs.reaction);
      if (obs.wasUrgent) {
        contributions.add(
          SukoonVoiceLearningContributionV36(
            observationIndex: i,
            ageDays: ageDays,
            preferredMinuteOfDay: null,
            baseWeightPermille: baseWeight,
            decayedWeightPermille: 0,
            used: false,
            explanationAr:
                'ملاحظة ${_arabicDigits(i + 1)} كانت عاجلة — العاجل '
                'بيعدي كل حاجة ومبيعلمش النافذة، فاتستبعدت.',
          ),
        );
        continue;
      }
      if (ageDays < 0) {
        contributions.add(
          SukoonVoiceLearningContributionV36(
            observationIndex: i,
            ageDays: ageDays,
            preferredMinuteOfDay: null,
            baseWeightPermille: baseWeight,
            decayedWeightPermille: 0,
            used: false,
            explanationAr:
                'ملاحظة ${_arabicDigits(i + 1)} تاريخها في المستقبل '
                '(${_arabicDigits(-ageDays)} يوم لقدام) — اتستبعدت، '
                'التعلم من بكرة مش تعلم.',
          ),
        );
        continue;
      }
      final int proposed = ((obs.proposedMinuteOfDay % 1440) + 1440) % 1440;
      final int preferredRaw;
      final String impliedAr;
      if (obs.explicitPreferredMinuteOfDay != null) {
        preferredRaw =
            ((obs.explicitPreferredMinuteOfDay! % 1440) + 1440) % 1440;
        impliedAr =
            'المستخدم قال صراحة إنه بيحب الصوت '
            '${_clockLabel(preferredRaw)}';
      } else {
        final int offset = switch (obs.reaction) {
          SukoonVoiceDeferralReactionV36.accepted => 0,
          SukoonVoiceDeferralReactionV36.snoozed => _clampInt(
            obs.requestedDelayMinutes ?? 30,
            5,
            180,
          ),
          SukoonVoiceDeferralReactionV36.dismissed => 45,
          SukoonVoiceDeferralReactionV36.tooEarly => 30,
          SukoonVoiceDeferralReactionV36.tooLate => -30,
          SukoonVoiceDeferralReactionV36.playedImmediately => -15,
        };
        preferredRaw = proposed + offset;
        impliedAr =
            '${obs.reaction.labelAr} لما اتعرض الصوت '
            '${_clockLabel(proposed)}، فالمفضل الضمني '
            '${_clockLabel(preferredRaw)}'
            '${offset == 0 ? '' : ' (${offset > 0 ? '+' : '−'}${_arabicDigits(offset.abs())} دقيقة)'}';
      }
      final int preferred = _clampInt(
        preferredRaw,
        morningBandStartMinute,
        morningBandEndMinute,
      );
      final int decayed = baseWeight * halfLifeDays ~/ (halfLifeDays + ageDays);
      effectiveWeight += decayed;
      weightedMinuteSum += preferred * decayed;
      used++;
      contributions.add(
        SukoonVoiceLearningContributionV36(
          observationIndex: i,
          ageDays: ageDays,
          preferredMinuteOfDay: preferred,
          baseWeightPermille: baseWeight,
          decayedWeightPermille: decayed,
          used: true,
          explanationAr:
              'ملاحظة ${_arabicDigits(i + 1)} من '
              '${_arabicDigits(ageDays)} يوم: $impliedAr'
              '${preferred != preferredRaw ? '، واتثبت جوه شريط الصبح ${_clockLabel(morningBandStartMinute)}..${_clockLabel(morningBandEndMinute)} عند ${_clockLabel(preferred)}' : ''}'
              '. الوزن ${_arabicDigits(baseWeight)}‰ بقى '
              '${_arabicDigits(decayed)}‰ بعد الاضمحلال (نصف العمر '
              '${_arabicDigits(halfLifeDays)} يوم).',
        ),
      );
    }

    final int excluded = observations.length - used;
    if (used == 0 || effectiveWeight == 0) {
      final int center =
          (defaultWindowStartMinuteOfDay + defaultWindowEndMinuteOfDay) ~/ 2;
      return SukoonLearnedVoiceWindowV36(
        startMinuteOfDay: defaultWindowStartMinuteOfDay,
        endMinuteOfDay: defaultWindowEndMinuteOfDay,
        centerMinuteOfDay: center,
        halfWidthMinutes:
            (defaultWindowEndMinuteOfDay - defaultWindowStartMinuteOfDay) ~/ 2,
        confidencePermille: 0,
        observationCount: observations.length,
        usedCount: 0,
        excludedCount: excluded,
        effectiveWeightPermille: 0,
        meanDeviationMinutes: 0,
        contributions: contributions,
        explanationAr:
            'لسه مفيش ملاحظات صالحة للتعلم '
            '(${_arabicDigits(observations.length)} وصلت، '
            '${_arabicDigits(excluded)} اتستبعدت) — النافذة الافتراضية '
            'من ${_clockLabel(defaultWindowStartMinuteOfDay)} '
            'لـ${_clockLabel(defaultWindowEndMinuteOfDay)} بثقة '
            '${_percentLabel(0)}، ومش هتتحرك بيها أي جدولة لحد ما '
            'تيجي ردود فعل حقيقية.',
      );
    }

    final int center = _roundDiv(weightedMinuteSum, effectiveWeight);
    int weightedDeviationSum = 0;
    for (final SukoonVoiceLearningContributionV36 c in contributions) {
      if (!c.used) continue;
      weightedDeviationSum +=
          (c.preferredMinuteOfDay! - center).abs() * c.decayedWeightPermille;
    }
    final int meanDeviation = _roundDiv(weightedDeviationSum, effectiveWeight);
    final int halfWidth = _clampInt(meanDeviation + 15, 15, 90);
    final int start = _clampInt(
      center - halfWidth,
      morningBandStartMinute,
      morningBandEndMinute,
    );
    final int end = _clampInt(
      center + halfWidth,
      morningBandStartMinute,
      morningBandEndMinute,
    );
    final int sampleFactor = effectiveWeight * 1000 ~/ (effectiveWeight + 3000);
    final int spreadFactor = _clampInt(1000 - meanDeviation * 10, 200, 1000);
    final int confidence = _clampInt(
      sampleFactor * spreadFactor ~/ 1000,
      0,
      950,
    );
    return SukoonLearnedVoiceWindowV36(
      startMinuteOfDay: start,
      endMinuteOfDay: end,
      centerMinuteOfDay: center,
      halfWidthMinutes: halfWidth,
      confidencePermille: confidence,
      observationCount: observations.length,
      usedCount: used,
      excludedCount: excluded,
      effectiveWeightPermille: effectiveWeight,
      meanDeviationMinutes: meanDeviation,
      contributions: contributions,
      explanationAr:
          'اتعلمنا من ${_arabicDigits(used)} ملاحظة '
          '(${_arabicDigits(excluded)} اتستبعدت) بوزن فعّال '
          '${_arabicDigits(effectiveWeight)}‰ بعد الاضمحلال: مركز '
          'النافذة ${_clockLabel(center)}، ونص عرضها '
          '${_arabicDigits(halfWidth)} دقيقة (متوسط انحراف '
          '${_arabicDigits(meanDeviation)} دقيقة + ١٥، مثبت '
          '١٥..٩٠)، فالنافذة من ${_clockLabel(start)} '
          'لـ${_clockLabel(end)}. الثقة ${_percentLabel(confidence)} '
          '— دي قاعدة معلنة من حجم العينة وانتشارها، مش احتمال '
          'مقاس.',
    );
  }

  /// Schedule one morning's voice. Quiet hours are never
  /// violated for non-urgent voice; urgent bypasses everything.
  SukoonVoiceScheduleDecisionV36 propose({
    required int desiredMinuteOfDay,
    required SukoonLearnedVoiceWindowV36 window,
    required SukoonQuietHoursV36 quietHours,
    bool urgent = false,
  }) {
    final int desired = ((desiredMinuteOfDay % 1440) + 1440) % 1440;
    if (urgent) {
      final bool inQuiet = quietHours.isQuietAt(desired);
      return SukoonVoiceScheduleDecisionV36(
        disposition: SukoonVoiceScheduleDispositionV36.urgentImmediate,
        desiredMinuteOfDay: desired,
        candidateMinuteOfDay: desired,
        minuteOfDay: desired,
        dayOffset: 0,
        movedIntoLearnedWindow: false,
        insideLearnedWindow: window.contains(desired),
        quietViolated: inQuiet,
        explanationAr:
            'عاجل: الصوت فورًا ${_clockLabel(desired)}، بيعدي '
            'النافذة المتعلمة وساعات الهدوء '
            '(${quietHours.labelAr})'
            '${inQuiet ? ' — وده التجاوز الوحيد المعلن للهدوء' : ''}.',
      );
    }
    final bool applyWindow =
        window.isLearned && window.confidencePermille >= minConfidencePermille;
    final int candidate = applyWindow
        ? _clampInt(desired, window.startMinuteOfDay, window.endMinuteOfDay)
        : desired;
    final bool moved = candidate != desired;
    final String windowAr = applyWindow
        ? 'النافذة المتعلمة ${window.labelAr}'
              '${moved ? '، فاتنقل الطلب من ${_clockLabel(desired)} لـ${_clockLabel(candidate)}' : '، والطلب جواها أصلًا'}'
        : 'الثقة ${_percentLabel(window.confidencePermille)} أقل من '
              'حد التطبيق ${_percentLabel(minConfidencePermille)}، '
              'فالنافذة ما حرّكتش الطلب';
    if (!quietHours.isQuietAt(candidate)) {
      return SukoonVoiceScheduleDecisionV36(
        disposition: SukoonVoiceScheduleDispositionV36.scheduled,
        desiredMinuteOfDay: desired,
        candidateMinuteOfDay: candidate,
        minuteOfDay: candidate,
        dayOffset: 0,
        movedIntoLearnedWindow: moved,
        insideLearnedWindow: window.contains(candidate),
        quietViolated: false,
        explanationAr:
            'الصوت ${_clockLabel(candidate)}: $windowAr، والوقت '
            'بره ساعات الهدوء (${quietHours.labelAr}) — الهدوء '
            'ما اتكسرش.',
      );
    }
    final int wait = quietHours.minutesUntilQuietEnd(candidate);
    final int deferredAbsolute = candidate + wait;
    final int dayOffset = deferredAbsolute ~/ 1440;
    final int deferred = deferredAbsolute % 1440;
    if (dayOffset > 0 || deferred > latestMinuteOfDay) {
      return SukoonVoiceScheduleDecisionV36(
        disposition: SukoonVoiceScheduleDispositionV36.skippedByQuiet,
        desiredMinuteOfDay: desired,
        candidateMinuteOfDay: candidate,
        minuteOfDay: null,
        dayOffset: dayOffset,
        movedIntoLearnedWindow: moved,
        insideLearnedWindow: window.contains(candidate),
        quietViolated: false,
        explanationAr:
            'الصوت اتلغى النهاردة: $windowAr، بس '
            '${_clockLabel(candidate)} جوه ساعات الهدوء '
            '(${quietHours.labelAr})، ونهاية الهدوء '
            '${_clockLabel(deferred)}'
            '${dayOffset > 0 ? ' تاني يوم' : ''} بعد آخر وقت مسموح '
            '${_clockLabel(latestMinuteOfDay)} — الملخص المكتوب '
            'يوصل، والصوت ما بيكسرش الهدوء عشان يلحق.',
      );
    }
    return SukoonVoiceScheduleDecisionV36(
      disposition: SukoonVoiceScheduleDispositionV36.deferredByQuiet,
      desiredMinuteOfDay: desired,
      candidateMinuteOfDay: candidate,
      minuteOfDay: deferred,
      dayOffset: 0,
      movedIntoLearnedWindow: moved,
      insideLearnedWindow: window.contains(deferred),
      quietViolated: false,
      explanationAr:
          'الصوت اتأجل من ${_clockLabel(candidate)} '
          'لـ${_clockLabel(deferred)}: $windowAr، بس الوقت كان '
          'جوه ساعات الهدوء (${quietHours.labelAr}) فاستنى '
          '${_arabicDigits(wait)} دقيقة لنهايتها — الهدوء ما '
          'اتكسرش، والتأجيل معلن مش صامت.',
    );
  }
}

// ===========================================================================
// 2) Multi-singer karaoke alignment
// ===========================================================================

/// One lyric line for one singer, with host-stated span bounds in
/// integer milliseconds.
class SukoonSingerLineInputV36 {
  const SukoonSingerLineInputV36({
    required this.text,
    required this.startMs,
    required this.endMs,
  });

  final String text;
  final int startMs;
  final int endMs;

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
  };
}

/// One onset pulse from the host's own recording analysis for ONE
/// singer: "this singer started something here", integer
/// milliseconds, optionally with host-stated strength per-mille.
/// This library records nothing and analyses no audio.
class SukoonSingerPulseV36 {
  const SukoonSingerPulseV36({required this.atMs, this.strengthPermille});

  final int atMs;

  /// Host-stated strength 0..1000, when it has one. Used only
  /// for the declared weakness filter; never invented.
  final int? strengthPermille;

  Map<String, Object?> toJson() => <String, Object?>{
    'atMs': atMs,
    'strengthPermille': strengthPermille,
  };
}

/// One singer's complete input: identity, their lines, their
/// pulses. Singers never share pulses — separation is the host's
/// analysis; alignment here keeps them separate too.
class SukoonSingerInputV36 {
  const SukoonSingerInputV36({
    required this.singerId,
    required this.labelAr,
    required this.lines,
    required this.pulses,
  });

  final String singerId;
  final String labelAr;
  final List<SukoonSingerLineInputV36> lines;
  final List<SukoonSingerPulseV36> pulses;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'labelAr': labelAr,
    'lines': lines.map((SukoonSingerLineInputV36 l) => l.toJson()).toList(),
    'pulses': pulses.map((SukoonSingerPulseV36 p) => p.toJson()).toList(),
  };
}

/// Where one aligned word's start came from, honestly labelled.
enum SukoonSingerWordSourceV36 {
  /// Matched to one of this singer's pulses by the DP alignment.
  measuredPulse,

  /// No pulse matched; start estimated as expected + this
  /// singer's offset + drift. An estimate, labelled one.
  estimatedOffsetDrift,

  /// The singer had no matched pulse at all; start is the
  /// length-proportional expectation. An estimate.
  estimatedProportional,
}

extension SukoonSingerWordSourceV36X on SukoonSingerWordSourceV36 {
  String get labelAr => switch (this) {
    SukoonSingerWordSourceV36.measuredPulse => 'مقاس من نبضة المغني',
    SukoonSingerWordSourceV36.estimatedOffsetDrift =>
      'تقدير بإزاحة وانحراف المغني',
    SukoonSingerWordSourceV36.estimatedProportional => 'تقدير بتوزيع السطر',
  };

  bool get isMeasured => this == SukoonSingerWordSourceV36.measuredPulse;
}

/// One aligned word for one singer.
class SukoonSingerAlignedWordV36 {
  const SukoonSingerAlignedWordV36({
    required this.singerId,
    required this.text,
    required this.lineIndex,
    required this.wordIndex,
    required this.startMs,
    required this.endMs,
    required this.expectedStartMs,
    required this.source,
    required this.confidencePermille,
    required this.matchedPulseMs,
    required this.explanationAr,
  });

  final String singerId;
  final String text;
  final int lineIndex;
  final int wordIndex;
  final int startMs;
  final int endMs;

  /// Length-proportional expectation inside the line; the
  /// yardstick match distance and offset were measured against.
  final int expectedStartMs;
  final SukoonSingerWordSourceV36 source;

  /// Stated distance/anchor heuristic, not a probability.
  final int confidencePermille;
  final int? matchedPulseMs;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'text': text,
    'lineIndex': lineIndex,
    'wordIndex': wordIndex,
    'startMs': startMs,
    'endMs': endMs,
    'expectedStartMs': expectedStartMs,
    'source': source.name,
    'confidencePermille': confidencePermille,
    'matchedPulseMs': matchedPulseMs,
    'explanationAr': explanationAr,
  };
}

/// Why one of a singer's pulses was not used as a measurement.
enum SukoonRejectedPulseReasonV36 {
  duplicate,
  tooWeak,
  outsideLines,
  outlierFarFromWords,
  unmatchedExtra,
}

extension SukoonRejectedPulseReasonV36X on SukoonRejectedPulseReasonV36 {
  String get labelAr => switch (this) {
    SukoonRejectedPulseReasonV36.duplicate => 'نبضة مكررة',
    SukoonRejectedPulseReasonV36.tooWeak => 'نبضة أضعف من الحد المعلن',
    SukoonRejectedPulseReasonV36.outsideLines => 'بره حدود سطور المغني',
    SukoonRejectedPulseReasonV36.outlierFarFromWords =>
      'بعيدة عن كل كلمة متوقعة',
    SukoonRejectedPulseReasonV36.unmatchedExtra =>
      'زيادة عن الكلمات في المحاذاة',
  };
}

/// One rejected pulse, with its Arabic reason and numbers.
class SukoonRejectedPulseV36 {
  const SukoonRejectedPulseV36({
    required this.singerId,
    required this.atMs,
    required this.reason,
    required this.nearestExpectedDistanceMs,
    required this.explanationAr,
  });

  final String singerId;
  final int atMs;
  final SukoonRejectedPulseReasonV36 reason;
  final int? nearestExpectedDistanceMs;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'atMs': atMs,
    'reason': reason.name,
    'nearestExpectedDistanceMs': nearestExpectedDistanceMs,
    'explanationAr': explanationAr,
  };
}

/// One singer's alignment report: words, rejected pulses, and
/// this singer's own offset / drift / confidence.
class SukoonSingerAlignmentReportV36 {
  const SukoonSingerAlignmentReportV36({
    required this.singerId,
    required this.labelAr,
    required this.words,
    required this.rejectedPulses,
    required this.offsetMs,
    required this.driftPermille,
    required this.driftMsPerMinute,
    required this.driftMeasured,
    required this.confidencePermille,
    required this.explanationAr,
  });

  final String singerId;
  final String labelAr;
  final List<SukoonSingerAlignedWordV36> words;
  final List<SukoonRejectedPulseV36> rejectedPulses;

  /// Median (matched pulse − expected start) for this singer;
  /// 0 when nothing matched. Positive = sings behind the grid.
  final int offsetMs;

  /// Least-squares slope of (pulse − expected) against expected
  /// time, per-mille: +١٠‰ means falling ١٠ مللي ثانية further
  /// behind every ثانية. 0 when [driftMeasured] is false.
  final int driftPermille;

  /// The same drift as integer ms per minute of song.
  final int driftMsPerMinute;

  /// False when fewer than ٣ pulses matched or their expected
  /// span was under ٥ ثواني — drift then is declared unmeasured
  /// rather than fitted to noise.
  final bool driftMeasured;

  /// Stated heuristic: matched ratio × distance factor.
  final int confidencePermille;
  final String explanationAr;

  int get wordCount => words.length;
  int get matchedCount =>
      words.where((SukoonSingerAlignedWordV36 w) => w.source.isMeasured).length;
  int get estimatedCount => wordCount - matchedCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'labelAr': labelAr,
    'wordCount': wordCount,
    'matchedCount': matchedCount,
    'estimatedCount': estimatedCount,
    'offsetMs': offsetMs,
    'driftPermille': driftPermille,
    'driftMsPerMinute': driftMsPerMinute,
    'driftMeasured': driftMeasured,
    'confidencePermille': confidencePermille,
    'words': words.map((SukoonSingerAlignedWordV36 w) => w.toJson()).toList(),
    'rejectedPulses': rejectedPulses
        .map((SukoonRejectedPulseV36 r) => r.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };
}

/// The whole multi-singer alignment plus deterministic DAW
/// exports: one marker track per singer, no audio anywhere.
class SukoonMultiSingerKaraokeV36 {
  const SukoonMultiSingerKaraokeV36({
    required this.titleAr,
    required this.singers,
    required this.explanationAr,
  });

  final String titleAr;

  /// Reports in input order. Exports re-sort by singer id so the
  /// bytes do not depend on the order the host listed singers.
  final List<SukoonSingerAlignmentReportV36> singers;
  final String explanationAr;

  int get totalWords => singers.fold(
    0,
    (int s, SukoonSingerAlignmentReportV36 r) => s + r.wordCount,
  );
  int get totalMatched => singers.fold(
    0,
    (int s, SukoonSingerAlignmentReportV36 r) => s + r.matchedCount,
  );

  SukoonSingerAlignmentReportV36? singerById(String singerId) {
    for (final SukoonSingerAlignmentReportV36 r in singers) {
      if (r.singerId == singerId) return r;
    }
    return null;
  }

  List<SukoonSingerAlignmentReportV36> get _sortedSingers =>
      List<SukoonSingerAlignmentReportV36>.of(singers)..sort(
        (SukoonSingerAlignmentReportV36 a, SukoonSingerAlignmentReportV36 b) =>
            a.singerId.compareTo(b.singerId),
      );

  static List<SukoonSingerAlignedWordV36> _sortedWords(
    SukoonSingerAlignmentReportV36 r,
  ) =>
      List<SukoonSingerAlignedWordV36>.of(r.words)
        ..sort((SukoonSingerAlignedWordV36 a, SukoonSingerAlignedWordV36 b) {
          final int byStart = a.startMs.compareTo(b.startMs);
          if (byStart != 0) return byStart;
          final int byLine = a.lineIndex.compareTo(b.lineIndex);
          if (byLine != 0) return byLine;
          return a.wordIndex.compareTo(b.wordIndex);
        });

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV36Version,
    'titleAr': titleAr,
    'totalWords': totalWords,
    'totalMatched': totalMatched,
    'singers': singers
        .map((SukoonSingerAlignmentReportV36 r) => r.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };

  /// DAW marker export as JSON: one track per singer (sorted by
  /// singer id), markers sorted by start. Deterministic
  /// byte-for-byte for the same alignment; contains markers
  /// only, no audio items.
  String exportDawJson() {
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV36Version,
      'kind': 'sukoon-karaoke-marker-tracks',
      'titleAr': titleAr,
      'tracks': <Object?>[
        for (final SukoonSingerAlignmentReportV36 r in _sortedSingers)
          <String, Object?>{
            'singerId': r.singerId,
            'labelAr': r.labelAr,
            'offsetMs': r.offsetMs,
            'driftPermille': r.driftPermille,
            'driftMsPerMinute': r.driftMsPerMinute,
            'confidencePermille': r.confidencePermille,
            'markers': <Object?>[
              for (final SukoonSingerAlignedWordV36 w in _sortedWords(r))
                <String, Object?>{
                  'atMs': w.startMs,
                  'atSeconds': _secondsFixed(w.startMs),
                  'text': w.text,
                  'lineIndex': w.lineIndex,
                  'wordIndex': w.wordIndex,
                  'source': w.source.name,
                  'confidencePermille': w.confidencePermille,
                },
            ],
          },
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// DAW marker export as generic text: a `TRACK` header per
  /// singer, then `MARKER` lines. Deterministic; Latin digits
  /// and fixed 3-decimal seconds, as DAWs expect.
  String exportDawText() {
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-karaoke-marker-tracks v$sukoonSmartV36Version')
      ..writeln('# title: ${_escapeTextField(titleAr)}');
    for (final SukoonSingerAlignmentReportV36 r in _sortedSingers) {
      out.writeln(
        'TRACK singer=${_escapeTextField(r.singerId)} '
        'label=${_escapeTextField(r.labelAr)} offsetMs=${r.offsetMs} '
        'driftPermille=${r.driftPermille} '
        'confidencePermille=${r.confidencePermille}',
      );
      for (final SukoonSingerAlignedWordV36 w in _sortedWords(r)) {
        out.writeln(
          'MARKER ${_secondsFixed(w.startMs)} '
          'singer=${_escapeTextField(r.singerId)} '
          'line=${w.lineIndex + 1} word=${w.wordIndex + 1} '
          'source=${w.source.name} '
          'confidencePermille=${w.confidencePermille} '
          'text=${_escapeTextField(w.text)}',
        );
      }
    }
    return out.toString();
  }

  /// Reaper-style `.rpp` marker export: one TRACK per singer
  /// carrying that singer's MARKER lines, and no ITEM (audio)
  /// anywhere. Deterministic byte-for-byte.
  String exportReaperRpp() {
    final StringBuffer out = StringBuffer()
      ..writeln('<REAPER_PROJECT 0.1 "sukoon-ui-v36" 0')
      ..writeln('  # sukoon karaoke markers; no audio items');
    int markerId = 1;
    for (final SukoonSingerAlignmentReportV36 r in _sortedSingers) {
      out
        ..writeln('  <TRACK')
        ..writeln(
          '    NAME ${jsonEncode('sukoon-markers:${r.singerId}:${r.labelAr}')}',
        );
      for (final SukoonSingerAlignedWordV36 w in _sortedWords(r)) {
        out.writeln(
          '    MARKER $markerId ${_secondsFixed(w.startMs)} '
          '${jsonEncode('${r.singerId}:${w.text}')} 0',
        );
        markerId++;
      }
      out.writeln('  >');
    }
    out.writeln('>');
    return out.toString();
  }
}

/// Aligns many singers' words to their own pulses.
///
/// Per singer, stated rule: expected word starts are
/// length-proportional inside each line. Pulses are cleaned
/// (duplicates keep the strongest statement, weak/outside/
/// far-outlier pulses are rejected with Arabic reasons), then
/// words↔pulses are matched by dynamic programming — monotonic,
/// at most one pulse per word and one word per pulse, only
/// within [maxMatchDistanceMs] of expectation — maximising
/// matches first, then minimising total distance; ties break
/// deterministically (prefer match, then skip pulse, then skip
/// word). Offset is the median matched delta; drift is the
/// integer least-squares slope when at least ٣ matches span at
/// least ٥ ثواني of expectation, else declared unmeasured.
/// Unmatched words are estimated at expected + offset + drift
/// and labelled; starts are then forced strictly increasing per
/// singer so a marker track never goes backwards.
class SukoonMultiSingerKaraokeAlignerV36 {
  const SukoonMultiSingerKaraokeAlignerV36({
    this.maxMatchDistanceMs = 600,
    this.minStrengthPermille = 0,
  });

  /// Farthest a pulse may sit from a word's expected start and
  /// still match it; farther is an outlier.
  final int maxMatchDistanceMs;

  /// Pulses stated weaker than this are rejected. 0 = none.
  final int minStrengthPermille;

  SukoonMultiSingerKaraokeV36 align({
    required String titleAr,
    required List<SukoonSingerInputV36> singers,
  }) {
    if (maxMatchDistanceMs <= 0) {
      throw ArgumentError(
        'حد مسافة المطابقة لازم يبقى أكبر من صفر مللي ثانية — '
        'وصلنا ${_arabicDigits(maxMatchDistanceMs)}.',
      );
    }
    if (singers.isEmpty) {
      throw ArgumentError(
        'المحاذاة محتاجة مغني واحد على الأقل — من غير مغنيين '
        'مفيش حاجة تتحاذى.',
      );
    }
    final Set<String> seenIds = <String>{};
    for (final SukoonSingerInputV36 s in singers) {
      if (s.singerId.trim().isEmpty) {
        throw ArgumentError('كل مغني لازم له معرّف غير فاضي.');
      }
      if (!seenIds.add(s.singerId)) {
        throw ArgumentError(
          'معرّف المغني «${s.singerId}» مكرر — كل مغني له مسار '
          'علامات لوحده، فالمعرّفات لازم تبقى فريدة.',
        );
      }
    }
    final List<SukoonSingerAlignmentReportV36> reports =
        <SukoonSingerAlignmentReportV36>[
          for (final SukoonSingerInputV36 s in singers) _alignSinger(s),
        ];
    final int totalWords = reports.fold(
      0,
      (int sum, SukoonSingerAlignmentReportV36 r) => sum + r.wordCount,
    );
    final int totalMatched = reports.fold(
      0,
      (int sum, SukoonSingerAlignmentReportV36 r) => sum + r.matchedCount,
    );
    return SukoonMultiSingerKaraokeV36(
      titleAr: titleAr,
      singers: reports,
      explanationAr:
          'اتحاذى ${_arabicDigits(reports.length)} مغني، كل واحد '
          'بنبضاته لوحده: ${_arabicDigits(totalMatched)} كلمة '
          'مقاسة من أصل ${_arabicDigits(totalWords)}، والباقي '
          'تقدير معلن بإزاحة وانحراف كل مغني. التصدير مسار '
          'علامات لكل مغني، من غير أي صوت مخترع.',
    );
  }

  SukoonSingerAlignmentReportV36 _alignSinger(SukoonSingerInputV36 singer) {
    if (singer.lines.isEmpty) {
      throw ArgumentError(
        'المغني «${singer.singerId}» من غير سطور كلمات — مفيش '
        'حاجة تتحاذى له.',
      );
    }
    for (int i = 0; i < singer.lines.length; i++) {
      final SukoonSingerLineInputV36 line = singer.lines[i];
      if (!line.isWellFormed) {
        throw ArgumentError(
          'سطر ${_arabicDigits(i + 1)} للمغني '
          '«${singer.singerId}» مش سليم: «${line.text}» من '
          '${_arabicDigits(line.startMs)} لـ'
          '${_arabicDigits(line.endMs)} مللي ثانية.',
        );
      }
      if (i > 0 && line.startMs < singer.lines[i - 1].endMs) {
        throw ArgumentError(
          'سطور المغني «${singer.singerId}» متداخلة عند سطر '
          '${_arabicDigits(i + 1)} — سطور المغني الواحد لازم '
          'تمشي لقدام من غير تداخل.',
        );
      }
    }

    // Expected word starts: length-proportional, strictly rising.
    final List<({String text, int lineIndex, int wordIndex, int expectedMs})>
    flat = <({String text, int lineIndex, int wordIndex, int expectedMs})>[];
    for (int li = 0; li < singer.lines.length; li++) {
      final SukoonSingerLineInputV36 line = singer.lines[li];
      final List<String> words = line.words;
      final int span = line.endMs - line.startMs;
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

    // Clean this singer's pulses; every refusal is reported.
    final List<SukoonRejectedPulseV36> rejected = <SukoonRejectedPulseV36>[];
    final Map<int, SukoonSingerPulseV36> byMs = <int, SukoonSingerPulseV36>{};
    for (final SukoonSingerPulseV36 pulse in singer.pulses) {
      final bool insideLine = singer.lines.any(
        (SukoonSingerLineInputV36 l) =>
            pulse.atMs >= l.startMs && pulse.atMs < l.endMs,
      );
      if (pulse.atMs < 0 || !insideLine) {
        rejected.add(
          SukoonRejectedPulseV36(
            singerId: singer.singerId,
            atMs: pulse.atMs,
            reason: SukoonRejectedPulseReasonV36.outsideLines,
            nearestExpectedDistanceMs: null,
            explanationAr:
                'نبضة عند ${_arabicDigits(pulse.atMs)} مللي ثانية '
                'بره حدود سطور «${singer.labelAr}» — اترفضت.',
          ),
        );
        continue;
      }
      if (pulse.strengthPermille != null &&
          pulse.strengthPermille! < minStrengthPermille) {
        rejected.add(
          SukoonRejectedPulseV36(
            singerId: singer.singerId,
            atMs: pulse.atMs,
            reason: SukoonRejectedPulseReasonV36.tooWeak,
            nearestExpectedDistanceMs: null,
            explanationAr:
                'نبضة عند ${_arabicDigits(pulse.atMs)} مللي ثانية '
                'قوتها ${_percentLabel(pulse.strengthPermille!)}، '
                'أضعف من الحد المعلن '
                '${_percentLabel(minStrengthPermille)} — اترفضت.',
          ),
        );
        continue;
      }
      final SukoonSingerPulseV36? kept = byMs[pulse.atMs];
      if (kept != null) {
        if ((pulse.strengthPermille ?? -1) > (kept.strengthPermille ?? -1)) {
          byMs[pulse.atMs] = pulse;
        }
        rejected.add(
          SukoonRejectedPulseV36(
            singerId: singer.singerId,
            atMs: pulse.atMs,
            reason: SukoonRejectedPulseReasonV36.duplicate,
            nearestExpectedDistanceMs: null,
            explanationAr:
                'نبضة مكررة عند ${_arabicDigits(pulse.atMs)} مللي '
                'ثانية للمغني «${singer.labelAr}» — خدنا واحدة بس.',
          ),
        );
        continue;
      }
      byMs[pulse.atMs] = pulse;
    }
    final List<SukoonSingerPulseV36> candidates = byMs.values.toList()
      ..sort(
        (SukoonSingerPulseV36 a, SukoonSingerPulseV36 b) =>
            a.atMs.compareTo(b.atMs),
      );
    final List<SukoonSingerPulseV36> usable = <SukoonSingerPulseV36>[];
    for (final SukoonSingerPulseV36 pulse in candidates) {
      int nearest = 1 << 62;
      for (final word in flat) {
        final int d = (pulse.atMs - word.expectedMs).abs();
        if (d < nearest) nearest = d;
      }
      if (nearest > maxMatchDistanceMs) {
        rejected.add(
          SukoonRejectedPulseV36(
            singerId: singer.singerId,
            atMs: pulse.atMs,
            reason: SukoonRejectedPulseReasonV36.outlierFarFromWords,
            nearestExpectedDistanceMs: nearest,
            explanationAr:
                'نبضة عند ${_arabicDigits(pulse.atMs)} مللي ثانية '
                'أقرب كلمة متوقعة لـ«${singer.labelAr}» على بعد '
                '${_arabicDigits(nearest)} مللي ثانية، بره حد '
                'المطابقة ${_arabicDigits(maxMatchDistanceMs)} — '
                'دي غالبًا مش بداية كلمة فاترفضت.',
          ),
        );
      } else {
        usable.add(pulse);
      }
    }

    // DP: monotonic matching, maximise matches, minimise distance.
    final int n = flat.length;
    final int m = usable.length;
    // matches[i][j], cost[i][j] over first i words, first j pulses.
    final List<List<int>> matches = List<List<int>>.generate(
      n + 1,
      (_) => List<int>.filled(m + 1, 0),
    );
    final List<List<int>> cost = List<List<int>>.generate(
      n + 1,
      (_) => List<int>.filled(m + 1, 0),
    );
    bool better(int matchesA, int costA, int matchesB, int costB) =>
        matchesA > matchesB || (matchesA == matchesB && costA < costB);
    for (int i = 1; i <= n; i++) {
      for (int j = 1; j <= m; j++) {
        // Skip word i.
        int bestMatches = matches[i - 1][j];
        int bestCost = cost[i - 1][j];
        // Skip pulse j.
        if (better(matches[i][j - 1], cost[i][j - 1], bestMatches, bestCost)) {
          bestMatches = matches[i][j - 1];
          bestCost = cost[i][j - 1];
        }
        // Match word i with pulse j, when within the cap.
        final int distance = (usable[j - 1].atMs - flat[i - 1].expectedMs)
            .abs();
        if (distance <= maxMatchDistanceMs) {
          final int matchMatches = matches[i - 1][j - 1] + 1;
          final int matchCost = cost[i - 1][j - 1] + distance;
          if (better(matchMatches, matchCost, bestMatches, bestCost) ||
              (matchMatches == bestMatches && matchCost == bestCost)) {
            bestMatches = matchMatches;
            bestCost = matchCost;
          }
        }
        matches[i][j] = bestMatches;
        cost[i][j] = bestCost;
      }
    }
    // Backtrack with the same deterministic tie preference:
    // match, then skip pulse, then skip word.
    final Map<int, int> pulseForWord = <int, int>{}; // wordIdx -> pulseMs
    final Set<int> usedPulseIndexes = <int>{};
    int i = n;
    int j = m;
    while (i > 0 && j > 0) {
      final int distance = (usable[j - 1].atMs - flat[i - 1].expectedMs).abs();
      if (distance <= maxMatchDistanceMs &&
          matches[i][j] == matches[i - 1][j - 1] + 1 &&
          cost[i][j] == cost[i - 1][j - 1] + distance) {
        pulseForWord[i - 1] = usable[j - 1].atMs;
        usedPulseIndexes.add(j - 1);
        i--;
        j--;
      } else if (matches[i][j] == matches[i][j - 1] &&
          cost[i][j] == cost[i][j - 1]) {
        j--;
      } else {
        i--;
      }
    }
    for (int pj = 0; pj < m; pj++) {
      if (usedPulseIndexes.contains(pj)) continue;
      rejected.add(
        SukoonRejectedPulseV36(
          singerId: singer.singerId,
          atMs: usable[pj].atMs,
          reason: SukoonRejectedPulseReasonV36.unmatchedExtra,
          nearestExpectedDistanceMs: null,
          explanationAr:
              'نبضة عند ${_arabicDigits(usable[pj].atMs)} مللي '
              'ثانية لـ«${singer.labelAr}» ما لقيتش كلمة في '
              'المحاذاة الرتيبة — زيادة معلنة، مش قياس.',
        ),
      );
    }
    rejected.sort((SukoonRejectedPulseV36 a, SukoonRejectedPulseV36 b) {
      final int byAt = a.atMs.compareTo(b.atMs);
      if (byAt != 0) return byAt;
      return a.reason.name.compareTo(b.reason.name);
    });

    // Offset (median delta) and drift (least-squares slope).
    final List<int> deltas = <int>[
      for (final MapEntry<int, int> e in pulseForWord.entries)
        e.value - flat[e.key].expectedMs,
    ]..sort();
    int offsetMs = 0;
    if (deltas.isNotEmpty) {
      final int mid = deltas.length ~/ 2;
      offsetMs = deltas.length.isOdd
          ? deltas[mid]
          : _roundDiv(deltas[mid - 1] + deltas[mid], 2);
    }
    int driftPermille = 0;
    bool driftMeasured = false;
    String driftAr = 'الانحراف ما اتقاسش';
    if (pulseForWord.length >= 3) {
      final List<int> xs = <int>[
        for (final int wi in pulseForWord.keys) flat[wi].expectedMs,
      ];
      final int xMin = xs.reduce((int a, int b) => a < b ? a : b);
      final int xMax = xs.reduce((int a, int b) => a > b ? a : b);
      if (xMax - xMin >= 5000) {
        int sumX = 0, sumY = 0, sumXX = 0, sumXY = 0;
        for (final MapEntry<int, int> e in pulseForWord.entries) {
          final int x = flat[e.key].expectedMs;
          final int y = e.value - x;
          sumX += x;
          sumY += y;
          sumXX += x * x;
          sumXY += x * y;
        }
        final int count = pulseForWord.length;
        final int numerator = count * sumXY - sumX * sumY;
        final int denominator = count * sumXX - sumX * sumX;
        if (denominator > 0) {
          driftPermille = _roundDiv(numerator * 1000, denominator);
          driftMeasured = true;
          driftAr =
              'الانحراف ${_arabicDigits(driftPermille)}‰ '
              '(${_arabicDigits(driftPermille * 60)} مللي ثانية في '
              'الدقيقة) من ميل أقل المربعات على '
              '${_arabicDigits(count)} نبضة';
        }
      } else {
        driftAr =
            'الانحراف ما اتقاسش: النبضات المقاسة مغطية '
            '${_arabicDigits(xMax - xMin)} مللي ثانية بس، أقل من '
            '٥٠٠٠ اللازمة عشان الميل يبقى له معنى';
      }
    } else if (pulseForWord.isNotEmpty) {
      driftAr =
          'الانحراف ما اتقاسش: ${_arabicDigits(pulseForWord.length)} '
          'نبضة مقاسة بس، والميل محتاج ٣ على الأقل';
    }
    final int driftMsPerMinute = driftPermille * 60;

    // Singer confidence: matched ratio × distance factor.
    int confidencePermille = 0;
    if (n > 0 && deltas.isNotEmpty) {
      final int matchedRatio = pulseForWord.length * 1000 ~/ n;
      final int meanAbsDelta =
          deltas.fold(0, (int s, int d) => s + d.abs()) ~/ deltas.length;
      final int distanceFactor = _clampInt(
        1000 - meanAbsDelta * 1000 ~/ (maxMatchDistanceMs + 1),
        100,
        1000,
      );
      confidencePermille = matchedRatio * distanceFactor ~/ 1000;
    }

    // Word starts: measured, or estimated expected+offset+drift.
    final int firstExpectedMs = flat.first.expectedMs;
    final List<int> starts = <int>[];
    final List<SukoonSingerWordSourceV36> sources =
        <SukoonSingerWordSourceV36>[];
    for (int wi = 0; wi < n; wi++) {
      final int? pulseMs = pulseForWord[wi];
      final int start;
      final SukoonSingerWordSourceV36 source;
      if (pulseMs != null) {
        start = pulseMs;
        source = SukoonSingerWordSourceV36.measuredPulse;
      } else if (pulseForWord.isNotEmpty) {
        start =
            flat[wi].expectedMs +
            offsetMs +
            _roundDiv(
              driftPermille * (flat[wi].expectedMs - firstExpectedMs),
              1000,
            );
        source = SukoonSingerWordSourceV36.estimatedOffsetDrift;
      } else {
        start = flat[wi].expectedMs;
        source = SukoonSingerWordSourceV36.estimatedProportional;
      }
      final int monotonic = starts.isEmpty || start > starts.last
          ? start
          : starts.last + 1;
      starts.add(monotonic < 0 ? 0 : monotonic);
      sources.add(source);
    }

    final List<SukoonSingerAlignedWordV36> words =
        <SukoonSingerAlignedWordV36>[];
    for (int wi = 0; wi < n; wi++) {
      final word = flat[wi];
      final int lineEnd = singer.lines[word.lineIndex].endMs;
      final int end = wi + 1 < n
          ? (starts[wi + 1] > starts[wi] ? starts[wi + 1] : starts[wi] + 1)
          : (lineEnd > starts[wi] ? lineEnd : starts[wi] + 1);
      final SukoonSingerWordSourceV36 source = sources[wi];
      final int? pulseMs = pulseForWord[wi];
      final int wordConfidence = switch (source) {
        SukoonSingerWordSourceV36.measuredPulse => _clampInt(
          1000 - (pulseMs! - word.expectedMs).abs() * 700 ~/ maxMatchDistanceMs,
          300,
          1000,
        ),
        SukoonSingerWordSourceV36.estimatedOffsetDrift => _clampInt(
          confidencePermille * 600 ~/ 1000,
          50,
          600,
        ),
        SukoonSingerWordSourceV36.estimatedProportional => 250,
      };
      words.add(
        SukoonSingerAlignedWordV36(
          singerId: singer.singerId,
          text: word.text,
          lineIndex: word.lineIndex,
          wordIndex: word.wordIndex,
          startMs: starts[wi],
          endMs: end,
          expectedStartMs: word.expectedMs,
          source: source,
          confidencePermille: wordConfidence,
          matchedPulseMs: pulseMs,
          explanationAr: switch (source) {
            SukoonSingerWordSourceV36.measuredPulse =>
              '«${word.text}» مقاسة من نبضة «${singer.labelAr}» '
                  'عند ${_arabicDigits(pulseMs!)} مللي ثانية '
                  '(المتوقع ${_arabicDigits(word.expectedMs)}، الفرق '
                  '${_arabicDigits(pulseMs - word.expectedMs)}).',
            SukoonSingerWordSourceV36.estimatedOffsetDrift =>
              '«${word.text}» تقدير: المتوقع '
                  '${_arabicDigits(word.expectedMs)} + إزاحة المغني '
                  '${_arabicDigits(offsetMs)} + انحرافه = '
                  '${_arabicDigits(starts[wi])} مللي ثانية — مفيش '
                  'نبضة ليها، وده معلن.',
            SukoonSingerWordSourceV36.estimatedProportional =>
              '«${word.text}» تقدير بتوزيع السطر عند '
                  '${_arabicDigits(starts[wi])} مللي ثانية — المغني '
                  'ده مفيش ولا نبضة مقاسة له.',
          },
        ),
      );
    }

    return SukoonSingerAlignmentReportV36(
      singerId: singer.singerId,
      labelAr: singer.labelAr,
      words: words,
      rejectedPulses: rejected,
      offsetMs: offsetMs,
      driftPermille: driftPermille,
      driftMsPerMinute: driftMsPerMinute,
      driftMeasured: driftMeasured,
      confidencePermille: confidencePermille,
      explanationAr:
          '«${singer.labelAr}»: ${_arabicDigits(pulseForWord.length)} '
          'كلمة مقاسة من أصل ${_arabicDigits(n)}، إزاحته '
          '${_arabicDigits(offsetMs)} مللي ثانية (وسيط فروق '
          'النبضات)، $driftAr. الثقة '
          '${_percentLabel(confidencePermille)} قاعدة معلنة من '
          'نسبة المقاس وقرب النبضات، مش احتمال. '
          '${_arabicDigits(rejected.length)} نبضة اترفضت بأسباب '
          'معلنة.',
    );
  }
}

// ===========================================================================
// 3) Dynamic pricing with audience consent
// ===========================================================================

/// Declared price bounds in exact integer piastres, published
/// before any price moves: floor ≤ base ≤ ceiling (the cap).
class SukoonDeclaredPriceBoundsV36 {
  const SukoonDeclaredPriceBoundsV36({
    required this.basePiastres,
    required this.floorPiastres,
    required this.ceilingPiastres,
  });

  /// The published starting price; non-consenting audience
  /// members always pay exactly this.
  final int basePiastres;
  final int floorPiastres;

  /// The declared cap. No price this engine returns — consented,
  /// clamped, stepped, refused-then-retried — ever exceeds it.
  final int ceilingPiastres;

  int get capPiastres => ceilingPiastres;

  bool get isWellFormed =>
      floorPiastres >= 0 &&
      floorPiastres <= basePiastres &&
      basePiastres <= ceilingPiastres;

  /// Clamp LAST, after every adjustment and rounding, to the
  /// effective cap: this is the whole never-above-cap guarantee,
  /// in one place. [effectiveCapPiastres] must already be
  /// ≤ [ceilingPiastres] and ≥ [floorPiastres]; callers refuse
  /// the quote instead when a personal cap breaks that.
  int clampPrice(int piastres, {required int effectiveCapPiastres}) =>
      _clampInt(piastres, floorPiastres, effectiveCapPiastres);

  bool contains(int piastres) =>
      piastres >= floorPiastres && piastres <= ceilingPiastres;

  String get labelAr =>
      'من ${_piastresLabel(floorPiastres)} '
      'لـ${_piastresLabel(ceilingPiastres)} (السقف المعلن)، '
      'والأساس ${_piastresLabel(basePiastres)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'basePiastres': basePiastres,
    'floorPiastres': floorPiastres,
    'ceilingPiastres': ceilingPiastres,
    'capPiastres': capPiastres,
  };

  factory SukoonDeclaredPriceBoundsV36.fromJson(Map<String, Object?> json) =>
      SukoonDeclaredPriceBoundsV36(
        basePiastres: (json['basePiastres']! as num).toInt(),
        floorPiastres: (json['floorPiastres']! as num).toInt(),
        ceilingPiastres: (json['ceilingPiastres']! as num).toInt(),
      );
}

/// One audience member's consent state for dynamic pricing.
/// Dynamic prices move ONLY under [granted] / [grantedWithCap]
/// that has not expired; every other state pays the base.
enum SukoonPricingConsentStateV36 {
  notAsked,
  granted,
  grantedWithCap,
  declined,
  revoked,
  expired,
}

extension SukoonPricingConsentStateV36X on SukoonPricingConsentStateV36 {
  String get labelAr => switch (this) {
    SukoonPricingConsentStateV36.notAsked => 'لسه ما اتسألش',
    SukoonPricingConsentStateV36.granted => 'وافق على السعر المتحرك',
    SukoonPricingConsentStateV36.grantedWithCap => 'وافق بسقف شخصي',
    SukoonPricingConsentStateV36.declined => 'رفض السعر المتحرك',
    SukoonPricingConsentStateV36.revoked => 'سحب موافقته',
    SukoonPricingConsentStateV36.expired => 'موافقته انتهت',
  };

  bool get allowsDynamic =>
      this == SukoonPricingConsentStateV36.granted ||
      this == SukoonPricingConsentStateV36.grantedWithCap;
}

/// One member's consent record. Times are host-stated integer
/// minutes (any epoch); only comparisons matter.
class SukoonPricingConsentRecordV36 {
  const SukoonPricingConsentRecordV36({
    required this.memberId,
    required this.state,
    required this.updatedAtMinute,
    this.personalCapPiastres,
    this.validUntilMinute,
  });

  final String memberId;
  final SukoonPricingConsentStateV36 state;
  final int updatedAtMinute;

  /// The member's own cap, for grantedWithCap. May sit below
  /// the declared floor — then quotes are refused, honestly,
  /// rather than breaking either bound.
  final int? personalCapPiastres;

  /// Consent is live strictly before this minute; at/after it
  /// the effective state is expired.
  final int? validUntilMinute;

  /// State as it stands at [atMinute], expiry applied. Pure:
  /// reading never mutates the record or the audit log.
  SukoonPricingConsentStateV36 effectiveStateAt(int atMinute) {
    if (state.allowsDynamic &&
        validUntilMinute != null &&
        atMinute >= validUntilMinute!) {
      return SukoonPricingConsentStateV36.expired;
    }
    return state;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'memberId': memberId,
    'state': state.name,
    'updatedAtMinute': updatedAtMinute,
    'personalCapPiastres': personalCapPiastres,
    'validUntilMinute': validUntilMinute,
  };

  factory SukoonPricingConsentRecordV36.fromJson(Map<String, Object?> json) =>
      SukoonPricingConsentRecordV36(
        memberId: json['memberId']! as String,
        state: SukoonPricingConsentStateV36.values.byName(
          json['state']! as String,
        ),
        updatedAtMinute: (json['updatedAtMinute']! as num).toInt(),
        personalCapPiastres: (json['personalCapPiastres'] as num?)?.toInt(),
        validUntilMinute: (json['validUntilMinute'] as num?)?.toInt(),
      );
}

/// Which bound, if any, caught a reprice.
enum SukoonPriceBoundHitV36 { none, floor, declaredCap, personalCap }

extension SukoonPriceBoundHitV36X on SukoonPriceBoundHitV36 {
  String get labelAr => switch (this) {
    SukoonPriceBoundHitV36.none => 'جوه الحدود المعلنة',
    SukoonPriceBoundHitV36.floor => 'وقف عند الحد الأدنى المعلن',
    SukoonPriceBoundHitV36.declaredCap => 'وقف عند السقف المعلن',
    SukoonPriceBoundHitV36.personalCap => 'وقف عند سقف العضو الشخصي',
  };
}

/// Kinds of audit entries. The log is append-only; refusals are
/// entries too — a ledger with gaps is not a ledger.
enum SukoonPricingAuditKindV36 {
  boundsDeclared,
  consentGranted,
  consentDeclined,
  consentRevoked,
  consentExpired,
  consentTransitionRefused,
  priceQuoted,
  priceRefused,
}

extension SukoonPricingAuditKindV36X on SukoonPricingAuditKindV36 {
  String get labelAr => switch (this) {
    SukoonPricingAuditKindV36.boundsDeclared => 'إعلان الحدود',
    SukoonPricingAuditKindV36.consentGranted => 'موافقة',
    SukoonPricingAuditKindV36.consentDeclined => 'رفض موافقة',
    SukoonPricingAuditKindV36.consentRevoked => 'سحب موافقة',
    SukoonPricingAuditKindV36.consentExpired => 'انتهاء موافقة',
    SukoonPricingAuditKindV36.consentTransitionRefused => 'انتقال موافقة مرفوض',
    SukoonPricingAuditKindV36.priceQuoted => 'سعر معروض',
    SukoonPricingAuditKindV36.priceRefused => 'سعر مرفوض',
  };
}

/// One append-only audit entry: sequence, host minute, kind,
/// member, the price/cap facts when relevant, Arabic why.
class SukoonPricingAuditEntryV36 {
  const SukoonPricingAuditEntryV36({
    required this.sequence,
    required this.atMinute,
    required this.kind,
    required this.memberId,
    required this.consentState,
    required this.pricePiastres,
    required this.effectiveCapPiastres,
    required this.explanationAr,
  });

  /// 1-based, gapless, in append order.
  final int sequence;
  final int atMinute;
  final SukoonPricingAuditKindV36 kind;
  final String? memberId;
  final SukoonPricingConsentStateV36? consentState;
  final int? pricePiastres;
  final int? effectiveCapPiastres;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'sequence': sequence,
    'atMinute': atMinute,
    'kind': kind.name,
    'memberId': memberId,
    'consentState': consentState?.name,
    'pricePiastres': pricePiastres,
    'effectiveCapPiastres': effectiveCapPiastres,
    'explanationAr': explanationAr,
  };
}

/// Result of a consent transition attempt: the record after it
/// (unchanged when refused) and the Arabic why.
class SukoonConsentTransitionResultV36 {
  const SukoonConsentTransitionResultV36({
    required this.success,
    required this.record,
    required this.explanationAr,
  });

  final bool success;
  final SukoonPricingConsentRecordV36 record;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'success': success,
    'record': record.toJson(),
    'explanationAr': explanationAr,
  };
}

/// One member's price quote: exact piastres or an honest
/// refusal, with inputs, arithmetic and bound check declared.
class SukoonConsentedPriceQuoteV36 {
  const SukoonConsentedPriceQuoteV36({
    required this.success,
    required this.memberId,
    required this.consentState,
    required this.dynamicApplied,
    required this.pricePiastres,
    required this.rawPiastres,
    required this.steppedPiastres,
    required this.effectiveCapPiastres,
    required this.bounds,
    required this.demandPermille,
    required this.waitlistLength,
    required this.boundHit,
    required this.explanationAr,
  });

  final bool success;
  final String memberId;

  /// Effective consent state at quote time (expiry applied).
  final SukoonPricingConsentStateV36 consentState;

  /// True only under live consent; otherwise price is the base.
  final bool dynamicApplied;

  /// Null only when refused (personal cap below the floor).
  final int? pricePiastres;

  /// Base + adjustments, before stepping and clamping. Equals
  /// the base when dynamic pricing did not apply.
  final int rawPiastres;

  /// After rounding to the price step, before clamping last.
  final int steppedPiastres;

  /// min(declared cap, personal cap when granted with one).
  final int effectiveCapPiastres;
  final SukoonDeclaredPriceBoundsV36 bounds;
  final int demandPermille;
  final int waitlistLength;
  final SukoonPriceBoundHitV36 boundHit;
  final String explanationAr;

  /// The cap check, as a fact a test (or a buyer) can verify.
  bool get neverAboveCap =>
      pricePiastres == null || pricePiastres! <= effectiveCapPiastres;
  bool get neverAboveDeclaredCap =>
      pricePiastres == null || pricePiastres! <= bounds.ceilingPiastres;
  bool get withinBounds =>
      pricePiastres == null || bounds.contains(pricePiastres!);

  String get priceLabelAr =>
      pricePiastres == null ? 'مفيش سعر' : _piastresLabel(pricePiastres!);

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV36Version,
    'success': success,
    'memberId': memberId,
    'consentState': consentState.name,
    'dynamicApplied': dynamicApplied,
    'pricePiastres': pricePiastres,
    'rawPiastres': rawPiastres,
    'steppedPiastres': steppedPiastres,
    'effectiveCapPiastres': effectiveCapPiastres,
    'bounds': bounds.toJson(),
    'demandPermille': demandPermille,
    'waitlistLength': waitlistLength,
    'boundHit': boundHit.name,
    'neverAboveCap': neverAboveCap,
    'withinBounds': withinBounds,
    'explanationAr': explanationAr,
  };
}

/// Audience-wide consent coverage at one minute.
class SukoonConsentCoverageV36 {
  const SukoonConsentCoverageV36({
    required this.totalMembers,
    required this.countsByState,
    required this.dynamicAllowedCount,
    required this.dynamicAllowedPermille,
    required this.explanationAr,
  });

  final int totalMembers;
  final Map<SukoonPricingConsentStateV36, int> countsByState;
  final int dynamicAllowedCount;
  final int dynamicAllowedPermille;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'totalMembers': totalMembers,
    'countsByState': <String, Object?>{
      for (final SukoonPricingConsentStateV36 s
          in SukoonPricingConsentStateV36.values)
        s.name: countsByState[s] ?? 0,
    },
    'dynamicAllowedCount': dynamicAllowedCount,
    'dynamicAllowedPermille': dynamicAllowedPermille,
    'explanationAr': explanationAr,
  };
}

/// Dynamic pricing that only moves for consenting audience
/// members, inside declared bounds, fully audited.
///
/// Stated rule (inspectable, integer piastres throughout): under
/// live consent, demand adjustment = base × (demand‰ − ٥٠٠) ÷
/// ٢٠٠٠ (at most ±٢٥٪ of base), waitlist adjustment = base ×
/// min(waitlist, ٢٠) ÷ ٢٠٠ (at most +١٠٪); raw = base +
/// adjustments, rounded to the nearest [stepPiastres], then
/// clamped LAST to [floor, effective cap] where effective cap =
/// min(declared ceiling, personal cap when granted with one).
/// So no input, rounding or demand spike can land a price above
/// the cap. Without live consent (not asked / declined / revoked
/// / expired) the price is exactly the declared base and the
/// audit says so. A personal cap below the floor refuses the
/// quote rather than breaking either bound.
///
/// Every consent transition and every quote/refusal appends to
/// the audit log; [exportAuditJson] / [exportAuditText] are
/// deterministic byte-for-byte for the same history. Capturing
/// real consent from real people is the host's job; this engine
/// records the states it is told and never invents consent.
class SukoonConsentedDynamicPricingV36 {
  SukoonConsentedDynamicPricingV36({
    required this.bounds,
    required int declaredAtMinute,
    this.stepPiastres = 100,
  }) {
    if (!bounds.isWellFormed) {
      throw ArgumentError(
        'حدود السعر المعلنة مش سليمة: أساس '
        '${_arabicDigits(bounds.basePiastres)} وحد أدنى '
        '${_arabicDigits(bounds.floorPiastres)} وسقف '
        '${_arabicDigits(bounds.ceilingPiastres)} قرش — لازم '
        'الأدنى ≤ الأساس ≤ السقف ومفيش سعر سالب.',
      );
    }
    if (stepPiastres <= 0) {
      throw ArgumentError(
        'خطوة السعر لازم تبقى أكبر من صفر قرش — وصلنا '
        '${_arabicDigits(stepPiastres)}.',
      );
    }
    _appendAudit(
      atMinute: declaredAtMinute,
      kind: SukoonPricingAuditKindV36.boundsDeclared,
      memberId: null,
      consentState: null,
      pricePiastres: bounds.basePiastres,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr:
          'اتعلنت الحدود قبل أي حركة سعر: ${bounds.labelAr}، '
          'وخطوة التقريب ${_piastresLabel(stepPiastres)}. السعر '
          'مش هيعدي السقف المعلن أبدًا، ومش هيتحرك أصلًا غير '
          'بموافقة حية من العضو.',
    );
  }

  final SukoonDeclaredPriceBoundsV36 bounds;
  final int stepPiastres;

  final Map<String, SukoonPricingConsentRecordV36> _records =
      <String, SukoonPricingConsentRecordV36>{};
  final List<SukoonPricingAuditEntryV36> _audit =
      <SukoonPricingAuditEntryV36>[];

  /// Append-only audit log, in sequence order.
  List<SukoonPricingAuditEntryV36> get auditLog =>
      List<SukoonPricingAuditEntryV36>.unmodifiable(_audit);

  /// Consent records sorted by member id (deterministic).
  List<SukoonPricingConsentRecordV36> get records {
    final List<SukoonPricingConsentRecordV36> list = _records.values.toList()
      ..sort(
        (SukoonPricingConsentRecordV36 a, SukoonPricingConsentRecordV36 b) =>
            a.memberId.compareTo(b.memberId),
      );
    return List<SukoonPricingConsentRecordV36>.unmodifiable(list);
  }

  SukoonPricingConsentRecordV36 recordFor(String memberId) =>
      _records[memberId] ??
      SukoonPricingConsentRecordV36(
        memberId: memberId,
        state: SukoonPricingConsentStateV36.notAsked,
        updatedAtMinute: 0,
      );

  void _appendAudit({
    required int atMinute,
    required SukoonPricingAuditKindV36 kind,
    required String? memberId,
    required SukoonPricingConsentStateV36? consentState,
    required int? pricePiastres,
    required int? effectiveCapPiastres,
    required String explanationAr,
  }) {
    _audit.add(
      SukoonPricingAuditEntryV36(
        sequence: _audit.length + 1,
        atMinute: atMinute,
        kind: kind,
        memberId: memberId,
        consentState: consentState,
        pricePiastres: pricePiastres,
        effectiveCapPiastres: effectiveCapPiastres,
        explanationAr: explanationAr,
      ),
    );
  }

  static void _checkMemberId(String memberId) {
    if (memberId.trim().isEmpty ||
        memberId.contains('|') ||
        memberId.contains('\n')) {
      throw ArgumentError(
        'معرّف العضو لازم يبقى غير فاضي ومن غير «|» أو سطر جديد '
        'عشان سجل التدقيق يفضل قابل للقراءة.',
      );
    }
  }

  /// Record a member's consent, optionally with their own cap
  /// and/or an expiry minute. Re-granting replaces the previous
  /// state (declared in the audit); a cap above the declared
  /// ceiling is noted and the declared ceiling still rules.
  SukoonConsentTransitionResultV36 grant({
    required String memberId,
    required int atMinute,
    int? personalCapPiastres,
    int? validUntilMinute,
  }) {
    _checkMemberId(memberId);
    if (personalCapPiastres != null && personalCapPiastres <= 0) {
      throw ArgumentError(
        'السقف الشخصي لازم يبقى أكبر من صفر قرش — وصلنا '
        '${_arabicDigits(personalCapPiastres)}.',
      );
    }
    if (validUntilMinute != null && validUntilMinute <= atMinute) {
      throw ArgumentError(
        'موافقة بتنتهي قبل ما تبدأ مش موافقة: الانتهاء '
        '${_arabicDigits(validUntilMinute)} والآن '
        '${_arabicDigits(atMinute)}.',
      );
    }
    final SukoonPricingConsentRecordV36 previous = recordFor(memberId);
    final SukoonPricingConsentStateV36 state = personalCapPiastres == null
        ? SukoonPricingConsentStateV36.granted
        : SukoonPricingConsentStateV36.grantedWithCap;
    final SukoonPricingConsentRecordV36 record = SukoonPricingConsentRecordV36(
      memberId: memberId,
      state: state,
      updatedAtMinute: atMinute,
      personalCapPiastres: personalCapPiastres,
      validUntilMinute: validUntilMinute,
    );
    _records[memberId] = record;
    final int effectiveCap = personalCapPiastres == null
        ? bounds.ceilingPiastres
        : (personalCapPiastres < bounds.ceilingPiastres
              ? personalCapPiastres
              : bounds.ceilingPiastres);
    final String explanationAr =
        'العضو «$memberId» ${state.labelAr}'
        '${personalCapPiastres == null ? '، والسقف اللي بيحكمه هو السقف المعلن ${_piastresLabel(bounds.ceilingPiastres)}' : ' بسقف شخصي ${_piastresLabel(personalCapPiastres)}${personalCapPiastres > bounds.ceilingPiastres ? ' — أعلى من السقف المعلن، فالمعلن هو اللي بيحكم: ${_piastresLabel(bounds.ceilingPiastres)}' : ''}'}'
        '${validUntilMinute == null ? '' : '، والموافقة حية لحد الدقيقة ${_arabicDigits(validUntilMinute)}'}'
        '. الحالة قبلها: ${previous.effectiveStateAt(atMinute).labelAr}.';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonPricingAuditKindV36.consentGranted,
      memberId: memberId,
      consentState: state,
      pricePiastres: null,
      effectiveCapPiastres: effectiveCap,
      explanationAr: explanationAr,
    );
    return SukoonConsentTransitionResultV36(
      success: true,
      record: record,
      explanationAr: explanationAr,
    );
  }

  /// Record a refusal. A declined member pays the base, always.
  SukoonConsentTransitionResultV36 decline({
    required String memberId,
    required int atMinute,
  }) {
    _checkMemberId(memberId);
    final SukoonPricingConsentRecordV36 record = SukoonPricingConsentRecordV36(
      memberId: memberId,
      state: SukoonPricingConsentStateV36.declined,
      updatedAtMinute: atMinute,
    );
    _records[memberId] = record;
    final String explanationAr =
        'العضو «$memberId» رفض السعر المتحرك — سعره هيفضل '
        'الأساس المعلن ${_piastresLabel(bounds.basePiastres)} '
        'مهما الطلب علي.';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonPricingAuditKindV36.consentDeclined,
      memberId: memberId,
      consentState: SukoonPricingConsentStateV36.declined,
      pricePiastres: bounds.basePiastres,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr: explanationAr,
    );
    return SukoonConsentTransitionResultV36(
      success: true,
      record: record,
      explanationAr: explanationAr,
    );
  }

  /// Withdraw consent. Refused (and logged) when there is no
  /// live consent to withdraw — the log shows the attempt.
  SukoonConsentTransitionResultV36 revoke({
    required String memberId,
    required int atMinute,
  }) {
    _checkMemberId(memberId);
    final SukoonPricingConsentRecordV36 previous = recordFor(memberId);
    final SukoonPricingConsentStateV36 effective = previous.effectiveStateAt(
      atMinute,
    );
    if (!effective.allowsDynamic) {
      final String explanationAr =
          'سحب موافقة «$memberId» اترفض: حالته '
          '${effective.labelAr}، مفيش موافقة حية تتسحب. الحالة '
          'زي ما هي، والمحاولة متسجلة.';
      _appendAudit(
        atMinute: atMinute,
        kind: SukoonPricingAuditKindV36.consentTransitionRefused,
        memberId: memberId,
        consentState: effective,
        pricePiastres: null,
        effectiveCapPiastres: bounds.ceilingPiastres,
        explanationAr: explanationAr,
      );
      return SukoonConsentTransitionResultV36(
        success: false,
        record: previous,
        explanationAr: explanationAr,
      );
    }
    final SukoonPricingConsentRecordV36 record = SukoonPricingConsentRecordV36(
      memberId: memberId,
      state: SukoonPricingConsentStateV36.revoked,
      updatedAtMinute: atMinute,
    );
    _records[memberId] = record;
    final String explanationAr =
        'العضو «$memberId» سحب موافقته — من دلوقتي سعره الأساس '
        'المعلن ${_piastresLabel(bounds.basePiastres)}، وأي سعر '
        'متحرك سابق ما بيتلغيش بأثر رجعي لكنه متسجل في السجل.';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonPricingAuditKindV36.consentRevoked,
      memberId: memberId,
      consentState: SukoonPricingConsentStateV36.revoked,
      pricePiastres: bounds.basePiastres,
      effectiveCapPiastres: bounds.ceilingPiastres,
      explanationAr: explanationAr,
    );
    return SukoonConsentTransitionResultV36(
      success: true,
      record: record,
      explanationAr: explanationAr,
    );
  }

  /// Materialise expiries at [atMinute]: live consents past
  /// their validity become expired records, one audit entry
  /// each, in member-id order. Returns how many expired.
  /// (Quotes already treat them as expired without this sweep;
  /// the sweep exists so the log states the transition.)
  int expireSweep({required int atMinute}) {
    int expired = 0;
    for (final SukoonPricingConsentRecordV36 record in records) {
      if (record.state.allowsDynamic &&
          record.validUntilMinute != null &&
          atMinute >= record.validUntilMinute!) {
        _records[record.memberId] = SukoonPricingConsentRecordV36(
          memberId: record.memberId,
          state: SukoonPricingConsentStateV36.expired,
          updatedAtMinute: atMinute,
          personalCapPiastres: record.personalCapPiastres,
          validUntilMinute: record.validUntilMinute,
        );
        expired++;
        _appendAudit(
          atMinute: atMinute,
          kind: SukoonPricingAuditKindV36.consentExpired,
          memberId: record.memberId,
          consentState: SukoonPricingConsentStateV36.expired,
          pricePiastres: bounds.basePiastres,
          effectiveCapPiastres: bounds.ceilingPiastres,
          explanationAr:
              'موافقة «${record.memberId}» انتهت عند الدقيقة '
              '${_arabicDigits(record.validUntilMinute!)} — سعره '
              'رجع للأساس المعلن '
              '${_piastresLabel(bounds.basePiastres)} لحد ما يوافق '
              'من جديد.',
        );
      }
    }
    return expired;
  }

  /// Quote one member at the host-stated demand. Appends exactly
  /// one audit entry, whatever the outcome.
  SukoonConsentedPriceQuoteV36 quote({
    required String memberId,
    required int atMinute,
    required int demandPermille,
    int waitlistLength = 0,
  }) {
    _checkMemberId(memberId);
    final SukoonPricingConsentRecordV36 record = recordFor(memberId);
    final SukoonPricingConsentStateV36 state = record.effectiveStateAt(
      atMinute,
    );
    final int demand = _clampInt(demandPermille, 0, 1000);
    final int waitlist = waitlistLength < 0 ? 0 : waitlistLength;
    final String clampAr = demand != demandPermille
        ? ' (الطلب وصل ${_arabicDigits(demandPermille)}‰ واتثبت '
              'عند ${_arabicDigits(demand)}‰)'
        : '';

    if (!state.allowsDynamic) {
      final String explanationAr =
          'سعر «$memberId» هو الأساس المعلن '
          '${_piastresLabel(bounds.basePiastres)}: حالته '
          '${state.labelAr}، فالسعر المتحرك ما اتطبقش مهما كان '
          'الطلب ${_percentLabel(demand)}$clampAr. السقف المعلن '
          '${_piastresLabel(bounds.ceilingPiastres)} ما اتعداش.';
      _appendAudit(
        atMinute: atMinute,
        kind: SukoonPricingAuditKindV36.priceQuoted,
        memberId: memberId,
        consentState: state,
        pricePiastres: bounds.basePiastres,
        effectiveCapPiastres: bounds.ceilingPiastres,
        explanationAr: explanationAr,
      );
      return SukoonConsentedPriceQuoteV36(
        success: true,
        memberId: memberId,
        consentState: state,
        dynamicApplied: false,
        pricePiastres: bounds.basePiastres,
        rawPiastres: bounds.basePiastres,
        steppedPiastres: bounds.basePiastres,
        effectiveCapPiastres: bounds.ceilingPiastres,
        bounds: bounds,
        demandPermille: demand,
        waitlistLength: waitlist,
        boundHit: SukoonPriceBoundHitV36.none,
        explanationAr: explanationAr,
      );
    }

    final int? personalCap =
        state == SukoonPricingConsentStateV36.grantedWithCap
        ? record.personalCapPiastres
        : null;
    final int effectiveCap = personalCap == null
        ? bounds.ceilingPiastres
        : (personalCap < bounds.ceilingPiastres
              ? personalCap
              : bounds.ceilingPiastres);

    if (effectiveCap < bounds.floorPiastres) {
      final String explanationAr =
          'مفيش سعر لـ«$memberId»: سقفه الشخصي '
          '${_piastresLabel(effectiveCap)} أقل من الحد الأدنى '
          'المعلن ${_piastresLabel(bounds.floorPiastres)} — أي '
          'سعر هيكسر حد من الاتنين، فالعرض اترفض بدل ما نكسر '
          'وعد. يرفع سقفه أو البائع ينزّل حده الأدنى، بقرار '
          'معلن.';
      _appendAudit(
        atMinute: atMinute,
        kind: SukoonPricingAuditKindV36.priceRefused,
        memberId: memberId,
        consentState: state,
        pricePiastres: null,
        effectiveCapPiastres: effectiveCap,
        explanationAr: explanationAr,
      );
      return SukoonConsentedPriceQuoteV36(
        success: false,
        memberId: memberId,
        consentState: state,
        dynamicApplied: false,
        pricePiastres: null,
        rawPiastres: bounds.basePiastres,
        steppedPiastres: bounds.basePiastres,
        effectiveCapPiastres: effectiveCap,
        bounds: bounds,
        demandPermille: demand,
        waitlistLength: waitlist,
        boundHit: SukoonPriceBoundHitV36.personalCap,
        explanationAr: explanationAr,
      );
    }

    final int demandAdjustment = bounds.basePiastres * (demand - 500) ~/ 2000;
    final int waitlistAdjustment =
        bounds.basePiastres * (waitlist > 20 ? 20 : waitlist) ~/ 200;
    final int raw = bounds.basePiastres + demandAdjustment + waitlistAdjustment;
    final int stepped = _roundDiv(raw, stepPiastres) * stepPiastres;
    // Clamp LAST: the never-above-cap guarantee lives here.
    final int price = bounds.clampPrice(
      stepped,
      effectiveCapPiastres: effectiveCap,
    );
    final SukoonPriceBoundHitV36 boundHit = stepped > effectiveCap
        ? (personalCap != null &&
                  effectiveCap == personalCap &&
                  personalCap < bounds.ceilingPiastres
              ? SukoonPriceBoundHitV36.personalCap
              : SukoonPriceBoundHitV36.declaredCap)
        : (stepped < bounds.floorPiastres
              ? SukoonPriceBoundHitV36.floor
              : SukoonPriceBoundHitV36.none);
    final String explanationAr =
        'سعر «$memberId» ${_piastresLabel(price)} بموافقته '
        '(${state.labelAr}): الأساس '
        '${_piastresLabel(bounds.basePiastres)} + تعديل طلب '
        '${_arabicDigits(demandAdjustment)} قرش (طلب '
        '${_percentLabel(demand)}$clampAr) + تعديل قائمة انتظار '
        '${_arabicDigits(waitlistAdjustment)} قرش '
        '(${_arabicDigits(waitlist)} في الانتظار) = خام '
        '${_arabicDigits(raw)} قرش، اتقرب لخطوة '
        '${_piastresLabel(stepPiastres)} فبقى '
        '${_arabicDigits(stepped)}، واتثبت أخيرًا جوه '
        '${_piastresLabel(bounds.floorPiastres)}..'
        '${_piastresLabel(effectiveCap)} — ${boundHit.labelAr}، '
        'والسقف ما اتعداش.';
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonPricingAuditKindV36.priceQuoted,
      memberId: memberId,
      consentState: state,
      pricePiastres: price,
      effectiveCapPiastres: effectiveCap,
      explanationAr: explanationAr,
    );
    return SukoonConsentedPriceQuoteV36(
      success: true,
      memberId: memberId,
      consentState: state,
      dynamicApplied: true,
      pricePiastres: price,
      rawPiastres: raw,
      steppedPiastres: stepped,
      effectiveCapPiastres: effectiveCap,
      bounds: bounds,
      demandPermille: demand,
      waitlistLength: waitlist,
      boundHit: boundHit,
      explanationAr: explanationAr,
    );
  }

  /// Quote many members at the same demand. Member ids are
  /// sorted first, so audit order (and exports) do not depend on
  /// the order the host listed them. Duplicates throw.
  List<SukoonConsentedPriceQuoteV36> quoteAll({
    required List<String> memberIds,
    required int atMinute,
    required int demandPermille,
    int waitlistLength = 0,
  }) {
    final List<String> sorted = List<String>.of(memberIds)..sort();
    for (int i = 1; i < sorted.length; i++) {
      if (sorted[i] == sorted[i - 1]) {
        throw ArgumentError(
          'العضو «${sorted[i]}» مكرر في طلب الأسعار — كل عضو '
          'سعر واحد في الطلب الواحد.',
        );
      }
    }
    return <SukoonConsentedPriceQuoteV36>[
      for (final String id in sorted)
        quote(
          memberId: id,
          atMinute: atMinute,
          demandPermille: demandPermille,
          waitlistLength: waitlistLength,
        ),
    ];
  }

  /// Consent coverage across everyone the engine has heard of,
  /// expiry applied at [atMinute].
  SukoonConsentCoverageV36 coverage({required int atMinute}) {
    final Map<SukoonPricingConsentStateV36, int> counts =
        <SukoonPricingConsentStateV36, int>{
          for (final SukoonPricingConsentStateV36 s
              in SukoonPricingConsentStateV36.values)
            s: 0,
        };
    int allowed = 0;
    for (final SukoonPricingConsentRecordV36 record in _records.values) {
      final SukoonPricingConsentStateV36 state = record.effectiveStateAt(
        atMinute,
      );
      counts[state] = counts[state]! + 1;
      if (state.allowsDynamic) allowed++;
    }
    final int total = _records.length;
    final int permille = total == 0 ? 0 : allowed * 1000 ~/ total;
    return SukoonConsentCoverageV36(
      totalMembers: total,
      countsByState: counts,
      dynamicAllowedCount: allowed,
      dynamicAllowedPermille: permille,
      explanationAr: total == 0
          ? 'لسه مفيش أعضاء مسجلين — مفيش موافقات ومفيش أسعار '
                'متحركة.'
          : 'من ${_arabicDigits(total)} عضو، '
                '${_arabicDigits(allowed)} موافقتهم حية '
                '(${_percentLabel(permille)}) ودول بس اللي سعرهم '
                'يتحرك؛ الباقي على الأساس المعلن '
                '${_piastresLabel(bounds.basePiastres)}.',
    );
  }

  /// Deterministic audit export as JSON: bounds, records sorted
  /// by member id, entries in sequence order, fixed key order,
  /// no wall-clock timestamps. Same history → same bytes.
  String exportAuditJson() {
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV36Version,
      'kind': 'sukoon-consented-pricing-audit',
      'bounds': bounds.toJson(),
      'stepPiastres': stepPiastres,
      'records': records
          .map((SukoonPricingConsentRecordV36 r) => r.toJson())
          .toList(),
      'entries': _audit
          .map((SukoonPricingAuditEntryV36 e) => e.toJson())
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// Deterministic audit export as text: one pipe-separated line
  /// per entry, sequence first. Same history → same bytes.
  String exportAuditText() {
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-consented-pricing-audit v$sukoonSmartV36Version')
      ..writeln(
        '# bounds base=${bounds.basePiastres} '
        'floor=${bounds.floorPiastres} cap=${bounds.ceilingPiastres} '
        'step=$stepPiastres',
      );
    for (final SukoonPricingAuditEntryV36 e in _audit) {
      out.writeln(
        '${e.sequence}|${e.atMinute}|${e.kind.name}|'
        '${e.memberId ?? '-'}|${e.consentState?.name ?? '-'}|'
        '${e.pricePiastres ?? '-'}|${e.effectiveCapPiastres ?? '-'}|'
        '${_escapeTextField(e.explanationAr)}',
      );
    }
    return out.toString();
  }
}
