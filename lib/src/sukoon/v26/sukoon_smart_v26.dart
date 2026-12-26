// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v26 (part B) — smart feature logic.
///
/// * **Explanation learns from rejection** — [SukoonRejectionLearner]:
///   when the user rejects a delivery explanation ("مش ده السبب") the
///   blamed factor loses weight with a half-life decay, so future
///   explanations lean on the factors the user actually accepts.
///   [SukoonWhatIfTimeline] simulates delivering at every hour
///   08:00–23:00 and finds the best window before anything is sent.
/// * **Sleep debt** — [SukoonSleepDebt]: actual vs needed sleep per
///   night, recency-weighted debt, and an adaptive bedtime plan that
///   shifts at most 15 minutes per day (never a sudden jump).
/// * **Richer reply templates** — [SukoonReplyTemplatePackV26]:
///   موعد / شكر / اعتذار / عمل / عائلة, each in رسمي / ودود / مختصر
///   tones, `{name}` / `{time}` variables, ranked by context keywords.
/// * **Multi-singer duet rooms** — [SukoonDuetRoom]: up to 6 singers,
///   parts, fair turn order, latency-compensated scoring and a
///   leaderboard. [SukoonWeeklySharePlaylist] builds a shareable
///   weekly playlist from taste signals (text + JSON).
/// * **Multimodal ETA** — [SukoonMultimodalEta]: walk + metro + ride
///   legs, total time, confidence and transfer risk, black-island
///   pill + card. [SukoonParallelCooking]: several timers at once,
///   next-finishing first, and a staggered start plan computed
///   backwards from the serving time.
///
/// Honesty: everything here is pure local logic over data the host
/// feeds in. No network, no sockets, no maps, no health kit, no audio
/// capture; sample/demo numbers are simulated and labelled as such in
/// the copy where they surface. Calm frosted glass, black island,
/// petal corners, one gold seed, Arabic RTL first, **no glow**.
library;

import 'dart:convert' show jsonDecode, jsonEncode;
import 'dart:math' show max, min, pow;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Icons, LinearProgressIndicator;
import 'package:flutter/widgets.dart';

/// Version stamp for v26 smart artifacts.
const String sukoonSmartV26Version = '26.0.0';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20–v25 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _sage = Color(0xFF9DB8A4);
const Color _clay = Color(0xFF8C4A3C);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _ink = Color(0xFF15231A);
const Color _muted = Color(0xFF5A6A5C);

double _clamp01(double v) => v.isNaN ? 0 : min(1, max(0, v));

/// Formats minutes-of-day (any int, wraps) as `HH:MM` 24h.
String sukoonV26ClockLabel(int minutesOfDay) {
  final int m = ((minutesOfDay % 1440) + 1440) % 1440;
  final String h = (m ~/ 60).toString().padLeft(2, '0');
  final String mm = (m % 60).toString().padLeft(2, '0');
  return '$h:$mm';
}

/// Arabic label for an hour of day, e.g. `8 صباحًا`, `8 مساءً`.
String sukoonV26HourLabelAr(int hour) {
  final int h = ((hour % 24) + 24) % 24;
  if (h == 0) return '12 منتصف الليل';
  if (h == 12) return '12 ظهرًا';
  if (h < 12) return '$h صباحًا';
  return '${h - 12} مساءً';
}

/// Frosted matte glass card — petal corners, hairline border, no glow,
/// no shadow bloom. The shared surface for every v26 smart widget.
class SukoonV26GlassCard extends StatelessWidget {
  const SukoonV26GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.dark = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Deep-green variant for island-adjacent surfaces.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(30),
        topLeft: Radius.circular(30),
        bottomLeft: Radius.circular(30),
        bottomRight: Radius.circular(10),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark ? const Color(0xE6122019) : const Color(0xCCF7F4EA),
            border: Border.all(
              color: dark ? const Color(0x33F4F1E6) : const Color(0xFFD8D2BE),
            ),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(30),
              topLeft: Radius.circular(30),
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(10),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Small gold seed dot — the one warm accent, never glowing.
class SukoonV26Seed extends StatelessWidget {
  const SukoonV26Seed({super.key, this.size = 7});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
  );
}

Widget _cardTitle(String titleAr, {String? subAr, bool dark = false}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Row(
        children: <Widget>[
          const SukoonV26Seed(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titleAr,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: dark ? _ivory : _ink,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
      if (subAr != null) ...<Widget>[
        const SizedBox(height: 4),
        Text(
          subAr,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: dark ? _sage : _muted,
            height: 1.45,
          ),
        ),
      ],
    ],
  );
}

Widget _pill(String labelAr, {bool selected = false, VoidCallback? onTap}) {
  final Widget body = Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: selected ? _deep : const Color(0xFFF0EBDA),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: selected ? _deep : const Color(0xFFD8D2BE)),
    ),
    child: Text(
      labelAr,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: selected ? _ivory : _ink,
        height: 1.3,
      ),
    ),
  );
  if (onTap == null) return body;
  return GestureDetector(onTap: onTap, child: body);
}

// ===========================================================================
// 1) Explanation learns from rejection + what-if timeline
// ===========================================================================

/// A factor a delivery explanation can cite — and the user can reject.
enum SukoonExplanationFactor {
  /// "لأنك بتفتح التطبيق في الوقت ده" — time-of-day habit.
  timing,

  /// "لأن المحتوى يهمّك" — topic relevance.
  relevance,

  /// "لأنك بتثق في المُرسل" — sender trust.
  senderTrust,

  /// "لأننا ما بعتنا كتير النهاردة" — low recent frequency.
  frequency,

  /// "لأنه خارج أوقات الهدوء" — quiet-hours respect.
  quietHours,

  /// "لأن نوع المحتوى ده بيعجبك" — content-type affinity.
  contentType,
}

/// Arabic copy for [SukoonExplanationFactor].
extension SukoonExplanationFactorAr on SukoonExplanationFactor {
  String get labelAr => switch (this) {
    SukoonExplanationFactor.timing => 'التوقيت',
    SukoonExplanationFactor.relevance => 'أهمية المحتوى',
    SukoonExplanationFactor.senderTrust => 'ثقة المُرسل',
    SukoonExplanationFactor.frequency => 'قلة الإزعاج',
    SukoonExplanationFactor.quietHours => 'أوقات الهدوء',
    SukoonExplanationFactor.contentType => 'نوع المحتوى',
  };

  /// The explanation sentence this factor produces.
  String get explanationAr => switch (this) {
    SukoonExplanationFactor.timing => 'لأنك غالبًا بتكون نشط في الوقت ده',
    SukoonExplanationFactor.relevance => 'لأن المحتوى ده قريب من اهتماماتك',
    SukoonExplanationFactor.senderTrust => 'لأنك بتتفاعل مع المُرسل ده عادةً',
    SukoonExplanationFactor.frequency => 'لأننا ما بعتنا لك كتير النهاردة',
    SukoonExplanationFactor.quietHours => 'لأنه خارج أوقات الهدوء بتاعتك',
    SukoonExplanationFactor.contentType => 'لأن النوع ده من المحتوى بيعجبك',
  };
}

/// One recorded verdict on an explanation factor.
class SukoonFactorVerdict {
  const SukoonFactorVerdict({
    required this.factor,
    required this.accepted,
    required this.at,
    this.strength = 1,
  });

  final SukoonExplanationFactor factor;

  /// True = user accepted the explanation, false = rejected it.
  final bool accepted;
  final DateTime at;

  /// 0..2 — how strongly the user felt it (default 1).
  final double strength;

  Map<String, Object?> toJson() => <String, Object?>{
    'factor': factor.name,
    'accepted': accepted,
    'at': at.toIso8601String(),
    'strength': strength,
  };

  static SukoonFactorVerdict? fromJson(Map<String, Object?> json) {
    final Object? name = json['factor'];
    final Object? atRaw = json['at'];
    if (name is! String || atRaw is! String) return null;
    SukoonExplanationFactor? factor;
    for (final SukoonExplanationFactor f in SukoonExplanationFactor.values) {
      if (f.name == name) factor = f;
    }
    final DateTime? at = DateTime.tryParse(atRaw);
    if (factor == null || at == null) return null;
    final Object? s = json['strength'];
    return SukoonFactorVerdict(
      factor: factor,
      accepted: json['accepted'] == true,
      at: at,
      strength: s is num ? s.toDouble() : 1,
    );
  }
}

