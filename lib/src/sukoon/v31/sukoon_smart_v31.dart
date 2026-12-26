// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v31 (smart) — the morning summary learns *when*, a
/// proposed rule is rehearsed for a week before it is applied, a
/// duet is aligned segment by segment, and a silent audience gets
/// tickets and a clap island.
///
/// Four linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no recording, no socket, no network,
/// no timers — every clock is injected or passed in, so results
/// are deterministic and testable):
///
///  * [SukoonPersonalSummaryTimeLearner] — v30 learned *what* to do
///    with a channel from morning-summary open/ignore. This learns
///    *when* that channel's summary should land: decayed open/ignore
///    evidence bucketed by hour of day, per channel, with a
///    confidence and an Arabic explanation that shows its numbers.
///    Too little evidence, or no hour the user actually opens, is
///    reported as such — it never invents a time. Urgent outcomes
///    are excluded from learning, as in v30.
///  * [SukoonChannelRuleWeekSimulator] — before the host applies a
///    v30 [SukoonChannelRuleProposal], rehearse it: replay (or
///    forecast) seven days of that channel's notifications under
///    the proposed rule and under the current one, and compare
///    delivered / deferred-to-morning / digested-weekly counts.
///    Urgent notifications deliver immediately under every rule,
///    proposed or current. Simulating applies nothing.
///  * [SukoonDuetSegmentAligner] — v30 aligned a whole duet take;
///    this aligns it verse by verse and chorus by chorus (the
///    host names the segments and supplies each segment's onsets),
///    so a chorus that drifts is visible even when the verse is
///    tight. Per-segment offset/drift/grade, an overall fit, and
///    a corrected timeline export. Plus a WAV export seam:
///    [SukoonWavExportAdapter] for the host's own file handling
///    and [SukoonWavWriter], a pure-Dart RIFF/WAVE PCM16 writer
///    for samples the host supplies. Nothing here records audio.
///  * [SukoonAudienceTicket] + [SukoonLiveClapIsland] — silent
///    audience, continued from v30's room: a ticket payload with
///    a checksum and an expiry, rendered with v29's QR-H encoder
///    ([SukoonQrCodeH]) and seed view, verified with Arabic
///    reasons for tamper/expiry; and a live clap island state
///    model — per-listener rate limit, exponential decay computed
///    from timestamps on read (no timer), and the pill data a
///    Dynamic-Island-style surface renders.
///
/// Honest limits, stated where they bite: a ticket checksum
/// detects corruption and casual edits, it is not a signature —
/// anyone who can read the format can forge one, so a host that
/// needs anti-forgery must sign server-side. WAV bytes are only
/// as real as the samples the host hands in; empty samples are
/// reported as insufficient data, never padded into fake audio.
///
/// Design: calm identity (docs/ANTI_SLOP.md). Solid surfaces, one
/// sage accent, gold only as the seed micro-mark, ledger rows,
/// Arabic body line-height 1.8, never letter-spaced Arabic.
/// Glass appears only where it is functional (the clap island
/// pill). No glow, no gradient text, no emoji icons, no hype copy.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../v27/sukoon_smart_v27.dart';
import '../v29/sukoon_smart_v29.dart';
import '../v30/sukoon_smart_v30.dart';

/// Version stamp for v31 smart artifacts.
const String sukoonSmartV31Version = '31.0.0';

// Palette (file-local, mirrors v27–v30 anti-slop tokens) ---------------------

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

/// «٧:٣٠ صباحًا» / «٩:٠٠ مساءً» for a 24h hour + minute.
String sukoonArabicClockLabel(int hour, int minute) {
  final int h24 = hour % 24;
  final int h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  final String period = h24 < 12 ? 'صباحًا' : 'مساءً';
  final String mm = minute.toString().padLeft(2, '0');
  final String mmAr = mm
      .split('')
      .map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)])
      .join();
  return '${_arabicDigits(h12)}:$mmAr $period';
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
              child: Container(width: fill, height: 4, color: _sage),
            ),
            PositionedDirectional(
              start: (fill - 4).clamp(0.0, math.max(0.0, w - 8)),
              top: 1,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: _gold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

double _round3(double v) => (v * 1000).round() / 1000;

// ===========================================================================
// 1a. Personal summary time per channel, learned by hour
// ===========================================================================

/// Decayed open/ignore evidence for one channel in one hour of day.
@immutable
class SukoonSummaryHourStats {
  const SukoonSummaryHourStats({
    required this.hour,
    required this.decayedOpens,
    required this.decayedIgnores,
    required this.rawOpens,
    required this.rawIgnores,
  });

  /// 0..23, in the host's local time as recorded on the events.
  final int hour;
  final double decayedOpens;
  final double decayedIgnores;
  final int rawOpens;
  final int rawIgnores;

  double get evidence => decayedOpens + decayedIgnores;

  /// Raw decayed open rate; 0 when there is no evidence.
  double get openRate => evidence <= 0 ? 0 : decayedOpens / evidence;

  /// Laplace-smoothed open rate `(opens + 1) / (evidence + 2)`:
  /// one lucky open in an otherwise unseen hour does not read as
  /// certainty.
  double get smoothedOpenRate => (decayedOpens + 1) / (evidence + 2);

  String get labelAr => sukoonArabicClockLabel(hour, 0);

  Map<String, Object?> toJson() => <String, Object?>{
    'hour': hour,
    'decayedOpens': _round3(decayedOpens),
    'decayedIgnores': _round3(decayedIgnores),
    'rawOpens': rawOpens,
    'rawIgnores': rawIgnores,
    'openRate': _round3(openRate),
  };
}

/// Whether a summary-time suggestion could honestly be made.
enum SukoonSummaryTimeStatus {
  /// A best hour stands out with enough evidence behind it.
  ready,

  /// Not enough decayed evidence yet; keep the current time.
  insufficientData,

  /// Evidence exists, but the user opens this channel in no hour
  /// often enough for a time change to be the answer.
  noHourWorks,
}

extension SukoonSummaryTimeStatusX on SukoonSummaryTimeStatus {
  String get labelAr => switch (this) {
    SukoonSummaryTimeStatus.ready => 'في وقت أنسب واضح',
    SukoonSummaryTimeStatus.insufficientData => 'لسه البيانات قليلة',
    SukoonSummaryTimeStatus.noHourWorks => 'مفيش ساعة بتتفتح فيها',
  };
}

/// One channel's suggested personal summary time — or an honest
/// refusal to suggest one, with the numbers either way.
@immutable
class SukoonSummaryTimeSuggestion {
  const SukoonSummaryTimeSuggestion({
    required this.appId,
    required this.channelId,
    required this.channelLabelAr,
    required this.status,
    required this.suggestedHour,
    required this.suggestedMinute,
    required this.confidence,
    required this.explanationAr,
    required this.hours,
    required this.evidence,
    required this.urgentExcluded,
    required this.currentHour,
  });

  final String appId;
  final String channelId;
  final String channelLabelAr;
  final SukoonSummaryTimeStatus status;

  /// 0..23; null unless [status] is ready. Never invented.
  final int? suggestedHour;

  /// Weighted-median minute of opens in the best hour, rounded to
  /// the nearest quarter hour. Null with [suggestedHour].
  final int? suggestedMinute;

  /// 0..1. Grows with total evidence, with the best hour's open
  /// rate, and with its separation from the runner-up hour.
  final double confidence;
  final String explanationAr;

  /// Every hour that has evidence, best first.
  final List<SukoonSummaryHourStats> hours;

  /// Total decayed evidence across all hours (urgent excluded).
  final double evidence;

  /// Urgent outcomes seen but excluded from learning.
  final int urgentExcluded;

  /// The hour the summary currently lands, when the host said so.
  final int? currentHour;

  bool get sufficientData => status == SukoonSummaryTimeStatus.ready;

  SukoonSummaryHourStats? get bestHour => hours.isEmpty ? null : hours.first;

  /// Signed hours from [currentHour] to [suggestedHour], wrapped
  /// to −12..+12; null when either is unknown.
  int? get deltaHours {
    if (suggestedHour == null || currentHour == null) return null;
    int d = suggestedHour! - currentHour!;
    if (d > 12) d -= 24;
    if (d < -12) d += 24;
    return d;
  }

  String get suggestedLabelAr => suggestedHour == null
      ? 'خليك على وقتك الحالي'
      : sukoonArabicClockLabel(suggestedHour!, suggestedMinute ?? 0);

  String get confidenceLabelAr =>
      'ثقة ${_arabicDigits((confidence * 100).round())}٪';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV31Version,
    'appId': appId,
    'channelId': channelId,
    'channelLabelAr': channelLabelAr,
    'status': status.name,
    'suggestedHour': suggestedHour,
    'suggestedMinute': suggestedMinute,
    'confidence': _round3(confidence),
    'explanationAr': explanationAr,
    'evidence': _round3(evidence),
    'urgentExcluded': urgentExcluded,
    'currentHour': currentHour,
    'hours': hours.map((h) => h.toJson()).toList(),
  };

  String exportJson() => jsonEncode(toJson());
}

/// Learns each channel's best summary hour from open/ignore history.
///
/// Method (stated, inspectable): the host's
/// [SukoonMorningEngagementEvent]s for the channel — the same
/// history v30 learns rules from — are bucketed by the hour they
/// happened in, weighted by exponential decay (half-life
/// [halfLifeDays], so last month weighs less than yesterday).
/// Urgent outcomes are counted and excluded. Each hour is scored
/// by its Laplace-smoothed open rate scaled by how much evidence
/// the hour itself carries, `smoothed × (1 − e^(−hourEvidence/3))`,
/// so a single open at an odd hour cannot beat a habit.
///
/// A suggestion is made only when total decayed evidence reaches
/// [minEvidence], the best hour carries [minHourEvidence], and its
/// smoothed open rate reaches [minOpenRate]. Otherwise the result
/// says why not, in Arabic, and suggests nothing.
///
/// This suggests a time; it does not move any schedule. The host
/// applies it (or not), exactly as with v30's rule proposals.
class SukoonPersonalSummaryTimeLearner {
  const SukoonPersonalSummaryTimeLearner({
    this.halfLifeDays = 14,
    this.minEvidence = 4,
    this.minHourEvidence = 1.5,
    this.minOpenRate = 0.4,
  });

  /// Days for an outcome's weight to halve.
  final double halfLifeDays;

  /// Minimum total decayed evidence before any suggestion.
  final double minEvidence;

  /// Minimum decayed evidence in the best hour itself.
  final double minHourEvidence;

  /// Minimum smoothed open rate in the best hour. Below it, the
  /// honest answer is that timing is not this channel's problem.
  final double minOpenRate;

  double _weight(DateTime eventAt, DateTime at) {
    final double ageDays =
        at.difference(eventAt).inMicroseconds / Duration.microsecondsPerDay;
    if (ageDays <= 0) return 1;
    return math.pow(0.5, ageDays / halfLifeDays).toDouble();
  }

  static double _hourScore(SukoonSummaryHourStats h) =>
      h.smoothedOpenRate * (1 - math.exp(-h.evidence / 3));

