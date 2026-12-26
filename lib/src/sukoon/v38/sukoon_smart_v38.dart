// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v38 (smart) — the three v37 engines learn, switch
/// live, and adapt, under the same honesty rules:
///
///  * [SukoonMorningChannelLearnerV38] learns WHICH channel the
///    morning summary should use — the island pill, the voice,
///    or both — from what the user actually did: island opened /
///    ignored / dismissed against voice heard / ignored /
///    dismissed. Every event decays with a stated ١٤-day
///    half-life (integer math, no floats), each channel gets a
///    score and the profile a per-mille confidence, and the
///    recommendation explains itself in Arabic from the very
///    numbers it used. Too little evidence is refused whole —
///    the fallback is declared as a fallback, never dressed as
///    learning. Quiet hours are absolute: inside them the
///    effective channel is the island only, however strongly
///    voice was learned, and the held voice minute is declared.
///    Urgent consults nothing: both channels, immediately,
///    through quiet and through a refused profile alike.
///  * [SukoonLiveKaraokeSessionV38] takes a v37 group role
///    distribution live: lead / harmony / rest can be switched
///    mid-song, but a switch requested mid-line takes effect at
///    the next line boundary — never mid-line — unless the host
///    declared mid-line switching when the session was created,
///    in which case the split point is logged and exported. A
///    singer who becomes unavailable is rested from the next
///    boundary and their lead/harmony lines are auto-reassigned
///    by the same least-load fair rotation as v37, every
///    reassignment logged. The session exports DAW role tracks
///    (JSON, Reaper RPP markers, text) deterministic
///    byte-for-byte for the same history; segment timings taken
///    from a singer's own v36 alignment are labelled measured,
///    line-span fallbacks are labelled estimates, in the data
///    and in every export header.
///  * [SukoonAdaptiveCollectivePricingV38] makes the v37
///    collective-consent threshold adapt to audience size by
///    DECLARED bands: a small audience needs a higher consent
///    share than a stadium, the schedule is validated monotonic
///    non-increasing and inside declared per-mille bounds, and
///    growing or shrinking the roster re-derives the threshold
///    in the open — consent carried over, dropped and added
///    members declared, past quotes never rewritten. All v37
///    semantics hold underneath: before the threshold everyone
///    pays the base, after it only consenters move, clamping is
///    last, the cap is never exceeded. [SukoonFairnessComparisonV38]
///    then compares the anonymised fairness reports of several
///    events — Gini per-mille, spread, consent rate — with an
///    Arabic verdict and an audit export carrying no member
///    names or ids anywhere.
///
/// Honest limits, stated where they bite: this library speaks
/// nothing, shows no island, records no singer and captures no
/// consent — hosts do. A learned channel is a decayed weighted
/// summary of past reactions, not knowledge of the user, and it
/// refuses to pretend otherwise on thin data. Live switching
/// trusts the host's clock and availability statements; role
/// tracks are markers, not audio. Adaptive thresholds make the
/// consent bar explicit per audience size; they do not make
/// pricing automatically fair — the comparison shows the
/// numbers so the audience can judge. Money is integer
/// piastres, times integer minutes/milliseconds, shares and
/// confidence integer per-mille.
///
/// Pure Dart: `dart:convert` plus the v36/v37 smart engines
/// this file builds on. No Flutter, no packages, no timers, no
/// network, no file-system reads — every clock is passed in.
library;

import 'dart:convert';

import '../v36/sukoon_smart_v36.dart';
import '../v37/sukoon_smart_v37.dart';

/// Version stamp for v38 smart artifacts.
const String sukoonSmartV38Version = '38.0.0';

// Shared integer/Arabic helpers (file-local, v27–v37 voice) ---------------

int _clampInt(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

int _minuteOfDay(int minute) => ((minute % 1440) + 1440) % 1440;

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
  final int m = _minuteOfDay(minuteOfDay);
  final int h = m ~/ 60;
  final int min = m % 60;
  return '${_arabicDigits(h)}:${_arabicDigits(min).padLeft(2, '٠')}';
}

/// Per-mille as an Arabic percent: 850 → «٨٥٪».
String _percentLabel(int permille) => '${_arabicDigits((permille + 5) ~/ 10)}٪';

/// Signed per-mille score label: 420 → «+٤٢٠‰», −300 → «−٣٠٠‰».
String _scoreLabel(int scorePermille) =>
    '${scorePermille > 0 ? '+' : ''}${_arabicDigits(scorePermille)}‰';

/// Piastres as Arabic pounds/piastres: 12345 → «١٢٣ جنيه و٤٥ قرش».
String _piastresLabel(int piastres) {
  final int pounds = piastres ~/ 100;
  final int rest = piastres % 100;
  if (pounds == 0) return '${_arabicDigits(rest)} قرش';
  if (rest == 0) return '${_arabicDigits(pounds)} جنيه';
  return '${_arabicDigits(pounds)} جنيه و${_arabicDigits(rest)} قرش';
}

/// Milliseconds as fixed 3-decimal seconds for DAW exports.
/// Machine format; digits stay Latin.
String _secondsFixed(int ms) {
  final int clamped = ms < 0 ? 0 : ms;
  return '${clamped ~/ 1000}.${(clamped % 1000).toString().padLeft(3, '0')}';
}

String _escapeTextField(String s) =>
    s.replaceAll('|', '/').replaceAll('\n', ' ').replaceAll('\r', ' ');

// ===========================================================================
// 1) Morning island vs voice: channel learning with 14-day half-life decay
// ===========================================================================

/// The channel a morning summary should use.
enum SukoonMorningChannelV38 {
  /// The island pill only, silently.
  island,

  /// The spoken voice summary only.
  voice,

  /// Island pill and voice together.
  both,
}

extension SukoonMorningChannelV38X on SukoonMorningChannelV38 {
  String get labelAr => switch (this) {
    SukoonMorningChannelV38.island => 'الجزيرة بس',
    SukoonMorningChannelV38.voice => 'الصوت بس',
    SukoonMorningChannelV38.both => 'الجزيرة والصوت مع بعض',
  };

  bool get usesVoice =>
      this == SukoonMorningChannelV38.voice ||
      this == SukoonMorningChannelV38.both;

  bool get usesIsland =>
      this == SukoonMorningChannelV38.island ||
      this == SukoonMorningChannelV38.both;
}

/// What the user did with one morning summary on one channel,
/// as the host observed it. Each kind carries a stated signed
/// value (per-mille): opening/hearing is a full yes, ignoring
/// is a weak no, dismissing is a full no. The table is the
/// whole opinion of the learner — inspectable, no hidden model.
enum SukoonMorningChannelEventKindV38 {
  islandOpened,
  islandIgnored,
  islandDismissed,
  voiceHeard,
  voiceIgnored,
  voiceDismissed,
}

extension SukoonMorningChannelEventKindV38X
    on SukoonMorningChannelEventKindV38 {
  String get labelAr => switch (this) {
    SukoonMorningChannelEventKindV38.islandOpened => 'فتح الجزيرة',
    SukoonMorningChannelEventKindV38.islandIgnored => 'تجاهل الجزيرة',
    SukoonMorningChannelEventKindV38.islandDismissed => 'قفل الجزيرة',
    SukoonMorningChannelEventKindV38.voiceHeard => 'سمع الصوت للآخر',
    SukoonMorningChannelEventKindV38.voiceIgnored => 'تجاهل الصوت',
    SukoonMorningChannelEventKindV38.voiceDismissed => 'قفل الصوت',
  };

  /// Which single channel this event is evidence about.
  SukoonMorningChannelV38 get channel => switch (this) {
    SukoonMorningChannelEventKindV38.islandOpened ||
    SukoonMorningChannelEventKindV38.islandIgnored ||
    SukoonMorningChannelEventKindV38.islandDismissed =>
      SukoonMorningChannelV38.island,
    SukoonMorningChannelEventKindV38.voiceHeard ||
    SukoonMorningChannelEventKindV38.voiceIgnored ||
    SukoonMorningChannelEventKindV38.voiceDismissed =>
      SukoonMorningChannelV38.voice,
  };

  /// Stated signed value, per-mille: +١٠٠٠ opened/heard,
  /// −٤٠٠ ignored, −١٠٠٠ dismissed.
  int get valuePermille => switch (this) {
    SukoonMorningChannelEventKindV38.islandOpened ||
    SukoonMorningChannelEventKindV38.voiceHeard => 1000,
    SukoonMorningChannelEventKindV38.islandIgnored ||
    SukoonMorningChannelEventKindV38.voiceIgnored => -400,
    SukoonMorningChannelEventKindV38.islandDismissed ||
    SukoonMorningChannelEventKindV38.voiceDismissed => -1000,
  };

  bool get isPositive => valuePermille > 0;
}

/// One observed morning reaction. [dayIndex] is the host's day
/// counter (any epoch); only ages matter. Urgent events are
/// recorded but never learned from: an emergency opened in a
/// panic says nothing about the preferred morning channel, and
/// the profile declares how many were set aside.
class SukoonMorningChannelEventV38 {
  const SukoonMorningChannelEventV38({
    required this.dayIndex,
    required this.minuteOfDay,
    required this.kind,
    this.urgent = false,
  });

  final int dayIndex;
  final int minuteOfDay;
  final SukoonMorningChannelEventKindV38 kind;
  final bool urgent;

  Map<String, Object?> toJson() => <String, Object?>{
    'dayIndex': dayIndex,
    'minuteOfDay': minuteOfDay,
    'kind': kind.name,
    'urgent': urgent,
  };

  factory SukoonMorningChannelEventV38.fromJson(Map<String, Object?> json) =>
      SukoonMorningChannelEventV38(
        dayIndex: (json['dayIndex']! as num).toInt(),
        minuteOfDay: (json['minuteOfDay']! as num).toInt(),
        kind: SukoonMorningChannelEventKindV38.values.byName(
          json['kind']! as String,
        ),
        urgent: json['urgent'] as bool? ?? false,
      );
}

/// One event's contribution to a learned profile: its age, its
/// decayed weight and its signed pull, so the profile's numbers
/// can be re-derived by hand from the export.
class SukoonMorningChannelContributionV38 {
  const SukoonMorningChannelContributionV38({
    required this.event,
    required this.ageDays,
    required this.weightPermille,
    required this.signedPullPermille,
  });

  final SukoonMorningChannelEventV38 event;

  /// today − event day, never negative (future events refuse).
  final int ageDays;

  /// Decay weight: ١٠٠٠ today, ≈٥٠٠ at ١٤ days, ≈٢٥٠ at ٢٨.
  final int weightPermille;

  /// weight × value ÷ ١٠٠٠, the event's pull on its channel.
  final int signedPullPermille;

  Map<String, Object?> toJson() => <String, Object?>{
    'event': event.toJson(),
    'ageDays': ageDays,
    'weightPermille': weightPermille,
    'signedPullPermille': signedPullPermille,
  };
}

/// The learned channel profile: per-channel scores and evidence,
/// the preferred channel (null when refused for low data), and
/// a per-mille confidence — a decayed weighted summary of past
/// reactions, declared as exactly that.
class SukoonMorningChannelProfileV38 {
  const SukoonMorningChannelProfileV38({
    required this.todayDayIndex,
    required this.eventCount,
    required this.urgentSetAsideCount,
    required this.islandEventCount,
    required this.voiceEventCount,
    required this.islandEvidencePermille,
    required this.voiceEvidencePermille,
    required this.islandScorePermille,
    required this.voiceScorePermille,
    required this.preferredChannel,
    required this.refusedLowData,
    required this.confidencePermille,
    required this.contributions,
    required this.explanationAr,
  });

  final int todayDayIndex;

  /// Non-urgent events learned from.
  final int eventCount;

  /// Urgent events set aside, never learned from, declared.
  final int urgentSetAsideCount;
  final int islandEventCount;
  final int voiceEventCount;

  /// Sum of decay weights per channel, per-mille of one fresh
  /// event: ٣٠٠٠ means three fresh events' worth of evidence.
  final int islandEvidencePermille;
  final int voiceEvidencePermille;

  /// Weighted-average reaction per channel, −١٠٠٠..+١٠٠٠.
  /// 0 when the channel has no evidence at all.
  final int islandScorePermille;
  final int voiceScorePermille;

  /// Null exactly when [refusedLowData] — no channel is
  /// recommended on evidence too thin to mean anything.
  final SukoonMorningChannelV38? preferredChannel;
  final bool refusedLowData;

  /// Stated heuristic (evidence saturation × decisiveness),
  /// per-mille. A summary statistic, not a probability.
  final int confidencePermille;
  final List<SukoonMorningChannelContributionV38> contributions;
  final String explanationAr;

  int get totalEvidencePermille =>
      islandEvidencePermille + voiceEvidencePermille;

  /// Island minus voice score; positive leans island.
  int get marginPermille => islandScorePermille - voiceScorePermille;

  String get summaryAr => refusedLowData
      ? 'لسه بنتعلم قناة الصبح: البيانات قليلة '
            '(${_arabicDigits(eventCount)} حدث) فمفيش توصية متعلمة '
            '— الثقة ${_percentLabel(confidencePermille)}.'
      : 'قناة الصبح المتعلمة: ${preferredChannel!.labelAr} '
            'بثقة ${_percentLabel(confidencePermille)} '
            '(جزيرة ${_scoreLabel(islandScorePermille)}، '
            'صوت ${_scoreLabel(voiceScorePermille)}).';

  List<String> get copyLines => <String>[
    'تعلم قناة الصبح — جزيرة ولا صوت ولا الاتنين',
    summaryAr,
    explanationAr,
    'الأحداث بتضعف بنص عمر ١٤ يوم: حدث النهاردة وزنه كامل، '
        'ومن أسبوعين نصه، ومن شهر ربعه.',
    'ساعات الهدوء دايمًا جزيرة بس، والعاجل دايمًا الاتنين فورًا.',
  ];