/// Learns which explanation factors the user believes.
///
/// Every rejection ("مش ده السبب") lowers that factor's weight;
/// acceptances raise it a little. Influence decays with a half-life
/// (default 14 days) so old grudges fade. Weights are clamped to
/// [minWeight]..[maxWeight] — a factor is never fully silenced, only
/// demoted, and the Arabic summary says plainly what was learned.
class SukoonRejectionLearner {
  SukoonRejectionLearner({
    this.halfLifeDays = 14,
    this.rejectionStep = 0.18,
    this.acceptanceStep = 0.06,
    this.minWeight = 0.15,
    this.maxWeight = 1.3,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final double halfLifeDays;
  final double rejectionStep;
  final double acceptanceStep;
  final double minWeight;
  final double maxWeight;
  final DateTime Function() _clock;

  final List<SukoonFactorVerdict> _verdicts = <SukoonFactorVerdict>[];

  /// All recorded verdicts, oldest first (unmodifiable).
  List<SukoonFactorVerdict> get verdicts =>
      List<SukoonFactorVerdict>.unmodifiable(_verdicts);

  int get verdictCount => _verdicts.length;
  int get rejectionCount => _verdicts.where((v) => !v.accepted).length;
  int get acceptanceCount => _verdicts.where((v) => v.accepted).length;

  /// Records that the user rejected [factor] as the explanation.
  void recordRejection(
    SukoonExplanationFactor factor, {
    DateTime? at,
    double strength = 1,
  }) {
    _verdicts.add(
      SukoonFactorVerdict(
        factor: factor,
        accepted: false,
        at: at ?? _clock(),
        strength: min(2, max(0, strength)),
      ),
    );
  }

  /// Records that the user accepted [factor] as the explanation.
  void recordAcceptance(
    SukoonExplanationFactor factor, {
    DateTime? at,
    double strength = 1,
  }) {
    _verdicts.add(
      SukoonFactorVerdict(
        factor: factor,
        accepted: true,
        at: at ?? _clock(),
        strength: min(2, max(0, strength)),
      ),
    );
  }

  double _decay(DateTime at, DateTime now) {
    final double ageDays =
        now.difference(at).inMicroseconds / Duration.microsecondsPerDay;
    if (ageDays <= 0) return 1;
    if (halfLifeDays <= 0) return 0;
    return pow(0.5, ageDays / halfLifeDays).toDouble();
  }

  /// Decayed rejection pressure on [factor] (0 = none).
  double rejectionPressure(SukoonExplanationFactor factor, {DateTime? now}) {
    final DateTime n = now ?? _clock();
    double sum = 0;
    for (final SukoonFactorVerdict v in _verdicts) {
      if (v.factor == factor && !v.accepted) {
        sum += v.strength * _decay(v.at, n);
      }
    }
    return sum;
  }

  /// Decayed acceptance support for [factor] (0 = none).
  double acceptanceSupport(SukoonExplanationFactor factor, {DateTime? now}) {
    final DateTime n = now ?? _clock();
    double sum = 0;
    for (final SukoonFactorVerdict v in _verdicts) {
      if (v.factor == factor && v.accepted) {
        sum += v.strength * _decay(v.at, n);
      }
    }
    return sum;
  }

  /// Current weight of [factor]: 1.0 untouched, lower after
  /// rejections, slightly higher after acceptances, always clamped.
  double weightFor(SukoonExplanationFactor factor, {DateTime? now}) {
    final double raw =
        1 -
        rejectionStep * rejectionPressure(factor, now: now) +
        acceptanceStep * acceptanceSupport(factor, now: now);
    return min(maxWeight, max(minWeight, raw));
  }

  /// Weights for every factor.
  Map<SukoonExplanationFactor, double> weights({DateTime? now}) =>
      <SukoonExplanationFactor, double>{
        for (final SukoonExplanationFactor f in SukoonExplanationFactor.values)
          f: weightFor(f, now: now),
      };

  /// Weights normalised to sum to 1 — for blending factor scores.
  Map<SukoonExplanationFactor, double> normalizedWeights({DateTime? now}) {
    final Map<SukoonExplanationFactor, double> w = weights(now: now);
    final double total = w.values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return w;
    return w.map(
      (k, v) => MapEntry<SukoonExplanationFactor, double>(k, v / total),
    );
  }

  /// The factor the user rejects most (decayed), or null if none.
  SukoonExplanationFactor? topRejectedFactor({DateTime? now}) {
    SukoonExplanationFactor? best;
    double bestPressure = 0;
    for (final SukoonExplanationFactor f in SukoonExplanationFactor.values) {
      final double p = rejectionPressure(f, now: now);
      if (p > bestPressure) {
        bestPressure = p;
        best = f;
      }
    }
    return best;
  }

  /// Factors ranked by current weight, most trusted first.
  List<SukoonExplanationFactor> rankedFactors({DateTime? now}) {
    final List<SukoonExplanationFactor> list = List<SukoonExplanationFactor>.of(
      SukoonExplanationFactor.values,
    );
    list.sort(
      (a, b) => weightFor(b, now: now).compareTo(weightFor(a, now: now)),
    );
    return list;
  }

  /// Blends per-factor scores (0..1 each) using the learned weights.
  /// Missing factors are ignored; empty input scores 0.
  double adjustedScore(
    Map<SukoonExplanationFactor, double> factorScores, {
    DateTime? now,
  }) {
    if (factorScores.isEmpty) return 0;
    double weighted = 0;
    double totalWeight = 0;
    factorScores.forEach((SukoonExplanationFactor f, double score) {
      final double w = weightFor(f, now: now);
      weighted += w * _clamp01(score);
      totalWeight += w;
    });
    if (totalWeight <= 0) return 0;
    return _clamp01(weighted / totalWeight);
  }

  /// The explanation sentence to lead with: the strongest accepted
  /// factor among [candidates] (all factors by default).
  String leadExplanationAr({
    Iterable<SukoonExplanationFactor>? candidates,
    DateTime? now,
  }) {
    final List<SukoonExplanationFactor> pool =
        (candidates ?? SukoonExplanationFactor.values).toList();
    if (pool.isEmpty) return 'وصلّك الإشعار ده بناءً على إعداداتك';
    pool.sort(
      (a, b) => weightFor(b, now: now).compareTo(weightFor(a, now: now)),
    );
    return pool.first.explanationAr;
  }

  /// Honest Arabic summary of what was learned.
  String summaryAr({DateTime? now}) {
    if (_verdicts.isEmpty) {
      return 'لسه ما اتعلمناش حاجة — كل مرة ترفض فيها تفسير، هنقلل وزن العامل ده.';
    }
    final SukoonExplanationFactor? top = topRejectedFactor(now: now);
    final SukoonExplanationFactor trusted = rankedFactors(now: now).first;
    if (top == null) {
      return 'تقبلت $acceptanceCount تفسير، وأكتر عامل واثق فيه: ${trusted.labelAr}.';
    }
    final int pct = ((1 - weightFor(top, now: now)) * 100).round();
    return 'رفضت تفسير «${top.labelAr}» أكتر حاجة، فقللنا وزنه $pct٪. '
        'دلوقتي بنعتمد أكتر على «${trusted.labelAr}».';
  }

  void reset() => _verdicts.clear();

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV26Version,
    'halfLifeDays': halfLifeDays,
    'verdicts': _verdicts.map((v) => v.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  /// Restores a learner from [toJson] output. Bad rows are skipped,
  /// never thrown on — stored preferences must not crash the app.
  static SukoonRejectionLearner fromJson(
    Map<String, Object?> json, {
    DateTime Function()? clock,
  }) {
    final Object? half = json['halfLifeDays'];
    final SukoonRejectionLearner learner = SukoonRejectionLearner(
      halfLifeDays: half is num ? half.toDouble() : 14,
      clock: clock,
    );
    final Object? rows = json['verdicts'];
    if (rows is List) {
      for (final Object? row in rows) {
        if (row is Map) {
          final SukoonFactorVerdict? v = SukoonFactorVerdict.fromJson(
            row.cast<String, Object?>(),
          );
          if (v != null) learner._verdicts.add(v);
        }
      }
    }
    return learner;
  }

  static SukoonRejectionLearner decode(
    String encoded, {
    DateTime Function()? clock,
  }) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map) {
        return fromJson(decoded.cast<String, Object?>(), clock: clock);
      }
    } on FormatException {
      // Fall through to a fresh learner.
    }
    return SukoonRejectionLearner(clock: clock);
  }
}

/// Glass card showing learned factor weights as quiet bars.
class SukoonRejectionLearnerCard extends StatelessWidget {
  const SukoonRejectionLearnerCard({
    super.key,
    required this.learner,
    this.now,
    this.onReject,
  });

  final SukoonRejectionLearner learner;
  final DateTime? now;

  /// Called when the user taps «مش ده السبب» under a factor.
  final void Function(SukoonExplanationFactor factor)? onReject;

