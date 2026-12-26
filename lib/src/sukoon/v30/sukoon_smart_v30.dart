// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v30 (part B) — the morning summary learns back; two
/// local takes line up without a server; and an audience can listen
/// in silence and still be heard, gently.
///
/// Three linked pieces, all pure local logic on data the host app
/// feeds in (no microphone, no socket, no network, no timers —
/// every clock is injected or passed in, so results are
/// deterministic and testable):
///
///  * [SukoonMorningLearningEngine] — closes the loop v29 opened.
///    v29's scheduler held notifications for the morning summary;
///    this learns from what the user then did with that summary,
///    per channel: opened or ignored, with exponential decay so
///    last month weighs less than yesterday. When the decayed
///    evidence is strong enough it *proposes* a channel rule
///    (deliver immediately / morning summary only / weekly digest
///    only) with an Arabic explanation and a confidence — it never
///    applies a rule on its own. Apply and undo are explicit, a
///    dismissed proposal stays dismissed until new evidence, and
///    urgent notifications are never blocked by any rule, applied
///    or proposed. Urgent summary items do not teach demotion
///    either: they are counted separately and excluded.
///  * [SukoonDuetAligner] — local duet recording alignment. The
///    host feeds two takes' onset timestamps (from its own onset
///    detector; no audio lives here). Offset and drift are fitted
///    robustly — Theil–Sen slope, median intercept — so a few
///    wrong taps do not bend the result. Out: offset, drift
///    (ratio / ppm / ms-per-minute), an alignment score, an Arabic
///    verdict that states the residual spread, and a corrected
///    timeline exportable as JSON for the host's mixer.
///  * [SukoonAudienceRoom] — a silent-listener room for a live
///    duet/rehearsal: listeners cannot speak or chat, only send
///    applause / seed reactions, rate-limited per listener so a
///    held button cannot flood the room. Host controls (start,
///    pause, resume, end, capacity, reactions on/off, remove a
///    listener), a capacity with a waitlist that promotes on
///    leave, and Arabic labels throughout.
///
/// Design: calm identity (docs/ANTI_SLOP.md). Solid surfaces, one
/// sage accent, gold only as the seed micro-mark, ledger rows,
/// Arabic body line-height 1.8, never letter-spaced Arabic.
/// No glow, no gradient text, no emoji icons, no hype copy.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v27/sukoon_smart_v27.dart';
import '../v29/sukoon_smart_v29.dart';

/// Version stamp for v30 smart artifacts.
const String sukoonSmartV30Version = '30.0.0';

// Palette (file-local, mirrors v27–v29 anti-slop tokens) ---------------------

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

String _arabicDigits(int v) =>
    v.toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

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

/// A solid sage text action (apply / undo / react). No pill chrome,
/// no glow: a word the host wires up, in the ledger voice.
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
              start: (fill - 4).clamp(0.0, w - 8),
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

// ===========================================================================
// 1. Morning summary learning -> proposed channel rules
// ===========================================================================

/// What the user did with one item in the morning summary.
enum SukoonMorningOutcome { opened, ignored }

extension SukoonMorningOutcomeX on SukoonMorningOutcome {
  String get labelAr => switch (this) {
    SukoonMorningOutcome.opened => 'فتحه من الملخص',
    SukoonMorningOutcome.ignored => 'سابه في الملخص',
  };
}

/// One observed morning-summary outcome for one channel item.
/// The host records these as the user works through the summary;
/// the engine learns from them and nothing else.
@immutable
class SukoonMorningEngagementEvent {
  const SukoonMorningEngagementEvent({
    required this.appId,
    required this.channelId,
    required this.outcome,
    required this.at,
    this.channelLabelAr,
    this.urgency = SukoonNotificationUrgency.normal,
  });

  final String appId;
  final String channelId;

  /// Human channel name for explanations («عروض المتجر»). Falls
  /// back to [channelId] when the host does not supply one.
  final String? channelLabelAr;
  final SukoonMorningOutcome outcome;
  final DateTime at;

  /// Urgent items are excluded from learning (counted separately):
  /// what the user did with an urgent item must never teach the
  /// engine to demote a channel.
  final SukoonNotificationUrgency urgency;

  bool get isUrgent => urgency == SukoonNotificationUrgency.urgent;
  String get labelAr => channelLabelAr ?? channelId;

  Map<String, Object?> toJson() => <String, Object?>{
    'appId': appId,
    'channelId': channelId,
    'channelLabelAr': channelLabelAr,
    'outcome': outcome.name,
    'at': at.toIso8601String(),
    'urgency': urgency.name,
  };

  static SukoonMorningEngagementEvent? fromJson(Map<String, Object?> json) {
    final Object? app = json['appId'];
    final Object? ch = json['channelId'];
    final Object? at = json['at'];
    if (app is! String || ch is! String || at is! String) return null;
    final DateTime? when = DateTime.tryParse(at);
    if (when == null) return null;
    SukoonMorningOutcome outcome = SukoonMorningOutcome.ignored;
    for (final SukoonMorningOutcome o in SukoonMorningOutcome.values) {
      if (o.name == json['outcome']) outcome = o;
    }
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal;
    for (final SukoonNotificationUrgency u
        in SukoonNotificationUrgency.values) {
      if (u.name == json['urgency']) urgency = u;
    }
    return SukoonMorningEngagementEvent(
      appId: app,
      channelId: ch,
      channelLabelAr: json['channelLabelAr'] as String?,
      outcome: outcome,
      at: when,
      urgency: urgency,
    );
  }
}

/// Decayed open/ignore evidence for one channel at one moment.
@immutable
class SukoonMorningChannelStats {
  const SukoonMorningChannelStats({
    required this.appId,
    required this.channelId,
    required this.channelLabelAr,
    required this.decayedOpens,
    required this.decayedIgnores,
    required this.rawOpens,
    required this.rawIgnores,
    required this.urgentExcluded,
    required this.lastSeenAt,
  });

  final String appId;
  final String channelId;
  final String channelLabelAr;

  /// Exponentially decayed weights (half-life in the engine):
  /// an outcome from one half-life ago counts half.
  final double decayedOpens;
  final double decayedIgnores;
  final int rawOpens;
  final int rawIgnores;

  /// Urgent outcomes seen but excluded from the weights above.
  final int urgentExcluded;
  final DateTime? lastSeenAt;

  double get evidence => decayedOpens + decayedIgnores;
  double get openRate => evidence <= 0 ? 0 : decayedOpens / evidence;
  double get ignoreRate => evidence <= 0 ? 0 : decayedIgnores / evidence;

  String get summaryAr =>
      'فتحت ${_arabicDigits(rawOpens)} وسيبت ${_arabicDigits(rawIgnores)} '
      'من «$channelLabelAr» في ملخص الصبح';
}

/// The channel rules the engine can propose (and the host apply).
enum SukoonChannelRuleKind {
  /// Opened almost every morning: stop holding it back.
  deliverImmediately,

  /// Mostly ignored: never interrupt, morning summary only.
  morningSummaryOnly,

  /// Ignored nearly always, with deep evidence: out of the daily
  /// summary entirely, one weekly digest line.
  weeklyDigestOnly,
}

extension SukoonChannelRuleKindX on SukoonChannelRuleKind {
  String get labelAr => switch (this) {
    SukoonChannelRuleKind.deliverImmediately => 'يوصلك فورًا',
    SukoonChannelRuleKind.morningSummaryOnly => 'ملخص الصبح بس',
    SukoonChannelRuleKind.weeklyDigestOnly => 'ملخص أسبوعي بس',
  };

  String get detailAr => switch (this) {
    SukoonChannelRuleKind.deliverImmediately =>
      'ما يستناش الملخص، يوصلك وقت ما ييجي',
    SukoonChannelRuleKind.morningSummaryOnly =>
      'ما يقطعش يومك، يظهر في ملخص الصبح بس',
    SukoonChannelRuleKind.weeklyDigestOnly =>
      'يطلع من ملخص كل يوم، ويتجمع في سطر أسبوعي واحد',
  };

  /// True when the rule holds non-urgent items back.
  bool get isDemotion => this != SukoonChannelRuleKind.deliverImmediately;
}

/// One proposed channel rule: what, why (in Arabic, with the actual
/// numbers), and how sure the engine is. Nothing is applied until
/// the host calls [SukoonMorningLearningEngine.applyProposal].
@immutable
class SukoonChannelRuleProposal {
  const SukoonChannelRuleProposal({
    required this.id,
    required this.appId,
    required this.channelId,
    required this.channelLabelAr,
    required this.kind,
    required this.confidence,
    required this.explanationAr,
    required this.stats,
    required this.proposedAt,
  });