  /// The recommendation for one concrete morning minute, with
  /// quiet hours and urgency applied LAST and absolutely:
  /// urgent → both, immediately, whatever was learned; inside
  /// quiet → island only, voice held to quiet's end and
  /// declared; refused profile → the declared fallback (both
  /// outside quiet, island inside), never dressed as learning.
  SukoonMorningChannelRecommendationV38 recommendAt({
    required int minuteOfDay,
    required SukoonQuietHoursV36 quietHours,
    bool urgent = false,
  }) {
    final int m = _minuteOfDay(minuteOfDay);
    if (urgent) {
      return SukoonMorningChannelRecommendationV38(
        learnedChannel: preferredChannel,
        effectiveChannel: SukoonMorningChannelV38.both,
        refusedLowData: refusedLowData,
        urgent: true,
        immediate: true,
        inQuietHours: quietHours.isQuietAt(m),
        quietViolated: false,
        voiceHeldUntilMinuteOfDay: null,
        confidencePermille: confidencePermille,
        atMinuteOfDay: m,
        explanationAr:
            'عاجل: الجزيرة والصوت مع بعض فورًا الساعة '
            '${_clockLabel(m)} — العاجل ما بيستشيرش التعلم ولا '
            'ساعات الهدوء (${quietHours.labelAr}) ولا قلة '
            'البيانات. ده الاستثناء الوحيد المعلن.',
      );
    }
    final bool inQuiet = quietHours.isQuietAt(m);
    if (inQuiet) {
      final int heldUntil = (m + quietHours.minutesUntilQuietEnd(m)) % 1440;
      return SukoonMorningChannelRecommendationV38(
        learnedChannel: preferredChannel,
        effectiveChannel: SukoonMorningChannelV38.island,
        refusedLowData: refusedLowData,
        urgent: false,
        immediate: false,
        inQuietHours: true,
        quietViolated: false,
        voiceHeldUntilMinuteOfDay: heldUntil,
        confidencePermille: confidencePermille,
        atMinuteOfDay: m,
        explanationAr:
            'الساعة ${_clockLabel(m)} جوه ساعات الهدوء '
            '(${quietHours.labelAr}): الجزيرة بس بصمت، والصوت '
            'ممنوع مهما كان التعلم بيقول '
            '${preferredChannel == null ? '— ولسه مفيش توصية متعلمة أصلًا عشان البيانات قليلة' : '«${preferredChannel!.labelAr}» بثقة ${_percentLabel(confidencePermille)}'}. '
            'لو فيه ملخص صوتي يستنى لنهاية الهدوء '
            '${_clockLabel(heldUntil)} — الهدوء ما اتكسرش '
            'والتأجيل معلن.',
      );
    }
    if (refusedLowData) {
      return SukoonMorningChannelRecommendationV38(
        learnedChannel: null,
        effectiveChannel: SukoonMorningChannelV38.both,
        refusedLowData: true,
        urgent: false,
        immediate: false,
        inQuietHours: false,
        quietViolated: false,
        voiceHeldUntilMinuteOfDay: null,
        confidencePermille: confidencePermille,
        atMinuteOfDay: m,
        explanationAr:
            'لسه مفيش توصية متعلمة: البيانات قليلة '
            '(${_arabicDigits(eventCount)} حدث، أدلة فعالة '
            '${_arabicDigits(totalEvidencePermille)}‰) فالتعلم '
            'رفض يحكم. البديل المعلن بره الهدوء هو الجزيرة '
            'والصوت مع بعض الساعة ${_clockLabel(m)} لحد ما '
            'الأدلة تكفي — ده بديل افتراضي، مش تعلم.',
      );
    }
    return SukoonMorningChannelRecommendationV38(
      learnedChannel: preferredChannel,
      effectiveChannel: preferredChannel!,
      refusedLowData: false,
      urgent: false,
      immediate: false,
      inQuietHours: false,
      quietViolated: false,
      voiceHeldUntilMinuteOfDay: null,
      confidencePermille: confidencePermille,
      atMinuteOfDay: m,
      explanationAr:
          'الساعة ${_clockLabel(m)} بره الهدوء: '
          '${preferredChannel!.labelAr} زي ما التعلم قال بثقة '
          '${_percentLabel(confidencePermille)} (جزيرة '
          '${_scoreLabel(islandScorePermille)} من '
          '${_arabicDigits(islandEventCount)} حدث، صوت '
          '${_scoreLabel(voiceScorePermille)} من '
          '${_arabicDigits(voiceEventCount)} حدث، والأحداث '
          'الأقدم أخف بنص عمر ١٤ يوم).',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV38Version,
    'kind': 'sukoon-morning-channel-profile',
    'todayDayIndex': todayDayIndex,
    'halfLifeDays': SukoonMorningChannelLearnerV38.halfLifeDays,
    'eventCount': eventCount,
    'urgentSetAsideCount': urgentSetAsideCount,
    'islandEventCount': islandEventCount,
    'voiceEventCount': voiceEventCount,
    'islandEvidencePermille': islandEvidencePermille,
    'voiceEvidencePermille': voiceEvidencePermille,
    'islandScorePermille': islandScorePermille,
    'voiceScorePermille': voiceScorePermille,
    'marginPermille': marginPermille,
    'preferredChannel': preferredChannel?.name,
    'refusedLowData': refusedLowData,
    'confidencePermille': confidencePermille,
    'contributions': contributions
        .map((SukoonMorningChannelContributionV38 c) => c.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// One concrete morning recommendation: what was learned, what
/// will actually be used at this minute after quiet/urgent
/// rules, and the Arabic why.
class SukoonMorningChannelRecommendationV38 {
  const SukoonMorningChannelRecommendationV38({
    required this.learnedChannel,
    required this.effectiveChannel,
    required this.refusedLowData,
    required this.urgent,
    required this.immediate,
    required this.inQuietHours,
    required this.quietViolated,
    required this.voiceHeldUntilMinuteOfDay,
    required this.confidencePermille,
    required this.atMinuteOfDay,
    required this.explanationAr,
  });

  /// Null when learning refused for low data.
  final SukoonMorningChannelV38? learnedChannel;

  /// After quiet/urgent/fallback rules. Never voice in quiet
  /// unless [urgent].
  final SukoonMorningChannelV38 effectiveChannel;
  final bool refusedLowData;
  final bool urgent;

  /// True only for urgent: no window, no waiting.
  final bool immediate;
  final bool inQuietHours;

  /// False for everything except the declared urgent bypass,
  /// which is not a violation but an exception stated up front;
  /// this stays false so hosts can assert on it, and [urgent]
  /// carries the exception visibly.
  final bool quietViolated;

  /// When a held voice summary may speak (quiet's end); null
  /// when voice is not held.
  final int? voiceHeldUntilMinuteOfDay;
  final int confidencePermille;
  final int atMinuteOfDay;
  final String explanationAr;

  String get summaryAr =>
      '${effectiveChannel.labelAr} الساعة ${_clockLabel(atMinuteOfDay)}'
      '${urgent ? ' — عاجل فورًا' : ''}'
      '${refusedLowData && !urgent ? ' (بديل معلن، لسه بنتعلم)' : ''}'
      '${voiceHeldUntilMinuteOfDay != null ? ' — الصوت يستنى ${_clockLabel(voiceHeldUntilMinuteOfDay!)}' : ''}';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV38Version,
    'learnedChannel': learnedChannel?.name,
    'effectiveChannel': effectiveChannel.name,
    'refusedLowData': refusedLowData,
    'urgent': urgent,
    'immediate': immediate,
    'inQuietHours': inQuietHours,
    'quietViolated': quietViolated,
    'voiceHeldUntilMinuteOfDay': voiceHeldUntilMinuteOfDay,
    'confidencePermille': confidencePermille,
    'atMinuteOfDay': atMinuteOfDay,
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// Learns the preferred morning channel from island vs voice
/// reactions.
///
/// Stated rule (inspectable, integer math): each non-urgent
/// event weighs [decayWeightPermille] of its age — a ١٤-day
/// half-life computed by repeated integer multiplication by
/// ٩٥١٧⁄١٠٠٠٠ per day (≈٢^−١⁄١٤), so weights are deterministic
/// on every platform: ١٠٠٠ today, ٥٠٠ at ١٤ days, ٢٥٠ at ٢٨.
/// A channel's score is the weight-averaged stated value of its
/// events (+١٠٠٠ opened/heard, −٤٠٠ ignored, −١٠٠٠ dismissed).
/// The preferred channel: both scores ≥ +٢٥٠ → both; both
/// ≤ −٢٥٠ → island (the quietest channel wins when both are
/// disliked — voice is the intrusive one); a margin of ٢٠٠‰ or
/// more → the leading channel; otherwise both, declared a tie.
/// Learning refuses when there are fewer than [minEvents]
/// non-urgent events, less than [minEvidencePermille] total
/// decayed evidence, or a channel with no evidence at all —
/// comparing a tried channel against an untried one would be
/// theatre. Confidence = ٦٠٪ evidence saturation
/// (evidence ÷ (evidence + ٣٠٠٠)) + ٤٠٪ decisiveness (margin,
/// or joint strength when both are liked/disliked), per-mille.
class SukoonMorningChannelLearnerV38 {
  const SukoonMorningChannelLearnerV38({
    this.minEvents = 4,
    this.minEvidencePermille = 2500,
  });

  /// The stated half-life, in days. Fixed so the decay table
  /// in the docs is the decay table in the code.
  static const int halfLifeDays = 14;

  final int minEvents;
  final int minEvidencePermille;

  /// Decay weight of an event [ageDays] old, per-mille of a
  /// fresh event. Integer-only: micro-weight multiplied by
  /// ٩٥١٧⁄١٠٠٠٠ once per day, truncated — deterministic
  /// byte-for-byte, ≈٥٠٠ at the ١٤-day half-life.
  static int decayWeightPermille(int ageDays) {
    if (ageDays < 0) {
      throw ArgumentError(
        'عمر الحدث بالسالب (${_arabicDigits(ageDays)} يوم) — '
        'أحداث من المستقبل ما بتتعلمش.',
      );
    }
    int micro = 1000000;
    final int days = ageDays > 400 ? 400 : ageDays;
    for (int d = 0; d < days; d++) {
      micro = micro * 9517 ~/ 10000;
      if (micro == 0) break;
    }
    return (micro + 500) ~/ 1000;
  }

  SukoonMorningChannelProfileV38 learn({
    required List<SukoonMorningChannelEventV38> events,
    required int todayDayIndex,
  }) {
    if (minEvents <= 0 || minEvidencePermille <= 0) {
      throw ArgumentError(
        'حدود رفض البيانات القليلة لازم تبقى موجبة: أحداث '
        '${_arabicDigits(minEvents)} وأدلة '
        '${_arabicDigits(minEvidencePermille)}‰.',
      );
    }
    int urgentSetAside = 0;
    final List<SukoonMorningChannelContributionV38> contributions =
        <SukoonMorningChannelContributionV38>[];
    int islandEvents = 0;
    int voiceEvents = 0;
    int islandEvidence = 0;
    int voiceEvidence = 0;
    int islandPull = 0;
    int voicePull = 0;
    // Deterministic contribution order: day, minute, kind.
    final List<SukoonMorningChannelEventV38> ordered =
        List<SukoonMorningChannelEventV38>.of(events)..sort((
          SukoonMorningChannelEventV38 a,
          SukoonMorningChannelEventV38 b,
        ) {
          final int byDay = a.dayIndex.compareTo(b.dayIndex);
          if (byDay != 0) return byDay;
          final int byMinute = a.minuteOfDay.compareTo(b.minuteOfDay);
          if (byMinute != 0) return byMinute;
          return a.kind.index.compareTo(b.kind.index);
        });
    for (final SukoonMorningChannelEventV38 event in ordered) {
      final int age = todayDayIndex - event.dayIndex;
      if (age < 0) {
        throw ArgumentError(
          'حدث «${event.kind.labelAr}» مؤرخ في المستقبل (يوم '
          '${_arabicDigits(event.dayIndex)} والنهاردة '
          '${_arabicDigits(todayDayIndex)}) — التعلم ما بيقراش '
          'المستقبل، صلح التاريخ أو شيل الحدث.',
        );
      }
      if (event.urgent) {
        urgentSetAside++;
        continue;
      }
      final int weight = decayWeightPermille(age);
      final int pull = _roundDiv(weight * event.kind.valuePermille, 1000);
      contributions.add(
        SukoonMorningChannelContributionV38(
          event: event,
          ageDays: age,
          weightPermille: weight,
          signedPullPermille: pull,
        ),
      );
      if (event.kind.channel == SukoonMorningChannelV38.island) {
        islandEvents++;
        islandEvidence += weight;
        islandPull += pull;
      } else {
        voiceEvents++;
        voiceEvidence += weight;
        voicePull += pull;
      }
    }
    final int eventCount = contributions.length;
    final int totalEvidence = islandEvidence + voiceEvidence;
    final int islandScore = islandEvidence == 0
        ? 0
        : _clampInt(_roundDiv(islandPull * 1000, islandEvidence), -1000, 1000);
    final int voiceScore = voiceEvidence == 0
        ? 0
        : _clampInt(_roundDiv(voicePull * 1000, voiceEvidence), -1000, 1000);
    final int margin = islandScore - voiceScore;

    final bool refused =
        eventCount < minEvents ||
        totalEvidence < minEvidencePermille ||
        islandEvents == 0 ||
        voiceEvents == 0;

    SukoonMorningChannelV38? preferred;
    String decisionAr;
    if (refused) {
      decisionAr =
          'التعلم رفض يحكم: '
          '${eventCount < minEvents
              ? 'الأحداث ${_arabicDigits(eventCount)} أقل من الحد ${_arabicDigits(minEvents)}'
              : totalEvidence < minEvidencePermille
              ? 'الأدلة الفعالة بعد الاضمحلال ${_arabicDigits(totalEvidence)}‰ أقل من الحد ${_arabicDigits(minEvidencePermille)}‰'
              : islandEvents == 0
              ? 'مفيش أي حدث جزيرة نقارن بيه'
              : 'مفيش أي حدث صوت نقارن بيه'}'
          ' — قناة متجربة قدام قناة ما اتجربتش مقارنة مسرحية، '
          'فمفيش توصية متعلمة لحد ما الأدلة تكفي.';
    } else if (islandScore >= 250 && voiceScore >= 250) {
      preferred = SukoonMorningChannelV38.both;
      decisionAr =
          'القناتين محبوبين (جزيرة ${_scoreLabel(islandScore)} '
          'وصوت ${_scoreLabel(voiceScore)}، الاتنين فوق +٢٥٠‰) '
          'فالتوصية الاتنين مع بعض.';
    } else if (islandScore <= -250 && voiceScore <= -250) {
      preferred = SukoonMorningChannelV38.island;
      decisionAr =
          'القناتين مش محبوبين (جزيرة ${_scoreLabel(islandScore)} '
          'وصوت ${_scoreLabel(voiceScore)}) فالتوصية الجزيرة بس: '
          'هي الأهدى، والصوت هو المتدخل — أقل إزعاج معلن، '
          'مش ادعاء إنها محبوبة.';
    } else if (margin >= 200) {
      preferred = SukoonMorningChannelV38.island;
      decisionAr =
          'الجزيرة متقدمة بفرق ${_arabicDigits(margin)}‰ '
          '(جزيرة ${_scoreLabel(islandScore)} قدام صوت '
          '${_scoreLabel(voiceScore)}) فالتوصية الجزيرة بس.';
    } else if (margin <= -200) {
      preferred = SukoonMorningChannelV38.voice;
      decisionAr =
          'الصوت متقدم بفرق ${_arabicDigits(-margin)}‰ '
          '(صوت ${_scoreLabel(voiceScore)} قدام جزيرة '
          '${_scoreLabel(islandScore)}) فالتوصية الصوت بس.';
    } else {
      preferred = SukoonMorningChannelV38.both;
      decisionAr =
          'الفرق ${_arabicDigits(margin.abs())}‰ أصغر من حد '
          'الحسم ٢٠٠‰ (جزيرة ${_scoreLabel(islandScore)} وصوت '
          '${_scoreLabel(voiceScore)}) فالتوصية الاتنين مع بعض، '
          'ومعلن إنه تعادل مش فوز لقناة.';
    }

    final int evidenceSaturation = totalEvidence == 0
        ? 0
        : totalEvidence * 1000 ~/ (totalEvidence + 3000);
    int decisiveness = _clampInt(margin.abs() * 1000 ~/ 1200, 0, 1000);
    if (islandScore >= 250 && voiceScore >= 250) {
      final int joint =
          (islandScore < voiceScore ? islandScore : voiceScore) * 1000 ~/ 1000;
      if (joint > decisiveness) decisiveness = joint;
    }
    if (islandScore <= -250 && voiceScore <= -250) {
      final int joint =
          (-(islandScore > voiceScore ? islandScore : voiceScore)) *
          1000 ~/
          1000;
      if (joint > decisiveness) decisiveness = joint;
    }
    final int confidence = refused
        ? _clampInt(evidenceSaturation * 600 ~/ 1000, 0, 1000)
        : _clampInt(
            (evidenceSaturation * 600 + decisiveness * 400) ~/ 1000,
            0,
            1000,
          );

    return SukoonMorningChannelProfileV38(
      todayDayIndex: todayDayIndex,
      eventCount: eventCount,
      urgentSetAsideCount: urgentSetAside,
      islandEventCount: islandEvents,
      voiceEventCount: voiceEvents,
      islandEvidencePermille: islandEvidence,
      voiceEvidencePermille: voiceEvidence,
      islandScorePermille: islandScore,
      voiceScorePermille: voiceScore,
      preferredChannel: preferred,
      refusedLowData: refused,
      confidencePermille: confidence,
      contributions: List<SukoonMorningChannelContributionV38>.unmodifiable(
        contributions,
      ),
      explanationAr:
          'اتعلم من ${_arabicDigits(eventCount)} حدث صباحي '
          '(${_arabicDigits(islandEvents)} جزيرة و'
          '${_arabicDigits(voiceEvents)} صوت)'
          '${urgentSetAside > 0 ? ' واتحط على جنب ${_arabicDigits(urgentSetAside)} حدث عاجل ما اتعلمش منه — فتح الطوارئ ما بيقولش حاجة عن قناة الصبح المفضلة' : ''}. '
          'كل حدث وزنه بيضعف بنص عمر ١٤ يوم (النهاردة ١٠٠٠‰، '
          'من أسبوعين ≈٥٠٠‰، من شهر ≈٢٥٠‰)، فالأدلة الفعالة '
          'جزيرة ${_arabicDigits(islandEvidence)}‰ وصوت '
          '${_arabicDigits(voiceEvidence)}‰، والنقط جزيرة '
          '${_scoreLabel(islandScore)} وصوت '
          '${_scoreLabel(voiceScore)}. $decisionAr '
          'الثقة ${_percentLabel(confidence)} — رقم ملخص '
          'لأدلة وفرق، مش احتمال ولا معرفة بالمستخدم. '
          'وساعات الهدوء بره التعلم: جواها جزيرة بس دايمًا، '
          'والعاجل الاتنين فورًا دايمًا.',
    );
  }
}

// ===========================================================================
// 2) Live karaoke role switching on a v37 distribution
// ===========================================================================

/// Kinds of live-session log entries. Refusals and automatic
/// reassignments are entries too — a live log with gaps is not
/// a log.
enum SukoonLiveSwitchKindV38 {
  roleSwitch,
  singerUnavailable,
  singerAvailable,
  autoReassign,
  refused,
}

extension SukoonLiveSwitchKindV38X on SukoonLiveSwitchKindV38 {
  String get labelAr => switch (this) {
    SukoonLiveSwitchKindV38.roleSwitch => 'تبديل دور حي',
    SukoonLiveSwitchKindV38.singerUnavailable => 'مغني بقى غير متاح',
    SukoonLiveSwitchKindV38.singerAvailable => 'مغني رجع متاح',
    SukoonLiveSwitchKindV38.autoReassign => 'إعادة إسناد تلقائية',
    SukoonLiveSwitchKindV38.refused => 'طلب مرفوض',
  };
}

/// One append-only live-session log entry.
class SukoonLiveSwitchLogEntryV38 {
  const SukoonLiveSwitchLogEntryV38({
    required this.sequence,
    required this.kind,
    required this.singerId,
    required this.fromRole,
    required this.toRole,
    required this.requestedAtMs,
    required this.effectiveLineIndex,
    required this.effectiveAtMs,
    required this.deferredToBoundary,
    required this.midLineDeclared,
    required this.affectedLineIndexes,
    required this.explanationAr,
  });

  /// 1-based, gapless, in append order.
  final int sequence;
  final SukoonLiveSwitchKindV38 kind;
  final String singerId;
  final SukoonKaraokeRoleV37? fromRole;
  final SukoonKaraokeRoleV37? toRole;
  final int requestedAtMs;

  /// Line the change takes effect from; null when refused.
  final int? effectiveLineIndex;
  final int? effectiveAtMs;

  /// True when the request landed mid-line (or in a gap) and
  /// waited for the next line boundary.
  final bool deferredToBoundary;

  /// True only when the host declared mid-line switching at
  /// session creation AND this change split a line.
  final bool midLineDeclared;

  /// Lines whose assignment this entry changed (auto-reassign
  /// entries list every reassigned line).
  final List<int> affectedLineIndexes;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'sequence': sequence,
    'kind': kind.name,
    'singerId': singerId,
    'fromRole': fromRole?.name,
    'toRole': toRole?.name,
    'requestedAtMs': requestedAtMs,
    'effectiveLineIndex': effectiveLineIndex,
    'effectiveAtMs': effectiveAtMs,
    'deferredToBoundary': deferredToBoundary,
    'midLineDeclared': midLineDeclared,
    'affectedLineIndexes': affectedLineIndexes,
    'explanationAr': explanationAr,
  };
}

/// Result of one live switch / availability request.
class SukoonLiveSwitchResultV38 {
  const SukoonLiveSwitchResultV38({
    required this.success,
    required this.singerId,
    required this.toRole,
    required this.requestedAtMs,
    required this.effectiveLineIndex,
    required this.effectiveAtMs,
    required this.deferredToBoundary,
    required this.midLineDeclared,
    required this.replacementSingerIds,
    required this.explanationAr,
  });

  final bool success;
  final String singerId;
  final SukoonKaraokeRoleV37? toRole;
  final int requestedAtMs;
  final int? effectiveLineIndex;
  final int? effectiveAtMs;
  final bool deferredToBoundary;
  final bool midLineDeclared;

  /// Singers auto-reassigned into vacated lead/harmony lines
  /// by this request, sorted by id. Empty when none were.
  final List<String> replacementSingerIds;
  final String explanationAr;

  String get summaryAr => success
      ? '«$singerId» ${toRole == null ? '' : 'بقى ${toRole!.labelAr} '}'
            'من السطر ${_arabicDigits((effectiveLineIndex ?? 0) + 1)} '
            '(${_secondsFixed(effectiveAtMs ?? 0)} ثانية)'
            '${deferredToBoundary ? ' — استنى حد السطر' : ''}'
            '${midLineDeclared ? ' — تبديل جوه السطر معلن' : ''}.'
      : 'الطلب اترفض: $explanationAr';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV38Version,
    'success': success,
    'singerId': singerId,
    'toRole': toRole?.name,
    'requestedAtMs': requestedAtMs,
    'effectiveLineIndex': effectiveLineIndex,
    'effectiveAtMs': effectiveAtMs,
    'deferredToBoundary': deferredToBoundary,
    'midLineDeclared': midLineDeclared,
    'replacementSingerIds': replacementSingerIds,
    'explanationAr': explanationAr,
  };
}

/// One singer's role segment on one line, for DAW role tracks.
/// [timingMeasured] is true only when the timing came from the
/// singer's own measured v36 alignment words; line-span
/// fallbacks and host-declared switch splits are estimates and
/// say so in [timingSourceAr].
class SukoonRoleSegmentV38 {
  const SukoonRoleSegmentV38({
    required this.singerId,
    required this.role,
    required this.lineIndex,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.timingMeasured,
    required this.timingSourceAr,
  });

  final String singerId;
  final SukoonKaraokeRoleV37 role;
  final int lineIndex;
  final int startMs;
  final int endMs;
  final String text;
  final bool timingMeasured;
  final String timingSourceAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'role': role.name,
    'lineIndex': lineIndex,
    'startMs': startMs,
    'endMs': endMs,
    'startSeconds': _secondsFixed(startMs),
    'endSeconds': _secondsFixed(endMs),
    'text': text,
    'timingMeasured': timingMeasured,
    'timingSourceAr': timingSourceAr,
  };
}

class _RoleOverrideV38 {
  const _RoleOverrideV38({
    required this.singerId,
    required this.role,
    required this.effectiveOrder,
    required this.sequence,
  });

