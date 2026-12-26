// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v25 (part A) — explainable delivery, correction learning,
/// evening→morning continuity, and private conversation replies.
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// **no glow anywhere**, Arabic RTL first, library-first (the demo is
/// only a catalog). Four systems built on the v24 APIs
/// ([SukoonDeliveryPredictor], [SukoonEveningSummary],
/// [SukoonUnlockReadSession], [SukoonQuickReplyLearner]):
///
///  * [SukoonDeliveryExplanation] + [SukoonDeliveryExplainCard] — a
///    visual, honest explanation of a delivery decision: factor bars
///    (hour-fit / channel / urgency / quiet / expiry / your
///    corrections), a 24-hour timeline with the best window lit in
///    gold, and plain-Arabic «ليه؟» lines. The builder is pure: it
///    reads the predictor and the already-made decision and changes
///    nothing.
///  * [SukoonDeliveryCorrectionLearner] — when you override a decision
///    (deliver now / defer / digest) it learns, per channel and
///    hour-bucket, with decay, and transparently biases future
///    decisions. The correction weight is exposed in every
///    explanation. **Urgent is never deferred**, whatever it learned.
///  * [SukoonNightContinuity] + [SukoonSleepLive] — the evening
///    summary carries through wind-down and sleep (a live-activity
///    state for the island: gentle-alarm countdown, wake window,
///    tomorrow's first item) into a morning unlock-and-read queue
///    seeded from the evening's leftovers.
///  * [SukoonConversationReplyEngine] + [SukoonReplyTemplateStore] —
///    conversation-context replies from **local, private templates
///    only**: Arabic keyword classification on-device, user-editable
///    templates with per-contact overrides and `{name}`/`{time}`
///    placeholders. No network, no model call, templates never leave
///    the device — this file contains no networking code at all.
///
/// Honesty: nothing here posts a notification, sets an alarm, speaks,
/// or sends a reply. Your app applies decisions to its real
/// notification plumbing, wires the alarm/TTS adapters, and sends the
/// chosen reply. Classification is keyword rules, not understanding;
/// it will miss sarcasm and dialect it has no keywords for.
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../material.dart';

import '../glass/sukoon_glass_tokens.dart';
import '../v24/sukoon_delivery_evening_v24.dart';

// ---------------------------------------------------------------------------
// Shared plumbing
// ---------------------------------------------------------------------------

/// Cream ink on dark glass / black island.
const Color _cream = Color(0xFFF2F0E6);

/// Muted cream for secondary text on dark glass.
const Color _creamMuted = Color(0xB8F2F0E6);

/// Deep-green frosted panel gradient (calm, matte, no glow).
const LinearGradient _panelGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: <Color>[Color(0xFF1C4636), Color(0xFF10281F)],
);

double _clamp01(double v) => v.clamp(0, 1).toDouble();

String _arabicHour(int hour) {
  final int h = hour % 24;
  if (h == 0) return '12 منتصف الليل';
  if (h == 12) return '12 ظهرًا';
  if (h < 12) return '$h صباحًا';
  return '${h - 12} مساءً';
}

String _arabicClock(DateTime t) {
  final int h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final String minute = t.minute.toString().padLeft(2, '0');
  final String suffix = t.hour == 0
      ? 'منتصف الليل'
      : (t.hour < 12 ? 'صباحًا' : 'مساءً');
  return '$h12:$minute $suffix';
}

/// `ساعتين و15 دقيقة` / `40 دقيقة` / `دلوقتي`.
String _durationArabic(Duration d) {
  if (d <= Duration.zero) return 'دلوقتي';
  final int hours = d.inHours;
  final int minutes = d.inMinutes % 60;
  final String hourPart = switch (hours) {
    0 => '',
    1 => 'ساعة',
    2 => 'ساعتين',
    _ => '$hours ساعات',
  };
  final String minutePart = minutes == 0 ? '' : '$minutes دقيقة';
  if (hourPart.isEmpty) return minutePart;
  if (minutePart.isEmpty) return hourPart;
  return '$hourPart و$minutePart';
}

String _percentArabic(double v) => '${(_clamp01(v) * 100).round()}٪';

/// Frosted-glass shell, petal corners, hairline edge, quiet shadow.
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final BorderRadius petal = sukoonGlassPetalRadius(
      28,
      Directionality.of(context),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: _panelGradient,
        borderRadius: petal,
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: petal,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: petal,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 0.8,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Black island shell.
class _IslandShell extends StatelessWidget {
  const _IslandShell({required this.child, this.radius = 32});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SukoonGlassSeed(size: 8, color: SukoonGlassColors.goldSoft),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _cream,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, this.icon, this.highlighted = false});

  final String label;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted
            ? SukoonGlassColors.gold.withValues(alpha: 0.30)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: highlighted
              ? SukoonGlassColors.goldSoft
              : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, color: SukoonGlassColors.goldSoft, size: 15),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: _cream,
              fontSize: 12.5,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Visual explanation of a delivery decision
// ---------------------------------------------------------------------------

/// One factor behind a delivery decision.
enum SukoonDeliveryFactorKindV25 {
  /// How well this hour matches your open habits.
  hourFit,

  /// How strong / trusted this channel's habit evidence is.
  channel,

  /// How urgent the notification itself is.
  urgency,

  /// Quiet hours.
  quiet,

  /// How soon the notification expires.
  expiry,

  /// What your own past corrections taught (see
  /// [SukoonDeliveryCorrectionLearner]). Weight is 0 until you have
  /// corrected this channel at this time of day.
  correction;

  String get labelArabic => switch (this) {
    SukoonDeliveryFactorKindV25.hourFit => 'ملاءمة الوقت',
    SukoonDeliveryFactorKindV25.channel => 'عادة القناة',
    SukoonDeliveryFactorKindV25.urgency => 'الأهمية',
    SukoonDeliveryFactorKindV25.quiet => 'أوقات الهدوء',
    SukoonDeliveryFactorKindV25.expiry => 'قرب الانتهاء',
    SukoonDeliveryFactorKindV25.correction => 'تصحيحاتك',
  };

  IconData get icon => switch (this) {
    SukoonDeliveryFactorKindV25.hourFit => Icons.schedule_outlined,
    SukoonDeliveryFactorKindV25.channel => Icons.tune_outlined,
    SukoonDeliveryFactorKindV25.urgency => Icons.priority_high,
    SukoonDeliveryFactorKindV25.quiet => Icons.nightlight_outlined,
    SukoonDeliveryFactorKindV25.expiry => Icons.hourglass_bottom_outlined,
    SukoonDeliveryFactorKindV25.correction => Icons.how_to_reg_outlined,
  };
}

/// A single explained factor: how much it counted ([weight], the
/// factors' weights sum to 1) and which way it pushed ([score]:
/// 1 = strongly «وصّل دلوقتي», 0 = strongly «استنى», 0.5 = neutral).
@immutable
class SukoonDeliveryFactorV25 {
  const SukoonDeliveryFactorV25({
    required this.kind,
    required this.weight,
    required this.score,
    required this.reasonArabic,
  });

  final SukoonDeliveryFactorKindV25 kind;

  /// Share of the decision, 0–1. All factors sum to 1.
  final double weight;

  /// Direction of the push, 0–1 (1 = deliver now, 0 = wait).
  final double score;

  /// Plain-Arabic line for this factor.
  final String reasonArabic;

  String get labelArabic => kind.labelArabic;

  /// `weight × score` — this factor's contribution to the
  /// deliver-now score.
  double get contribution => weight * score;

  /// Whether this factor pushed toward delivering now.
  bool get pushesNow => score > 0.55;

  /// Whether this factor pushed toward waiting.
  bool get pushesWait => score < 0.45;

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'weight': weight,
    'score': score,
    'reasonArabic': reasonArabic,
  };
}

/// A full, visual explanation of one delivery decision.
///
/// Build it with [SukoonDeliveryExplanation.build] from the predictor
/// and the decision it already made — pure, no side effects, nothing
/// is re-decided. [SukoonDeliveryExplanation.fromPredictor] is the
/// convenience form that asks the predictor for the decision first.
@immutable
class SukoonDeliveryExplanation {
  const SukoonDeliveryExplanation({
    required this.notification,
    required this.decision,
    required this.decidedAt,
    required this.factors,
    required this.reasonLinesArabic,
    required this.confidence,
    required this.correctionWeight,
    required this.hourScores,
  });

  final SukoonIncomingNotificationV24 notification;
  final SukoonDeliveryDecisionV24 decision;
  final DateTime decidedAt;

  /// Factor bars, in display order. Weights sum to 1 (± rounding).
  final List<SukoonDeliveryFactorV25> factors;

  /// «ليه؟» lines, most important first, ready to show.
  final List<String> reasonLinesArabic;

  /// 0–1, how sure the explanation is (evidence + agreement).
  final double confidence;

  /// Your learned correction bias for this channel/hour-bucket,
  /// −1 (you keep deferring) … +1 (you keep delivering now).
  /// 0 = nothing learned / not applied. Always exposed, never hidden.
  final double correctionWeight;

  /// Normalised open-habit strength per hour of day (24 values, 0–1),
  /// for the day timeline. All-zero while still learning.
  final List<double> hourScores;

  SukoonDeliveryWindowV24 get bestWindow => decision.window;

  /// Hours inside the best window, for highlighting the timeline.
  Set<int> get bestWindowHours => <int>{
    for (int h = 0; h < 24; h++)
      if (bestWindow.containsHour(h)) h,
  };

  /// Weighted deliver-now score, 0–1: `Σ weight × score`.
  double get deliverScore => _clamp01(
    factors.fold(
      0,
      (double a, SukoonDeliveryFactorV25 f) => a + f.contribution,
    ),
  );

  /// The factor that counted most (largest weight).
  SukoonDeliveryFactorV25 get dominantFactor => factors.reduce(
    (SukoonDeliveryFactorV25 a, SukoonDeliveryFactorV25 b) =>
        a.weight >= b.weight ? a : b,
  );

  SukoonDeliveryFactorV25 factorOf(SukoonDeliveryFactorKindV25 kind) =>
      factors.firstWhere((SukoonDeliveryFactorV25 f) => f.kind == kind);

  /// `يصل الآن · ثقة 82٪` style headline.
  String get headlineArabic =>
      '${decision.actionLabelArabic} · ثقة ${_percentArabic(confidence)}';