  /// Suggestion for one channel from [events] (any channels may be
  /// mixed in; only this channel's are read). [currentHour] is
  /// where the summary lands today, for the delta in the
  /// explanation. [at] defaults to the latest event time, else now.
  SukoonSummaryTimeSuggestion suggest({
    required Iterable<SukoonMorningEngagementEvent> events,
    required String appId,
    required String channelId,
    int? currentHour,
    DateTime? at,
  }) {
    final List<SukoonMorningEngagementEvent> mine =
        events
            .where((e) => e.appId == appId && e.channelId == channelId)
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    final DateTime when = at ?? (mine.isEmpty ? DateTime.now() : mine.last.at);
    String label = channelId;
    int urgentExcluded = 0;
    final Map<int, (double, double, int, int)> buckets =
        <int, (double, double, int, int)>{};
    // Weighted minutes of opens, per hour, for the suggested minute.
    final Map<int, List<(int, double)>> openMinutes =
        <int, List<(int, double)>>{};
    for (final SukoonMorningEngagementEvent e in mine) {
      label = e.labelAr;
      if (e.isUrgent) {
        urgentExcluded++;
        continue;
      }
      final double w = _weight(e.at, when);
      final (double o, double i, int ro, int ri) =
          buckets[e.at.hour] ?? (0, 0, 0, 0);
      if (e.outcome == SukoonMorningOutcome.opened) {
        buckets[e.at.hour] = (o + w, i, ro + 1, ri);
        (openMinutes[e.at.hour] ??= <(int, double)>[]).add((e.at.minute, w));
      } else {
        buckets[e.at.hour] = (o, i + w, ro, ri + 1);
      }
    }
    final List<SukoonSummaryHourStats> hours = <SukoonSummaryHourStats>[
      for (final MapEntry<int, (double, double, int, int)> entry
          in buckets.entries)
        SukoonSummaryHourStats(
          hour: entry.key,
          decayedOpens: entry.value.$1,
          decayedIgnores: entry.value.$2,
          rawOpens: entry.value.$3,
          rawIgnores: entry.value.$4,
        ),
    ]..sort((a, b) => _hourScore(b).compareTo(_hourScore(a)));
    final double evidence = hours.fold(0.0, (s, h) => s + h.evidence);

    SukoonSummaryTimeSuggestion result({
      required SukoonSummaryTimeStatus status,
      required int? hour,
      required int? minute,
      required double confidence,
      required String explanationAr,
    }) => SukoonSummaryTimeSuggestion(
      appId: appId,
      channelId: channelId,
      channelLabelAr: label,
      status: status,
      suggestedHour: hour,
      suggestedMinute: minute,
      confidence: confidence.clamp(0.0, 0.99),
      explanationAr: explanationAr,
      hours: List<SukoonSummaryHourStats>.unmodifiable(hours),
      evidence: evidence,
      urgentExcluded: urgentExcluded,
      currentHour: currentHour,
    );

    if (evidence < minEvidence || hours.isEmpty) {
      return result(
        status: SukoonSummaryTimeStatus.insufficientData,
        hour: null,
        minute: null,
        confidence: 0,
        explanationAr:
            'لسه ما عندناش تاريخ كفاية مع «$label» عشان نقترح وقت ملخص '
            'شخصي — محتاجين حوالي ${_arabicDigits(minEvidence.ceil())} '
            'مرات فتح أو تجاهل على الأقل، ودلوقتي عندنا '
            '${_arabicDigits(evidence.round())}. خليك على وقتك الحالي '
            'لحد ما الصورة توضح.',
      );
    }
    final SukoonSummaryHourStats best = hours.first;
    if (best.evidence < minHourEvidence) {
      return result(
        status: SukoonSummaryTimeStatus.insufficientData,
        hour: null,
        minute: null,
        confidence: 0,
        explanationAr:
            'فتحك وتجاهلك لـ«$label» متوزعين على ساعات كتير ومفيش '
            'ساعة واحدة وراها تاريخ كفاية — فمش هنخترع وقت. خليك '
            'على وقتك الحالي وكمل، وهنقترح لما عادة تبان.',
      );
    }
    if (best.smoothedOpenRate < minOpenRate) {
      return result(
        status: SukoonSummaryTimeStatus.noHourWorks,
        hour: null,
        minute: null,
        confidence: (1 - math.exp(-evidence / 6)) * 0.6,
        explanationAr:
            'حتى أحسن ساعة لـ«$label» (${best.labelAr}) بتفتح فيها '
            '${_arabicDigits(best.rawOpens)} وبتسيب '
            '${_arabicDigits(best.rawIgnores)} — المشكلة مش في '
            'التوقيت، القناة نفسها مش بتفرق معاك. تغيير الوقت مش '
            'هيصلحها؛ فكر في قاعدة ملخص أسبوعي بدل كده.',
      );
    }

    final double bestScore = _hourScore(best);
    final double runnerScore = hours.length > 1 ? _hourScore(hours[1]) : 0;
    final double separation = bestScore <= 0
        ? 0
        : ((bestScore - runnerScore) / bestScore).clamp(0.0, 1.0);
    final double confidence =
        (1 - math.exp(-evidence / 6)) *
        (0.4 + 0.35 * best.smoothedOpenRate + 0.25 * separation);

    // Weighted-median minute of opens in the best hour, quartered.
    int minute = 0;
    final List<(int, double)> mins =
        openMinutes[best.hour] ?? const <(int, double)>[];
    if (mins.isNotEmpty) {
      final List<(int, double)> sorted = List<(int, double)>.of(mins)
        ..sort((a, b) => a.$1.compareTo(b.$1));
      final double totalW = sorted.fold(0.0, (s, m) => s + m.$2);
      double acc = 0;
      int medianMinute = sorted.last.$1;
      for (final (int m, double w) in sorted) {
        acc += w;
        if (acc >= totalW / 2) {
          medianMinute = m;
          break;
        }
      }
      minute = ((medianMinute / 15).round() * 15) % 60;
    }

    final String deltaNote = currentHour == null
        ? ''
        : best.hour == currentHour
        ? ' وهو نفس وقتك الحالي، فمفيش تغيير مطلوب.'
        : ' بدل ${sukoonArabicClockLabel(currentHour, 0)} دلوقتي.';
    return result(
      status: SukoonSummaryTimeStatus.ready,
      hour: best.hour,
      minute: minute,
      confidence: confidence,
      explanationAr:
          'بتفتح «$label» أكتر حاجة حوالين '
          '${sukoonArabicClockLabel(best.hour, minute)}: فتحت '
          '${_arabicDigits(best.rawOpens)} وسيبت '
          '${_arabicDigits(best.rawIgnores)} في الساعة دي، والأحدث '
          'وزنها أكبر. بنقترح ملخصها يوصلك في الوقت ده$deltaNote '
          'والعاجل منها هيفضل يوصلك فورًا مهما كان الوقت.',
    );
  }

  /// Suggestions for every channel present in [events], ready
  /// ones first, then by confidence. [currentHourFor] optionally
  /// reports each channel's current summary hour.
  List<SukoonSummaryTimeSuggestion> suggestAll({
    required Iterable<SukoonMorningEngagementEvent> events,
    int? Function(String appId, String channelId)? currentHourFor,
    DateTime? at,
  }) {
    final List<SukoonMorningEngagementEvent> all = events.toList();
    final Set<(String, String)> pairs = <(String, String)>{
      for (final SukoonMorningEngagementEvent e in all) (e.appId, e.channelId),
    };
    final List<SukoonSummaryTimeSuggestion> out =
        <SukoonSummaryTimeSuggestion>[
          for (final (String appId, String channelId) in pairs)
            suggest(
              events: all,
              appId: appId,
              channelId: channelId,
              currentHour: currentHourFor?.call(appId, channelId),
              at: at,
            ),
        ]..sort((a, b) {
          final int byReady =
              (b.sufficientData ? 1 : 0) - (a.sufficientData ? 1 : 0);
          return byReady != 0 ? byReady : b.confidence.compareTo(a.confidence);
        });
    return out;
  }

  /// Convenience over a v30 engine's recorded history.
  SukoonSummaryTimeSuggestion suggestFromEngine(
    SukoonMorningLearningEngine engine, {
    required String appId,
    required String channelId,
    int? currentHour,
    DateTime? at,
  }) => suggest(
    events: engine.events,
    appId: appId,
    channelId: channelId,
    currentHour: currentHour,
    at: at,
  );
}

/// One channel's summary-time suggestion as a ledger panel:
/// explanation first, the best hours behind it, then apply/keep
/// as plain words the host wires up. Nothing is applied here.
class SukoonSummaryTimeSuggestionCard extends StatelessWidget {
  const SukoonSummaryTimeSuggestionCard({
    super.key,
    required this.suggestion,
    this.onApply,
    this.onKeepCurrent,
    this.maxHoursShown = 3,
  });
  final SukoonSummaryTimeSuggestion suggestion;
  final VoidCallback? onApply;
  final VoidCallback? onKeepCurrent;
  final int maxHoursShown;