  @override
  Widget build(BuildContext context) {
    final List<SukoonExplanationFactor> ranked = learner.rankedFactors(
      now: now,
    );
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle('اتعلمنا من رفضك', subAr: learner.summaryAr(now: now)),
          const SizedBox(height: 14),
          for (final SukoonExplanationFactor f in ranked) ...<Widget>[
            Row(
              children: <Widget>[
                SizedBox(
                  width: 104,
                  child: Text(
                    f.labelAr,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _clamp01(learner.weightFor(f, now: now) / 1.3),
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE7E1CC),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        learner.weightFor(f, now: now) < 0.6 ? _clay : _deep,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${(learner.weightFor(f, now: now) * 100).round()}٪',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _muted,
                  ),
                ),
                if (onReject != null) ...<Widget>[
                  const SizedBox(width: 8),
                  _pill('مش ده السبب', onTap: () => onReject!(f)),
                ],
              ],
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

/// One simulated delivery slot in [SukoonWhatIfTimeline].
class SukoonWhatIfSlot {
  const SukoonWhatIfSlot({
    required this.hour,
    required this.score,
    required this.isQuiet,
    required this.reasonsAr,
  });

  /// Hour of day, 8..23.
  final int hour;

  /// 0..100 — higher is a kinder moment to deliver.
  final double score;
  final bool isQuiet;
  final List<String> reasonsAr;

  String get hourLabelAr => sukoonV26HourLabelAr(hour);
  String get clockLabel => sukoonV26ClockLabel(hour * 60);

  String get verdictAr {
    if (isQuiet) return 'وقت هدوء — بلاش';
    if (score >= 75) return 'وقت ممتاز';
    if (score >= 55) return 'وقت مناسب';
    if (score >= 35) return 'مقبول على مضض';
    return 'وقت وحش';
  }
}

/// "ماذا لو بعتنا الساعة كذا؟" — simulates delivery at every hour
/// from [startHour] to [endHour] (default 8..23) before sending.
///
/// Score (0..100, deterministic, documented): activity at that hour
/// contributes up to 55, relevance up to 25 scaled by the learner's
/// relevance weight, sender trust up to 20 scaled by its weight;
/// quiet hours are capped at 12, and hours where the user was
/// already notified [recentNotificationsAtHour] times lose 6 each
/// (max −18). Nothing is sent — this is a preview only.
class SukoonWhatIfTimeline {
  SukoonWhatIfTimeline({
    required Map<int, double> hourlyActivity,
    this.relevance = 0.7,
    this.senderTrust = 0.6,
    this.quietHours = const <int>{},
    this.recentNotificationsAtHour = const <int, int>{},
    this.learner,
    this.startHour = 8,
    this.endHour = 23,
    this.now,
  }) : hourlyActivity = Map<int, double>.unmodifiable(hourlyActivity);

  /// Hour (0..23) → how active the user usually is then (0..1).
  final Map<int, double> hourlyActivity;
  final double relevance;
  final double senderTrust;
  final Set<int> quietHours;

  /// Hour → notifications already sent in that hour today.
  final Map<int, int> recentNotificationsAtHour;
  final SukoonRejectionLearner? learner;
  final int startHour;
  final int endHour;
  final DateTime? now;

  double _weight(SukoonExplanationFactor f) =>
      learner?.weightFor(f, now: now) ?? 1;

  SukoonWhatIfSlot simulateHour(int hour) {
    final int h = ((hour % 24) + 24) % 24;
    final double activity = _clamp01(hourlyActivity[h] ?? 0.2);
    final bool quiet = quietHours.contains(h);
    final int already = recentNotificationsAtHour[h] ?? 0;

    double score =
        activity * 55 * _weight(SukoonExplanationFactor.timing) +
        _clamp01(relevance) * 25 * _weight(SukoonExplanationFactor.relevance) +
        _clamp01(senderTrust) *
            20 *
            _weight(SukoonExplanationFactor.senderTrust);
    // Normalise by the maximum the current weights allow.
    final double ceiling =
        55 * _weight(SukoonExplanationFactor.timing) +
        25 * _weight(SukoonExplanationFactor.relevance) +
        20 * _weight(SukoonExplanationFactor.senderTrust);
    if (ceiling > 0) score = score / ceiling * 100;
    score -= min(18, already * 6) * _weight(SukoonExplanationFactor.frequency);
    if (quiet) score = min(score, 12);
    score = min(100, max(0, score));

    final List<String> reasons = <String>[
      if (quiet)
        'داخل أوقات الهدوء بتاعتك'
      else if (activity >= 0.7)
        'غالبًا نشط في الوقت ده'
      else if (activity >= 0.4)
        'نشاط متوسط في الوقت ده'
      else
        'غالبًا مشغول أو بعيد عن الموبايل',
      if (already > 0) 'وصلّك $already إشعار في نفس الساعة النهاردة',
      if (_clamp01(relevance) >= 0.7) 'المحتوى قريب من اهتماماتك',
    ];
    return SukoonWhatIfSlot(
      hour: h,
      score: score,
      isQuiet: quiet,
      reasonsAr: List<String>.unmodifiable(reasons),
    );
  }

  /// Every simulated slot from [startHour] to [endHour] inclusive.
  List<SukoonWhatIfSlot> simulate() => <SukoonWhatIfSlot>[
    for (int h = startHour; h <= endHour; h++) simulateHour(h),
  ];

  /// The single kindest hour.
  SukoonWhatIfSlot get bestSlot {
    final List<SukoonWhatIfSlot> slots = simulate();
    return slots.reduce((a, b) => b.score > a.score ? b : a);
  }

  /// Best contiguous window of [windowHours] (default 2) by average
  /// score. Returns the slots in that window.
  List<SukoonWhatIfSlot> bestWindow({int windowHours = 2}) {
    final List<SukoonWhatIfSlot> slots = simulate();
    final int w = min(max(1, windowHours), slots.length);
    int bestStart = 0;
    double bestAvg = -1;
    for (int i = 0; i + w <= slots.length; i++) {
      double sum = 0;
      for (int j = i; j < i + w; j++) {
        sum += slots[j].score;
      }
      final double avg = sum / w;
      if (avg > bestAvg) {
        bestAvg = avg;
        bestStart = i;
      }
    }
    return slots.sublist(bestStart, bestStart + w);
  }

  String get bestWindowLabelAr {
    final List<SukoonWhatIfSlot> window = bestWindow();
    if (window.length == 1) return 'أفضل وقت: ${window.first.hourLabelAr}';
    return 'أفضل نافذة: من ${window.first.hourLabelAr} '
        'لـ${window.last.hourLabelAr}';
  }

  /// How much better the best hour is than delivering at [hour]
  /// (score points, ≥ 0 when [hour] is not already the best).
  double improvementVs(int hour) => bestSlot.score - simulateHour(hour).score;

  String summaryAr({int? insteadOfHour}) {
    final SukoonWhatIfSlot best = bestSlot;
    final String base =
        'لو بعتنا ${best.hourLabelAr} الدرجة ${best.score.round()} من 100 — '
        '${best.verdictAr}.';
    if (insteadOfHour == null) return '$base $bestWindowLabelAr.';
    final double gain = improvementVs(insteadOfHour);
    if (gain <= 0.5) return '$base وده أصلًا الوقت اللي اخترته.';
    return '$base ده أحسن بـ${gain.round()} نقطة من '
        '${sukoonV26HourLabelAr(insteadOfHour)}.';
  }
}

/// Timeline bars for the what-if simulation. Bars read in hour order;
/// the best hour carries the gold seed. Tap a bar to inspect it.
class SukoonWhatIfTimelineView extends StatelessWidget {
  const SukoonWhatIfTimelineView({
    super.key,
    required this.timeline,
    this.selectedHour,
    this.onSelectHour,
  });

  final SukoonWhatIfTimeline timeline;
  final int? selectedHour;
  final void Function(int hour)? onSelectHour;

  @override
  Widget build(BuildContext context) {
    final List<SukoonWhatIfSlot> slots = timeline.simulate();
    final int bestHour = timeline.bestSlot.hour;
    final SukoonWhatIfSlot selected = timeline.simulateHour(
      selectedHour ?? bestHour,
    );
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(
            'ماذا لو بعتنا في وقت تاني؟',
            subAr: timeline.summaryAr(insteadOfHour: selectedHour),
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final SukoonWhatIfSlot slot in slots)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onSelectHour?.call(slot.hour),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (slot.hour == bestHour)
                            const SukoonV26Seed(size: 6)
                          else
                            const SizedBox(height: 6),
                          const SizedBox(height: 4),
                          Container(
                            height: 14 + slot.score * 0.72,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: slot.isQuiet
                                  ? const Color(0xFFCFC7AC)
                                  : slot.hour == selected.hour
                                  ? _deep
                                  : _sage,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${slot.hour}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: slot.hour == selected.hour
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: _muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${selected.hourLabelAr} — ${selected.score.round()} من 100 · '
            '${selected.verdictAr}',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            selected.reasonsAr.join(' · '),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 2) Sleep debt + adaptive bedtime
// ===========================================================================

/// One night of sleep: how much actually happened vs how much was
/// needed. [needHours] falls back to the plan's default need.
class SukoonSleepNight {
  const SukoonSleepNight({
    required this.date,
    required this.actualHours,
    this.needHours,
  });

  /// The morning the night ended (or any label date for that night).
  final DateTime date;
  final double actualHours;
  final double? needHours;

  double deficitFor(double defaultNeed) =>
      max(0, (needHours ?? defaultNeed) - actualHours);

  double surplusFor(double defaultNeed) =>
      max(0, actualHours - (needHours ?? defaultNeed));
}

/// One day of the adaptive bedtime plan.
class SukoonSleepPlanDay {
  const SukoonSleepPlanDay({
    required this.dayIndex,
    required this.bedtimeMinutes,
    required this.extraSleepMinutes,
    required this.projectedDebtHoursAfter,
  });

  /// 0 = tonight, 1 = tomorrow night, …
  final int dayIndex;

  /// Minutes of day (wraps past midnight internally; format with
  /// [sukoonV26ClockLabel]).
  final int bedtimeMinutes;

  /// Extra sleep vs the user's current habit, in minutes.
  final int extraSleepMinutes;

  /// Debt remaining after this night if the plan is followed.
  final double projectedDebtHoursAfter;

  String get bedtimeLabel => sukoonV26ClockLabel(bedtimeMinutes);

  String get labelAr {
    final String when = dayIndex == 0
        ? 'النهاردة'
        : dayIndex == 1
        ? 'بكرة'
        : 'بعد $dayIndex أيام';
    return '$when نام $bedtimeLabel'
        '${extraSleepMinutes > 0 ? ' (+$extraSleepMinutes دقيقة نوم)' : ''}';
  }
}

/// Sleep-debt accounting with a gentle repayment plan.
///
/// Debt is the sum of nightly deficits, recency-weighted (each older
/// night counts [recencyDecay]× the next) because last night matters
/// more than last week. The bedtime recommendation shifts **at most
/// [maxShiftMinutesPerDay] (default 15) minutes per day** toward the
/// target — repayment is capped at [maxRepaymentMinutesPerNight]
/// extra minutes a night, so the plan is honest about taking days.
class SukoonSleepDebt {
  SukoonSleepDebt({
    required List<SukoonSleepNight> nights,
    this.needHours = 8,
    this.currentBedtimeMinutes = 23 * 60 + 30,
    this.wakeMinutes = 7 * 60,
    this.maxShiftMinutesPerDay = 15,
    this.maxRepaymentMinutesPerNight = 45,
    this.recencyDecay = 0.85,
  }) : nights = List<SukoonSleepNight>.unmodifiable(
         List<SukoonSleepNight>.of(nights)
           ..sort((a, b) => a.date.compareTo(b.date)),
       );

  /// Nights oldest → newest (sorted for you).
  final List<SukoonSleepNight> nights;

  /// Default nightly need when a night does not override it.
  final double needHours;

  /// Habitual bedtime, minutes of day (e.g. 23:30 → 1410).
  final int currentBedtimeMinutes;

  /// Habitual wake time, minutes of day (e.g. 07:00 → 420).
  final int wakeMinutes;

  final int maxShiftMinutesPerDay;
  final int maxRepaymentMinutesPerNight;

  /// Weight multiplier per night of age (0..1).
  final double recencyDecay;

  /// Unweighted sum of deficits, hours.
  double get rawDebtHours =>
      nights.fold<double>(0, (sum, n) => sum + n.deficitFor(needHours));

  /// Unweighted sum of surpluses, hours.
  double get surplusHours =>
      nights.fold<double>(0, (sum, n) => sum + n.surplusFor(needHours));

  /// Recency-weighted debt — the number the plan repays. Surplus
  /// nights offset older debt at their own decayed weight, and the
  /// result never goes below zero.
  double get debtHours {
    double total = 0;
    for (int i = 0; i < nights.length; i++) {
      final int age = nights.length - 1 - i; // 0 = most recent
      final double w = pow(_clamp01(recencyDecay), age).toDouble();
      total +=
          w *
          (nights[i].deficitFor(needHours) - nights[i].surplusFor(needHours));
    }
    return max(0, total);
  }

  double get averageActualHours => nights.isEmpty
      ? 0
      : nights.fold<double>(0, (s, n) => s + n.actualHours) / nights.length;

  /// 0 = rested … 1 = deep debt (debt of 8h+ saturates).
  double get severity => _clamp01(debtHours / 8);

  String get severityLabelAr {
    final double d = debtHours;
    if (d < 0.25) return 'مفيش دين نوم';
    if (d < 2) return 'دين خفيف';
    if (d < 5) return 'دين متوسط';
    return 'دين عالي — جسمك بيطلب تعويض';
  }

  /// "Evening minutes": times before noon belong to the same night,
  /// so 00:30 → 1470. Keeps bedtime arithmetic wrap-free.
  static int _evening(int minutesOfDay) {
    final int m = ((minutesOfDay % 1440) + 1440) % 1440;
    return m < 12 * 60 ? m + 1440 : m;
  }

  /// Wake time on the morning after the evening in question, in
  /// evening minutes (07:00 → 1860).
  int get _wakeEveningMinutes => (((wakeMinutes % 1440) + 1440) % 1440) + 1440;

  /// Bedtime that exactly meets the need before [wakeMinutes]
  /// (evening minutes; format with [sukoonV26ClockLabel]).
  int get idealBedtimeMinutes => _wakeEveningMinutes - (needHours * 60).round();

  /// Target bedtime while repaying: ideal minus tonight's repayment
  /// allowance (capped), in evening minutes.
  int get _targetEveningMinutes {
    final int repayment = min(
      maxRepaymentMinutesPerNight,
      (debtHours * 60).round(),
    );
    return _wakeEveningMinutes - (needHours * 60).round() - repayment;
  }

  /// Recommended bedtime tonight: move from the current habit toward
  /// the repayment target by at most [maxShiftMinutesPerDay].
  int get recommendedBedtimeMinutes {
    final int current = _evening(currentBedtimeMinutes);
    final int target = _targetEveningMinutes;
    final int delta = target - current;
    final int shift = delta.clamp(
      -maxShiftMinutesPerDay,
      maxShiftMinutesPerDay,
    );
    return current + shift;
  }

  String get recommendedBedtimeLabel =>
      sukoonV26ClockLabel(recommendedBedtimeMinutes);

  /// How many minutes earlier than habit tonight's recommendation is
  /// (negative = later is fine).
  int get shiftTonightMinutes =>
      _evening(currentBedtimeMinutes) - recommendedBedtimeMinutes;

  /// Day-by-day plan: each night shifts ≤ [maxShiftMinutesPerDay]
  /// toward the target and repays up to
  /// [maxRepaymentMinutesPerNight]; stops early once debt is repaid
  /// and the target is reached (at least one day is always returned).
  List<SukoonSleepPlanDay> plan({int maxDays = 14}) {
    final List<SukoonSleepPlanDay> days = <SukoonSleepPlanDay>[];
    int bedtime = _evening(currentBedtimeMinutes);
    double debt = debtHours;
    for (int day = 0; day < max(1, maxDays); day++) {
      final int target = _targetEveningMinutesFor(debt);
      final int delta = target - bedtime;
      bedtime += delta.clamp(-maxShiftMinutesPerDay, maxShiftMinutesPerDay);
      final int extra = max(0, _evening(currentBedtimeMinutes) - bedtime);
      final double repaid = min(debt, extra / 60);
      debt = max(0, debt - repaid);
      days.add(
        SukoonSleepPlanDay(
          dayIndex: day,
          bedtimeMinutes: bedtime,
          extraSleepMinutes: extra,
          projectedDebtHoursAfter: debt,
        ),
      );
      if (debt <= 0.01 && bedtime == target) break;
      if (debt <= 0.01 && day >= 1) break;
    }
    return List<SukoonSleepPlanDay>.unmodifiable(days);
  }

  int _targetEveningMinutesFor(double debt) {
    final int repayment = min(maxRepaymentMinutesPerNight, (debt * 60).round());
    return _wakeEveningMinutes - (needHours * 60).round() - repayment;
  }

  /// Nights needed to clear the debt at the capped repayment rate.
  int get nightsToRepay => plan().length;

  String summaryAr() {
    if (nights.isEmpty) {
      return 'لسه ما سجلناش ليالي نوم — سجّل كام ليلة وهنحسب الدين.';
    }
    final double d = debtHours;
    if (d < 0.25) {
      return 'نومك متوازن آخر ${nights.length} ليلة '
          '(متوسط ${averageActualHours.toStringAsFixed(1)} ساعة). '
          'نام $recommendedBedtimeLabel وكمل كده.';
    }
    return 'عندك دين نوم ${d.toStringAsFixed(1)} ساعة '
        '(${severityLabelAr.split(' — ').first}) من آخر ${nights.length} ليلة. '
        'النهاردة نام $recommendedBedtimeLabel'
        '${shiftTonightMinutes > 0 ? ' — بدري $shiftTonightMinutes دقيقة عن عادتك' : ''}، '
        'وهنقرّب كل يوم لحد $maxShiftMinutesPerDay دقيقة بس، '
        'فالدين يخلص في حوالي $nightsToRepay ليلة من غير صدمة.';
  }

  List<String> planAr({int maxDays = 7}) =>
      plan(maxDays: maxDays).map((d) => d.labelAr).toList();
}

/// Glass card: debt gauge, tonight's bedtime, and the gentle plan.
class SukoonSleepDebtCard extends StatelessWidget {
  const SukoonSleepDebtCard({super.key, required this.sleepDebt});

  final SukoonSleepDebt sleepDebt;

  @override
  Widget build(BuildContext context) {
    final List<SukoonSleepPlanDay> days = sleepDebt.plan(maxDays: 5);
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle('دين النوم', subAr: sleepDebt.summaryAr()),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${sleepDebt.debtHours.toStringAsFixed(1)} ساعة',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    Text(
                      sleepDebt.severityLabelAr,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _muted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  const Text(
                    'نام النهاردة',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _muted,
                    ),
                  ),
                  Text(
                    sleepDebt.recommendedBedtimeLabel,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: _deep,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: sleepDebt.severity,
              minHeight: 9,
              backgroundColor: const Color(0xFFE7E1CC),
              valueColor: AlwaysStoppedAnimation<Color>(
                sleepDebt.severity > 0.6 ? _clay : _deep,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final SukoonSleepPlanDay day in days)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: <Widget>[
                  Icon(
                    day.dayIndex == 0 ? Icons.bedtime : Icons.nightlight_round,
                    size: 16,
                    color: day.dayIndex == 0 ? _gold : _sage,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      day.labelAr,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: day.dayIndex == 0
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ),
                  Text(
                    'الدين بعدها ${day.projectedDebtHoursAfter.toStringAsFixed(1)} س',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
          const Text(
            'الخطة بتتحرك 15 دقيقة بالكتير كل يوم — تعويض هادي من غير ما يبوّظ إيقاعك.',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: _muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 3) Richer reply templates
// ===========================================================================

/// Reply-template categories.
enum SukoonReplyCategory { appointment, thanks, apology, work, family }

extension SukoonReplyCategoryAr on SukoonReplyCategory {
  String get labelAr => switch (this) {
    SukoonReplyCategory.appointment => 'موعد',
    SukoonReplyCategory.thanks => 'شكر',
    SukoonReplyCategory.apology => 'اعتذار',
    SukoonReplyCategory.work => 'عمل',
    SukoonReplyCategory.family => 'عائلة',
  };

  /// Context keywords that suggest this category (Arabic, normalised
  /// before matching).
  List<String> get keywordsAr => switch (this) {
    SukoonReplyCategory.appointment => <String>[
      'موعد',
      'مقابلة',
      'اجتماع',
      'نتقابل',
      'الساعة',
      'بكرة',
      'ميعاد',
    ],
    SukoonReplyCategory.thanks => <String>[
      'شكرا',
      'تسلم',
      'جميل',
      'مساعدة',
      'هدية',
      'مبروك',
    ],
    SukoonReplyCategory.apology => <String>[
      'آسف',
      'زعلان',
      'غلط',
      'تأخير',
      'اتأخرت',
      'معلش',
    ],
    SukoonReplyCategory.work => <String>[
      'شغل',
      'مشروع',
      'تقرير',
      'عميل',
      'تسليم',
      'مهمة',
      'مدير',
    ],
    SukoonReplyCategory.family => <String>[
      'ماما',
      'بابا',
      'أمي',
      'أبويا',
      'العيلة',
      'البيت',
      'أختي',
      'أخويا',
    ],
  };
}

/// Reply tone variants.
enum SukoonReplyTone { formal, friendly, concise }

extension SukoonReplyToneAr on SukoonReplyTone {
  String get labelAr => switch (this) {
    SukoonReplyTone.formal => 'رسمي',
    SukoonReplyTone.friendly => 'ودود',
    SukoonReplyTone.concise => 'مختصر',
  };
}

/// One reply template. `{name}` and `{time}` are filled at use time.
class SukoonReplyTemplate {
  const SukoonReplyTemplate({
    required this.id,
    required this.category,
    required this.tone,
    required this.textAr,
    this.keywordsAr = const <String>[],
  });

  final String id;
  final SukoonReplyCategory category;
  final SukoonReplyTone tone;
  final String textAr;
  final List<String> keywordsAr;

  bool get usesName => textAr.contains('{name}');
  bool get usesTime => textAr.contains('{time}');

  /// Fills `{name}` / `{time}`. A missing variable is left visible
  /// as-is (honest placeholder) unless [fallbackName]/[fallbackTime]
  /// are given — a half-filled reply is never silently sent.
  String fill({
    String? name,
    String? time,
    String? fallbackName,
    String? fallbackTime,
  }) {
    String out = textAr;
    final String? n = name ?? fallbackName;
    final String? t = time ?? fallbackTime;
    if (n != null) out = out.replaceAll('{name}', n);
    if (t != null) out = out.replaceAll('{time}', t);
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

/// A template scored against a conversation context.
class SukoonRankedReply {
  const SukoonRankedReply({
    required this.template,
    required this.score,
    required this.filledTextAr,
    required this.matchedKeywordsAr,
  });

  final SukoonReplyTemplate template;

  /// Higher = better fit for the context.
  final double score;
  final String filledTextAr;
  final List<String> matchedKeywordsAr;
}

/// Normalises Arabic for keyword matching: strips diacritics/tatweel
/// and folds إ/أ/آ→ا, ة→ه, ى→ي, ؤ→و, ئ→ي.
String sukoonV26NormalizeAr(String input) {
  final StringBuffer out = StringBuffer();
  for (final int rune in input.runes) {
    // Arabic diacritics (fathatan..sukun) and tatweel.
    if ((rune >= 0x064B && rune <= 0x0652) || rune == 0x0640) continue;
    out.writeCharCode(switch (rune) {
      0x0625 || 0x0623 || 0x0622 => 0x0627, // إ أ آ → ا
      0x0629 => 0x0647, // ة → ه
      0x0649 => 0x064A, // ى → ي
      0x0624 => 0x0648, // ؤ → و
      0x0626 => 0x064A, // ئ → ي
      _ => rune,
    });
  }
  return out.toString().toLowerCase();
}

/// The v26 reply pack: 5 categories × 3 tones × 2 phrasings = 30
/// ready templates, ranked against the conversation context.
class SukoonReplyTemplatePackV26 {
  SukoonReplyTemplatePackV26({List<SukoonReplyTemplate>? extra})
    : templates = List<SukoonReplyTemplate>.unmodifiable(<SukoonReplyTemplate>[
        ...builtIn,
        ...?extra,
      ]);

  final List<SukoonReplyTemplate> templates;

  static const List<SukoonReplyTemplate> builtIn = <SukoonReplyTemplate>[
    // موعد — appointment
    SukoonReplyTemplate(
      id: 'appt-formal-1',
      category: SukoonReplyCategory.appointment,
      tone: SukoonReplyTone.formal,
      textAr: 'أهلًا {name}، يسعدني تأكيد موعدنا {time}. في انتظارك.',
      keywordsAr: <String>['تأكيد', 'موعد'],
    ),
    SukoonReplyTemplate(
      id: 'appt-formal-2',
      category: SukoonReplyCategory.appointment,
      tone: SukoonReplyTone.formal,
      textAr: 'تحية طيبة {name}، هل يناسبك أن نلتقي {time}؟',
      keywordsAr: <String>['نلتقي', 'يناسبك'],
    ),
    SukoonReplyTemplate(
      id: 'appt-friendly-1',
      category: SukoonReplyCategory.appointment,
      tone: SukoonReplyTone.friendly,
      textAr: 'تمام يا {name}، نتقابل {time} إن شاء الله، مستنيك!',
      keywordsAr: <String>['نتقابل', 'مستنيك'],
    ),
    SukoonReplyTemplate(
      id: 'appt-friendly-2',
      category: SukoonReplyCategory.appointment,
      tone: SukoonReplyTone.friendly,
      textAr: 'أيوه ينفع جدًا، {time} مناسب ليّا. أشوفك على خير يا {name}.',
      keywordsAr: <String>['ينفع', 'مناسب'],
    ),
    SukoonReplyTemplate(
      id: 'appt-concise-1',
      category: SukoonReplyCategory.appointment,
      tone: SukoonReplyTone.concise,
      textAr: 'تمام، {time}.',
      keywordsAr: <String>['تمام'],
    ),
    SukoonReplyTemplate(
      id: 'appt-concise-2',
      category: SukoonReplyCategory.appointment,
      tone: SukoonReplyTone.concise,
      textAr: 'موافق. نتقابل {time}.',
      keywordsAr: <String>['موافق'],
    ),
    // شكر — thanks
    SukoonReplyTemplate(
      id: 'thanks-formal-1',
      category: SukoonReplyCategory.thanks,
      tone: SukoonReplyTone.formal,
      textAr: 'أشكرك جزيل الشكر {name} على مساعدتك الكريمة.',
      keywordsAr: <String>['مساعدة', 'كرم'],
    ),
    SukoonReplyTemplate(
      id: 'thanks-formal-2',
      category: SukoonReplyCategory.thanks,
      tone: SukoonReplyTone.formal,
      textAr: 'ممتن جدًا لك {name}، تقديري الكامل لوقتك وجهدك.',
      keywordsAr: <String>['ممتن', 'جهد'],
    ),
    SukoonReplyTemplate(
      id: 'thanks-friendly-1',
      category: SukoonReplyCategory.thanks,
      tone: SukoonReplyTone.friendly,
      textAr: 'تسلم يا {name}، والله ما قصرت!',
      keywordsAr: <String>['تسلم'],
    ),
    SukoonReplyTemplate(
      id: 'thanks-friendly-2',
      category: SukoonReplyCategory.thanks,
      tone: SukoonReplyTone.friendly,
      textAr: 'شكرًا أوي يا {name}، دي حاجة كبيرة عندي.',
      keywordsAr: <String>['شكرا'],
    ),
    SukoonReplyTemplate(
      id: 'thanks-concise-1',
      category: SukoonReplyCategory.thanks,
      tone: SukoonReplyTone.concise,
      textAr: 'شكرًا {name}.',
      keywordsAr: <String>['شكرا'],
    ),
    SukoonReplyTemplate(
      id: 'thanks-concise-2',
      category: SukoonReplyCategory.thanks,
      tone: SukoonReplyTone.concise,
      textAr: 'تسلم، ممنون.',
      keywordsAr: <String>['ممنون'],
    ),
    // اعتذار — apology
    SukoonReplyTemplate(
      id: 'sorry-formal-1',
      category: SukoonReplyCategory.apology,
      tone: SukoonReplyTone.formal,
      textAr: 'أعتذر بشدة {name} عن التأخير، وأتحمل المسؤولية كاملة.',
      keywordsAr: <String>['تأخير', 'مسؤولية'],
    ),
    SukoonReplyTemplate(
      id: 'sorry-formal-2',
      category: SukoonReplyCategory.apology,
      tone: SukoonReplyTone.formal,
      textAr: 'أرجو قبول اعتذاري {name}، ولن يتكرر هذا الأمر.',
      keywordsAr: <String>['اعتذار', 'يتكرر'],
    ),
    SukoonReplyTemplate(
      id: 'sorry-friendly-1',
      category: SukoonReplyCategory.apology,
      tone: SukoonReplyTone.friendly,
      textAr: 'حقك عليّا يا {name}، معلش اتأخرت عليك.',
      keywordsAr: <String>['معلش', 'اتأخرت'],
    ),
    SukoonReplyTemplate(
      id: 'sorry-friendly-2',
      category: SukoonReplyCategory.apology,
      tone: SukoonReplyTone.friendly,
      textAr: 'آسف والله يا {name}، ما كانش قصدي أزعلك.',
      keywordsAr: <String>['آسف', 'أزعلك'],
    ),
    SukoonReplyTemplate(
      id: 'sorry-concise-1',
      category: SukoonReplyCategory.apology,
      tone: SukoonReplyTone.concise,
      textAr: 'آسف، حقك عليّا.',
      keywordsAr: <String>['آسف'],
    ),
    SukoonReplyTemplate(
      id: 'sorry-concise-2',
      category: SukoonReplyCategory.apology,
      tone: SukoonReplyTone.concise,
      textAr: 'معلش يا {name}.',
      keywordsAr: <String>['معلش'],
    ),
    // عمل — work
    SukoonReplyTemplate(
      id: 'work-formal-1',
      category: SukoonReplyCategory.work,
      tone: SukoonReplyTone.formal,
      textAr: 'تم استلام الطلب {name}، وسأوافيك بالتقرير {time}.',
      keywordsAr: <String>['تقرير', 'طلب'],
    ),
    SukoonReplyTemplate(
      id: 'work-formal-2',
      category: SukoonReplyCategory.work,
      tone: SukoonReplyTone.formal,
      textAr: 'شكرًا {name}، جارٍ العمل على المشروع والتسليم {time}.',
      keywordsAr: <String>['مشروع', 'تسليم'],
    ),
    SukoonReplyTemplate(
      id: 'work-friendly-1',
      category: SukoonReplyCategory.work,
      tone: SukoonReplyTone.friendly,
      textAr: 'تمام يا {name}، شغال عليها وهخلصها {time}.',
      keywordsAr: <String>['شغال', 'أخلص'],
    ),
    SukoonReplyTemplate(
      id: 'work-friendly-2',
      category: SukoonReplyCategory.work,
      tone: SukoonReplyTone.friendly,
      textAr: 'وصلت يا {name}، هراجعها وأرد عليك {time}.',
      keywordsAr: <String>['أراجع', 'أرد'],
    ),
    SukoonReplyTemplate(
      id: 'work-concise-1',
      category: SukoonReplyCategory.work,
      tone: SukoonReplyTone.concise,
      textAr: 'تم، التسليم {time}.',
      keywordsAr: <String>['تم', 'تسليم'],
    ),
    SukoonReplyTemplate(
      id: 'work-concise-2',
      category: SukoonReplyCategory.work,
      tone: SukoonReplyTone.concise,
      textAr: 'جارٍ التنفيذ.',
      keywordsAr: <String>['تنفيذ'],
    ),
    // عائلة — family
    SukoonReplyTemplate(
      id: 'family-formal-1',
      category: SukoonReplyCategory.family,
      tone: SukoonReplyTone.formal,
      textAr: 'ربنا يخليك لينا {name}، هكون عندكم {time} بإذن الله.',
      keywordsAr: <String>['عندكم', 'يخليك'],
    ),
    SukoonReplyTemplate(
      id: 'family-formal-2',
      category: SukoonReplyCategory.family,
      tone: SukoonReplyTone.formal,
      textAr: 'حاضر {name}، ما تقلقش عليّا، هكلمك {time}.',
      keywordsAr: <String>['تقلق', 'أكلمك'],
    ),
    SukoonReplyTemplate(
      id: 'family-friendly-1',
      category: SukoonReplyCategory.family,
      tone: SukoonReplyTone.friendly,
      textAr: 'حاضر يا {name}، جاي {time} وجايب الحاجة معايا.',
      keywordsAr: <String>['جاي', 'الحاجة'],
    ),
    SukoonReplyTemplate(
      id: 'family-friendly-2',
      category: SukoonReplyCategory.family,
      tone: SukoonReplyTone.friendly,
      textAr: 'تمام يا {name}، هعدي عليكم {time} ونقعد شوية.',
      keywordsAr: <String>['أعدي', 'نقعد'],
    ),
    SukoonReplyTemplate(
      id: 'family-concise-1',
      category: SukoonReplyCategory.family,
      tone: SukoonReplyTone.concise,
      textAr: 'حاضر، {time}.',
      keywordsAr: <String>['حاضر'],
    ),
    SukoonReplyTemplate(
      id: 'family-concise-2',
      category: SukoonReplyCategory.family,
      tone: SukoonReplyTone.concise,
      textAr: 'تمام يا {name}، ما تقلقش.',
      keywordsAr: <String>['تقلق'],
    ),
  ];

  List<SukoonReplyTemplate> byCategory(SukoonReplyCategory category) =>
      templates.where((t) => t.category == category).toList();

  List<SukoonReplyTemplate> byTone(SukoonReplyTone tone) =>
      templates.where((t) => t.tone == tone).toList();

  /// Guesses the category a context belongs to from its keywords,
  /// or null when nothing matches.
  SukoonReplyCategory? detectCategory(String contextAr) {
    final String ctx = sukoonV26NormalizeAr(contextAr);
    SukoonReplyCategory? best;
    int bestHits = 0;
    for (final SukoonReplyCategory c in SukoonReplyCategory.values) {
      int hits = 0;
      for (final String kw in c.keywordsAr) {
        if (ctx.contains(sukoonV26NormalizeAr(kw))) hits++;
      }
      if (hits > bestHits) {
        bestHits = hits;
        best = c;
      }
    }
    return bestHits == 0 ? null : best;
  }

  /// Ranks templates for [contextAr]. Scoring (documented): +3 per
  /// category-keyword hit in the context, +2 per template-keyword
  /// hit, +4 when the template's category matches the detected
  /// category (+12 when the category was explicitly given — an
  /// explicit pick overrides detection), +2 for [preferredTone],
  /// +0.5 when it can use a provided name/time. Ties break toward
  /// shorter text (calmer replies first), then id for determinism.
  List<SukoonRankedReply> rank(
    String contextAr, {
    SukoonReplyCategory? category,
    SukoonReplyTone? preferredTone,
    String? name,
    String? time,
    int limit = 6,
  }) {
    final String ctx = sukoonV26NormalizeAr(contextAr);
    final SukoonReplyCategory? wanted = category ?? detectCategory(contextAr);
    final List<SukoonRankedReply> ranked = <SukoonRankedReply>[];
    for (final SukoonReplyTemplate t in templates) {
      double score = 0;
      final List<String> matched = <String>[];
      for (final String kw in t.category.keywordsAr) {
        if (ctx.contains(sukoonV26NormalizeAr(kw))) {
          score += 3;
          if (!matched.contains(kw)) matched.add(kw);
        }
      }
      for (final String kw in t.keywordsAr) {
        if (ctx.contains(sukoonV26NormalizeAr(kw))) {
          score += 2;
          if (!matched.contains(kw)) matched.add(kw);
        }
      }
      if (wanted != null && t.category == wanted) {
        score += category != null ? 12 : 4;
      }
      if (preferredTone != null && t.tone == preferredTone) score += 2;
      if (name != null && t.usesName) score += 0.5;
      if (time != null && t.usesTime) score += 0.5;
      ranked.add(
        SukoonRankedReply(
          template: t,
          score: score,
          filledTextAr: t.fill(name: name, time: time),
          matchedKeywordsAr: List<String>.unmodifiable(matched),
        ),
      );
    }
    ranked.sort((a, b) {
      final int byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final int byLength = a.filledTextAr.length.compareTo(
        b.filledTextAr.length,
      );
      if (byLength != 0) return byLength;
      return a.template.id.compareTo(b.template.id);
    });
    return ranked.take(max(0, limit)).toList();
  }

  /// Convenience: just the filled reply strings, best first.
  List<String> suggest(
    String contextAr, {
    SukoonReplyCategory? category,
    SukoonReplyTone? preferredTone,
    String? name,
    String? time,
    int limit = 3,
  }) => rank(
    contextAr,
    category: category,
    preferredTone: preferredTone,
    name: name,
    time: time,
    limit: limit,
  ).map((r) => r.filledTextAr).toList();
}

/// Reply chips: category + tone selectors over ranked suggestions.
/// Tapping a suggestion reports the filled text via [onPick]; nothing
/// is sent by the widget itself.
class SukoonReplyTemplateChips extends StatefulWidget {
  const SukoonReplyTemplateChips({
    super.key,
    required this.pack,
    required this.contextAr,
    this.name,
    this.time,
    this.onPick,
  });

  final SukoonReplyTemplatePackV26 pack;
  final String contextAr;
  final String? name;
  final String? time;
  final void Function(String filledTextAr)? onPick;

  @override
  State<SukoonReplyTemplateChips> createState() =>
      _SukoonReplyTemplateChipsState();
}

class _SukoonReplyTemplateChipsState extends State<SukoonReplyTemplateChips> {
  SukoonReplyCategory? _category;
  SukoonReplyTone? _tone;

  @override
  Widget build(BuildContext context) {
    final List<SukoonRankedReply> ranked = widget.pack.rank(
      widget.contextAr,
      category: _category,
      preferredTone: _tone,
      name: widget.name,
      time: widget.time,
      limit: 4,
    );
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(
            'ردود جاهزة',
            subAr: 'مرتبة حسب سياق المحادثة — اختار وعدّل براحتك.',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final SukoonReplyCategory c in SukoonReplyCategory.values)
                _pill(
                  c.labelAr,
                  selected: _category == c,
                  onTap: () =>
                      setState(() => _category = _category == c ? null : c),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final SukoonReplyTone t in SukoonReplyTone.values)
                _pill(
                  t.labelAr,
                  selected: _tone == t,
                  onTap: () => setState(() => _tone = _tone == t ? null : t),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final SukoonRankedReply r in ranked)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: GestureDetector(
                onTap: () => widget.onPick?.call(r.filledTextAr),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EBDA),
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(18),
                      topLeft: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(6),
                    ),
                    border: Border.all(color: const Color(0xFFD8D2BE)),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          r.filledTextAr,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${r.template.category.labelAr} · ${r.template.tone.labelAr}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: _muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 4) Multi-singer duet rooms + weekly share playlist
// ===========================================================================

/// A vocal part in a duet room. Declaration order is the turn order
/// of parts (lead sings first, ad-libs last).
enum SukoonDuetPart { lead, harmony, bass, chorus, rap, adlib }

extension SukoonDuetPartAr on SukoonDuetPart {
  String get labelAr => switch (this) {
    SukoonDuetPart.lead => 'رئيسي',
    SukoonDuetPart.harmony => 'هارموني',
    SukoonDuetPart.bass => 'باص',
    SukoonDuetPart.chorus => 'كورال',
    SukoonDuetPart.rap => 'راب',
    SukoonDuetPart.adlib => 'ارتجال',
  };
}

/// One singer in a [SukoonDuetRoom].
class SukoonDuetRoomSinger {
  const SukoonDuetRoomSinger({
    required this.id,
    required this.nameAr,
    this.part = SukoonDuetPart.chorus,
    this.latencyMs = 40,
  });

  final String id;
  final String nameAr;
  final SukoonDuetPart part;

  /// One-way network latency estimate, milliseconds. The host
  /// measures it; scoring compensates for it so a far-away singer
  /// is not punished for physics.
  final int latencyMs;

  SukoonDuetRoomSinger copyWith({
    String? nameAr,
    SukoonDuetPart? part,
    int? latencyMs,
  }) => SukoonDuetRoomSinger(
    id: id,
    nameAr: nameAr ?? this.nameAr,
    part: part ?? this.part,
    latencyMs: latencyMs ?? this.latencyMs,
  );
}

/// One scored turn in a duet room.
class SukoonDuetTurnScore {
  const SukoonDuetTurnScore({
    required this.singerId,
    required this.rawScore,
    required this.timingErrorMs,
    required this.compensatedErrorMs,
    required this.adjustedScore,
  });

  final String singerId;

  /// 0..100 as judged before latency compensation.
  final double rawScore;

  /// Signed timing error the judge heard, milliseconds.
  final int timingErrorMs;

  /// Error left after forgiving the singer's latency share.
  final int compensatedErrorMs;

  /// 0..100 after compensation — what the leaderboard uses.
  final double adjustedScore;
}

/// A leaderboard row.
class SukoonDuetStanding {
  const SukoonDuetStanding({
    required this.rank,
    required this.singer,
    required this.turns,
    required this.averageAdjusted,
    required this.bestAdjusted,
  });

  final int rank;
  final SukoonDuetRoomSinger singer;
  final int turns;
  final double averageAdjusted;
  final double bestAdjusted;

  String get labelAr =>
      '$rank. ${singer.nameAr} (${singer.part.labelAr}) — '
      '${averageAdjusted.toStringAsFixed(0)} نقطة'
      '${turns == 0 ? ' · لسه ما غنّاش' : ' · $turns دور'}';
}

/// A duet room for up to [maxSingers] (default 6) singers.
///
/// Honest scope: this is room *logic* — membership, parts, turn
/// order, latency-fair scoring, leaderboard. Audio transport is the
/// host's job; feed measured latencies and judged scores in.
class SukoonDuetRoom {
  SukoonDuetRoom({required this.titleAr, this.maxSingers = 6});

  final String titleAr;
  final int maxSingers;

  final List<SukoonDuetRoomSinger> _singers = <SukoonDuetRoomSinger>[];
  final List<SukoonDuetTurnScore> _scores = <SukoonDuetTurnScore>[];

  List<SukoonDuetRoomSinger> get singers =>
      List<SukoonDuetRoomSinger>.unmodifiable(_singers);
  List<SukoonDuetTurnScore> get scores =>
      List<SukoonDuetTurnScore>.unmodifiable(_scores);
  int get singerCount => _singers.length;
  bool get isFull => _singers.length >= maxSingers;
  bool get isEmpty => _singers.isEmpty;

  SukoonDuetRoomSinger? singerById(String id) {
    for (final SukoonDuetRoomSinger s in _singers) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Adds a singer. Returns false (no throw) when the room is full
  /// or the id is already inside.
  bool addSinger(SukoonDuetRoomSinger singer) {
    if (isFull || singerById(singer.id) != null) return false;
    _singers.add(singer);
    return true;
  }

  bool removeSinger(String id) {
    final int before = _singers.length;
    _singers.removeWhere((s) => s.id == id);
    _scores.removeWhere((s) => s.singerId == id);
    return _singers.length != before;
  }

  bool assignPart(String id, SukoonDuetPart part) {
    final int i = _singers.indexWhere((s) => s.id == id);
    if (i < 0) return false;
    _singers[i] = _singers[i].copyWith(part: part);
    return true;
  }

  bool setLatency(String id, int latencyMs) {
    final int i = _singers.indexWhere((s) => s.id == id);
    if (i < 0) return false;
    _singers[i] = _singers[i].copyWith(latencyMs: max(0, latencyMs));
    return true;
  }

  /// Fair turn order: by part (lead → adlib), then join order.
  /// Everyone sings once per round — nobody hogs the mic.
  List<SukoonDuetRoomSinger> turnOrder() {
    final List<(int, SukoonDuetRoomSinger)> indexed =
        <(int, SukoonDuetRoomSinger)>[
          for (int i = 0; i < _singers.length; i++) (i, _singers[i]),
        ];
    indexed.sort((a, b) {
      final int byPart = a.$2.part.index.compareTo(b.$2.part.index);
      return byPart != 0 ? byPart : a.$1.compareTo(b.$1);
    });
    return indexed.map((e) => e.$2).toList();
  }

  /// Whose turn follows [currentSingerId] in [turnOrder] (wraps).
  /// Null when the room is empty; first singer when unknown/null.
  SukoonDuetRoomSinger? nextTurn([String? currentSingerId]) {
    final List<SukoonDuetRoomSinger> order = turnOrder();
    if (order.isEmpty) return null;
    if (currentSingerId == null) return order.first;
    final int i = order.indexWhere((s) => s.id == currentSingerId);
    if (i < 0) return order.first;
    return order[(i + 1) % order.length];
  }

  /// Suggested shared buffer: the slowest singer's latency, capped
  /// at 300 ms so one bad connection cannot stall everyone.
  int get recommendedBufferMs {
    if (_singers.isEmpty) return 0;
    final int slowest = _singers
        .map((s) => s.latencyMs)
        .reduce((a, b) => max(a, b));
    return min(300, slowest);
  }

  /// 0..1 — how even the latencies are (1 = perfectly even).
  double get fairnessIndex {
    if (_singers.length < 2) return 1;
    final List<int> lat = _singers.map((s) => s.latencyMs).toList();
    final int spread = lat.reduce(max) - lat.reduce(min);
    return _clamp01(1 - spread / 300);
  }

  String get fairnessLabelAr {
    final double f = fairnessIndex;
    if (f >= 0.85) return 'اتصال عادل للكل';
    if (f >= 0.6) return 'فروق بسيطة — التعويض شغال';
    return 'فروق كبيرة — التعويض بيحمي اللي اتصاله أبطأ';
  }

  /// Records a judged turn and returns the compensated score.
  ///
  /// Compensation: half the singer's latency is forgiven from the
  /// timing error (the other half is real), and the score gains back
  /// up to 8 points proportionally to forgiven error. Returns null
  /// for an unknown singer.
  SukoonDuetTurnScore? recordScore(
    String singerId, {
    required double rawScore,
    required int timingErrorMs,
  }) {
    final SukoonDuetRoomSinger? singer = singerById(singerId);
    if (singer == null) return null;
    final int forgiven = min(timingErrorMs.abs(), singer.latencyMs ~/ 2);
    final int compensated =
        (timingErrorMs.abs() - forgiven) * (timingErrorMs < 0 ? -1 : 1);
    final double bonus = min(8, forgiven / 25);
    final SukoonDuetTurnScore score = SukoonDuetTurnScore(
      singerId: singerId,
      rawScore: min(100, max(0, rawScore)),
      timingErrorMs: timingErrorMs,
      compensatedErrorMs: compensated,
      adjustedScore: min(100, max(0, rawScore) + bonus),
    );
    _scores.add(score);
    return score;
  }

  /// Leaderboard by average adjusted score; singers with no turns
  /// yet sink to the bottom (still listed — they are in the room).
  List<SukoonDuetStanding> leaderboard() {
    final List<SukoonDuetStanding> rows = <SukoonDuetStanding>[];
    for (final SukoonDuetRoomSinger s in _singers) {
      final List<SukoonDuetTurnScore> mine = _scores
          .where((x) => x.singerId == s.id)
          .toList();
      final double avg = mine.isEmpty
          ? 0
          : mine.fold<double>(0, (sum, x) => sum + x.adjustedScore) /
                mine.length;
      final double best = mine.isEmpty
          ? 0
          : mine.map((x) => x.adjustedScore).reduce(max);
      rows.add(
        SukoonDuetStanding(
          rank: 0,
          singer: s,
          turns: mine.length,
          averageAdjusted: avg,
          bestAdjusted: best,
        ),
      );
    }
    rows.sort((a, b) {
      if ((a.turns == 0) != (b.turns == 0)) return a.turns == 0 ? 1 : -1;
      final int byAvg = b.averageAdjusted.compareTo(a.averageAdjusted);
      if (byAvg != 0) return byAvg;
      return b.bestAdjusted.compareTo(a.bestAdjusted);
    });
    return <SukoonDuetStanding>[
      for (int i = 0; i < rows.length; i++)
        SukoonDuetStanding(
          rank: i + 1,
          singer: rows[i].singer,
          turns: rows[i].turns,
          averageAdjusted: rows[i].averageAdjusted,
          bestAdjusted: rows[i].bestAdjusted,
        ),
    ];
  }

  String summaryAr() {
    if (_singers.isEmpty) return 'الغرفة فاضية — ادعي أول مغني.';
    final StringBuffer out = StringBuffer(
      '«$titleAr» فيها $singerCount من $maxSingers مغنيين. $fairnessLabelAr '
      '(بافر مقترح $recommendedBufferMs مللي).',
    );
    final List<SukoonDuetStanding> board = leaderboard();
    if (board.isNotEmpty && board.first.turns > 0) {
      out.write(' المتصدر دلوقتي: ${board.first.singer.nameAr}.');
    }
    return out.toString();
  }
}

/// Glass room view: singers with parts/latency, turn order, board.
class SukoonDuetRoomView extends StatelessWidget {
  const SukoonDuetRoomView({
    super.key,
    required this.room,
    this.currentSingerId,
  });

  final SukoonDuetRoom room;
  final String? currentSingerId;

  @override
  Widget build(BuildContext context) {
    final List<SukoonDuetRoomSinger> order = room.turnOrder();
    final List<SukoonDuetStanding> board = room.leaderboard();
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle('غرفة دويتو: ${room.titleAr}', subAr: room.summaryAr()),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final SukoonDuetRoomSinger s in order)
                _pill(
                  '${s.nameAr} · ${s.part.labelAr} · ${s.latencyMs}ms',
                  selected: s.id == currentSingerId,
                ),
              if (!room.isFull)
                _pill('مكان فاضي (${room.maxSingers - room.singerCount})'),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'ترتيب الأدوار',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            order.map((s) => s.nameAr).join(' ← '),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: _muted,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'الترتيب',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          const SizedBox(height: 6),
          for (final SukoonDuetStanding row in board)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: <Widget>[
                  if (row.rank == 1 && row.turns > 0)
                    const SukoonV26Seed(size: 8)
                  else
                    const SizedBox(width: 8),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      row.labelAr,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: row.rank == 1
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Text(
            'النقاط معدّلة حسب زمن الاتصال — اللي اتصاله أبطأ ما يتعاقبش على الفيزياء.',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: _muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// One track with the taste signals the weekly builder reads.
class SukoonShareTrack {
  const SukoonShareTrack({
    required this.id,
    required this.titleAr,
    required this.artistAr,
    this.genreAr = 'عام',
    this.moodAr = 'هادي',
    this.plays = 0,
    this.likes = 0,
    this.skips = 0,
    this.durationMinutes = 3.5,
  });

  final String id;
  final String titleAr;
  final String artistAr;
  final String genreAr;
  final String moodAr;
  final int plays;
  final int likes;
  final int skips;
  final double durationMinutes;

  /// Taste score: plays count once, a like is worth three plays,
  /// a skip costs two.
  double get tasteScore => plays + likes * 3 - skips * 2;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'titleAr': titleAr,
    'artistAr': artistAr,
    'genreAr': genreAr,
    'moodAr': moodAr,
    'durationMinutes': durationMinutes,
  };

  static SukoonShareTrack? fromJson(Map<String, Object?> json) {
    final Object? id = json['id'];
    final Object? title = json['titleAr'];
    final Object? artist = json['artistAr'];
    if (id is! String || title is! String || artist is! String) return null;
    final Object? dur = json['durationMinutes'];
    return SukoonShareTrack(
      id: id,
      titleAr: title,
      artistAr: artist,
      genreAr: json['genreAr'] is String ? json['genreAr']! as String : 'عام',
      moodAr: json['moodAr'] is String ? json['moodAr']! as String : 'هادي',
      durationMinutes: dur is num ? dur.toDouble() : 3.5,
    );
  }
}

/// A weekly playlist built from taste, ready to share as Arabic text
/// or JSON. Building is deterministic: taste score first, at most
/// [maxPerArtist] tracks per artist, then genres interleaved so the
/// list does not clump.
class SukoonWeeklySharePlaylist {
  SukoonWeeklySharePlaylist({
    required this.titleAr,
    required List<SukoonShareTrack> tracks,
    this.weekLabelAr = 'الأسبوع ده',
  }) : tracks = List<SukoonShareTrack>.unmodifiable(tracks);

  final String titleAr;
  final List<SukoonShareTrack> tracks;
  final String weekLabelAr;

  factory SukoonWeeklySharePlaylist.buildFromTaste(
    List<SukoonShareTrack> library, {
    String titleAr = 'قائمة الأسبوع',
    String weekLabelAr = 'الأسبوع ده',
    int limit = 10,
    int maxPerArtist = 2,
  }) {
    final List<SukoonShareTrack> sorted = List<SukoonShareTrack>.of(library)
      ..sort((a, b) {
        final int byScore = b.tasteScore.compareTo(a.tasteScore);
        return byScore != 0 ? byScore : a.titleAr.compareTo(b.titleAr);
      });
    final List<SukoonShareTrack> picked = <SukoonShareTrack>[];
    final Map<String, int> perArtist = <String, int>{};
    for (final SukoonShareTrack t in sorted) {
      if (picked.length >= limit) break;
      if (t.tasteScore <= 0) continue; // never share what they skip
      final int count = perArtist[t.artistAr] ?? 0;
      if (count >= maxPerArtist) continue;
      perArtist[t.artistAr] = count + 1;
      picked.add(t);
    }
    // Interleave genres: repeatedly take the best remaining track
    // whose genre differs from the previous pick when possible.
    final List<SukoonShareTrack> ordered = <SukoonShareTrack>[];
    final List<SukoonShareTrack> pool = List<SukoonShareTrack>.of(picked);
    while (pool.isNotEmpty) {
      int idx = 0;
      if (ordered.isNotEmpty) {
        final int alt = pool.indexWhere(
          (t) => t.genreAr != ordered.last.genreAr,
        );
        if (alt >= 0) idx = alt;
      }
      ordered.add(pool.removeAt(idx));
    }
    return SukoonWeeklySharePlaylist(
      titleAr: titleAr,
      weekLabelAr: weekLabelAr,
      tracks: ordered,
    );
  }

  bool get isEmpty => tracks.isEmpty;
  int get trackCount => tracks.length;

  double get totalDurationMinutes =>
      tracks.fold<double>(0, (s, t) => s + t.durationMinutes);

  String get durationLabelAr {
    final int mins = totalDurationMinutes.round();
    if (mins < 60) return '$mins دقيقة';
    return '${mins ~/ 60} ساعة و${mins % 60} دقيقة';
  }

  /// Dominant mood, for the share blurb.
  String? get dominantMoodAr {
    if (tracks.isEmpty) return null;
    final Map<String, int> counts = <String, int>{};
    for (final SukoonShareTrack t in tracks) {
      counts[t.moodAr] = (counts[t.moodAr] ?? 0) + 1;
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// Human share text (WhatsApp/Telegram friendly, plain Arabic).
  String shareTextAr() {
    if (tracks.isEmpty) return '«$titleAr» لسه فاضية — اسمع شوية وهنبنيها.';
    final StringBuffer out = StringBuffer()
      ..writeln('قائمتي $weekLabelAr: $titleAr')
      ..writeln(
        '$trackCount أغنية · $durationLabelAr'
        '${dominantMoodAr != null ? ' · مزاج غالب: $dominantMoodAr' : ''}',
      );
    for (int i = 0; i < tracks.length; i++) {
      out.writeln('${i + 1}. ${tracks[i].titleAr} — ${tracks[i].artistAr}');
    }
    out.write('اتعملت بـ Sukoon UI');
    return out.toString();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV26Version,
    'titleAr': titleAr,
    'weekLabelAr': weekLabelAr,
    'tracks': tracks.map((t) => t.toJson()).toList(),
  };

  String encode() => jsonEncode(toJson());

  static SukoonWeeklySharePlaylist? fromJson(Map<String, Object?> json) {
    final Object? title = json['titleAr'];
    final Object? rows = json['tracks'];
    if (title is! String || rows is! List) return null;
    final List<SukoonShareTrack> tracks = <SukoonShareTrack>[];
    for (final Object? row in rows) {
      if (row is Map) {
        final SukoonShareTrack? t = SukoonShareTrack.fromJson(
          row.cast<String, Object?>(),
        );
        if (t != null) tracks.add(t);
      }
    }
    return SukoonWeeklySharePlaylist(
      titleAr: title,
      weekLabelAr: json['weekLabelAr'] is String
          ? json['weekLabelAr']! as String
          : 'الأسبوع ده',
      tracks: tracks,
    );
  }

  static SukoonWeeklySharePlaylist? decode(String encoded) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map) return fromJson(decoded.cast<String, Object?>());
    } on FormatException {
      return null;
    }
    return null;
  }
}

/// Glass playlist card with a share-text preview.
class SukoonWeeklySharePlaylistView extends StatelessWidget {
  const SukoonWeeklySharePlaylistView({
    super.key,
    required this.playlist,
    this.onShareText,
  });

  final SukoonWeeklySharePlaylist playlist;

  /// Receives [SukoonWeeklySharePlaylist.shareTextAr] when tapped.
  /// The widget never shares by itself.
  final void Function(String shareTextAr)? onShareText;

  @override
  Widget build(BuildContext context) {
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(
            playlist.titleAr,
            subAr:
                '${playlist.trackCount} أغنية · ${playlist.durationLabelAr}'
                '${playlist.dominantMoodAr != null ? ' · مزاج ${playlist.dominantMoodAr}' : ''} — مبنية من ذوقك ${playlist.weekLabelAr}.',
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < playlist.tracks.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 26,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _gold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${playlist.tracks[i].titleAr} — '
                      '${playlist.tracks[i].artistAr}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                  Text(
                    playlist.tracks[i].genreAr,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _muted,
                    ),
                  ),
                ],
              ),
            ),
          if (onShareText != null) ...<Widget>[
            const SizedBox(height: 6),
            _pill(
              'مشاركة كنص',
              selected: true,
              onTap: () => onShareText!(playlist.shareTextAr()),
            ),
          ],
        ],
      ),
    );
  }
}

// ===========================================================================
// 5) Multimodal ETA + parallel cooking timers
// ===========================================================================

/// Travel modes a multimodal route can chain.
enum SukoonTravelMode { walk, metro, ride }

extension SukoonTravelModeAr on SukoonTravelMode {
  String get labelAr => switch (this) {
    SukoonTravelMode.walk => 'مشي',
    SukoonTravelMode.metro => 'مترو',
    SukoonTravelMode.ride => 'سيارة',
  };

  IconData get icon => switch (this) {
    SukoonTravelMode.walk => Icons.directions_walk,
    SukoonTravelMode.metro => Icons.directions_subway,
    SukoonTravelMode.ride => Icons.directions_car,
  };

  /// Typical speed, km/h — used only to sanity-check leg minutes.
  double get typicalKmh => switch (this) {
    SukoonTravelMode.walk => 5,
    SukoonTravelMode.metro => 35,
    SukoonTravelMode.ride => 28,
  };
}

/// One leg of a multimodal route.
class SukoonEtaLeg {
  const SukoonEtaLeg({
    required this.mode,
    required this.minutes,
    this.distanceKm = 0,
    this.waitMinutes = 0,
    this.reliability = 0.9,
    this.labelAr,
  });

  final SukoonTravelMode mode;

  /// In-vehicle / on-foot minutes (excluding waiting).
  final double minutes;
  final double distanceKm;

  /// Waiting before this leg starts (platform, pickup…).
  final double waitMinutes;

  /// 0..1 — how predictable this leg is (host/feed supplied).
  final double reliability;

  /// Optional human label, e.g. «الخط الأول لحد التحرير».
  final String? labelAr;

  double get totalMinutes => minutes + waitMinutes;

  String get displayAr =>
      labelAr ??
      '${mode.labelAr} ${minutes.round()} دقيقة'
          '${distanceKm > 0 ? ' · ${distanceKm.toStringAsFixed(1)} كم' : ''}';
}

/// A walk + metro + ride style route with an honest ETA.
///
/// Total = legs + waits + [transferBufferMinutes] per mode change.
/// Confidence blends leg reliability (weighted by minutes) and is
/// dragged down by transfer risk: tight waits before a leg whose
/// predecessor is unreliable. No maps are consulted — the host
/// supplies legs; this class does the arithmetic and the Arabic.
class SukoonMultimodalEta {
  SukoonMultimodalEta({
    required List<SukoonEtaLeg> legs,
    this.departAt,
    this.transferBufferMinutes = 3,
    this.destinationAr = 'وجهتك',
  }) : legs = List<SukoonEtaLeg>.unmodifiable(legs);

  final List<SukoonEtaLeg> legs;
  final DateTime? departAt;
  final double transferBufferMinutes;
  final String destinationAr;

  bool get isEmpty => legs.isEmpty;

  /// Number of mode changes along the route.
  int get transferCount {
    int count = 0;
    for (int i = 1; i < legs.length; i++) {
      if (legs[i].mode != legs[i - 1].mode) count++;
    }
    return count;
  }

  double get legsMinutes => legs.fold<double>(0, (s, l) => s + l.totalMinutes);

  double get totalMinutes =>
      legsMinutes + transferCount * transferBufferMinutes;

  int get totalMinutesRounded => totalMinutes.round();

  double get totalDistanceKm =>
      legs.fold<double>(0, (s, l) => s + l.distanceKm);

  DateTime? get arrivalAt =>
      departAt?.add(Duration(minutes: totalMinutesRounded));

  String? get arrivalLabel => arrivalAt == null
      ? null
      : sukoonV26ClockLabel(arrivalAt!.hour * 60 + arrivalAt!.minute);

  /// 0..1 — risk that a transfer is missed. Each transfer scores
  /// by how tight the next leg's wait is against the previous leg's
  /// unreliability; the worst transfer dominates.
  double get transferRisk {
    double worst = 0;
    for (int i = 1; i < legs.length; i++) {
      if (legs[i].mode == legs[i - 1].mode) continue;
      final double slack = legs[i].waitMinutes + transferBufferMinutes;
      final double tightness = _clamp01(1 - slack / 10);
      final double risk =
          tightness * (1 - _clamp01(legs[i - 1].reliability)) * 2;
      worst = max(worst, _clamp01(risk));
    }
    return worst;
  }

  String get transferRiskLabelAr {
    if (transferCount == 0) return 'من غير تبديل';
    final double r = transferRisk;
    if (r < 0.15) return 'تبديل مريح';
    if (r < 0.4) return 'تبديل محتاج انتباه';
    return 'تبديل ضيّق — خطر يفوتك';
  }

  /// Index of the riskiest transfer's *incoming* leg, or null.
  int? get tightestTransferIndex {
    int? best;
    double worst = 0;
    for (int i = 1; i < legs.length; i++) {
      if (legs[i].mode == legs[i - 1].mode) continue;
      final double slack = legs[i].waitMinutes + transferBufferMinutes;
      final double risk =
          _clamp01(1 - slack / 10) *
          (1 - _clamp01(legs[i - 1].reliability)) *
          2;
      if (risk > worst) {
        worst = risk;
        best = i;
      }
    }
    return best;
  }

  /// 0..1 overall confidence in the ETA.
  double get confidence {
    if (legs.isEmpty) return 0;
    double weighted = 0;
    double total = 0;
    for (final SukoonEtaLeg leg in legs) {
      final double w = max(1, leg.totalMinutes);
      weighted += w * _clamp01(leg.reliability);
      total += w;
    }
    final double base = total == 0 ? 0 : weighted / total;
    return _clamp01(base - transferRisk * 0.35);
  }

  String get confidenceLabelAr {
    final double c = confidence;
    if (c >= 0.85) return 'ثقة عالية';
    if (c >= 0.65) return 'ثقة كويسة';
    if (c >= 0.45) return 'ثقة متوسطة — سيب هامش';
    return 'ثقة قليلة — اخرج بدري';
  }

  /// ± minutes the ETA could realistically slip.
  int get uncertaintyMinutes =>
      max(1, (totalMinutes * (1 - confidence) * 0.6).round());

  /// Route as a compact Arabic chain: «مشي ← مترو ← سيارة».
  String get chainLabelAr => legs.map((l) => l.mode.labelAr).join(' ← ');

  String summaryAr() {
    if (legs.isEmpty) return 'مفيش طريق محسوب لسه.';
    final StringBuffer out = StringBuffer(
      '$chainLabelAr: $totalMinutesRounded دقيقة لحد $destinationAr'
      '${arrivalLabel != null ? '، وصول حوالي $arrivalLabel' : ''} '
      '(±$uncertaintyMinutes دقيقة). $confidenceLabelAr، '
      '$transferRiskLabelAr.',
    );
    return out.toString();
  }

  /// Minutes saved vs [other] (positive = this route is faster).
  double minutesSavedVs(SukoonMultimodalEta other) =>
      other.totalMinutes - totalMinutes;

  /// Demo route (simulated numbers, labelled in the UI copy).
  static SukoonMultimodalEta sample(DateTime departAt) => SukoonMultimodalEta(
    departAt: departAt,
    destinationAr: 'وسط البلد',
    legs: const <SukoonEtaLeg>[
      SukoonEtaLeg(
        mode: SukoonTravelMode.walk,
        minutes: 6,
        distanceKm: 0.5,
        reliability: 0.98,
        labelAr: 'مشي لحد المحطة',
      ),
      SukoonEtaLeg(
        mode: SukoonTravelMode.metro,
        minutes: 18,
        distanceKm: 9,
        waitMinutes: 4,
        reliability: 0.92,
        labelAr: 'مترو الخط الأول',
      ),
      SukoonEtaLeg(
        mode: SukoonTravelMode.ride,
        minutes: 9,
        distanceKm: 3.2,
        waitMinutes: 3,
        reliability: 0.78,
        labelAr: 'سيارة لحد الباب',
      ),
    ],
  );
}

/// Black-island pill for a multimodal ETA.
class SukoonMultimodalEtaPill extends StatelessWidget {
  const SukoonMultimodalEtaPill({super.key, required this.eta});

  final SukoonMultimodalEta eta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: _island,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < eta.legs.length; i++) ...<Widget>[
            Icon(eta.legs[i].mode.icon, size: 16, color: _sage),
            if (i < eta.legs.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 3),
                child: Icon(Icons.arrow_back, size: 11, color: _gold),
              ),
          ],
          const SizedBox(width: 10),
          Text(
            '${eta.totalMinutesRounded} دقيقة'
            '${eta.arrivalLabel != null ? ' · وصول ${eta.arrivalLabel}' : ''}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _ivory,
            ),
          ),
          const SizedBox(width: 8),
          const SukoonV26Seed(size: 6),
        ],
      ),
    );
  }
}