  /// Deterministic: `appId/channelId/kind`.
  final String id;
  final String appId;
  final String channelId;
  final String channelLabelAr;
  final SukoonChannelRuleKind kind;

  /// 0..1. Grows with decayed evidence and with how one-sided the
  /// open/ignore split is; see the engine for the exact formula.
  final double confidence;
  final String explanationAr;
  final SukoonMorningChannelStats stats;
  final DateTime proposedAt;

  String get confidenceLabelAr =>
      'ثقة ${_arabicDigits((confidence * 100).round())}٪';

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'appId': appId,
    'channelId': channelId,
    'channelLabelAr': channelLabelAr,
    'kind': kind.name,
    'confidence': confidence,
    'explanationAr': explanationAr,
    'proposedAt': proposedAt.toIso8601String(),
  };
}

/// An applied channel rule (the host accepted a proposal, or set
/// one directly). Undo restores whatever rule was there before.
@immutable
class SukoonAppliedChannelRule {
  const SukoonAppliedChannelRule({
    required this.appId,
    required this.channelId,
    required this.channelLabelAr,
    required this.kind,
    required this.appliedAt,
    this.fromProposalId,
  });

  final String appId;
  final String channelId;
  final String channelLabelAr;
  final SukoonChannelRuleKind kind;
  final DateTime appliedAt;
  final String? fromProposalId;

  String get key => '$appId/$channelId';

  Map<String, Object?> toJson() => <String, Object?>{
    'appId': appId,
    'channelId': channelId,
    'channelLabelAr': channelLabelAr,
    'kind': kind.name,
    'appliedAt': appliedAt.toIso8601String(),
    'fromProposalId': fromProposalId,
  };

  static SukoonAppliedChannelRule? fromJson(Map<String, Object?> json) {
    final Object? app = json['appId'];
    final Object? ch = json['channelId'];
    final Object? at = json['appliedAt'];
    if (app is! String || ch is! String || at is! String) return null;
    final DateTime? when = DateTime.tryParse(at);
    if (when == null) return null;
    SukoonChannelRuleKind? kind;
    for (final SukoonChannelRuleKind k in SukoonChannelRuleKind.values) {
      if (k.name == json['kind']) kind = k;
    }
    if (kind == null) return null;
    return SukoonAppliedChannelRule(
      appId: app,
      channelId: ch,
      channelLabelAr: json['channelLabelAr'] as String? ?? ch,
      kind: kind,
      appliedAt: when,
      fromProposalId: json['fromProposalId'] as String?,
    );
  }
}

/// What an applied rule (or its absence) means for one incoming
/// notification. Urgent always delivers — the rule is not consulted.
@immutable
class SukoonChannelRuleDecision {
  const SukoonChannelRuleDecision({
    required this.action,
    required this.rule,
    required this.urgentOverride,
    required this.explanationAr,
  });

  /// deliverNow / addToDigest (morning) — weekly digest is also
  /// addToDigest at the v27 level, with [rule] naming the cadence.
  final SukoonRejectionAction action;
  final SukoonAppliedChannelRule? rule;

  /// True when urgency forced delivery past a demoting rule.
  final bool urgentOverride;
  final String explanationAr;

  bool get deliversNow => action == SukoonRejectionAction.deliverNow;
}