  /// Pure builder from a predictor + an already-made [decision].
  ///
  /// [correctionWeight] is the learner's bias for this
  /// channel/hour-bucket (−1…1); pass it so the explanation can show
  /// exactly how much your corrections counted.
  factory SukoonDeliveryExplanation.build({
    required SukoonDeliveryPredictor predictor,
    required SukoonIncomingNotificationV24 notification,
    required SukoonDeliveryDecisionV24 decision,
    DateTime? now,
    double correctionWeight = 0,
  }) {
    final DateTime t = now ?? decision.deliverAt;
    final SukoonDeliveryWindowV24 window = decision.window;
    final List<double> bins = predictor.histogramFor(
      appId: notification.appId,
      channelId: notification.channelId,
      at: t,
    );
    final double total = bins.fold(0, (double a, double b) => a + b);
    final double maxBin = bins.fold(0, math.max);
    final List<double> hourScores = List<double>.unmodifiable(<double>[
      for (final double b in bins) maxBin <= 0 ? 0 : _clamp01(b / maxBin),
    ]);
    final bool insideWindow = window.containsHour(t.hour);
    final bool inQuiet = predictor.quietHours.contains(t);
    final bool urgent = notification.urgency == SukoonDeliveryUrgencyV24.urgent;
    final double bias = correctionWeight.clamp(-1, 1).toDouble();

    // -- scores (1 = deliver now, 0 = wait, 0.5 = neutral) ----------
    final double hourScore;
    final String hourReason;
    if (total < 3 || maxBin <= 0) {
      hourScore = insideWindow ? 0.6 : 0.5;
      hourReason = 'لسه بنتعلم أوقات فتحك، فالوقت الحالي مش حكم نهائي.';
    } else {
      final double ratio = _clamp01(bins[t.hour] / maxBin);
      hourScore = _clamp01(
        math.max(0.15 + 0.85 * ratio, insideWindow ? 0.78 : 0),
      );
      hourReason = insideWindow
          ? 'دلوقتي (${_arabicHour(t.hour)}) جوه أنسب وقت لفتح إشعارات القناة دي (${window.labelArabic}).'
          : 'غالبًا بتفتح القناة دي ${window.labelArabic}، ودلوقتي (${_arabicHour(t.hour)}) بره الوقت ده.';
    }

    final double channelScore = window.isColdStart
        ? 0.5
        : _clamp01(
            insideWindow
                ? 0.5 + 0.5 * window.confidence
                : 0.5 - 0.5 * window.confidence,
          );
    final String channelReason = window.isColdStart
        ? 'القناة دي لسه جديدة علينا، فمش هنبني قرار على تخمين.'
        : 'عادات فتحك للقناة دي واضحة بثقة ${_percentArabic(window.confidence)}، '
              'وأنسب وقتها ${window.labelArabic}.';

    final (
      double urgencyScore,
      String urgencyReason,
    ) = switch (notification.urgency) {
      SukoonDeliveryUrgencyV24.urgent => (
        1.0,
        'إشعار عاجل — والعاجل لا يُؤجَّل أبدًا مهما كانت باقي العوامل.',
      ),
      SukoonDeliveryUrgencyV24.high => (
        0.82,
        'إشعار مهم، فالتأجيل لازم يكون له سبب قوي.',
      ),
      SukoonDeliveryUrgencyV24.normal => (
        0.45,
        'أهمية عادية: ممكن يستنى شوية لو الوقت أنسب بعدين.',
      ),
      SukoonDeliveryUrgencyV24.low => (
        0.15,
        'مش مستعجل خالص، فالأهدى إنه يستنى أو يدخل الملخص.',
      ),
    };

    final double quietScore = urgent ? 1 : (inQuiet ? 0 : 0.65);
    final String quietReason = urgent
        ? 'أوقات الهدوء (${predictor.quietHours.labelArabic}) لا تنطبق على العاجل.'
        : inQuiet
        ? 'إحنا في أوقات الهدوء (${predictor.quietHours.labelArabic})، فالإزعاج دلوقتي له تمن.'
        : 'بره أوقات الهدوء (${predictor.quietHours.labelArabic})، فمفيش مانع من التوصيل.';

    final DateTime? expiry = notification.expiresAt;
    final (double expiryScore, String expiryReason) = expiry == null
        ? (0.5, 'الإشعار مالوش وقت انتهاء، فالتأجيل مش هيضيّع فايدته.')
        : expiry.difference(t) <= const Duration(minutes: 45)
        ? (
            1.0,
            'هينتهي قريب (${_arabicClock(expiry)})، فأي تأجيل هيضيّع فايدته.',
          )
        : expiry.difference(t) <= const Duration(hours: 4)
        ? (0.75, 'هينتهي ${_arabicClock(expiry)}، فالتأجيل الطويل خطر.')
        : (
            0.55,
            'انتهاؤه بعيد (${_arabicClock(expiry)})، ففيه مساحة للانتظار.',
          );

    final double correctionScore = _clamp01((bias + 1) / 2);
    final String correctionReason = bias == 0
        ? 'لسه ما صحّحتش قرارات القناة دي في الوقت ده، فتصحيحاتك مش مؤثرة هنا.'
        : bias > 0
        ? 'تصحيحاتك قبل كده طلبت توصيل إشعارات القناة دي فورًا في الوقت ده، فده بيزق القرار ناحية «دلوقتي» بقوة ${_percentArabic(bias.abs())}.'
        : 'تصحيحاتك قبل كده طلبت تأجيل إشعارات القناة دي في الوقت ده، فده بيزق القرار ناحية «استنى» بقوة ${_percentArabic(bias.abs())}.';

    // -- weights (normalised to sum to 1) ----------------------------
    // Correction weight grows with |bias|, capped at a quarter of the
    // decision, and the base factors shrink proportionally.
    final double correctionW = bias == 0
        ? 0
        : math.min(0.25, 0.08 + 0.17 * bias.abs());
    final double rest = 1 - correctionW;
    final List<SukoonDeliveryFactorV25> factors =
        List<SukoonDeliveryFactorV25>.unmodifiable(<SukoonDeliveryFactorV25>[
          SukoonDeliveryFactorV25(
            kind: SukoonDeliveryFactorKindV25.hourFit,
            weight: 0.30 * rest,
            score: hourScore,
            reasonArabic: hourReason,
          ),
          SukoonDeliveryFactorV25(
            kind: SukoonDeliveryFactorKindV25.channel,
            weight: 0.20 * rest,
            score: channelScore,
            reasonArabic: channelReason,
          ),
          SukoonDeliveryFactorV25(
            kind: SukoonDeliveryFactorKindV25.urgency,
            weight: 0.25 * rest,
            score: urgencyScore,
            reasonArabic: urgencyReason,
          ),
          SukoonDeliveryFactorV25(
            kind: SukoonDeliveryFactorKindV25.quiet,
            weight: 0.15 * rest,
            score: quietScore,
            reasonArabic: quietReason,
          ),
          SukoonDeliveryFactorV25(
            kind: SukoonDeliveryFactorKindV25.expiry,
            weight: 0.10 * rest,
            score: expiryScore,
            reasonArabic: expiryReason,
          ),
          SukoonDeliveryFactorV25(
            kind: SukoonDeliveryFactorKindV25.correction,
            weight: correctionW,
            score: correctionScore,
            reasonArabic: correctionReason,
          ),
        ]);

    final double deliver = _clamp01(
      factors.fold(
        0,
        (double a, SukoonDeliveryFactorV25 f) => a + f.contribution,
      ),
    );
    final double confidence = urgent
        ? 0.97
        : _clamp01(
            0.25 + 0.6 * window.confidence + 0.15 * (deliver - 0.5).abs() * 2,
          );

    // «ليه؟» lines: the decision's own reason, then the strongest
    // pushes in the direction the decision actually took.
    final bool decidedNow =
        decision.action == SukoonDeliveryActionV24.deliverNow;
    final List<SukoonDeliveryFactorV25> sorted =
        List<SukoonDeliveryFactorV25>.of(factors)..sort(
          (SukoonDeliveryFactorV25 a, SukoonDeliveryFactorV25 b) =>
              (b.weight * (b.score - 0.5).abs()).compareTo(
                a.weight * (a.score - 0.5).abs(),
              ),
        );
    final List<String> lines = <String>[decision.reasonArabic];
    for (final SukoonDeliveryFactorV25 f in sorted) {
      if (lines.length >= 4) break;
      final bool agrees = decidedNow ? f.pushesNow : f.pushesWait;
      if (agrees && !lines.contains(f.reasonArabic)) lines.add(f.reasonArabic);
    }
    if (bias != 0 && !lines.contains(correctionReason)) {
      lines.add(correctionReason);
    }

    return SukoonDeliveryExplanation(
      notification: notification,
      decision: decision,
      decidedAt: t,
      factors: factors,
      reasonLinesArabic: List<String>.unmodifiable(lines),
      confidence: confidence,
      correctionWeight: bias,
      hourScores: hourScores,
    );
  }

  /// Convenience: ask [predictor] for the decision, then explain it.
  factory SukoonDeliveryExplanation.fromPredictor({
    required SukoonDeliveryPredictor predictor,
    required SukoonIncomingNotificationV24 notification,
    DateTime? now,
    double correctionWeight = 0,
  }) {
    return SukoonDeliveryExplanation.build(
      predictor: predictor,
      notification: notification,
      decision: predictor.decideDelivery(notification, now: now),
      now: now,
      correctionWeight: correctionWeight,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'action': decision.action.name,
    'deliverAt': decision.deliverAt.toIso8601String(),
    'decidedAt': decidedAt.toIso8601String(),
    'confidence': confidence,
    'correctionWeight': correctionWeight,
    'deliverScore': deliverScore,
    'factors': factors.map((SukoonDeliveryFactorV25 f) => f.toJson()).toList(),
    'reasonLinesArabic': reasonLinesArabic,
  };
}

/// The explanation as a calm frosted-glass card: decision headline,
/// factor bars, a 24-hour timeline with the best window in gold and
/// «دلوقتي» marked, and the «ليه؟» lines. Self-contained colours;
/// renders standalone in a catalog/golden.
class SukoonDeliveryExplainCard extends StatelessWidget {
  const SukoonDeliveryExplainCard({
    super.key,
    required this.explanation,
    this.onDeliverNowTap,
    this.onDeferTap,
    this.onDigestTap,
  });

  final SukoonDeliveryExplanation explanation;

  /// Optional override actions — wire them to
  /// [SukoonDeliveryCorrectionLearner.recordOverride] so the card
  /// teaches the learner. Buttons render only when supplied.
  final VoidCallback? onDeliverNowTap;
  final VoidCallback? onDeferTap;
  final VoidCallback? onDigestTap;