/// Glass card: legs, total, confidence and transfer risk.
class SukoonMultimodalEtaCard extends StatelessWidget {
  const SukoonMultimodalEtaCard({super.key, required this.eta});

  final SukoonMultimodalEta eta;

  @override
  Widget build(BuildContext context) {
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle('الطريق لحد ${eta.destinationAr}', subAr: eta.summaryAr()),
          const SizedBox(height: 14),
          for (int i = 0; i < eta.legs.length; i++) ...<Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EBDA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD8D2BE)),
                  ),
                  child: Icon(eta.legs[i].mode.icon, size: 18, color: _deep),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        eta.legs[i].displayAr,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      if (eta.legs[i].waitMinutes > 0)
                        Text(
                          'انتظار ${eta.legs[i].waitMinutes.round()} دقيقة قبلها',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _muted,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  '${eta.legs[i].totalMinutes.round()} د',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _muted,
                  ),
                ),
              ],
            ),
            if (i < eta.legs.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 16),
                    Container(width: 2, height: 14, color: _sage),
                    const SizedBox(width: 12),
                    Text(
                      eta.legs[i + 1].mode != eta.legs[i].mode
                          ? 'تبديل (+${eta.transferBufferMinutes.round()} دقيقة هامش)'
                          : 'تكملة',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color:
                            eta.tightestTransferIndex == i + 1 &&
                                eta.transferRisk >= 0.4
                            ? _clay
                            : _muted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      eta.confidenceLabelAr,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: eta.confidence,
                        minHeight: 8,
                        backgroundColor: const Color(0xFFE7E1CC),
                        valueColor: const AlwaysStoppedAnimation<Color>(_deep),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              _pill(eta.transferRiskLabelAr, selected: eta.transferRisk >= 0.4),
            ],
          ),
        ],
      ),
    );
  }
}