/// Learns per-channel rules from morning-summary open/ignore.
///
/// Thresholds (stated, inspectable):
///  * evidence = decayed opens + ignores must reach
///    [minEvidence] (default 4) before anything is proposed;
///  * ignoreRate ≥ 0.90 with evidence ≥ 8 → weekly digest only;
///  * ignoreRate ≥ 0.75 → morning summary only;
///  * openRate ≥ 0.80 → deliver immediately;
///  * anything more mixed proposes nothing — silence is a result.
///
/// Confidence = (1 − e^(−evidence/6)) × extremity, where extremity
/// is how far the dominant rate sits past its threshold, scaled to
/// 0..1. More evidence and a more one-sided split both raise it;
/// it never reaches 1, because people change their minds.
class SukoonMorningLearningEngine {
  SukoonMorningLearningEngine({
    this.halfLifeDays = 14,
    this.minEvidence = 4,
    this.maxEvents = 1000,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// Days for an outcome's weight to halve.
  final double halfLifeDays;

  /// Minimum decayed evidence before a rule is proposed.
  final double minEvidence;

  /// Stored-event cap; oldest events drop first.
  final int maxEvents;
  final DateTime Function() _clock;

  final List<SukoonMorningEngagementEvent> _events =
      <SukoonMorningEngagementEvent>[];
  final Map<String, SukoonAppliedChannelRule> _applied =
      <String, SukoonAppliedChannelRule>{};

  /// Undo stack: (key, rule that was there before, or null).
  final List<(String, SukoonAppliedChannelRule?)> _undoStack =
      <(String, SukoonAppliedChannelRule?)>[];

  /// Dismissed channel key -> (decayed evidence at dismissal, was
  /// a demotion). A dismissed direction returns only after
  /// [dismissalEvidenceGrowth] more decayed evidence accumulates —
  /// including its stronger form (morning-only escalating to
  /// weekly must not sneak past a dismissal).
  final Map<String, (double, bool)> _dismissed = <String, (double, bool)>{};
  static const double dismissalEvidenceGrowth = 2;

  List<SukoonMorningEngagementEvent> get events =>
      List<SukoonMorningEngagementEvent>.unmodifiable(_events);
  List<SukoonAppliedChannelRule> get appliedRules =>
      List<SukoonAppliedChannelRule>.unmodifiable(_applied.values);
  bool get canUndo => _undoStack.isNotEmpty;

  static String _key(String appId, String channelId) => '$appId/$channelId';

  /// Records one morning outcome. Urgent outcomes are stored (so
  /// the count is honest) but excluded from the learned weights.
  void record(SukoonMorningEngagementEvent event) {
    _events.add(event);
    if (_events.length > maxEvents) {
      _events.removeRange(0, _events.length - maxEvents);
    }
  }

  /// Convenience for the common host call.
  void recordOutcome({
    required String appId,
    required String channelId,
    required SukoonMorningOutcome outcome,
    String? channelLabelAr,
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal,
    DateTime? at,
  }) => record(
    SukoonMorningEngagementEvent(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr,
      outcome: outcome,
      at: at ?? _clock(),
      urgency: urgency,
    ),
  );

  double _weight(DateTime eventAt, DateTime at) {
    final double ageDays =
        at.difference(eventAt).inMicroseconds / Duration.microsecondsPerDay;
    if (ageDays <= 0) return 1;
    return math.pow(0.5, ageDays / halfLifeDays).toDouble();
  }

  /// Decayed stats for one channel at [at] (default: clock now).
  SukoonMorningChannelStats statsFor(
    String appId,
    String channelId, {
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    double opens = 0;
    double ignores = 0;
    int rawOpens = 0;
    int rawIgnores = 0;
    int urgentExcluded = 0;
    String label = channelId;
    DateTime? lastSeen;
    for (final SukoonMorningEngagementEvent e in _events) {
      if (e.appId != appId || e.channelId != channelId) continue;
      label = e.labelAr;
      if (lastSeen == null || e.at.isAfter(lastSeen)) lastSeen = e.at;
      if (e.isUrgent) {
        urgentExcluded++;
        continue;
      }
      final double w = _weight(e.at, when);
      if (e.outcome == SukoonMorningOutcome.opened) {
        opens += w;
        rawOpens++;
      } else {
        ignores += w;
        rawIgnores++;
      }
    }
    return SukoonMorningChannelStats(
      appId: appId,
      channelId: channelId,
      channelLabelAr: label,
      decayedOpens: opens,
      decayedIgnores: ignores,
      rawOpens: rawOpens,
      rawIgnores: rawIgnores,
      urgentExcluded: urgentExcluded,
      lastSeenAt: lastSeen,
    );
  }

  /// Stats for every channel ever seen, most evidence first.
  List<SukoonMorningChannelStats> allStats({DateTime? at}) {
    final Set<(String, String)> pairs = <(String, String)>{
      for (final SukoonMorningEngagementEvent e in _events)
        (e.appId, e.channelId),
    };
    final List<SukoonMorningChannelStats> stats = <SukoonMorningChannelStats>[
      for (final (String appId, String channelId) in pairs)
        statsFor(appId, channelId, at: at),
    ]..sort((a, b) => b.evidence.compareTo(a.evidence));
    return stats;
  }

  double _confidence(double evidence, double dominantRate, double threshold) {
    final double evidenceFactor = 1 - math.exp(-evidence / 6);
    final double extremity = ((dominantRate - threshold) / (1 - threshold))
        .clamp(0.0, 1.0);
    // A proposal at the exact threshold still deserves some
    // confidence from its evidence alone; extremity scales the rest.
    return (evidenceFactor * (0.45 + 0.55 * extremity)).clamp(0.0, 0.99);
  }

  /// Current proposals, strongest confidence first. Channels with
  /// an applied rule of the same kind, and dismissed proposals
  /// without enough new evidence, are not re-proposed.
  List<SukoonChannelRuleProposal> proposals({DateTime? at}) {
    final DateTime when = at ?? _clock();
    final List<SukoonChannelRuleProposal> out = <SukoonChannelRuleProposal>[];
    for (final SukoonMorningChannelStats stats in allStats(at: when)) {
      if (stats.evidence < minEvidence) continue;
      final SukoonChannelRuleKind? kind;
      final double threshold;
      final double dominantRate;
      if (stats.ignoreRate >= 0.90 && stats.evidence >= 8) {
        kind = SukoonChannelRuleKind.weeklyDigestOnly;
        threshold = 0.90;
        dominantRate = stats.ignoreRate;
      } else if (stats.ignoreRate >= 0.75) {
        kind = SukoonChannelRuleKind.morningSummaryOnly;
        threshold = 0.75;
        dominantRate = stats.ignoreRate;
      } else if (stats.openRate >= 0.80) {
        kind = SukoonChannelRuleKind.deliverImmediately;
        threshold = 0.80;
        dominantRate = stats.openRate;
      } else {
        continue;
      }
      final String id = '${stats.appId}/${stats.channelId}/${kind.name}';
      final SukoonAppliedChannelRule? applied =
          _applied[_key(stats.appId, stats.channelId)];
      if (applied != null && applied.kind == kind) continue;
      final (double, bool)? dismissed =
          _dismissed[_key(stats.appId, stats.channelId)];
      if (dismissed != null &&
          dismissed.$2 == kind.isDemotion &&
          stats.evidence < dismissed.$1 + dismissalEvidenceGrowth) {
        continue;
      }
      final double confidence = _confidence(
        stats.evidence,
        dominantRate,
        threshold,
      );
      out.add(
        SukoonChannelRuleProposal(
          id: id,
          appId: stats.appId,
          channelId: stats.channelId,
          channelLabelAr: stats.channelLabelAr,
          kind: kind,
          confidence: confidence,
          explanationAr: _explain(stats, kind),
          stats: stats,
          proposedAt: when,
        ),
      );
    }
    out.sort((a, b) => b.confidence.compareTo(a.confidence));
    return out;
  }

  String _explain(SukoonMorningChannelStats stats, SukoonChannelRuleKind kind) {
    final String counts =
        'فتحت ${_arabicDigits(stats.rawOpens)} وسيبت '
        '${_arabicDigits(stats.rawIgnores)} من «${stats.channelLabelAr}» '
        'في ملخص الصبح، والأحدث وزنها أكبر';
    return switch (kind) {
      SukoonChannelRuleKind.deliverImmediately =>
        '$counts. واضح إنها بتفرق معاك، فبنقترح: ${kind.labelAr} — '
            '${kind.detailAr}.',
      SukoonChannelRuleKind.morningSummaryOnly =>
        '$counts. بنقترح: ${kind.labelAr} — ${kind.detailAr}. '
            'والعاجل منها هيفضل يوصلك فورًا مهما حصل.',
      SukoonChannelRuleKind.weeklyDigestOnly =>
        '$counts. بنقترح: ${kind.labelAr} — ${kind.detailAr}. '
            'والعاجل منها هيفضل يوصلك فورًا مهما حصل.',
    };
  }

  /// Applies a proposal. Returns the applied rule; undoable.
  SukoonAppliedChannelRule applyProposal(
    SukoonChannelRuleProposal proposal, {
    DateTime? at,
  }) {
    final String key = _key(proposal.appId, proposal.channelId);
    _undoStack.add((key, _applied[key]));
    final SukoonAppliedChannelRule rule = SukoonAppliedChannelRule(
      appId: proposal.appId,
      channelId: proposal.channelId,
      channelLabelAr: proposal.channelLabelAr,
      kind: proposal.kind,
      appliedAt: at ?? _clock(),
      fromProposalId: proposal.id,
    );
    _applied[key] = rule;
    return rule;
  }

  /// Sets a rule directly (host UI, not a proposal). Undoable.
  SukoonAppliedChannelRule applyRule({
    required String appId,
    required String channelId,
    required SukoonChannelRuleKind kind,
    String? channelLabelAr,
    DateTime? at,
  }) {
    final String key = _key(appId, channelId);
    _undoStack.add((key, _applied[key]));
    final SukoonAppliedChannelRule rule = SukoonAppliedChannelRule(
      appId: appId,
      channelId: channelId,
      channelLabelAr: channelLabelAr ?? channelId,
      kind: kind,
      appliedAt: at ?? _clock(),
    );
    _applied[key] = rule;
    return rule;
  }

  /// Removes an applied rule. Undoable. False when none existed.
  bool removeRule(String appId, String channelId) {
    final String key = _key(appId, channelId);
    if (!_applied.containsKey(key)) return false;
    _undoStack.add((key, _applied[key]));
    _applied.remove(key);
    return true;
  }

  /// Undoes the last apply/remove, restoring the previous rule
  /// (or none). Returns what was restored, or null when the stack
  /// is empty / the previous state was "no rule" — check [canUndo]
  /// before calling to tell those apart.
  SukoonAppliedChannelRule? undoLastApply() {
    if (_undoStack.isEmpty) return null;
    final (String key, SukoonAppliedChannelRule? previous) = _undoStack
        .removeLast();
    if (previous == null) {
      _applied.remove(key);
    } else {
      _applied[key] = previous;
    }
    return previous;
  }

  /// Dismisses a proposal: it will not return until the channel
  /// gathers [dismissalEvidenceGrowth] more decayed evidence.
  void dismissProposal(SukoonChannelRuleProposal proposal) {
    _dismissed[_key(proposal.appId, proposal.channelId)] = (
      proposal.stats.evidence,
      proposal.kind.isDemotion,
    );
  }

  SukoonAppliedChannelRule? ruleFor(String appId, String channelId) =>
      _applied[_key(appId, channelId)];

  /// What the applied rules say about one incoming notification.
  /// Urgent is never blocked — not by a demoting rule, not ever.
  SukoonChannelRuleDecision decide({
    required String appId,
    required String channelId,
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal,
  }) {
    final SukoonAppliedChannelRule? rule = ruleFor(appId, channelId);
    if (urgency == SukoonNotificationUrgency.urgent) {
      return SukoonChannelRuleDecision(
        action: SukoonRejectionAction.deliverNow,
        rule: rule,
        urgentOverride: rule != null && rule.kind.isDemotion,
        explanationAr: rule != null && rule.kind.isDemotion
            ? 'ده عاجل من «${rule.channelLabelAr}»، فهيوصلك فورًا — '
                  'قاعدة «${rule.kind.labelAr}» ما بتمسكش العاجل أبدًا.'
            : 'ده عاجل، فهيوصلك فورًا.',
      );
    }
    if (rule == null) {
      return const SukoonChannelRuleDecision(
        action: SukoonRejectionAction.deliverNow,
        rule: null,
        urgentOverride: false,
        explanationAr:
            'مفيش قاعدة متعلمة للقناة دي، فالجدولة العادية هي اللي تقرر.',
      );
    }
    return switch (rule.kind) {
      SukoonChannelRuleKind.deliverImmediately => SukoonChannelRuleDecision(
        action: SukoonRejectionAction.deliverNow,
        rule: rule,
        urgentOverride: false,
        explanationAr:
            'قاعدة «${rule.channelLabelAr}» اللي وافقت عليها: '
            '${rule.kind.labelAr}، فهيوصلك دلوقتي.',
      ),
      SukoonChannelRuleKind.morningSummaryOnly => SukoonChannelRuleDecision(
        action: SukoonRejectionAction.addToDigest,
        rule: rule,
        urgentOverride: false,
        explanationAr:
            'قاعدة «${rule.channelLabelAr}» اللي وافقت عليها: '
            '${rule.kind.labelAr}، فهيستنى ملخص الصبح.',
      ),
      SukoonChannelRuleKind.weeklyDigestOnly => SukoonChannelRuleDecision(
        action: SukoonRejectionAction.addToDigest,
        rule: rule,
        urgentOverride: false,
        explanationAr:
            'قاعدة «${rule.channelLabelAr}» اللي وافقت عليها: '
            '${rule.kind.labelAr}، فهيتجمع في الملخص الأسبوعي.',
      ),
    };
  }

  /// [decide] for a v29 incoming notification.
  SukoonChannelRuleDecision decideForNotification(
    SukoonIncomingNotification notification,
  ) => decide(
    appId: notification.appId,
    channelId: notification.channelId,
    urgency: notification.urgency,
  );

  String encode() => jsonEncode(<String, Object?>{
    'version': sukoonSmartV30Version,
    'halfLifeDays': halfLifeDays,
    'minEvidence': minEvidence,
    'events': _events.map((e) => e.toJson()).toList(),
    'applied': _applied.values.map((r) => r.toJson()).toList(),
    'dismissed': <String, Object?>{
      for (final MapEntry<String, (double, bool)> e in _dismissed.entries)
        e.key: <String, Object?>{
          'evidence': e.value.$1,
          'demotion': e.value.$2,
        },
    },
  });

  /// Restores an encoded engine. Corrupt rows are skipped, never
  /// thrown on; a wholly corrupt payload yields an empty engine.
  static SukoonMorningLearningEngine decode(
    String encoded, {
    DateTime Function()? clock,
  }) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map<String, Object?>) {
        final SukoonMorningLearningEngine engine = SukoonMorningLearningEngine(
          halfLifeDays: (decoded['halfLifeDays'] as num?)?.toDouble() ?? 14,
          minEvidence: (decoded['minEvidence'] as num?)?.toDouble() ?? 4,
          clock: clock,
        );
        final Object? events = decoded['events'];
        if (events is List<Object?>) {
          for (final Object? row in events) {
            if (row is Map<String, Object?>) {
              final SukoonMorningEngagementEvent? e =
                  SukoonMorningEngagementEvent.fromJson(row);
              if (e != null) engine.record(e);
            }
          }
        }
        final Object? applied = decoded['applied'];
        if (applied is List<Object?>) {
          for (final Object? row in applied) {
            if (row is Map<String, Object?>) {
              final SukoonAppliedChannelRule? r =
                  SukoonAppliedChannelRule.fromJson(row);
              if (r != null) engine._applied[r.key] = r;
            }
          }
        }
        final Object? dismissed = decoded['dismissed'];
        if (dismissed is Map<String, Object?>) {
          dismissed.forEach((String k, Object? v) {
            if (v is Map<String, Object?> && v['evidence'] is num) {
              engine._dismissed[k] = (
                (v['evidence'] as num).toDouble(),
                v['demotion'] == true,
              );
            }
          });
        }
        return engine;
      }
    } on FormatException {
      // fall through to empty
    }
    return SukoonMorningLearningEngine(clock: clock);
  }
}