  @override
  Widget build(BuildContext context) {
    final List<SukoonSummaryHourStats> shown = suggestion.hours
        .take(maxHoursShown)
        .toList();
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'وقت الملخص الشخصي — ${suggestion.channelLabelAr}',
            titleAr: suggestion.sufficientData
                ? 'الأنسب: ${suggestion.suggestedLabelAr}'
                : suggestion.status.labelAr,
            noteAr: suggestion.explanationAr,
          ),
          if (suggestion.sufficientData) ...<Widget>[
            _Meter(fraction: suggestion.confidence),
            const SizedBox(height: 4),
          ],
          for (int i = 0; i < shown.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label: shown[i].labelAr,
              value:
                  'فتح ${_arabicDigits(shown[i].rawOpens)} · '
                  'ساب ${_arabicDigits(shown[i].rawIgnores)}',
              note: i == 0 && suggestion.sufficientData
                  ? 'دي الساعة اللي بنقترحها — ${suggestion.confidenceLabelAr}'
                  : null,
              last: i == shown.length - 1,
            ),
          if (shown.isEmpty)
            const _LedgerRow(
              index: '01',
              label: 'التاريخ',
              value: 'لسه فاضي',
              note: 'كل مرة تفتح أو تسيب حاجة في الملخص بتعلمنا',
              last: true,
            ),
          if (suggestion.sufficientData &&
              (onApply != null || onKeepCurrent != null))
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApply != null)
                  _TextAction(labelAr: 'خليه في الوقت ده', onTap: onApply!),
                if (onKeepCurrent != null)
                  _TextAction(
                    labelAr: 'خليك على الحالي',
                    onTap: onKeepCurrent!,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 1b. Week simulation of a proposed channel rule, before applying it
// ===========================================================================

/// What happens to one notification under a channel rule.
/// Urgent is always [delivered], under every rule.
enum SukoonSimulatedFate {
  /// Interrupts now (including every urgent notification).
  delivered,

  /// Held for the next morning summary.
  deferred,

  /// Held for the weekly digest.
  digested,
}

extension SukoonSimulatedFateX on SukoonSimulatedFate {
  String get labelAr => switch (this) {
    SukoonSimulatedFate.delivered => 'هيوصلك فورًا',
    SukoonSimulatedFate.deferred => 'هيستنى ملخص الصبح',
    SukoonSimulatedFate.digested => 'هيتجمع في الملخص الأسبوعي',
  };
}

/// One notification in a simulation week: either replayed from the
/// host's real history or generated by a forecast. Only the
/// channel, urgency and moment matter to the counts.
@immutable
class SukoonSimulatedNotification {
  const SukoonSimulatedNotification({
    required this.appId,
    required this.channelId,
    required this.at,
    this.urgency = SukoonNotificationUrgency.normal,
    this.titleAr,
  });

  final String appId;
  final String channelId;
  final DateTime at;
  final SukoonNotificationUrgency urgency;
  final String? titleAr;

  bool get isUrgent => urgency == SukoonNotificationUrgency.urgent;

  /// From a v29 incoming notification at a known moment.
  factory SukoonSimulatedNotification.fromIncoming(
    SukoonIncomingNotification n, {
    required DateTime at,
  }) => SukoonSimulatedNotification(
    appId: n.appId,
    channelId: n.channelId,
    at: at,
    urgency: n.urgency,
    titleAr: n.titleAr,
  );
}

/// Delivered / deferred / digested counts for one rule over a week.
@immutable
class SukoonRuleWeekCounts {
  const SukoonRuleWeekCounts({
    required this.delivered,
    required this.deferred,
    required this.digested,
    required this.urgentDelivered,
  });

  static const SukoonRuleWeekCounts zero = SukoonRuleWeekCounts(
    delivered: 0,
    deferred: 0,
    digested: 0,
    urgentDelivered: 0,
  );

  final int delivered;
  final int deferred;
  final int digested;

  /// Urgent notifications inside [delivered]. Always all of them:
  /// no rule, proposed or current, holds urgent back.
  final int urgentDelivered;

  int get total => delivered + deferred + digested;

  /// Non-urgent interruptions: delivered minus the urgent that
  /// would have interrupted under any rule.
  int get interruptions => delivered - urgentDelivered;

  SukoonRuleWeekCounts operator +(SukoonRuleWeekCounts other) =>
      SukoonRuleWeekCounts(
        delivered: delivered + other.delivered,
        deferred: deferred + other.deferred,
        digested: digested + other.digested,
        urgentDelivered: urgentDelivered + other.urgentDelivered,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'delivered': delivered,
    'deferred': deferred,
    'digested': digested,
    'urgentDelivered': urgentDelivered,
    'total': total,
  };
}

/// One simulated day: the date and both rules' counts for it.
@immutable
class SukoonRuleSimulationDay {
  const SukoonRuleSimulationDay({
    required this.date,
    required this.proposed,
    required this.current,
  });

  /// Local midnight starting the simulated day.
  final DateTime date;
  final SukoonRuleWeekCounts proposed;
  final SukoonRuleWeekCounts current;

  static const List<String> _weekdaysAr = <String>[
    'الاتنين',
    'التلات',
    'الأربع',
    'الخميس',
    'الجمعة',
    'السبت',
    'الحد',
  ];

  String get weekdayLabelAr => _weekdaysAr[date.weekday - 1];

  Map<String, Object?> toJson() => <String, Object?>{
    'date': date.toIso8601String(),
    'proposed': proposed.toJson(),
    'current': current.toJson(),
  };
}

/// The result of rehearsing a proposed rule for seven days:
/// proposed vs current counts, per day and in total, with an
/// Arabic verdict. Nothing was applied to produce this.
@immutable
class SukoonRuleWeekSimulation {
  const SukoonRuleWeekSimulation({
    required this.appId,
    required this.channelId,
    required this.channelLabelAr,
    required this.proposedKind,
    required this.currentKind,
    required this.days,
    required this.proposed,
    required this.current,
    required this.verdictAr,
    required this.explanationAr,
    required this.isForecast,
    required this.outsideWindow,
    required this.otherChannels,
  });

  final String appId;
  final String channelId;
  final String channelLabelAr;
  final SukoonChannelRuleKind proposedKind;

  /// The rule in force today; null means no learned rule (normal
  /// scheduling, which this simulation counts as delivered).
  final SukoonChannelRuleKind? currentKind;

  /// Exactly seven days, in order, even when some are empty.
  final List<SukoonRuleSimulationDay> days;
  final SukoonRuleWeekCounts proposed;
  final SukoonRuleWeekCounts current;
  final String verdictAr;
  final String explanationAr;

  /// True when counts come from an expected-per-day forecast
  /// rather than replayed history — stated, never disguised.
  final bool isForecast;

  /// Channel notifications outside the seven-day window, excluded.
  final int outsideWindow;

  /// Notifications of other channels in the input, untouched by
  /// this rule and excluded from the counts.
  final int otherChannels;

  int get total => proposed.total;

  /// Proposed minus current interruptions. Negative = calmer week.
  int get interruptionDelta => proposed.interruptions - current.interruptions;

  /// False when the week contained nothing to simulate.
  bool get sufficientData => total > 0;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV31Version,
    'appId': appId,
    'channelId': channelId,
    'channelLabelAr': channelLabelAr,
    'proposedKind': proposedKind.name,
    'currentKind': currentKind?.name,
    'isForecast': isForecast,
    'outsideWindow': outsideWindow,
    'otherChannels': otherChannels,
    'interruptionDelta': interruptionDelta,
    'proposed': proposed.toJson(),
    'current': current.toJson(),
    'days': days.map((d) => d.toJson()).toList(),
    'verdictAr': verdictAr,
    'explanationAr': explanationAr,
  };

  String exportJson() => jsonEncode(toJson());
}

/// Rehearses a proposed channel rule over seven days before the
/// host applies it, comparing against the rule in force today.
///
/// Fate mapping (stated): urgent always delivers; otherwise
/// [SukoonChannelRuleKind.deliverImmediately] delivers,
/// [SukoonChannelRuleKind.morningSummaryOnly] defers to the next
/// morning summary, [SukoonChannelRuleKind.weeklyDigestOnly]
/// digests weekly, and no rule at all counts as delivered (normal
/// scheduling decides, and the simulation says so rather than
/// pretending to know the host's other policies).
///
/// Two inputs: [simulate] replays the host's real notifications
/// for the week starting [startAt]; [simulateForecast] spreads an
/// expected daily volume (with an urgent share) deterministically
/// across the week when no history exists. Either way this class
/// holds no state and applies nothing — the v30 engine's rules
/// are read, never written, by [simulateProposal].
class SukoonChannelRuleWeekSimulator {
  const SukoonChannelRuleWeekSimulator();

  static const int simulationDays = 7;

  /// The fate of one notification under [kind] (null = no rule).
  static SukoonSimulatedFate fateFor({
    required SukoonChannelRuleKind? kind,
    required SukoonNotificationUrgency urgency,
  }) {
    if (urgency == SukoonNotificationUrgency.urgent) {
      return SukoonSimulatedFate.delivered;
    }
    return switch (kind) {
      null ||
      SukoonChannelRuleKind.deliverImmediately => SukoonSimulatedFate.delivered,
      SukoonChannelRuleKind.morningSummaryOnly => SukoonSimulatedFate.deferred,
      SukoonChannelRuleKind.weeklyDigestOnly => SukoonSimulatedFate.digested,
    };
  }

  SukoonRuleWeekCounts _countDay(
    List<SukoonSimulatedNotification> day,
    SukoonChannelRuleKind? kind,
  ) {
    int delivered = 0;
    int deferred = 0;
    int digested = 0;
    int urgent = 0;
    for (final SukoonSimulatedNotification n in day) {
      switch (fateFor(kind: kind, urgency: n.urgency)) {
        case SukoonSimulatedFate.delivered:
          delivered++;
          if (n.isUrgent) urgent++;
        case SukoonSimulatedFate.deferred:
          deferred++;
        case SukoonSimulatedFate.digested:
          digested++;
      }
    }
    return SukoonRuleWeekCounts(
      delivered: delivered,
      deferred: deferred,
      digested: digested,
      urgentDelivered: urgent,
    );
  }

  /// Replays [notifications] over the seven days starting at
  /// [startAt]'s local midnight. Only this channel's count;
  /// others and out-of-window items are reported, not hidden.
  SukoonRuleWeekSimulation simulate({
    required String appId,
    required String channelId,
    String? channelLabelAr,
    required SukoonChannelRuleKind proposedKind,
    SukoonChannelRuleKind? currentKind,
    required Iterable<SukoonSimulatedNotification> notifications,
    required DateTime startAt,
  }) {
    final DateTime start = DateTime(startAt.year, startAt.month, startAt.day);
    final List<List<SukoonSimulatedNotification>> byDay =
        List<List<SukoonSimulatedNotification>>.generate(
          simulationDays,
          (_) => <SukoonSimulatedNotification>[],
        );
    int outside = 0;
    int other = 0;
    for (final SukoonSimulatedNotification n in notifications) {
      if (n.appId != appId || n.channelId != channelId) {
        other++;
        continue;
      }
      final int dayIndex = DateTime(
        n.at.year,
        n.at.month,
        n.at.day,
      ).difference(start).inDays;
      if (dayIndex < 0 || dayIndex >= simulationDays) {
        outside++;
        continue;
      }
      byDay[dayIndex].add(n);
    }
    return _build(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr ?? channelId,
      proposedKind: proposedKind,
      currentKind: currentKind,
      start: start,
      byDay: byDay,
      isForecast: false,
      outsideWindow: outside,
      otherChannels: other,
    );
  }

  /// Forecast variant: [expectedPerDay] notifications a day for
  /// this channel, [urgentPerDay] of them urgent (clamped to the
  /// total). Fractional expectations are spread across the week
  /// by cumulative rounding, so 2.5/day becomes 17 or 18 over the
  /// week, never a silent 14 or 21. The result is labelled a
  /// forecast in its verdict and [SukoonRuleWeekSimulation.isForecast].
  SukoonRuleWeekSimulation simulateForecast({
    required String appId,
    required String channelId,
    String? channelLabelAr,
    required SukoonChannelRuleKind proposedKind,
    SukoonChannelRuleKind? currentKind,
    required double expectedPerDay,
    double urgentPerDay = 0,
    required DateTime startAt,
  }) {
    final DateTime start = DateTime(startAt.year, startAt.month, startAt.day);
    final double perDay = math.max(0, expectedPerDay);
    final double urgent = urgentPerDay.clamp(0.0, perDay);
    final List<List<SukoonSimulatedNotification>> byDay =
        <List<SukoonSimulatedNotification>>[];
    for (int d = 0; d < simulationDays; d++) {
      final int total = ((d + 1) * perDay).round() - (d * perDay).round();
      final int urgentCount = ((d + 1) * urgent).round() - (d * urgent).round();
      byDay.add(<SukoonSimulatedNotification>[
        for (int i = 0; i < total; i++)
          SukoonSimulatedNotification(
            appId: appId,
            channelId: channelId,
            at: start.add(Duration(days: d, hours: 9)),
            urgency: i < urgentCount
                ? SukoonNotificationUrgency.urgent
                : SukoonNotificationUrgency.normal,
          ),
      ]);
    }
    return _build(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr ?? channelId,
      proposedKind: proposedKind,
      currentKind: currentKind,
      start: start,
      byDay: byDay,
      isForecast: true,
      outsideWindow: 0,
      otherChannels: 0,
    );
  }

  /// Rehearses a v30 [proposal] against the rule the [engine]
  /// currently has applied for that channel. Reads the engine;
  /// applies nothing — check `engine.ruleFor` before and after,
  /// it is the same.
  SukoonRuleWeekSimulation simulateProposal({
    required SukoonMorningLearningEngine engine,
    required SukoonChannelRuleProposal proposal,
    required Iterable<SukoonSimulatedNotification> notifications,
    required DateTime startAt,
  }) => simulate(
    appId: proposal.appId,
    channelId: proposal.channelId,
    channelLabelAr: proposal.channelLabelAr,
    proposedKind: proposal.kind,
    currentKind: engine.ruleFor(proposal.appId, proposal.channelId)?.kind,
    notifications: notifications,
    startAt: startAt,
  );