  final String singerId;
  final SukoonKaraokeRoleV37 role;
  final int effectiveOrder;
  final int sequence;
}

class _AvailabilityChangeV38 {
  const _AvailabilityChangeV38({
    required this.singerId,
    required this.available,
    required this.effectiveOrder,
  });

  final String singerId;
  final bool available;
  final int effectiveOrder;
}

class _LineSplitV38 {
  const _LineSplitV38({required this.atMs, required this.rolesBefore});

  final int atMs;
  final Map<String, SukoonKaraokeRoleV37> rolesBefore;
}

/// A live karaoke session over a v37 group distribution.
///
/// Stated rules (inspectable, integer milliseconds): a role
/// switch (lead / harmony / rest) or availability change
/// requested at a host millisecond takes effect at the next
/// line boundary — a request exactly on a boundary applies to
/// that line, a request in a gap applies to the next line, and
/// a request mid-line waits for the following line, declared
/// as deferred. Mid-line switching happens only when the host
/// declared [allowMidLineSwitch] at creation; then the split
/// point is logged and the DAW segments split there, labelled
/// host-declared, never measured. A switch persists from its
/// effective line to the end of the song until switched again
/// (the latest switch per singer wins; the latest lead switch
/// holds the lead). Lines not forced by a switch keep their
/// v37 roles; a lead/harmony slot vacated by unavailability,
/// a rest switch, or a conflict is auto-reassigned by least
/// load (words, then milliseconds, then longest since, then
/// roster order — the v37 rotation), line by line, so
/// replacements rotate fairly instead of dumping the rest of
/// the song on one singer. Every request, refusal and
/// reassignment appends to [switchLog]. Requests must arrive
/// in non-decreasing time; out-of-order requests refuse.
/// Nothing here plays, records or mixes audio — hosts do.
class SukoonLiveKaraokeSessionV38 {
  SukoonLiveKaraokeSessionV38({
    required this.distribution,
    this.allowMidLineSwitch = false,
  }) : _assignments = List<SukoonGroupLineAssignmentV37>.of(
         distribution.assignments,
       ) {
    if (distribution.assignments.isEmpty || distribution.singers.isEmpty) {
      throw ArgumentError(
        'جلسة حية محتاجة توزيع v37 فيه سطور ومغنيين — توزيع '
        'فاضي مفيش حاجة تتبدل فيه.',
      );
    }
  }

  /// The v37 distribution the session started from. Its
  /// assignments are the base every recompute falls back to.
  final SukoonGroupKaraokeDistributionV37 distribution;

  /// Host-declared at creation: may a switch split a line?
  /// Default false — switches wait for line boundaries.
  final bool allowMidLineSwitch;

  List<SukoonGroupLineAssignmentV37> _assignments;
  final List<_RoleOverrideV38> _overrides = <_RoleOverrideV38>[];
  final List<_AvailabilityChangeV38> _availability = <_AvailabilityChangeV38>[];
  final Map<int, List<_LineSplitV38>> _splits = <int, List<_LineSplitV38>>{};
  final List<SukoonLiveSwitchLogEntryV38> _log =
      <SukoonLiveSwitchLogEntryV38>[];
  int _lastRequestAtMs = -1;
  int _overrideSequence = 0;

  String get titleAr => distribution.titleAr;
  List<SukoonGroupSingerV37> get singers => distribution.singers;

  /// Current assignments in song order, switches applied.
  List<SukoonGroupLineAssignmentV37> get assignments =>
      List<SukoonGroupLineAssignmentV37>.unmodifiable(_assignments);

  List<SukoonLiveSwitchLogEntryV38> get switchLog =>
      List<SukoonLiveSwitchLogEntryV38>.unmodifiable(_log);

  int get switchCount => _log
      .where(
        (SukoonLiveSwitchLogEntryV38 e) =>
            e.kind == SukoonLiveSwitchKindV38.roleSwitch,
      )
      .length;

  int get autoReassignCount => _log
      .where(
        (SukoonLiveSwitchLogEntryV38 e) =>
            e.kind == SukoonLiveSwitchKindV38.autoReassign,
      )
      .length;

  bool _isSinger(String singerId) =>
      singers.any((SukoonGroupSingerV37 s) => s.singerId == singerId);

  String _labelOf(String singerId) => singers
      .firstWhere(
        (SukoonGroupSingerV37 s) => s.singerId == singerId,
        orElse: () =>
            SukoonGroupSingerV37(singerId: singerId, labelAr: singerId),
      )
      .labelAr;

  bool _availableAt(String singerId, int order) {
    bool available = singers
        .firstWhere((SukoonGroupSingerV37 s) => s.singerId == singerId)
        .available;
    for (final _AvailabilityChangeV38 change in _availability) {
      if (change.singerId == singerId && change.effectiveOrder <= order) {
        available = change.available;
      }
    }
    return available;
  }

  /// Singers unavailable from the last line's point of view,
  /// for the summary. (Availability is per-line in the log.)
  List<String> get currentlyUnavailableSingerIds => <String>[
    for (final SukoonGroupSingerV37 s in singers)
      if (!_availableAt(s.singerId, _assignments.length - 1)) s.singerId,
  ];

  /// Song-order index of the line containing [atMs], or null
  /// before the first line, in a gap, or after the last line.
  int? lineOrderAtMs(int atMs) {
    for (int o = 0; o < _assignments.length; o++) {
      final SukoonGroupLineInputV37 line = _assignments[o].line;
      if (atMs >= line.startMs && atMs < line.endMs) return o;
    }
    return null;
  }

  SukoonKaraokeRoleV37 roleOfAtOrder(String singerId, int order) =>
      _assignments[order].roleOf(singerId);

  /// Fairness ledger over the CURRENT assignments (switches
  /// included), roster order, same shape as v37 loads.
  List<SukoonSingerRoleLoadV37> get loads {
    final Map<String, int> leadWords = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> leadMs = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    for (final SukoonGroupLineAssignmentV37 a in _assignments) {
      leadWords[a.leadSingerId] =
          leadWords[a.leadSingerId]! + a.line.words.length;
      leadMs[a.leadSingerId] =
          leadMs[a.leadSingerId]! + (a.line.endMs - a.line.startMs);
    }
    final int totalLeadWords = leadWords.values.fold(
      0,
      (int sum, int v) => sum + v,
    );
    return <SukoonSingerRoleLoadV37>[
      for (final SukoonGroupSingerV37 singer in singers)
        () {
          int leadLines = 0;
          int harmonyLines = 0;
          int unisonLines = 0;
          int restLines = 0;
          for (final SukoonGroupLineAssignmentV37 a in _assignments) {
            switch (a.roleOf(singer.singerId)) {
              case SukoonKaraokeRoleV37.lead:
                leadLines++;
              case SukoonKaraokeRoleV37.harmony:
                harmonyLines++;
              case SukoonKaraokeRoleV37.unison:
                unisonLines++;
              case SukoonKaraokeRoleV37.rest:
                restLines++;
            }
          }
          final int share = totalLeadWords == 0
              ? 0
              : leadWords[singer.singerId]! * 1000 ~/ totalLeadWords;
          final SukoonSingerAlignmentReportV36? report = distribution.alignment
              .singerById(singer.singerId);
          final bool availableNow = _availableAt(
            singer.singerId,
            _assignments.length - 1,
          );
          return SukoonSingerRoleLoadV37(
            singerId: singer.singerId,
            labelAr: singer.labelAr,
            available: availableNow,
            leadLines: leadLines,
            harmonyLines: harmonyLines,
            unisonLines: unisonLines,
            restLines: restLines,
            leadWords: leadWords[singer.singerId]!,
            leadMs: leadMs[singer.singerId]!,
            leadSharePermille: share,
            alignmentConfidencePermille: report?.confidencePermille,
            explanationAr:
                '${singer.labelAr} في الجلسة الحية: قاد '
                '${_arabicDigits(leadLines)} سطر '
                '(${_percentLabel(share)} من كلمات القيادة)، '
                'هارموني ${_arabicDigits(harmonyLines)}، جماعي '
                '${_arabicDigits(unisonLines)}، راحة '
                '${_arabicDigits(restLines)}'
                '${availableNow ? '' : '، وغير متاح حاليًا فما بياخدش أدوار جديدة'}.',
          );
        }(),
    ];
  }

  int get leadShareSpreadPermille {
    final List<SukoonSingerRoleLoadV37> available = loads
        .where((SukoonSingerRoleLoadV37 l) => l.available)
        .toList();
    if (available.length < 2) return 0;
    int lo = available.first.leadSharePermille;
    int hi = lo;
    for (final SukoonSingerRoleLoadV37 l in available) {
      if (l.leadSharePermille < lo) lo = l.leadSharePermille;
      if (l.leadSharePermille > hi) hi = l.leadSharePermille;
    }
    return hi - lo;
  }

  String get summaryAr =>
      'جلسة كاريوكي حية «$titleAr»: '
      '${_arabicDigits(_assignments.length)} سطر، '
      '${_arabicDigits(switchCount)} تبديل دور، '
      '${_arabicDigits(autoReassignCount)} إعادة إسناد تلقائية، '
      'فرق حصص القيادة ${_percentLabel(leadShareSpreadPermille)}'
      '${allowMidLineSwitch ? '، والتبديل جوه السطر معلن من المضيف' : '، والتبديل عند حدود السطور بس'}.';

  List<String> get copyLines => <String>[
    'كاريوكي حي — تبديل أدوار أثناء الغنا',
    summaryAr,
    for (final SukoonSingerRoleLoadV37 load in loads) load.explanationAr,
    'مسارات الأدوار للتصدير علامات بس، من غير صوت، والتوقيت '
        'التقديري معلن تقديري.',
  ];

  // --- request plumbing ----------------------------------------------------

  ({int order, int effectiveAtMs, bool deferred, bool midLine})?
  _resolveEffective(int atMs) {
    for (int o = 0; o < _assignments.length; o++) {
      final SukoonGroupLineInputV37 line = _assignments[o].line;
      if (atMs < line.startMs) {
        return (
          order: o,
          effectiveAtMs: line.startMs,
          deferred: true,
          midLine: false,
        );
      }
      if (atMs == line.startMs) {
        return (order: o, effectiveAtMs: atMs, deferred: false, midLine: false);
      }
      if (atMs < line.endMs) {
        if (allowMidLineSwitch) {
          return (
            order: o,
            effectiveAtMs: atMs,
            deferred: false,
            midLine: true,
          );
        }
        if (o + 1 < _assignments.length) {
          return (
            order: o + 1,
            effectiveAtMs: _assignments[o + 1].line.startMs,
            deferred: true,
            midLine: false,
          );
        }
        return null;
      }
    }
    return null;
  }

  void _appendLog({
    required SukoonLiveSwitchKindV38 kind,
    required String singerId,
    required SukoonKaraokeRoleV37? fromRole,
    required SukoonKaraokeRoleV37? toRole,
    required int requestedAtMs,
    required int? effectiveLineIndex,
    required int? effectiveAtMs,
    required bool deferredToBoundary,
    required bool midLineDeclared,
    required List<int> affectedLineIndexes,
    required String explanationAr,
  }) {
    _log.add(
      SukoonLiveSwitchLogEntryV38(
        sequence: _log.length + 1,
        kind: kind,
        singerId: singerId,
        fromRole: fromRole,
        toRole: toRole,
        requestedAtMs: requestedAtMs,
        effectiveLineIndex: effectiveLineIndex,
        effectiveAtMs: effectiveAtMs,
        deferredToBoundary: deferredToBoundary,
        midLineDeclared: midLineDeclared,
        affectedLineIndexes: List<int>.unmodifiable(affectedLineIndexes),
        explanationAr: explanationAr,
      ),
    );
  }

  SukoonLiveSwitchResultV38 _refuse({
    required String singerId,
    required SukoonKaraokeRoleV37? toRole,
    required int atMs,
    required String explanationAr,
  }) {
    _appendLog(
      kind: SukoonLiveSwitchKindV38.refused,
      singerId: singerId,
      fromRole: null,
      toRole: toRole,
      requestedAtMs: atMs,
      effectiveLineIndex: null,
      effectiveAtMs: null,
      deferredToBoundary: false,
      midLineDeclared: false,
      affectedLineIndexes: const <int>[],
      explanationAr: explanationAr,
    );
    return SukoonLiveSwitchResultV38(
      success: false,
      singerId: singerId,
      toRole: toRole,
      requestedAtMs: atMs,
      effectiveLineIndex: null,
      effectiveAtMs: null,
      deferredToBoundary: false,
      midLineDeclared: false,
      replacementSingerIds: const <String>[],
      explanationAr: explanationAr,
    );
  }

  /// Would applying [extraRestSingerId] / [extraUnavailableSingerId]
  /// from [fromOrder] leave some later line with nobody able to
  /// sing it? Checked before anything is applied.
  bool _wouldStrandALine({
    required int fromOrder,
    String? extraRestSingerId,
    String? extraUnavailableSingerId,
  }) {
    for (int o = fromOrder; o < _assignments.length; o++) {
      final Map<String, _RoleOverrideV38> latest = <String, _RoleOverrideV38>{};
      for (final _RoleOverrideV38 override in _overrides) {
        if (override.effectiveOrder <= o) {
          latest[override.singerId] = override;
        }
      }
      bool someone = false;
      for (final SukoonGroupSingerV37 s in singers) {
        if (s.singerId == extraUnavailableSingerId) continue;
        if (!_availableAt(s.singerId, o)) continue;
        if (s.singerId == extraRestSingerId) continue;
        if (latest[s.singerId]?.role == SukoonKaraokeRoleV37.rest) continue;
        someone = true;
        break;
      }
      if (!someone) return true;
    }
    return false;
  }

