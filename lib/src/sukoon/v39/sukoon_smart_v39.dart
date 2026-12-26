// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v39 (smart) — the three v38 engines gain timing,
/// an audience, and a memory, under the same honesty rules:
///
///  * [SukoonMorningChannelTimingLearnerV39] keeps the v38
///    learned island-vs-voice channel and learns, per channel,
///    WHEN that channel is actually welcomed: only positive
///    reactions (island opened, voice heard) move a channel's
///    timing offset from the host's anchor minute, decayed by
///    the same stated ١٤-day half-life, clamped to a declared
///    −١٢٠..+١٨٠ minute band. A dismissal says the channel is
///    disliked, not when it should come, so it never moves an
///    offset — that limit is stated, not papered over.
///    [SukoonMorningChannelTimingPlannerV39] then plans each
///    channel at its own offset: the island is silent and may
///    land inside quiet hours, the voice never speaks inside
///    quiet (held to quiet's end, or skipped that morning
///    when the hold would cross midnight or pass the declared
///    latest voice minute), and urgent delivers BOTH channels
///    immediately at the host's now, offsets ignored — the one
///    declared bypass. A plan is a forecast: `isForecast` is
///    true and `applied` is false until a host adapter says
///    it delivered, through [SukoonMorningTimingDispatcherV39].
///  * [SukoonAudienceVoteKaraokeSessionV39] lets a silent
///    audience vote for a role switch during a live v38
///    session. Votes are silent (nothing is announced
///    mid-line, voter ids never appear in any export),
///    rate-limited per voter over a stated window, changeable
///    inside a round, and tallied only when the host closes
///    the round; the winner switches through the v38 session
///    at the next line boundary, never mid-line — this
///    session is boundary-only by construction. Ties break by
///    least current lead load, then roster order, declared.
///    Live per-singer lyrics export as LRC with every
///    estimated timing labelled `[estimated]` in the line
///    itself, measured timing only from the singer's own v36
///    alignment words.
///  * [SukoonFairnessLearnedPricingV39] makes the collective
///    consent threshold learn from past events' fairness —
///    Gini, price spread and consent rate from the anonymised
///    v38 fairness reports. Unfair history raises the bar
///    (more consent required before prices may move), fair
///    history with strong consent lowers it a stated step,
///    and low consent NEVER lowers it: a threshold is not a
///    tool for overriding an audience that did not consent.
///    The learned threshold is clamped LAST to the declared
///    per-mille bounds, exactly as prices are clamped last to
///    the declared cap, so it can never leave the published
///    band; previewing is a forecast (`applied=false`) that
///    changes nothing, applying rebuilds the v37 engine with
///    consent carried over and every step in the audit log.
///
/// Honest limits, stated where they bite: this library speaks
/// nothing, shows no island, counts no real audience and
/// captures no consent — hosts feed events, votes and consent
/// through adapters and inputs, and nothing here invents
/// network or audio behaviour. Learned offsets and thresholds
/// are decayed, bounded summaries of stated past numbers, not
/// knowledge of the user or the audience, and they refuse on
/// thin data instead of pretending. Money is integer
/// piastres, times integer minutes/milliseconds, shares,
/// confidence and thresholds integer per-mille.
///
/// Pure Dart: `dart:convert` plus the v36/v37/v38 smart
/// engines this file builds on. No Flutter, no packages, no
/// timers, no network, no file-system reads — every clock is
/// passed in.
library;

import 'dart:convert';

import '../v36/sukoon_smart_v36.dart';
import '../v37/sukoon_smart_v37.dart';
import '../v38/sukoon_smart_v38.dart';

/// Version stamp for v39 smart artifacts.
const String sukoonSmartV39Version = '39.0.0';

// Shared integer/Arabic helpers (file-local, v27–v38 voice) ---------------