  @override
  Widget build(BuildContext context) {
    final SukoonDeliveryExplanation e = explanation;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _GlassPanel(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(
                  Icons.insights_outlined,
                  color: SukoonGlassColors.goldSoft,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        e.notification.title.isEmpty
                            ? 'ليه القرار ده؟'
                            : '«${e.notification.title}» — ليه القرار ده؟',
                        style: const TextStyle(
                          color: _cream,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          height: 1.3,
                        ),
                      ),
                      Text(
                        'أنسب وقت: ${e.bestWindow.labelArabic} · '
                        'درجة التوصيل الفوري ${_percentArabic(e.deliverScore)}',
                        style: const TextStyle(
                          color: _creamMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                _Chip(label: e.headlineArabic, highlighted: true),
              ],
            ),
            const SizedBox(height: 16),
            const _SectionTitle('العوامل اللي أثّرت'),
            const SizedBox(height: 10),
            for (final SukoonDeliveryFactorV25 f in e.factors)
              _FactorBar(factor: f),
            const SizedBox(height: 16),
            const _SectionTitle('يومك على مدار الساعة'),
            const SizedBox(height: 4),
            const Text(
              'الذهبي هو أنسب وقت للتوصيل، والعلامة الفاتحة هي دلوقتي.',
              style: TextStyle(color: _creamMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            _DayTimeline(explanation: e),
            const SizedBox(height: 16),
            const _SectionTitle('ليه؟'),
            const SizedBox(height: 8),
            for (final String line in e.reasonLinesArabic)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: SukoonGlassSeed(
                        size: 6,
                        color: SukoonGlassColors.goldSoft,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        line,
                        style: const TextStyle(
                          color: _cream,
                          fontSize: 13.5,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (onDeliverNowTap != null ||
                onDeferTap != null ||
                onDigestTap != null) ...<Widget>[
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (onDeliverNowTap != null)
                    _OverrideButton(
                      label: 'وصّله دلوقتي',
                      onTap: onDeliverNowTap!,
                    ),
                  if (onDeferTap != null)
                    _OverrideButton(label: 'أجّله', onTap: onDeferTap!),
                  if (onDigestTap != null)
                    _OverrideButton(
                      label: 'حطّه في الملخص',
                      onTap: onDigestTap!,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'تصحيحك هنا بيعلّم سكون تفضيلك للقناة دي في الوقت ده، '
                'وهيظهر أثره في الشرح الجاي.',
                style: TextStyle(color: _creamMuted, fontSize: 12, height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FactorBar extends StatelessWidget {
  const _FactorBar({required this.factor});

  final SukoonDeliveryFactorV25 factor;

  @override
  Widget build(BuildContext context) {
    final Color barColor = factor.pushesNow
        ? SukoonGlassColors.goldSoft
        : factor.pushesWait
        ? SukoonGlassColors.sageSoft
        : Colors.white.withValues(alpha: 0.45);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Icon(factor.kind.icon, color: SukoonGlassColors.sageSoft, size: 17),
          const SizedBox(width: 8),
          SizedBox(
            width: 96,
            child: Text(
              factor.labelArabic,
              style: const TextStyle(
                color: _cream,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 7,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: _clamp01(factor.score),
                child: Container(
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 74,
            child: Text(
              'وزن ${_percentArabic(factor.weight)}',
              style: const TextStyle(color: _creamMuted, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayTimeline extends StatelessWidget {
  const _DayTimeline({required this.explanation});

  final SukoonDeliveryExplanation explanation;

  @override
  Widget build(BuildContext context) {
    final Set<int> best = explanation.bestWindowHours;
    final int nowHour = explanation.decidedAt.hour;
    return Column(
      children: <Widget>[
        SizedBox(
          height: 40,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              for (int h = 0; h < 24; h++) ...<Widget>[
                Expanded(
                  child: Container(
                    height: 6 + 30 * _clamp01(explanation.hourScores[h]),
                    decoration: BoxDecoration(
                      color: best.contains(h)
                          ? SukoonGlassColors.goldSoft
                          : h == nowHour
                          ? _cream
                          : Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(3),
                      border: h == nowHour && best.contains(h)
                          ? Border.all(color: _cream, width: 1.4)
                          : null,
                    ),
                  ),
                ),
                if (h < 23) const SizedBox(width: 2),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              '12 بالليل',
              style: TextStyle(color: _creamMuted, fontSize: 10.5),
            ),
            Text(
              '6 صباحًا',
              style: TextStyle(color: _creamMuted, fontSize: 10.5),
            ),
            Text(
              '12 ظهرًا',
              style: TextStyle(color: _creamMuted, fontSize: 10.5),
            ),
            Text(
              '6 مساءً',
              style: TextStyle(color: _creamMuted, fontSize: 10.5),
            ),
            Text(
              '11 مساءً',
              style: TextStyle(color: _creamMuted, fontSize: 10.5),
            ),
          ],
        ),
      ],
    );
  }
}

class _OverrideButton extends StatelessWidget {
  const _OverrideButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: _cream,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 2. Learning from user corrections
// ---------------------------------------------------------------------------

/// How the user overrode a delivery decision.
enum SukoonDeliveryOverrideV25 {
  /// «وصّله دلوقتي» — deliver immediately.
  deliverNow,

  /// «أجّله» — hold for a better window.
  defer,

  /// «حطّه في الملخص» — fold into the digest.
  digest;

  String get labelArabic => switch (this) {
    SukoonDeliveryOverrideV25.deliverNow => 'وصّله دلوقتي',
    SukoonDeliveryOverrideV25.defer => 'أجّله لوقت أنسب',
    SukoonDeliveryOverrideV25.digest => 'حطّه في الملخص',
  };

  /// The bias this override teaches toward (−1…1).
  double get targetBias => switch (this) {
    SukoonDeliveryOverrideV25.deliverNow => 1,
    SukoonDeliveryOverrideV25.defer => -0.7,
    SukoonDeliveryOverrideV25.digest => -1,
  };
}

/// A decision after the correction learner had its say — original and
/// adjusted side by side, so nothing is hidden.
@immutable
class SukoonCorrectedDecisionV25 {
  const SukoonCorrectedDecisionV25({
    required this.originalDecision,
    required this.decision,
    required this.correctionWeight,
    required this.hourBucket,
    required this.applied,
    required this.reasonArabic,
  });

  /// What the v24 predictor decided on its own.
  final SukoonDeliveryDecisionV24 originalDecision;

  /// What to actually do (== [originalDecision] when not [applied]).
  final SukoonDeliveryDecisionV24 decision;

  /// Learned bias that was consulted, −1…1.
  final double correctionWeight;

  /// Hour-bucket (0–5, four hours each) the bias came from.
  final int hourBucket;

  /// True when corrections changed the action.
  final bool applied;

  final String reasonArabic;
}

class _CorrectionRecord {
  _CorrectionRecord({
    required this.channelKey,
    required this.bucket,
    this.bias = 0,
    Map<SukoonDeliveryOverrideV25, double>? counts,
    required this.lastAt,
  }) : counts = counts ?? <SukoonDeliveryOverrideV25, double>{};

  final String channelKey;
  final int bucket;
  double bias;
  final Map<SukoonDeliveryOverrideV25, double> counts;
  DateTime lastAt;

  double get totalCount => counts.values.fold(0, (double a, double b) => a + b);

  SukoonDeliveryOverrideV25? get dominant {
    if (counts.isEmpty) return null;
    return counts.entries
        .reduce(
          (
            MapEntry<SukoonDeliveryOverrideV25, double> a,
            MapEntry<SukoonDeliveryOverrideV25, double> b,
          ) => a.value >= b.value ? a : b,
        )
        .key;
  }
}

/// Learns from your corrections to delivery decisions.
///
/// Record every override with [recordOverride]; ask
/// [decideWithCorrections] instead of the predictor alone. Learning
/// is per channel **and** hour-bucket (six 4-hour buckets), decays
/// with a half-life, and is fully inspectable: [biasFor] is the exact
/// weight shown in [SukoonDeliveryExplanation], and
/// [summaryArabic] says in plain Arabic what was learned. JSON
/// persistence via [encode]/[SukoonDeliveryCorrectionLearner.decode].
///
/// Hard rules, whatever was learned: **urgent is never deferred**,
/// and a notification expiring within 45 minutes is never held past
/// its expiry. High-urgency needs a very strong defer bias (≤ −0.75)
/// before it waits.
class SukoonDeliveryCorrectionLearner {
  SukoonDeliveryCorrectionLearner({
    SukoonClockV24? clock,
    this.halfLifeDays = 21,
    this.learningRate = 0.4,
  }) : _clock = clock ?? DateTime.now;

  final SukoonClockV24 _clock;

  /// Days for a correction's weight to halve.
  final double halfLifeDays;

  /// How far one correction moves the bias toward its target (0–1).
  final double learningRate;

  final Map<String, _CorrectionRecord> _records = <String, _CorrectionRecord>{};

  /// Bias magnitude needed before a correction flips a decision.
  static const double flipThreshold = 0.35;

  /// 0–5, four hours each: 0 = 12–4 بالليل … 5 = 8–12 مساءً.
  static int hourBucketFor(int hour) => (hour % 24) ~/ 4;

  static String hourBucketLabelArabic(int bucket) => switch (bucket % 6) {
    0 => 'آخر الليل',
    1 => 'الفجر والصبح بدري',
    2 => 'الصبح',
    3 => 'الضهر وبعد الضهر',
    4 => 'آخر النهار',
    _ => 'المساء',
  };

  String _key(String channelKey, int bucket) => '$channelKey|$bucket';

  double _decayFactor(DateTime from, DateTime to) {
    if (!to.isAfter(from)) return 1;
    final double days =
        to.difference(from).inMicroseconds / Duration.microsecondsPerDay;
    return math.pow(0.5, days / halfLifeDays).toDouble();
  }

  void _decayRecord(_CorrectionRecord r, DateTime at) {
    final double f = _decayFactor(r.lastAt, at);
    if (f >= 1) return;
    r.bias *= f;
    r.counts.updateAll((SukoonDeliveryOverrideV25 _, double v) => v * f);
    r.counts.removeWhere((SukoonDeliveryOverrideV25 _, double v) => v < 0.01);
    r.lastAt = at;
  }

  // -- learning -----------------------------------------------------------

  /// Record that the user overrode a decision for [appId]/[channelId]
  /// with [override]. [originalAction] is kept for honesty in
  /// summaries; learning keys on the override itself.
  void recordOverride({
    required String appId,
    required String channelId,
    required SukoonDeliveryOverrideV25 override,
    SukoonDeliveryActionV24? originalAction,
    DateTime? at,
  }) {
    final DateTime t = at ?? _clock();
    final String channelKey = '$appId/$channelId';
    final int bucket = hourBucketFor(t.hour);
    final _CorrectionRecord r = _records.putIfAbsent(
      _key(channelKey, bucket),
      () =>
          _CorrectionRecord(channelKey: channelKey, bucket: bucket, lastAt: t),
    );
    _decayRecord(r, t);
    r.bias = (r.bias + learningRate * (override.targetBias - r.bias))
        .clamp(-1, 1)
        .toDouble();
    r.counts[override] = (r.counts[override] ?? 0) + 1;
    r.lastAt = t;
  }

  /// Convenience for a concrete notification.
  void recordOverrideFor(
    SukoonIncomingNotificationV24 notification, {
    required SukoonDeliveryOverrideV25 override,
    SukoonDeliveryActionV24? originalAction,
    DateTime? at,
  }) {
    recordOverride(
      appId: notification.appId,
      channelId: notification.channelId,
      override: override,
      originalAction: originalAction,
      at: at,
    );
  }

  // -- reading what was learned ------------------------------------------

  /// Current (decayed) bias for a channel at [at]'s hour-bucket,
  /// −1…1. This is the exact `correctionWeight` shown in explanations.
  double biasFor({
    required String appId,
    required String channelId,
    DateTime? at,
  }) {
    final DateTime t = at ?? _clock();
    final _CorrectionRecord? r =
        _records[_key('$appId/$channelId', hourBucketFor(t.hour))];
    if (r == null) return 0;
    return (r.bias * _decayFactor(r.lastAt, t)).clamp(-1, 1).toDouble();
  }

  double biasForNotification(
    SukoonIncomingNotificationV24 notification, {
    DateTime? at,
  }) => biasFor(
    appId: notification.appId,
    channelId: notification.channelId,
    at: at,
  );

  /// How many (decayed) corrections back the bias for this bucket.
  double correctionCountFor({
    required String appId,
    required String channelId,
    DateTime? at,
  }) {
    final DateTime t = at ?? _clock();
    final _CorrectionRecord? r =
        _records[_key('$appId/$channelId', hourBucketFor(t.hour))];
    if (r == null) return 0;
    return r.totalCount * _decayFactor(r.lastAt, t);
  }

  bool get isEmpty => _records.isEmpty;
  int get recordCount => _records.length;

  /// Forget everything learned (user control / privacy).
  void clear() => _records.clear();

  /// Forget one channel across all hour-buckets.
  void forgetChannel({required String appId, required String channelId}) {
    _records.removeWhere(
      (String _, _CorrectionRecord r) => r.channelKey == '$appId/$channelId',
    );
  }

  /// Plain-Arabic summary of what was learned, strongest first.
  List<String> summaryLinesArabic({DateTime? at}) {
    final DateTime t = at ?? _clock();
    final List<_CorrectionRecord> sorted = _records.values.toList()
      ..sort(
        (_CorrectionRecord a, _CorrectionRecord b) =>
            (b.bias * _decayFactor(b.lastAt, t)).abs().compareTo(
              (a.bias * _decayFactor(a.lastAt, t)).abs(),
            ),
      );
    return <String>[
      for (final _CorrectionRecord r in sorted)
        if ((r.bias * _decayFactor(r.lastAt, t)).abs() >= 0.05)
          'قناة ${r.channelKey} وقت ${hourBucketLabelArabic(r.bucket)}: '
              '${r.bias > 0 ? 'بقيت توصّل فورًا أكثر' : 'بقيت تستنى أكثر'} '
              '(قوة التصحيح ${_percentArabic((r.bias * _decayFactor(r.lastAt, t)).abs())}، '
              'من ${(r.totalCount * _decayFactor(r.lastAt, t)).round()} تصحيحات، '
              'أغلبها «${r.dominant?.labelArabic ?? ''}»).',
    ];
  }

  String summaryArabic({DateTime? at}) {
    final List<String> lines = summaryLinesArabic(at: at);
    if (lines.isEmpty) {
      return 'لسه ما اتعلمناش من تصحيحاتك حاجة — كل ما تصحّح قرار توصيل، '
          'هنفتكر تفضيلك للقناة دي في الوقت ده.';
    }
    return 'اللي اتعلمناه من تصحيحاتك:\n${lines.join('\n')}';
  }

  // -- deciding with corrections -----------------------------------------

  /// Predictor decision + your corrections, transparently.
  SukoonCorrectedDecisionV25 decideWithCorrections({
    required SukoonDeliveryPredictor predictor,
    required SukoonIncomingNotificationV24 notification,
    DateTime? now,
  }) {
    final DateTime t = now ?? _clock();
    final SukoonDeliveryDecisionV24 original = predictor.decideDelivery(
      notification,
      now: t,
    );
    return adjustDecision(
      predictor: predictor,
      notification: notification,
      original: original,
      now: t,
    );
  }

  /// Apply the learned bias to an already-made [original] decision.
  SukoonCorrectedDecisionV25 adjustDecision({
    required SukoonDeliveryPredictor predictor,
    required SukoonIncomingNotificationV24 notification,
    required SukoonDeliveryDecisionV24 original,
    DateTime? now,
  }) {
    final DateTime t = now ?? _clock();
    final int bucket = hourBucketFor(t.hour);
    final double bias = biasForNotification(notification, at: t);
    final _CorrectionRecord? record =
        _records[_key(notification.channelKey, bucket)];

    SukoonCorrectedDecisionV25 keep(String reason) =>
        SukoonCorrectedDecisionV25(
          originalDecision: original,
          decision: original,
          correctionWeight: bias,
          hourBucket: bucket,
          applied: false,
          reasonArabic: reason,
        );

    SukoonCorrectedDecisionV25 flip(
      SukoonDeliveryActionV24 action,
      DateTime at,
      String reason,
    ) => SukoonCorrectedDecisionV25(
      originalDecision: original,
      decision: SukoonDeliveryDecisionV24(
        action: action,
        deliverAt: at,
        window: original.window,
        reasonArabic: reason,
      ),
      correctionWeight: bias,
      hourBucket: bucket,
      applied: true,
      reasonArabic: reason,
    );

    // Hard rule: urgent is never deferred, whatever was learned.
    if (notification.urgency == SukoonDeliveryUrgencyV24.urgent) {
      if (original.action == SukoonDeliveryActionV24.deliverNow) {
        return keep(
          'إشعار عاجل، والعاجل لا يُؤجَّل أبدًا — تصحيحاتك لا تنطبق هنا.',
        );
      }
      return flip(
        SukoonDeliveryActionV24.deliverNow,
        t,
        'إشعار عاجل، والعاجل لا يُؤجَّل أبدًا — يصل الآن.',
      );
    }

    final DateTime? expiry = notification.expiresAt;
    final bool expiresSoon =
        expiry != null && expiry.difference(t) <= const Duration(minutes: 45);
    if (expiresSoon) {
      return original.action == SukoonDeliveryActionV24.deliverNow
          ? keep('الإشعار هينتهي قريب، فمش هنأجله حتى لو تصحيحاتك بتقول استنى.')
          : flip(
              SukoonDeliveryActionV24.deliverNow,
              t,
              'الإشعار هينتهي قريب (${_arabicClock(expiry)}) — يصل الآن.',
            );
    }

    if (bias.abs() < flipThreshold) {
      return keep(
        bias == 0
            ? 'مفيش تصحيحات متعلمة للقناة دي وقت ${hourBucketLabelArabic(bucket)}، فالقرار زي ما التنبؤ قال.'
            : 'تصحيحاتك للقناة دي وقت ${hourBucketLabelArabic(bucket)} لسه ضعيفة '
                  '(قوتها ${_percentArabic(bias.abs())})، فمش هنقلب القرار بيها.',
      );
    }

    final String learned =
        'إنت صحّحت قرارات القناة دي وقت ${hourBucketLabelArabic(bucket)} قبل كده '
        '(قوة التصحيح ${_percentArabic(bias.abs())})';

    if (bias > 0) {
      if (original.action == SukoonDeliveryActionV24.deliverNow) {
        return keep('$learned ناحية التوصيل الفوري، والقرار أصلًا «دلوقتي».');
      }
      final bool inQuiet = predictor.quietHours.contains(t);
      if (inQuiet && bias < 0.75) {
        return keep(
          '$learned ناحية التوصيل الفوري، لكن إحنا في أوقات الهدوء '
          'والتصحيح لسه مش قوي كفاية عشان يكسرها.',
        );
      }
      return flip(
        SukoonDeliveryActionV24.deliverNow,
        t,
        '$learned ناحية «وصّله دلوقتي»، فهنوصّله الآن بدل ما نستنى.',
      );
    }

    // bias < 0: you keep asking to wait.
    if (original.action != SukoonDeliveryActionV24.deliverNow) {
      return keep('$learned ناحية الانتظار، والقرار أصلًا مش فوري.');
    }
    if (notification.urgency == SukoonDeliveryUrgencyV24.high && bias > -0.75) {
      return keep(
        '$learned ناحية الانتظار، لكن الإشعار مهم والتصحيح مش قوي كفاية عشان يأجّله.',
      );
    }
    final SukoonDeliveryOverrideV25? dominant = record?.dominant;
    if (dominant == SukoonDeliveryOverrideV25.digest || bias <= -0.65) {
      final DateTime digestAt = predictor.nextDigestAt(t);
      if (expiry != null && !digestAt.isBefore(expiry)) {
        return keep(
          '$learned ناحية الملخص، لكن الإشعار هينتهي قبل الملخص — يصل الآن.',
        );
      }
      return flip(
        SukoonDeliveryActionV24.digest,
        digestAt,
        '$learned ناحية «حطّه في الملخص»، فهيدخل ملخص ${_arabicClock(digestAt)}.',
      );
    }
    DateTime holdTo = original.window.nextStart(t);
    if (!holdTo.isAfter(t.add(const Duration(minutes: 15)))) {
      holdTo = t.add(const Duration(hours: 2));
    }
    if (expiry != null && !holdTo.isBefore(expiry)) {
      return keep(
        '$learned ناحية التأجيل، لكن الإشعار هينتهي قبل الوقت الأنسب — يصل الآن.',
      );
    }
    return flip(
      SukoonDeliveryActionV24.holdUntil,
      holdTo,
      '$learned ناحية «أجّله»، فهنستنى لحد ${_arabicClock(holdTo)}.',
    );
  }

  /// Corrected decision **and** its visual explanation, with the
  /// correction weight exposed in the factor bars.
  ({
    SukoonCorrectedDecisionV25 corrected,
    SukoonDeliveryExplanation explanation,
  })
  explainWithCorrections({
    required SukoonDeliveryPredictor predictor,
    required SukoonIncomingNotificationV24 notification,
    DateTime? now,
  }) {
    final DateTime t = now ?? _clock();
    final SukoonCorrectedDecisionV25 corrected = decideWithCorrections(
      predictor: predictor,
      notification: notification,
      now: t,
    );
    return (
      corrected: corrected,
      explanation: SukoonDeliveryExplanation.build(
        predictor: predictor,
        notification: notification,
        decision: corrected.decision,
        now: t,
        correctionWeight: corrected.correctionWeight,
      ),
    );
  }

  // -- persistence --------------------------------------------------------

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 25,
    'halfLifeDays': halfLifeDays,
    'learningRate': learningRate,
    'records': <Map<String, Object?>>[
      for (final _CorrectionRecord r in _records.values)
        <String, Object?>{
          'channelKey': r.channelKey,
          'bucket': r.bucket,
          'bias': r.bias,
          'counts': r.counts.map(
            (SukoonDeliveryOverrideV25 k, double v) =>
                MapEntry<String, Object?>(k.name, v),
          ),
          'lastAt': r.lastAt.toIso8601String(),
        },
    ],
  };

  factory SukoonDeliveryCorrectionLearner.fromJson(
    Map<String, Object?> json, {
    SukoonClockV24? clock,
  }) {
    final SukoonDeliveryCorrectionLearner learner =
        SukoonDeliveryCorrectionLearner(
          clock: clock,
          halfLifeDays: (json['halfLifeDays'] as num?)?.toDouble() ?? 21,
          learningRate: (json['learningRate'] as num?)?.toDouble() ?? 0.4,
        );
    final List<Object?> raw =
        (json['records'] as List<Object?>?) ?? const <Object?>[];
    for (final Object? entry in raw) {
      if (entry is! Map<Object?, Object?>) continue;
      final Map<String, Object?> m = entry.cast<String, Object?>();
      final String channelKey = m['channelKey'] as String? ?? '';
      if (channelKey.isEmpty) continue;
      final int bucket = ((m['bucket'] as num?)?.toInt() ?? 0) % 6;
      final Map<String, Object?> countsRaw =
          (m['counts'] as Map<Object?, Object?>?)?.cast<String, Object?>() ??
          const <String, Object?>{};
      final Map<SukoonDeliveryOverrideV25, double> counts =
          <SukoonDeliveryOverrideV25, double>{};
      countsRaw.forEach((String name, Object? v) {
        for (final SukoonDeliveryOverrideV25 o
            in SukoonDeliveryOverrideV25.values) {
          if (o.name == name && v is num) counts[o] = v.toDouble();
        }
      });
      learner._records[learner._key(channelKey, bucket)] = _CorrectionRecord(
        channelKey: channelKey,
        bucket: bucket,
        bias: ((m['bias'] as num?)?.toDouble() ?? 0).clamp(-1, 1).toDouble(),
        counts: counts,
        lastAt:
            DateTime.tryParse(m['lastAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
    }
    return learner;
  }

  String encode() => jsonEncode(toJson());

  factory SukoonDeliveryCorrectionLearner.decode(
    String source, {
    SukoonClockV24? clock,
  }) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException(
        'SukoonDeliveryCorrectionLearner: not a JSON map',
      );
    }
    return SukoonDeliveryCorrectionLearner.fromJson(
      decoded.cast<String, Object?>(),
      clock: clock,
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Evening → sleep → morning continuity
// ---------------------------------------------------------------------------

/// Phase of one night, evening to morning.
enum SukoonNightPhaseV25 {
  evening,
  windDown,
  sleeping,
  wakeWindow,
  morning,
  done;

  String get labelArabic => switch (this) {
    SukoonNightPhaseV25.evening => 'ملخص المساء',
    SukoonNightPhaseV25.windDown => 'تهدئة قبل النوم',
    SukoonNightPhaseV25.sleeping => 'نايم بهدوء',
    SukoonNightPhaseV25.wakeWindow => 'نافذة الصحيان',
    SukoonNightPhaseV25.morning => 'ملخص الصباح',
    SukoonNightPhaseV25.done => 'يومك بدأ',
  };

  IconData get icon => switch (this) {
    SukoonNightPhaseV25.evening => Icons.nightlight_round,
    SukoonNightPhaseV25.windDown => Icons.spa_outlined,
    SukoonNightPhaseV25.sleeping => Icons.bedtime_outlined,
    SukoonNightPhaseV25.wakeWindow => Icons.wb_twilight,
    SukoonNightPhaseV25.morning => Icons.wb_sunny_outlined,
    SukoonNightPhaseV25.done => Icons.check_circle_outline,
  };
}

/// Immutable live-activity snapshot of the night, for the island:
/// where you are, when the gentle alarm starts, how long until wake,
/// and what tomorrow starts with.
@immutable
class SukoonSleepLive {
  const SukoonSleepLive({
    required this.phase,
    required this.wakeAt,
    required this.gentleAlarmAt,
    required this.statusArabic,
    required this.countdownToWake,
    required this.countdownToGentleAlarm,
    required this.leftoverCount,
    required this.unreadCount,
    required this.morningQueueCount,
    this.windDownEndsAt,
    this.sleepStartedAt,
    this.tomorrowFirstItem,
  });

  final SukoonNightPhaseV25 phase;
  final DateTime wakeAt;

  /// When the gentle alarm may start (wake window opens).
  final DateTime gentleAlarmAt;
  final DateTime? windDownEndsAt;
  final DateTime? sleepStartedAt;

  /// Tomorrow's first commitment, carried from the evening summary.
  final SukoonTomorrowItemV24? tomorrowFirstItem;

  final String statusArabic;

  /// Time until [wakeAt] at snapshot moment (zero when past).
  final Duration countdownToWake;

  /// Time until the gentle alarm window opens (zero when inside it).
  final Duration countdownToGentleAlarm;

  /// Evening leftovers carried into the morning (unread groups +
  /// tomorrow items).
  final int leftoverCount;

  /// Total unread messages waiting for the morning.
  final int unreadCount;

  /// Items seeded into the morning unlock-and-read queue.
  final int morningQueueCount;

  bool get inGentleAlarmWindow =>
      phase == SukoonNightPhaseV25.wakeWindow ||
      (countdownToGentleAlarm == Duration.zero &&
          countdownToWake > Duration.zero);

  /// `الصحيان 7:00 صباحًا · باقي ساعتين و15 دقيقة`
  String get wakeLineArabic =>
      'الصحيان ${_arabicClock(wakeAt)}'
      '${countdownToWake > Duration.zero ? ' · باقي ${_durationArabic(countdownToWake)}' : ''}';
}

/// Carries one evening into the next morning.
///
/// State machine (forward only, invalid moves return `false`):
/// `evening → windDown → sleeping → wakeWindow → morning → done`,
/// with [tick] advancing time-driven steps (wind-down ends, gentle
/// alarm window opens, wake time arrives). The morning
/// unlock-and-read queue is seeded from the evening's leftovers:
/// tomorrow's first item first, then unread digests, then the rest
/// of tomorrow. Listen via [ChangeNotifier] to drive the island;
/// [live] gives the current [SukoonSleepLive] snapshot.
///
/// Honesty: this sets no alarm and tracks no sleep. Your app wires
/// the real alarm and feeds real phase changes; [tick] only reflects
/// the clock you give it.
class SukoonNightContinuity extends ChangeNotifier {
  SukoonNightContinuity({
    required this.evening,
    required this.wakeAt,
    SukoonClockV24? clock,
    Duration gentleAlarmLead = const Duration(minutes: 30),
    int? windDownMinutes,
  }) : _clock = clock ?? DateTime.now,
       gentleAlarmAt = wakeAt.subtract(gentleAlarmLead),
       windDownMinutes = windDownMinutes ?? evening.windDown.minutes;

  final SukoonEveningSummary evening;
  final DateTime wakeAt;
  final DateTime gentleAlarmAt;
  final int windDownMinutes;
  final SukoonClockV24 _clock;

  SukoonNightPhaseV25 _phase = SukoonNightPhaseV25.evening;
  DateTime? _windDownStartedAt;
  DateTime? _sleepStartedAt;
  DateTime? _wokeAt;

  SukoonNightPhaseV25 get phase => _phase;
  DateTime? get windDownStartedAt => _windDownStartedAt;
  DateTime? get sleepStartedAt => _sleepStartedAt;
  DateTime? get wokeAt => _wokeAt;

  DateTime? get windDownEndsAt =>
      _windDownStartedAt?.add(Duration(minutes: windDownMinutes));

  /// Tomorrow's first item (marked first, else the first listed).
  SukoonTomorrowItemV24? get tomorrowFirstItem {
    if (evening.tomorrow.isEmpty) return null;
    return evening.tomorrow.firstWhere(
      (SukoonTomorrowItemV24 t) => t.isFirstOfDay,
      orElse: () => evening.tomorrow.first,
    );
  }

  int get leftoverCount => evening.unread.length + evening.tomorrow.length;

  /// Morning queue seeded from evening leftovers. Available as a
  /// preview all night; it becomes *the* queue at [wakeUp]/[tick]
  /// into morning. Feed it to [SukoonUnlockReadSession] via
  /// [morningUnlockSession].
  List<SukoonUnlockReadItemV24> get morningQueue {
    final List<SukoonUnlockReadItemV24> items = <SukoonUnlockReadItemV24>[];
    final SukoonTomorrowItemV24? first = tomorrowFirstItem;
    if (first != null) {
      items.add(
        SukoonUnlockReadItemV24(
          id: 'night-first',
          title: first.title,
          detail: first.timeLabel,
          spokenText:
              'أول حاجة في يومك: ${first.title}'
              '${first.timeLabel.isEmpty ? '' : ' الساعة ${first.timeLabel}'}.'
              '${first.detail.isEmpty ? '' : ' ${first.detail}.'}',
        ),
      );
    }
    for (int i = 0; i < evening.unread.length; i++) {
      final SukoonUnreadDigestV24 u = evening.unread[i];
      items.add(
        SukoonUnlockReadItemV24(
          id: 'night-unread-$i',
          title: u.lineArabic,
          detail: u.preview,
          spokenText:
              'من امبارح: ${u.lineArabic}.'
              '${u.preview.isEmpty ? '' : ' آخرها: ${u.preview}.'}',
        ),
      );
    }
    int restIndex = 0;
    for (final SukoonTomorrowItemV24 t in evening.tomorrow) {
      if (identical(t, first)) continue;
      items.add(
        SukoonUnlockReadItemV24(
          id: 'night-tomorrow-${restIndex++}',
          title: t.title,
          detail: t.timeLabel,
          spokenText:
              'وبعدين: ${t.title}'
              '${t.timeLabel.isEmpty ? '' : ' الساعة ${t.timeLabel}'}.'
              '${t.detail.isEmpty ? '' : ' ${t.detail}.'}',
        ),
      );
    }
    if (items.isEmpty) {
      items.add(
        const SukoonUnlockReadItemV24(
          id: 'night-calm',
          title: 'صباح هادئ',
          spokenText:
              'صباح هادئ، مفيش حاجة مستنياك من امبارح. يومك يبدأ على رواقة.',
        ),
      );
    }
    return List<SukoonUnlockReadItemV24>.unmodifiable(items);
  }

  /// A ready unlock-and-read session over [morningQueue]. It still
  /// starts locked — nothing is read before unlock.
  SukoonUnlockReadSession morningUnlockSession(
    SukoonUnlockReadAdapterV24 adapter,
  ) {
    return SukoonUnlockReadSession(
      items: morningQueue,
      adapter: adapter,
      clock: _clock,
    );
  }

  bool canTransitionTo(SukoonNightPhaseV25 next) {
    return switch ((_phase, next)) {
      (SukoonNightPhaseV25.evening, SukoonNightPhaseV25.windDown) => true,
      (SukoonNightPhaseV25.evening, SukoonNightPhaseV25.sleeping) => true,
      (SukoonNightPhaseV25.windDown, SukoonNightPhaseV25.sleeping) => true,
      (SukoonNightPhaseV25.sleeping, SukoonNightPhaseV25.wakeWindow) => true,
      (SukoonNightPhaseV25.sleeping, SukoonNightPhaseV25.morning) => true,
      (SukoonNightPhaseV25.wakeWindow, SukoonNightPhaseV25.morning) => true,
      (SukoonNightPhaseV25.morning, SukoonNightPhaseV25.done) => true,
      _ => false,
    };
  }

  bool _move(SukoonNightPhaseV25 next) {
    if (!canTransitionTo(next)) return false;
    _phase = next;
    notifyListeners();
    return true;
  }

  /// evening → windDown. The suggestion comes from the evening
  /// summary («مشية قصيرة»…) and runs [windDownMinutes].
  bool beginWindDown({DateTime? at}) {
    if (_phase != SukoonNightPhaseV25.evening) return false;
    _windDownStartedAt = at ?? _clock();
    return _move(SukoonNightPhaseV25.windDown);
  }

  /// windDown/evening → sleeping.
  bool beginSleep({DateTime? at}) {
    if (!canTransitionTo(SukoonNightPhaseV25.sleeping)) return false;
    _sleepStartedAt = at ?? _clock();
    return _move(SukoonNightPhaseV25.sleeping);
  }

  /// sleeping → wakeWindow (gentle alarm may start).
  bool enterWakeWindow() => _move(SukoonNightPhaseV25.wakeWindow);

  /// sleeping/wakeWindow → morning. The seeded [morningQueue] is now
  /// ready for unlock-and-read.
  bool wakeUp({DateTime? at}) {
    if (!canTransitionTo(SukoonNightPhaseV25.morning)) return false;
    _wokeAt = at ?? _clock();
    return _move(SukoonNightPhaseV25.morning);
  }

  /// morning → done (summary read / dismissed).
  bool completeMorning() => _move(SukoonNightPhaseV25.done);

  /// Advance time-driven transitions. Returns true when the phase
  /// changed. Safe to call repeatedly; never moves backwards.
  bool tick({DateTime? at}) {
    final DateTime t = at ?? _clock();
    bool changed = false;
    if (_phase == SukoonNightPhaseV25.windDown) {
      final DateTime? ends = windDownEndsAt;
      if (ends != null && !t.isBefore(ends)) {
        _sleepStartedAt = ends;
        changed = _move(SukoonNightPhaseV25.sleeping) || changed;
      }
    }
    if (_phase == SukoonNightPhaseV25.sleeping && !t.isBefore(wakeAt)) {
      _wokeAt = wakeAt;
      changed = _move(SukoonNightPhaseV25.morning) || changed;
    } else if (_phase == SukoonNightPhaseV25.sleeping &&
        !t.isBefore(gentleAlarmAt)) {
      changed = _move(SukoonNightPhaseV25.wakeWindow) || changed;
    }
    if (_phase == SukoonNightPhaseV25.wakeWindow && !t.isBefore(wakeAt)) {
      _wokeAt = wakeAt;
      changed = _move(SukoonNightPhaseV25.morning) || changed;
    }
    return changed;
  }

  /// Back to evening (a new night with the same summary/wake time).
  void reset() {
    _phase = SukoonNightPhaseV25.evening;
    _windDownStartedAt = null;
    _sleepStartedAt = null;
    _wokeAt = null;
    notifyListeners();
  }

  /// Live-activity snapshot at [at] (default: clock).
  SukoonSleepLive live({DateTime? at}) {
    final DateTime t = at ?? _clock();
    final Duration toWake = wakeAt.isAfter(t)
        ? wakeAt.difference(t)
        : Duration.zero;
    final Duration toAlarm = gentleAlarmAt.isAfter(t)
        ? gentleAlarmAt.difference(t)
        : Duration.zero;
    final SukoonTomorrowItemV24? first = tomorrowFirstItem;
    final String status = switch (_phase) {
      SukoonNightPhaseV25.evening =>
        '${evening.greetingArabic} — ${evening.completionLineArabic}',
      SukoonNightPhaseV25.windDown =>
        '${evening.windDown.titleArabic} · ${evening.windDown.detailArabic}',
      SukoonNightPhaseV25.sleeping =>
        'نوم هادئ. الصحيان ${_arabicClock(wakeAt)}، باقي ${_durationArabic(toWake)}'
            '${first == null ? '' : '، وبكرة بيبدأ بـ«${first.title}»'}.',
      SukoonNightPhaseV25.wakeWindow =>
        'نافذة الصحيان فتحت — المنبه اللطيف هيصحّيك على مهلك قبل ${_arabicClock(wakeAt)}.',
      SukoonNightPhaseV25.morning =>
        'صباح الخير. عندك ${morningQueue.length} حاجات من امبارح مستنياك بعد ما تفتح القفل.',
      SukoonNightPhaseV25.done => 'خلصنا ملخص الصباح، يومك يبدأ على رواقة.',
    };
    return SukoonSleepLive(
      phase: _phase,
      wakeAt: wakeAt,
      gentleAlarmAt: gentleAlarmAt,
      windDownEndsAt: windDownEndsAt,
      sleepStartedAt: _sleepStartedAt,
      tomorrowFirstItem: first,
      statusArabic: status,
      countdownToWake: toWake,
      countdownToGentleAlarm: toAlarm,
      leftoverCount: leftoverCount,
      unreadCount: evening.totalUnread,
      morningQueueCount: morningQueue.length,
    );
  }

  // -- persistence --------------------------------------------------------

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 25,
    'evening': evening.toJson(),
    'wakeAt': wakeAt.toIso8601String(),
    'gentleAlarmLeadMinutes': wakeAt.difference(gentleAlarmAt).inMinutes,
    'windDownMinutes': windDownMinutes,
    'phase': _phase.name,
    'windDownStartedAt': _windDownStartedAt?.toIso8601String(),
    'sleepStartedAt': _sleepStartedAt?.toIso8601String(),
    'wokeAt': _wokeAt?.toIso8601String(),
  };

  factory SukoonNightContinuity.fromJson(
    Map<String, Object?> json, {
    SukoonClockV24? clock,
  }) {
    final SukoonNightContinuity c = SukoonNightContinuity(
      evening: SukoonEveningSummary.fromJson(
        (json['evening'] as Map<Object?, Object?>?)?.cast<String, Object?>() ??
            const <String, Object?>{},
      ),
      wakeAt:
          DateTime.tryParse(json['wakeAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      clock: clock,
      gentleAlarmLead: Duration(
        minutes: (json['gentleAlarmLeadMinutes'] as num?)?.toInt() ?? 30,
      ),
      windDownMinutes: (json['windDownMinutes'] as num?)?.toInt(),
    );
    c._phase = SukoonNightPhaseV25.values.firstWhere(
      (SukoonNightPhaseV25 p) => p.name == json['phase'],
      orElse: () => SukoonNightPhaseV25.evening,
    );
    c._windDownStartedAt = DateTime.tryParse(
      json['windDownStartedAt'] as String? ?? '',
    );
    c._sleepStartedAt = DateTime.tryParse(
      json['sleepStartedAt'] as String? ?? '',
    );
    c._wokeAt = DateTime.tryParse(json['wokeAt'] as String? ?? '');
    return c;
  }

  String encode() => jsonEncode(toJson());

  factory SukoonNightContinuity.decode(String source, {SukoonClockV24? clock}) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('SukoonNightContinuity: not a JSON map');
    }
    return SukoonNightContinuity.fromJson(
      decoded.cast<String, Object?>(),
      clock: clock,
    );
  }
}

/// Compact black-island pill for the night live activity.
class SukoonSleepLivePill extends StatelessWidget {
  const SukoonSleepLivePill({super.key, required this.continuity, this.now});

  final SukoonNightContinuity continuity;

  /// Fixed moment for catalogs/goldens; defaults to the live clock.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: continuity,
      builder: (BuildContext context, Widget? _) {
        final SukoonSleepLive live = continuity.live(at: now);
        final String trailing = switch (live.phase) {
          SukoonNightPhaseV25.sleeping || SukoonNightPhaseV25.wakeWindow =>
            'باقي ${_durationArabic(live.countdownToWake)}',
          SukoonNightPhaseV25.morning =>
            '${live.morningQueueCount} حاجات مستنياك',
          _ =>
            live.tomorrowFirstItem == null
                ? 'الصحيان ${_arabicClock(live.wakeAt)}'
                : 'بكرة: ${live.tomorrowFirstItem!.title}',
        };
        return Directionality(
          textDirection: TextDirection.rtl,
          child: _IslandShell(
            radius: 99,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  live.phase.icon,
                  color: SukoonGlassColors.goldSoft,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    live.phase.labelArabic,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _cream,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    trailing,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _creamMuted, fontSize: 12.5),
                  ),
                ),
                const SizedBox(width: 10),
                const SukoonGlassSeed(
                  size: 7,
                  color: SukoonGlassColors.goldSoft,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Expanded black-island card for the night live activity: phase,
/// gentle-alarm countdown, wake time, tomorrow's first item, and
/// what is carried into the morning.
class SukoonSleepLiveIslandCard extends StatelessWidget {
  const SukoonSleepLiveIslandCard({
    super.key,
    required this.continuity,
    this.now,
    this.onWindDownTap,
    this.onSleepTap,
    this.onWakeTap,
  });

  final SukoonNightContinuity continuity;
  final DateTime? now;
  final VoidCallback? onWindDownTap;
  final VoidCallback? onSleepTap;
  final VoidCallback? onWakeTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: continuity,
      builder: (BuildContext context, Widget? _) {
        final SukoonSleepLive live = continuity.live(at: now);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: _IslandShell(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      live.phase.icon,
                      color: SukoonGlassColors.goldSoft,
                      size: 21,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        live.phase.labelArabic,
                        style: const TextStyle(
                          color: _cream,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SukoonGlassSeed(
                      size: 7,
                      color: SukoonGlassColors.goldSoft,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  live.statusArabic,
                  style: const TextStyle(
                    color: _cream,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _Chip(
                      icon: Icons.alarm_outlined,
                      label: live.wakeLineArabic,
                      highlighted: live.inGentleAlarmWindow,
                    ),
                    _Chip(
                      icon: Icons.wb_twilight,
                      label: live.countdownToGentleAlarm > Duration.zero
                          ? 'المنبه اللطيف بعد ${_durationArabic(live.countdownToGentleAlarm)}'
                          : 'المنبه اللطيف شغال على مهله',
                    ),
                    if (live.tomorrowFirstItem != null)
                      _Chip(
                        icon: Icons.flag_outlined,
                        label:
                            'أول بكرة: ${live.tomorrowFirstItem!.title}'
                            '${live.tomorrowFirstItem!.timeLabel.isEmpty ? '' : ' · ${live.tomorrowFirstItem!.timeLabel}'}',
                      ),
                    _Chip(
                      icon: Icons.mark_email_unread_outlined,
                      label:
                          '${live.leftoverCount} حاجات محمولة للصبح'
                          '${live.unreadCount > 0 ? ' · ${live.unreadCount} رسائل غير مقروءة' : ''}',
                    ),
                  ],
                ),
                if (onWindDownTap != null ||
                    onSleepTap != null ||
                    onWakeTap != null) ...<Widget>[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      if (live.phase == SukoonNightPhaseV25.evening &&
                          onWindDownTap != null)
                        _OverrideButton(
                          label: 'ابدأ التهدئة',
                          onTap: onWindDownTap!,
                        ),
                      if ((live.phase == SukoonNightPhaseV25.evening ||
                              live.phase == SukoonNightPhaseV25.windDown) &&
                          onSleepTap != null)
                        _OverrideButton(
                          label: 'هنام دلوقتي',
                          onTap: onSleepTap!,
                        ),
                      if ((live.phase == SukoonNightPhaseV25.sleeping ||
                              live.phase == SukoonNightPhaseV25.wakeWindow) &&
                          onWakeTap != null)
                        _OverrideButton(label: 'صحيت', onTap: onWakeTap!),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Conversation-context replies from private local templates
// ---------------------------------------------------------------------------

/// What the last incoming messages seem to be about (keyword rules).
enum SukoonConversationContextV25 {
  question,
  greeting,
  thanks,
  plan,
  apology,
  urgent,
  general;

  String get labelArabic => switch (this) {
    SukoonConversationContextV25.question => 'سؤال',
    SukoonConversationContextV25.greeting => 'تحية',
    SukoonConversationContextV25.thanks => 'شكر',
    SukoonConversationContextV25.plan => 'اتفاق ومواعيد',
    SukoonConversationContextV25.apology => 'اعتذار',
    SukoonConversationContextV25.urgent => 'عاجل',
    SukoonConversationContextV25.general => 'كلام عام',
  };

  IconData get icon => switch (this) {
    SukoonConversationContextV25.question => Icons.help_outline,
    SukoonConversationContextV25.greeting => Icons.waving_hand_outlined,
    SukoonConversationContextV25.thanks => Icons.favorite_border,
    SukoonConversationContextV25.plan => Icons.event_outlined,
    SukoonConversationContextV25.apology => Icons.handshake_outlined,
    SukoonConversationContextV25.urgent => Icons.priority_high,
    SukoonConversationContextV25.general => Icons.chat_bubble_outline,
  };
}

/// One message of the conversation, supplied locally by your app.
/// Nothing here is fetched or sent anywhere by Sukoon.
@immutable
class SukoonConversationMessageV25 {
  const SukoonConversationMessageV25({
    required this.text,
    this.isFromMe = false,
    this.senderName = '',
    this.at,
  });

  final String text;
  final bool isFromMe;
  final String senderName;
  final DateTime? at;

  Map<String, Object?> toJson() => <String, Object?>{
    'text': text,
    'isFromMe': isFromMe,
    'senderName': senderName,
    'at': at?.toIso8601String(),
  };

  factory SukoonConversationMessageV25.fromJson(Map<String, Object?> json) {
    return SukoonConversationMessageV25(
      text: json['text'] as String? ?? '',
      isFromMe: json['isFromMe'] as bool? ?? false,
      senderName: json['senderName'] as String? ?? '',
      at: DateTime.tryParse(json['at'] as String? ?? ''),
    );
  }
}

/// One user-editable reply template. [text] may contain `{name}` and
/// `{time}` placeholders. [contactId] null = for everyone; set =
/// a per-contact override that outranks the global templates.
@immutable
class SukoonReplyTemplateV25 {
  const SukoonReplyTemplateV25({
    required this.id,
    required this.context,
    required this.text,
    this.contactId,
  });

  final String id;
  final SukoonConversationContextV25 context;
  final String text;
  final String? contactId;

  bool get isContactOverride => contactId != null && contactId!.isNotEmpty;

  /// Fill `{name}` / `{time}`. Empty values remove the placeholder
  /// (and a dangling «يا») instead of leaving braces behind.
  String render({String name = '', String time = ''}) {
    String out = text;
    if (name.trim().isEmpty) {
      out = out.replaceAll('يا {name}', '').replaceAll('{name}', '');
    } else {
      out = out.replaceAll('{name}', name.trim());
    }
    if (time.trim().isEmpty) {
      out = out.replaceAll('الساعة {time}', '').replaceAll('{time}', '');
    } else {
      out = out.replaceAll('{time}', time.trim());
    }
    return out.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  SukoonReplyTemplateV25 copyWith({String? text, String? contactId}) {
    return SukoonReplyTemplateV25(
      id: id,
      context: context,
      text: text ?? this.text,
      contactId: contactId ?? this.contactId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'context': context.name,
    'text': text,
    'contactId': contactId,
  };

  factory SukoonReplyTemplateV25.fromJson(Map<String, Object?> json) {
    return SukoonReplyTemplateV25(
      id: json['id'] as String? ?? '',
      context: SukoonConversationContextV25.values.firstWhere(
        (SukoonConversationContextV25 c) => c.name == json['context'],
        orElse: () => SukoonConversationContextV25.general,
      ),
      text: json['text'] as String? ?? '',
      contactId: json['contactId'] as String?,
    );
  }
}

/// The user's private reply-template store. Local only, JSON for
/// your app to persist wherever it keeps private data.
class SukoonReplyTemplateStore {
  SukoonReplyTemplateStore([List<SukoonReplyTemplateV25>? templates])
    : _templates = List<SukoonReplyTemplateV25>.of(
        templates ?? defaultTemplates,
      );

  factory SukoonReplyTemplateStore.empty() =>
      SukoonReplyTemplateStore(const <SukoonReplyTemplateV25>[]);

  final List<SukoonReplyTemplateV25> _templates;

  /// Shown wherever suggestions appear. It is literally true of this
  /// file: there is no networking code in it.
  static const String privacyNoteArabic =
      'الردود دي من قوالبك الخاصة وبتتجهز على جهازك بس — '
      'مفيش شبكة، وقوالبك ورسائلك عمرها ما بتسيب الجهاز.';

  /// Calm Arabic defaults per context. The user can edit/replace all
  /// of them; per-contact overrides outrank these.
  static const List<SukoonReplyTemplateV25> defaultTemplates =
      <SukoonReplyTemplateV25>[
        SukoonReplyTemplateV25(
          id: 'q-1',
          context: SukoonConversationContextV25.question,
          text: 'أيوه يا {name}، تمام كده',
        ),
        SukoonReplyTemplateV25(
          id: 'q-2',
          context: SukoonConversationContextV25.question,
          text: 'هراجع وأرد عليك على طول',
        ),
        SukoonReplyTemplateV25(
          id: 'q-3',
          context: SukoonConversationContextV25.question,
          text: 'ممكن نتكلم مكالمة ونخلّصها بسرعة؟',
        ),
        SukoonReplyTemplateV25(
          id: 'g-1',
          context: SukoonConversationContextV25.greeting,
          text: 'أهلًا يا {name}، عامل إيه؟',
        ),
        SukoonReplyTemplateV25(
          id: 'g-2',
          context: SukoonConversationContextV25.greeting,
          text: 'صباح النور، يومك عامل إيه؟',
        ),
        SukoonReplyTemplateV25(
          id: 'g-3',
          context: SukoonConversationContextV25.greeting,
          text: 'وعليكم السلام ورحمة الله، أخبارك إيه؟',
        ),
        SukoonReplyTemplateV25(
          id: 't-1',
          context: SukoonConversationContextV25.thanks,
          text: 'العفو يا {name}، أي وقت',
        ),
        SukoonReplyTemplateV25(
          id: 't-2',
          context: SukoonConversationContextV25.thanks,
          text: 'تسلم، ده واجبي',
        ),
        SukoonReplyTemplateV25(
          id: 't-3',
          context: SukoonConversationContextV25.thanks,
          text: 'ربنا يخليك، مبسوط إني قدرت أساعد',
        ),
        SukoonReplyTemplateV25(
          id: 'p-1',
          context: SukoonConversationContextV25.plan,
          text: 'تمام، اتفقنا الساعة {time}',
        ),
        SukoonReplyTemplateV25(
          id: 'p-2',
          context: SukoonConversationContextV25.plan,
          text: 'يناسبني، هأكّد عليك قبلها',
        ),
        SukoonReplyTemplateV25(
          id: 'p-3',
          context: SukoonConversationContextV25.plan,
          text: 'ممكن نأجّلها شوية؟ هقولك معاد يناسبني',
        ),
        SukoonReplyTemplateV25(
          id: 'a-1',
          context: SukoonConversationContextV25.apology,
          text: 'ولا يهمك يا {name}، حصل خير',
        ),
        SukoonReplyTemplateV25(
          id: 'a-2',
          context: SukoonConversationContextV25.apology,
          text: 'مفيش مشكلة خالص، المهم إنك بخير',
        ),
        SukoonReplyTemplateV25(
          id: 'a-3',
          context: SukoonConversationContextV25.apology,
          text: 'تمام، نعدّيها ونبدأ على نضافة',
        ),
        SukoonReplyTemplateV25(
          id: 'u-1',
          context: SukoonConversationContextV25.urgent,
          text: 'وصلت، بشوفها دلوقتي حالًا',
        ),
        SukoonReplyTemplateV25(
          id: 'u-2',
          context: SukoonConversationContextV25.urgent,
          text: 'أنا في الطريق، كلمني لو احتجت حاجة',
        ),
        SukoonReplyTemplateV25(
          id: 'u-3',
          context: SukoonConversationContextV25.urgent,
          text: 'تمام، هتصرف فورًا وأطمنك',
        ),
        SukoonReplyTemplateV25(
          id: 'gen-1',
          context: SukoonConversationContextV25.general,
          text: 'تمام، وصلت',
        ),
        SukoonReplyTemplateV25(
          id: 'gen-2',
          context: SukoonConversationContextV25.general,
          text: 'هرد عليك بعد شوية على رواقة',
        ),
        SukoonReplyTemplateV25(
          id: 'gen-3',
          context: SukoonConversationContextV25.general,
          text: 'حلو جدًا، كمّل أنا سامعك',
        ),
      ];

  List<SukoonReplyTemplateV25> get templates =>
      List<SukoonReplyTemplateV25>.unmodifiable(_templates);

  /// Add or replace a template (same id + contact + context).
  void upsertTemplate(SukoonReplyTemplateV25 template) {
    _templates.removeWhere(
      (SukoonReplyTemplateV25 t) =>
          t.id == template.id &&
          t.contactId == template.contactId &&
          t.context == template.context,
    );
    _templates.add(template);
  }

  bool removeTemplate(String id, {String? contactId}) {
    final int before = _templates.length;
    _templates.removeWhere(
      (SukoonReplyTemplateV25 t) => t.id == id && t.contactId == contactId,
    );
    return _templates.length != before;
  }

  /// Replace all templates for one contact + context — the
  /// per-contact override the user edits for, say, family vs work.
  void setContactTemplates({
    required String contactId,
    required SukoonConversationContextV25 context,
    required List<String> texts,
  }) {
    _templates.removeWhere(
      (SukoonReplyTemplateV25 t) =>
          t.contactId == contactId && t.context == context,
    );
    for (int i = 0; i < texts.length; i++) {
      _templates.add(
        SukoonReplyTemplateV25(
          id: 'contact-$contactId-${context.name}-$i',
          context: context,
          text: texts[i],
          contactId: contactId,
        ),
      );
    }
  }

  /// Templates for [context]: this contact's overrides first, then
  /// the global ones (unless [includeGlobal] is false).
  List<SukoonReplyTemplateV25> templatesFor(
    SukoonConversationContextV25 context, {
    String? contactId,
    bool includeGlobal = true,
  }) {
    final List<SukoonReplyTemplateV25> contact = <SukoonReplyTemplateV25>[
      for (final SukoonReplyTemplateV25 t in _templates)
        if (t.context == context &&
            contactId != null &&
            contactId.isNotEmpty &&
            t.contactId == contactId)
          t,
    ];
    final List<SukoonReplyTemplateV25> global = includeGlobal
        ? <SukoonReplyTemplateV25>[
            for (final SukoonReplyTemplateV25 t in _templates)
              if (t.context == context && !t.isContactOverride) t,
          ]
        : const <SukoonReplyTemplateV25>[];
    return <SukoonReplyTemplateV25>[...contact, ...global];
  }

  bool hasContactOverride(
    SukoonConversationContextV25 context, {
    required String contactId,
  }) {
    return _templates.any(
      (SukoonReplyTemplateV25 t) =>
          t.context == context && t.contactId == contactId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 25,
    'templates': _templates
        .map((SukoonReplyTemplateV25 t) => t.toJson())
        .toList(),
  };

  factory SukoonReplyTemplateStore.fromJson(Map<String, Object?> json) {
    final List<Object?> raw =
        (json['templates'] as List<Object?>?) ?? const <Object?>[];
    return SukoonReplyTemplateStore(<SukoonReplyTemplateV25>[
      for (final Object? e in raw)
        if (e is Map<Object?, Object?>)
          SukoonReplyTemplateV25.fromJson(e.cast<String, Object?>()),
    ]);
  }

  String encode() => jsonEncode(toJson());

  factory SukoonReplyTemplateStore.decode(String source) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('SukoonReplyTemplateStore: not a JSON map');
    }
    return SukoonReplyTemplateStore.fromJson(decoded.cast<String, Object?>());
  }
}

/// Result of classifying the last incoming messages.
@immutable
class SukoonConversationClassificationV25 {
  const SukoonConversationClassificationV25({
    required this.context,
    required this.confidence,
    required this.matchedKeywords,
    required this.reasonArabic,
  });

  final SukoonConversationContextV25 context;

  /// 0–1. Keyword rules, honestly capped below certainty.
  final double confidence;

  /// Normalised keywords that matched, for transparency.
  final List<String> matchedKeywords;

  final String reasonArabic;
}

/// Suggested replies for one conversation moment.
@immutable
class SukoonConversationReplySuggestionV25 {
  const SukoonConversationReplySuggestionV25({
    required this.classification,
    required this.replies,
    required this.privacyNoteArabic,
    this.contactId,
  });

  final SukoonConversationClassificationV25 classification;

  /// Rendered replies (placeholders filled), best first. Reuses the
  /// v24 [SukoonQuickReply] type so the v24 learner/island can rank
  /// and record them.
  final List<SukoonQuickReply> replies;

  final String privacyNoteArabic;
  final String? contactId;

  List<String> get replyTexts =>
      replies.map((SukoonQuickReply r) => r.text).toList();
}

/// Classifies conversation context with Arabic keyword rules and
/// suggests replies from the private template store.
///
/// Local only by construction: no network, no model, no analytics.
/// The last incoming message counts double; your own messages are
/// ignored. Urgency keywords outrank everything (a «ضروري» question
/// is urgent first). When a [SukoonQuickReplyLearner] is supplied,
/// suggestions are re-ranked by what you actually pick.
class SukoonConversationReplyEngine {
  SukoonConversationReplyEngine({SukoonReplyTemplateStore? store, this.learner})
    : store = store ?? SukoonReplyTemplateStore();

  final SukoonReplyTemplateStore store;
  final SukoonQuickReplyLearner? learner;

  static const String privacyNoteArabic =
      SukoonReplyTemplateStore.privacyNoteArabic;

  /// Keyword rules on normalised text (see [_normalize]).
  static const Map<SukoonConversationContextV25, List<String>> _keywords =
      <SukoonConversationContextV25, List<String>>{
        SukoonConversationContextV25.urgent: <String>[
          'عاجل',
          'ضروري',
          'بسرعه',
          'حالا',
          'طوارئ',
          'الحق',
          'مهم جدا',
          'دلوقتي حالا',
          'في اسرع وقت',
          'urgent',
        ],
        SukoonConversationContextV25.apology: <String>[
          'اسف',
          'معلش',
          'اعذرني',
          'حقك عليا',
          'غلطت',
          'سامحني',
          'مش قصدي',
          'اتاخرت عليك',
        ],
        SukoonConversationContextV25.thanks: <String>[
          'شكرا',
          'متشكر',
          'تسلم',
          'الله يخليك',
          'ممنون',
          'ربنا يخليك',
          'جزاك الله',
        ],
        SukoonConversationContextV25.greeting: <String>[
          'السلام عليكم',
          'صباح الخير',
          'مساء الخير',
          'صباح النور',
          'اهلا',
          'هلا',
          'ازيك',
          'عامل ايه',
          'اخبارك',
        ],
        SukoonConversationContextV25.plan: <String>[
          'بكره',
          'نتقابل',
          'اجتماع',
          'موعد',
          'معاد',
          'الساعه',
          'هنروح',
          'خطه',
          'نتفق',
          'الاسبوع الجاي',
          'نتكلم بكره',
        ],
        SukoonConversationContextV25.question: <String>[
          'امتي',
          'فين',
          'ازاي',
          'ليه',
          'ايه',
          'هل',
          'ممكن',
          'تقدر',
          'عندك',
          'كام',
          'مين',
          'انهي',
        ],
      };

  /// Tie-break priority: urgent first, question last.
  static const List<SukoonConversationContextV25> _priority =
      <SukoonConversationContextV25>[
        SukoonConversationContextV25.urgent,
        SukoonConversationContextV25.apology,
        SukoonConversationContextV25.thanks,
        SukoonConversationContextV25.greeting,
        SukoonConversationContextV25.plan,
        SukoonConversationContextV25.question,
      ];

  /// Strip diacritics/tatweel and fold letter variants so «آسف»,
  /// «اسف» and «شكرًا» all match their keywords.
  static String normalizeArabic(String text) {
    String out = text.toLowerCase();
    out = out.replaceAll(RegExp(r'[ً-ٰٟـ]'), '');
    out = out
        .replaceAll(RegExp('[إأآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي');
    return out;
  }

  /// Classify the last incoming messages (oldest → newest input).
  SukoonConversationClassificationV25 classify(
    List<SukoonConversationMessageV25> messages,
  ) {
    final List<SukoonConversationMessageV25> incoming = messages
        .where((SukoonConversationMessageV25 m) => !m.isFromMe)
        .toList();
    if (incoming.isEmpty) {
      return const SukoonConversationClassificationV25(
        context: SukoonConversationContextV25.general,
        confidence: 0.3,
        matchedKeywords: <String>[],
        reasonArabic: 'مفيش رسائل واردة لسه، فهنقترح ردود عامة هادية.',
      );
    }

    final Map<SukoonConversationContextV25, double> scores =
        <SukoonConversationContextV25, double>{};
    final Map<SukoonConversationContextV25, List<String>> matched =
        <SukoonConversationContextV25, List<String>>{};

    for (int i = 0; i < incoming.length; i++) {
      final bool isLast = i == incoming.length - 1;
      final double weight = isLast ? 2 : 1;
      final String text = normalizeArabic(incoming[i].text);
      _keywords.forEach((
        SukoonConversationContextV25 context,
        List<String> words,
      ) {
        for (final String word in words) {
          if (text.contains(word)) {
            final double w = weight * (word.contains(' ') ? 1.5 : 1);
            scores[context] = (scores[context] ?? 0) + w;
            (matched[context] ??= <String>[]).add(word);
          }
        }
      });
      if (incoming[i].text.contains('؟') || incoming[i].text.contains('?')) {
        scores[SukoonConversationContextV25.question] =
            (scores[SukoonConversationContextV25.question] ?? 0) + weight;
        (matched[SukoonConversationContextV25.question] ??= <String>[]).add(
          '؟',
        );
      }
    }

    if (scores.isEmpty) {
      return const SukoonConversationClassificationV25(
        context: SukoonConversationContextV25.general,
        confidence: 0.35,
        matchedKeywords: <String>[],
        reasonArabic: 'مفيش كلمات مفتاحية واضحة في آخر رسالة، فده كلام عام.',
      );
    }

    SukoonConversationContextV25 best = SukoonConversationContextV25.general;
    double bestScore = -1;
    for (final SukoonConversationContextV25 context in _priority) {
      final double s = scores[context] ?? 0;
      // Urgent wins ties and near-ties: missing urgency costs more
      // than over-calling it.
      final double adjusted =
          context == SukoonConversationContextV25.urgent && s > 0 ? s + 0.5 : s;
      if (adjusted > bestScore) {
        bestScore = adjusted;
        best = context;
      }
    }
    final double runnerUp = scores.entries
        .where(
          (MapEntry<SukoonConversationContextV25, double> e) => e.key != best,
        )
        .fold(
          0,
          (double a, MapEntry<SukoonConversationContextV25, double> e) =>
              math.max(a, e.value),
        );
    final double confidence = _clamp01(
      0.45 + 0.12 * bestScore + 0.08 * (bestScore - runnerUp),
    ).clamp(0.4, 0.95).toDouble();
    final List<String> words = matched[best] ?? const <String>[];

    return SukoonConversationClassificationV25(
      context: best,
      confidence: confidence,
      matchedKeywords: List<String>.unmodifiable(words.toSet()),
      reasonArabic:
          'آخر رسالة شكلها ${best.labelArabic} '
          '(كلمات دلّتنا: ${words.toSet().join('، ')}) — '
          'تصنيف بكلمات مفتاحية على جهازك، مش فهم كامل للمحادثة.',
    );
  }

  /// Classify + suggest rendered replies from the private store.
  SukoonConversationReplySuggestionV25 suggest({
    required List<SukoonConversationMessageV25> messages,
    String? contactId,
    String contactName = '',
    String timeLabel = '',
    int limit = 4,
  }) {
    final SukoonConversationClassificationV25 classification = classify(
      messages,
    );
    List<SukoonReplyTemplateV25> templates = store.templatesFor(
      classification.context,
      contactId: contactId,
    );
    if (templates.isEmpty) {
      templates = store.templatesFor(
        SukoonConversationContextV25.general,
        contactId: contactId,
      );
    }
    final Set<String> seen = <String>{};
    List<SukoonQuickReply> replies = <SukoonQuickReply>[];
    for (final SukoonReplyTemplateV25 t in templates) {
      final String text = t.render(name: contactName, time: timeLabel);
      if (text.isEmpty || !seen.add(text)) continue;
      replies.add(
        SukoonQuickReply(
          id: t.id,
          text: text,
          kind: switch (classification.context) {
            SukoonConversationContextV25.thanks =>
              SukoonQuickReplyKindV24.thanks,
            SukoonConversationContextV25.question =>
              SukoonQuickReplyKindV24.question,
            SukoonConversationContextV25.apology =>
              SukoonQuickReplyKindV24.decline,
            _ => SukoonQuickReplyKindV24.agree,
          },
        ),
      );
    }
    if (learner != null && replies.length > 1) {
      replies = learner!.rank(
        replies,
        contextKey: contactId ?? classification.context.name,
        includeLearnedCustom: false,
      );
    }
    return SukoonConversationReplySuggestionV25(
      classification: classification,
      replies: List<SukoonQuickReply>.unmodifiable(replies.take(limit)),
      privacyNoteArabic: privacyNoteArabic,
      contactId: contactId,
    );
  }
}

/// Island reply bar variant driven by conversation context: context
/// chip, the classification reason, private-template reply chips, and
/// the privacy note. Tapping a chip calls [onSend] (your app sends)
/// and teaches the optional v24 learner.
class SukoonConversationReplyIslandBar extends StatefulWidget {
  const SukoonConversationReplyIslandBar({
    super.key,
    required this.suggestion,
    required this.onSend,
    this.senderLabelArabic = '',
    this.incomingPreview = '',
    this.learner,
  });

  final SukoonConversationReplySuggestionV25 suggestion;
  final ValueChanged<String> onSend;
  final String senderLabelArabic;
  final String incomingPreview;
  final SukoonQuickReplyLearner? learner;

  @override
  State<SukoonConversationReplyIslandBar> createState() =>
      _SukoonConversationReplyIslandBarState();
}

class _SukoonConversationReplyIslandBarState
    extends State<SukoonConversationReplyIslandBar> {
  String? _justSent;

  void _send(SukoonQuickReply reply) {
    widget.learner?.recordChosen(
      reply,
      contextKey:
          widget.suggestion.contactId ??
          widget.suggestion.classification.context.name,
    );
    setState(() => _justSent = reply.text);
    widget.onSend(reply.text);
  }

  @override
  Widget build(BuildContext context) {
    final SukoonConversationClassificationV25 c =
        widget.suggestion.classification;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _IslandShell(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  c.context.icon,
                  color: SukoonGlassColors.goldSoft,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.senderLabelArabic.isEmpty
                        ? 'رد مقترح'
                        : 'رد مقترح على ${widget.senderLabelArabic}',
                    style: const TextStyle(
                      color: _cream,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _Chip(
                  label:
                      '${c.context.labelArabic} · ${_percentArabic(c.confidence)}',
                  highlighted: c.context == SukoonConversationContextV25.urgent,
                ),
                const SizedBox(width: 8),
                const SukoonGlassSeed(
                  size: 7,
                  color: SukoonGlassColors.goldSoft,
                ),
              ],
            ),
            if (widget.incomingPreview.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                widget.incomingPreview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _creamMuted,
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              c.reasonArabic,
              style: const TextStyle(
                color: _creamMuted,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonQuickReply reply in widget.suggestion.replies)
                  Material(
                    color: _justSent == reply.text
                        ? SukoonGlassColors.gold.withValues(alpha: 0.30)
                        : Colors.white.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(99),
                    child: InkWell(
                      onTap: () => _send(reply),
                      borderRadius: BorderRadius.circular(99),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: _justSent == reply.text
                                ? SukoonGlassColors.goldSoft
                                : Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Text(
                          reply.text,
                          style: TextStyle(
                            color: _cream,
                            fontSize: 13.5,
                            fontWeight: _justSent == reply.text
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.lock_outline,
                  color: SukoonGlassColors.sageSoft,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.suggestion.privacyNoteArabic,
                    style: const TextStyle(
                      color: _creamMuted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            if (_justSent != null) ...<Widget>[
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.check_circle_outline,
                    color: SukoonGlassColors.sageSoft,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'اتبعت: $_justSent',
                      style: const TextStyle(color: _creamMuted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