/// One dish/component timer in [SukoonParallelCooking].
class SukoonCookingTimer {
  const SukoonCookingTimer({
    required this.id,
    required this.labelAr,
    required this.duration,
    this.startedAt,
    this.temperatureC,
  });

  final String id;
  final String labelAr;
  final Duration duration;

  /// Null = not started yet (planned only).
  final DateTime? startedAt;
  final int? temperatureC;

  bool get isStarted => startedAt != null;

  DateTime? get finishesAt => startedAt?.add(duration);

  Duration remainingAt(DateTime now) {
    final DateTime? end = finishesAt;
    if (end == null) return duration;
    final Duration left = end.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  bool isDoneAt(DateTime now) =>
      startedAt != null && !now.isBefore(finishesAt!);

  /// 0..1 elapsed share (0 when unstarted, 1 when done).
  double progressAt(DateTime now) {
    if (startedAt == null || duration.inMicroseconds <= 0) return 0;
    final double elapsed =
        now.difference(startedAt!).inMicroseconds / duration.inMicroseconds;
    return _clamp01(elapsed);
  }

  SukoonCookingTimer copyWith({DateTime? startedAt, bool clearStart = false}) =>
      SukoonCookingTimer(
        id: id,
        labelAr: labelAr,
        duration: duration,
        startedAt: clearStart ? null : (startedAt ?? this.startedAt),
        temperatureC: temperatureC,
      );

  String remainingLabelAr(DateTime now) {
    if (!isStarted) return 'لسه ما بدأش · ${duration.inMinutes} دقيقة';
    if (isDoneAt(now)) return 'خلص! طلّعه دلوقتي';
    final Duration left = remainingAt(now);
    if (left.inMinutes >= 1) return 'فاضل ${left.inMinutes} دقيقة';
    return 'فاضل ${left.inSeconds} ثانية';
  }
}

/// One step of a staggered start plan.
class SukoonCookingStartStep {
  const SukoonCookingStartStep({
    required this.timer,
    required this.startAt,
    required this.finishAt,
  });