/// One proposed rule as a ledger panel: explanation first, then
/// the numbers behind it, then apply / dismiss as plain words.
class SukoonChannelRuleProposalCard extends StatelessWidget {
  const SukoonChannelRuleProposalCard({
    super.key,
    required this.proposal,
    this.onApply,
    this.onDismiss,
  });
  final SukoonChannelRuleProposal proposal;
  final VoidCallback? onApply;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _CardHead(
          kickerAr: 'قاعدة مقترحة من ملخص الصبح',
          titleAr: '«${proposal.channelLabelAr}»: ${proposal.kind.labelAr}',
          noteAr: proposal.explanationAr,
        ),
        _Meter(fraction: proposal.confidence),
        const SizedBox(height: 4),
        _LedgerRow(
          index: '01',
          label: 'الثقة في الاقتراح',
          value: proposal.confidenceLabelAr,
          note: 'بتزيد مع تكرار نفس السلوك، وبتقل مع الوقت لو بطلته',
        ),
        _LedgerRow(
          index: '02',
          label: 'اللي شفناه في الملخص',
          value:
              '${_arabicDigits(proposal.stats.rawOpens)} فتح / '
              '${_arabicDigits(proposal.stats.rawIgnores)} سيب',
          note: 'الأحدث وزنها أكبر — الوزن بيقل للنص كل أسبوعين',
          last: true,
        ),
        if (onApply != null || onDismiss != null)
          Wrap(
            spacing: 20,
            children: <Widget>[
              if (onApply != null)
                _TextAction(labelAr: 'طبّق القاعدة', onTap: onApply!),
              if (onDismiss != null)
                _TextAction(labelAr: 'مش دلوقتي', onTap: onDismiss!),
            ],
          ),
      ],
    ),
  );
}

// ===========================================================================
// 2. Duet local recording alignment (onsets in, corrected timeline out)
// ===========================================================================

/// One paired onset: where it sits in the reference take, where it
/// was heard in the guest take, and where it lands after correction.
@immutable
class SukoonAlignedOnset {
  const SukoonAlignedOnset({
    required this.referenceMs,
    required this.guestMs,
    required this.correctedGuestMs,
    required this.residualMs,
    required this.isInlier,
  });

  final double referenceMs;
  final double guestMs;

  /// Guest onset mapped onto the reference timeline:
  /// `(guestMs - offsetMs) / driftRatio`.
  final double correctedGuestMs;

  /// correctedGuestMs − referenceMs. Positive = still late.
  final double residualMs;

  /// |residual| within the aligner's tolerance.
  final bool isInlier;

  Map<String, Object?> toJson() => <String, Object?>{
    'referenceMs': _round3(referenceMs),
    'guestMs': _round3(guestMs),
    'correctedGuestMs': _round3(correctedGuestMs),
    'residualMs': _round3(residualMs),
    'inlier': isInlier,
  };
}

double _round3(double v) => (v * 1000).round() / 1000;

/// The fitted alignment between two takes.
///
/// Model: `guestMs ≈ offsetMs + driftRatio × referenceMs`.
/// [offsetMs] is how late the guest take starts (negative = early);
/// [driftRatio] above 1 means the guest clock runs fast, so the
/// gap grows over the take.
@immutable
class SukoonDuetAlignment {
  const SukoonDuetAlignment({
    required this.offsetMs,
    required this.driftRatio,
    required this.score,
    required this.verdictAr,
    required this.explanationAr,
    required this.onsets,
    required this.medianAbsResidualMs,
    required this.p90AbsResidualMs,
    required this.inlierRatio,
    required this.toleranceMs,
    required this.unpairedReference,
    required this.unpairedGuest,
    required this.sufficientData,
  });

  final double offsetMs;
  final double driftRatio;

  /// 0..100. 100 needs every onset an inlier with ~0 residual;
  /// see [SukoonDuetAligner] for the exact formula.
  final double score;
  final String verdictAr;
  final String explanationAr;
  final List<SukoonAlignedOnset> onsets;
  final double medianAbsResidualMs;
  final double p90AbsResidualMs;
  final double inlierRatio;
  final double toleranceMs;

  /// Onsets beyond the shorter take (paired by order; extras are
  /// reported, never silently dropped from the count).
  final int unpairedReference;
  final int unpairedGuest;

  /// False with fewer than 2 paired onsets: offset may still be
  /// reported from a single pair, drift/score are not meaningful.
  final bool sufficientData;

  double get driftPpm => (driftRatio - 1) * 1000000;
  double get driftMsPerMinute => (driftRatio - 1) * 60000;
  int get pairedCount => onsets.length;
  int get inlierCount => onsets.where((o) => o.isInlier).length;

  List<double> get correctedGuestOnsetsMs => <double>[
    for (final SukoonAlignedOnset o in onsets) o.correctedGuestMs,
  ];

  /// Maps any guest-timeline timestamp onto the reference timeline
  /// (for correcting the whole take, not just its onsets).
  double correctGuestMs(double guestMs) =>
      driftRatio == 0 ? guestMs - offsetMs : (guestMs - offsetMs) / driftRatio;

  /// Inverse of [correctGuestMs].
  double guestMsForReference(double referenceMs) =>
      offsetMs + driftRatio * referenceMs;

  Map<String, Object?> toJson() => <String, Object?>{
    'version': sukoonSmartV30Version,
    'offsetMs': _round3(offsetMs),
    'driftRatio': driftRatio,
    'driftPpm': _round3(driftPpm),
    'driftMsPerMinute': _round3(driftMsPerMinute),
    'score': _round3(score),
    'verdictAr': verdictAr,
    'toleranceMs': toleranceMs,
    'medianAbsResidualMs': _round3(medianAbsResidualMs),
    'p90AbsResidualMs': _round3(p90AbsResidualMs),
    'inlierRatio': _round3(inlierRatio),
    'sufficientData': sufficientData,
    'unpairedReference': unpairedReference,
    'unpairedGuest': unpairedGuest,
    'onsets': onsets.map((o) => o.toJson()).toList(),
    'correctedGuestOnsetsMs': correctedGuestOnsetsMs.map(_round3).toList(),
  };