  SukoonRuleWeekSimulation _build({
    required String appId,
    required String channelId,
    required String channelLabelAr,
    required SukoonChannelRuleKind proposedKind,
    required SukoonChannelRuleKind? currentKind,
    required DateTime start,
    required List<List<SukoonSimulatedNotification>> byDay,
    required bool isForecast,
    required int outsideWindow,
    required int otherChannels,
  }) {
    final List<SukoonRuleSimulationDay> days = <SukoonRuleSimulationDay>[];
    SukoonRuleWeekCounts proposedTotal = SukoonRuleWeekCounts.zero;
    SukoonRuleWeekCounts currentTotal = SukoonRuleWeekCounts.zero;
    for (int d = 0; d < simulationDays; d++) {
      final SukoonRuleWeekCounts p = _countDay(byDay[d], proposedKind);
      final SukoonRuleWeekCounts c = _countDay(byDay[d], currentKind);
      proposedTotal = proposedTotal + p;
      currentTotal = currentTotal + c;
      days.add(
        SukoonRuleSimulationDay(
          date: start.add(Duration(days: d)),
          proposed: p,
          current: c,
        ),
      );
    }
    final int delta = proposedTotal.interruptions - currentTotal.interruptions;
    final String basis = isForecast
        ? 'دي محاكاة على حجم متوقع، مش أسبوع حصل فعلًا'
        : 'دي محاكاة على أسبوع حقيقي من إشعاراتك';
    final String urgentNote = proposedTotal.urgentDelivered > 0
        ? ' والعاجل (${_arabicDigits(proposedTotal.urgentDelivered)}) '
              'هيوصلك فورًا في الحالتين — القاعدة ما بتمسكش العاجل أبدًا.'
        : ' ولو جه عاجل هيوصلك فورًا في الحالتين.';
    final String verdict;
    final String explanation;
    if (proposedTotal.total == 0) {
      verdict = 'مفيش إشعارات في الأسبوع ده للمحاكاة';
      explanation =
          'القناة «$channelLabelAr» ما بعتتش حاجة في السبعة أيام دول، '
          'فالمحاكاة ما عندهاش حاجة تقارنها. جرّب أسبوع فيه حركة، '
          'أو محاكاة بالحجم المتوقع.';
    } else if (delta < 0) {
      verdict = 'أسبوع أهدى: مقاطعات أقل بـ${_arabicDigits(-delta)}';
      explanation =
          '$basis: بقاعدة «${proposedKind.labelAr}» هيقطعك '
          '${_arabicDigits(proposedTotal.delivered)} بدل '
          '${_arabicDigits(currentTotal.delivered)}، و'
          '${_arabicDigits(proposedTotal.deferred)} هيستنى ملخص الصبح '
          'و${_arabicDigits(proposedTotal.digested)} هيتجمع أسبوعيًا.'
          '$urgentNote ولسه ما طبّقناش حاجة — دي معاينة بس.';
    } else if (delta > 0) {
      verdict = 'مقاطعات أكتر بـ${_arabicDigits(delta)} — ده تمن القاعدة دي';
      explanation =
          '$basis: بقاعدة «${proposedKind.labelAr}» هيوصلك فورًا '
          '${_arabicDigits(proposedTotal.delivered)} بدل '
          '${_arabicDigits(currentTotal.delivered)} دلوقتي.'
          '$urgentNote لو القناة بتفرق معاك فعلًا ده مقصود، '
          'بس اعرفه قبل ما توافق. ولسه ما طبّقناش حاجة.';
    } else {
      verdict = 'نفس الأسبوع بالظبط — القاعدة مش هتغيّر حاجة';
      explanation =
          '$basis: المقاطعات ${_arabicDigits(proposedTotal.delivered)} '
          'في الحالتين، فالقاعدة المقترحة مش هتفرق في الأسبوع ده.'
          '$urgentNote';
    }
    return SukoonRuleWeekSimulation(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr,
      proposedKind: proposedKind,
      currentKind: currentKind,
      days: List<SukoonRuleSimulationDay>.unmodifiable(days),
      proposed: proposedTotal,
      current: currentTotal,
      verdictAr: verdict,
      explanationAr: explanation,
      isForecast: isForecast,
      outsideWindow: outsideWindow,
      otherChannels: otherChannels,
    );
  }
}

/// A week simulation as a ledger panel: verdict first, proposed
/// vs current counts, the seven days, then apply/keep as plain
/// words. Applying is the host's call, after seeing this.
class SukoonRuleWeekSimulationCard extends StatelessWidget {
  const SukoonRuleWeekSimulationCard({
    super.key,
    required this.simulation,
    this.onApply,
    this.onKeepCurrent,
  });
  final SukoonRuleWeekSimulation simulation;
  final VoidCallback? onApply;
  final VoidCallback? onKeepCurrent;

  @override
  Widget build(BuildContext context) {
    final SukoonRuleWeekSimulation s = simulation;
    String counts(SukoonRuleWeekCounts c) =>
        'فورًا ${_arabicDigits(c.delivered)} · '
        'صبح ${_arabicDigits(c.deferred)} · '
        'أسبوعي ${_arabicDigits(c.digested)}';
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr:
                'معاينة أسبوع قبل التطبيق — ${s.channelLabelAr}'
                '${s.isForecast ? ' (حجم متوقع)' : ''}',
            titleAr: s.verdictAr,
            noteAr: s.explanationAr,
          ),
          _LedgerRow(
            index: '01',
            label: 'بالقاعدة المقترحة: ${s.proposedKind.labelAr}',
            value: counts(s.proposed),
            note:
                'منهم عاجل ${_arabicDigits(s.proposed.urgentDelivered)} '
                'هيوصلك فورًا مهما حصل',
          ),
          _LedgerRow(
            index: '02',
            label:
                'بالوضع الحالي'
                '${s.currentKind == null ? ' (مفيش قاعدة)' : ': ${s.currentKind!.labelAr}'}',
            value: counts(s.current),
          ),
          for (int i = 0; i < s.days.length; i++)
            _LedgerRow(
              index: '0${i + 3}',
              label: s.days[i].weekdayLabelAr,
              value:
                  'مقترح ${_arabicDigits(s.days[i].proposed.delivered)}'
                  ' / حالي ${_arabicDigits(s.days[i].current.delivered)} '
                  'مقاطعة',
              last: i == s.days.length - 1,
            ),
          if (onApply != null || onKeepCurrent != null)
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApply != null)
                  _TextAction(labelAr: 'طبّق القاعدة', onTap: onApply!),
                if (onKeepCurrent != null)
                  _TextAction(
                    labelAr: 'خليك على الحالي',
                    onTap: onKeepCurrent!,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 2. Duet verse/chorus segment alignment + WAV export seam
// ===========================================================================

/// What kind of musical segment this is. The host names segments;
/// the aligner only reads their onsets.
enum SukoonDuetSegmentKind { intro, verse, chorus, bridge, outro, custom }

extension SukoonDuetSegmentKindX on SukoonDuetSegmentKind {
  String get labelAr => switch (this) {
    SukoonDuetSegmentKind.intro => 'المقدمة',
    SukoonDuetSegmentKind.verse => 'الكوبليه',
    SukoonDuetSegmentKind.chorus => 'اللازمة',
    SukoonDuetSegmentKind.bridge => 'الجسر',
    SukoonDuetSegmentKind.outro => 'الخاتمة',
    SukoonDuetSegmentKind.custom => 'جزء',
  };
}

/// One named segment of a duet, with each take's onset timestamps
/// inside it (host-supplied, from its own detector — no audio
/// lives here). Onsets are segment-local or take-global as long
/// as both takes use the same clock; offsets come out in that
/// clock. [referenceStartMs]/[referenceEndMs] place the segment
/// on the reference timeline for the corrected export.
@immutable
class SukoonDuetSegmentInput {
  const SukoonDuetSegmentInput({
    required this.id,
    required this.labelAr,
    required this.kind,
    required this.referenceStartMs,
    required this.referenceEndMs,
    required this.referenceOnsetsMs,
    required this.guestOnsetsMs,
    this.guestStartMs,
    this.guestEndMs,
  });

  final String id;
  final String labelAr;
  final SukoonDuetSegmentKind kind;
  final double referenceStartMs;
  final double referenceEndMs;
  final List<double> referenceOnsetsMs;
  final List<double> guestOnsetsMs;

  /// Where the segment starts/ends in the guest take, when the
  /// host marked them. Corrected onto the reference timeline in
  /// the export; when absent, the first/last guest onset stands
  /// in and the export says it was derived.
  final double? guestStartMs;
  final double? guestEndMs;

  double get durationMs => referenceEndMs - referenceStartMs;
}

/// How well one segment (or the whole take) lined up.
enum SukoonAlignmentGrade { excellent, good, fair, poor, insufficientData }

extension SukoonAlignmentGradeX on SukoonAlignmentGrade {
  String get labelAr => switch (this) {
    SukoonAlignmentGrade.excellent => 'ممتازة',
    SukoonAlignmentGrade.good => 'كويسة',
    SukoonAlignmentGrade.fair => 'مقبولة',
    SukoonAlignmentGrade.poor => 'ضعيفة',
    SukoonAlignmentGrade.insufficientData => 'بيانات مش كفاية',
  };
}

/// Grade from a v30 alignment score; insufficient stays
/// insufficient however the numbers look.
SukoonAlignmentGrade sukoonAlignmentGradeFor(SukoonDuetAlignment a) {
  if (!a.sufficientData) return SukoonAlignmentGrade.insufficientData;
  return switch (a.score) {
    >= 90 => SukoonAlignmentGrade.excellent,
    >= 75 => SukoonAlignmentGrade.good,
    >= 50 => SukoonAlignmentGrade.fair,
    _ => SukoonAlignmentGrade.poor,
  };
}

/// One segment's alignment: the v30 fit inside the segment, the
/// local offset where the segment starts, and a grade.
@immutable
class SukoonDuetSegmentAlignment {
  const SukoonDuetSegmentAlignment({
    required this.segment,
    required this.alignment,
    required this.localOffsetMs,
    required this.grade,
    required this.verdictAr,
  });

  final SukoonDuetSegmentInput segment;

  /// Robust offset+drift fit over this segment's onsets alone.
  final SukoonDuetAlignment alignment;

  /// How late the guest is *at the segment's start*
  /// (`guestMsForReference(start) − start`); negative = early.
  /// This is the number a singer feels at the downbeat, where
  /// the raw intercept (offset at time zero) may not be.
  final double localOffsetMs;
  final SukoonAlignmentGrade grade;
  final String verdictAr;

  double get driftMsPerMinute => alignment.driftMsPerMinute;
  bool get sufficientData => alignment.sufficientData;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': segment.id,
    'labelAr': segment.labelAr,
    'kind': segment.kind.name,
    'referenceStartMs': _round3(segment.referenceStartMs),
    'referenceEndMs': _round3(segment.referenceEndMs),
    'localOffsetMs': _round3(localOffsetMs),
    'offsetMs': _round3(alignment.offsetMs),
    'driftRatio': alignment.driftRatio,
    'driftMsPerMinute': _round3(driftMsPerMinute),
    'score': _round3(alignment.score),
    'grade': grade.name,
    'medianAbsResidualMs': _round3(alignment.medianAbsResidualMs),
    'inlierCount': alignment.inlierCount,
    'pairedCount': alignment.pairedCount,
    'sufficientData': alignment.sufficientData,
    'verdictAr': verdictAr,
  };
}