  final SukoonCookingTimer timer;
  final DateTime startAt;
  final DateTime finishAt;

  String get labelAr =>
      '${sukoonV26ClockLabel(startAt.hour * 60 + startAt.minute)} — '
      'ابدأ ${timer.labelAr} (${timer.duration.inMinutes} دقيقة'
      '${timer.temperatureC != null ? ' على ${timer.temperatureC}°' : ''})';
}

/// Several cooking timers running in parallel, plus a staggered
/// start plan computed backwards from the serving time so every
/// dish lands hot at the same moment.
class SukoonParallelCooking {
  SukoonParallelCooking({
    List<SukoonCookingTimer> timers = const <SukoonCookingTimer>[],
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _timers = List<SukoonCookingTimer>.of(timers);

  final DateTime Function() _clock;
  final List<SukoonCookingTimer> _timers;

  List<SukoonCookingTimer> get timers =>
      List<SukoonCookingTimer>.unmodifiable(_timers);
  int get timerCount => _timers.length;

  SukoonCookingTimer? timerById(String id) {
    for (final SukoonCookingTimer t in _timers) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Adds a timer; false on duplicate id.
  bool addTimer(SukoonCookingTimer timer) {
    if (timerById(timer.id) != null) return false;
    _timers.add(timer);
    return true;
  }

  bool removeTimer(String id) {
    final int before = _timers.length;
    _timers.removeWhere((t) => t.id == id);
    return _timers.length != before;
  }

  bool start(String id, {DateTime? at}) {
    final int i = _timers.indexWhere((t) => t.id == id);
    if (i < 0) return false;
    _timers[i] = _timers[i].copyWith(startedAt: at ?? _clock());
    return true;
  }

  bool reset(String id) {
    final int i = _timers.indexWhere((t) => t.id == id);
    if (i < 0) return false;
    _timers[i] = _timers[i].copyWith(clearStart: true);
    return true;
  }

  void startAll({DateTime? at}) {
    final DateTime when = at ?? _clock();
    for (int i = 0; i < _timers.length; i++) {
      _timers[i] = _timers[i].copyWith(startedAt: when);
    }
  }

  /// Started timers in finishing order (done ones first).
  List<SukoonCookingTimer> finishingOrder({DateTime? now}) {
    final List<SukoonCookingTimer> started = _timers
        .where((t) => t.isStarted)
        .toList();
    started.sort((a, b) => a.finishesAt!.compareTo(b.finishesAt!));
    return started;
  }

  /// The next timer to finish (including one that just finished).
  SukoonCookingTimer? nextFinishing({DateTime? now}) {
    final List<SukoonCookingTimer> order = finishingOrder(now: now);
    return order.isEmpty ? null : order.first;
  }

  List<SukoonCookingTimer> doneAt(DateTime now) =>
      _timers.where((t) => t.isDoneAt(now)).toList();

  bool get allDone {
    final DateTime now = _clock();
    return _timers.isNotEmpty && _timers.every((t) => t.isDoneAt(now));
  }

  /// When the last started timer finishes, or null if none started.
  DateTime? get lastFinishAt {
    final List<SukoonCookingTimer> order = finishingOrder();
    return order.isEmpty ? null : order.last.finishesAt;
  }

  /// Staggered plan backwards from [serveAt]: longest dish starts
  /// first, everything finishes at [serveAt]. Steps are returned in
  /// start order. [restMinutes] adds a resting buffer per dish.
  List<SukoonCookingStartStep> staggeredPlan(
    DateTime serveAt, {
    int restMinutes = 0,
  }) {
    final List<SukoonCookingStartStep> steps = <SukoonCookingStartStep>[
      for (final SukoonCookingTimer t in _timers)
        SukoonCookingStartStep(
          timer: t,
          startAt: serveAt.subtract(
            t.duration + Duration(minutes: restMinutes),
          ),
          finishAt: serveAt.subtract(Duration(minutes: restMinutes)),
        ),
    ];
    steps.sort((a, b) => a.startAt.compareTo(b.startAt));
    return List<SukoonCookingStartStep>.unmodifiable(steps);
  }

  /// Total span from first start to serving, for the plan above.
  Duration planSpan({int restMinutes = 0}) {
    if (_timers.isEmpty) return Duration.zero;
    final Duration longest = _timers
        .map((t) => t.duration)
        .reduce((a, b) => a > b ? a : b);
    return longest + Duration(minutes: restMinutes);
  }

  String summaryAr({DateTime? now, DateTime? serveAt}) {
    final DateTime n = now ?? _clock();
    if (_timers.isEmpty) return 'مفيش مؤقتات طبخ لسه — ضيف أول طبق.';
    final List<SukoonCookingTimer> done = doneAt(n);
    if (done.length == _timers.length && done.isNotEmpty) {
      return 'كله خلص — بالهنا والشفا!';
    }
    final SukoonCookingTimer? next = nextFinishing(now: n);
    if (next == null) {
      final String base = '${_timers.length} أطباق جاهزة للبدء';
      if (serveAt == null) return '$base.';
      final List<SukoonCookingStartStep> steps = staggeredPlan(serveAt);
      return '$base. عشان يتقدموا '
          '${sukoonV26ClockLabel(serveAt.hour * 60 + serveAt.minute)} '
          'ابدأ ${steps.first.timer.labelAr} '
          '${sukoonV26ClockLabel(steps.first.startAt.hour * 60 + steps.first.startAt.minute)}.';
    }
    return 'الجاي يخلص: ${next.labelAr} — ${next.remainingLabelAr(n)}'
        '${done.isNotEmpty ? ' · خلص ${done.length} من ${_timers.length}' : ''}.';
  }

  /// Demo set (simulated dishes for showcase screens).
  static SukoonParallelCooking sample({DateTime? startedAt}) {
    final DateTime start = startedAt ?? DateTime.now();
    return SukoonParallelCooking(
      timers: <SukoonCookingTimer>[
        SukoonCookingTimer(
          id: 'chicken',
          labelAr: 'فراخ في الفرن',
          duration: const Duration(minutes: 45),
          startedAt: start.subtract(const Duration(minutes: 30)),
          temperatureC: 200,
        ),
        SukoonCookingTimer(
          id: 'rice',
          labelAr: 'رز بالشعيرية',
          duration: const Duration(minutes: 20),
          startedAt: start.subtract(const Duration(minutes: 12)),
        ),
        SukoonCookingTimer(
          id: 'salad',
          labelAr: 'سلطة بلدي',
          duration: const Duration(minutes: 10),
        ),
      ],
    );
  }
}

/// Glass card: every timer with progress, next-finishing highlighted,
/// and (when [serveAt] is given) the staggered start plan.
class SukoonParallelCookingView extends StatelessWidget {
  const SukoonParallelCookingView({
    super.key,
    required this.cooking,
    this.now,
    this.serveAt,
    this.onStartTimer,
  });

  final SukoonParallelCooking cooking;
  final DateTime? now;
  final DateTime? serveAt;
  final void Function(String timerId)? onStartTimer;

  @override
  Widget build(BuildContext context) {
    final DateTime n = now ?? DateTime.now();
    final SukoonCookingTimer? next = cooking.nextFinishing(now: n);
    final List<SukoonCookingTimer> ordered = <SukoonCookingTimer>[
      ...cooking.finishingOrder(now: n),
      ...cooking.timers.where((t) => !t.isStarted),
    ];
    return SukoonV26GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _cardTitle(
            'طبخ متوازي',
            subAr: cooking.summaryAr(now: n, serveAt: serveAt),
          ),
          const SizedBox(height: 14),
          for (final SukoonCookingTimer t in ordered)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        t.isDoneAt(n)
                            ? Icons.check_circle
                            : Icons.timer_outlined,
                        size: 18,
                        color: t.isDoneAt(n)
                            ? _deep
                            : t.id == next?.id
                            ? _gold
                            : _sage,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${t.labelAr}'
                          '${t.temperatureC != null ? ' · ${t.temperatureC}°' : ''}'
                          '${t.id == next?.id && !t.isDoneAt(n) ? ' · الجاي يخلص' : ''}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: t.id == next?.id
                                ? FontWeight.w800
                                : FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                      Text(
                        t.remainingLabelAr(n),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _muted,
                        ),
                      ),
                      if (!t.isStarted && onStartTimer != null) ...<Widget>[
                        const SizedBox(width: 8),
                        _pill('ابدأ', onTap: () => onStartTimer!(t.id)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: t.progressAt(n),
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE7E1CC),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        t.isDoneAt(n) ? _deep : _sage,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (serveAt != null) ...<Widget>[
            const SizedBox(height: 4),
            Text(
              'خطة البدء المتدرجة — التقديم '
              '${sukoonV26ClockLabel(serveAt!.hour * 60 + serveAt!.minute)}',
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            for (final SukoonCookingStartStep step in cooking.staggeredPlan(
              serveAt!,
            ))
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  step.labelAr,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _muted,
                    height: 1.45,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