  /// The corrected timeline as a JSON string for the host's mixer /
  /// exporter. Deterministic: same onsets in, same string out.
  String exportJson() => jsonEncode(toJson());
}

/// Robust offset+drift fit between two takes' onset timestamps.
///
/// The host supplies onsets (its own detector, its own audio —
/// none of that lives here), paired by order: the i-th reference
/// onset is the same musical moment as the i-th guest onset.
/// Extra onsets past the shorter take are counted as unpaired.
///
/// Fit: Theil–Sen slope (median of pairwise slopes — a few wrong
/// taps cannot bend it the way least squares would), then median
/// intercept. With many onsets the pairwise set is deterministically
/// thinned (stride sampling) so the fit stays fast and repeatable.
///
/// Score: `100 × inlierRatio − 0.5 × medianAbsResidualMs`, clamped
/// 0..100, where an inlier lands within [toleranceMs] after
/// correction. It rewards both landing together and landing tight.
class SukoonDuetAligner {
  const SukoonDuetAligner({this.toleranceMs = 40, this.maxSlopePairs = 4000});

  /// Residual (ms) still counted as "together".
  final double toleranceMs;

  /// Cap on Theil–Sen pairwise slopes (deterministic thinning).
  final int maxSlopePairs;

  static double _median(List<double> values) {
    if (values.isEmpty) return 0;
    final List<double> sorted = List<double>.of(values)..sort();
    final int mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }

  static double _percentile(List<double> values, double p) {
    if (values.isEmpty) return 0;
    final List<double> sorted = List<double>.of(values)..sort();
    final int index = (p * (sorted.length - 1)).round();
    return sorted[index.clamp(0, sorted.length - 1)];
  }

  SukoonDuetAlignment align({
    required List<double> referenceOnsetsMs,
    required List<double> guestOnsetsMs,
  }) {
    final List<double> ref = List<double>.of(referenceOnsetsMs)..sort();
    final List<double> guest = List<double>.of(guestOnsetsMs)..sort();
    final int paired = math.min(ref.length, guest.length);
    final int unpairedRef = ref.length - paired;
    final int unpairedGuest = guest.length - paired;

    if (paired == 0) {
      return SukoonDuetAlignment(
        offsetMs: 0,
        driftRatio: 1,
        score: 0,
        verdictAr: 'مفيش بدايات كفاية للمحاذاة',
        explanationAr:
            'محتاجين بدايات نغمات من التسجيلين عشان نحسب الفرق بينهم — '
            'لسه ما وصلناش حاجة نقارنها.',
        onsets: const <SukoonAlignedOnset>[],
        medianAbsResidualMs: 0,
        p90AbsResidualMs: 0,
        inlierRatio: 0,
        toleranceMs: toleranceMs,
        unpairedReference: unpairedRef,
        unpairedGuest: unpairedGuest,
        sufficientData: false,
      );
    }
    if (paired == 1) {
      final double offset = guest[0] - ref[0];
      return SukoonDuetAlignment(
        offsetMs: offset,
        driftRatio: 1,
        score: 0,
        verdictAr: 'بداية واحدة بس — الفرق معروف، الانجراف لأ',
        explanationAr:
            'من بداية واحدة نقدر نقول التسجيل التاني '
            '${offset >= 0 ? 'متأخر' : 'سابق'} بـ${offset.abs().round()} '
            'مللي ثانية، بس الانجراف محتاج بدايات على طول التسجيل.',
        onsets: <SukoonAlignedOnset>[
          SukoonAlignedOnset(
            referenceMs: ref[0],
            guestMs: guest[0],
            correctedGuestMs: ref[0],
            residualMs: 0,
            isInlier: true,
          ),
        ],
        medianAbsResidualMs: 0,
        p90AbsResidualMs: 0,
        inlierRatio: 1,
        toleranceMs: toleranceMs,
        unpairedReference: unpairedRef,
        unpairedGuest: unpairedGuest,
        sufficientData: false,
      );
    }

    // Theil–Sen slope over pairs far enough apart in reference
    // time for the slope to mean something (>50ms).
    final List<double> slopes = <double>[];
    final int stride = math.max(
      1,
      (paired * (paired - 1) ~/ 2) ~/ math.max(1, maxSlopePairs),
    );
    int pairIndex = 0;
    for (int i = 0; i < paired; i++) {
      for (int j = i + 1; j < paired; j++) {
        pairIndex++;
        if ((pairIndex - 1) % stride != 0) continue;
        final double dx = ref[j] - ref[i];
        if (dx <= 50) continue;
        slopes.add((guest[j] - guest[i]) / dx);
      }
    }
    double drift = slopes.isEmpty ? 1 : _median(slopes);
    // A fitted drift outside ±5% is a pairing problem, not a clock;
    // clamp so correction stays sane and the score tells the story.
    drift = drift.clamp(0.95, 1.05);
    final double offset = _median(<double>[
      for (int i = 0; i < paired; i++) guest[i] - drift * ref[i],
    ]);

    final List<SukoonAlignedOnset> onsets = <SukoonAlignedOnset>[];
    final List<double> absResiduals = <double>[];
    int inliers = 0;
    for (int i = 0; i < paired; i++) {
      final double corrected = (guest[i] - offset) / drift;
      final double residual = corrected - ref[i];
      final bool inlier = residual.abs() <= toleranceMs;
      if (inlier) inliers++;
      absResiduals.add(residual.abs());
      onsets.add(
        SukoonAlignedOnset(
          referenceMs: ref[i],
          guestMs: guest[i],
          correctedGuestMs: corrected,
          residualMs: residual,
          isInlier: inlier,
        ),
      );
    }
    final double medianAbs = _median(absResiduals);
    final double p90Abs = _percentile(absResiduals, 0.9);
    final double inlierRatio = inliers / paired;
    final double score = (100 * inlierRatio - 0.5 * medianAbs).clamp(
      0.0,
      100.0,
    );

    final String verdict = switch (score) {
      >= 90 => 'محاذاة ممتازة — التسجيلين على بعض',
      >= 75 => 'محاذاة كويسة — فرق بسيط ما يتلاحظش',
      >= 50 => 'محاذاة مقبولة — في بدايات برّه مكانها',
      _ => 'المحاذاة ضعيفة — الأفضل إعادة التسجيل',
    };
    final String direction = offset.abs() < 5
        ? 'البداية تقريبًا في نفس اللحظة'
        : offset > 0
        ? 'التسجيل التاني متأخر ${offset.round()} مللي ثانية في البداية'
        : 'التسجيل التاني سابق ${offset.abs().round()} مللي ثانية في البداية';
    final double perMinute = (drift - 1) * 60000;
    final String driftNote = perMinute.abs() < 1
        ? 'ومفيش انجراف يذكر على طول التسجيل'
        : 'وبينجرف ${perMinute.abs().toStringAsFixed(1)} مللي ثانية '
              'كل دقيقة ${perMinute > 0 ? 'لقدام' : 'لورا'}';
    final String explanation =
        '$direction، $driftNote. بعد التصحيح، نص البدايات في حدود '
        '${medianAbs.round()} مللي ثانية من مكانها، و'
        '${_arabicDigits(inliers)} من ${_arabicDigits(paired)} بداية '
        'جوه حد الـ${toleranceMs.round()} مللي ثانية.'
        '${unpairedRef + unpairedGuest > 0 ? ' في بدايات زيادة من غير مقابل اتحسبت لوحدها.' : ''}';

    return SukoonDuetAlignment(
      offsetMs: offset,
      driftRatio: drift,
      score: score,
      verdictAr: verdict,
      explanationAr: explanation,
      onsets: List<SukoonAlignedOnset>.unmodifiable(onsets),
      medianAbsResidualMs: medianAbs,
      p90AbsResidualMs: p90Abs,
      inlierRatio: inlierRatio,
      toleranceMs: toleranceMs,
      unpairedReference: unpairedRef,
      unpairedGuest: unpairedGuest,
      sufficientData: true,
    );
  }
}

/// Two (optionally three) onset timelines: reference, guest as
/// recorded, and guest after correction — so the offset and its
/// fix are visible, not just scored. Solid dots on hairlines;
/// time runs left-to-right (it is a time axis, not prose).
class SukoonAlignmentTimeline extends StatelessWidget {
  const SukoonAlignmentTimeline({
    super.key,
    required this.alignment,
    this.referenceLabelAr = 'التسجيل الأساسي',
    this.guestLabelAr = 'التسجيل التاني',
    this.correctedLabelAr = 'بعد التصحيح',
    this.showCorrected = true,
  });

  final SukoonDuetAlignment alignment;
  final String referenceLabelAr;
  final String guestLabelAr;
  final String correctedLabelAr;
  final bool showCorrected;