  /// Recompute assignments from [fromOrder] to the end under
  /// current overrides/availability, logging auto-reassignments
  /// that actually changed a line versus the previous state.
  /// Returns replacement singer ids, sorted.
  List<String> _recomputeFrom(int fromOrder, {required int requestedAtMs}) {
    final List<SukoonGroupLineAssignmentV37> before =
        List<SukoonGroupLineAssignmentV37>.of(_assignments);
    final Map<String, int> rosterOrder = <String, int>{
      for (int i = 0; i < singers.length; i++) singers[i].singerId: i,
    };
    final Map<String, int> leadWords = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> leadMs = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> harmonyWords = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> harmonyMs = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: 0,
    };
    final Map<String, int> lastLeadOrder = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: -1,
    };
    final Map<String, int> lastHarmonyOrder = <String, int>{
      for (final SukoonGroupSingerV37 s in singers) s.singerId: -1,
    };
    for (int o = 0; o < fromOrder; o++) {
      final SukoonGroupLineAssignmentV37 a = _assignments[o];
      leadWords[a.leadSingerId] =
          leadWords[a.leadSingerId]! + a.line.words.length;
      leadMs[a.leadSingerId] =
          leadMs[a.leadSingerId]! + (a.line.endMs - a.line.startMs);
      lastLeadOrder[a.leadSingerId] = o;
      final String? harmony = a.harmonySingerId;
      if (harmony != null) {
        harmonyWords[harmony] = harmonyWords[harmony]! + a.line.words.length;
        harmonyMs[harmony] =
            harmonyMs[harmony]! + (a.line.endMs - a.line.startMs);
        lastHarmonyOrder[harmony] = o;
      }
    }

    int compareLoad(
      String a,
      String b,
      Map<String, int> words,
      Map<String, int> ms,
      Map<String, int> lastOrder,
    ) {
      final int byWords = words[a]!.compareTo(words[b]!);
      if (byWords != 0) return byWords;
      final int byMs = ms[a]!.compareTo(ms[b]!);
      if (byMs != 0) return byMs;
      final int byRecency = lastOrder[a]!.compareTo(lastOrder[b]!);
      if (byRecency != 0) return byRecency;
      return rosterOrder[a]!.compareTo(rosterOrder[b]!);
    }

    // (role, fromSinger, toSinger) -> changed line indexes.
    final Map<String, List<int>> autoChanges = <String, List<int>>{};
    final Map<String, ({SukoonKaraokeRoleV37 role, String from, String to})>
    autoMeta =
        <String, ({SukoonKaraokeRoleV37 role, String from, String to})>{};
    void noteAuto(
      SukoonKaraokeRoleV37 role,
      String from,
      String to,
      int lineIndex,
      bool changedVersusBefore,
    ) {
      if (!changedVersusBefore || from == to) return;
      final String key = '${role.name}|$from|$to';
      autoChanges.putIfAbsent(key, () => <int>[]).add(lineIndex);
      autoMeta[key] = (role: role, from: from, to: to);
    }

    for (int o = fromOrder; o < _assignments.length; o++) {
      final SukoonGroupLineAssignmentV37 base = distribution.assignments[o];
      final SukoonGroupLineInputV37 line = base.line;
      final Map<String, _RoleOverrideV38> latest = <String, _RoleOverrideV38>{};
      for (final _RoleOverrideV38 override in _overrides) {
        if (override.effectiveOrder <= o) {
          latest[override.singerId] = override;
        }
      }
      _RoleOverrideV38? latestOfRole(SukoonKaraokeRoleV37 role) {
        _RoleOverrideV38? best;
        for (final _RoleOverrideV38 override in latest.values) {
          if (override.role == role &&
              (best == null || override.sequence > best.sequence)) {
            best = override;
          }
        }
        return best;
      }

      bool isCandidate(String singerId) =>
          _availableAt(singerId, o) &&
          latest[singerId]?.role != SukoonKaraokeRoleV37.rest;
      final List<String> candidates = <String>[
        for (final SukoonGroupSingerV37 s in singers)
          if (isCandidate(s.singerId)) s.singerId,
      ];

      final _RoleOverrideV38? leadOverride = latestOfRole(
        SukoonKaraokeRoleV37.lead,
      );
      final _RoleOverrideV38? harmonyOverride = latestOfRole(
        SukoonKaraokeRoleV37.harmony,
      );

      String leadId;
      String leadWhyAr;
      if (leadOverride != null && isCandidate(leadOverride.singerId)) {
        leadId = leadOverride.singerId;
        leadWhyAr = 'بتبديل حي معلن';
      } else if (leadOverride == null && isCandidate(base.leadSingerId)) {
        leadId = base.leadSingerId;
        leadWhyAr = 'زي توزيع v37';
      } else {
        final List<String> sorted = List<String>.of(candidates)
          ..sort(
            (String a, String b) =>
                compareLoad(a, b, leadWords, leadMs, lastLeadOrder),
          );
        leadId = sorted.first;
        leadWhyAr = 'إعادة إسناد تلقائية لأقل حمل قيادة';
        noteAuto(
          SukoonKaraokeRoleV37.lead,
          leadOverride?.singerId ?? base.leadSingerId,
          leadId,
          line.lineIndex,
          before[o].leadSingerId != leadId,
        );
      }
      leadWords[leadId] = leadWords[leadId]! + line.words.length;
      leadMs[leadId] = leadMs[leadId]! + (line.endMs - line.startMs);
      lastLeadOrder[leadId] = o;

      String? harmonyId;
      String harmonyWhyAr;
      final bool harmonyWanted =
          harmonyOverride != null || base.harmonySingerId != null;
      if (!harmonyWanted) {
        harmonyWhyAr = line.kind.isUnison
            ? 'كورس جماعي من غير هارموني منفصل'
            : 'مفيش هارموني في السطر ده';
      } else if (harmonyOverride != null &&
          harmonyOverride.singerId != leadId &&
          isCandidate(harmonyOverride.singerId)) {
        harmonyId = harmonyOverride.singerId;
        harmonyWhyAr = 'الهارموني بتبديل حي معلن';
      } else if (harmonyOverride == null &&
          base.harmonySingerId != null &&
          base.harmonySingerId != leadId &&
          isCandidate(base.harmonySingerId!)) {
        harmonyId = base.harmonySingerId;
        harmonyWhyAr = 'الهارموني زي توزيع v37';
      } else {
        final List<String> pool = candidates
            .where((String id) => id != leadId)
            .toList();
        if (pool.isEmpty) {
          harmonyWhyAr = 'مفيش مغني تاني متاح للهارموني فالسطر من غيره';
        } else {
          pool.sort(
            (String a, String b) =>
                compareLoad(a, b, harmonyWords, harmonyMs, lastHarmonyOrder),
          );
          harmonyId = pool.first;
          harmonyWhyAr = 'الهارموني إعادة إسناد تلقائية لأقل حمل';
          noteAuto(
            SukoonKaraokeRoleV37.harmony,
            harmonyOverride?.singerId ?? base.harmonySingerId ?? leadId,
            harmonyId,
            line.lineIndex,
            before[o].harmonySingerId != harmonyId,
          );
        }
      }
      if (harmonyId != null) {
        harmonyWords[harmonyId] = harmonyWords[harmonyId]! + line.words.length;
        harmonyMs[harmonyId] =
            harmonyMs[harmonyId]! + (line.endMs - line.startMs);
        lastHarmonyOrder[harmonyId] = o;
      }

      final Map<String, SukoonKaraokeRoleV37> roles =
          <String, SukoonKaraokeRoleV37>{
            for (final SukoonGroupSingerV37 s in singers)
              s.singerId: !isCandidate(s.singerId)
                  ? SukoonKaraokeRoleV37.rest
                  : s.singerId == leadId
                  ? SukoonKaraokeRoleV37.lead
                  : s.singerId == harmonyId
                  ? SukoonKaraokeRoleV37.harmony
                  : line.kind.isUnison
                  ? SukoonKaraokeRoleV37.unison
                  : SukoonKaraokeRoleV37.rest,
          };
      _assignments[o] = SukoonGroupLineAssignmentV37(
        line: line,
        leadSingerId: leadId,
        harmonySingerId: harmonyId,
        rolesBySingerId: Map<String, SukoonKaraokeRoleV37>.unmodifiable(roles),
        explanationAr:
            'السطر ${_arabicDigits(line.lineIndex + 1)} '
            '(${line.kind.labelAr}) في الجلسة الحية: القائد '
            '${_labelOf(leadId)} $leadWhyAr، و$harmonyWhyAr'
            '${harmonyId == null ? '' : ' (${_labelOf(harmonyId)})'}.',
      );
    }