/// One segment on the corrected timeline, ready for a mixer:
/// where the guest segment lands after correction, and its
/// corrected onsets.
@immutable
class SukoonCorrectedSegmentTimeline {
  const SukoonCorrectedSegmentTimeline({
    required this.segmentId,
    required this.labelAr,
    required this.kind,
    required this.referenceStartMs,
    required this.referenceEndMs,
    required this.correctedGuestStartMs,
    required this.correctedGuestEndMs,
    required this.boundsDerivedFromOnsets,
    required this.correctedGuestOnsetsMs,
  });

  final String segmentId;
  final String labelAr;
  final SukoonDuetSegmentKind kind;
  final double referenceStartMs;
  final double referenceEndMs;

  /// Guest segment bounds mapped onto the reference timeline by
  /// the segment's own fit; null when the segment had neither
  /// marked bounds nor guest onsets to derive them from.
  final double? correctedGuestStartMs;
  final double? correctedGuestEndMs;

  /// True when the bounds came from first/last guest onsets
  /// rather than host-marked segment bounds.
  final bool boundsDerivedFromOnsets;
  final List<double> correctedGuestOnsetsMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'segmentId': segmentId,
    'labelAr': labelAr,
    'kind': kind.name,
    'referenceStartMs': _round3(referenceStartMs),
    'referenceEndMs': _round3(referenceEndMs),
    'correctedGuestStartMs': correctedGuestStartMs == null
        ? null
        : _round3(correctedGuestStartMs!),
    'correctedGuestEndMs': correctedGuestEndMs == null
        ? null
        : _round3(correctedGuestEndMs!),
    'boundsDerivedFromOnsets': boundsDerivedFromOnsets,
    'correctedGuestOnsetsMs': correctedGuestOnsetsMs.map(_round3).toList(),
  };
}

/// A whole duet aligned segment by segment, plus the pooled
/// overall fit. A tight verse cannot hide a drifting chorus:
/// [worstSegment] names it.
@immutable
class SukoonSegmentedDuetAlignment {
  const SukoonSegmentedDuetAlignment({
    required this.segments,
    required this.overall,
    required this.overallGrade,
    required this.verdictAr,
    required this.explanationAr,
  });

  final List<SukoonDuetSegmentAlignment> segments;

  /// Fit over every segment's onsets pooled (v30 aligner).
  final SukoonDuetAlignment overall;
  final SukoonAlignmentGrade overallGrade;
  final String verdictAr;
  final String explanationAr;

  bool get sufficientData => overall.sufficientData;

  /// Lowest-scoring segment with enough data; null when none has.
  SukoonDuetSegmentAlignment? get worstSegment {
    SukoonDuetSegmentAlignment? worst;
    for (final SukoonDuetSegmentAlignment s in segments) {
      if (!s.sufficientData) continue;
      if (worst == null || s.alignment.score < worst.alignment.score) {
        worst = s;
      }
    }
    return worst;
  }

  SukoonDuetSegmentAlignment? get bestSegment {
    SukoonDuetSegmentAlignment? best;
    for (final SukoonDuetSegmentAlignment s in segments) {
      if (!s.sufficientData) continue;
      if (best == null || s.alignment.score > best.alignment.score) {
        best = s;
      }
    }
    return best;
  }

  int get insufficientSegments =>
      segments.where((s) => !s.sufficientData).length;

  /// The corrected timeline, one entry per segment in input order.
  List<SukoonCorrectedSegmentTimeline> get correctedTimeline =>
      <SukoonCorrectedSegmentTimeline>[
        for (final SukoonDuetSegmentAlignment s in segments) _correctedFor(s),
      ];

  static SukoonCorrectedSegmentTimeline _correctedFor(
    SukoonDuetSegmentAlignment s,
  ) {
    final SukoonDuetSegmentInput seg = s.segment;
    final bool derived = seg.guestStartMs == null || seg.guestEndMs == null;
    final List<double> guest = List<double>.of(seg.guestOnsetsMs)..sort();
    final double? guestStart =
        seg.guestStartMs ?? (guest.isEmpty ? null : guest.first);
    final double? guestEnd =
        seg.guestEndMs ?? (guest.isEmpty ? null : guest.last);
    return SukoonCorrectedSegmentTimeline(
      segmentId: seg.id,
      labelAr: seg.labelAr,
      kind: seg.kind,
      referenceStartMs: seg.referenceStartMs,
      referenceEndMs: seg.referenceEndMs,
      correctedGuestStartMs: guestStart == null
          ? null
          : s.alignment.correctGuestMs(guestStart),
      correctedGuestEndMs: guestEnd == null
          ? null
          : s.alignment.correctGuestMs(guestEnd),
      boundsDerivedFromOnsets: derived && guestStart != null,
      correctedGuestOnsetsMs: s.alignment.correctedGuestOnsetsMs,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV31Version,
    'overallGrade': overallGrade.name,
    'verdictAr': verdictAr,
    'explanationAr': explanationAr,
    'sufficientData': sufficientData,
    'overall': overall.toJson(),
    'segments': segments.map((s) => s.toJson()).toList(),
    'correctedTimeline': correctedTimeline.map((t) => t.toJson()).toList(),
  };

  /// Corrected timeline + per-segment fits as JSON for the host's
  /// mixer/exporter. Deterministic: same segments in, same out.
  String exportJson() => jsonEncode(toJson());
}

/// Aligns a duet segment by segment with the v30 robust aligner.
///
/// Each segment is fitted on its own onsets, so drift that starts
/// at the chorus shows up in the chorus's numbers instead of
/// being averaged away by a tight verse. The overall fit pools
/// every onset. Segments with fewer than two paired onsets grade
/// [SukoonAlignmentGrade.insufficientData] and say so — their
/// offset may still be reported by the underlying fit, but no
/// grade is invented for them.
class SukoonDuetSegmentAligner {
  const SukoonDuetSegmentAligner({this.aligner = const SukoonDuetAligner()});

  final SukoonDuetAligner aligner;

  SukoonSegmentedDuetAlignment align(List<SukoonDuetSegmentInput> segments) {
    final List<SukoonDuetSegmentAlignment> aligned =
        <SukoonDuetSegmentAlignment>[];
    final List<double> allRef = <double>[];
    final List<double> allGuest = <double>[];
    for (final SukoonDuetSegmentInput seg in segments) {
      final SukoonDuetAlignment fit = aligner.align(
        referenceOnsetsMs: seg.referenceOnsetsMs,
        guestOnsetsMs: seg.guestOnsetsMs,
      );
      allRef.addAll(seg.referenceOnsetsMs);
      allGuest.addAll(seg.guestOnsetsMs);
      final double localOffset =
          fit.guestMsForReference(seg.referenceStartMs) - seg.referenceStartMs;
      final SukoonAlignmentGrade grade = sukoonAlignmentGradeFor(fit);
      aligned.add(
        SukoonDuetSegmentAlignment(
          segment: seg,
          alignment: fit,
          localOffsetMs: localOffset,
          grade: grade,
          verdictAr: _segmentVerdict(seg, fit, localOffset, grade),
        ),
      );
    }
    final SukoonDuetAlignment overall = aligner.align(
      referenceOnsetsMs: allRef,
      guestOnsetsMs: allGuest,
    );
    final SukoonAlignmentGrade overallGrade = sukoonAlignmentGradeFor(overall);
    final SukoonSegmentedDuetAlignment result = SukoonSegmentedDuetAlignment(
      segments: List<SukoonDuetSegmentAlignment>.unmodifiable(aligned),
      overall: overall,
      overallGrade: overallGrade,
      verdictAr: '',
      explanationAr: '',
    );
    final (String verdict, String explanation) = _overallText(
      result,
      overall,
      overallGrade,
    );
    return SukoonSegmentedDuetAlignment(
      segments: result.segments,
      overall: overall,
      overallGrade: overallGrade,
      verdictAr: verdict,
      explanationAr: explanation,
    );
  }

  String _segmentVerdict(
    SukoonDuetSegmentInput seg,
    SukoonDuetAlignment fit,
    double localOffset,
    SukoonAlignmentGrade grade,
  ) {
    if (!fit.sufficientData) {
      return '${seg.labelAr}: بدايات مش كفاية للحكم '
          '(${_arabicDigits(fit.pairedCount)} بس) — محتاجين بدايتين '
          'على الأقل في الجزء ده.';
    }
    final String direction = localOffset.abs() < 5
        ? 'بيبدأ مع الأساسي تقريبًا'
        : localOffset > 0
        ? 'بيبدأ متأخر ${localOffset.round()} مللي ثانية'
        : 'بيبدأ سابق ${localOffset.abs().round()} مللي ثانية';
    final double perMinute = fit.driftMsPerMinute;
    final String drift = perMinute.abs() < 1
        ? 'ومفيش انجراف يذكر جواه'
        : 'وبينجرف ${perMinute.abs().toStringAsFixed(1)} مللي كل دقيقة';
    return '${seg.labelAr}: محاذاة ${grade.labelAr} '
        '(${_arabicDigits(fit.score.round())} من ١٠٠) — $direction، '
        '$drift، والفرق الوسيط بعد التصحيح '
        '${fit.medianAbsResidualMs.round()} مللي ثانية.';
  }

  (String, String) _overallText(
    SukoonSegmentedDuetAlignment result,
    SukoonDuetAlignment overall,
    SukoonAlignmentGrade grade,
  ) {
    if (result.segments.isEmpty) {
      return (
        'مفيش أجزاء للمحاذاة',
        'قسّم الأغنية لكوبليه ولازمة وادينا بدايات كل جزء، '
            'وهنحاذي كل جزء لوحده ونقولك أنهي جزء بيهرب.',
      );
    }
    if (!overall.sufficientData) {
      return (
        'بدايات مش كفاية لمحاذاة الأغنية',
        'اللي وصلنا ${_arabicDigits(overall.pairedCount)} بداية '
            'متقابلة بس على كل الأجزاء — محتاجين بدايات أكتر من '
            'التسجيلين عشان نحكم على الفرق والانجراف.',
      );
    }
    final SukoonDuetSegmentAlignment? worst = result.worstSegment;
    final SukoonDuetSegmentAlignment? best = result.bestSegment;
    final StringBuffer explanation = StringBuffer(
      'على الأغنية كلها: درجة ${_arabicDigits(overall.score.round())} '
      'من ١٠٠، والفرق الوسيط بعد التصحيح '
      '${overall.medianAbsResidualMs.round()} مللي ثانية.',
    );
    if (best != null && worst != null && best.segment.id != worst.segment.id) {
      explanation.write(
        ' أحسن جزء ${best.segment.labelAr} '
        '(${_arabicDigits(best.alignment.score.round())}) وأضعف جزء '
        '${worst.segment.labelAr} '
        '(${_arabicDigits(worst.alignment.score.round())}) — '
        'لو هتعيد حاجة، عيد ${worst.segment.labelAr}.',
      );
    }
    if (result.insufficientSegments > 0) {
      explanation.write(
        ' وفي ${_arabicDigits(result.insufficientSegments)} جزء '
        'بداياته مش كفاية للحكم، اتساب من غير درجة.',
      );
    }
    return ('محاذاة الأغنية ${grade.labelAr}', explanation.toString());
  }
}

/// Segment alignment as a ledger panel: overall verdict first,
/// then one row per segment with its grade, local offset and
/// drift — the drifting chorus cannot hide.
class SukoonDuetSegmentAlignmentCard extends StatelessWidget {
  const SukoonDuetSegmentAlignmentCard({
    super.key,
    required this.alignment,
    this.onExportTimeline,
  });
  final SukoonSegmentedDuetAlignment alignment;
  final VoidCallback? onExportTimeline;