  @override
  Widget build(BuildContext context) {
    final List<(String, List<double>, Color)> rows =
        <(String, List<double>, Color)>[
          (
            referenceLabelAr,
            <double>[for (final o in alignment.onsets) o.referenceMs],
            _ink,
          ),
          (
            guestLabelAr,
            <double>[for (final o in alignment.onsets) o.guestMs],
            _muted,
          ),
          if (showCorrected)
            (correctedLabelAr, alignment.correctedGuestOnsetsMs, _sage),
        ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final (String label, List<double> times, Color color) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 104,
                  child: Text(label, style: _body(12.5, FontWeight.w700, _ink)),
                ),
                Expanded(
                  child: CustomPaint(
                    size: const Size(double.infinity, 18),
                    painter: _TimelinePainter(
                      timesMs: times,
                      allTimesMs: <double>[
                        for (final o in alignment.onsets) ...<double>[
                          o.referenceMs,
                          o.guestMs,
                          o.correctedGuestMs,
                        ],
                      ],
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.timesMs,
    required this.allTimesMs,
    required this.color,
  });
  final List<double> timesMs;
  final List<double> allTimesMs;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = _hairline
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      line,
    );
    if (allTimesMs.isEmpty) return;
    double lo = allTimesMs.first;
    double hi = allTimesMs.first;
    for (final double t in allTimesMs) {
      lo = math.min(lo, t);
      hi = math.max(hi, t);
    }
    final double span = math.max(1, hi - lo);
    final Paint dot = Paint()..color = color;
    final Paint seed = Paint()..color = _gold;
    for (int i = 0; i < timesMs.length; i++) {
      final double x = 6 + (size.width - 12) * (timesMs[i] - lo) / span;
      canvas.drawCircle(
        Offset(x, size.height / 2),
        i == 0 ? 4.5 : 3.5,
        i == 0 ? seed : dot,
      );
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter oldDelegate) =>
      oldDelegate.timesMs != timesMs || oldDelegate.color != color;
}

/// Alignment verdict panel: score meter, timelines, ledger of
/// offset / drift / residuals.
class SukoonDuetAlignmentCard extends StatelessWidget {
  const SukoonDuetAlignmentCard({super.key, required this.alignment});
  final SukoonDuetAlignment alignment;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _CardHead(
          kickerAr: 'محاذاة تسجيل الدويتو',
          titleAr: alignment.verdictAr,
          noteAr: alignment.explanationAr,
        ),
        _Meter(fraction: alignment.score / 100),
        const SizedBox(height: 4),
        SukoonAlignmentTimeline(alignment: alignment),
        _LedgerRow(
          index: '01',
          label: 'درجة المحاذاة',
          value: '${_arabicDigits(alignment.score.round())} من ١٠٠',
          note:
              '${_arabicDigits(alignment.inlierCount)} من '
              '${_arabicDigits(alignment.pairedCount)} بداية جوه الحد',
        ),
        _LedgerRow(
          index: '02',
          label: 'فرق البداية',
          value: '${alignment.offsetMs.round()} مللي ثانية',
          note: alignment.offsetMs >= 0
              ? 'التسجيل التاني متأخر، والتصحيح بيقدّمه'
              : 'التسجيل التاني سابق، والتصحيح بيأخّره',
        ),
        _LedgerRow(
          index: '03',
          label: 'الانجراف',
          value: '${alignment.driftMsPerMinute.toStringAsFixed(1)} مللي/دقيقة',
          note:
              'الفرق الوسيط بعد التصحيح '
              '${alignment.medianAbsResidualMs.round()} مللي ثانية',
          last: true,
        ),
      ],
    ),
  );
}

// ===========================================================================
// 3. Audience room — silent listeners, gentle reactions, host controls
// ===========================================================================

/// Where the audience room is right now.
enum SukoonAudienceRoomPhase { waiting, live, paused, ended }

extension SukoonAudienceRoomPhaseX on SukoonAudienceRoomPhase {
  String get labelAr => switch (this) {
    SukoonAudienceRoomPhase.waiting => 'مستنيين البداية',
    SukoonAudienceRoomPhase.live => 'شغال دلوقتي',
    SukoonAudienceRoomPhase.paused => 'واقفين شوية',
    SukoonAudienceRoomPhase.ended => 'خلصت الجلسة',
  };
}

/// The only two things a silent listener can send. Applause for
/// the moment, a seed for the quiet one — both rate-limited.
enum SukoonAudienceReactionKind { applause, seed }

extension SukoonAudienceReactionKindX on SukoonAudienceReactionKind {
  String get labelAr => switch (this) {
    SukoonAudienceReactionKind.applause => 'تصفيق',
    SukoonAudienceReactionKind.seed => 'بذرة',
  };
}

/// One silent listener. There is deliberately no speak/chat flag:
/// in this room, listening is the role and reactions are the voice.
@immutable
class SukoonAudienceMember {
  const SukoonAudienceMember({
    required this.id,
    required this.nameAr,
    required this.joinedAt,
  });
  final String id;
  final String nameAr;
  final DateTime joinedAt;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'nameAr': nameAr,
    'joinedAt': joinedAt.toIso8601String(),
  };

  static SukoonAudienceMember? fromJson(Map<String, Object?> json) {
    final Object? id = json['id'];
    final Object? name = json['nameAr'];
    final Object? at = json['joinedAt'];
    if (id is! String || name is! String || at is! String) return null;
    final DateTime? when = DateTime.tryParse(at);
    if (when == null) return null;
    return SukoonAudienceMember(id: id, nameAr: name, joinedAt: when);
  }
}

/// One accepted reaction.
@immutable
class SukoonAudienceReaction {
  const SukoonAudienceReaction({
    required this.memberId,
    required this.kind,
    required this.at,
  });
  final String memberId;
  final SukoonAudienceReactionKind kind;
  final DateTime at;

  Map<String, Object?> toJson() => <String, Object?>{
    'memberId': memberId,
    'kind': kind.name,
    'at': at.toIso8601String(),
  };

  static SukoonAudienceReaction? fromJson(Map<String, Object?> json) {
    final Object? id = json['memberId'];
    final Object? at = json['at'];
    if (id is! String || at is! String) return null;
    final DateTime? when = DateTime.tryParse(at);
    if (when == null) return null;
    SukoonAudienceReactionKind? kind;
    for (final SukoonAudienceReactionKind k
        in SukoonAudienceReactionKind.values) {
      if (k.name == json['kind']) kind = k;
    }
    if (kind == null) return null;
    return SukoonAudienceReaction(memberId: id, kind: kind, at: when);
  }
}

/// Outcome of a join attempt.
@immutable
class SukoonAudienceJoinResult {
  const SukoonAudienceJoinResult({
    required this.accepted,
    required this.waitlisted,
    required this.position,
    required this.reasonAr,
  });

  /// In the room now.
  final bool accepted;

  /// Room was full; queued instead (position is 1-based there).
  final bool waitlisted;

  /// Seat number when accepted, queue position when waitlisted,
  /// 0 when neither (room ended / already in).
  final int position;
  final String reasonAr;
}

/// Outcome of a reaction attempt.
@immutable
class SukoonAudienceReactionResult {
  const SukoonAudienceReactionResult({
    required this.accepted,
    required this.rateLimited,
    required this.reasonAr,
    this.retryAfter,
  });
  final bool accepted;

  /// Rejected only because this listener reacted too often in the
  /// window — the room itself is fine.
  final bool rateLimited;
  final String reasonAr;

  /// When rate-limited: how long until the oldest reaction in the
  /// window expires and another is allowed.
  final Duration? retryAfter;
}

/// Outcome of a host control.
@immutable
class SukoonAudienceHostResult {
  const SukoonAudienceHostResult({
    required this.applied,
    required this.reasonAr,
  });
  final bool applied;
  final String reasonAr;
}