    final Set<String> replacements = <String>{};
    final List<String> keys = autoChanges.keys.toList()..sort();
    for (final String key in keys) {
      final ({SukoonKaraokeRoleV37 role, String from, String to}) meta =
          autoMeta[key]!;
      final List<int> lines = autoChanges[key]!..sort();
      replacements.add(meta.to);
      _appendLog(
        kind: SukoonLiveSwitchKindV38.autoReassign,
        singerId: meta.to,
        fromRole: meta.role,
        toRole: meta.role,
        requestedAtMs: requestedAtMs,
        effectiveLineIndex: lines.first,
        effectiveAtMs: _assignments
            .firstWhere(
              (SukoonGroupLineAssignmentV37 a) =>
                  a.line.lineIndex == lines.first,
            )
            .line
            .startMs,
        deferredToBoundary: false,
        midLineDeclared: false,
        affectedLineIndexes: lines,
        explanationAr:
            'دور ${meta.role.labelAr} في '
            '${_arabicDigits(lines.length)} سطر '
            '(${lines.map((int i) => _arabicDigits(i + 1)).join('، ')}) '
            'راح من ${_labelOf(meta.from)} لـ${_labelOf(meta.to)} '
            'بإعادة إسناد تلقائية: أقل حمل ${meta.role.labelAr} '
            'الأول (كلمات، بعدين مللي ثانية، بعدين الأقدم، بعدين '
            'ترتيب القائمة) — نفس تناوب v37 العادل، ومعلن في '
            'السجل مش صامت.',
      );
    }
    return replacements.toList()..sort();
  }

  void _captureSplit(int order, int atMs) {
    _splits
        .putIfAbsent(order, () => <_LineSplitV38>[])
        .add(
          _LineSplitV38(
            atMs: atMs,
            rolesBefore: Map<String, SukoonKaraokeRoleV37>.of(
              _assignments[order].rolesBySingerId,
            ),
          ),
        );
  }

  ({int order, int effectiveAtMs, bool deferred, bool midLine})? _gateRequest(
    int atMs,
  ) {
    if (atMs < 0) return null;
    if (atMs < _lastRequestAtMs) return null;
    _lastRequestAtMs = atMs;
    return _resolveEffective(atMs);
  }

  String _gateRefusalAr(int atMs) {
    if (atMs < 0) {
      return 'وقت الطلب بالسالب (${_arabicDigits(atMs)} مللي '
          'ثانية) — ساعة المضيف لازم تمشي لقدام من صفر.';
    }
    if (atMs < _lastRequestAtMs) {
      return 'الطلب وصل بوقت ${_arabicDigits(atMs)} مللي ثانية '
          'بعد طلب عند ${_arabicDigits(_lastRequestAtMs)} — '
          'الطلبات الحية لازم توصل بترتيب الوقت، والطلب المتأخر '
          'اترفض واتسجل بدل ما يعيد كتابة اللي فات.';
    }
    return 'مفيش حد سطر جاي يتنفذ عنده الطلب: الطلب عند '
        '${_arabicDigits(atMs)} مللي ثانية '
        '${allowMidLineSwitch ? 'بعد نهاية الأغنية' : 'جوه آخر سطر أو بعده، والتبديل عند حدود السطور بس في الجلسة دي'} '
        '— اترفض واتسجل، والأدوار زي ما هي.';
  }

  /// Switch [singerId] to [toRole] (lead / harmony / rest)
  /// from the next line boundary at/after [atMs], persisting
  /// to the end of the song until switched again. Refusals are
  /// results, not exceptions, and are logged.
  SukoonLiveSwitchResultV38 switchRole({
    required String singerId,
    required SukoonKaraokeRoleV37 toRole,
    required int atMs,
  }) {
    final ({int order, int effectiveAtMs, bool deferred, bool midLine})?
    effective = _gateRequest(atMs);
    if (effective == null) {
      return _refuse(
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        explanationAr: _gateRefusalAr(atMs),
      );
    }
    if (!_isSinger(singerId)) {
      return _refuse(
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        explanationAr:
            'المغني «$singerId» مش في قائمة المجموعة — مفيش دور '
            'يتبدل لحد مش موجود، والطلب اتسجل مرفوض.',
      );
    }
    if (toRole == SukoonKaraokeRoleV37.unison) {
      return _refuse(
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        explanationAr:
            'الغنا الجماعي صفة سطور الكورس، مش دور يتبدل ليه '
            'مغني لوحده — بدّل لقائد أو هارموني أو راحة.',
      );
    }
    final int order = effective.order;
    if (!_availableAt(singerId, order) && toRole != SukoonKaraokeRoleV37.rest) {
      return _refuse(
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        explanationAr:
            '${_labelOf(singerId)} غير متاح من السطر '
            '${_arabicDigits(_assignments[order].line.lineIndex + 1)} '
            'فما ياخدش دور ${toRole.labelAr} — علّمه متاح الأول '
            'لو رجع، والطلب اتسجل مرفوض.',
      );
    }
    _RoleOverrideV38? currentOverride;
    for (final _RoleOverrideV38 override in _overrides) {
      if (override.singerId == singerId) currentOverride = override;
    }
    final bool alreadyEverywhere = _assignments
        .skip(order)
        .every(
          (SukoonGroupLineAssignmentV37 a) => a.roleOf(singerId) == toRole,
        );
    if (currentOverride?.role == toRole || alreadyEverywhere) {
      return _refuse(
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        explanationAr:
            '${_labelOf(singerId)} أصلًا ${toRole.labelAr} في '
            'السطور اللي جاية — تبديل من غير تغيير اترفض واتسجل '
            'بدل ما يتظاهر إنه قرار جديد.',
      );
    }
    if (toRole == SukoonKaraokeRoleV37.rest &&
        _wouldStrandALine(fromOrder: order, extraRestSingerId: singerId)) {
      return _refuse(
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        explanationAr:
            'راحة ${_labelOf(singerId)} هتسيب سطر جاي من غير '
            'أي مغني متاح يغنيه — الطلب اترفض كله واتسجل، '
            'والأدوار زي ما هي. حد لازم يغني.',
      );
    }

    final SukoonKaraokeRoleV37 fromRole = _assignments[order].roleOf(singerId);
    if (effective.midLine) _captureSplit(order, atMs);
    _overrides.add(
      _RoleOverrideV38(
        singerId: singerId,
        role: toRole,
        effectiveOrder: order,
        sequence: ++_overrideSequence,
      ),
    );
    final int logMark = _log.length;
    final List<String> replacements = _recomputeFrom(
      order,
      requestedAtMs: atMs,
    );
    final List<int> affected = <int>[
      for (int o = order; o < _assignments.length; o++)
        _assignments[o].line.lineIndex,
    ];
    final String explanationAr =
        '${_labelOf(singerId)} بقى ${toRole.labelAr} من السطر '
        '${_arabicDigits(_assignments[order].line.lineIndex + 1)} '
        '(${_secondsFixed(effective.effectiveAtMs)} ثانية) لآخر '
        'الأغنية أو لتبديل تاني'
        '${effective.deferred
            ? ' — الطلب وصل عند ${_secondsFixed(atMs)} ثانية واستنى حد السطر، ما قطعش سطر شغال'
            : effective.midLine
            ? ' — تبديل جوه السطر عند ${_secondsFixed(atMs)} ثانية، معلن من المضيف من أول الجلسة ومتسجل كنقطة قطع'
            : ' — الطلب وصل على حد السطر بالظبط'}'
        '${replacements.isEmpty ? '' : '. الأدوار اللي فضيت راحت بإعادة إسناد لأقل حمل لـ${replacements.map(_labelOf).join(' و')} ومتسجلة لوحدها'}.';
    _log.insert(
      logMark,
      SukoonLiveSwitchLogEntryV38(
        sequence: 0,
        kind: SukoonLiveSwitchKindV38.roleSwitch,
        singerId: singerId,
        fromRole: fromRole,
        toRole: toRole,
        requestedAtMs: atMs,
        effectiveLineIndex: _assignments[order].line.lineIndex,
        effectiveAtMs: effective.effectiveAtMs,
        deferredToBoundary: effective.deferred,
        midLineDeclared: effective.midLine,
        affectedLineIndexes: List<int>.unmodifiable(affected),
        explanationAr: explanationAr,
      ),
    );
    _renumberLog();
    return SukoonLiveSwitchResultV38(
      success: true,
      singerId: singerId,
      toRole: toRole,
      requestedAtMs: atMs,
      effectiveLineIndex: _assignments[order].line.lineIndex,
      effectiveAtMs: effective.effectiveAtMs,
      deferredToBoundary: effective.deferred,
      midLineDeclared: effective.midLine,
      replacementSingerIds: replacements,
      explanationAr: explanationAr,
    );
  }

  void _renumberLog() {
    for (int i = 0; i < _log.length; i++) {
      final SukoonLiveSwitchLogEntryV38 e = _log[i];
      if (e.sequence != i + 1) {
        _log[i] = SukoonLiveSwitchLogEntryV38(
          sequence: i + 1,
          kind: e.kind,
          singerId: e.singerId,
          fromRole: e.fromRole,
          toRole: e.toRole,
          requestedAtMs: e.requestedAtMs,
          effectiveLineIndex: e.effectiveLineIndex,
          effectiveAtMs: e.effectiveAtMs,
          deferredToBoundary: e.deferredToBoundary,
          midLineDeclared: e.midLineDeclared,
          affectedLineIndexes: e.affectedLineIndexes,
          explanationAr: e.explanationAr,
        );
      }
    }
  }

  /// Mark a singer unavailable from the next line boundary:
  /// they rest from there and their lead/harmony lines are
  /// auto-reassigned least-load, logged per replacement.
  SukoonLiveSwitchResultV38 markUnavailable({
    required String singerId,
    required int atMs,
  }) => _markAvailability(singerId: singerId, atMs: atMs, available: false);

  /// Mark a singer available again from the next boundary.
  /// They return to their base/override roles from there;
  /// lines already reassigned before the boundary stand.
  SukoonLiveSwitchResultV38 markAvailable({
    required String singerId,
    required int atMs,
  }) => _markAvailability(singerId: singerId, atMs: atMs, available: true);

  SukoonLiveSwitchResultV38 _markAvailability({
    required String singerId,
    required int atMs,
    required bool available,
  }) {
    final ({int order, int effectiveAtMs, bool deferred, bool midLine})?
    effective = _gateRequest(atMs);
    if (effective == null) {
      return _refuse(
        singerId: singerId,
        toRole: null,
        atMs: atMs,
        explanationAr: _gateRefusalAr(atMs),
      );
    }
    if (!_isSinger(singerId)) {
      return _refuse(
        singerId: singerId,
        toRole: null,
        atMs: atMs,
        explanationAr:
            'المغني «$singerId» مش في قائمة المجموعة — مفيش '
            'إتاحة تتعلّم لحد مش موجود، والطلب اتسجل مرفوض.',
      );
    }
    final int order = effective.order;
    if (_availableAt(singerId, order) == available) {
      return _refuse(
        singerId: singerId,
        toRole: null,
        atMs: atMs,
        explanationAr:
            '${_labelOf(singerId)} أصلًا '
            '${available ? 'متاح' : 'غير متاح'} من السطر '
            '${_arabicDigits(_assignments[order].line.lineIndex + 1)} '
            '— تعليم من غير تغيير اترفض واتسجل.',
      );
    }
    if (!available &&
        _wouldStrandALine(
          fromOrder: order,
          extraUnavailableSingerId: singerId,
        )) {
      return _refuse(
        singerId: singerId,
        toRole: null,
        atMs: atMs,
        explanationAr:
            'غياب ${_labelOf(singerId)} هيسيب سطر جاي من غير '
            'أي مغني متاح — التعليم اترفض كله واتسجل. لو فعلًا '
            'مشي، الجلسة تقف أو مغني يرجع؛ المكتبة ما بتخترعش '
            'مغني.',
      );
    }
    final SukoonKaraokeRoleV37 fromRole = _assignments[order].roleOf(singerId);
    if (effective.midLine) _captureSplit(order, atMs);
    _availability.add(
      _AvailabilityChangeV38(
        singerId: singerId,
        available: available,
        effectiveOrder: order,
      ),
    );
    final int logMark = _log.length;
    final List<String> replacements = _recomputeFrom(
      order,
      requestedAtMs: atMs,
    );
    final String explanationAr = available
        ? '${_labelOf(singerId)} رجع متاح من السطر '
              '${_arabicDigits(_assignments[order].line.lineIndex + 1)} '
              '(${_secondsFixed(effective.effectiveAtMs)} ثانية)'
              '${effective.deferred
                  ? ' — الطلب استنى حد السطر'
                  : effective.midLine
                  ? ' — رجوع جوه السطر معلن ومتسجل كنقطة قطع'
                  : ''}'
              '، ورجع لأدواره الأساسية/المبدلة من هناك؛ السطور '
              'اللي اتسندت لغيره قبل الحد ده ثابتة زي ما اتغنت.'
        : '${_labelOf(singerId)} بقى غير متاح من السطر '
              '${_arabicDigits(_assignments[order].line.lineIndex + 1)} '
              '(${_secondsFixed(effective.effectiveAtMs)} ثانية)'
              '${effective.deferred
                  ? ' — الطلب وصل جوه سطر فاستنى حده، والسطر الشغال كمّل زي ما هو'
                  : effective.midLine
                  ? ' — خروج جوه السطر معلن ومتسجل كنقطة قطع'
                  : ''}'
              '، وبيرتاح من هناك'
              '${replacements.isEmpty ? ' وما كانش شايل أدوار قيادة/هارموني جاية' : ' وأدواره راحت بإعادة إسناد لأقل حمل لـ${replacements.map(_labelOf).join(' و')}، متسجلة سطر سطر'}.';
    _log.insert(
      logMark,
      SukoonLiveSwitchLogEntryV38(
        sequence: 0,
        kind: available
            ? SukoonLiveSwitchKindV38.singerAvailable
            : SukoonLiveSwitchKindV38.singerUnavailable,
        singerId: singerId,
        fromRole: fromRole,
        toRole: available ? null : SukoonKaraokeRoleV37.rest,
        requestedAtMs: atMs,
        effectiveLineIndex: _assignments[order].line.lineIndex,
        effectiveAtMs: effective.effectiveAtMs,
        deferredToBoundary: effective.deferred,
        midLineDeclared: effective.midLine,
        affectedLineIndexes: List<int>.unmodifiable(<int>[
          for (int o = order; o < _assignments.length; o++)
            _assignments[o].line.lineIndex,
        ]),
        explanationAr: explanationAr,
      ),
    );
    _renumberLog();
    return SukoonLiveSwitchResultV38(
      success: true,
      singerId: singerId,
      toRole: available ? null : SukoonKaraokeRoleV37.rest,
      requestedAtMs: atMs,
      effectiveLineIndex: _assignments[order].line.lineIndex,
      effectiveAtMs: effective.effectiveAtMs,
      deferredToBoundary: effective.deferred,
      midLineDeclared: effective.midLine,
      replacementSingerIds: replacements,
      explanationAr: explanationAr,
    );
  }

  // --- DAW role-track exports ----------------------------------------------

  /// Role segments for every singer in song order. Rest
  /// segments only when [includeRestSegments]. Timing: the
  /// singer's own aligned words where they exist (measured
  /// only when every word was pulse-measured), else the line
  /// span labelled an estimate; declared mid-line splits cut
  /// segments at the host-stated switch millisecond, labelled.
  List<SukoonRoleSegmentV38> roleSegments({bool includeRestSegments = false}) {
    final List<SukoonRoleSegmentV38> segments = <SukoonRoleSegmentV38>[];
    for (int o = 0; o < _assignments.length; o++) {
      final SukoonGroupLineAssignmentV37 assignment = _assignments[o];
      final List<_LineSplitV38> splits = List<_LineSplitV38>.of(
        _splits[o] ?? const <_LineSplitV38>[],
      )..sort((_LineSplitV38 a, _LineSplitV38 b) => a.atMs.compareTo(b.atMs));
      for (final SukoonGroupSingerV37 singer in singers) {
        final SukoonSingerAlignmentReportV36? report = distribution.alignment
            .singerById(singer.singerId);
        final List<SukoonSingerAlignedWordV36> words = report == null
            ? <SukoonSingerAlignedWordV36>[]
            : (report.words
                  .where(
                    (SukoonSingerAlignedWordV36 w) =>
                        w.lineIndex == assignment.line.lineIndex,
                  )
                  .toList()
                ..sort(
                  (
                    SukoonSingerAlignedWordV36 a,
                    SukoonSingerAlignedWordV36 b,
                  ) => a.wordIndex.compareTo(b.wordIndex),
                ));
        final int cueStart = words.isEmpty
            ? assignment.line.startMs
            : words.first.startMs;
        final int cueEnd = words.isEmpty
            ? assignment.line.endMs
            : words.last.endMs;
        final bool measured =
            words.isNotEmpty &&
            words.every((SukoonSingerAlignedWordV36 w) => w.source.isMeasured);
        final String sourceAr = words.isEmpty
            ? 'تقدير من حدود السطر — المغني ده ما عندوش كلمات '
                  'محاذاة للسطر ده في v36'
            : measured
            ? 'من كلمات المغني المحاذاة لنبضاته في v36'
            : 'من كلمات المغني المحاذاة في v36 وفيها تقديرات معلنة';

        // Intervals: split points cut the line; roles before a
        // split are the snapshot taken when it was declared.
        final List<
          ({int start, int end, SukoonKaraokeRoleV37 role, bool split})
        >
        intervals =
            <({int start, int end, SukoonKaraokeRoleV37 role, bool split})>[];
        int intervalStart = assignment.line.startMs;
        for (final _LineSplitV38 split in splits) {
          intervals.add((
            start: intervalStart,
            end: split.atMs,
            role:
                split.rolesBefore[singer.singerId] ?? SukoonKaraokeRoleV37.rest,
            split: true,
          ));
          intervalStart = split.atMs;
        }
        intervals.add((
          start: intervalStart,
          end: assignment.line.endMs,
          role: assignment.roleOf(singer.singerId),
          split: splits.isNotEmpty,
        ));
        for (final interval in intervals) {
          if (interval.role == SukoonKaraokeRoleV37.rest &&
              !includeRestSegments) {
            continue;
          }
          final int start = cueStart > interval.start
              ? cueStart
              : interval.start;
          final int end = cueEnd < interval.end ? cueEnd : interval.end;
          if (end <= start) continue;
          segments.add(
            SukoonRoleSegmentV38(
              singerId: singer.singerId,
              role: interval.role,
              lineIndex: assignment.line.lineIndex,
              startMs: start,
              endMs: end,
              text: assignment.line.text,
              timingMeasured: measured && !interval.split,
              timingSourceAr: interval.split
                  ? 'نقطة تبديل جوه السطر معلنة من المضيف عند '
                        '${_secondsFixed(interval.start == assignment.line.startMs ? interval.end : interval.start)} '
                        'ثانية — توقيت معلن، مش مقاس من محاذاة'
                  : sourceAr,
            ),
          );
        }
      }
    }
    return segments;
  }

  List<SukoonGroupSingerV37> get _sortedSingers =>
      List<SukoonGroupSingerV37>.of(singers)..sort(
        (SukoonGroupSingerV37 a, SukoonGroupSingerV37 b) =>
            a.singerId.compareTo(b.singerId),
      );

  Map<String, Object?> toJson({bool includeRestSegments = false}) =>
      <String, Object?>{
        'version': sukoonSmartV38Version,
        'kind': 'sukoon-live-karaoke-session',
        'titleAr': titleAr,
        'allowMidLineSwitch': allowMidLineSwitch,
        'timingNoteAr':
            'التوقيت المقاس من كلمات المغني المحاذاة لنبضاته '
            'بس؛ حدود السطور ونقط التبديل المعلنة تقديرات '
            'ومعلنة في كل مقطع.',
        'singers': singers.map((SukoonGroupSingerV37 s) => s.toJson()).toList(),
        'currentlyUnavailableSingerIds': currentlyUnavailableSingerIds,
        'assignments': _assignments
            .map((SukoonGroupLineAssignmentV37 a) => a.toJson())
            .toList(),
        'loads': loads.map((SukoonSingerRoleLoadV37 l) => l.toJson()).toList(),
        'leadShareSpreadPermille': leadShareSpreadPermille,
        'switchLog': _log
            .map((SukoonLiveSwitchLogEntryV38 e) => e.toJson())
            .toList(),
        'roleSegments': roleSegments(includeRestSegments: includeRestSegments)
            .map((SukoonRoleSegmentV38 s) => s.toJson())
            .toList(),
        'summaryAr': summaryAr,
      };

  String exportJson({bool includeRestSegments = false}) =>
      const JsonEncoder.withIndent('  ')
          .convert(toJson(includeRestSegments: includeRestSegments));

  /// DAW role tracks as JSON: one track per singer (sorted by
  /// id), role segments in song order. Deterministic
  /// byte-for-byte for the same session history; markers and
  /// segments only, no audio.
  String exportDawJson({bool includeRestSegments = false}) {
    final List<SukoonRoleSegmentV38> segments = roleSegments(
      includeRestSegments: includeRestSegments,
    );
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV38Version,
      'kind': 'sukoon-live-karaoke-role-tracks',
      'titleAr': titleAr,
      'allowMidLineSwitch': allowMidLineSwitch,
      'timingNoteAr':
          'timingMeasured=true للمقاس من نبضات المغني بس؛ '
          'الباقي تقدير معلن من حدود السطر أو نقطة تبديل.',
      'tracks': <Object?>[
        for (final SukoonGroupSingerV37 singer in _sortedSingers)
          <String, Object?>{
            'singerId': singer.singerId,
            'labelAr': singer.labelAr,
            'segments': <Object?>[
              for (final SukoonRoleSegmentV38 segment in segments)
                if (segment.singerId == singer.singerId) segment.toJson(),
            ],
          },
      ],
      'switchLog': _log
          .map((SukoonLiveSwitchLogEntryV38 e) => e.toJson())
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// Reaper-style `.rpp` role tracks: one TRACK per singer
  /// (sorted by id) carrying role MARKERs, and no ITEM (audio)
  /// anywhere. Deterministic byte-for-byte.
  String exportReaperRpp({bool includeRestSegments = false}) {
    final List<SukoonRoleSegmentV38> segments = roleSegments(
      includeRestSegments: includeRestSegments,
    );
    final StringBuffer out = StringBuffer()
      ..writeln('<REAPER_PROJECT 0.1 "sukoon-ui-v38" 0')
      ..writeln(
        '  # sukoon live karaoke role tracks; markers only, no '
        'audio items; estimated timing labelled in JSON/text '
        'exports',
      );
    int markerId = 1;
    for (final SukoonGroupSingerV37 singer in _sortedSingers) {
      out
        ..writeln('  <TRACK')
        ..writeln(
          '    NAME ${jsonEncode('sukoon-role:${singer.singerId}:${singer.labelAr}')}',
        );
      for (final SukoonRoleSegmentV38 segment in segments) {
        if (segment.singerId != singer.singerId) continue;
        out.writeln(
          '    MARKER $markerId ${_secondsFixed(segment.startMs)} '
          '${jsonEncode('${singer.singerId}:${segment.role.cueTag}:${segment.text}${segment.timingMeasured ? '' : ' [estimated]'}')} 0',
        );
        markerId++;
      }
      out.writeln('  >');
    }
    out.writeln('>');
    return out.toString();
  }

  /// Whole-session text export: loads (singers sorted by id),
  /// switch log in sequence order, then role segments.
  /// Same history → same bytes.
  String exportText({bool includeRestSegments = false}) {
    final List<SukoonSingerRoleLoadV37> sortedLoads =
        List<SukoonSingerRoleLoadV37>.of(loads)..sort(
          (SukoonSingerRoleLoadV37 a, SukoonSingerRoleLoadV37 b) =>
              a.singerId.compareTo(b.singerId),
        );
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-live-karaoke v$sukoonSmartV38Version')
      ..writeln('# title: ${_escapeTextField(titleAr)}')
      ..writeln(
        '# allowMidLineSwitch=$allowMidLineSwitch '
        'leadShareSpreadPermille=$leadShareSpreadPermille '
        'timing=measured-from-singer-pulses-or-labelled-estimate',
      );
    for (final SukoonSingerRoleLoadV37 load in sortedLoads) {
      out.writeln(
        'LOAD singer=${_escapeTextField(load.singerId)} '
        'available=${load.available} leadLines=${load.leadLines} '
        'harmonyLines=${load.harmonyLines} '
        'unisonLines=${load.unisonLines} restLines=${load.restLines} '
        'leadWords=${load.leadWords} leadMs=${load.leadMs} '
        'leadSharePermille=${load.leadSharePermille}',
      );
    }
    for (final SukoonLiveSwitchLogEntryV38 e in _log) {
      out.writeln(
        'LOG ${e.sequence}|${e.kind.name}|'
        '${_escapeTextField(e.singerId)}|'
        '${e.fromRole?.name ?? '-'}>${e.toRole?.name ?? '-'}|'
        'requestedAtMs=${e.requestedAtMs}|'
        'effectiveLine=${e.effectiveLineIndex ?? '-'}|'
        'effectiveAtMs=${e.effectiveAtMs ?? '-'}|'
        'deferred=${e.deferredToBoundary}|'
        'midLine=${e.midLineDeclared}|'
        'lines=${e.affectedLineIndexes.join(',')}|'
        '${_escapeTextField(e.explanationAr)}',
      );
    }
    for (final SukoonRoleSegmentV38 segment in roleSegments(
      includeRestSegments: includeRestSegments,
    )) {
      out.writeln(
        'SEGMENT singer=${_escapeTextField(segment.singerId)} '
        'role=${segment.role.cueTag} line=${segment.lineIndex + 1} '
        'start=${_secondsFixed(segment.startMs)} '
        'end=${_secondsFixed(segment.endMs)} '
        'timingMeasured=${segment.timingMeasured} '
        'text=${_escapeTextField(segment.text)}',
      );
    }
    return out.toString();
  }
}

// ===========================================================================
// 3) Collective-consent threshold adapting to audience size + fairness
//    comparison across events
// ===========================================================================

/// One declared audience band: audiences of [minAudience]..
/// [maxAudience] (null = open-ended) need [thresholdPermille]
/// live consent before dynamic pricing may move. Bands are
/// published up front, like the bounds — adaptation by a
/// declared table, never by a hidden formula.
class SukoonAudienceBandV38 {
  const SukoonAudienceBandV38({
    required this.minAudience,
    required this.maxAudience,
    required this.thresholdPermille,
    required this.labelAr,
  });