  @override
  Widget build(BuildContext context) {
    final SukoonSegmentedDuetAlignment a = alignment;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'محاذاة الدويتو جزء جزء',
            titleAr: a.verdictAr,
            noteAr: a.explanationAr,
          ),
          if (a.sufficientData) ...<Widget>[
            _Meter(fraction: a.overall.score / 100),
            const SizedBox(height: 4),
          ],
          for (int i = 0; i < a.segments.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label:
                  '${a.segments[i].segment.labelAr} — '
                  '${a.segments[i].grade.labelAr}',
              value: a.segments[i].sufficientData
                  ? '${_arabicDigits(a.segments[i].alignment.score.round())}'
                        ' من ١٠٠'
                  : 'من غير درجة',
              note: a.segments[i].verdictAr,
              last: i == a.segments.length - 1,
            ),
          if (a.segments.isEmpty)
            const _LedgerRow(
              index: '01',
              label: 'الأجزاء',
              value: 'لسه فاضية',
              note: 'الكوبليه واللازمة كل واحد بيتحاذى لوحده',
              last: true,
            ),
          if (onExportTimeline != null)
            _TextAction(
              labelAr: 'صدّر الخط الزمني المصحح',
              onTap: onExportTimeline!,
            ),
        ],
      ),
    );
  }
}

// --- WAV export: host samples in, honest bytes out --------------------------

/// PCM samples the host supplies for WAV export. Interleaved by
/// channel, each in −1..1 (clamped on write). This library does
/// not record, decode, or resample audio — if the host has no
/// samples, there is nothing to export and the export says so.
@immutable
class SukoonPcmSamples {
  const SukoonPcmSamples({
    required this.sampleRate,
    required this.channels,
    required this.interleaved,
  });

  /// e.g. 44100, 48000.
  final int sampleRate;

  /// 1 = mono, 2 = stereo.
  final int channels;

  /// Interleaved samples, length a multiple of [channels].
  final List<double> interleaved;

  int get frameCount => channels <= 0 ? 0 : interleaved.length ~/ channels;
  bool get isEmpty => frameCount == 0;
  double get durationMs => sampleRate <= 0 ? 0 : frameCount * 1000 / sampleRate;

  /// Why these samples cannot be written, or null when they can.
  String? get problemAr {
    if (sampleRate <= 0) return 'معدل العينات لازم يبقى أكبر من صفر.';
    if (channels < 1 || channels > 8) {
      return 'عدد القنوات لازم يبقى من ١ لـ٨.';
    }
    if (interleaved.length % channels != 0) {
      return 'عدد العينات مش بيقسم على عدد القنوات — في فريم ناقص.';
    }
    if (isEmpty) {
      return 'مفيش عينات صوت أصلًا — التصدير محتاج صوت من عندك، '
          'واحنا ما بنسجلش ولا بنخترع صوت.';
    }
    return null;
  }
}

/// A parsed RIFF/WAVE header, for verifying exported bytes.
@immutable
class SukoonWavHeader {
  const SukoonWavHeader({
    required this.audioFormat,
    required this.channels,
    required this.sampleRate,
    required this.bitsPerSample,
    required this.dataBytes,
  });

  /// 1 = PCM.
  final int audioFormat;
  final int channels;
  final int sampleRate;
  final int bitsPerSample;
  final int dataBytes;

  int get frameCount => channels <= 0 || bitsPerSample <= 0
      ? 0
      : dataBytes ~/ (channels * (bitsPerSample ~/ 8));
  double get durationMs => sampleRate <= 0 ? 0 : frameCount * 1000 / sampleRate;

  /// Parses the canonical 44-byte header [SukoonWavWriter] emits.
  /// Null when the bytes are not that shape — never a guess.
  static SukoonWavHeader? parse(List<int> bytes) {
    if (bytes.length < 44) return null;
    String tag(int offset) =>
        String.fromCharCodes(bytes.sublist(offset, offset + 4));
    if (tag(0) != 'RIFF' || tag(8) != 'WAVE' || tag(12) != 'fmt ') {
      return null;
    }
    final ByteData data = ByteData.sublistView(
      bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    );
    if (tag(36) != 'data') return null;
    return SukoonWavHeader(
      audioFormat: data.getUint16(20, Endian.little),
      channels: data.getUint16(22, Endian.little),
      sampleRate: data.getUint32(24, Endian.little),
      bitsPerSample: data.getUint16(34, Endian.little),
      dataBytes: data.getUint32(40, Endian.little),
    );
  }
}

/// Pure-Dart RIFF/WAVE writer: canonical 44-byte header + 16-bit
/// little-endian PCM. No file IO, no platform channel — bytes
/// out, the host decides where they go.
class SukoonWavWriter {
  const SukoonWavWriter();

  static const int headerBytes = 44;

  /// Writes [samples] as PCM16 WAV bytes. Throws [ArgumentError]
  /// with an Arabic reason when [SukoonPcmSamples.problemAr] is
  /// set; callers who prefer a result over a throw use
  /// [SukoonInMemoryWavExportAdapter].
  Uint8List writePcm16(SukoonPcmSamples samples) {
    final String? problem = samples.problemAr;
    if (problem != null) throw ArgumentError(problem);
    final int frames = samples.frameCount;
    final int dataBytes = frames * samples.channels * 2;
    final Uint8List out = Uint8List(headerBytes + dataBytes);
    final ByteData data = ByteData.sublistView(out);
    void tag(int offset, String text) {
      for (int i = 0; i < 4; i++) {
        out[offset + i] = text.codeUnitAt(i);
      }
    }

    tag(0, 'RIFF');
    data.setUint32(4, 36 + dataBytes, Endian.little);
    tag(8, 'WAVE');
    tag(12, 'fmt ');
    data.setUint32(16, 16, Endian.little); // fmt chunk size
    data.setUint16(20, 1, Endian.little); // PCM
    data.setUint16(22, samples.channels, Endian.little);
    data.setUint32(24, samples.sampleRate, Endian.little);
    data.setUint32(
      28,
      samples.sampleRate * samples.channels * 2,
      Endian.little,
    ); // byte rate
    data.setUint16(32, samples.channels * 2, Endian.little); // block align
    data.setUint16(34, 16, Endian.little); // bits per sample
    tag(36, 'data');
    data.setUint32(40, dataBytes, Endian.little);
    for (int i = 0; i < samples.interleaved.length; i++) {
      final double clamped = samples.interleaved[i].clamp(-1.0, 1.0);
      // Asymmetric full scale, as PCM16 convention: −1 → −32768.
      final int value = clamped < 0
          ? (clamped * 32768).round()
          : (clamped * 32767).round();
      data.setInt16(headerBytes + i * 2, value, Endian.little);
    }
    return out;
  }

  /// Same, from already-quantised int16 samples (clamped).
  Uint8List writePcm16FromInt16({
    required int sampleRate,
    required int channels,
    required List<int> interleaved,
  }) => writePcm16(
    SukoonPcmSamples(
      sampleRate: sampleRate,
      channels: channels,
      interleaved: <double>[
        for (final int v in interleaved)
          v.clamp(-32768, 32767) / (v < 0 ? 32768 : 32767),
      ],
    ),
  );
}

/// What the host asks an export adapter to produce.
@immutable
class SukoonWavExportRequest {
  const SukoonWavExportRequest({
    required this.fileName,
    required this.samples,
    this.alignmentJson,
  });

  /// Suggested name, e.g. `duet-corrected.wav`. The adapter/host
  /// owns the actual destination; this library writes no files.
  final String fileName;
  final SukoonPcmSamples samples;

  /// Optional corrected-timeline JSON (from
  /// [SukoonSegmentedDuetAlignment.exportJson]) to keep beside
  /// the WAV. Carried, not embedded in the audio bytes.
  final String? alignmentJson;
}

/// The outcome of a WAV export attempt.
@immutable
class SukoonWavExportResult {
  const SukoonWavExportResult({
    required this.sufficientData,
    required this.bytes,
    required this.fileName,
    required this.durationMs,
    required this.explanationAr,
    this.alignmentJson,
  });

  /// False when there were no usable samples; [bytes] is then
  /// empty and [explanationAr] says why. Never fake audio.
  final bool sufficientData;
  final Uint8List bytes;
  final String fileName;
  final double durationMs;
  final String explanationAr;
  final String? alignmentJson;

  int get byteCount => bytes.length;
  SukoonWavHeader? get header => SukoonWavHeader.parse(bytes);
}

/// The seam between this library and the host's storage: the host
/// implements where WAV bytes go (file, share sheet, upload).
/// Implementations receive host-supplied samples only — no
/// implementation of this interface records anything.
abstract interface class SukoonWavExportAdapter {
  Future<SukoonWavExportResult> exportWav(SukoonWavExportRequest request);
}

/// Reference adapter: produces the bytes in memory and hands them
/// back. Honest about its limit — it saves nothing anywhere.
class SukoonInMemoryWavExportAdapter implements SukoonWavExportAdapter {
  const SukoonInMemoryWavExportAdapter({this.writer = const SukoonWavWriter()});

  final SukoonWavWriter writer;

  @override
  Future<SukoonWavExportResult> exportWav(
    SukoonWavExportRequest request,
  ) async {
    final String? problem = request.samples.problemAr;
    if (problem != null) {
      return SukoonWavExportResult(
        sufficientData: false,
        bytes: Uint8List(0),
        fileName: request.fileName,
        durationMs: 0,
        explanationAr: problem,
        alignmentJson: request.alignmentJson,
      );
    }
    final Uint8List bytes = writer.writePcm16(request.samples);
    return SukoonWavExportResult(
      sufficientData: true,
      bytes: bytes,
      fileName: request.fileName,
      durationMs: request.samples.durationMs,
      explanationAr:
          'اتجهز ملف WAV من عيناتك: '
          '${_arabicDigits(request.samples.frameCount)} فريم، '
          '${_arabicDigits(request.samples.channels)} قناة، '
          '${_arabicDigits(request.samples.sampleRate)} هرتز، '
          '${_arabicDigits(bytes.length)} بايت. الحفظ نفسه على '
          'التطبيق المضيف — احنا جهزنا البايتات بس.',
      alignmentJson: request.alignmentJson,
    );
  }
}

// ===========================================================================
// 3. Silent audience: QR-H tickets + live clap island
// ===========================================================================