/// A silent-listener audience room.
///
/// Rules (stated, inspectable):
///  * capacity counts listeners, not the host; a full room queues
///    newcomers on a waitlist and promotes in order on leave;
///  * reactions are accepted only while [phase] is live and the
///    host has reactions enabled;
///  * each listener may send at most [maxReactionsPerWindow]
///    reactions per rolling [reactionWindow] — applause and seed
///    share the budget, so alternating cannot flood either;
///  * only the host (by [hostId]) can start/pause/resume/end,
///    change capacity, toggle reactions, or remove a listener;
///  * ending the room keeps the counts readable for the summary.
///
/// Transport (who hears what) is the host app's; this is the
/// deterministic room logic it feeds events into.
class SukoonAudienceRoom {
  SukoonAudienceRoom({
    required this.hostId,
    this.hostNameAr = 'المضيف',
    this.capacity = 50,
    this.maxReactionsPerWindow = 5,
    this.reactionWindow = const Duration(seconds: 10),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final String hostId;
  final String hostNameAr;

  /// Listener seats (host not counted). Host-adjustable.
  int capacity;

  /// Per-listener reaction budget per [reactionWindow].
  final int maxReactionsPerWindow;
  final Duration reactionWindow;
  final DateTime Function() _clock;

  SukoonAudienceRoomPhase _phase = SukoonAudienceRoomPhase.waiting;
  bool _reactionsEnabled = true;
  final List<SukoonAudienceMember> _members = <SukoonAudienceMember>[];
  final List<SukoonAudienceMember> _waitlist = <SukoonAudienceMember>[];
  final List<SukoonAudienceReaction> _reactions = <SukoonAudienceReaction>[];

  SukoonAudienceRoomPhase get phase => _phase;
  bool get reactionsEnabled => _reactionsEnabled;
  List<SukoonAudienceMember> get members =>
      List<SukoonAudienceMember>.unmodifiable(_members);
  List<SukoonAudienceMember> get waitlist =>
      List<SukoonAudienceMember>.unmodifiable(_waitlist);
  List<SukoonAudienceReaction> get reactions =>
      List<SukoonAudienceReaction>.unmodifiable(_reactions);
  int get listenerCount => _members.length;
  bool get isFull => _members.length >= capacity;
  double get occupancy => capacity <= 0 ? 1 : _members.length / capacity;
  int get applauseCount => _reactions
      .where((r) => r.kind == SukoonAudienceReactionKind.applause)
      .length;
  int get seedCount =>
      _reactions.where((r) => r.kind == SukoonAudienceReactionKind.seed).length;

  bool isMember(String memberId) => _members.any((m) => m.id == memberId);
  bool isWaitlisted(String memberId) => _waitlist.any((m) => m.id == memberId);

  String get summaryAr =>
      '${_phase.labelAr} — ${_arabicDigits(listenerCount)} مستمع '
      'من ${_arabicDigits(capacity)}، '
      '${_arabicDigits(applauseCount)} تصفيق و'
      '${_arabicDigits(seedCount)} بذرة'
      '${_waitlist.isEmpty ? '' : '، و${_arabicDigits(_waitlist.length)} مستنيين مكان'}';

  /// Joins as a silent listener, or queues when the room is full.
  SukoonAudienceJoinResult join({
    required String memberId,
    required String nameAr,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    if (_phase == SukoonAudienceRoomPhase.ended) {
      return const SukoonAudienceJoinResult(
        accepted: false,
        waitlisted: false,
        position: 0,
        reasonAr: 'الجلسة خلصت، فمفيش دخول دلوقتي.',
      );
    }
    if (memberId == hostId) {
      return const SukoonAudienceJoinResult(
        accepted: false,
        waitlisted: false,
        position: 0,
        reasonAr: 'المضيف مش بيتحسب من المستمعين.',
      );
    }
    if (isMember(memberId)) {
      return SukoonAudienceJoinResult(
        accepted: true,
        waitlisted: false,
        position: _members.indexWhere((m) => m.id == memberId) + 1,
        reasonAr: 'انت أصلًا جوه الأوضة.',
      );
    }
    if (isWaitlisted(memberId)) {
      return SukoonAudienceJoinResult(
        accepted: false,
        waitlisted: true,
        position: _waitlist.indexWhere((m) => m.id == memberId) + 1,
        reasonAr: 'انت في قايمة الانتظار، وأول مكان يفضى هتدخل.',
      );
    }
    final SukoonAudienceMember member = SukoonAudienceMember(
      id: memberId,
      nameAr: nameAr,
      joinedAt: when,
    );
    if (!isFull) {
      _members.add(member);
      return SukoonAudienceJoinResult(
        accepted: true,
        waitlisted: false,
        position: _members.length,
        reasonAr: 'أهلًا بيك — اسمع على مهلك، وصفق أو ابعت بذرة لما يعجبك.',
      );
    }
    _waitlist.add(member);
    return SukoonAudienceJoinResult(
      accepted: false,
      waitlisted: true,
      position: _waitlist.length,
      reasonAr:
          'الأوضة كاملة (${_arabicDigits(capacity)} مستمع)، '
          'فانت رقم ${_arabicDigits(_waitlist.length)} في الانتظار.',
    );
  }

  /// Leaves the room (or the waitlist). Promotes the first
  /// waitlisted listener into a freed seat. Returns the promoted
  /// member, or null when nobody was promoted.
  SukoonAudienceMember? leave(String memberId) {
    final int waitIndex = _waitlist.indexWhere((m) => m.id == memberId);
    if (waitIndex >= 0) {
      _waitlist.removeAt(waitIndex);
      return null;
    }
    final int index = _members.indexWhere((m) => m.id == memberId);
    if (index < 0) return null;
    _members.removeAt(index);
    if (_waitlist.isNotEmpty &&
        _phase != SukoonAudienceRoomPhase.ended &&
        !isFull) {
      final SukoonAudienceMember promoted = _waitlist.removeAt(0);
      _members.add(promoted);
      return promoted;
    }
    return null;
  }

  /// Sends an applause/seed reaction, subject to phase, the host's
  /// reactions toggle, membership, and the per-listener rate limit.
  SukoonAudienceReactionResult react({
    required String memberId,
    required SukoonAudienceReactionKind kind,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    if (!isMember(memberId)) {
      return const SukoonAudienceReactionResult(
        accepted: false,
        rateLimited: false,
        reasonAr: 'التفاعل للمستمعين اللي جوه الأوضة بس.',
      );
    }
    if (_phase != SukoonAudienceRoomPhase.live) {
      return SukoonAudienceReactionResult(
        accepted: false,
        rateLimited: false,
        reasonAr: 'الأوضة ${_phase.labelAr}، فالتفاعل واقف دلوقتي.',
      );
    }
    if (!_reactionsEnabled) {
      return const SukoonAudienceReactionResult(
        accepted: false,
        rateLimited: false,
        reasonAr: 'المضيف قافل التفاعل في الجزء ده — اسمع بس.',
      );
    }
    final DateTime windowStart = when.subtract(reactionWindow);
    final List<SukoonAudienceReaction> recent = _reactions
        .where((r) => r.memberId == memberId && r.at.isAfter(windowStart))
        .toList();
    if (recent.length >= maxReactionsPerWindow) {
      final Duration retry = recent.first.at
          .add(reactionWindow)
          .difference(when);
      return SukoonAudienceReactionResult(
        accepted: false,
        rateLimited: true,
        reasonAr:
            'على مهلك — ${_arabicDigits(maxReactionsPerWindow)} تفاعلات '
            'كل ${_arabicDigits(reactionWindow.inSeconds)} ثواني كفاية، '
            'عشان الصوت يفضل هادي.',
        retryAfter: retry.isNegative ? Duration.zero : retry,
      );
    }
    _reactions.add(
      SukoonAudienceReaction(memberId: memberId, kind: kind, at: when),
    );
    return SukoonAudienceReactionResult(
      accepted: true,
      rateLimited: false,
      reasonAr: kind == SukoonAudienceReactionKind.applause
          ? 'وصل تصفيقك.'
          : 'وصلت بذرتك.',
    );
  }

  /// Reactions in the last [window] (default: the rate window) —
  /// for a calm "the room is with you" indicator, not a counter war.
  int recentReactionCount({DateTime? at, Duration? window}) {
    final DateTime when = at ?? _clock();
    final DateTime start = when.subtract(window ?? reactionWindow);
    return _reactions.where((r) => r.at.isAfter(start)).length;
  }

  SukoonAudienceHostResult _hostOnly(String actorId) => actorId == hostId
      ? const SukoonAudienceHostResult(applied: true, reasonAr: '')
      : const SukoonAudienceHostResult(
          applied: false,
          reasonAr: 'التحكم ده للمضيف بس.',
        );

  SukoonAudienceHostResult start({required String actorId}) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    if (_phase == SukoonAudienceRoomPhase.ended) {
      return const SukoonAudienceHostResult(
        applied: false,
        reasonAr: 'الجلسة خلصت، ابدأ واحدة جديدة.',
      );
    }
    _phase = SukoonAudienceRoomPhase.live;
    return const SukoonAudienceHostResult(
      applied: true,
      reasonAr: 'بدأنا — المستمعين يقدروا يصفقوا ويبعتوا بذور.',
    );
  }

  SukoonAudienceHostResult pause({required String actorId}) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    if (_phase != SukoonAudienceRoomPhase.live) {
      return const SukoonAudienceHostResult(
        applied: false,
        reasonAr: 'مفيش حاجة شغالة عشان تقف.',
      );
    }
    _phase = SukoonAudienceRoomPhase.paused;
    return const SukoonAudienceHostResult(
      applied: true,
      reasonAr: 'وقفنا شوية — التفاعل واقف لحد ما نكمل.',
    );
  }

  SukoonAudienceHostResult resume({required String actorId}) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    if (_phase != SukoonAudienceRoomPhase.paused) {
      return const SukoonAudienceHostResult(
        applied: false,
        reasonAr: 'الأوضة مش واقفة أصلًا.',
      );
    }
    _phase = SukoonAudienceRoomPhase.live;
    return const SukoonAudienceHostResult(applied: true, reasonAr: 'كملنا.');
  }

  SukoonAudienceHostResult end({required String actorId}) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    _phase = SukoonAudienceRoomPhase.ended;
    _waitlist.clear();
    return SukoonAudienceHostResult(
      applied: true,
      reasonAr:
          'خلصت الجلسة — ${_arabicDigits(applauseCount)} تصفيق و'
          '${_arabicDigits(seedCount)} بذرة من '
          '${_arabicDigits(listenerCount)} مستمع.',
    );
  }