  final int minAudience;

  /// Null only on the last, open-ended band.
  final int? maxAudience;
  final int thresholdPermille;
  final String labelAr;

  bool contains(int audienceSize) =>
      audienceSize >= minAudience &&
      (maxAudience == null || audienceSize <= maxAudience!);

  String get rangeLabelAr => maxAudience == null
      ? '${_arabicDigits(minAudience)} فأكثر'
      : '${_arabicDigits(minAudience)}–${_arabicDigits(maxAudience!)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'minAudience': minAudience,
    'maxAudience': maxAudience,
    'thresholdPermille': thresholdPermille,
    'labelAr': labelAr,
  };
}

/// A declared threshold schedule over audience bands.
///
/// Validated at construction, all of it, or it throws: bands
/// start at an audience of ١, are contiguous with no gaps or
/// overlaps, the last band is open-ended, every threshold sits
/// inside the declared [minThresholdPermille]..
/// [maxThresholdPermille] bounds, and thresholds are monotonic
/// non-increasing as the audience grows — a small audience
/// needs a higher consent share than a stadium, never the
/// reverse, and never outside the published bounds. The
/// schedule is data the audience can read before anyone
/// consents to anything.
class SukoonAdaptiveThresholdScheduleV38 {
  SukoonAdaptiveThresholdScheduleV38({
    required List<SukoonAudienceBandV38> bands,
    this.minThresholdPermille = 400,
    this.maxThresholdPermille = 950,
  }) : bands = List<SukoonAudienceBandV38>.unmodifiable(bands) {
    if (minThresholdPermille < 1 ||
        maxThresholdPermille > 1000 ||
        minThresholdPermille > maxThresholdPermille) {
      throw ArgumentError(
        'حدود العتبة المعلنة لازم تبقى ١ ≤ الأدنى ≤ الأقصى ≤ '
        '١٠٠٠‰ — وصلنا ${_arabicDigits(minThresholdPermille)}..'
        '${_arabicDigits(maxThresholdPermille)}‰.',
      );
    }
    if (this.bands.isEmpty) {
      throw ArgumentError(
        'جدول العتبات من غير شرائح جمهور كلام فاضي — اعلن '
        'شريحة واحدة على الأقل.',
      );
    }
    for (int i = 0; i < this.bands.length; i++) {
      final SukoonAudienceBandV38 band = this.bands[i];
      if (band.labelAr.trim().isEmpty) {
        throw ArgumentError(
          'شريحة الجمهور رقم ${_arabicDigits(i + 1)} من غير اسم '
          'معلن — كل شريحة لازم تتسمى للجمهور.',
        );
      }
      if (band.minAudience < 1 ||
          (band.maxAudience != null && band.maxAudience! < band.minAudience)) {
        throw ArgumentError(
          'شريحة «${band.labelAr}» حدود جمهورها غلط: '
          '${_arabicDigits(band.minAudience)}..'
          '${band.maxAudience == null ? 'مفتوح' : _arabicDigits(band.maxAudience!)}.',
        );
      }
      if (band.thresholdPermille < minThresholdPermille ||
          band.thresholdPermille > maxThresholdPermille) {
        throw ArgumentError(
          'عتبة شريحة «${band.labelAr}» '
          '${_percentLabel(band.thresholdPermille)} بره الحدود '
          'المعلنة ${_percentLabel(minThresholdPermille)}..'
          '${_percentLabel(maxThresholdPermille)} — العتبة ما '
          'تخرجش عن اللي اتعلن.',
        );
      }
      if (i == 0 && band.minAudience != 1) {
        throw ArgumentError(
          'أول شريحة لازم تبدأ من جمهور ١ عشان كل حجم جمهور '
          'يلاقي عتبة معلنة — بدأت من '
          '${_arabicDigits(band.minAudience)}.',
        );
      }
      if (i > 0) {
        final SukoonAudienceBandV38 previous = this.bands[i - 1];
        if (previous.maxAudience == null) {
          throw ArgumentError(
            'شريحة «${previous.labelAr}» مفتوحة النهاية ومش '
            'الأخيرة — الشريحة المفتوحة لازم تبقى آخر واحدة.',
          );
        }
        if (band.minAudience != previous.maxAudience! + 1) {
          throw ArgumentError(
            'شرائح الجمهور لازم تبقى متصلة من غير فجوات ولا '
            'تداخل: «${previous.labelAr}» بتخلص عند '
            '${_arabicDigits(previous.maxAudience!)} و'
            '«${band.labelAr}» بتبدأ عند '
            '${_arabicDigits(band.minAudience)}.',
          );
        }
        if (band.thresholdPermille > previous.thresholdPermille) {
          throw ArgumentError(
            'العتبة لازم تنقص أو تثبت كل ما الجمهور يكبر: '
            '«${previous.labelAr}» عتبتها '
            '${_percentLabel(previous.thresholdPermille)} و'
            '«${band.labelAr}» الأكبر عتبتها '
            '${_percentLabel(band.thresholdPermille)} — جمهور '
            'أكبر بعتبة أعلى عكس المعلن.',
          );
        }
      }
    }
    if (this.bands.last.maxAudience != null) {
      throw ArgumentError(
        'آخر شريحة لازم تبقى مفتوحة النهاية عشان أي جمهور '
        'مهما كبر يلاقي عتبة معلنة — «${this.bands.last.labelAr}» '
        'بتخلص عند ${_arabicDigits(this.bands.last.maxAudience!)}.',
      );
    }
  }

  /// The standard declared schedule: small rooms need ٨٠٪,
  /// stadiums ٥٠٪, monotonic inside ٥٠٪..٨٠٪ bounds.
  factory SukoonAdaptiveThresholdScheduleV38.standard() =>
      SukoonAdaptiveThresholdScheduleV38(
        minThresholdPermille: 500,
        maxThresholdPermille: 800,
        bands: const <SukoonAudienceBandV38>[
          SukoonAudienceBandV38(
            minAudience: 1,
            maxAudience: 20,
            thresholdPermille: 800,
            labelAr: 'قاعة صغيرة',
          ),
          SukoonAudienceBandV38(
            minAudience: 21,
            maxAudience: 100,
            thresholdPermille: 700,
            labelAr: 'قاعة متوسطة',
          ),
          SukoonAudienceBandV38(
            minAudience: 101,
            maxAudience: 500,
            thresholdPermille: 600,
            labelAr: 'مسرح',
          ),
          SukoonAudienceBandV38(
            minAudience: 501,
            maxAudience: 2000,
            thresholdPermille: 550,
            labelAr: 'قاعة كبيرة',
          ),
          SukoonAudienceBandV38(
            minAudience: 2001,
            maxAudience: null,
            thresholdPermille: 500,
            labelAr: 'استاد',
          ),
        ],
      );

  final List<SukoonAudienceBandV38> bands;
  final int minThresholdPermille;
  final int maxThresholdPermille;

  /// True by construction — validated, not hoped.
  bool get isMonotonicNonIncreasing {
    for (int i = 1; i < bands.length; i++) {
      if (bands[i].thresholdPermille > bands[i - 1].thresholdPermille) {
        return false;
      }
    }
    return true;
  }

  SukoonAudienceBandV38 bandFor(int audienceSize) {
    if (audienceSize < 1) {
      throw ArgumentError(
        'حجم الجمهور لازم يبقى ١ على الأقل عشان يلاقي شريحة '
        'وعتبة — وصلنا ${_arabicDigits(audienceSize)}.',
      );
    }
    for (final SukoonAudienceBandV38 band in bands) {
      if (band.contains(audienceSize)) return band;
    }
    // Unreachable: bands are contiguous from 1 and open-ended.
    throw StateError('لا شريحة لجمهور $audienceSize');
  }

  int thresholdFor(int audienceSize) => bandFor(audienceSize).thresholdPermille;

  /// Smallest live-consenting count meeting the adapted
  /// threshold for [audienceSize]: ceil(threshold‰ × size ÷ ١٠٠٠).
  int requiredConsentingFor(int audienceSize) =>
      (thresholdFor(audienceSize) * audienceSize + 999) ~/ 1000;

  String get explanationAr =>
      'جدول عتبات معلن قبل أي موافقة: '
      '${bands.map((SukoonAudienceBandV38 b) => '${b.labelAr} (${b.rangeLabelAr}) عتبتها ${_percentLabel(b.thresholdPermille)}').join('، ')}. '
      'كل ما الجمهور يكبر العتبة تنقص أو تثبت، ودايمًا جوه '
      'الحدود المعلنة ${_percentLabel(minThresholdPermille)}..'
      '${_percentLabel(maxThresholdPermille)} — جمهور صغير '
      'محتاج نسبة موافقة أعلى عشان صوت كل واحد فيه أتقل.';