/// CRC-32 (IEEE) over UTF-8 bytes, as 8 lowercase hex digits.
/// A checksum: catches corruption and casual edits. It is not a
/// signature and proves nothing about who issued a ticket.
String sukoonTicketChecksum(String body) {
  int crc = 0xFFFFFFFF;
  for (final int byte in utf8.encode(body)) {
    crc ^= byte;
    for (int i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (crc >>> 1) ^ 0xEDB88320 : crc >>> 1;
    }
  }
  crc ^= 0xFFFFFFFF;
  return (crc & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
}

String _b64(String value) =>
    base64Url.encode(utf8.encode(value)).replaceAll('=', '');

String? _unb64(String value) {
  try {
    final String padded = value.padRight(
      value.length + (4 - value.length % 4) % 4,
      '=',
    );
    return utf8.decode(base64Url.decode(padded));
  } on FormatException {
    return null;
  }
}

/// A silent-audience ticket: who may listen to which room, until
/// when. The payload carries ids, issue/expiry moments and a
/// checksum, and renders through v29's QR-H encoder so the seed
/// mark can sit in the centre.
///
/// Honest limit: the checksum detects tampering and corruption;
/// it does not authenticate the issuer. Anyone who can read this
/// format can mint a payload that verifies. A host that needs
/// anti-forgery must sign tickets server-side and verify the
/// signature there — this class is the calm front door, not a lock.
@immutable
class SukoonAudienceTicket {
  const SukoonAudienceTicket._({
    required this.ticketId,
    required this.roomId,
    required this.holderLabelAr,
    required this.seatLabelAr,
    required this.issuedAt,
    required this.expiresAt,
    required this.nonce,
  });

  /// Issues a ticket. Throws [ArgumentError] (Arabic reason) when
  /// ids are empty or expiry is not after issue.
  factory SukoonAudienceTicket.issue({
    required String ticketId,
    required String roomId,
    String holderLabelAr = 'مستمع صامت',
    String? seatLabelAr,
    required DateTime issuedAt,
    required DateTime expiresAt,
    String nonce = '',
  }) {
    if (ticketId.trim().isEmpty || roomId.trim().isEmpty) {
      throw ArgumentError('التذكرة محتاجة رقم وأوضة — من غيرهم مفيش دخول.');
    }
    if (!expiresAt.isAfter(issuedAt)) {
      throw ArgumentError('انتهاء التذكرة لازم يبقى بعد إصدارها.');
    }
    return SukoonAudienceTicket._(
      ticketId: ticketId,
      roomId: roomId,
      holderLabelAr: holderLabelAr,
      seatLabelAr: seatLabelAr,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
      nonce: nonce,
    );
  }

  final String ticketId;
  final String roomId;

  /// Display only; deliberately not in the QR payload (names do
  /// not belong in a scannable string, and Arabic bytes are dear).
  final String holderLabelAr;
  final String? seatLabelAr;
  final DateTime issuedAt;
  final DateTime expiresAt;

  /// Host-supplied uniqueness (e.g. a random suffix). Carried in
  /// the payload and covered by the checksum.
  final String nonce;

  static const String payloadPrefix = 'sukoon-ticket:v1';

  /// `sukoon-ticket:v1:<room>:<ticket>:<issuedEpoch>:<expiryEpoch>:
  /// <nonce>:<checksum>` with ids base64url so any id survives.
  String get payload {
    final String body =
        '$payloadPrefix:${_b64(roomId)}:${_b64(ticketId)}:'
        '${issuedAt.millisecondsSinceEpoch ~/ 1000}:'
        '${expiresAt.millisecondsSinceEpoch ~/ 1000}:'
        '${_b64(nonce)}';
    return '$body:${sukoonTicketChecksum(body)}';
  }

  /// The payload as a v29 QR-H code (centre seed view ready).
  /// Throws [SukoonQrHTooLargeException] for oversized ids;
  /// [tryQr] returns null instead.
  SukoonQrCodeH get qr => SukoonQrCodeH.encode(payload);
  SukoonQrCodeH? get tryQr => SukoonQrCodeH.tryEncode(payload);

  bool isExpiredAt(DateTime at) => !at.isBefore(expiresAt);

  String get expiryLabelAr =>
      'تنتهي ${expiresAt.year}/${expiresAt.month}/${expiresAt.day} '
      '${sukoonArabicClockLabel(expiresAt.hour, expiresAt.minute)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV31Version,
    'ticketId': ticketId,
    'roomId': roomId,
    'holderLabelAr': holderLabelAr,
    'seatLabelAr': seatLabelAr,
    'issuedAt': issuedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
    'nonce': nonce,
    'payload': payload,
  };
}

/// Why a ticket verified, or did not.
enum SukoonTicketStatus {
  valid,
  expired,
  notYetValid,
  tampered,
  malformed,
  wrongRoom,
}

extension SukoonTicketStatusX on SukoonTicketStatus {
  String get labelAr => switch (this) {
    SukoonTicketStatus.valid => 'تذكرة سليمة',
    SukoonTicketStatus.expired => 'التذكرة انتهت',
    SukoonTicketStatus.notYetValid => 'التذكرة لسه ما بدأتش',
    SukoonTicketStatus.tampered => 'التذكرة متعدّلة',
    SukoonTicketStatus.malformed => 'دي مش تذكرة سكون',
    SukoonTicketStatus.wrongRoom => 'تذكرة أوضة تانية',
  };
}

/// The outcome of verifying a scanned payload, with the Arabic
/// reason a door host can read out as-is.
@immutable
class SukoonTicketVerification {
  const SukoonTicketVerification({
    required this.status,
    required this.reasonAr,
    this.ticketId,
    this.roomId,
    this.issuedAt,
    this.expiresAt,
  });

  final SukoonTicketStatus status;
  final String reasonAr;

  /// Parsed fields, when the payload was readable enough to have
  /// them. On [SukoonTicketStatus.tampered] these are shown for
  /// the host's log but must not be trusted.
  final String? ticketId;
  final String? roomId;
  final DateTime? issuedAt;
  final DateTime? expiresAt;

  bool get valid => status == SukoonTicketStatus.valid;
}

/// Verifies a scanned ticket [payload] at [at] (default now),
/// optionally against the room being entered.
///
/// Order matters and is stated: shape first, then checksum
/// (tamper beats expiry — an edited expiry is tampering, not a
/// long-lived ticket), then room, then the validity window.
SukoonTicketVerification sukoonVerifyAudienceTicket(
  String payload, {
  DateTime? at,
  String? expectedRoomId,
}) {
  final DateTime when = at ?? DateTime.now();
  const SukoonTicketVerification malformed = SukoonTicketVerification(
    status: SukoonTicketStatus.malformed,
    reasonAr:
        'الرمز ده مش تذكرة سكون أصلًا — شكله مش شكل تذاكرنا. '
        'اطلب تذكرة جديدة من المضيف.',
  );
  final List<String> parts = payload.trim().split(':');
  // sukoon-ticket : v1 : room : ticket : issued : expiry : nonce : sum
  if (parts.length != 8 || parts[0] != 'sukoon-ticket' || parts[1] != 'v1') {
    return malformed;
  }
  final String? roomId = _unb64(parts[2]);
  final String? ticketId = _unb64(parts[3]);
  final int? issuedEpoch = int.tryParse(parts[4]);
  final int? expiryEpoch = int.tryParse(parts[5]);
  final String? nonce = _unb64(parts[6]);
  if (roomId == null ||
      ticketId == null ||
      issuedEpoch == null ||
      expiryEpoch == null ||
      nonce == null ||
      roomId.isEmpty ||
      ticketId.isEmpty) {
    return malformed;
  }
  final DateTime issuedAt = DateTime.fromMillisecondsSinceEpoch(
    issuedEpoch * 1000,
  );
  final DateTime expiresAt = DateTime.fromMillisecondsSinceEpoch(
    expiryEpoch * 1000,
  );
  final String body = parts.sublist(0, 7).join(':');
  if (parts[7].toLowerCase() != sukoonTicketChecksum(body)) {
    return SukoonTicketVerification(
      status: SukoonTicketStatus.tampered,
      reasonAr:
          'بصمة التذكرة مش مطابقة لمحتواها — يعني اتعدّلت أو اتلخبطت '
          'في النقل. ما تدخلش بيها، واطلب واحدة جديدة من المضيف.',
      ticketId: ticketId,
      roomId: roomId,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
    );
  }
  if (expectedRoomId != null && roomId != expectedRoomId) {
    return SukoonTicketVerification(
      status: SukoonTicketStatus.wrongRoom,
      reasonAr:
          'التذكرة سليمة بس لأوضة تانية، مش الأوضة دي. '
          'اتأكد إنك في المكان الصح.',
      ticketId: ticketId,
      roomId: roomId,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
    );
  }
  if (when.isBefore(issuedAt)) {
    return SukoonTicketVerification(
      status: SukoonTicketStatus.notYetValid,
      reasonAr:
          'التذكرة لسه ما بدأتش — إصدارها '
          '${sukoonArabicClockLabel(issuedAt.hour, issuedAt.minute)}. '
          'استنى شوية وجرّب تاني.',
      ticketId: ticketId,
      roomId: roomId,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
    );
  }
  if (!when.isBefore(expiresAt)) {
    return SukoonTicketVerification(
      status: SukoonTicketStatus.expired,
      reasonAr:
          'التذكرة انتهت '
          '${sukoonArabicClockLabel(expiresAt.hour, expiresAt.minute)} — '
          'اطلب تذكرة جديدة من المضيف عشان تدخل.',
      ticketId: ticketId,
      roomId: roomId,
      issuedAt: issuedAt,
      expiresAt: expiresAt,
    );
  }
  return SukoonTicketVerification(
    status: SukoonTicketStatus.valid,
    reasonAr:
        'أهلًا بيك — تذكرة سليمة، اسمع على مهلك وصفق أو ابعت بذرة '
        'لما يعجبك. تنتهي '
        '${sukoonArabicClockLabel(expiresAt.hour, expiresAt.minute)}.',
    ticketId: ticketId,
    roomId: roomId,
    issuedAt: issuedAt,
    expiresAt: expiresAt,
  );
}

/// A ticket as a ledger panel: QR-H with the seed first, then
/// holder/seat/expiry rows and the honest checksum note.
class SukoonAudienceTicketCard extends StatelessWidget {
  const SukoonAudienceTicketCard({
    super.key,
    required this.ticket,
    this.verification,
    this.onShare,
  });
  final SukoonAudienceTicket ticket;

  /// When the host already verified (door side), its verdict row.
  final SukoonTicketVerification? verification;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final SukoonQrCodeH? qr = ticket.tryQr;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'تذكرة مستمع صامت',
            titleAr: ticket.holderLabelAr,
            noteAr:
                'امسح الرمز عند الدخول — الاستماع صامت، والتفاعل '
                'بالتصفيق والبذور بس',
          ),
          if (qr != null)
            Center(
              child: SukoonQrSeedView(
                qr: qr,
                moduleSize: qr.size > 60 ? 3.4 : 5,
              ),
            )
          else
            Text(
              'معرفات التذكرة طويلة على رمز QR — قصّرها أو ابعتها كنص.',
              style: _body(14, FontWeight.w700, _sage),
            ),
          const SizedBox(height: 12),
          _LedgerRow(
            index: '01',
            label: 'الأوضة',
            value: ticket.roomId,
            note: ticket.seatLabelAr == null
                ? 'من غير مقعد محدد'
                : 'المقعد: ${ticket.seatLabelAr}',
          ),
          _LedgerRow(
            index: '02',
            label: 'الانتهاء',
            value: ticket.expiryLabelAr,
            note: 'بعد الوقت ده الرمز ما بيدخّلش، مهما كان سليم الشكل',
          ),
          _LedgerRow(
            index: '03',
            label: verification?.status.labelAr ?? 'بصمة التذكرة',
            value: verification == null
                ? 'محسوبة على المحتوى'
                : (verification!.valid ? 'تدخل' : 'ما تدخلش'),
            note:
                verification?.reasonAr ??
                'البصمة بتكشف أي تعديل في الرمز، بس هي مش توقيع — '
                    'الحماية من التزوير على المضيف',
            last: onShare == null,
          ),
          if (onShare != null)
            _TextAction(labelAr: 'شارك التذكرة', onTap: onShare!),
        ],
      ),
    );
  }
}

// --- Live clap island --------------------------------------------------------

/// Outcome of one clap attempt.
@immutable
class SukoonClapResult {
  const SukoonClapResult({
    required this.accepted,
    required this.rateLimited,
    required this.reasonAr,
    this.retryAfter,
  });
  final bool accepted;
  final bool rateLimited;
  final String reasonAr;
  final Duration? retryAfter;
}