  /// Changes capacity. Never below the current listener count
  /// (nobody is kicked by a number); raising it promotes the
  /// waitlist in order.
  SukoonAudienceHostResult setCapacity({
    required String actorId,
    required int newCapacity,
  }) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    if (newCapacity < 1) {
      return const SukoonAudienceHostResult(
        applied: false,
        reasonAr: 'السعة لازم تبقى مستمع واحد على الأقل.',
      );
    }
    if (newCapacity < _members.length) {
      return SukoonAudienceHostResult(
        applied: false,
        reasonAr:
            'في ${_arabicDigits(_members.length)} مستمع جوه دلوقتي، '
            'فالسعة ما تنفعش تبقى أقل منهم.',
      );
    }
    capacity = newCapacity;
    int promoted = 0;
    while (_waitlist.isNotEmpty &&
        !isFull &&
        _phase != SukoonAudienceRoomPhase.ended) {
      _members.add(_waitlist.removeAt(0));
      promoted++;
    }
    return SukoonAudienceHostResult(
      applied: true,
      reasonAr: promoted == 0
          ? 'السعة بقت ${_arabicDigits(capacity)} مستمع.'
          : 'السعة بقت ${_arabicDigits(capacity)}، ودخل '
                '${_arabicDigits(promoted)} من الانتظار.',
    );
  }

  SukoonAudienceHostResult setReactionsEnabled({
    required String actorId,
    required bool enabled,
  }) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    _reactionsEnabled = enabled;
    return SukoonAudienceHostResult(
      applied: true,
      reasonAr: enabled
          ? 'التفاعل مفتوح تاني.'
          : 'التفاعل مقفول — استماع بس في الجزء ده.',
    );
  }

  /// Host removes a listener (promoting the waitlist as on leave).
  SukoonAudienceHostResult removeListener({
    required String actorId,
    required String memberId,
  }) {
    final SukoonAudienceHostResult gate = _hostOnly(actorId);
    if (!gate.applied) return gate;
    if (!isMember(memberId) && !isWaitlisted(memberId)) {
      return const SukoonAudienceHostResult(
        applied: false,
        reasonAr: 'المستمع ده مش في الأوضة أصلًا.',
      );
    }
    leave(memberId);
    return const SukoonAudienceHostResult(
      applied: true,
      reasonAr: 'اتشال من الأوضة.',
    );
  }

  String encode() => jsonEncode(<String, Object?>{
    'version': sukoonSmartV30Version,
    'hostId': hostId,
    'hostNameAr': hostNameAr,
    'capacity': capacity,
    'maxReactionsPerWindow': maxReactionsPerWindow,
    'reactionWindowSeconds': reactionWindow.inSeconds,
    'phase': _phase.name,
    'reactionsEnabled': _reactionsEnabled,
    'members': _members.map((m) => m.toJson()).toList(),
    'waitlist': _waitlist.map((m) => m.toJson()).toList(),
    'reactions': _reactions.map((r) => r.toJson()).toList(),
  });

  /// Restores an encoded room. Corrupt rows are skipped; a wholly
  /// corrupt payload yields a fresh waiting room for [hostId].
  static SukoonAudienceRoom decode(
    String encoded, {
    String hostId = 'host',
    DateTime Function()? clock,
  }) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map<String, Object?>) {
        final SukoonAudienceRoom room = SukoonAudienceRoom(
          hostId: decoded['hostId'] as String? ?? hostId,
          hostNameAr: decoded['hostNameAr'] as String? ?? 'المضيف',
          capacity: (decoded['capacity'] as num?)?.toInt() ?? 50,
          maxReactionsPerWindow:
              (decoded['maxReactionsPerWindow'] as num?)?.toInt() ?? 5,
          reactionWindow: Duration(
            seconds: (decoded['reactionWindowSeconds'] as num?)?.toInt() ?? 10,
          ),
          clock: clock,
        );
        for (final SukoonAudienceRoomPhase p
            in SukoonAudienceRoomPhase.values) {
          if (p.name == decoded['phase']) room._phase = p;
        }
        room._reactionsEnabled = decoded['reactionsEnabled'] != false;
        void loadMembers(Object? rows, List<SukoonAudienceMember> into) {
          if (rows is List<Object?>) {
            for (final Object? row in rows) {
              if (row is Map<String, Object?>) {
                final SukoonAudienceMember? m = SukoonAudienceMember.fromJson(
                  row,
                );
                if (m != null) into.add(m);
              }
            }
          }
        }

        loadMembers(decoded['members'], room._members);
        loadMembers(decoded['waitlist'], room._waitlist);
        final Object? reactions = decoded['reactions'];
        if (reactions is List<Object?>) {
          for (final Object? row in reactions) {
            if (row is Map<String, Object?>) {
              final SukoonAudienceReaction? r = SukoonAudienceReaction.fromJson(
                row,
              );
              if (r != null) room._reactions.add(r);
            }
          }
        }
        return room;
      }
    } on FormatException {
      // fall through to fresh room
    }
    return SukoonAudienceRoom(hostId: hostId, clock: clock);
  }
}

/// Audience room panel: phase and occupancy first, reaction counts
/// as ledger rows, listeners named (first few), and applause/seed
/// as plain-word actions the host wires to [SukoonAudienceRoom.react].
class SukoonAudienceRoomCard extends StatelessWidget {
  const SukoonAudienceRoomCard({
    super.key,
    required this.room,
    this.onApplause,
    this.onSeed,
    this.maxListedListeners = 5,
  });
  final SukoonAudienceRoom room;
  final VoidCallback? onApplause;
  final VoidCallback? onSeed;
  final int maxListedListeners;

  @override
  Widget build(BuildContext context) {
    final List<SukoonAudienceMember> listed = room.members
        .take(maxListedListeners)
        .toList();
    final int rest = room.listenerCount - listed.length;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'أوضة المستمعين',
            titleAr: room.phase.labelAr,
            noteAr: room.summaryAr,
          ),
          _Meter(fraction: room.occupancy),
          const SizedBox(height: 4),
          _LedgerRow(
            index: '01',
            label: 'المستمعين',
            value:
                '${_arabicDigits(room.listenerCount)} / '
                '${_arabicDigits(room.capacity)}',
            note: listed.isEmpty
                ? 'لسه محدش دخل — الاستماع صامت، والتفاعل بالتصفيق والبذور بس'
                : '${listed.map((m) => m.nameAr).join('، ')}'
                      '${rest > 0 ? ' و${_arabicDigits(rest)} غيرهم' : ''}',
          ),
          _LedgerRow(
            index: '02',
            label: 'التصفيق',
            value: _arabicDigits(room.applauseCount),
            note: room.reactionsEnabled
                ? 'محدود لكل مستمع عشان الصوت يفضل هادي'
                : 'المضيف قافل التفاعل دلوقتي',
          ),
          _LedgerRow(
            index: '03',
            label: 'البذور',
            value: _arabicDigits(room.seedCount),
            note: room.waitlist.isEmpty
                ? 'مفيش حد مستني مكان'
                : '${_arabicDigits(room.waitlist.length)} مستنيين مكان يفضى',
            last: true,
          ),
          if (onApplause != null || onSeed != null)
            Wrap(
              spacing: 20,
              children: <Widget>[
                if (onApplause != null)
                  _TextAction(labelAr: 'صفق', onTap: onApplause!),
                if (onSeed != null)
                  _TextAction(labelAr: 'ابعت بذرة', onTap: onSeed!),
              ],
            ),
        ],
      ),
    );
  }
}