  List<String> get copyLines => <String>[
    'عتبة الموافقة بتتكيّف مع حجم الجمهور',
    explanationAr,
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV38Version,
    'kind': 'sukoon-adaptive-threshold-schedule',
    'minThresholdPermille': minThresholdPermille,
    'maxThresholdPermille': maxThresholdPermille,
    'monotonicNonIncreasing': isMonotonicNonIncreasing,
    'bands': bands.map((SukoonAudienceBandV38 b) => b.toJson()).toList(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// One audience adaptation: the roster changed size, the
/// threshold was re-derived from the declared schedule in the
/// open, consent carried over, and the gate state after.
/// Operator-facing: dropped/added member ids are listed here
/// (the audience fairness exports never carry ids).
class SukoonAudienceAdaptationV38 {
  const SukoonAudienceAdaptationV38({
    required this.sequence,
    required this.atMinute,
    required this.oldAudienceSize,
    required this.newAudienceSize,
    required this.oldThresholdPermille,
    required this.newThresholdPermille,
    required this.oldBandLabelAr,
    required this.newBandLabelAr,
    required this.requiredConsentingCount,
    required this.carriedConsentCount,
    required this.carriedDeclinedCount,
    required this.resetToNotAskedCount,
    required this.droppedMemberIds,
    required this.addedMemberIds,
    required this.gateActiveAfter,
    required this.explanationAr,
  });

  final int sequence;
  final int atMinute;
  final int oldAudienceSize;
  final int newAudienceSize;
  final int oldThresholdPermille;
  final int newThresholdPermille;
  final String oldBandLabelAr;
  final String newBandLabelAr;

  /// Live consenters the new threshold requires.
  final int requiredConsentingCount;

  /// Continuing members whose live consent (caps/expiry
  /// included) carried into the new roster.
  final int carriedConsentCount;
  final int carriedDeclinedCount;

  /// Continuing members whose revoked/expired state restarted
  /// as not-asked in the new engine — they pay the base either
  /// way, and their history stays in the previous audit.
  final int resetToNotAskedCount;
  final List<String> droppedMemberIds;
  final List<String> addedMemberIds;
  final bool gateActiveAfter;
  final String explanationAr;

  bool get thresholdRose => newThresholdPermille > oldThresholdPermille;
  bool get thresholdFell => newThresholdPermille < oldThresholdPermille;

  String get summaryAr =>
      'الجمهور من ${_arabicDigits(oldAudienceSize)} لـ'
      '${_arabicDigits(newAudienceSize)}: العتبة من '
      '${_percentLabel(oldThresholdPermille)} لـ'
      '${_percentLabel(newThresholdPermille)} '
      '(${_arabicDigits(requiredConsentingCount)} موافقة حية '
      'على الأقل)، والبوابة '
      '${gateActiveAfter ? 'مفتوحة' : 'مقفولة — الكل على الأساس'}.';

  Map<String, Object?> toJson() => <String, Object?>{
    'sequence': sequence,
    'atMinute': atMinute,
    'oldAudienceSize': oldAudienceSize,
    'newAudienceSize': newAudienceSize,
    'oldThresholdPermille': oldThresholdPermille,
    'newThresholdPermille': newThresholdPermille,
    'oldBandLabelAr': oldBandLabelAr,
    'newBandLabelAr': newBandLabelAr,
    'requiredConsentingCount': requiredConsentingCount,
    'carriedConsentCount': carriedConsentCount,
    'carriedDeclinedCount': carriedDeclinedCount,
    'resetToNotAskedCount': resetToNotAskedCount,
    'droppedMemberIds': droppedMemberIds,
    'addedMemberIds': addedMemberIds,
    'gateActiveAfter': gateActiveAfter,
    'explanationAr': explanationAr,
  };
}

/// Collective-consent pricing whose threshold adapts to
/// audience size by a declared schedule, on v37 semantics.
///
/// The roster size picks the band, the band picks the
/// threshold, and a v37 [SukoonCollectiveConsentPricingV37]
/// engine does the rest unchanged: before the threshold
/// everyone pays the declared base (consenters included),
/// after it only consenters move by the stated rule, stepped,
/// clamped LAST to their effective cap, so the declared cap
/// is never exceeded at any demand or waitlist. [adaptAudience]
/// re-derives the threshold when the roster grows or shrinks:
/// live consent (personal caps and expiries included) and
/// declines carry over for continuing members, dropped/added
/// members are declared, revoked/expired states restart as
/// not-asked with their history kept in the previous engine's
/// audit, and past quotes are never rewritten — a threshold
/// that rises can switch dynamic pricing off for later quotes,
/// declared in the adaptation entry. Every engine generation's
/// audit is kept and exported.
class SukoonAdaptiveCollectivePricingV38 {
  SukoonAdaptiveCollectivePricingV38({
    required this.bounds,
    required List<String> rosterMemberIds,
    required this.schedule,
    required int declaredAtMinute,
    this.stepPiastres = 100,
  }) : _engine = SukoonCollectiveConsentPricingV37(
         bounds: bounds,
         rosterMemberIds: rosterMemberIds,
         thresholdPermille: schedule.thresholdFor(rosterMemberIds.length),
         declaredAtMinute: declaredAtMinute,
         stepPiastres: stepPiastres,
       );

  final SukoonDeclaredPriceBoundsV36 bounds;
  final SukoonAdaptiveThresholdScheduleV38 schedule;
  final int stepPiastres;

  SukoonCollectiveConsentPricingV37 _engine;
  final List<SukoonCollectiveConsentPricingV37> _pastEngines =
      <SukoonCollectiveConsentPricingV37>[];
  final List<SukoonAudienceAdaptationV38> _adaptations =
      <SukoonAudienceAdaptationV38>[];

  List<String> get rosterMemberIds => _engine.rosterMemberIds;
  int get audienceSize => rosterMemberIds.length;
  SukoonAudienceBandV38 get currentBand => schedule.bandFor(audienceSize);
  int get thresholdPermille => _engine.thresholdPermille;
  int get requiredConsentingCount => _engine.requiredConsentingCount;
  bool isInRoster(String memberId) => _engine.isInRoster(memberId);
  List<SukoonCollectiveAuditEntryV37> get auditLog => _engine.auditLog;
  List<SukoonPricingConsentRecordV36> get records => _engine.records;
  SukoonPricingConsentRecordV36 recordFor(String memberId) =>
      _engine.recordFor(memberId);
  SukoonCollectiveGateV37 gateAt(int atMinute) => _engine.gateAt(atMinute);
  List<SukoonAudienceAdaptationV38> get adaptationLog =>
      List<SukoonAudienceAdaptationV38>.unmodifiable(_adaptations);

  /// How many engine generations exist (1 + adaptations).
  int get generationCount => _pastEngines.length + 1;

  SukoonCollectiveConsentResultV37 grant({
    required String memberId,
    required int atMinute,
    int? personalCapPiastres,
    int? validUntilMinute,
  }) => _engine.grant(
    memberId: memberId,
    atMinute: atMinute,
    personalCapPiastres: personalCapPiastres,
    validUntilMinute: validUntilMinute,
  );

  SukoonCollectiveConsentResultV37 decline({
    required String memberId,
    required int atMinute,
  }) => _engine.decline(memberId: memberId, atMinute: atMinute);

  SukoonCollectiveConsentResultV37 revoke({
    required String memberId,
    required int atMinute,
  }) => _engine.revoke(memberId: memberId, atMinute: atMinute);

  int expireSweep({required int atMinute}) =>
      _engine.expireSweep(atMinute: atMinute);

  SukoonCollectivePriceQuoteV37 quote({
    required String memberId,
    required int atMinute,
    required int demandPermille,
    int waitlistLength = 0,
  }) => _engine.quote(
    memberId: memberId,
    atMinute: atMinute,
    demandPermille: demandPermille,
    waitlistLength: waitlistLength,
  );

  List<SukoonCollectivePriceQuoteV37> quoteAudience({
    required List<String> memberIds,
    required int atMinute,
    required int demandPermille,
    int waitlistLength = 0,
  }) => _engine.quoteAudience(
    memberIds: memberIds,
    atMinute: atMinute,
    demandPermille: demandPermille,
    waitlistLength: waitlistLength,
  );

  SukoonPricingFairnessReportV37 fairnessReport({
    required List<SukoonCollectivePriceQuoteV37> quotes,
    required int atMinute,
  }) => _engine.fairnessReport(quotes: quotes, atMinute: atMinute);

  /// This event's anonymised fairness report, labelled for
  /// cross-event comparison. The label is the host's event
  /// name; the report itself carries no member ids.
  SukoonFairnessEventReportV38 fairnessEventReport({
    required String eventLabelAr,
    required List<SukoonCollectivePriceQuoteV37> quotes,
    required int atMinute,
  }) => SukoonFairnessEventReportV38(
    eventLabelAr: eventLabelAr,
    report: fairnessReport(quotes: quotes, atMinute: atMinute),
  );

  /// Grow or shrink the declared audience. The threshold is
  /// re-derived from [schedule] for the new size, consent
  /// carries over for continuing members, and the adaptation
  /// is logged with everything that changed. Throws (changing
  /// nothing) on an empty/duplicate/invalid roster, exactly as
  /// the v37 engine would.
  SukoonAudienceAdaptationV38 adaptAudience({
    required List<String> newRosterMemberIds,
    required int atMinute,
    String reasonAr = '',
  }) {
    final SukoonCollectiveConsentPricingV37 oldEngine = _engine;
    final SukoonAudienceBandV38 oldBand = currentBand;
    final int oldThreshold = thresholdPermille;
    final Set<String> oldRoster = rosterMemberIds.toSet();
    final Set<String> newRoster = newRosterMemberIds.toSet();
    // Construct first: invalid rosters throw before any state
    // in this wrapper changes.
    final SukoonCollectiveConsentPricingV37 newEngine =
        SukoonCollectiveConsentPricingV37(
          bounds: bounds,
          rosterMemberIds: newRosterMemberIds,
          thresholdPermille: schedule.thresholdFor(newRosterMemberIds.length),
          declaredAtMinute: atMinute,
          stepPiastres: stepPiastres,
        );
    final SukoonAudienceBandV38 newBand = schedule.bandFor(
      newRosterMemberIds.length,
    );
    int carriedConsent = 0;
    int carriedDeclined = 0;
    int reset = 0;
    final List<String> continuing = oldRoster.intersection(newRoster).toList()
      ..sort();
    for (final String memberId in continuing) {
      final SukoonPricingConsentRecordV36 record = oldEngine.recordFor(
        memberId,
      );
      final SukoonPricingConsentStateV36 effective = record.effectiveStateAt(
        atMinute,
      );
      if (effective.allowsDynamic) {
        newEngine.grant(
          memberId: memberId,
          atMinute: atMinute,
          personalCapPiastres:
              effective == SukoonPricingConsentStateV36.grantedWithCap
              ? record.personalCapPiastres
              : null,
          validUntilMinute: record.validUntilMinute,
        );
        carriedConsent++;
      } else if (effective == SukoonPricingConsentStateV36.declined) {
        newEngine.decline(memberId: memberId, atMinute: atMinute);
        carriedDeclined++;
      } else if (effective != SukoonPricingConsentStateV36.notAsked) {
        reset++;
      }
    }
    final List<String> dropped = oldRoster.difference(newRoster).toList()
      ..sort();
    final List<String> added = newRoster.difference(oldRoster).toList()..sort();
    final SukoonCollectiveGateV37 gateAfter = newEngine.gateAt(atMinute);
    final SukoonAudienceAdaptationV38 adaptation = SukoonAudienceAdaptationV38(
      sequence: _adaptations.length + 1,
      atMinute: atMinute,
      oldAudienceSize: oldRoster.length,
      newAudienceSize: newRoster.length,
      oldThresholdPermille: oldThreshold,
      newThresholdPermille: newEngine.thresholdPermille,
      oldBandLabelAr: oldBand.labelAr,
      newBandLabelAr: newBand.labelAr,
      requiredConsentingCount: newEngine.requiredConsentingCount,
      carriedConsentCount: carriedConsent,
      carriedDeclinedCount: carriedDeclined,
      resetToNotAskedCount: reset,
      droppedMemberIds: List<String>.unmodifiable(dropped),
      addedMemberIds: List<String>.unmodifiable(added),
      gateActiveAfter: gateAfter.active,
      explanationAr:
          'الجمهور اتغيّر من ${_arabicDigits(oldRoster.length)} '
          '(${oldBand.labelAr}) لـ${_arabicDigits(newRoster.length)} '
          '(${newBand.labelAr})'
          '${reasonAr.trim().isEmpty ? '' : ' — $reasonAr'}: '
          'العتبة اتحسبت من الجدول المعلن من '
          '${_percentLabel(oldThreshold)} لـ'
          '${_percentLabel(newEngine.thresholdPermille)} '
          '(${_arabicDigits(newEngine.requiredConsentingCount)} '
          'موافقة حية على الأقل). اتنقلت موافقة '
          '${_arabicDigits(carriedConsent)} عضو بحدودهم '
          'الشخصية وانتهاءاتهم ورفض '
          '${_arabicDigits(carriedDeclined)}'
          '${reset > 0 ? '، و${_arabicDigits(reset)} حالة مسحوبة/منتهية بدأت من «لسه ما اتسألش» في الجيل الجديد وتاريخها محفوظ في سجل الجيل اللي فات' : ''}'
          '${dropped.isEmpty ? '' : '، وخرج ${_arabicDigits(dropped.length)} عضو من القائمة'}'
          '${added.isEmpty ? '' : '، ودخل ${_arabicDigits(added.length)} عضو جديد لسه ما اتسألوش'}. '
          '${gateAfter.explanationAr} الأسعار اللي فاتت ما '
          'اتغيّرتش بأثر رجعي، والسقف المعلن '
          '${_piastresLabel(bounds.ceilingPiastres)} ثابت '
          'مهما العتبة اتحركت.',
    );
    _pastEngines.add(oldEngine);
    _engine = newEngine;
    _adaptations.add(adaptation);
    return adaptation;
  }

  String get summaryAr =>
      'تسعير جماعي متكيّف: جمهور ${_arabicDigits(audienceSize)} '
      '(${currentBand.labelAr}) عتبته '
      '${_percentLabel(thresholdPermille)} '
      '(${_arabicDigits(requiredConsentingCount)} موافقة حية)، '
      'الحدود ${bounds.labelAr}، و'
      '${_arabicDigits(_adaptations.length)} تكيّف جمهور متسجل.';

  List<String> get copyLines => <String>[
    'سعر متحرك بموافقة جماعية تتكيّف مع حجم الجمهور',
    summaryAr,
    schedule.explanationAr,
    'قبل العتبة الكل على الأساس حتى الموافقين، وبعدها بس '
        'الموافقين يتحركوا، والسقف المعلن ما بيتعداش أبدًا.',
  ];

  /// Deterministic operator audit: schedule, adaptations, and
  /// every engine generation's full v37 audit, oldest first.
  String exportAuditJson() {
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV38Version,
      'kind': 'sukoon-adaptive-collective-pricing-audit',
      'bounds': bounds.toJson(),
      'stepPiastres': stepPiastres,
      'schedule': schedule.toJson(),
      'adaptations': _adaptations
          .map((SukoonAudienceAdaptationV38 a) => a.toJson())
          .toList(),
      'generations': <Object?>[
        for (final SukoonCollectiveConsentPricingV37 engine
            in <SukoonCollectiveConsentPricingV37>[..._pastEngines, _engine])
          jsonDecode(engine.exportAuditJson()),
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// Deterministic operator audit text: schedule bands,
  /// adaptation lines, then each generation's v37 audit text.
  String exportAuditText() {
    final StringBuffer out = StringBuffer()
      ..writeln(
        '# sukoon-adaptive-collective-pricing-audit v$sukoonSmartV38Version',
      )
      ..writeln(
        '# bounds base=${bounds.basePiastres} '
        'floor=${bounds.floorPiastres} cap=${bounds.ceilingPiastres} '
        'step=$stepPiastres thresholdBounds='
        '${schedule.minThresholdPermille}..${schedule.maxThresholdPermille}',
      );
    for (final SukoonAudienceBandV38 band in schedule.bands) {
      out.writeln(
        'BAND min=${band.minAudience} max=${band.maxAudience ?? '-'} '
        'thresholdPermille=${band.thresholdPermille} '
        'label=${_escapeTextField(band.labelAr)}',
      );
    }
    for (final SukoonAudienceAdaptationV38 a in _adaptations) {
      out.writeln(
        'ADAPT ${a.sequence}|${a.atMinute}|'
        'audience=${a.oldAudienceSize}>${a.newAudienceSize}|'
        'threshold=${a.oldThresholdPermille}>${a.newThresholdPermille}|'
        'required=${a.requiredConsentingCount}|'
        'carriedConsent=${a.carriedConsentCount}|'
        'carriedDeclined=${a.carriedDeclinedCount}|'
        'reset=${a.resetToNotAskedCount}|'
        'dropped=${a.droppedMemberIds.length}|'
        'added=${a.addedMemberIds.length}|'
        'gateActiveAfter=${a.gateActiveAfter}|'
        '${_escapeTextField(a.explanationAr)}',
      );
    }
    int generation = 1;
    for (final SukoonCollectiveConsentPricingV37 engine
        in <SukoonCollectiveConsentPricingV37>[..._pastEngines, _engine]) {
      out
        ..writeln('--- generation=$generation')
        ..write(engine.exportAuditText());
      generation++;
    }
    return out.toString();
  }
}

/// One event's anonymised fairness report with the host's event
/// label, ready for cross-event comparison. Metrics are read
/// off the v37 report; no member ids exist in it to leak.
class SukoonFairnessEventReportV38 {
  const SukoonFairnessEventReportV38({
    required this.eventLabelAr,
    required this.report,
  });

  final String eventLabelAr;
  final SukoonPricingFairnessReportV37 report;

  int get giniPermille => report.giniPermille;
  int get spreadPermilleOfBase => report.spreadPermilleOfBase;
  int get spreadPiastres => report.spreadPiastres;

  /// Live consent as per-mille of the declared roster.
  int get consentRatePermille => report.gate.consentingPermille;
  int get thresholdPermille => report.gate.thresholdPermille;
  int get rosterCount => report.gate.rosterCount;
  int get pricedCount => report.pricedCount;
  int get refusedCount => report.refusedCount;
  int get aboveBasePermille => report.aboveBasePermille;
  bool get collectiveActive => report.gate.active;

  String get summaryAr =>
      '«$eventLabelAr»: جيني ${_arabicDigits(giniPermille)}‰، '
      'فرق أسعار ${_percentLabel(spreadPermilleOfBase)} من '
      'الأساس، موافقة ${_percentLabel(consentRatePermille)} '
      'من جمهور ${_arabicDigits(rosterCount)} '
      '(عتبة ${_percentLabel(thresholdPermille)})، '
      '${_arabicDigits(pricedCount)} سعر معروض.';

  Map<String, Object?> toJson() => <String, Object?>{
    'eventLabelAr': eventLabelAr,
    'giniPermille': giniPermille,
    'spreadPermilleOfBase': spreadPermilleOfBase,
    'spreadPiastres': spreadPiastres,
    'consentRatePermille': consentRatePermille,
    'thresholdPermille': thresholdPermille,
    'rosterCount': rosterCount,
    'pricedCount': pricedCount,
    'refusedCount': refusedCount,
    'aboveBasePermille': aboveBasePermille,
    'collectiveActive': collectiveActive,
    'report': report.toJson(),
  };
}

/// One event's row in a fairness comparison: rank and deltas
/// against the fairest event, aggregates only.
class SukoonFairnessComparisonEntryV38 {
  const SukoonFairnessComparisonEntryV38({
    required this.rank,
    required this.eventLabelAr,
    required this.giniPermille,
    required this.spreadPermilleOfBase,
    required this.spreadPiastres,
    required this.consentRatePermille,
    required this.thresholdPermille,
    required this.rosterCount,
    required this.pricedCount,
    required this.refusedCount,
    required this.aboveBasePermille,
    required this.collectiveActive,
    required this.deltaGiniVsFairestPermille,
    required this.deltaSpreadVsFairestPermille,
    required this.deltaConsentVsFairestPermille,
    required this.explanationAr,
  });

  /// 1 = fairest by the stated ranking rule.
  final int rank;
  final String eventLabelAr;
  final int giniPermille;
  final int spreadPermilleOfBase;
  final int spreadPiastres;
  final int consentRatePermille;
  final int thresholdPermille;
  final int rosterCount;
  final int pricedCount;
  final int refusedCount;
  final int aboveBasePermille;
  final bool collectiveActive;

  /// This event minus the fairest event, per-mille. Gini/spread
  /// deltas are ≥ 0 by ranking; consent delta may be either sign.
  final int deltaGiniVsFairestPermille;
  final int deltaSpreadVsFairestPermille;
  final int deltaConsentVsFairestPermille;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'rank': rank,
    'eventLabelAr': eventLabelAr,
    'giniPermille': giniPermille,
    'spreadPermilleOfBase': spreadPermilleOfBase,
    'spreadPiastres': spreadPiastres,
    'consentRatePermille': consentRatePermille,
    'thresholdPermille': thresholdPermille,
    'rosterCount': rosterCount,
    'pricedCount': pricedCount,
    'refusedCount': refusedCount,
    'aboveBasePermille': aboveBasePermille,
    'collectiveActive': collectiveActive,
    'deltaGiniVsFairestPermille': deltaGiniVsFairestPermille,
    'deltaSpreadVsFairestPermille': deltaSpreadVsFairestPermille,
    'deltaConsentVsFairestPermille': deltaConsentVsFairestPermille,
    'explanationAr': explanationAr,
  };
}

/// Fairness compared across events, from their anonymised v37
/// reports: Gini per-mille, price spread, consent rate.
///
/// Stated ranking rule (inspectable): lowest Gini first, ties
/// broken by narrower spread, then higher consent rate, then
/// event label — deterministic for the same reports in any
/// input order. The Arabic verdict names the fairest event,
/// the widest spread and the highest consent, and declares
/// its own limits: a Gini range of ١٠‰ or less is called a
/// practical tie, events with fewer than ١٠ priced quotes are
/// flagged small-sample, and refused quotes are counted, not
/// hidden. No member names or ids anywhere — the inputs have
/// none, and the exports add none. A statistic ranking, not a
/// moral verdict: the numbers are shown so the audience judges.
class SukoonFairnessComparisonV38 {
  const SukoonFairnessComparisonV38._({
    required this.entries,
    required this.fairestLabelAr,
    required this.leastFairLabelAr,
    required this.widestSpreadLabelAr,
    required this.highestConsentLabelAr,
    required this.giniRangePermille,
    required this.practicallyTied,
    required this.cautionsAr,
    required this.verdictAr,
  });

  factory SukoonFairnessComparisonV38.compare({
    required List<SukoonFairnessEventReportV38> events,
  }) {
    if (events.length < 2) {
      throw ArgumentError(
        'مقارنة عدالة محتاجة حدثين على الأقل — حدث واحد تقريره '
        'يكفيه، والمقارنة من غير طرف تاني تمثيل.',
      );
    }
    final Set<String> labels = <String>{};
    for (final SukoonFairnessEventReportV38 event in events) {
      if (event.eventLabelAr.trim().isEmpty) {
        throw ArgumentError('كل حدث في المقارنة لازم له اسم معلن.');
      }
      if (!labels.add(event.eventLabelAr)) {
        throw ArgumentError(
          'الحدث «${event.eventLabelAr}» مكرر في المقارنة — كل '
          'حدث مرة واحدة باسمه.',
        );
      }
    }
    final List<SukoonFairnessEventReportV38> ranked =
        List<SukoonFairnessEventReportV38>.of(events)..sort((
          SukoonFairnessEventReportV38 a,
          SukoonFairnessEventReportV38 b,
        ) {
          final int byGini = a.giniPermille.compareTo(b.giniPermille);
          if (byGini != 0) return byGini;
          final int bySpread = a.spreadPermilleOfBase.compareTo(
            b.spreadPermilleOfBase,
          );
          if (bySpread != 0) return bySpread;
          final int byConsent = b.consentRatePermille.compareTo(
            a.consentRatePermille,
          );
          if (byConsent != 0) return byConsent;
          return a.eventLabelAr.compareTo(b.eventLabelAr);
        });
    final SukoonFairnessEventReportV38 fairest = ranked.first;
    final SukoonFairnessEventReportV38 leastFair = ranked.last;
    SukoonFairnessEventReportV38 widest = ranked.first;
    SukoonFairnessEventReportV38 highestConsent = ranked.first;
    for (final SukoonFairnessEventReportV38 event in ranked) {
      if (event.spreadPermilleOfBase > widest.spreadPermilleOfBase) {
        widest = event;
      }
      if (event.consentRatePermille > highestConsent.consentRatePermille) {
        highestConsent = event;
      }
    }
    final int giniRange = leastFair.giniPermille - fairest.giniPermille;
    final bool tied = giniRange <= 10;
    final List<String> cautions = <String>[
      if (tied)
        'فرق الجيني بين الأعدل والأقل عدلًا '
            '${_arabicDigits(giniRange)}‰ بس — ده تعادل عملي، '
            'والترتيب بينهم شكلي مش حكم.',
      for (final SukoonFairnessEventReportV38 event in ranked)
        if (event.pricedCount < 10)
          '«${event.eventLabelAr}» عينته صغيرة '
              '(${_arabicDigits(event.pricedCount)} سعر معروض) '
              'فأرقامه تتقرا بحذر.',
      for (final SukoonFairnessEventReportV38 event in ranked)
        if (event.refusedCount > 0)
          '«${event.eventLabelAr}» فيه '
              '${_arabicDigits(event.refusedCount)} عرض مرفوض '
              'بأسباب معلنة في سجله — مش مخفي من المقارنة.',
      for (final SukoonFairnessEventReportV38 event in ranked)
        if (!event.collectiveActive)
          '«${event.eventLabelAr}» بوابته الجماعية كانت مقفولة '
              'فالكل دفع الأساس — عدالته عدالة سعر ثابت، مش '
              'سعر متحرك ناجح.',
    ];
    final List<SukoonFairnessComparisonEntryV38>
    entries = <SukoonFairnessComparisonEntryV38>[
      for (int i = 0; i < ranked.length; i++)
        SukoonFairnessComparisonEntryV38(
          rank: i + 1,
          eventLabelAr: ranked[i].eventLabelAr,
          giniPermille: ranked[i].giniPermille,
          spreadPermilleOfBase: ranked[i].spreadPermilleOfBase,
          spreadPiastres: ranked[i].spreadPiastres,
          consentRatePermille: ranked[i].consentRatePermille,
          thresholdPermille: ranked[i].thresholdPermille,
          rosterCount: ranked[i].rosterCount,
          pricedCount: ranked[i].pricedCount,
          refusedCount: ranked[i].refusedCount,
          aboveBasePermille: ranked[i].aboveBasePermille,
          collectiveActive: ranked[i].collectiveActive,
          deltaGiniVsFairestPermille:
              ranked[i].giniPermille - fairest.giniPermille,
          deltaSpreadVsFairestPermille:
              ranked[i].spreadPermilleOfBase - fairest.spreadPermilleOfBase,
          deltaConsentVsFairestPermille:
              ranked[i].consentRatePermille - fairest.consentRatePermille,
          explanationAr:
              'المركز ${_arabicDigits(i + 1)}: '
              '«${ranked[i].eventLabelAr}» جيني '
              '${_arabicDigits(ranked[i].giniPermille)}‰ '
              '(+${_arabicDigits(ranked[i].giniPermille - fairest.giniPermille)}‰ '
              'عن الأعدل)، فرق أسعار '
              '${_percentLabel(ranked[i].spreadPermilleOfBase)} '
              'من الأساس، موافقة '
              '${_percentLabel(ranked[i].consentRatePermille)} '
              'من جمهور ${_arabicDigits(ranked[i].rosterCount)} '
              'بعتبة ${_percentLabel(ranked[i].thresholdPermille)}، '
              '${_percentLabel(ranked[i].aboveBasePermille)} '
              'دفعوا فوق الأساس.',
        ),
    ];
    final String verdictAr =
        'الأعدل بالأرقام «${fairest.eventLabelAr}»: جيني '
        '${_arabicDigits(fairest.giniPermille)}‰ وفرق أسعار '
        '${_percentLabel(fairest.spreadPermilleOfBase)} من '
        'الأساس وموافقة ${_percentLabel(fairest.consentRatePermille)} '
        'من جمهور ${_arabicDigits(fairest.rosterCount)}. '
        'الأقل عدلًا «${leastFair.eventLabelAr}» بجيني '
        '${_arabicDigits(leastFair.giniPermille)}‰ '
        '(فرق ${_arabicDigits(giniRange)}‰). أوسع فرق أسعار في '
        '«${widest.eventLabelAr}» '
        '(${_percentLabel(widest.spreadPermilleOfBase)} من '
        'الأساس)، وأعلى موافقة في '
        '«${highestConsent.eventLabelAr}» '
        '(${_percentLabel(highestConsent.consentRatePermille)}). '
        'الترتيب بجيني أقل الأول، وبعده فرق أضيق، وبعده موافقة '
        'أعلى — قاعدة معلنة، والأرقام كلها قدام الجمهور من غير '
        'أسماء ولا معرّفات أعضاء، فالحكم الأخير ليهم.';
    return SukoonFairnessComparisonV38._(
      entries: List<SukoonFairnessComparisonEntryV38>.unmodifiable(entries),
      fairestLabelAr: fairest.eventLabelAr,
      leastFairLabelAr: leastFair.eventLabelAr,
      widestSpreadLabelAr: widest.eventLabelAr,
      highestConsentLabelAr: highestConsent.eventLabelAr,
      giniRangePermille: giniRange,
      practicallyTied: tied,
      cautionsAr: List<String>.unmodifiable(cautions),
      verdictAr: verdictAr,
    );
  }

  /// Ranked fairest-first.
  final List<SukoonFairnessComparisonEntryV38> entries;
  final String fairestLabelAr;
  final String leastFairLabelAr;
  final String widestSpreadLabelAr;
  final String highestConsentLabelAr;
  final int giniRangePermille;

  /// Gini range ≤ ١٠‰: declared a practical tie.
  final bool practicallyTied;
  final List<String> cautionsAr;
  final String verdictAr;

  String get summaryAr =>
      'مقارنة عدالة ${_arabicDigits(entries.length)} أحداث: '
      'الأعدل «$fairestLabelAr»'
      '${practicallyTied ? ' (تعادل عملي في الجيني)' : ''}، '
      'أوسع فرق «$widestSpreadLabelAr»، أعلى موافقة '
      '«$highestConsentLabelAr» — من غير أسماء.';

  List<String> get copyLines => <String>[
    'عدالة الأسعار بين الأحداث — من غير أسماء',
    summaryAr,
    verdictAr,
    for (final SukoonFairnessComparisonEntryV38 entry in entries)
      entry.explanationAr,
    ...cautionsAr,
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV38Version,
    'kind': 'sukoon-fairness-comparison',
    'fairestLabelAr': fairestLabelAr,
    'leastFairLabelAr': leastFairLabelAr,
    'widestSpreadLabelAr': widestSpreadLabelAr,
    'highestConsentLabelAr': highestConsentLabelAr,
    'giniRangePermille': giniRangePermille,
    'practicallyTied': practicallyTied,
    'entries': entries
        .map((SukoonFairnessComparisonEntryV38 e) => e.toJson())
        .toList(),
    'cautionsAr': cautionsAr,
    'verdictAr': verdictAr,
  };

  /// Deterministic audit export, aggregates and event labels
  /// only — no member names or ids exist in it.
  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  String exportText() {
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-fairness-comparison v$sukoonSmartV38Version')
      ..writeln(
        '# ranking=gini-asc,spread-asc,consent-desc,label '
        'giniRangePermille=$giniRangePermille '
        'practicallyTied=$practicallyTied no-member-ids',
      )
      ..writeln(verdictAr);
    for (final SukoonFairnessComparisonEntryV38 e in entries) {
      out.writeln(
        'EVENT rank=${e.rank} label=${_escapeTextField(e.eventLabelAr)} '
        'giniPermille=${e.giniPermille} '
        'spreadPermilleOfBase=${e.spreadPermilleOfBase} '
        'spreadPiastres=${e.spreadPiastres} '
        'consentRatePermille=${e.consentRatePermille} '
        'thresholdPermille=${e.thresholdPermille} '
        'roster=${e.rosterCount} priced=${e.pricedCount} '
        'refused=${e.refusedCount} '
        'aboveBasePermille=${e.aboveBasePermille} '
        'collectiveActive=${e.collectiveActive} '
        'deltaGiniVsFairest=${e.deltaGiniVsFairestPermille} '
        'deltaSpreadVsFairest=${e.deltaSpreadVsFairestPermille} '
        'deltaConsentVsFairest=${e.deltaConsentVsFairestPermille}',
      );
    }
    for (final String caution in cautionsAr) {
      out.writeln('CAUTION ${_escapeTextField(caution)}');
    }
    return out.toString();
  }
}

// ===========================================================================
// Sample / demo factory data + Arabic summary strings for screens
// ===========================================================================

/// Deterministic sample data for screens and demos. Every
/// figure is produced by the real engines above from stated
/// sample inputs — declared sample data, never presented as a
/// real user, song or audience.
class SukoonSmartSampleV38 {
  const SukoonSmartSampleV38._();

  static const int sampleTodayDayIndex = 200;

  /// Island-leaning morning history: the island gets opened,
  /// the voice gets dismissed/ignored, plus one urgent event
  /// that must not teach anything.
  static List<SukoonMorningChannelEventV38> morningEvents() =>
      <SukoonMorningChannelEventV38>[
        for (int d = 193; d <= 199; d++)
          SukoonMorningChannelEventV38(
            dayIndex: d,
            minuteOfDay: 465,
            kind: SukoonMorningChannelEventKindV38.islandOpened,
          ),
        const SukoonMorningChannelEventV38(
          dayIndex: 196,
          minuteOfDay: 470,
          kind: SukoonMorningChannelEventKindV38.islandIgnored,
        ),
        for (final int d in <int>[194, 197, 199])
          SukoonMorningChannelEventV38(
            dayIndex: d,
            minuteOfDay: 465,
            kind: SukoonMorningChannelEventKindV38.voiceDismissed,
          ),
        for (final int d in <int>[195, 198])
          SukoonMorningChannelEventV38(
            dayIndex: d,
            minuteOfDay: 465,
            kind: SukoonMorningChannelEventKindV38.voiceIgnored,
          ),
        const SukoonMorningChannelEventV38(
          dayIndex: 199,
          minuteOfDay: 180,
          kind: SukoonMorningChannelEventKindV38.voiceHeard,
          urgent: true,
        ),
      ];

  static SukoonMorningChannelProfileV38 morningProfile() =>
      const SukoonMorningChannelLearnerV38().learn(
        events: morningEvents(),
        todayDayIndex: sampleTodayDayIndex,
      );

  static SukoonQuietHoursV36 sampleQuietHours() => const SukoonQuietHoursV36(
    startMinuteOfDay: 22 * 60,
    endMinuteOfDay: 7 * 60,
  );

  /// Eight-line group song, four available singers and one
  /// declared unavailable, Sara carrying measured alignment
  /// words and the rest labelled line-span estimates.
  static SukoonGroupKaraokeDistributionV37 karaokeDistribution() {
    const List<SukoonGroupSingerV37> singers = <SukoonGroupSingerV37>[
      SukoonGroupSingerV37(singerId: 'sara', labelAr: 'سارة'),
      SukoonGroupSingerV37(singerId: 'omar', labelAr: 'عمر'),
      SukoonGroupSingerV37(singerId: 'laila', labelAr: 'ليلى'),
      SukoonGroupSingerV37(singerId: 'nour', labelAr: 'نور'),
      SukoonGroupSingerV37(
        singerId: 'karim',
        labelAr: 'كريم',
        available: false,
      ),
    ];
    final List<SukoonGroupLineInputV37> lines = <SukoonGroupLineInputV37>[
      for (int i = 0; i < 8; i++)
        SukoonGroupLineInputV37(
          lineIndex: i,
          text: 'سطر الغنا رقم ${i + 1} يا ليل يا عين',
          startMs: i * 4000,
          endMs: i * 4000 + 3600,
          kind: i == 3 || i == 7
              ? SukoonGroupLineKindV37.chorus
              : SukoonGroupLineKindV37.verse,
        ),
    ];
    SukoonSingerAlignmentReportV36 report(
      String singerId,
      String labelAr,
      bool measured,
    ) {
      final List<SukoonSingerAlignedWordV36> words =
          <SukoonSingerAlignedWordV36>[];
      if (measured) {
        for (final SukoonGroupLineInputV37 line in lines) {
          final List<String> lineWords = line.words;
          final int span = line.endMs - line.startMs;
          for (int w = 0; w < lineWords.length; w++) {
            final int start = line.startMs + span * w ~/ lineWords.length;
            final int end = line.startMs + span * (w + 1) ~/ lineWords.length;
            words.add(
              SukoonSingerAlignedWordV36(
                singerId: singerId,
                text: lineWords[w],
                lineIndex: line.lineIndex,
                wordIndex: w,
                startMs: start,
                endMs: end,
                expectedStartMs: start,
                source: SukoonSingerWordSourceV36.measuredPulse,
                confidencePermille: 900,
                matchedPulseMs: start,
                explanationAr: 'كلمة عينة مقاسة من نبضة معلنة.',
              ),
            );
          }
        }
      }
      return SukoonSingerAlignmentReportV36(
        singerId: singerId,
        labelAr: labelAr,
        words: words,
        rejectedPulses: const <SukoonRejectedPulseV36>[],
        offsetMs: 0,
        driftPermille: 0,
        driftMsPerMinute: 0,
        driftMeasured: measured,
        confidencePermille: measured ? 900 : 0,
        explanationAr: measured
            ? 'محاذاة عينة مقاسة لسارة.'
            : 'مفيش محاذاة عينة للمغني ده — توقيتاته تقدير من '
                  'حدود السطور ومعلن.',
      );
    }

    return const SukoonGroupKaraokeRoleDistributorV37().distribute(
      titleAr: 'أغنية العينة الجماعية',
      lines: lines,
      singers: singers,
      alignment: SukoonMultiSingerKaraokeV36(
        titleAr: 'أغنية العينة الجماعية',
        singers: <SukoonSingerAlignmentReportV36>[
          report('sara', 'سارة', true),
          report('omar', 'عمر', false),
          report('laila', 'ليلى', false),
          report('nour', 'نور', false),
          report('karim', 'كريم', false),
        ],
        explanationAr: 'محاذاة عينة معلنة للعرض.',
      ),
    );
  }

  /// The sample distribution taken live: Omar is switched to
  /// lead mid-line (deferred to the boundary, declared), Sara
  /// becomes unavailable and her harmony lines auto-reassign,
  /// then Nour takes the lead for the closing lines.
  static SukoonLiveKaraokeSessionV38 karaokeSession() {
    final SukoonLiveKaraokeSessionV38 session = SukoonLiveKaraokeSessionV38(
      distribution: karaokeDistribution(),
    );
    session.switchRole(
      singerId: 'omar',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 9000,
    );
    session.markUnavailable(singerId: 'sara', atMs: 17000);
    session.switchRole(
      singerId: 'nour',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 21000,
    );
    return session;
  }

  static SukoonDeclaredPriceBoundsV36 sampleBounds() =>
      const SukoonDeclaredPriceBoundsV36(
        basePiastres: 10000,
        floorPiastres: 8000,
        ceilingPiastres: 13000,
      );

  static List<String> _roster(String prefix, int count) => <String>[
    for (int i = 1; i <= count; i++) '$prefix-${i.toString().padLeft(3, '0')}',
  ];

  /// Small room: ١٢ audience, ٨٠٪ threshold, ١٠ consenters —
  /// gate just opens, consenters move, two pay base.
  static SukoonAdaptiveCollectivePricingV38 smallRoomPricing() {
    final List<String> roster = _roster('small-member', 12);
    final SukoonAdaptiveCollectivePricingV38 pricing =
        SukoonAdaptiveCollectivePricingV38(
          bounds: sampleBounds(),
          rosterMemberIds: roster,
          schedule: SukoonAdaptiveThresholdScheduleV38.standard(),
          declaredAtMinute: 0,
        );
    for (int i = 0; i < 10; i++) {
      pricing.grant(memberId: roster[i], atMinute: 10 + i);
    }
    return pricing;
  }

  /// Theatre: ٢٠٠ audience, ٦٠٪ threshold, ١٣٠ consenters.
  static SukoonAdaptiveCollectivePricingV38 theatrePricing() {
    final List<String> roster = _roster('theatre-member', 200);
    final SukoonAdaptiveCollectivePricingV38 pricing =
        SukoonAdaptiveCollectivePricingV38(
          bounds: sampleBounds(),
          rosterMemberIds: roster,
          schedule: SukoonAdaptiveThresholdScheduleV38.standard(),
          declaredAtMinute: 0,
        );
    for (int i = 0; i < 130; i++) {
      pricing.grant(memberId: roster[i], atMinute: 10 + i);
    }
    return pricing;
  }

  /// Two sample events quoted at the same demand, compared.
  static SukoonFairnessComparisonV38 fairnessComparison() {
    final SukoonAdaptiveCollectivePricingV38 small = smallRoomPricing();
    final SukoonAdaptiveCollectivePricingV38 theatre = theatrePricing();
    return SukoonFairnessComparisonV38.compare(
      events: <SukoonFairnessEventReportV38>[
        small.fairnessEventReport(
          eventLabelAr: 'قاعة صغيرة (عينة)',
          quotes: small.quoteAudience(
            memberIds: small.rosterMemberIds,
            atMinute: 100,
            demandPermille: 900,
            waitlistLength: 5,
          ),
          atMinute: 100,
        ),
        theatre.fairnessEventReport(
          eventLabelAr: 'مسرح (عينة)',
          quotes: theatre.quoteAudience(
            memberIds: theatre.rosterMemberIds,
            atMinute: 100,
            demandPermille: 900,
            waitlistLength: 5,
          ),
          atMinute: 100,
        ),
      ],
    );
  }

  /// Arabic summary lines for a v38 smart screen, every figure
  /// computed live from the sample factories above.
  static List<String> summaryLinesAr() {
    final SukoonMorningChannelProfileV38 profile = morningProfile();
    final SukoonQuietHoursV36 quiet = sampleQuietHours();
    final SukoonMorningChannelRecommendationV38 normal = profile.recommendAt(
      minuteOfDay: 465,
      quietHours: quiet,
    );
    final SukoonMorningChannelRecommendationV38 inQuiet = profile.recommendAt(
      minuteOfDay: 360,
      quietHours: quiet,
    );
    final SukoonMorningChannelRecommendationV38 urgent = profile.recommendAt(
      minuteOfDay: 360,
      quietHours: quiet,
      urgent: true,
    );
    final SukoonLiveKaraokeSessionV38 session = karaokeSession();
    final SukoonAdaptiveCollectivePricingV38 small = smallRoomPricing();
    final SukoonFairnessComparisonV38 comparison = fairnessComparison();
    return <String>[
      'سكون v38 الذكي — عينة معلنة، كل رقم محسوب من المحركات',
      profile.summaryAr,
      'بره الهدوء: ${normal.summaryAr}',
      'جوه الهدوء: ${inQuiet.summaryAr}',
      'عاجل: ${urgent.summaryAr}',
      session.summaryAr,
      small.summaryAr,
      comparison.summaryAr,
      comparison.verdictAr,
    ];
  }
}