/// Everything a Dynamic-Island-style pill needs to render the
/// room's applause right now — computed from timestamps on read,
/// so no timer keeps it honest; the host re-reads when it redraws.
@immutable
class SukoonClapIslandPillData {
  const SukoonClapIslandPillData({
    required this.visible,
    required this.intensity,
    required this.level,
    required this.recentClaps,
    required this.activeClappers,
    required this.labelAr,
  });

  /// True while applause is still warm (intensity above the
  /// island's threshold). A quiet room shows no pill.
  final bool visible;

  /// 0..1, `level / (level + saturation)` — rises fast with the
  /// first claps, then eases; a flood cannot pin it past calm.
  final double intensity;

  /// Decayed clap level: each clap contributes
  /// `0.5 ^ (age / halfLife)`.
  final double level;

  /// Claps inside the recent window.
  final int recentClaps;

  /// Distinct listeners who clapped inside the recent window.
  final int activeClappers;
  final String labelAr;

  /// Pill width factor for the host's island animation, 0..1:
  /// a resting seed when quiet, wider as the room warms.
  double get widthFactor => visible ? 0.35 + 0.65 * intensity : 0.18;
}

/// Live clap island state for a silent audience: listeners clap,
/// each rate-limited so a held button cannot flood the room, and
/// the island level decays exponentially between claps.
///
/// Pure state model — transport (whose clap reaches whom) and
/// rendering (the host's island surface) live outside. Pair with
/// v30's [SukoonAudienceRoom] for membership/phase, or use alone
/// where the host already knows who is listening.
class SukoonLiveClapIsland {
  SukoonLiveClapIsland({
    this.maxClapsPerWindow = 5,
    this.window = const Duration(seconds: 10),
    this.decayHalfLife = const Duration(seconds: 6),
    this.recentWindow = const Duration(seconds: 15),
    this.saturation = 8,
    this.visibleThreshold = 0.08,
    this.maxStoredClaps = 2000,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Per-listener clap budget per rolling [window].
  final int maxClapsPerWindow;
  final Duration window;

  /// Time for a clap's contribution to the level to halve.
  final Duration decayHalfLife;

  /// Window for [SukoonClapIslandPillData.recentClaps] and the
  /// active-clapper count.
  final Duration recentWindow;

  /// Level at which intensity reaches 0.5.
  final double saturation;

  /// Intensity above which the pill shows.
  final double visibleThreshold;

  /// Stored-clap cap; oldest drop first (they have decayed away
  /// long before, so the level does not notice).
  final int maxStoredClaps;
  final DateTime Function() _clock;

  final List<(String, DateTime)> _claps = <(String, DateTime)>[];
  int _totalClaps = 0;
  int _rejectedClaps = 0;

  int get totalClaps => _totalClaps;
  int get rejectedClaps => _rejectedClaps;

  /// Sends one clap, subject to the per-listener rate limit.
  SukoonClapResult clap({required String memberId, DateTime? at}) {
    final DateTime when = at ?? _clock();
    final DateTime windowStart = when.subtract(window);
    final List<DateTime> mine = <DateTime>[
      for (final (String id, DateTime t) in _claps)
        if (id == memberId && t.isAfter(windowStart)) t,
    ]..sort();
    if (mine.length >= maxClapsPerWindow) {
      _rejectedClaps++;
      final Duration retry = mine.first.add(window).difference(when);
      return SukoonClapResult(
        accepted: false,
        rateLimited: true,
        reasonAr:
            'على مهلك — ${_arabicDigits(maxClapsPerWindow)} تصفيقات '
            'كل ${_arabicDigits(window.inSeconds)} ثواني كفاية، '
            'عشان الجزيرة تفضل هادية.',
        retryAfter: retry.isNegative ? Duration.zero : retry,
      );
    }
    _claps.add((memberId, when));
    if (_claps.length > maxStoredClaps) {
      _claps.removeRange(0, _claps.length - maxStoredClaps);
    }
    _totalClaps++;
    return const SukoonClapResult(
      accepted: true,
      rateLimited: false,
      reasonAr: 'وصل تصفيقك.',
    );
  }

  /// Decayed level at [at]: sum of `0.5 ^ (age / halfLife)` over
  /// stored claps. Future-dated claps count at full weight.
  double levelAt({DateTime? at}) {
    final DateTime when = at ?? _clock();
    double level = 0;
    for (final (String _, DateTime t) in _claps) {
      final double ageSeconds =
          when.difference(t).inMicroseconds / Duration.microsecondsPerSecond;
      if (ageSeconds <= 0) {
        level += 1;
      } else {
        level += math.pow(0.5, ageSeconds / decayHalfLife.inSeconds).toDouble();
      }
    }
    return level;
  }

  /// The pill data at [at]. Reading it changes nothing.
  SukoonClapIslandPillData pillAt({DateTime? at}) {
    final DateTime when = at ?? _clock();
    final double level = levelAt(at: when);
    final double intensity = level <= 0
        ? 0
        : (level / (level + saturation)).clamp(0.0, 1.0);
    final DateTime recentStart = when.subtract(recentWindow);
    int recent = 0;
    final Set<String> clappers = <String>{};
    for (final (String id, DateTime t) in _claps) {
      if (t.isAfter(recentStart) && !t.isAfter(when)) {
        recent++;
        clappers.add(id);
      }
    }
    final bool visible = intensity >= visibleThreshold;
    final String label = !visible
        ? 'الجزيرة هادية'
        : intensity < 0.35
        ? 'تصفيق خفيف من ${_arabicDigits(clappers.length)} مستمع'
        : intensity < 0.65
        ? 'الأوضة معاك — ${_arabicDigits(recent)} تصفيقة قريبة'
        : 'تصفيق كبير من ${_arabicDigits(clappers.length)} مستمع';
    return SukoonClapIslandPillData(
      visible: visible,
      intensity: intensity,
      level: level,
      recentClaps: recent,
      activeClappers: clappers.length,
      labelAr: label,
    );
  }

  /// Drops claps older than [keepFor] (default: ten half-lives,
  /// where a clap weighs under a thousandth). Totals stay.
  void prune({DateTime? at, Duration? keepFor}) {
    final DateTime when = at ?? _clock();
    final DateTime cutoff = when.subtract(keepFor ?? decayHalfLife * 10);
    _claps.removeWhere((c) => c.$2.isBefore(cutoff));
  }

  String encode() => jsonEncode(<String, Object?>{
    'version': sukoonSmartV31Version,
    'maxClapsPerWindow': maxClapsPerWindow,
    'windowSeconds': window.inSeconds,
    'decayHalfLifeSeconds': decayHalfLife.inSeconds,
    'totalClaps': _totalClaps,
    'rejectedClaps': _rejectedClaps,
    'claps': <Map<String, Object?>>[
      for (final (String id, DateTime t) in _claps)
        <String, Object?>{'memberId': id, 'at': t.toIso8601String()},
    ],
  });

  /// Restores an encoded island. Corrupt rows are skipped; a
  /// wholly corrupt payload yields a fresh quiet island.
  static SukoonLiveClapIsland decode(
    String encoded, {
    DateTime Function()? clock,
  }) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map<String, Object?>) {
        final SukoonLiveClapIsland island = SukoonLiveClapIsland(
          maxClapsPerWindow:
              (decoded['maxClapsPerWindow'] as num?)?.toInt() ?? 5,
          window: Duration(
            seconds: (decoded['windowSeconds'] as num?)?.toInt() ?? 10,
          ),
          decayHalfLife: Duration(
            seconds: (decoded['decayHalfLifeSeconds'] as num?)?.toInt() ?? 6,
          ),
          clock: clock,
        );
        island._totalClaps = (decoded['totalClaps'] as num?)?.toInt() ?? 0;
        island._rejectedClaps =
            (decoded['rejectedClaps'] as num?)?.toInt() ?? 0;
        final Object? claps = decoded['claps'];
        if (claps is List<Object?>) {
          for (final Object? row in claps) {
            if (row is Map<String, Object?>) {
              final Object? id = row['memberId'];
              final Object? at = row['at'];
              if (id is String && at is String) {
                final DateTime? when = DateTime.tryParse(at);
                if (when != null) island._claps.add((id, when));
              }
            }
          }
        }
        return island;
      }
    } on FormatException {
      // fall through to a fresh island
    }
    return SukoonLiveClapIsland(clock: clock);
  }
}

/// The clap island pill: the one functional-glass surface here —
/// a dark solid pill (translucent only over the host's content if
/// it chooses), seed mark, label, and a calm intensity meter.
/// Width follows [SukoonClapIslandPillData.widthFactor] of the
/// available space; the host animates between readings.
class SukoonLiveClapIslandPill extends StatelessWidget {
  const SukoonLiveClapIslandPill({super.key, required this.pill, this.onClap});
  final SukoonClapIslandPillData pill;
  final VoidCallback? onClap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double width = constraints.maxWidth.isFinite
          ? constraints.maxWidth * pill.widthFactor.clamp(0.18, 1.0)
          : 260;
      final Widget content = Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: _ink,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const _Seed(),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                pill.labelAr,
                style: _body(13.5, FontWeight.w700, _surface),
                maxLines: 2,
                softWrap: true,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 44,
              height: 4,
              child: Stack(
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      color: _sage,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: pill.intensity.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      return Semantics(
        label: pill.labelAr,
        child: onClap == null
            ? content
            : GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClap,
                child: content,
              ),
      );
    },
  );
}

/// The clap island as a ledger panel for the demo/host settings:
/// pill on top, then level/recent/clappers rows and the rate
/// limit stated plainly.
class SukoonLiveClapIslandCard extends StatelessWidget {
  const SukoonLiveClapIslandCard({
    super.key,
    required this.island,
    this.at,
    this.onClap,
  });
  final SukoonLiveClapIsland island;

  /// Reading moment; defaults to the island's clock.
  final DateTime? at;
  final VoidCallback? onClap;

  @override
  Widget build(BuildContext context) {
    final SukoonClapIslandPillData pill = island.pillAt(at: at);
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'جزيرة التصفيق الحية',
            titleAr: pill.labelAr,
            noteAr:
                'المستمعين صامتين، وتصفيقهم بيبان هنا وبيهدى '
                'لوحده مع الوقت',
          ),
          Center(
            child: SukoonLiveClapIslandPill(pill: pill, onClap: onClap),
          ),
          const SizedBox(height: 8),
          _LedgerRow(
            index: '01',
            label: 'حرارة التصفيق دلوقتي',
            value: '${_arabicDigits((pill.intensity * 100).round())}٪',
            note:
                'بتقل للنص كل '
                '${_arabicDigits(island.decayHalfLife.inSeconds)} ثواني '
                'من غير تصفيق جديد',
          ),
          _LedgerRow(
            index: '02',
            label: 'تصفيق قريب',
            value:
                '${_arabicDigits(pill.recentClaps)} من '
                '${_arabicDigits(pill.activeClappers)} مستمع',
            note:
                'الكل: ${_arabicDigits(island.totalClaps)} تصفيقة، '
                'واترفض ${_arabicDigits(island.rejectedClaps)} بالحد',
          ),
          _LedgerRow(
            index: '03',
            label: 'حد كل مستمع',
            value:
                '${_arabicDigits(island.maxClapsPerWindow)} كل '
                '${_arabicDigits(island.window.inSeconds)} ثواني',
            note: 'عشان زرار مضغوط ما يغرقش الأوضة',
            last: onClap == null,
          ),
          if (onClap != null) _TextAction(labelAr: 'صفق', onTap: onClap!),
        ],
      ),
    );
  }
}