int _clampInt(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

int _minuteOfDay(int minute) => ((minute % 1440) + 1440) % 1440;

/// Floor division for possibly-negative numerators, denominator > 0.
int _floorDiv(int numerator, int denominator) {
  assert(denominator > 0);
  if (numerator >= 0) return numerator ~/ denominator;
  return -((-numerator + denominator - 1) ~/ denominator);
}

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

/// Signed minute offset label: 25 → «+٢٥ دقيقة», −10 → «−١٠ دقيقة».
String _offsetLabel(int offsetMinutes) => offsetMinutes == 0
    ? 'من غير إزاحة'
    : '${offsetMinutes > 0 ? '+' : '−'}${_arabicDigits(offsetMinutes.abs())} دقيقة';

/// Piastres as Arabic pounds/piastres: 12345 → «١٢٣ جنيه و٤٥ قرش».
String _piastresLabel(int piastres) {
  final int pounds = piastres ~/ 100;
  final int rest = piastres % 100;
  if (pounds == 0) return '${_arabicDigits(rest)} قرش';
  if (rest == 0) return '${_arabicDigits(pounds)} جنيه';
  return '${_arabicDigits(pounds)} جنيه و${_arabicDigits(rest)} قرش';
}

/// Milliseconds as an LRC timestamp: 75400 → «[01:15.400]».
/// Machine format; digits stay Latin, as lyric players expect.
String _lrcTimestamp(int ms) {
  final int clamped = ms < 0 ? 0 : ms;
  final int minutes = clamped ~/ 60000;
  final int seconds = (clamped % 60000) ~/ 1000;
  final int millis = clamped % 1000;
  return '[${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}.'
      '${millis.toString().padLeft(3, '0')}]';
}

String _escapeTextField(String s) =>
    s.replaceAll('|', '/').replaceAll('\n', ' ').replaceAll('\r', ' ');

// ===========================================================================
// 1) Morning channel timing: a learned offset per channel, planned apart
// ===========================================================================

/// Where one channel's timing offset came from. Declared and
/// fallback offsets are never dressed as learning.
enum SukoonChannelOffsetSourceV39 {
  /// Learned from this channel's positive reactions.
  learned,

  /// Declared by the host for this plan, overriding learning.
  declared,

  /// Too little positive evidence: offset ٠, declared fallback.
  fallback,

  /// Urgent delivery: offsets are ignored entirely.
  urgent,
}

extension SukoonChannelOffsetSourceV39X on SukoonChannelOffsetSourceV39 {
  String get labelAr => switch (this) {
    SukoonChannelOffsetSourceV39.learned => 'متعلمة من ردود فعل القناة',
    SukoonChannelOffsetSourceV39.declared => 'معلنة من المضيف',
    SukoonChannelOffsetSourceV39.fallback => 'بديل معلن لقلة الأدلة',
    SukoonChannelOffsetSourceV39.urgent => 'عاجل — الإزاحات متجاهلة',
  };
}

/// One channel's learned timing: its offset from the anchor
/// minute, the evidence behind it, and the Arabic why. Only
/// positive reactions (opened/heard) move an offset; ignored
/// and dismissed events are counted and declared, and move
/// nothing — they say the channel is disliked, not when it
/// should arrive.
class SukoonChannelTimingOffsetV39 {
  const SukoonChannelTimingOffsetV39({
    required this.channel,
    required this.offsetMinutes,
    required this.rawOffsetMinutes,
    required this.clampedToBand,
    required this.source,
    required this.positiveEventCount,
    required this.negativeEventCount,
    required this.evidencePermille,
    required this.meanDeviationMinutes,
    required this.confidencePermille,
    required this.explanationAr,
  });

  /// The single channel this offset times: island or voice.
  final SukoonMorningChannelV38 channel;

  /// Minutes from the anchor, clamped to the declared band.
  final int offsetMinutes;

  /// The weighted mean before clamping, so the clamp is visible.
  final int rawOffsetMinutes;
  final bool clampedToBand;
  final SukoonChannelOffsetSourceV39 source;
  final int positiveEventCount;

  /// Ignored/dismissed events: counted, declared, never timed from.
  final int negativeEventCount;

  /// Sum of decay weights of positive events, per-mille of one
  /// fresh event.
  final int evidencePermille;

  /// Weighted mean distance of positive minutes from the offset.
  final int meanDeviationMinutes;

  /// Stated heuristic (evidence saturation × spread), per-mille.
  final int confidencePermille;
  final String explanationAr;

  bool get isLearned => source == SukoonChannelOffsetSourceV39.learned;

  String get labelAr =>
      channel == SukoonMorningChannelV38.island ? 'الجزيرة' : 'الصوت';

  String get summaryAr =>
      '$labelAr ${_offsetLabel(offsetMinutes)} من نقطة الارتكاز '
      '(${source.labelAr}، ثقة ${_percentLabel(confidencePermille)})';

  Map<String, Object?> toJson() => <String, Object?>{
    'channel': channel.name,
    'offsetMinutes': offsetMinutes,
    'rawOffsetMinutes': rawOffsetMinutes,
    'clampedToBand': clampedToBand,
    'source': source.name,
    'positiveEventCount': positiveEventCount,
    'negativeEventCount': negativeEventCount,
    'evidencePermille': evidencePermille,
    'meanDeviationMinutes': meanDeviationMinutes,
    'confidencePermille': confidencePermille,
    'explanationAr': explanationAr,
  };
}

/// The v38 learned channel plus a learned timing offset per
/// channel, around one host anchor minute (wake time, say).
class SukoonMorningChannelTimingProfileV39 {
  const SukoonMorningChannelTimingProfileV39({
    required this.channelProfile,
    required this.anchorMinuteOfDay,
    required this.islandTiming,
    required this.voiceTiming,
    required this.explanationAr,
  });

  /// The v38 island-vs-voice learning, unchanged underneath.
  final SukoonMorningChannelProfileV38 channelProfile;

  /// The minute offsets are measured from, ٠..١٤٣٩.
  final int anchorMinuteOfDay;
  final SukoonChannelTimingOffsetV39 islandTiming;
  final SukoonChannelTimingOffsetV39 voiceTiming;
  final String explanationAr;

  SukoonChannelTimingOffsetV39 timingFor(SukoonMorningChannelV38 channel) =>
      channel == SukoonMorningChannelV38.island ? islandTiming : voiceTiming;

  /// Island offset minus voice offset: positive means the
  /// island is welcomed later than the voice.
  int get offsetGapMinutes =>
      islandTiming.offsetMinutes - voiceTiming.offsetMinutes;

  String get summaryAr =>
      'توقيت قنوات الصبح حوالين ${_clockLabel(anchorMinuteOfDay)}: '
      '${channelProfile.summaryAr} ${islandTiming.summaryAr}، '
      '${voiceTiming.summaryAr}.';

  List<String> get copyLines => <String>[
    'كل قناة صباحية في وقتها المتعلم',
    summaryAr,
    explanationAr,
    'ساعات الهدوء ما بتتكسرش بالصوت أبدًا، والعاجل الاتنين فورًا.',
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'kind': 'sukoon-morning-channel-timing-profile',
    'anchorMinuteOfDay': anchorMinuteOfDay,
    'offsetGapMinutes': offsetGapMinutes,
    'channelProfile': channelProfile.toJson(),
    'islandTiming': islandTiming.toJson(),
    'voiceTiming': voiceTiming.toJson(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// Learns per-channel morning timing offsets on top of the v38
/// channel learner.
///
/// Stated rule (inspectable, integer math): the channel itself
/// is learned by [SukoonMorningChannelLearnerV38] unchanged.
/// Per channel, each non-urgent POSITIVE event (island opened,
/// voice heard) implies a preferred offset — its minute minus
/// the anchor, taken the short way around the clock
/// (−٧٢٠..+٧١٩) — weighted by the v38 ١٤-day half-life decay.
/// The offset is the weighted mean, clamped LAST to the
/// declared [minOffsetMinutes]..[maxOffsetMinutes] band, with
/// the raw mean and the clamp both declared. Ignored/dismissed
/// events are counted per channel and move nothing. A channel
/// with fewer than [minPositiveEvents] positive events or
/// less than [minEvidencePermille] decayed evidence refuses:
/// offset ٠ as a declared fallback, never dressed as learning.
/// Confidence = evidence saturation × spread factor, the v36
/// stated heuristic, per-mille. Future-dated events throw,
/// exactly as in v38; urgent events teach neither channel nor
/// timing and are set aside, declared in the v38 profile.
class SukoonMorningChannelTimingLearnerV39 {
  const SukoonMorningChannelTimingLearnerV39({
    this.channelLearner = const SukoonMorningChannelLearnerV38(),
    this.minPositiveEvents = 2,
    this.minEvidencePermille = 1000,
    this.minOffsetMinutes = -120,
    this.maxOffsetMinutes = 180,
  });

  final SukoonMorningChannelLearnerV38 channelLearner;
  final int minPositiveEvents;
  final int minEvidencePermille;

  /// Declared offset band: a channel may be welcomed at most
  /// two hours before the anchor and three hours after it.
  final int minOffsetMinutes;
  final int maxOffsetMinutes;

  /// Short-way signed difference `minute − anchor`, −٧٢٠..+٧١٩.
  static int circularOffsetMinutes(int minuteOfDay, int anchorMinuteOfDay) {
    int diff = _minuteOfDay(minuteOfDay) - _minuteOfDay(anchorMinuteOfDay);
    if (diff > 719) diff -= 1440;
    if (diff < -720) diff += 1440;
    return diff;
  }

  SukoonMorningChannelTimingProfileV39 learn({
    required List<SukoonMorningChannelEventV38> events,
    required int todayDayIndex,
    required int anchorMinuteOfDay,
  }) {
    if (minPositiveEvents <= 0 ||
        minEvidencePermille <= 0 ||
        minOffsetMinutes > 0 ||
        maxOffsetMinutes < 0 ||
        minOffsetMinutes < -720 ||
        maxOffsetMinutes > 719) {
      throw ArgumentError(
        'حدود تعلم التوقيت لازم تبقى سليمة: أحداث موجبة '
        '${_arabicDigits(minPositiveEvents)}، أدلة '
        '${_arabicDigits(minEvidencePermille)}‰، وشريط إزاحة '
        '${_arabicDigits(minOffsetMinutes)}..'
        '${_arabicDigits(maxOffsetMinutes)} دقيقة حوالين الصفر '
        'وجوه نص اليوم.',
      );
    }
    final int anchor = _minuteOfDay(anchorMinuteOfDay);
    // The v38 learner validates future dates and sets urgent aside.
    final SukoonMorningChannelProfileV38 channelProfile = channelLearner.learn(
      events: events,
      todayDayIndex: todayDayIndex,
    );

    SukoonChannelTimingOffsetV39 timingFor(SukoonMorningChannelV38 channel) {
      final String labelAr = channel == SukoonMorningChannelV38.island
          ? 'الجزيرة'
          : 'الصوت';
      int positive = 0;
      int negative = 0;
      int evidence = 0;
      int weightedOffsetSum = 0;
      final List<({int offset, int weight})> points =
          <({int offset, int weight})>[];
      for (final SukoonMorningChannelEventV38 event in events) {
        if (event.urgent || event.kind.channel != channel) continue;
        if (!event.kind.isPositive) {
          negative++;
          continue;
        }
        final int age = todayDayIndex - event.dayIndex;
        final int weight = SukoonMorningChannelLearnerV38.decayWeightPermille(
          age,
        );
        final int offset = circularOffsetMinutes(event.minuteOfDay, anchor);
        positive++;
        evidence += weight;
        weightedOffsetSum += offset * weight;
        points.add((offset: offset, weight: weight));
      }
      final bool refused =
          positive < minPositiveEvents || evidence < minEvidencePermille;
      final int rawOffset = evidence == 0
          ? 0
          : _roundDiv(weightedOffsetSum, evidence);
      int deviationSum = 0;
      for (final ({int offset, int weight}) point in points) {
        deviationSum += (point.offset - rawOffset).abs() * point.weight;
      }
      final int meanDeviation = evidence == 0
          ? 0
          : _roundDiv(deviationSum, evidence);
      final int sampleFactor = evidence == 0
          ? 0
          : evidence * 1000 ~/ (evidence + 3000);
      final int spreadFactor = _clampInt(1000 - meanDeviation * 10, 200, 1000);
      final int confidence = refused
          ? _clampInt(sampleFactor * 600 ~/ 1000, 0, 1000)
          : _clampInt(sampleFactor * spreadFactor ~/ 1000, 0, 950);
      if (refused) {
        return SukoonChannelTimingOffsetV39(
          channel: channel,
          offsetMinutes: 0,
          rawOffsetMinutes: rawOffset,
          clampedToBand: false,
          source: SukoonChannelOffsetSourceV39.fallback,
          positiveEventCount: positive,
          negativeEventCount: negative,
          evidencePermille: evidence,
          meanDeviationMinutes: meanDeviation,
          confidencePermille: confidence,
          explanationAr:
              'توقيت $labelAr لسه ما اتعلمش: '
              '${_arabicDigits(positive)} رد فعل موجب بأدلة '
              'فعالة ${_arabicDigits(evidence)}‰، والحد '
              '${_arabicDigits(minPositiveEvents)} حدث و'
              '${_arabicDigits(minEvidencePermille)}‰ — فالإزاحة '
              'صفر كبديل معلن حوالين ${_clockLabel(anchor)}، '
              'مش تعلم. و${_arabicDigits(negative)} حدث تجاهل/'
              'قفل اتعدّوا وما حرّكوش التوقيت: الرفض بيقول '
              'القناة مش محبوبة، مش بيقول تيجي امتى.',
        );
      }
      final int offset = _clampInt(
        rawOffset,
        minOffsetMinutes,
        maxOffsetMinutes,
      );
      final bool clamped = offset != rawOffset;
      return SukoonChannelTimingOffsetV39(
        channel: channel,
        offsetMinutes: offset,
        rawOffsetMinutes: rawOffset,
        clampedToBand: clamped,
        source: SukoonChannelOffsetSourceV39.learned,
        positiveEventCount: positive,
        negativeEventCount: negative,
        evidencePermille: evidence,
        meanDeviationMinutes: meanDeviation,
        confidencePermille: confidence,
        explanationAr:
            'توقيت $labelAr اتعلم من ${_arabicDigits(positive)} '
            'رد فعل موجب (أدلة فعالة ${_arabicDigits(evidence)}‰ '
            'بعد اضمحلال نص عمر ١٤ يوم، ومتوسط انحراف '
            '${_arabicDigits(meanDeviation)} دقيقة): الإزاحة '
            '${_offsetLabel(offset)} من ${_clockLabel(anchor)} '
            'يعني ${_clockLabel(anchor + offset)}'
            '${clamped ? ' — المتوسط الخام كان ${_offsetLabel(rawOffset)} واتثبت آخر خطوة جوه الشريط المعلن ${_arabicDigits(minOffsetMinutes)}..${_arabicDigits(maxOffsetMinutes)} دقيقة' : ''}'
            '، بثقة ${_percentLabel(confidence)}. '
            'و${_arabicDigits(negative)} حدث تجاهل/قفل اتعدّوا '
            'وما حرّكوش التوقيت.',
      );
    }

    final SukoonChannelTimingOffsetV39 islandTiming = timingFor(
      SukoonMorningChannelV38.island,
    );
    final SukoonChannelTimingOffsetV39 voiceTiming = timingFor(
      SukoonMorningChannelV38.voice,
    );
    return SukoonMorningChannelTimingProfileV39(
      channelProfile: channelProfile,
      anchorMinuteOfDay: anchor,
      islandTiming: islandTiming,
      voiceTiming: voiceTiming,
      explanationAr:
          '${channelProfile.explanationAr} '
          '${islandTiming.explanationAr} ${voiceTiming.explanationAr} '
          'الفرق بين إزاحتي القناتين '
          '${_arabicDigits((islandTiming.offsetMinutes - voiceTiming.offsetMinutes).abs())} '
          'دقيقة — كل قناة بتتجدول في وقتها، مش الاتنين في '
          'لحظة واحدة بالعافية.',
    );
  }
}

/// What happens to one channel's planned delivery.
enum SukoonChannelDeliveryDispositionV39 {
  /// At its offset minute, outside quiet hours.
  scheduled,

  /// Island inside quiet hours: silent pill, quiet unbroken.
  scheduledSilentInQuiet,

  /// Voice candidate inside quiet: held to quiet's end.
  heldByQuiet,

  /// Holding the voice would cross midnight or pass the
  /// declared latest voice minute: skipped that morning,
  /// declared — never spoken inside quiet to avoid the skip.
  skippedByQuiet,

  /// Urgent: immediate, offsets and quiet bypassed, declared.
  urgentImmediate,
}

extension SukoonChannelDeliveryDispositionV39X
    on SukoonChannelDeliveryDispositionV39 {
  String get labelAr => switch (this) {
    SukoonChannelDeliveryDispositionV39.scheduled => 'في وقتها المتعلم',
    SukoonChannelDeliveryDispositionV39.scheduledSilentInQuiet =>
      'جزيرة صامتة جوه الهدوء',
    SukoonChannelDeliveryDispositionV39.heldByQuiet =>
      'الصوت مستني نهاية الهدوء',
    SukoonChannelDeliveryDispositionV39.skippedByQuiet =>
      'الصوت اتلغى النهاردة عشان الهدوء',
    SukoonChannelDeliveryDispositionV39.urgentImmediate => 'عاجل — فورًا',
  };

  bool get willDeliver =>
      this != SukoonChannelDeliveryDispositionV39.skippedByQuiet;
}

/// One channel's planned delivery in a morning timing plan.
/// A forecast entry: nothing here has been delivered until a
/// host adapter accepts it through the dispatcher.
class SukoonMorningChannelDeliveryV39 {
  const SukoonMorningChannelDeliveryV39({
    required this.channel,
    required this.anchorMinuteOfDay,
    required this.offsetMinutes,
    required this.offsetSource,
    required this.candidateMinuteOfDay,
    required this.candidateDayOffset,
    required this.deliveryMinuteOfDay,
    required this.deliveryDayOffset,
    required this.disposition,
    required this.immediate,
    required this.heldMinutes,
    required this.quietViolated,
    required this.explanationAr,
  });

  /// Island or voice — one delivery per single channel.
  final SukoonMorningChannelV38 channel;
  final int anchorMinuteOfDay;
  final int offsetMinutes;
  final SukoonChannelOffsetSourceV39 offsetSource;

  /// Anchor + offset, before quiet rules.
  final int candidateMinuteOfDay;

  /// −١/٠/+١ when the offset crosses midnight from the anchor.
  final int candidateDayOffset;

  /// After quiet rules; null only when skipped by quiet.
  final int? deliveryMinuteOfDay;
  final int deliveryDayOffset;
  final SukoonChannelDeliveryDispositionV39 disposition;

  /// True only for urgent: no offset, no waiting.
  final bool immediate;

  /// Minutes the voice waited for quiet's end; ٠ otherwise.
  final int heldMinutes;

  /// Always false: quiet is never broken. Urgent is the one
  /// declared bypass and carries [immediate] plus its
  /// disposition visibly, exactly as v38 keeps this false.
  final bool quietViolated;
  final String explanationAr;

  bool get willDeliver => disposition.willDeliver;
  bool get isVoice => channel == SukoonMorningChannelV38.voice;

  String get labelAr => isVoice ? 'الصوت' : 'الجزيرة';

  /// Absolute delivery minute from the anchor day's midnight,
  /// for ordering; null when skipped.
  int? get absoluteDeliveryMinute => deliveryMinuteOfDay == null
      ? null
      : deliveryDayOffset * 1440 + deliveryMinuteOfDay!;

  String get summaryAr =>
      '$labelAr ${disposition.labelAr}'
      '${deliveryMinuteOfDay == null ? '' : ' الساعة ${_clockLabel(deliveryMinuteOfDay!)}'}'
      '${deliveryDayOffset != 0 && deliveryMinuteOfDay != null ? ' (${deliveryDayOffset > 0 ? 'تاني يوم' : 'اليوم اللي قبله'})' : ''}'
      ' — إزاحة ${_offsetLabel(offsetMinutes)} '
      '(${offsetSource.labelAr})';

  Map<String, Object?> toJson() => <String, Object?>{
    'channel': channel.name,
    'anchorMinuteOfDay': anchorMinuteOfDay,
    'offsetMinutes': offsetMinutes,
    'offsetSource': offsetSource.name,
    'candidateMinuteOfDay': candidateMinuteOfDay,
    'candidateDayOffset': candidateDayOffset,
    'deliveryMinuteOfDay': deliveryMinuteOfDay,
    'deliveryDayOffset': deliveryDayOffset,
    'disposition': disposition.name,
    'immediate': immediate,
    'heldMinutes': heldMinutes,
    'quietViolated': quietViolated,
    'willDeliver': willDeliver,
    'explanationAr': explanationAr,
  };
}

/// One morning's per-channel timing plan. Always a forecast:
/// [isForecast] is true and [applied] is false — delivering
/// is the host adapter's act, reported by the dispatcher,
/// never claimed by the plan itself.
class SukoonMorningChannelTimingPlanV39 {
  const SukoonMorningChannelTimingPlanV39({
    required this.learnedChannel,
    required this.refusedLowData,
    required this.urgent,
    required this.anchorMinuteOfDay,
    required this.quietHours,
    required this.deliveries,
    required this.explanationAr,
  });

  /// Null when v38 channel learning refused for low data.
  final SukoonMorningChannelV38? learnedChannel;
  final bool refusedLowData;
  final bool urgent;
  final int anchorMinuteOfDay;
  final SukoonQuietHoursV36 quietHours;

  /// One entry per scheduled single channel, in delivery
  /// order (skipped voice last). Urgent always has both.
  final List<SukoonMorningChannelDeliveryV39> deliveries;
  final String explanationAr;

  bool get isForecast => true;
  bool get applied => false;
  bool get quietViolated =>
      deliveries.any((SukoonMorningChannelDeliveryV39 d) => d.quietViolated);

  SukoonMorningChannelDeliveryV39? deliveryFor(
    SukoonMorningChannelV38 channel,
  ) {
    for (final SukoonMorningChannelDeliveryV39 d in deliveries) {
      if (d.channel == channel) return d;
    }
    return null;
  }

  String get summaryAr =>
      'خطة توقيت الصبح (توقع، لسه ما اتنفذتش) حوالين '
      '${_clockLabel(anchorMinuteOfDay)}: '
      '${deliveries.map((SukoonMorningChannelDeliveryV39 d) => d.summaryAr).join('؛ ')}.';

  List<String> get copyLines => <String>[
    'خطة توقيت قنوات الصبح — توقع معلن',
    summaryAr,
    explanationAr,
    'الخطة توقع (applied=false) لحد ما مضيف التوصيل يقبلها.',
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'kind': 'sukoon-morning-channel-timing-plan',
    'isForecast': isForecast,
    'applied': applied,
    'learnedChannel': learnedChannel?.name,
    'refusedLowData': refusedLowData,
    'urgent': urgent,
    'anchorMinuteOfDay': anchorMinuteOfDay,
    'quietHours': quietHours.toJson(),
    'quietViolated': quietViolated,
    'deliveries': deliveries
        .map((SukoonMorningChannelDeliveryV39 d) => d.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  String exportText() {
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-morning-channel-timing-plan v$sukoonSmartV39Version')
      ..writeln(
        '# forecast=true applied=false urgent=$urgent '
        'refusedLowData=$refusedLowData '
        'anchorMinute=$anchorMinuteOfDay quiet=${quietHours.labelAr}',
      );
    for (final SukoonMorningChannelDeliveryV39 d in deliveries) {
      out.writeln(
        'DELIVERY channel=${d.channel.name} offset=${d.offsetMinutes} '
        'source=${d.offsetSource.name} '
        'candidate=${d.candidateMinuteOfDay} '
        'candidateDayOffset=${d.candidateDayOffset} '
        'delivery=${d.deliveryMinuteOfDay ?? '-'} '
        'deliveryDayOffset=${d.deliveryDayOffset} '
        'disposition=${d.disposition.name} immediate=${d.immediate} '
        'heldMinutes=${d.heldMinutes} quietViolated=${d.quietViolated}',
      );
    }
    return out.toString();
  }
}

/// Plans one morning from a learned timing profile.
///
/// Stated rules, applied in this order and absolutely:
/// urgent first — both channels immediately at the host's
/// now minute, offsets ignored, through quiet and through a
/// refused profile alike. Otherwise the scheduled channels
/// are the v38 learned channel (island / voice / both), or
/// both as a declared fallback when learning refused. Each
/// channel lands at anchor + its own offset (learned,
/// host-declared for this plan, or fallback ٠ — labelled).
/// Quiet last: the island is silent and may land inside
/// quiet, declared; the voice never speaks inside quiet —
/// held to quiet's end when that stays the same day and at
/// or before [latestVoiceMinuteOfDay], skipped that morning
/// otherwise, declared either way. The plan is a forecast;
/// only a host adapter delivers.
class SukoonMorningChannelTimingPlannerV39 {
  const SukoonMorningChannelTimingPlannerV39({
    this.latestVoiceMinuteOfDay = 11 * 60,
    this.minOffsetMinutes = -120,
    this.maxOffsetMinutes = 180,
  });

  /// A quiet-held voice landing after this minute is skipped.
  final int latestVoiceMinuteOfDay;

  /// Declared band host-declared offsets are clamped into.
  final int minOffsetMinutes;
  final int maxOffsetMinutes;

  SukoonMorningChannelTimingPlanV39 plan({
    required SukoonMorningChannelTimingProfileV39 profile,
    required SukoonQuietHoursV36 quietHours,
    int? anchorMinuteOfDay,
    bool urgent = false,
    int? nowMinuteOfDay,
    int? declaredIslandOffsetMinutes,
    int? declaredVoiceOffsetMinutes,
  }) {
    final int anchor = _minuteOfDay(
      anchorMinuteOfDay ?? profile.anchorMinuteOfDay,
    );
    final SukoonMorningChannelProfileV38 channelProfile =
        profile.channelProfile;
    if (urgent) {
      final int now = _minuteOfDay(nowMinuteOfDay ?? anchor);
      SukoonMorningChannelDeliveryV39 urgentDelivery(
        SukoonMorningChannelV38 channel,
      ) {
        final String labelAr = channel == SukoonMorningChannelV38.island
            ? 'الجزيرة'
            : 'الصوت';
        return SukoonMorningChannelDeliveryV39(
          channel: channel,
          anchorMinuteOfDay: anchor,
          offsetMinutes: 0,
          offsetSource: SukoonChannelOffsetSourceV39.urgent,
          candidateMinuteOfDay: now,
          candidateDayOffset: 0,
          deliveryMinuteOfDay: now,
          deliveryDayOffset: 0,
          disposition: SukoonChannelDeliveryDispositionV39.urgentImmediate,
          immediate: true,
          heldMinutes: 0,
          quietViolated: false,
          explanationAr:
              'عاجل: $labelAr فورًا الساعة ${_clockLabel(now)} — '
              'العاجل بيوصل بالقناتين مع بعض وما بيستشيرش '
              'التعلم ولا الإزاحات ولا ساعات الهدوء '
              '(${quietHours.labelAr}). ده الاستثناء الوحيد '
              'المعلن، والخطة لسه توقع لحد ما المضيف يوصل.',
        );
      }

      final List<SukoonMorningChannelDeliveryV39> deliveries =
          <SukoonMorningChannelDeliveryV39>[
            urgentDelivery(SukoonMorningChannelV38.island),
            urgentDelivery(SukoonMorningChannelV38.voice),
          ];
      return SukoonMorningChannelTimingPlanV39(
        learnedChannel: channelProfile.preferredChannel,
        refusedLowData: channelProfile.refusedLowData,
        urgent: true,
        anchorMinuteOfDay: anchor,
        quietHours: quietHours,
        deliveries: List<SukoonMorningChannelDeliveryV39>.unmodifiable(
          deliveries,
        ),
        explanationAr:
            'عاجل الساعة ${_clockLabel(now)}: الجزيرة والصوت '
            'مع بعض فورًا، إزاحات التوقيت المتعلمة متجاهلة '
            'وساعات الهدوء (${quietHours.labelAr}) متجاوزة '
            'بالاستثناء المعلن الوحيد — العاجل دايمًا بيوصل. '
            'الخطة توقع (applied=false) لحد ما محول المضيف '
            'يأكد التوصيل.',
      );
    }

    final SukoonMorningChannelV38 scheduled =
        channelProfile.preferredChannel ?? SukoonMorningChannelV38.both;
    final List<SukoonMorningChannelV38> channels = <SukoonMorningChannelV38>[
      if (scheduled.usesIsland) SukoonMorningChannelV38.island,
      if (scheduled.usesVoice) SukoonMorningChannelV38.voice,
    ];

    SukoonMorningChannelDeliveryV39 deliveryFor(
      SukoonMorningChannelV38 channel,
    ) {
      final bool isVoice = channel == SukoonMorningChannelV38.voice;
      final String labelAr = isVoice ? 'الصوت' : 'الجزيرة';
      final SukoonChannelTimingOffsetV39 learned = profile.timingFor(channel);
      final int? declared = isVoice
          ? declaredVoiceOffsetMinutes
          : declaredIslandOffsetMinutes;
      final int offset;
      final SukoonChannelOffsetSourceV39 source;
      final String offsetWhyAr;
      if (declared != null) {
        offset = _clampInt(declared, minOffsetMinutes, maxOffsetMinutes);
        source = SukoonChannelOffsetSourceV39.declared;
        offsetWhyAr =
            'إزاحة $labelAr معلنة من المضيف '
            '${_offsetLabel(offset)}'
            '${offset != declared ? ' (اتثبتت من ${_offsetLabel(declared)} جوه الشريط المعلن ${_arabicDigits(minOffsetMinutes)}..${_arabicDigits(maxOffsetMinutes)})' : ''} '
            '— إعلان مضيف، مش تعلم، وبتغطي المتعلمة '
            '${_offsetLabel(learned.offsetMinutes)} للخطة دي بس';
      } else {
        offset = learned.offsetMinutes;
        source = learned.source;
        offsetWhyAr =
            'إزاحة $labelAr ${_offsetLabel(offset)} '
            '(${source.labelAr}، ثقة '
            '${_percentLabel(learned.confidencePermille)})';
      }
      final int absoluteCandidate = anchor + offset;
      final int candidateDayOffset = _floorDiv(absoluteCandidate, 1440);
      final int candidate = _minuteOfDay(absoluteCandidate);
      final bool inQuiet = quietHours.isQuietAt(candidate);
      if (!isVoice) {
        return SukoonMorningChannelDeliveryV39(
          channel: channel,
          anchorMinuteOfDay: anchor,
          offsetMinutes: offset,
          offsetSource: source,
          candidateMinuteOfDay: candidate,
          candidateDayOffset: candidateDayOffset,
          deliveryMinuteOfDay: candidate,
          deliveryDayOffset: candidateDayOffset,
          disposition: inQuiet
              ? SukoonChannelDeliveryDispositionV39.scheduledSilentInQuiet
              : SukoonChannelDeliveryDispositionV39.scheduled,
          immediate: false,
          heldMinutes: 0,
          quietViolated: false,
          explanationAr:
              '$labelAr الساعة ${_clockLabel(candidate)}: '
              '$offsetWhyAr حوالين ${_clockLabel(anchor)}'
              '${inQuiet ? '، والوقت جوه ساعات الهدوء (${quietHours.labelAr}) بس الجزيرة صامتة فالهدوء ما اتكسرش — الصوت هو الممنوع جوه الهدوء' : '، بره ساعات الهدوء (${quietHours.labelAr})'}.',
        );
      }
      if (!inQuiet) {
        return SukoonMorningChannelDeliveryV39(
          channel: channel,
          anchorMinuteOfDay: anchor,
          offsetMinutes: offset,
          offsetSource: source,
          candidateMinuteOfDay: candidate,
          candidateDayOffset: candidateDayOffset,
          deliveryMinuteOfDay: candidate,
          deliveryDayOffset: candidateDayOffset,
          disposition: SukoonChannelDeliveryDispositionV39.scheduled,
          immediate: false,
          heldMinutes: 0,
          quietViolated: false,
          explanationAr:
              '$labelAr الساعة ${_clockLabel(candidate)}: '
              '$offsetWhyAr حوالين ${_clockLabel(anchor)}، '
              'والوقت بره ساعات الهدوء (${quietHours.labelAr}) '
              '— الهدوء ما اتكسرش.',
        );
      }
      final int wait = quietHours.minutesUntilQuietEnd(candidate);
      final int absoluteHeld = absoluteCandidate + wait;
      final int heldDayOffset = _floorDiv(absoluteHeld, 1440);
      final int held = _minuteOfDay(absoluteHeld);
      if (heldDayOffset != candidateDayOffset ||
          held > _minuteOfDay(latestVoiceMinuteOfDay)) {
        return SukoonMorningChannelDeliveryV39(
          channel: channel,
          anchorMinuteOfDay: anchor,
          offsetMinutes: offset,
          offsetSource: source,
          candidateMinuteOfDay: candidate,
          candidateDayOffset: candidateDayOffset,
          deliveryMinuteOfDay: null,
          deliveryDayOffset: candidateDayOffset,
          disposition: SukoonChannelDeliveryDispositionV39.skippedByQuiet,
          immediate: false,
          heldMinutes: wait,
          quietViolated: false,
          explanationAr:
              '$labelAr اتلغى النهاردة: $offsetWhyAr كان هيخليه '
              '${_clockLabel(candidate)} جوه ساعات الهدوء '
              '(${quietHours.labelAr})، ونهاية الهدوء '
              '${_clockLabel(held)}'
              '${heldDayOffset != candidateDayOffset ? ' تاني يوم' : ' بعد آخر وقت صوت مسموح ${_clockLabel(latestVoiceMinuteOfDay)}'} '
              '— الجزيرة توصل بصمت، والصوت ما بيكسرش الهدوء '
              'عشان يلحق، والإلغاء معلن مش صامت.',
        );
      }
      return SukoonMorningChannelDeliveryV39(
        channel: channel,
        anchorMinuteOfDay: anchor,
        offsetMinutes: offset,
        offsetSource: source,
        candidateMinuteOfDay: candidate,
        candidateDayOffset: candidateDayOffset,
        deliveryMinuteOfDay: held,
        deliveryDayOffset: heldDayOffset,
        disposition: SukoonChannelDeliveryDispositionV39.heldByQuiet,
        immediate: false,
        heldMinutes: wait,
        quietViolated: false,
        explanationAr:
            '$labelAr اتأجل من ${_clockLabel(candidate)} '
            'لـ${_clockLabel(held)}: $offsetWhyAr حوالين '
            '${_clockLabel(anchor)}، بس الوقت كان جوه ساعات '
            'الهدوء (${quietHours.labelAr}) فاستنى '
            '${_arabicDigits(wait)} دقيقة لنهايتها — الهدوء '
            'ما اتكسرش، والتأجيل معلن.',
      );
    }

    final List<SukoonMorningChannelDeliveryV39> deliveries =
        channels.map(deliveryFor).toList()..sort((
          SukoonMorningChannelDeliveryV39 a,
          SukoonMorningChannelDeliveryV39 b,
        ) {
          final int? aAbs = a.absoluteDeliveryMinute;
          final int? bAbs = b.absoluteDeliveryMinute;
          if (aAbs == null && bAbs == null) {
            return a.channel.index.compareTo(b.channel.index);
          }
          if (aAbs == null) return 1;
          if (bAbs == null) return -1;
          final int byTime = aAbs.compareTo(bAbs);
          if (byTime != 0) return byTime;
          return a.channel.index.compareTo(b.channel.index);
        });
    final String channelWhyAr = channelProfile.refusedLowData
        ? 'التعلم رفض يحكم في القناة لقلة البيانات فالبديل '
              'المعلن هو القناتين، كل واحدة بإزاحتها'
        : 'القناة المتعلمة «${scheduled.labelAr}» بثقة '
              '${_percentLabel(channelProfile.confidencePermille)}';
    return SukoonMorningChannelTimingPlanV39(
      learnedChannel: channelProfile.preferredChannel,
      refusedLowData: channelProfile.refusedLowData,
      urgent: false,
      anchorMinuteOfDay: anchor,
      quietHours: quietHours,
      deliveries: List<SukoonMorningChannelDeliveryV39>.unmodifiable(
        deliveries,
      ),
      explanationAr:
          'خطة توقيت حوالين ${_clockLabel(anchor)}: '
          '$channelWhyAr. '
          '${deliveries.map((SukoonMorningChannelDeliveryV39 d) => d.summaryAr).join('؛ ')}. '
          'ساعات الهدوء (${quietHours.labelAr}) ما اتكسرتش: '
          'الجزيرة صامتة والصوت يا بره الهدوء يا مستني نهايته '
          'يا ملغي ومعلن. الخطة توقع (applied=false) لحد ما '
          'محول المضيف يوصل ويأكد.',
    );
  }

  /// Simulation entry point: same forecast as [plan], named
  /// for what it is. A forecast never delivers anything.
  SukoonMorningChannelTimingPlanV39 forecast({
    required SukoonMorningChannelTimingProfileV39 profile,
    required SukoonQuietHoursV36 quietHours,
    int? anchorMinuteOfDay,
    bool urgent = false,
    int? nowMinuteOfDay,
    int? declaredIslandOffsetMinutes,
    int? declaredVoiceOffsetMinutes,
  }) => plan(
    profile: profile,
    quietHours: quietHours,
    anchorMinuteOfDay: anchorMinuteOfDay,
    urgent: urgent,
    nowMinuteOfDay: nowMinuteOfDay,
    declaredIslandOffsetMinutes: declaredIslandOffsetMinutes,
    declaredVoiceOffsetMinutes: declaredVoiceOffsetMinutes,
  );
}

/// Host-fed delivery adapter: the host shows the island and
/// speaks the voice; this library invents neither. Returning
/// false declares that channel undelivered — it is reported,
/// never silently retried or claimed.
abstract interface class SukoonHostMorningTimingAdapterV39 {
  bool deliver(SukoonMorningChannelDeliveryV39 delivery);
}

/// In-memory adapter for hosts' tests and demos: records what
/// it was asked to deliver, in order. Declared sample
/// behaviour, not a real island or voice.
class SukoonMockMorningTimingAdapterV39
    implements SukoonHostMorningTimingAdapterV39 {
  SukoonMockMorningTimingAdapterV39({
    Set<SukoonMorningChannelV38> failingChannels =
        const <SukoonMorningChannelV38>{},
  }) : failingChannels = Set<SukoonMorningChannelV38>.unmodifiable(
         failingChannels,
       );

  final Set<SukoonMorningChannelV38> failingChannels;
  final List<SukoonMorningChannelDeliveryV39> delivered =
      <SukoonMorningChannelDeliveryV39>[];
  final List<SukoonMorningChannelDeliveryV39> attempted =
      <SukoonMorningChannelDeliveryV39>[];

  @override
  bool deliver(SukoonMorningChannelDeliveryV39 delivery) {
    attempted.add(delivery);
    if (failingChannels.contains(delivery.channel)) return false;
    delivered.add(delivery);
    return true;
  }
}

/// Result of handing a forecast plan to a host adapter.
/// [applied] is true only when every deliverable channel was
/// accepted by the host; a skipped-by-quiet voice is declared
/// skipped, not counted as a failure or a delivery.
class SukoonMorningTimingDispatchResultV39 {
  const SukoonMorningTimingDispatchResultV39({
    required this.plan,
    required this.applied,
    required this.deliveredChannels,
    required this.failedChannels,
    required this.skippedChannels,
    required this.explanationAr,
  });

  final SukoonMorningChannelTimingPlanV39 plan;
  final bool applied;
  final List<SukoonMorningChannelV38> deliveredChannels;
  final List<SukoonMorningChannelV38> failedChannels;
  final List<SukoonMorningChannelV38> skippedChannels;
  final String explanationAr;

  String get summaryAr =>
      'تنفيذ خطة التوقيت: ${applied ? 'اتنفذت كاملة' : 'ما اتنفذتش كاملة'} '
      '— وصلت ${deliveredChannels.map((SukoonMorningChannelV38 c) => c.labelAr).join(' و')}'
      '${failedChannels.isEmpty ? '' : '، وفشلت ${failedChannels.map((SukoonMorningChannelV38 c) => c.labelAr).join(' و')}'}'
      '${skippedChannels.isEmpty ? '' : '، واتلغت بالهدوء ${skippedChannels.map((SukoonMorningChannelV38 c) => c.labelAr).join(' و')} (معلن)'}.';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'kind': 'sukoon-morning-timing-dispatch',
    'applied': applied,
    'planIsForecast': plan.isForecast,
    'planApplied': plan.applied,
    'deliveredChannels': deliveredChannels
        .map((SukoonMorningChannelV38 c) => c.name)
        .toList(),
    'failedChannels': failedChannels
        .map((SukoonMorningChannelV38 c) => c.name)
        .toList(),
    'skippedChannels': skippedChannels
        .map((SukoonMorningChannelV38 c) => c.name)
        .toList(),
    'plan': plan.toJson(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// Hands forecast plans to a host adapter, channel by channel
/// in plan order, and reports exactly what the host accepted.
class SukoonMorningTimingDispatcherV39 {
  const SukoonMorningTimingDispatcherV39();

  SukoonMorningTimingDispatchResultV39 dispatch({
    required SukoonMorningChannelTimingPlanV39 plan,
    required SukoonHostMorningTimingAdapterV39 adapter,
  }) {
    final List<SukoonMorningChannelV38> delivered = <SukoonMorningChannelV38>[];
    final List<SukoonMorningChannelV38> failed = <SukoonMorningChannelV38>[];
    final List<SukoonMorningChannelV38> skipped = <SukoonMorningChannelV38>[];
    for (final SukoonMorningChannelDeliveryV39 delivery in plan.deliveries) {
      if (!delivery.willDeliver) {
        skipped.add(delivery.channel);
        continue;
      }
      if (adapter.deliver(delivery)) {
        delivered.add(delivery.channel);
      } else {
        failed.add(delivery.channel);
      }
    }
    final bool applied = failed.isEmpty && delivered.isNotEmpty;
    return SukoonMorningTimingDispatchResultV39(
      plan: plan,
      applied: applied,
      deliveredChannels: List<SukoonMorningChannelV38>.unmodifiable(delivered),
      failedChannels: List<SukoonMorningChannelV38>.unmodifiable(failed),
      skippedChannels: List<SukoonMorningChannelV38>.unmodifiable(skipped),
      explanationAr:
          'الخطة كانت توقع (applied=false) واتسلمت لمحول '
          'المضيف: ${delivered.isEmpty ? 'مفيش قناة وصلت' : 'وصلت ${delivered.map((SukoonMorningChannelV38 c) => c.labelAr).join(' و')}'}'
          '${failed.isEmpty ? '' : '، والمضيف رفض/فشل في ${failed.map((SukoonMorningChannelV38 c) => c.labelAr).join(' و')} فاتعلنت فاشلة من غير إعادة صامتة ولا ادعاء توصيل'}'
          '${skipped.isEmpty ? '' : '، و${skipped.map((SukoonMorningChannelV38 c) => c.labelAr).join(' و')} كانت ملغية بالهدوء من الخطة نفسها فما اتبعتتش للمحول أصلًا'}. '
          '${applied ? 'كل اللي كان المفروض يوصل وصل، فالنتيجة applied=true.' : 'النتيجة applied=false: التنفيذ ما كملش زي الخطة، ومعلن.'}',
    );
  }
}

// ===========================================================================
// 2) Live karaoke: silent audience vote for a role switch at a boundary
// ===========================================================================

/// Why one audience vote was accepted or refused. Refusals
/// are results with Arabic reasons, logged without voter ids.
enum SukoonAudienceVoteOutcomeV39 {
  accepted,
  voteChanged,
  rateLimited,
  unknownSinger,
  invalidRole,
  emptyVoter,
  outOfOrder,
}

extension SukoonAudienceVoteOutcomeV39X on SukoonAudienceVoteOutcomeV39 {
  String get labelAr => switch (this) {
    SukoonAudienceVoteOutcomeV39.accepted => 'صوت اتقبل بصمت',
    SukoonAudienceVoteOutcomeV39.voteChanged => 'صوت اتغيّر بصمت',
    SukoonAudienceVoteOutcomeV39.rateLimited => 'مرفوض — حد التصويت',
    SukoonAudienceVoteOutcomeV39.unknownSinger => 'مرفوض — مغني مش موجود',
    SukoonAudienceVoteOutcomeV39.invalidRole => 'مرفوض — دور ما يتصوّتش عليه',
    SukoonAudienceVoteOutcomeV39.emptyVoter => 'مرفوض — مصوّت من غير معرّف',
    SukoonAudienceVoteOutcomeV39.outOfOrder => 'مرفوض — وقت راجع لورا',
  };

  bool get isAccepted =>
      this == SukoonAudienceVoteOutcomeV39.accepted ||
      this == SukoonAudienceVoteOutcomeV39.voteChanged;
}

/// Result of one silent vote, returned to the host caller
/// only. [announced] is always false: voting never interrupts
/// the song, and no export carries voter ids.
class SukoonAudienceVoteResultV39 {
  const SukoonAudienceVoteResultV39({
    required this.outcome,
    required this.singerId,
    required this.toRole,
    required this.atMs,
    required this.roundNumber,
    required this.votesForTarget,
    required this.totalVotesInRound,
    required this.retryAfterMs,
    required this.explanationAr,
  });

  final SukoonAudienceVoteOutcomeV39 outcome;
  final String singerId;
  final SukoonKaraokeRoleV37 toRole;
  final int atMs;
  final int roundNumber;

  /// Live tally for this singer+role after the attempt.
  final int votesForTarget;
  final int totalVotesInRound;

  /// For rate-limited votes: milliseconds until the voter may
  /// vote again under the stated window. Null otherwise.
  final int? retryAfterMs;
  final String explanationAr;

  bool get accepted => outcome.isAccepted;

  /// Votes are silent by construction.
  bool get announced => false;

  String get summaryAr =>
      '${outcome.labelAr}: «$singerId» ${toRole.labelAr} '
      '(${_arabicDigits(votesForTarget)} من '
      '${_arabicDigits(totalVotesInRound)} صوت في الجولة '
      '${_arabicDigits(roundNumber)}) — من غير إعلان.';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'outcome': outcome.name,
    'accepted': accepted,
    'announced': announced,
    'singerId': singerId,
    'toRole': toRole.name,
    'atMs': atMs,
    'roundNumber': roundNumber,
    'votesForTarget': votesForTarget,
    'totalVotesInRound': totalVotesInRound,
    'retryAfterMs': retryAfterMs,
    'explanationAr': explanationAr,
  };
}

/// One singer+role line in a vote tally: count and per-mille
/// share of the round. Aggregates only — no voter ids exist
/// in a tally to leak.
class SukoonAudienceVoteTallyEntryV39 {
  const SukoonAudienceVoteTallyEntryV39({
    required this.singerId,
    required this.labelAr,
    required this.toRole,
    required this.votes,
    required this.sharePermille,
  });

  final String singerId;
  final String labelAr;
  final SukoonKaraokeRoleV37 toRole;
  final int votes;
  final int sharePermille;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'labelAr': labelAr,
    'toRole': toRole.name,
    'votes': votes,
    'sharePermille': sharePermille,
  };
}

/// One append-only vote-session log entry. Deliberately has
/// no voter id field: the audience is silent and anonymous
/// in every record this library keeps.
class SukoonAudienceVoteLogEntryV39 {
  const SukoonAudienceVoteLogEntryV39({
    required this.sequence,
    required this.kindAr,
    required this.roundNumber,
    required this.singerId,
    required this.toRole,
    required this.atMs,
    required this.accepted,
    required this.explanationAr,
  });

  final int sequence;

  /// Stated kind label: vote / decision / forecast is never logged.
  final String kindAr;
  final int roundNumber;
  final String? singerId;
  final SukoonKaraokeRoleV37? toRole;
  final int atMs;
  final bool accepted;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'sequence': sequence,
    'kindAr': kindAr,
    'roundNumber': roundNumber,
    'singerId': singerId,
    'toRole': toRole?.name,
    'atMs': atMs,
    'accepted': accepted,
    'explanationAr': explanationAr,
  };
}

/// The decision when a voting round closes — or, with
/// [isForecast] true and [applied] false, what WOULD happen
/// if it closed now, computed without touching the session.
/// An applied decision switched the winner through the v38
/// session at a line boundary; [switchResult] carries the
/// boundary facts. A refused decision (no quorum, no votes,
/// or the v38 session refused the switch) changed no role
/// and says why.
class SukoonAudienceVoteDecisionV39 {
  const SukoonAudienceVoteDecisionV39({
    required this.roundNumber,
    required this.closedAtMs,
    required this.isForecast,
    required this.applied,
    required this.quorumMet,
    required this.totalVotes,
    required this.tally,
    required this.winnerSingerId,
    required this.winnerRole,
    required this.winnerVotes,
    required this.tieBroken,
    required this.effectiveLineIndex,
    required this.effectiveAtMs,
    required this.deferredToBoundary,
    required this.switchResult,
    required this.explanationAr,
  });

  final int roundNumber;
  final int closedAtMs;

  /// True for a simulation: nothing was switched or closed.
  final bool isForecast;

  /// True only when the winner's switch actually applied.
  final bool applied;
  final bool quorumMet;
  final int totalVotes;

  /// Ranked tally, winner first when there is one.
  final List<SukoonAudienceVoteTallyEntryV39> tally;
  final String? winnerSingerId;
  final SukoonKaraokeRoleV37? winnerRole;
  final int winnerVotes;

  /// True when the top count was shared and the stated
  /// tie-break (least lead load, then roster order) decided.
  final bool tieBroken;
  final int? effectiveLineIndex;
  final int? effectiveAtMs;
  final bool deferredToBoundary;
  final SukoonLiveSwitchResultV38? switchResult;
  final String explanationAr;

  String get summaryAr => winnerSingerId == null
      ? 'جولة التصويت ${_arabicDigits(roundNumber)}: '
            '${_arabicDigits(totalVotes)} صوت ومفيش فايز يتبدل '
            '— الأدوار زي ما هي${isForecast ? ' (توقع، applied=false)' : ''}.'
      : 'جولة التصويت ${_arabicDigits(roundNumber)}: '
            '«$winnerSingerId» ${winnerRole!.labelAr} بـ'
            '${_arabicDigits(winnerVotes)} من '
            '${_arabicDigits(totalVotes)} صوت'
            '${tieBroken ? ' (تعادل اتحسم بأقل حمل قيادة)' : ''}'
            '${applied
                ? ' واتبدل من السطر ${_arabicDigits((effectiveLineIndex ?? 0) + 1)} عند حد السطر'
                : isForecast
                ? ' — توقع بس، applied=false ومفيش دور اتغيّر'
                : ' — التبديل ما اتنفذش ومعلن ليه'}.';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'kind': 'sukoon-audience-vote-decision',
    'roundNumber': roundNumber,
    'closedAtMs': closedAtMs,
    'isForecast': isForecast,
    'applied': applied,
    'quorumMet': quorumMet,
    'totalVotes': totalVotes,
    'tally': tally
        .map((SukoonAudienceVoteTallyEntryV39 e) => e.toJson())
        .toList(),
    'winnerSingerId': winnerSingerId,
    'winnerRole': winnerRole?.name,
    'winnerVotes': winnerVotes,
    'tieBroken': tieBroken,
    'effectiveLineIndex': effectiveLineIndex,
    'effectiveAtMs': effectiveAtMs,
    'deferredToBoundary': deferredToBoundary,
    'switchResult': switchResult?.toJson(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// One live lyric cue for one singer, from the current
/// (post-vote) assignments. [timingMeasured] is true only
/// when the timing came from the singer's own measured v36
/// alignment words; line-span fallbacks are estimates and
/// say so in [timingSourceAr] and in the LRC line itself.
class SukoonLiveLyricCueV39 {
  const SukoonLiveLyricCueV39({
    required this.singerId,
    required this.lineIndex,
    required this.role,
    required this.startMs,
    required this.endMs,
    required this.text,
    required this.timingMeasured,
    required this.timingSourceAr,
  });

  final String singerId;
  final int lineIndex;
  final SukoonKaraokeRoleV37 role;
  final int startMs;
  final int endMs;
  final String text;
  final bool timingMeasured;
  final String timingSourceAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'singerId': singerId,
    'lineIndex': lineIndex,
    'role': role.name,
    'startMs': startMs,
    'endMs': endMs,
    'text': text,
    'timingMeasured': timingMeasured,
    'timingSourceAr': timingSourceAr,
  };
}

/// A live karaoke session with a silent audience vote.
///
/// Stated rules (inspectable, integer milliseconds): the
/// session wraps a boundary-only v38 live session built from
/// the v37 [distribution] — mid-line switching is not
/// offered here, so a vote can never cut a line. The
/// audience votes in rounds for one singer+role (lead /
/// harmony / rest; unison is a line property, not a vote).
/// One live vote per voter per round; voting again changes
/// it, declared. Rate limit: at most [maxVoteAttemptsPerWindow]
/// attempts per voter inside any [rateLimitWindowMs] window —
/// attempts, not just accepted votes, so spamming refusals
/// throttles too — with the retry delay stated. Votes are
/// silent: nothing is announced, results go to the host
/// caller, and no log or export carries a voter id. When
/// the host closes a round, the winner is the most-voted
/// singer+role; ties break by the singer's least current
/// lead load (words), then roster order, then role order
/// lead, harmony, rest — all declared. Below [quorumVotes]
/// total votes nobody switches. The winner switches through
/// the v38 session at the close minute, which defers to the
/// next line boundary; if v38 refuses (already that role,
/// unavailable, would strand a line) the decision declares
/// it and no role changes. Closing archives the round and
/// opens the next. [forecastDecision] simulates a close
/// without mutating anything: `isForecast=true`,
/// `applied=false`. Nothing here plays, records or mixes
/// audio, and no vote is invented — the host feeds them.
class SukoonAudienceVoteKaraokeSessionV39 {
  SukoonAudienceVoteKaraokeSessionV39({
    required SukoonGroupKaraokeDistributionV37 distribution,
    this.quorumVotes = 3,
    this.rateLimitWindowMs = 10000,
    this.maxVoteAttemptsPerWindow = 3,
  }) : session = SukoonLiveKaraokeSessionV38(distribution: distribution) {
    if (quorumVotes <= 0 ||
        rateLimitWindowMs <= 0 ||
        maxVoteAttemptsPerWindow <= 0) {
      throw ArgumentError(
        'حدود تصويت الجمهور لازم تبقى موجبة: نصاب '
        '${_arabicDigits(quorumVotes)} صوت، نافذة حد '
        '${_arabicDigits(rateLimitWindowMs)} مللي ثانية، '
        'ومحاولات ${_arabicDigits(maxVoteAttemptsPerWindow)} '
        'في النافذة.',
      );
    }
  }

  /// The boundary-only v38 live session votes switch through.
  /// Hosts may still mark availability on it directly; vote
  /// switches always land on line boundaries.
  final SukoonLiveKaraokeSessionV38 session;

  /// Minimum total votes in a round for anyone to switch.
  final int quorumVotes;

  /// Rate-limit window and per-voter attempt cap inside it.
  final int rateLimitWindowMs;
  final int maxVoteAttemptsPerWindow;

  int _roundNumber = 1;
  int _lastVoteAtMs = -1;
  final Map<String, ({String singerId, SukoonKaraokeRoleV37 role})> _liveVotes =
      <String, ({String singerId, SukoonKaraokeRoleV37 role})>{};
  final Map<String, List<int>> _attemptsByVoter = <String, List<int>>{};
  final List<SukoonAudienceVoteLogEntryV39> _log =
      <SukoonAudienceVoteLogEntryV39>[];
  final List<SukoonAudienceVoteDecisionV39> _decisions =
      <SukoonAudienceVoteDecisionV39>[];

  String get titleAr => session.titleAr;
  List<SukoonGroupSingerV37> get singers => session.singers;
  int get roundNumber => _roundNumber;
  int get liveVoteCount => _liveVotes.length;
  List<SukoonAudienceVoteLogEntryV39> get voteLog =>
      List<SukoonAudienceVoteLogEntryV39>.unmodifiable(_log);
  List<SukoonAudienceVoteDecisionV39> get decisions =>
      List<SukoonAudienceVoteDecisionV39>.unmodifiable(_decisions);

  String _labelOf(String singerId) => singers
      .firstWhere(
        (SukoonGroupSingerV37 s) => s.singerId == singerId,
        orElse: () =>
            SukoonGroupSingerV37(singerId: singerId, labelAr: singerId),
      )
      .labelAr;

  bool _isSinger(String singerId) =>
      singers.any((SukoonGroupSingerV37 s) => s.singerId == singerId);

  Map<String, int> _tallyCounts() {
    final Map<String, int> counts = <String, int>{};
    for (final ({String singerId, SukoonKaraokeRoleV37 role}) vote
        in _liveVotes.values) {
      final String key = '${vote.singerId}|${vote.role.name}';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  int _votesFor(String singerId, SukoonKaraokeRoleV37 role) =>
      _tallyCounts()['$singerId|${role.name}'] ?? 0;

  /// Ranked live tally of the open round, winner first by the
  /// stated rule. Aggregates only.
  List<SukoonAudienceVoteTallyEntryV39> get liveTally =>
      _rankedTally(_tallyCounts(), _liveVotes.length);

  List<SukoonAudienceVoteTallyEntryV39> _rankedTally(
    Map<String, int> counts,
    int total,
  ) {
    final Map<String, int> rosterOrder = <String, int>{
      for (int i = 0; i < singers.length; i++) singers[i].singerId: i,
    };
    final Map<String, int> leadWords = <String, int>{
      for (final SukoonSingerRoleLoadV37 load in session.loads)
        load.singerId: load.leadWords,
    };
    int roleRank(SukoonKaraokeRoleV37 role) => switch (role) {
      SukoonKaraokeRoleV37.lead => 0,
      SukoonKaraokeRoleV37.harmony => 1,
      SukoonKaraokeRoleV37.rest => 2,
      SukoonKaraokeRoleV37.unison => 3,
    };
    final List<({String singerId, SukoonKaraokeRoleV37 role, int votes})> rows =
        <({String singerId, SukoonKaraokeRoleV37 role, int votes})>[
          for (final MapEntry<String, int> entry in counts.entries)
            (
              singerId: entry.key.split('|').first,
              role: SukoonKaraokeRoleV37.values.byName(
                entry.key.split('|').last,
              ),
              votes: entry.value,
            ),
        ]..sort((
          ({String singerId, SukoonKaraokeRoleV37 role, int votes}) a,
          ({String singerId, SukoonKaraokeRoleV37 role, int votes}) b,
        ) {
          final int byVotes = b.votes.compareTo(a.votes);
          if (byVotes != 0) return byVotes;
          final int byLoad = (leadWords[a.singerId] ?? 0).compareTo(
            leadWords[b.singerId] ?? 0,
          );
          if (byLoad != 0) return byLoad;
          final int byRoster = (rosterOrder[a.singerId] ?? 0).compareTo(
            rosterOrder[b.singerId] ?? 0,
          );
          if (byRoster != 0) return byRoster;
          return roleRank(a.role).compareTo(roleRank(b.role));
        });
    return <SukoonAudienceVoteTallyEntryV39>[
      for (final ({String singerId, SukoonKaraokeRoleV37 role, int votes}) row
          in rows)
        SukoonAudienceVoteTallyEntryV39(
          singerId: row.singerId,
          labelAr: _labelOf(row.singerId),
          toRole: row.role,
          votes: row.votes,
          sharePermille: total == 0 ? 0 : row.votes * 1000 ~/ total,
        ),
    ];
  }

  void _appendLog({
    required String kindAr,
    required String? singerId,
    required SukoonKaraokeRoleV37? toRole,
    required int atMs,
    required bool accepted,
    required String explanationAr,
  }) {
    _log.add(
      SukoonAudienceVoteLogEntryV39(
        sequence: _log.length + 1,
        kindAr: kindAr,
        roundNumber: _roundNumber,
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        accepted: accepted,
        explanationAr: explanationAr,
      ),
    );
  }

  SukoonAudienceVoteResultV39 _voteResult({
    required SukoonAudienceVoteOutcomeV39 outcome,
    required String singerId,
    required SukoonKaraokeRoleV37 toRole,
    required int atMs,
    required int? retryAfterMs,
    required String explanationAr,
  }) {
    _appendLog(
      kindAr: 'صوت جمهور',
      singerId: singerId,
      toRole: toRole,
      atMs: atMs,
      accepted: outcome.isAccepted,
      explanationAr: explanationAr,
    );
    return SukoonAudienceVoteResultV39(
      outcome: outcome,
      singerId: singerId,
      toRole: toRole,
      atMs: atMs,
      roundNumber: _roundNumber,
      votesForTarget: _votesFor(singerId, toRole),
      totalVotesInRound: _liveVotes.length,
      retryAfterMs: retryAfterMs,
      explanationAr: explanationAr,
    );
  }

  /// Cast (or change) one silent audience vote for [singerId]
  /// to take [toRole]. Rate-limited per voter; refusals are
  /// results, logged without the voter id.
  SukoonAudienceVoteResultV39 castVote({
    required String voterId,
    required String singerId,
    required SukoonKaraokeRoleV37 toRole,
    required int atMs,
  }) {
    if (voterId.trim().isEmpty) {
      return _voteResult(
        outcome: SukoonAudienceVoteOutcomeV39.emptyVoter,
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        retryAfterMs: null,
        explanationAr:
            'صوت من غير معرّف مصوّت اترفض: حد التصويت وصوت '
            'واحد لكل مصوّت محتاجين معرّف من المضيف — المعرّف '
            'بيفضل عند المضيف وما بيظهرش في أي سجل أو تصدير.',
      );
    }
    if (atMs < 0 || atMs < _lastVoteAtMs) {
      return _voteResult(
        outcome: SukoonAudienceVoteOutcomeV39.outOfOrder,
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        retryAfterMs: null,
        explanationAr:
            'صوت وصل بوقت ${_arabicDigits(atMs)} مللي ثانية '
            'بعد أصوات عند ${_arabicDigits(_lastVoteAtMs)} — '
            'الأصوات الحية لازم توصل بترتيب الوقت، والمتأخر '
            'اترفض واتسجل بدل ما يعيد كتابة الجولة.',
      );
    }
    // Rate limit over attempts, checked before validity so
    // spamming refusals throttles exactly like spamming votes.
    final List<int> attempts = _attemptsByVoter.putIfAbsent(
      voterId,
      () => <int>[],
    );
    attempts.removeWhere((int t) => t <= atMs - rateLimitWindowMs);
    if (attempts.length >= maxVoteAttemptsPerWindow) {
      final int retryAfter = attempts.first + rateLimitWindowMs - atMs;
      _lastVoteAtMs = atMs;
      return _voteResult(
        outcome: SukoonAudienceVoteOutcomeV39.rateLimited,
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        retryAfterMs: retryAfter,
        explanationAr:
            'المصوّت وصل لحد التصويت المعلن: '
            '${_arabicDigits(maxVoteAttemptsPerWindow)} محاولات '
            'في ${_arabicDigits(rateLimitWindowMs)} مللي ثانية '
            '— الصوت ده اترفض بصمت ويقدر يصوّت تاني بعد '
            '${_arabicDigits(retryAfter)} مللي ثانية. الحد '
            'على المحاولات مش المقبول بس، عشان الإغراق '
            'بالمرفوض ما يبقاش ثغرة.',
      );
    }
    attempts.add(atMs);
    _lastVoteAtMs = atMs;
    if (!_isSinger(singerId)) {
      return _voteResult(
        outcome: SukoonAudienceVoteOutcomeV39.unknownSinger,
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        retryAfterMs: null,
        explanationAr:
            'صوت لمغني «$singerId» مش في قائمة المجموعة اترفض '
            'بصمت واتسجل — الجمهور بيصوّت على مغنيين '
            'الأغنية بس.',
      );
    }
    if (toRole == SukoonKaraokeRoleV37.unison) {
      return _voteResult(
        outcome: SukoonAudienceVoteOutcomeV39.invalidRole,
        singerId: singerId,
        toRole: toRole,
        atMs: atMs,
        retryAfterMs: null,
        explanationAr:
            'الغنا الجماعي صفة سطور الكورس، مش دور يتصوّت '
            'عليه لمغني لوحده — الصوت اترفض بصمت. التصويت '
            'على قائد أو هارموني أو راحة.',
      );
    }
    final ({String singerId, SukoonKaraokeRoleV37 role})? previous =
        _liveVotes[voterId];
    _liveVotes[voterId] = (singerId: singerId, role: toRole);
    final bool changed =
        previous != null &&
        (previous.singerId != singerId || previous.role != toRole);
    return _voteResult(
      outcome: changed
          ? SukoonAudienceVoteOutcomeV39.voteChanged
          : SukoonAudienceVoteOutcomeV39.accepted,
      singerId: singerId,
      toRole: toRole,
      atMs: atMs,
      retryAfterMs: null,
      explanationAr: changed
          ? 'صوت اتغيّر بصمت من ${_labelOf(previous.singerId)} '
                '${previous.role.labelAr} لـ${_labelOf(singerId)} '
                '${toRole.labelAr} في الجولة '
                '${_arabicDigits(_roundNumber)} — صوت حي واحد '
                'لكل مصوّت، والتغيير بيحرّك العدد مش بيضاعفه، '
                'ومفيش إعلان يقطع السطر.'
          : 'صوت صامت لـ${_labelOf(singerId)} '
                '${toRole.labelAr} في الجولة '
                '${_arabicDigits(_roundNumber)}: بقى '
                '${_arabicDigits(_votesFor(singerId, toRole))} '
                'من ${_arabicDigits(_liveVotes.length)} صوت. '
                'مفيش إعلان ولا صوت تنبيه — النتيجة عند حد '
                'السطر بس لما المضيف يقفل الجولة.',
    );
  }

  /// Next line boundary at/after [atMs] as (lineIndex, startMs),
  /// or null past the last boundary. Mirrors the v38 rule:
  /// exactly on a boundary is that line, mid-line and gaps
  /// wait for the following line.
  ({int lineIndex, int startMs, bool deferred})? _nextBoundary(int atMs) {
    final List<SukoonGroupLineAssignmentV37> assignments = session.assignments;
    for (int o = 0; o < assignments.length; o++) {
      final SukoonGroupLineInputV37 line = assignments[o].line;
      if (atMs < line.startMs) {
        return (
          lineIndex: line.lineIndex,
          startMs: line.startMs,
          deferred: true,
        );
      }
      if (atMs == line.startMs) {
        return (lineIndex: line.lineIndex, startMs: atMs, deferred: false);
      }
      if (atMs < line.endMs) {
        if (o + 1 < assignments.length) {
          final SukoonGroupLineInputV37 next = assignments[o + 1].line;
          return (
            lineIndex: next.lineIndex,
            startMs: next.startMs,
            deferred: true,
          );
        }
        return null;
      }
    }
    return null;
  }

  SukoonAudienceVoteDecisionV39 _decide({
    required int atMs,
    required bool forecast,
  }) {
    final int total = _liveVotes.length;
    final List<SukoonAudienceVoteTallyEntryV39> tally = liveTally;
    final bool quorumMet = total >= quorumVotes;
    final bool tieBroken = tally.length > 1 && tally[0].votes == tally[1].votes;
    if (total == 0 || !quorumMet) {
      return SukoonAudienceVoteDecisionV39(
        roundNumber: _roundNumber,
        closedAtMs: atMs,
        isForecast: forecast,
        applied: false,
        quorumMet: quorumMet,
        totalVotes: total,
        tally: tally,
        winnerSingerId: null,
        winnerRole: null,
        winnerVotes: 0,
        tieBroken: false,
        effectiveLineIndex: null,
        effectiveAtMs: null,
        deferredToBoundary: false,
        switchResult: null,
        explanationAr: total == 0
            ? 'الجولة ${_arabicDigits(_roundNumber)} قفلت من '
                  'غير أي صوت — مفيش فايز ومفيش دور اتغيّر'
                  '${forecast ? ' (توقع: الجولة لسه مفتوحة وapplied=false)' : ''}. '
                  'الجمهور الساكت ما بيتبدلش على لسانه.'
            : 'الجولة ${_arabicDigits(_roundNumber)} جابت '
                  '${_arabicDigits(total)} صوت، أقل من النصاب '
                  'المعلن ${_arabicDigits(quorumVotes)} — محدش '
                  'اتبدل والأدوار زي ما هي'
                  '${forecast ? ' (توقع: الجولة لسه مفتوحة وapplied=false)' : ''}. '
                  'النصاب بيمنع صوتين يقلبوا الأغنية.',
      );
    }
    final SukoonAudienceVoteTallyEntryV39 winner = tally.first;
    final ({int lineIndex, int startMs, bool deferred})? boundary =
        _nextBoundary(atMs);
    final String tallyAr = tally
        .map(
          (SukoonAudienceVoteTallyEntryV39 e) =>
              '${e.labelAr} ${e.toRole.labelAr} '
              '${_arabicDigits(e.votes)} '
              '(${_percentLabel(e.sharePermille)})',
        )
        .join('، ');
    final String tieAr = tieBroken
        ? ' التعادل على القمة اتحسم بالقاعدة المعلنة: أقل '
              'حمل قيادة حالي الأول، وبعده ترتيب القائمة.'
        : '';
    if (forecast) {
      return SukoonAudienceVoteDecisionV39(
        roundNumber: _roundNumber,
        closedAtMs: atMs,
        isForecast: true,
        applied: false,
        quorumMet: true,
        totalVotes: total,
        tally: tally,
        winnerSingerId: winner.singerId,
        winnerRole: winner.toRole,
        winnerVotes: winner.votes,
        tieBroken: tieBroken,
        effectiveLineIndex: boundary?.lineIndex,
        effectiveAtMs: boundary?.startMs,
        deferredToBoundary: boundary?.deferred ?? false,
        switchResult: null,
        explanationAr:
            'توقع قفل الجولة ${_arabicDigits(_roundNumber)} '
            'عند ${_arabicDigits(atMs)} مللي ثانية: الفايز '
            '${winner.labelAr} ${winner.toRole.labelAr} '
            '(${_arabicDigits(winner.votes)} من '
            '${_arabicDigits(total)} صوت؛ الفرز: $tallyAr).$tieAr '
            '${boundary == null ? 'بس مفيش حد سطر جاي فالتبديل كان هيترفض.' : 'وكان هيتبدل من السطر ${_arabicDigits(boundary.lineIndex + 1)} عند حده${boundary.deferred ? ' بعد انتظار الحد' : ''}.'} '
            'ده توقع بس: applied=false، الجولة لسه مفتوحة '
            'ومفيش دور اتغيّر.',
      );
    }
    final SukoonLiveSwitchResultV38 switchResult = session.switchRole(
      singerId: winner.singerId,
      toRole: winner.toRole,
      atMs: atMs,
    );
    return SukoonAudienceVoteDecisionV39(
      roundNumber: _roundNumber,
      closedAtMs: atMs,
      isForecast: false,
      applied: switchResult.success,
      quorumMet: true,
      totalVotes: total,
      tally: tally,
      winnerSingerId: winner.singerId,
      winnerRole: winner.toRole,
      winnerVotes: winner.votes,
      tieBroken: tieBroken,
      effectiveLineIndex: switchResult.effectiveLineIndex,
      effectiveAtMs: switchResult.effectiveAtMs,
      deferredToBoundary: switchResult.deferredToBoundary,
      switchResult: switchResult,
      explanationAr:
          'الجولة ${_arabicDigits(_roundNumber)} قفلت عند '
          '${_arabicDigits(atMs)} مللي ثانية بـ'
          '${_arabicDigits(total)} صوت (الفرز: $tallyAr).$tieAr '
          'الفايز ${winner.labelAr} ${winner.toRole.labelAr} '
          'بـ${_arabicDigits(winner.votes)} صوت. '
          '${switchResult.success ? 'التبديل اتنفذ عند حد السطر: ${switchResult.explanationAr}' : 'بس جلسة v38 رفضت التبديل فمفيش دور اتغيّر: ${switchResult.explanationAr}'}',
    );
  }

  /// Simulate closing the round at [atMs]: who would win and
  /// where the switch would land. Mutates nothing —
  /// `isForecast=true`, `applied=false`, round stays open.
  SukoonAudienceVoteDecisionV39 forecastDecision({required int atMs}) =>
      _decide(atMs: atMs, forecast: true);

  /// Close the round at [atMs]: tally, switch the winner at
  /// the next line boundary through v38, archive the round
  /// and open the next. The decision is logged either way.
  SukoonAudienceVoteDecisionV39 closeVoting({required int atMs}) {
    if (atMs < _lastVoteAtMs) {
      final SukoonAudienceVoteDecisionV39 refused =
          SukoonAudienceVoteDecisionV39(
            roundNumber: _roundNumber,
            closedAtMs: atMs,
            isForecast: false,
            applied: false,
            quorumMet: _liveVotes.length >= quorumVotes,
            totalVotes: _liveVotes.length,
            tally: liveTally,
            winnerSingerId: null,
            winnerRole: null,
            winnerVotes: 0,
            tieBroken: false,
            effectiveLineIndex: null,
            effectiveAtMs: null,
            deferredToBoundary: false,
            switchResult: null,
            explanationAr:
                'قفل الجولة بوقت ${_arabicDigits(atMs)} مللي ثانية '
                'بعد أصوات عند ${_arabicDigits(_lastVoteAtMs)} '
                'اترفض: القفل لازم يمشي مع ساعة المضيف لقدام. '
                'الجولة لسه مفتوحة بأصواتها زي ما هي.',
          );
      _appendLog(
        kindAr: 'قفل جولة مرفوض',
        singerId: null,
        toRole: null,
        atMs: atMs,
        accepted: false,
        explanationAr: refused.explanationAr,
      );
      return refused;
    }
    _lastVoteAtMs = atMs;
    final SukoonAudienceVoteDecisionV39 decision = _decide(
      atMs: atMs,
      forecast: false,
    );
    _decisions.add(decision);
    _appendLog(
      kindAr: 'قرار جولة تصويت',
      singerId: decision.winnerSingerId,
      toRole: decision.winnerRole,
      atMs: atMs,
      accepted: decision.applied,
      explanationAr: decision.explanationAr,
    );
    _liveVotes.clear();
    _roundNumber++;
    return decision;
  }

  /// This singer's live cues in song order from the current
  /// assignments (votes applied). Rest lines only when
  /// [includeRestCues]. Timing from the v38 role segments:
  /// measured only from the singer's own aligned words.
  List<SukoonLiveLyricCueV39> liveCuesFor(
    String singerId, {
    bool includeRestCues = false,
  }) {
    if (!_isSinger(singerId)) {
      throw ArgumentError(
        'المغني «$singerId» مش في قائمة المجموعة — مفيش ورقة '
        'كلمات حية لحد مش موجود.',
      );
    }
    final Map<int, SukoonRoleSegmentV38> segmentByLine =
        <int, SukoonRoleSegmentV38>{
          for (final SukoonRoleSegmentV38 segment in session.roleSegments(
            includeRestSegments: true,
          ))
            if (segment.singerId == singerId) segment.lineIndex: segment,
        };
    final List<SukoonLiveLyricCueV39> cues = <SukoonLiveLyricCueV39>[];
    for (final SukoonGroupLineAssignmentV37 assignment in session.assignments) {
      final SukoonKaraokeRoleV37 role = assignment.roleOf(singerId);
      if (role == SukoonKaraokeRoleV37.rest && !includeRestCues) continue;
      final SukoonRoleSegmentV38? segment =
          segmentByLine[assignment.line.lineIndex];
      if (segment != null && segment.role == role) {
        cues.add(
          SukoonLiveLyricCueV39(
            singerId: singerId,
            lineIndex: assignment.line.lineIndex,
            role: role,
            startMs: segment.startMs,
            endMs: segment.endMs,
            text: assignment.line.text,
            timingMeasured: segment.timingMeasured,
            timingSourceAr: segment.timingSourceAr,
          ),
        );
      } else {
        cues.add(
          SukoonLiveLyricCueV39(
            singerId: singerId,
            lineIndex: assignment.line.lineIndex,
            role: role,
            startMs: assignment.line.startMs,
            endMs: assignment.line.endMs,
            text: assignment.line.text,
            timingMeasured: false,
            timingSourceAr:
                'تقدير من حدود السطر — المغني ده ما عندوش '
                'كلمات محاذاة للسطر ده في v36',
          ),
        );
      }
    }
    return cues;
  }

  /// One singer's live synced lyrics, LRC-style, reflecting
  /// every vote switch applied so far. Estimated timings are
  /// labelled `[estimated]` in the cue line itself and in
  /// the header — a player or a reader can never mistake
  /// them for measured. Deterministic byte-for-byte.
  String exportLiveLyricsFor(String singerId, {bool includeRestCues = false}) {
    final List<SukoonLiveLyricCueV39> cues = liveCuesFor(
      singerId,
      includeRestCues: includeRestCues,
    );
    final SukoonSingerRoleLoadV37 load = session.loads.firstWhere(
      (SukoonSingerRoleLoadV37 l) => l.singerId == singerId,
    );
    final int estimated = cues
        .where((SukoonLiveLyricCueV39 c) => !c.timingMeasured)
        .length;
    final StringBuffer out = StringBuffer()
      ..writeln('[ti:${_escapeTextField(titleAr)}]')
      ..writeln('[ar:${_escapeTextField(load.labelAr)}]')
      ..writeln(
        '# sukoon-live-karaoke-vote v$sukoonSmartV39Version '
        'singer=${_escapeTextField(singerId)} '
        'leadLines=${load.leadLines} harmonyLines=${load.harmonyLines} '
        'unisonLines=${load.unisonLines} restLines=${load.restLines} '
        'leadSharePermille=${load.leadSharePermille} '
        'voteRoundsClosed=${_decisions.length} '
        'estimatedCues=$estimated/${cues.length} '
        'timing=measured-from-singer-pulses-or-[estimated]-labelled',
      );
    for (final SukoonLiveLyricCueV39 cue in cues) {
      out.writeln(
        '${_lrcTimestamp(cue.startMs)}[${cue.role.cueTag}] '
        '${_escapeTextField(cue.text)}'
        '${cue.timingMeasured ? '' : ' [estimated]'}',
      );
    }
    return out.toString();
  }

  /// Every singer's live LRC, singers sorted by id.
  /// Same history → same bytes. No voter ids anywhere.
  String exportAllLiveLyrics({bool includeRestCues = false}) {
    final List<SukoonGroupSingerV37> sorted =
        List<SukoonGroupSingerV37>.of(singers)..sort(
          (SukoonGroupSingerV37 a, SukoonGroupSingerV37 b) =>
              a.singerId.compareTo(b.singerId),
        );
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-live-karaoke-vote-lyrics v$sukoonSmartV39Version')
      ..writeln('# title: ${_escapeTextField(titleAr)}')
      ..writeln(
        '# voteRoundsClosed=${_decisions.length} '
        'openRound=$_roundNumber liveVotes=${_liveVotes.length} '
        'no-voter-ids estimated-timing-labelled',
      );
    for (final SukoonGroupSingerV37 singer in sorted) {
      out
        ..writeln('--- singer=${_escapeTextField(singer.singerId)}')
        ..write(
          exportLiveLyricsFor(
            singer.singerId,
            includeRestCues: includeRestCues,
          ),
        );
    }
    return out.toString();
  }

  String get summaryAr =>
      'كاريوكي حي بتصويت جمهور صامت «$titleAr»: '
      '${session.summaryAr} جولات تصويت مقفولة '
      '${_arabicDigits(_decisions.length)} '
      '(${_arabicDigits(_decisions.where((SukoonAudienceVoteDecisionV39 d) => d.applied).length)} '
      'بدّلت دور عند حد سطر)، والجولة '
      '${_arabicDigits(_roundNumber)} مفتوحة بـ'
      '${_arabicDigits(_liveVotes.length)} صوت حي.';

  List<String> get copyLines => <String>[
    'تصويت جمهور صامت على تبديل الأدوار',
    summaryAr,
    for (final SukoonSingerRoleLoadV37 load in session.loads)
      load.explanationAr,
    'الأصوات صامتة ومحدودة المعدل، والتبديل عند حدود السطور '
        'بس، والتوقيت التقديري معلن في الكلمات.',
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'kind': 'sukoon-audience-vote-karaoke-session',
    'titleAr': titleAr,
    'quorumVotes': quorumVotes,
    'rateLimitWindowMs': rateLimitWindowMs,
    'maxVoteAttemptsPerWindow': maxVoteAttemptsPerWindow,
    'openRound': _roundNumber,
    'liveVoteCount': _liveVotes.length,
    'liveTally': liveTally
        .map((SukoonAudienceVoteTallyEntryV39 e) => e.toJson())
        .toList(),
    'decisions': _decisions
        .map((SukoonAudienceVoteDecisionV39 d) => d.toJson())
        .toList(),
    'voteLog': _log
        .map((SukoonAudienceVoteLogEntryV39 e) => e.toJson())
        .toList(),
    'session': session.toJson(),
    'summaryAr': summaryAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Vote audit text: rules header, decisions and log lines.
  /// Aggregates and singer ids only — voter ids do not exist
  /// in this export by construction.
  String exportVoteAuditText() {
    final StringBuffer out = StringBuffer()
      ..writeln('# sukoon-audience-vote-audit v$sukoonSmartV39Version')
      ..writeln(
        '# quorumVotes=$quorumVotes rateLimitWindowMs=$rateLimitWindowMs '
        'maxVoteAttemptsPerWindow=$maxVoteAttemptsPerWindow '
        'boundary-only-switching silent-votes no-voter-ids',
      );
    for (final SukoonAudienceVoteDecisionV39 d in _decisions) {
      out.writeln(
        'DECISION round=${d.roundNumber} closedAtMs=${d.closedAtMs} '
        'applied=${d.applied} quorumMet=${d.quorumMet} '
        'totalVotes=${d.totalVotes} winner=${d.winnerSingerId ?? '-'} '
        'role=${d.winnerRole?.name ?? '-'} winnerVotes=${d.winnerVotes} '
        'tieBroken=${d.tieBroken} '
        'effectiveLine=${d.effectiveLineIndex ?? '-'} '
        'deferred=${d.deferredToBoundary}',
      );
    }
    for (final SukoonAudienceVoteLogEntryV39 e in _log) {
      out.writeln(
        'LOG ${e.sequence}|${_escapeTextField(e.kindAr)}|'
        'round=${e.roundNumber}|singer=${e.singerId ?? '-'}|'
        'role=${e.toRole?.name ?? '-'}|atMs=${e.atMs}|'
        'accepted=${e.accepted}|${_escapeTextField(e.explanationAr)}',
      );
    }
    return out.toString();
  }
}

// ===========================================================================
// 3) Pricing threshold learns from past fairness, inside declared bounds
// ===========================================================================

/// One past event's fairness numbers, anonymised aggregates
/// only — the input the threshold learns from. Build it from
/// a v38 [SukoonFairnessEventReportV38] or state the numbers
/// directly; ranges are validated when learning runs.
class SukoonPastFairnessEventV39 {
  const SukoonPastFairnessEventV39({
    required this.eventLabelAr,
    required this.giniPermille,
    required this.spreadPermilleOfBase,
    required this.consentRatePermille,
    required this.thresholdPermille,
    required this.pricedCount,
    required this.rosterCount,
    required this.collectiveActive,
  });

  factory SukoonPastFairnessEventV39.fromReport(
    SukoonFairnessEventReportV38 report,
  ) => SukoonPastFairnessEventV39(
    eventLabelAr: report.eventLabelAr,
    giniPermille: report.giniPermille,
    spreadPermilleOfBase: report.spreadPermilleOfBase,
    consentRatePermille: report.consentRatePermille,
    thresholdPermille: report.thresholdPermille,
    pricedCount: report.pricedCount,
    rosterCount: report.rosterCount,
    collectiveActive: report.collectiveActive,
  );

  final String eventLabelAr;

  /// Price inequality, per-mille: ٠ = everyone paid the same.
  final int giniPermille;

  /// (max − min) price as per-mille of the base; may exceed
  /// ١٠٠٠ when the declared bounds are wide.
  final int spreadPermilleOfBase;

  /// Live consent as per-mille of that event's roster.
  final int consentRatePermille;

  /// The threshold that event ran under, per-mille.
  final int thresholdPermille;
  final int pricedCount;
  final int rosterCount;
  final bool collectiveActive;

  /// Stated unfairness of this event, per-mille:
  /// ٦٠٪ Gini + ٤٠٪ spread (spread capped at ١٠٠٠‰), integer.
  int get unfairnessPermille =>
      (giniPermille * 600 + _clampInt(spreadPermilleOfBase, 0, 1000) * 400) ~/
      1000;

  /// Learning weight: priced quotes capped at ٥٠, halved for
  /// small samples under ١٠ quotes, declared either way.
  int get weight {
    final int capped = _clampInt(pricedCount, 0, 50);
    return pricedCount < 10 ? (capped + 1) ~/ 2 : capped;
  }

  bool get isWellFormed =>
      eventLabelAr.trim().isNotEmpty &&
      giniPermille >= 0 &&
      giniPermille <= 1000 &&
      spreadPermilleOfBase >= 0 &&
      consentRatePermille >= 0 &&
      consentRatePermille <= 1000 &&
      thresholdPermille >= 1 &&
      thresholdPermille <= 1000 &&
      pricedCount >= 0 &&
      rosterCount >= 0;

  Map<String, Object?> toJson() => <String, Object?>{
    'eventLabelAr': eventLabelAr,
    'giniPermille': giniPermille,
    'spreadPermilleOfBase': spreadPermilleOfBase,
    'consentRatePermille': consentRatePermille,
    'thresholdPermille': thresholdPermille,
    'pricedCount': pricedCount,
    'rosterCount': rosterCount,
    'collectiveActive': collectiveActive,
    'unfairnessPermille': unfairnessPermille,
    'weight': weight,
  };
}

/// Which way past fairness pushes the threshold.
enum SukoonThresholdDirectionV39 {
  /// Unfair history: require more consent before prices move.
  raise,

  /// Fair history with strong consent: ease the bar a step.
  lower,

  /// Mixed or middling history: the bar stays, declared.
  hold,

  /// Too little history: learning refuses, bar stays.
  refusedLowData,
}

extension SukoonThresholdDirectionV39X on SukoonThresholdDirectionV39 {
  String get labelAr => switch (this) {
    SukoonThresholdDirectionV39.raise => 'رفع العتبة — موافقة أكتر مطلوبة',
    SukoonThresholdDirectionV39.lower => 'خفض العتبة خطوة — العدالة ثبتت',
    SukoonThresholdDirectionV39.hold => 'تثبيت العتبة',
    SukoonThresholdDirectionV39.refusedLowData => 'رفض التعلم لقلة التاريخ',
  };
}

/// One past event's contribution to a learned threshold: its
/// unfairness, its weight, and its pull, so the aggregate can
/// be re-derived by hand from the export.
class SukoonThresholdLearningContributionV39 {
  const SukoonThresholdLearningContributionV39({
    required this.event,
    required this.weight,
    required this.unfairnessPermille,
    required this.explanationAr,
  });

  final SukoonPastFairnessEventV39 event;
  final int weight;
  final int unfairnessPermille;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'event': event.toJson(),
    'weight': weight,
    'unfairnessPermille': unfairnessPermille,
    'explanationAr': explanationAr,
  };
}

/// A learned threshold: where it started, the raw proposal,
/// and the value after clamping LAST to the declared bounds.
/// Always a forecast as produced (`isForecast=true`,
/// `applied=false`); applying is the pricing engine's act
/// and is audited there.
class SukoonLearnedThresholdV39 {
  const SukoonLearnedThresholdV39({
    required this.oldThresholdPermille,
    required this.rawThresholdPermille,
    required this.newThresholdPermille,
    required this.minThresholdPermille,
    required this.maxThresholdPermille,
    required this.clampedToBounds,
    required this.direction,
    required this.eventCount,
    required this.totalPricedCount,
    required this.unfairnessPermille,
    required this.consentRatePermille,
    required this.confidencePermille,
    required this.contributions,
    required this.explanationAr,
  });

  final int oldThresholdPermille;

  /// Old + stated delta, before the bounds clamp.
  final int rawThresholdPermille;

  /// After clamping last: always inside the declared bounds.
  final int newThresholdPermille;
  final int minThresholdPermille;
  final int maxThresholdPermille;
  final bool clampedToBounds;
  final SukoonThresholdDirectionV39 direction;
  final int eventCount;
  final int totalPricedCount;

  /// Weighted aggregate unfairness / consent, per-mille.
  final int unfairnessPermille;
  final int consentRatePermille;

  /// Stated heuristic (history size × agreement), per-mille.
  final int confidencePermille;
  final List<SukoonThresholdLearningContributionV39> contributions;
  final String explanationAr;

  bool get isForecast => true;
  bool get applied => false;
  bool get refused => direction == SukoonThresholdDirectionV39.refusedLowData;
  int get deltaPermille => newThresholdPermille - oldThresholdPermille;
  bool get withinBounds =>
      newThresholdPermille >= minThresholdPermille &&
      newThresholdPermille <= maxThresholdPermille;

  String get summaryAr =>
      'عتبة متعلمة من عدالة الماضي: من '
      '${_percentLabel(oldThresholdPermille)} لـ'
      '${_percentLabel(newThresholdPermille)} '
      '(${direction.labelAr}، جوه الحدود المعلنة '
      '${_percentLabel(minThresholdPermille)}..'
      '${_percentLabel(maxThresholdPermille)}، ثقة '
      '${_percentLabel(confidencePermille)}) — توقع، '
      'applied=false لحد ما تتطبق.';

  List<String> get copyLines => <String>[
    'عتبة الموافقة بتتعلم من عدالة الأحداث اللي فاتت',
    summaryAr,
    explanationAr,
  ];

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV39Version,
    'kind': 'sukoon-learned-threshold',
    'isForecast': isForecast,
    'applied': applied,
    'oldThresholdPermille': oldThresholdPermille,
    'rawThresholdPermille': rawThresholdPermille,
    'newThresholdPermille': newThresholdPermille,
    'minThresholdPermille': minThresholdPermille,
    'maxThresholdPermille': maxThresholdPermille,
    'clampedToBounds': clampedToBounds,
    'withinBounds': withinBounds,
    'direction': direction.name,
    'deltaPermille': deltaPermille,
    'eventCount': eventCount,
    'totalPricedCount': totalPricedCount,
    'unfairnessPermille': unfairnessPermille,
    'consentRatePermille': consentRatePermille,
    'confidencePermille': confidencePermille,
    'contributions': contributions
        .map((SukoonThresholdLearningContributionV39 c) => c.toJson())
        .toList(),
    'explanationAr': explanationAr,
  };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}

/// Learns a consent threshold from past fairness.
///
/// Stated rule (inspectable, integer per-mille): each past
/// event's unfairness is ٦٠٪ Gini + ٤٠٪ spread (spread capped
/// ١٠٠٠‰); events weigh by priced quotes capped at ٥٠, halved
/// under ١٠ quotes. Aggregate unfairness U and consent C are
/// the weighted means. Then exactly one stated branch:
/// U ≥ ١٥٠‰ → raise by min([maxStepPermille], ٢٥ + (U−١٥٠)÷١٠);
/// U ≤ ٦٠‰ AND C ≥ ٧٠٠‰ → lower by
/// min([maxStepPermille], ١٠ + (٦٠−U)÷٢ + (C−٧٠٠)÷٢٠);
/// otherwise hold. Low consent never lowers the bar — a
/// threshold must not become a way around an audience that
/// did not consent — and a gate that stayed shut (everyone
/// on base, Gini ٠) is not evidence dynamic pricing was fair,
/// so events with `collectiveActive=false` weigh half,
/// declared. The proposal is clamped LAST to the declared
/// [minThresholdPermille]..[maxThresholdPermille] bounds, so
/// no history, however extreme, moves the threshold outside
/// the published band — the same clamp-last discipline as
/// the price cap. Learning refuses below [minEvents] events
/// or [minTotalPriced] priced quotes: threshold unchanged,
/// refusal declared. Confidence = history saturation ×
/// agreement of per-event unfairness, per-mille.
class SukoonThresholdFairnessLearnerV39 {
  const SukoonThresholdFairnessLearnerV39({
    this.minEvents = 2,
    this.minTotalPriced = 10,
    this.maxStepPermille = 50,
  });

  final int minEvents;
  final int minTotalPriced;

  /// Largest single learning step, per-mille, either way.
  final int maxStepPermille;

  static const int raiseAtUnfairnessPermille = 150;
  static const int lowerAtUnfairnessPermille = 60;
  static const int lowerNeedsConsentPermille = 700;

  SukoonLearnedThresholdV39 learn({
    required List<SukoonPastFairnessEventV39> events,
    required int currentThresholdPermille,
    required int minThresholdPermille,
    required int maxThresholdPermille,
  }) {
    if (minEvents <= 0 || minTotalPriced <= 0 || maxStepPermille <= 0) {
      throw ArgumentError(
        'حدود تعلم العتبة لازم تبقى موجبة: أحداث '
        '${_arabicDigits(minEvents)}، أسعار '
        '${_arabicDigits(minTotalPriced)}، وخطوة قصوى '
        '${_arabicDigits(maxStepPermille)}‰.',
      );
    }
    if (minThresholdPermille < 1 ||
        maxThresholdPermille > 1000 ||
        minThresholdPermille > maxThresholdPermille ||
        currentThresholdPermille < minThresholdPermille ||
        currentThresholdPermille > maxThresholdPermille) {
      throw ArgumentError(
        'العتبة الحالية ${_percentLabel(currentThresholdPermille)} '
        'لازم تبقى جوه الحدود المعلنة '
        '${_percentLabel(minThresholdPermille)}..'
        '${_percentLabel(maxThresholdPermille)} والحدود نفسها '
        '١..١٠٠٠‰ — التعلم ما بيبدأش من بره اللي اتعلن.',
      );
    }
    for (final SukoonPastFairnessEventV39 event in events) {
      if (!event.isWellFormed) {
        throw ArgumentError(
          'حدث عدالة «${event.eventLabelAr}» أرقامه بره '
          'النطاقات المعلنة (جيني '
          '${_arabicDigits(event.giniPermille)}‰، فرق '
          '${_arabicDigits(event.spreadPermilleOfBase)}‰، '
          'موافقة ${_arabicDigits(event.consentRatePermille)}‰، '
          'عتبة ${_arabicDigits(event.thresholdPermille)}‰، '
          'أسعار ${_arabicDigits(event.pricedCount)}) — '
          'التعلم ما بياكلش أرقام مستحيلة.',
        );
      }
    }

    final List<SukoonThresholdLearningContributionV39> contributions =
        <SukoonThresholdLearningContributionV39>[];
    int totalWeight = 0;
    int weightedUnfairness = 0;
    int weightedConsent = 0;
    int totalPriced = 0;
    for (final SukoonPastFairnessEventV39 event in events) {
      int weight = event.weight;
      final bool gateShut = !event.collectiveActive;
      if (gateShut) weight = (weight + 1) ~/ 2;
      totalWeight += weight;
      weightedUnfairness += event.unfairnessPermille * weight;
      weightedConsent += event.consentRatePermille * weight;
      totalPriced += event.pricedCount;
      contributions.add(
        SukoonThresholdLearningContributionV39(
          event: event,
          weight: weight,
          unfairnessPermille: event.unfairnessPermille,
          explanationAr:
              '«${event.eventLabelAr}»: جيني '
              '${_arabicDigits(event.giniPermille)}‰ وفرق أسعار '
              '${_percentLabel(event.spreadPermilleOfBase)} من '
              'الأساس فعدم عدالته '
              '${_arabicDigits(event.unfairnessPermille)}‰ '
              '(٦٠٪ جيني + ٤٠٪ فرق)، موافقته '
              '${_percentLabel(event.consentRatePermille)} '
              'بعتبة ${_percentLabel(event.thresholdPermille)}، '
              'وزنه في التعلم ${_arabicDigits(weight)} من '
              '${_arabicDigits(event.pricedCount)} سعر'
              '${event.pricedCount < 10 ? ' (عينة صغيرة فالوزن نص)' : ''}'
              '${gateShut ? ' وبوابته كانت مقفولة فالكل دفع الأساس — عدالة سعر ثابت مش دليل سعر متحرك عادل، فالوزن نص تاني' : ''}.',
        ),
      );
    }
    final int unfairness = totalWeight == 0
        ? 0
        : _roundDiv(weightedUnfairness, totalWeight);
    final int consent = totalWeight == 0
        ? 0
        : _roundDiv(weightedConsent, totalWeight);
    int deviationSum = 0;
    for (final SukoonThresholdLearningContributionV39 c in contributions) {
      deviationSum += (c.unfairnessPermille - unfairness).abs() * c.weight;
    }
    final int meanDeviation = totalWeight == 0
        ? 0
        : _roundDiv(deviationSum, totalWeight);
    final int historyFactor = totalWeight == 0
        ? 0
        : totalWeight * 1000 ~/ (totalWeight + 100);
    final int agreementFactor = _clampInt(1000 - meanDeviation * 4, 200, 1000);

    final bool refused =
        events.length < minEvents || totalPriced < minTotalPriced;
    final SukoonThresholdDirectionV39 direction;
    final int delta;
    final String branchAr;
    if (refused) {
      direction = SukoonThresholdDirectionV39.refusedLowData;
      delta = 0;
      branchAr =
          'التعلم رفض يحكم: '
          '${events.length < minEvents ? 'الأحداث ${_arabicDigits(events.length)} أقل من الحد ${_arabicDigits(minEvents)}' : 'الأسعار المعروضة ${_arabicDigits(totalPriced)} أقل من الحد ${_arabicDigits(minTotalPriced)}'} '
          '— العتبة ثابتة عند '
          '${_percentLabel(currentThresholdPermille)} لحد ما '
          'يبقى فيه تاريخ عدالة يكفي، ومفيش تعلم متظاهر بيه.';
    } else if (unfairness >= raiseAtUnfairnessPermille) {
      direction = SukoonThresholdDirectionV39.raise;
      delta = _clampInt(
        25 + (unfairness - raiseAtUnfairnessPermille) ~/ 10,
        1,
        maxStepPermille,
      );
      branchAr =
          'عدم العدالة المجمع ${_arabicDigits(unfairness)}‰ '
          'فوق حد الرفع ${_arabicDigits(raiseAtUnfairnessPermille)}‰ '
          'فالعتبة تترفع ${_arabicDigits(delta)}‰: الأسعار '
          'المتحركة ظلمت قبل كده، فالمرة الجاية محتاجة '
          'موافقة أوسع قبل ما تتحرك — حماية معلنة، مش عقاب '
          'مخفي.';
    } else if (unfairness <= lowerAtUnfairnessPermille &&
        consent >= lowerNeedsConsentPermille) {
      direction = SukoonThresholdDirectionV39.lower;
      delta = -_clampInt(
        10 +
            (lowerAtUnfairnessPermille - unfairness) ~/ 2 +
            (consent - lowerNeedsConsentPermille) ~/ 20,
        1,
        maxStepPermille,
      );
      branchAr =
          'عدم العدالة المجمع ${_arabicDigits(unfairness)}‰ '
          'تحت حد الخفض ${_arabicDigits(lowerAtUnfairnessPermille)}‰ '
          'والموافقة ${_percentLabel(consent)} فوق '
          '${_percentLabel(lowerNeedsConsentPermille)} '
          'فالعتبة تنخفض ${_arabicDigits(-delta)}‰ خطوة '
          'واحدة: السعر المتحرك كان عادل والجمهور وافق '
          'بقوة، فالبوابة تتسهل بحذر معلن.';
    } else {
      direction = SukoonThresholdDirectionV39.hold;
      delta = 0;
      branchAr =
          'عدم العدالة المجمع ${_arabicDigits(unfairness)}‰ '
          'والموافقة ${_percentLabel(consent)} في المنطقة '
          'الوسط: لا ظلم يستاهل رفع ولا عدالة بموافقة قوية '
          'تستاهل خفض'
          '${unfairness <= lowerAtUnfairnessPermille && consent < lowerNeedsConsentPermille ? ' — والموافقة الضعيفة عمرها ما تخفض العتبة، لأن العتبة مش وسيلة للالتفاف على جمهور ما وافقش' : ''}'
          '، فالعتبة ثابتة عند '
          '${_percentLabel(currentThresholdPermille)} ومعلن '
          'إنه تثبيت بقرار مش نسيان.';
    }
    final int raw = currentThresholdPermille + delta;
    final int clamped = _clampInt(
      raw,
      minThresholdPermille,
      maxThresholdPermille,
    );
    final bool clampedToBounds = clamped != raw;
    final int confidence = refused
        ? _clampInt(historyFactor * 600 ~/ 1000, 0, 1000)
        : _clampInt(historyFactor * agreementFactor ~/ 1000, 0, 950);
    return SukoonLearnedThresholdV39(
      oldThresholdPermille: currentThresholdPermille,
      rawThresholdPermille: raw,
      newThresholdPermille: clamped,
      minThresholdPermille: minThresholdPermille,
      maxThresholdPermille: maxThresholdPermille,
      clampedToBounds: clampedToBounds,
      direction: direction,
      eventCount: events.length,
      totalPricedCount: totalPriced,
      unfairnessPermille: unfairness,
      consentRatePermille: consent,
      confidencePermille: confidence,
      contributions: List<SukoonThresholdLearningContributionV39>.unmodifiable(
        contributions,
      ),
      explanationAr:
          'اتعلم من عدالة ${_arabicDigits(events.length)} حدث '
          'فات (${_arabicDigits(totalPriced)} سعر معروض): '
          'عدم عدالة مجمع ${_arabicDigits(unfairness)}‰ '
          'وموافقة مجمعة ${_percentLabel(consent)}، بأوزان '
          'حسب حجم العينة وبوابة كل حدث. $branchAr '
          '${clampedToBounds ? 'المقترح الخام ${_percentLabel(raw)} اتثبت آخر خطوة عند ${_percentLabel(clamped)} جوه الحدود المعلنة ${_percentLabel(minThresholdPermille)}..${_percentLabel(maxThresholdPermille)} — العتبة ما تخرجش عن اللي اتعلن مهما التاريخ كان متطرف. ' : 'والنتيجة ${_percentLabel(clamped)} جوه الحدود المعلنة ${_percentLabel(minThresholdPermille)}..${_percentLabel(maxThresholdPermille)}. '}'
          'الثقة ${_percentLabel(confidence)} — رقم ملخص '
          'لتاريخ واتفاق، مش ضمان عدالة جاية. وده توقع '
          '(applied=false) لحد ما المحرك يطبقه ويتسجل.',
    );
  }
}

/// Kinds of threshold-learning audit entries.
enum SukoonThresholdAuditKindV39 { declared, previewed, applied, held, refused }

extension SukoonThresholdAuditKindV39X on SukoonThresholdAuditKindV39 {
  String get labelAr => switch (this) {
    SukoonThresholdAuditKindV39.declared => 'إعلان حدود العتبة',
    SukoonThresholdAuditKindV39.previewed => 'معاينة تعلم — توقع',
    SukoonThresholdAuditKindV39.applied => 'تطبيق عتبة متعلمة',
    SukoonThresholdAuditKindV39.held => 'تثبيت العتبة بعد التعلم',
    SukoonThresholdAuditKindV39.refused => 'رفض تعلم لقلة التاريخ',
  };
}

/// One append-only threshold-learning audit entry: the
/// fairness numbers, the old/new threshold, the bounds and
/// the clamp — aggregates only, no member ids.
class SukoonThresholdAuditEntryV39 {
  const SukoonThresholdAuditEntryV39({
    required this.sequence,
    required this.atMinute,
    required this.kind,
    required this.oldThresholdPermille,
    required this.newThresholdPermille,
    required this.minThresholdPermille,
    required this.maxThresholdPermille,
    required this.clampedToBounds,
    required this.eventCount,
    required this.unfairnessPermille,
    required this.consentRatePermille,
    required this.carriedConsentCount,
    required this.explanationAr,
  });

  final int sequence;
  final int atMinute;
  final SukoonThresholdAuditKindV39 kind;
  final int oldThresholdPermille;
  final int newThresholdPermille;
  final int minThresholdPermille;
  final int maxThresholdPermille;
  final bool clampedToBounds;
  final int eventCount;
  final int unfairnessPermille;
  final int consentRatePermille;

  /// Consent carried into the rebuilt engine; ٠ when nothing applied.
  final int carriedConsentCount;
  final String explanationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'sequence': sequence,
    'atMinute': atMinute,
    'kind': kind.name,
    'oldThresholdPermille': oldThresholdPermille,
    'newThresholdPermille': newThresholdPermille,
    'minThresholdPermille': minThresholdPermille,
    'maxThresholdPermille': maxThresholdPermille,
    'clampedToBounds': clampedToBounds,
    'eventCount': eventCount,
    'unfairnessPermille': unfairnessPermille,
    'consentRatePermille': consentRatePermille,
    'carriedConsentCount': carriedConsentCount,
    'explanationAr': explanationAr,
  };
}

/// Collective-consent pricing whose threshold learns from
/// past fairness, inside declared per-mille bounds.
///
/// The bounds, the roster, the initial threshold and the
/// threshold band are declared up front and audited first.
/// Underneath is the v37 engine unchanged: before the
/// threshold everyone pays the base, after it only
/// consenters move, stepped, clamped LAST to their effective
/// cap, so the declared price cap is never exceeded at any
/// demand or waitlist — and the threshold itself is clamped
/// last to its declared band by the learner, so it never
/// leaves the published range either. [previewThreshold] is
/// a simulation: forecast, `applied=false`, engine untouched,
/// preview audited. [applyLearnedThreshold] rebuilds the
/// engine at the learned threshold with live consent (caps
/// and expiries included) and declines carried over,
/// revoked/expired states restarting as not-asked with their
/// history kept in the previous generation's audit; past
/// quotes are never rewritten, and a raised threshold can
/// switch dynamic pricing off for later quotes, declared in
/// the audit entry. Every generation's audit is kept.
class SukoonFairnessLearnedPricingV39 {
  SukoonFairnessLearnedPricingV39({
    required this.bounds,
    required List<String> rosterMemberIds,
    required this.minThresholdPermille,
    required this.maxThresholdPermille,
    required int initialThresholdPermille,
    required int declaredAtMinute,
    this.stepPiastres = 100,
    this.learner = const SukoonThresholdFairnessLearnerV39(),
  }) : _engine = SukoonCollectiveConsentPricingV37(
         bounds: bounds,
         rosterMemberIds: rosterMemberIds,
         thresholdPermille: initialThresholdPermille,
         declaredAtMinute: declaredAtMinute,
         stepPiastres: stepPiastres,
       ) {
    if (minThresholdPermille < 1 ||
        maxThresholdPermille > 1000 ||
        minThresholdPermille > maxThresholdPermille ||
        initialThresholdPermille < minThresholdPermille ||
        initialThresholdPermille > maxThresholdPermille) {
      throw ArgumentError(
        'حدود العتبة المعلنة لازم تبقى ١ ≤ الأدنى ≤ العتبة '
        'الأولى ≤ الأقصى ≤ ١٠٠٠‰ — وصلنا أدنى '
        '${_percentLabel(minThresholdPermille)} وأولى '
        '${_percentLabel(initialThresholdPermille)} وأقصى '
        '${_percentLabel(maxThresholdPermille)}.',
      );
    }
    _appendAudit(
      atMinute: declaredAtMinute,
      kind: SukoonThresholdAuditKindV39.declared,
      oldThreshold: initialThresholdPermille,
      newThreshold: initialThresholdPermille,
      clampedToBounds: false,
      eventCount: 0,
      unfairness: 0,
      consent: 0,
      carriedConsent: 0,
      explanationAr:
          'اتعلن قبل أي تعلم: حدود السعر ${bounds.labelAr}، '
          'والعتبة الأولى ${_percentLabel(initialThresholdPermille)} '
          'جوه شريط معلن ${_percentLabel(minThresholdPermille)}..'
          '${_percentLabel(maxThresholdPermille)} — التعلم من '
          'عدالة الماضي هيحرّك العتبة جوه الشريط ده بس، '
          'ومثبتة آخر خطوة عند حدوده، والسقف المعلن '
          '${_piastresLabel(bounds.ceilingPiastres)} ثابت '
          'مهما العتبة اتحركت.',
    );
  }

  final SukoonDeclaredPriceBoundsV36 bounds;

  /// Declared threshold band: learning never leaves it.
  final int minThresholdPermille;
  final int maxThresholdPermille;
  final int stepPiastres;
  final SukoonThresholdFairnessLearnerV39 learner;

  SukoonCollectiveConsentPricingV37 _engine;
  final List<SukoonCollectiveConsentPricingV37> _pastEngines =
      <SukoonCollectiveConsentPricingV37>[];
  final List<SukoonThresholdAuditEntryV39> _audit =
      <SukoonThresholdAuditEntryV39>[];

  List<String> get rosterMemberIds => _engine.rosterMemberIds;
  int get audienceSize => rosterMemberIds.length;
  int get thresholdPermille => _engine.thresholdPermille;
  int get requiredConsentingCount => _engine.requiredConsentingCount;
  bool isInRoster(String memberId) => _engine.isInRoster(memberId);
  List<SukoonCollectiveAuditEntryV37> get auditLog => _engine.auditLog;
  List<SukoonPricingConsentRecordV36> get records => _engine.records;
  SukoonPricingConsentRecordV36 recordFor(String memberId) =>
      _engine.recordFor(memberId);
  SukoonCollectiveGateV37 gateAt(int atMinute) => _engine.gateAt(atMinute);
  List<SukoonThresholdAuditEntryV39> get learningAuditLog =>
      List<SukoonThresholdAuditEntryV39>.unmodifiable(_audit);

  /// How many engine generations exist (1 + applied learnings).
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

  /// This event's anonymised fairness report, ready to feed
  /// a future threshold learning as past fairness.
  SukoonFairnessEventReportV38 fairnessEventReport({
    required String eventLabelAr,
    required List<SukoonCollectivePriceQuoteV37> quotes,
    required int atMinute,
  }) => SukoonFairnessEventReportV38(
    eventLabelAr: eventLabelAr,
    report: fairnessReport(quotes: quotes, atMinute: atMinute),
  );

  void _appendAudit({
    required int atMinute,
    required SukoonThresholdAuditKindV39 kind,
    required int oldThreshold,
    required int newThreshold,
    required bool clampedToBounds,
    required int eventCount,
    required int unfairness,
    required int consent,
    required int carriedConsent,
    required String explanationAr,
  }) {
    _audit.add(
      SukoonThresholdAuditEntryV39(
        sequence: _audit.length + 1,
        atMinute: atMinute,
        kind: kind,
        oldThresholdPermille: oldThreshold,
        newThresholdPermille: newThreshold,
        minThresholdPermille: minThresholdPermille,
        maxThresholdPermille: maxThresholdPermille,
        clampedToBounds: clampedToBounds,
        eventCount: eventCount,
        unfairnessPermille: unfairness,
        consentRatePermille: consent,
        carriedConsentCount: carriedConsent,
        explanationAr: explanationAr,
      ),
    );
  }

  SukoonLearnedThresholdV39 _learn(List<SukoonPastFairnessEventV39> events) =>
      learner.learn(
        events: events,
        currentThresholdPermille: thresholdPermille,
        minThresholdPermille: minThresholdPermille,
        maxThresholdPermille: maxThresholdPermille,
      );

  /// Simulate learning from [events]: a forecast with
  /// `applied=false`. The engine, the threshold and every
  /// consent state are untouched; the preview itself is
  /// audited so simulations are never silent either.
  SukoonLearnedThresholdV39 previewThreshold({
    required List<SukoonPastFairnessEventV39> events,
    required int atMinute,
  }) {
    final SukoonLearnedThresholdV39 learned = _learn(events);
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonThresholdAuditKindV39.previewed,
      oldThreshold: learned.oldThresholdPermille,
      newThreshold: learned.newThresholdPermille,
      clampedToBounds: learned.clampedToBounds,
      eventCount: learned.eventCount,
      unfairness: learned.unfairnessPermille,
      consent: learned.consentRatePermille,
      carriedConsent: 0,
      explanationAr:
          'معاينة تعلم (محاكاة): ${learned.explanationAr} '
          'المحاكاة ما غيّرت حاجة — العتبة لسه '
          '${_percentLabel(thresholdPermille)} والموافقات زي '
          'ما هي، وapplied=false.',
    );
    return learned;
  }

  /// Learn from [events] and apply: rebuild the engine at
  /// the learned threshold, consent carried over, everything
  /// audited. A refused or held learning changes nothing and
  /// is audited as exactly that.
  SukoonLearnedThresholdV39 applyLearnedThreshold({
    required List<SukoonPastFairnessEventV39> events,
    required int atMinute,
  }) {
    final SukoonLearnedThresholdV39 learned = _learn(events);
    if (learned.refused || learned.newThresholdPermille == thresholdPermille) {
      _appendAudit(
        atMinute: atMinute,
        kind: learned.refused
            ? SukoonThresholdAuditKindV39.refused
            : SukoonThresholdAuditKindV39.held,
        oldThreshold: learned.oldThresholdPermille,
        newThreshold: learned.newThresholdPermille,
        clampedToBounds: learned.clampedToBounds,
        eventCount: learned.eventCount,
        unfairness: learned.unfairnessPermille,
        consent: learned.consentRatePermille,
        carriedConsent: 0,
        explanationAr:
            '${learned.explanationAr} '
            '${learned.refused ? 'فالتطبيق اترفض والعتبة ثابتة' : 'فالعتبة ثابتة بقرار التعلم'} '
            'عند ${_percentLabel(thresholdPermille)}، والمحرك '
            'والموافقات ما اتلمسوش.',
      );
      return learned;
    }
    final SukoonCollectiveConsentPricingV37 oldEngine = _engine;
    final SukoonCollectiveConsentPricingV37 newEngine =
        SukoonCollectiveConsentPricingV37(
          bounds: bounds,
          rosterMemberIds: rosterMemberIds,
          thresholdPermille: learned.newThresholdPermille,
          declaredAtMinute: atMinute,
          stepPiastres: stepPiastres,
        );
    int carriedConsent = 0;
    int carriedDeclined = 0;
    int reset = 0;
    for (final String memberId in rosterMemberIds) {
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
    final SukoonCollectiveGateV37 gateAfter = newEngine.gateAt(atMinute);
    _pastEngines.add(oldEngine);
    _engine = newEngine;
    _appendAudit(
      atMinute: atMinute,
      kind: SukoonThresholdAuditKindV39.applied,
      oldThreshold: learned.oldThresholdPermille,
      newThreshold: learned.newThresholdPermille,
      clampedToBounds: learned.clampedToBounds,
      eventCount: learned.eventCount,
      unfairness: learned.unfairnessPermille,
      consent: learned.consentRatePermille,
      carriedConsent: carriedConsent,
      explanationAr:
          '${learned.explanationAr} اتطبقت العتبة '
          '${_percentLabel(learned.newThresholdPermille)} '
          '(${_arabicDigits(newEngine.requiredConsentingCount)} '
          'موافقة حية على الأقل من جمهور '
          '${_arabicDigits(audienceSize)}): اتنقلت موافقة '
          '${_arabicDigits(carriedConsent)} عضو بحدودهم '
          'الشخصية وانتهاءاتهم ورفض '
          '${_arabicDigits(carriedDeclined)}'
          '${reset > 0 ? '، و${_arabicDigits(reset)} حالة مسحوبة/منتهية بدأت من «لسه ما اتسألش» وتاريخها محفوظ في سجل الجيل اللي فات' : ''}. '
          '${gateAfter.explanationAr} الأسعار اللي فاتت ما '
          'اتغيّرتش بأثر رجعي، والسقف المعلن '
          '${_piastresLabel(bounds.ceilingPiastres)} ثابت '
          'والتثبيت آخر خطوة في كل سعر.',
    );
    return learned;
  }

  String get summaryAr =>
      'تسعير جماعي بعتبة تتعلم من العدالة: جمهور '
      '${_arabicDigits(audienceSize)} عتبته '
      '${_percentLabel(thresholdPermille)} جوه شريط معلن '
      '${_percentLabel(minThresholdPermille)}..'
      '${_percentLabel(maxThresholdPermille)} '
      '(${_arabicDigits(requiredConsentingCount)} موافقة '
      'حية)، الحدود ${bounds.labelAr}، و'
      '${_arabicDigits(_audit.length)} قيد تعلم متسجل.';

  List<String> get copyLines => <String>[
    'سعر متحرك بعتبة تتعلم من عدالة الماضي',
    summaryAr,
    'ظلم الماضي يرفع العتبة، وعدالته بموافقة قوية تخفضها '
        'خطوة، والموافقة الضعيفة عمرها ما تخفضها.',
    'قبل العتبة الكل على الأساس حتى الموافقين، وبعدها بس '
        'الموافقين يتحركوا، والسقف المعلن ما بيتعداش أبدًا.',
  ];

  /// Anonymised learning audit: threshold history and the
  /// fairness numbers behind it, no member ids anywhere.
  String exportLearningAuditJson() {
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV39Version,
      'kind': 'sukoon-fairness-learned-threshold-audit',
      'bounds': bounds.toJson(),
      'minThresholdPermille': minThresholdPermille,
      'maxThresholdPermille': maxThresholdPermille,
      'currentThresholdPermille': thresholdPermille,
      'generationCount': generationCount,
      'entries': _audit
          .map((SukoonThresholdAuditEntryV39 e) => e.toJson())
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// Deterministic operator audit: learning entries plus
  /// every engine generation's full v37 audit, oldest first.
  String exportAuditJson() {
    final Map<String, Object?> doc = <String, Object?>{
      'version': sukoonSmartV39Version,
      'kind': 'sukoon-fairness-learned-pricing-audit',
      'bounds': bounds.toJson(),
      'stepPiastres': stepPiastres,
      'minThresholdPermille': minThresholdPermille,
      'maxThresholdPermille': maxThresholdPermille,
      'currentThresholdPermille': thresholdPermille,
      'learningEntries': _audit
          .map((SukoonThresholdAuditEntryV39 e) => e.toJson())
          .toList(),
      'generations': <Object?>[
        for (final SukoonCollectiveConsentPricingV37 engine
            in <SukoonCollectiveConsentPricingV37>[..._pastEngines, _engine])
          jsonDecode(engine.exportAuditJson()),
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(doc);
  }

  /// Deterministic operator audit text: learning lines, then
  /// each generation's v37 audit text.
  String exportAuditText() {
    final StringBuffer out = StringBuffer()
      ..writeln(
        '# sukoon-fairness-learned-pricing-audit v$sukoonSmartV39Version',
      )
      ..writeln(
        '# bounds base=${bounds.basePiastres} '
        'floor=${bounds.floorPiastres} cap=${bounds.ceilingPiastres} '
        'step=$stepPiastres thresholdBand='
        '$minThresholdPermille..$maxThresholdPermille '
        'currentThreshold=$thresholdPermille',
      );
    for (final SukoonThresholdAuditEntryV39 e in _audit) {
      out.writeln(
        'LEARN ${e.sequence}|${e.atMinute}|${e.kind.name}|'
        'threshold=${e.oldThresholdPermille}>${e.newThresholdPermille}|'
        'band=${e.minThresholdPermille}..${e.maxThresholdPermille}|'
        'clamped=${e.clampedToBounds}|events=${e.eventCount}|'
        'unfairness=${e.unfairnessPermille}|'
        'consent=${e.consentRatePermille}|'
        'carriedConsent=${e.carriedConsentCount}|'
        '${_escapeTextField(e.explanationAr)}',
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

// ===========================================================================
// Sample / demo factory data + Arabic summary strings for screens
// ===========================================================================

/// Deterministic sample data for screens and demos. Every
/// figure is produced by the real engines above from stated
/// sample inputs — declared sample data, never presented as a
/// real user, audience or event.
class SukoonSmartSampleV39 {
  const SukoonSmartSampleV39._();

  static const int sampleTodayDayIndex = 200;
  static const int sampleAnchorMinute = 7 * 60;

  /// Island opened early (٦:٤٥), voice heard later (٧:٣٠):
  /// both channels liked, each at its own learned offset.
  static List<SukoonMorningChannelEventV38> morningEvents() =>
      <SukoonMorningChannelEventV38>[
        for (int d = 193; d <= 199; d++)
          SukoonMorningChannelEventV38(
            dayIndex: d,
            minuteOfDay: 6 * 60 + 45,
            kind: SukoonMorningChannelEventKindV38.islandOpened,
          ),
        for (int d = 194; d <= 199; d++)
          SukoonMorningChannelEventV38(
            dayIndex: d,
            minuteOfDay: 7 * 60 + 30,
            kind: SukoonMorningChannelEventKindV38.voiceHeard,
          ),
        const SukoonMorningChannelEventV38(
          dayIndex: 198,
          minuteOfDay: 7 * 60 + 5,
          kind: SukoonMorningChannelEventKindV38.voiceIgnored,
        ),
        const SukoonMorningChannelEventV38(
          dayIndex: 199,
          minuteOfDay: 180,
          kind: SukoonMorningChannelEventKindV38.voiceHeard,
          urgent: true,
        ),
      ];

  static SukoonMorningChannelTimingProfileV39 morningTimingProfile() =>
      const SukoonMorningChannelTimingLearnerV39().learn(
        events: morningEvents(),
        todayDayIndex: sampleTodayDayIndex,
        anchorMinuteOfDay: sampleAnchorMinute,
      );

  static SukoonQuietHoursV36 sampleQuietHours() => const SukoonQuietHoursV36(
    startMinuteOfDay: 22 * 60,
    endMinuteOfDay: 7 * 60,
  );

  static SukoonMorningChannelTimingPlanV39 morningPlan() =>
      const SukoonMorningChannelTimingPlannerV39().plan(
        profile: morningTimingProfile(),
        quietHours: sampleQuietHours(),
      );

  /// The v38 sample song taken to an audience vote: five
  /// silent voters put Omar on lead mid-line; the switch
  /// lands at the next boundary, declared.
  static SukoonAudienceVoteKaraokeSessionV39 karaokeVoteSession() {
    final SukoonAudienceVoteKaraokeSessionV39 session =
        SukoonAudienceVoteKaraokeSessionV39(
          distribution: SukoonSmartSampleV38.karaokeDistribution(),
        );
    for (int i = 1; i <= 5; i++) {
      session.castVote(
        voterId: 'sample-voter-$i',
        singerId: 'omar',
        toRole: SukoonKaraokeRoleV37.lead,
        atMs: 9000 + i * 100,
      );
    }
    session.castVote(
      voterId: 'sample-voter-6',
      singerId: 'laila',
      toRole: SukoonKaraokeRoleV37.lead,
      atMs: 9700,
    );
    session.closeVoting(atMs: 9900);
    return session;
  }

  static SukoonDeclaredPriceBoundsV36 sampleBounds() =>
      SukoonSmartSampleV38.sampleBounds();

  static List<String> _roster(String prefix, int count) => <String>[
    for (int i = 1; i <= count; i++) '$prefix-${i.toString().padLeft(3, '0')}',
  ];

  /// Past events that ran unfair: wide spreads under a low
  /// threshold — the learned threshold should rise.
  static List<SukoonPastFairnessEventV39> unfairPastEvents() =>
      const <SukoonPastFairnessEventV39>[
        SukoonPastFairnessEventV39(
          eventLabelAr: 'حفلة الربيع (عينة)',
          giniPermille: 180,
          spreadPermilleOfBase: 300,
          consentRatePermille: 620,
          thresholdPermille: 600,
          pricedCount: 120,
          rosterCount: 200,
          collectiveActive: true,
        ),
        SukoonPastFairnessEventV39(
          eventLabelAr: 'حفلة الصيف (عينة)',
          giniPermille: 220,
          spreadPermilleOfBase: 350,
          consentRatePermille: 580,
          thresholdPermille: 600,
          pricedCount: 90,
          rosterCount: 150,
          collectiveActive: true,
        ),
      ];

  /// Theatre audience whose threshold learned upward from
  /// the unfair past, consent carried over the rebuild.
  static SukoonFairnessLearnedPricingV39 learnedPricing() {
    final List<String> roster = _roster('learned-member', 40);
    final SukoonFairnessLearnedPricingV39 pricing =
        SukoonFairnessLearnedPricingV39(
          bounds: sampleBounds(),
          rosterMemberIds: roster,
          minThresholdPermille: 500,
          maxThresholdPermille: 850,
          initialThresholdPermille: 600,
          declaredAtMinute: 0,
        );
    for (int i = 0; i < 28; i++) {
      pricing.grant(memberId: roster[i], atMinute: 10 + i);
    }
    pricing.previewThreshold(events: unfairPastEvents(), atMinute: 100);
    pricing.applyLearnedThreshold(events: unfairPastEvents(), atMinute: 110);
    return pricing;
  }

  /// Arabic summary lines for a v39 smart screen, every figure
  /// computed live from the sample factories above.
  static List<String> summaryLinesAr() {
    final SukoonMorningChannelTimingProfileV39 profile = morningTimingProfile();
    final SukoonMorningChannelTimingPlanV39 plan = morningPlan();
    final SukoonMorningChannelTimingPlanV39 urgent =
        const SukoonMorningChannelTimingPlannerV39().plan(
          profile: profile,
          quietHours: sampleQuietHours(),
          urgent: true,
          nowMinuteOfDay: 360,
        );
    final SukoonAudienceVoteKaraokeSessionV39 voteSession =
        karaokeVoteSession();
    final SukoonFairnessLearnedPricingV39 pricing = learnedPricing();
    return <String>[
      'سكون v39 الذكي — عينة معلنة، كل رقم محسوب من المحركات',
      profile.summaryAr,
      plan.summaryAr,
      'عاجل: ${urgent.summaryAr}',
      voteSession.summaryAr,
      pricing.summaryAr,
    ];
  }
}
