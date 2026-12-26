// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v29 (part B) — what your voice taught, wired into the
/// schedule and the morning; a rehearsal room you can see syncing;
/// a QR that survives a seed in its middle; and proof the hosting
/// side of App Links is actually right.
///
/// Four linked pieces, all local logic on data the host app feeds in
/// (no microphone, no socket, no network fetch inside the library —
/// the real WebSocket transport lives in the optional
/// `packages/sukoon_duet_ws` package):
///
///  * [SukoonVoiceScheduler] — closes the loop v28 opened: Arabic
///    voice feedback («مش مهم», «ابعته بعدين», «ده مهم») learned by
///    [SukoonFeedbackLearner] now drives a concrete scheduling
///    decision (deliver / defer to a named hour / digest) with an
///    Arabic explanation, and [SukoonScheduleLedger] turns the
///    night's decisions into a morning summary line: what was
///    deferred, what needs attention. Urgent always delivers,
///    quiet hours always hold non-urgent mail for the morning.
///  * [SukoonRehearsalRoomState] + [SukoonRehearsalRoomCard] — the
///    visual side of the v28 clock-sync math: singers, parts,
///    count-in beats, per-singer drift in milliseconds, and an
///    Arabic sync verdict that states the spread instead of
///    hiding it. Calm bars, no glow.
///  * [SukoonQrCodeH] — the v28 QR encoder extended to error
///    correction level H (byte mode, versions 1–20, same mask
///    penalty rules), plus [SukoonQrSeedView]: a petal-and-gold-seed
///    mark in the centre, clamped to ≤20% of the code width so it
///    stays inside level-H tolerance, quiet zone preserved.
///  * [SukoonAppLinksHostingCheck] — validates what the host
///    actually fetched from `/.well-known/assetlinks.json` and
///    `/.well-known/apple-app-site-association` (URL shape,
///    content-type expectations, JSON structure, package/team
///    match) into Arabic verdicts. The host fetches; this judges.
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
import '../v28/sukoon_smart_v28.dart';

/// Version stamp for v29 smart artifacts.
const String sukoonSmartV29Version = '29.0.0';

// Palette (file-local, mirrors v27/v28 anti-slop tokens) ---------------------

const Color _ink = Color(0xFF15231A);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _cream = Color(0xFFF3EFE3);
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

/// «٧ الصبح» / «٩ بالليل» — plain Arabic clock label for an hour.
String _hourLabelAr(int hour) {
  final int h = hour % 24;
  if (h == 0) return '١٢ بالليل';
  if (h < 5) return '${_arabicDigits(h)} الفجر';
  if (h < 12) return '${_arabicDigits(h)} الصبح';
  if (h == 12) return '١٢ الضهر';
  if (h < 17) return '${_arabicDigits(h - 12)} العصر';
  if (h < 21) return '${_arabicDigits(h - 12)} المغرب';
  return '${_arabicDigits(h - 12)} بالليل';
}

String _arabicDigits(int v) =>
    v.toString().split('').map((String d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

// ===========================================================================
// 1. Voice learning -> scheduling decision + morning summary
// ===========================================================================

/// One incoming notification the host is about to schedule. The
/// library decides when; the host owns actually posting it.
@immutable
class SukoonIncomingNotification {
  const SukoonIncomingNotification({
    required this.id,
    required this.appId,
    required this.channelId,
    required this.titleAr,
    this.urgency = SukoonNotificationUrgency.normal,
  });

  final String id;
  final String appId;
  final String channelId;

  /// Short human title, shown in the morning summary as-is.
  final String titleAr;
  final SukoonNotificationUrgency urgency;

  bool get isUrgent => urgency == SukoonNotificationUrgency.urgent;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'appId': appId,
    'channelId': channelId,
    'titleAr': titleAr,
    'urgency': urgency.name,
  };

  static SukoonIncomingNotification? fromJson(Map<String, Object?> json) {
    final Object? id = json['id'];
    final Object? app = json['appId'];
    final Object? ch = json['channelId'];
    final Object? title = json['titleAr'];
    if (id is! String || app is! String || ch is! String || title is! String) {
      return null;
    }
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal;
    for (final SukoonNotificationUrgency u
        in SukoonNotificationUrgency.values) {
      if (u.name == json['urgency']) urgency = u;
    }
    return SukoonIncomingNotification(
      id: id,
      appId: app,
      channelId: ch,
      titleAr: title,
      urgency: urgency,
    );
  }
}

/// A concrete scheduling decision: what happens, when, and why —
/// in Arabic, with the learned-voice contribution named.
@immutable
class SukoonVoiceScheduleDecision {
  const SukoonVoiceScheduleDecision({
    required this.notification,
    required this.action,
    required this.decidedAt,
    required this.deliverAt,
    required this.adjustedProbability,
    required this.biasApplied,
    required this.inQuietHours,
    required this.urgentOverride,
    required this.explanationAr,
  });

  final SukoonIncomingNotification notification;

  /// deliverNow / deferToBetterHour / addToDigest (v27 action enum).
  final SukoonRejectionAction action;
  final DateTime decidedAt;

  /// When the host should surface it. Equals [decidedAt] for
  /// deliverNow; the better hour for defer; the morning digest
  /// hour for digest.
  final DateTime deliverAt;

  /// Rejection probability after learned voice bias, 0..1.
  final double adjustedProbability;

  /// Decayed bias the user's past words contributed (0 = none).
  final double biasApplied;
  final bool inQuietHours;

  /// True when urgency forced delivery against the model/quiet.
  final bool urgentOverride;
  final String explanationAr;

  bool get isHeld => action != SukoonRejectionAction.deliverNow;

  String get deliverAtLabelAr => switch (action) {
    SukoonRejectionAction.deliverNow => 'دلوقتي',
    SukoonRejectionAction.deferToBetterHour =>
      'الساعة ${_hourLabelAr(deliverAt.hour)}',
    SukoonRejectionAction.addToDigest => 'ملخص ${_hourLabelAr(deliverAt.hour)}',
  };

  Map<String, Object?> toJson() => <String, Object?>{
    'notification': notification.toJson(),
    'action': action.name,
    'decidedAt': decidedAt.toIso8601String(),
    'deliverAt': deliverAt.toIso8601String(),
    'adjustedProbability': adjustedProbability,
    'biasApplied': biasApplied,
    'inQuietHours': inQuietHours,
    'urgentOverride': urgentOverride,
    'explanationAr': explanationAr,
  };

  static SukoonVoiceScheduleDecision? fromJson(Map<String, Object?> json) {
    final Object? n = json['notification'];
    final Object? decided = json['decidedAt'];
    final Object? deliver = json['deliverAt'];
    if (n is! Map<String, Object?> ||
        decided is! String ||
        deliver is! String) {
      return null;
    }
    final SukoonIncomingNotification? notification =
        SukoonIncomingNotification.fromJson(n);
    final DateTime? decidedAt = DateTime.tryParse(decided);
    final DateTime? deliverAt = DateTime.tryParse(deliver);
    if (notification == null || decidedAt == null || deliverAt == null) {
      return null;
    }
    SukoonRejectionAction action = SukoonRejectionAction.deliverNow;
    for (final SukoonRejectionAction a in SukoonRejectionAction.values) {
      if (a.name == json['action']) action = a;
    }
    return SukoonVoiceScheduleDecision(
      notification: notification,
      action: action,
      decidedAt: decidedAt,
      deliverAt: deliverAt,
      adjustedProbability:
          (json['adjustedProbability'] as num?)?.toDouble() ?? 0,
      biasApplied: (json['biasApplied'] as num?)?.toDouble() ?? 0,
      inQuietHours: json['inQuietHours'] == true,
      urgentOverride: json['urgentOverride'] == true,
      explanationAr: json['explanationAr'] as String? ?? '',
    );
  }
}

/// What one spoken phrase did: the learning step plus the fresh
/// scheduling decision it produced for the same notification.
@immutable
class SukoonVoiceScheduleOutcome {
  const SukoonVoiceScheduleOutcome({
    required this.learning,
    required this.decision,
  });
  final SukoonFeedbackLearningResult learning;
  final SukoonVoiceScheduleDecision decision;
}

/// Wires v28 voice learning into an actual schedule.
///
/// Decision order (stated, inspectable):
///  1. Urgent delivers now — always, quiet hours included.
///  2. Quiet hours hold everything else for the morning digest.
///  3. Otherwise the v27 predictor, adjusted by the decayed voice
///     bias, decides with the v27 thresholds (<0.45 deliver,
///     0.45–0.75 defer to the best nearby hour, >0.75 digest).
///
/// A deferral never lands inside quiet hours: if the best hour
/// would fall there, the notification joins the morning digest
/// instead and the explanation says so.
class SukoonVoiceScheduler {
  SukoonVoiceScheduler({
    required this.predictor,
    required this.learner,
    this.digestHour,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final SukoonRejectionPredictor predictor;
  final SukoonFeedbackLearner learner;

  /// Hour the morning digest surfaces. Defaults to the predictor's
  /// quiet-end hour (when quiet hours lift).
  final int? digestHour;
  final DateTime Function() _clock;

  int get effectiveDigestHour => digestHour ?? predictor.quietEndHour;

  /// Next occurrence of [hour]:00 strictly after [from] (today if
  /// still ahead, else tomorrow).
  static DateTime nextHour(DateTime from, int hour) {
    DateTime candidate = DateTime(from.year, from.month, from.day, hour % 24);
    if (!candidate.isAfter(from)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  SukoonVoiceScheduleDecision decide(
    SukoonIncomingNotification notification, {
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final SukoonAdjustedPrediction adjusted = learner.predictAdjusted(
      predictor,
      appId: notification.appId,
      channelId: notification.channelId,
      urgency: notification.urgency,
      at: when,
    );
    final bool quiet = predictor.isQuietHour(when.hour);
    final int pct = (adjusted.adjustedProbability * 100).round();
    final String voiceNote = adjusted.biasApplied.abs() < 0.005
        ? 'مفيش كلام سابق منك عن القناة دي'
        : adjusted.biasApplied > 0
        ? 'كلامك السابق («مش مهم» أو شبهها) زوّد احتمال الرفض '
              'بـ${(adjusted.biasApplied * 100).round()} نقطة'
        : 'كلامك السابق («ده مهم») قلّل احتمال الرفض '
              'بـ${(adjusted.biasApplied.abs() * 100).round()} نقطة';

    SukoonVoiceScheduleDecision build(
      SukoonRejectionAction action,
      DateTime deliverAt,
      String explanationAr, {
      bool urgentOverride = false,
    }) => SukoonVoiceScheduleDecision(
      notification: notification,
      action: action,
      decidedAt: when,
      deliverAt: deliverAt,
      adjustedProbability: adjusted.adjustedProbability,
      biasApplied: adjusted.biasApplied,
      inQuietHours: quiet,
      urgentOverride: urgentOverride,
      explanationAr: explanationAr,
    );

    // 1. Urgent always delivers — voice learning never censors it.
    if (notification.isUrgent) {
      return build(
        SukoonRejectionAction.deliverNow,
        when,
        'عاجل، فهيوصل دلوقتي${quiet ? ' رغم ساعات الهدوء' : ''} — '
        'احتمال رفضه $pct٪ و$voiceNote، بس العاجل برّه التأجيل.',
        urgentOverride: quiet || adjusted.adjustedProbability >= 0.45,
      );
    }
    // 2. Quiet hours: hold for the morning digest.
    if (quiet) {
      final DateTime morning = nextHour(when, effectiveDigestHour);
      return build(
        SukoonRejectionAction.addToDigest,
        morning,
        'دلوقتي جوه ساعات الهدوء، فـ«${notification.titleAr}» هيستنى '
        'لملخص ${_hourLabelAr(effectiveDigestHour)} بدل ما يصحّيك. '
        'احتمال رفضه $pct٪، و$voiceNote.',
      );
    }
    // 3. Model + voice bias, v27 thresholds.
    switch (adjusted.action) {
      case SukoonRejectionAction.deliverNow:
        return build(
          SukoonRejectionAction.deliverNow,
          when,
          'احتمال الرفض $pct٪ بس، فهيوصل دلوقتي. $voiceNote.',
        );
      case SukoonRejectionAction.deferToBetterHour:
        final int best = predictor.bestHour(
          appId: notification.appId,
          channelId: notification.channelId,
          from: when,
        );
        if (predictor.isQuietHour(best)) {
          final DateTime morning = nextHour(when, effectiveDigestHour);
          return build(
            SukoonRejectionAction.addToDigest,
            morning,
            'احتمال الرفض دلوقتي $pct٪، وأحسن ساعة قريبة جوه ساعات '
            'الهدوء، فمكانه ملخص ${_hourLabelAr(effectiveDigestHour)}. '
            '$voiceNote.',
          );
        }
        return build(
          SukoonRejectionAction.deferToBetterHour,
          nextHour(when, best),
          'احتمال الرفض دلوقتي $pct٪، فهيتأجل لـ${_hourLabelAr(best)} '
          '— الساعة اللي بتفتح فيها إشعارات القناة دي أكتر. $voiceNote.',
        );
      case SukoonRejectionAction.addToDigest:
        final DateTime morning = nextHour(when, effectiveDigestHour);
        return build(
          SukoonRejectionAction.addToDigest,
          morning,
          'احتمال الرفض $pct٪ — ده اللي قلت عنه قبل كده إنه مش مهم، '
          'فمكانه ملخص ${_hourLabelAr(effectiveDigestHour)} مش الجزيرة. '
          '$voiceNote.',
        );
    }
  }

  /// The full voice loop in one call: learn from [phraseAr] about
  /// [notification], then re-decide its schedule with the new bias.
  /// Unknown phrases change nothing and the decision says so via
  /// the unchanged bias.
  SukoonVoiceScheduleOutcome learnAndDecide(
    String phraseAr,
    SukoonIncomingNotification notification, {
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final SukoonFeedbackLearningResult learning = learner.learn(
      text: phraseAr,
      appId: notification.appId,
      channelId: notification.channelId,
      urgency: notification.urgency,
      at: when,
    );
    return SukoonVoiceScheduleOutcome(
      learning: learning,
      decision: decide(notification, at: when),
    );
  }
}

/// The morning side of the loop: what the night held back, and
/// what actually needs the user's eyes first.
@immutable
class SukoonMorningVoiceSummary {
  const SukoonMorningVoiceSummary({
    required this.heroLineAr,
    required this.deferredLineAr,
    required this.attentionLineAr,
    required this.deferred,
    required this.needsAttention,
    required this.deliveredCount,
  });

  /// One specific line leading the morning summary.
  final String heroLineAr;

  /// What was deferred/digested, named (not just counted).
  final String deferredLineAr;

  /// What needs attention first (urgent that woke through, held
  /// items now due), or an honest «مفيش حاجة مستعجلة».
  final String attentionLineAr;

  /// Held decisions (defer + digest) in decision order.
  final List<SukoonVoiceScheduleDecision> deferred;

  /// Urgent delivered + held items whose time has come.
  final List<SukoonVoiceScheduleDecision> needsAttention;
  final int deliveredCount;

  List<String> get summaryLinesAr => <String>[
    heroLineAr,
    deferredLineAr,
    attentionLineAr,
  ];
}

/// Collects scheduling decisions (typically overnight) and turns
/// them into the morning summary. Persist with [encode]/[decode];
/// corrupt rows are skipped, never thrown on.
class SukoonScheduleLedger {
  SukoonScheduleLedger({
    List<SukoonVoiceScheduleDecision> decisions =
        const <SukoonVoiceScheduleDecision>[],
  }) : _decisions = List<SukoonVoiceScheduleDecision>.of(decisions);

  final List<SukoonVoiceScheduleDecision> _decisions;

  List<SukoonVoiceScheduleDecision> get decisions =>
      List<SukoonVoiceScheduleDecision>.unmodifiable(_decisions);

  void record(SukoonVoiceScheduleDecision decision) => _decisions.add(decision);

  /// Drops decisions decided before [before] (e.g. after the
  /// morning summary was shown). Returns how many were dropped.
  int pruneBefore(DateTime before) {
    final int beforeCount = _decisions.length;
    _decisions.removeWhere((d) => d.decidedAt.isBefore(before));
    return beforeCount - _decisions.length;
  }

  SukoonMorningVoiceSummary morningSummary({DateTime? at}) {
    final DateTime when = at ?? DateTime.now();
    final List<SukoonVoiceScheduleDecision> held = _decisions
        .where((d) => d.isHeld)
        .toList();
    final List<SukoonVoiceScheduleDecision> delivered = _decisions
        .where((d) => !d.isHeld)
        .toList();
    final List<SukoonVoiceScheduleDecision> attention =
        <SukoonVoiceScheduleDecision>[
          for (final SukoonVoiceScheduleDecision d in _decisions)
            if (d.notification.isUrgent && !d.isHeld) d,
          for (final SukoonVoiceScheduleDecision d in held)
            if (!d.deliverAt.isAfter(when)) d,
        ];

    String titles(List<SukoonVoiceScheduleDecision> rows, int max) {
      final List<String> names = rows
          .take(max)
          .map((d) => '«${d.notification.titleAr}»')
          .toList();
      final int rest = rows.length - names.length;
      return rest > 0 ? '${names.join(' و')} و$rest غيرهم' : names.join(' و');
    }

    final String hero;
    if (_decisions.isEmpty) {
      hero = 'ليلة هادية — مفيش إشعارات اتجدولت ولا اتأجلت';
    } else if (held.isEmpty) {
      hero =
          'كل اللي وصلك (${delivered.length}) وصل في وقته، '
          'مفيش حاجة اتأجلت عليك';
    } else {
      hero =
          'أجّلنا ${held.length} إشعار وانت نايم عشان ما يزعجوكش، '
          'ووصلك ${delivered.length} في وقتهم';
    }
    final String deferredLine = held.isEmpty
        ? 'مفيش حاجة متأجلة مستنية'
        : 'المتأجل: ${titles(held, 3)} — '
              '${held.where((d) => d.action == SukoonRejectionAction.addToDigest).length} '
              'في الملخص و'
              '${held.where((d) => d.action == SukoonRejectionAction.deferToBetterHour).length} '
              'لساعة أحسن، زي ما علّمتنا بكلامك';
    final String attentionLine = attention.isEmpty
        ? 'مفيش حاجة محتاجة انتباهك دلوقتي — ابدأ يومك على مهلك'
        : 'محتاج عينك الأول: ${titles(attention, 3)}'
              '${attention.any((d) => d.notification.isUrgent) ? ' — فيهم عاجل وصلك رغم الهدوء' : ''}';
    return SukoonMorningVoiceSummary(
      heroLineAr: hero,
      deferredLineAr: deferredLine,
      attentionLineAr: attentionLine,
      deferred: List<SukoonVoiceScheduleDecision>.unmodifiable(held),
      needsAttention: List<SukoonVoiceScheduleDecision>.unmodifiable(attention),
      deliveredCount: delivered.length,
    );
  }

  String encode() => jsonEncode(<String, Object?>{
    'version': sukoonSmartV29Version,
    'decisions': _decisions.map((d) => d.toJson()).toList(),
  });

  static SukoonScheduleLedger decode(String encoded) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map<String, Object?>) {
        final Object? rows = decoded['decisions'];
        if (rows is List<Object?>) {
          return SukoonScheduleLedger(
            decisions: <SukoonVoiceScheduleDecision>[
              for (final Object? row in rows)
                if (row is Map<String, Object?> &&
                    SukoonVoiceScheduleDecision.fromJson(row) != null)
                  SukoonVoiceScheduleDecision.fromJson(row)!,
            ],
          );
        }
      }
    } on FormatException {
      // fall through to empty
    }
    return SukoonScheduleLedger();
  }
}

/// One scheduling decision as a ledger panel, with tappable voice
/// phrases the host wires to its speech recognizer / learner.
class SukoonVoiceScheduleCard extends StatelessWidget {
  const SukoonVoiceScheduleCard({
    super.key,
    required this.decision,
    this.onPhrase,
  });
  final SukoonVoiceScheduleDecision decision;
  final void Function(String phraseAr)? onPhrase;

  @override
  Widget build(BuildContext context) {
    const List<String> phrases = <String>['مش مهم', 'ابعته بعدين', 'ده مهم'];
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'كلامك بيجدول الإشعارات',
            titleAr: decision.notification.titleAr,
            noteAr: decision.explanationAr,
          ),
          _LedgerRow(
            index: '01',
            label: 'القرار',
            value: decision.action.labelAr,
            note: 'هيظهر: ${decision.deliverAtLabelAr}',
          ),
          _LedgerRow(
            index: '02',
            label: 'احتمال الرفض بعد التعلم',
            value: '${(decision.adjustedProbability * 100).round()}٪',
            note: decision.biasApplied.abs() < 0.005
                ? 'من تاريخ القناة بس — لسه ما قلتش حاجة عنها'
                : 'كلامك حرّكه بـ${(decision.biasApplied.abs() * 100).round()} نقطة',
            last: true,
          ),
          if (onPhrase != null) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: <Widget>[
                for (final String phrase in phrases)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onPhrase!(phrase),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        'قول: $phrase',
                        style: _body(14, FontWeight.w800, _sage),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Morning summary panel: hero line, then the ledger of what was
/// deferred and what needs attention.
class SukoonMorningVoiceCard extends StatelessWidget {
  const SukoonMorningVoiceCard({super.key, required this.summary});
  final SukoonMorningVoiceSummary summary;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _CardHead(
          kickerAr: 'صباحك من جدولة الليل',
          titleAr: summary.heroLineAr,
        ),
        _LedgerRow(
          index: '01',
          label: 'اللي اتأجل',
          value: '${summary.deferred.length}',
          note: summary.deferredLineAr,
        ),
        _LedgerRow(
          index: '02',
          label: 'محتاج انتباهك',
          value: '${summary.needsAttention.length}',
          note: summary.attentionLineAr,
          last: true,
        ),
      ],
    ),
  );
}

// ===========================================================================
// 2. Duet rehearsal room — visual sync over the v28 clock math
// ===========================================================================

/// Where the rehearsal is right now.
enum SukoonRehearsalPhase { waiting, countIn, singing, paused, finished }

extension SukoonRehearsalPhaseX on SukoonRehearsalPhase {
  String get labelAr => switch (this) {
    SukoonRehearsalPhase.waiting => 'مستنيين الكل يجهز',
    SukoonRehearsalPhase.countIn => 'العدّ شغال',
    SukoonRehearsalPhase.singing => 'بنغنّي',
    SukoonRehearsalPhase.paused => 'واقفين شوية',
    SukoonRehearsalPhase.finished => 'خلصنا البروفة',
  };
}

/// One singer in the room. [driftMs] is how late this singer's
/// device would start against the room clock (positive = late,
/// negative = early), derived by the host from its
/// [SukoonClockSyncEstimate] — the room renders and judges it,
/// it does not measure it.
@immutable
class SukoonRehearsalSinger {
  const SukoonRehearsalSinger({
    required this.id,
    required this.nameAr,
    required this.partAr,
    this.driftMs = 0,
    this.isLocal = false,
    this.ready = false,
    this.estimate,
  });

  final String id;
  final String nameAr;

  /// e.g. «اللحن الأساسي», «هارموني فوق», «هارموني تحت».
  final String partAr;

  /// Milliseconds late (+) or early (−) vs the room clock.
  final double driftMs;
  final bool isLocal;
  final bool ready;

  /// The v28 estimate this drift came from, when available.
  final SukoonClockSyncEstimate? estimate;

  String get driftLabelAr {
    final int ms = driftMs.round();
    if (ms == 0) return 'على العدّ بالظبط';
    return ms > 0 ? 'متأخر $ms مللي' : 'سابق ${-ms} مللي';
  }

  /// Per-singer verdict: under 30ms is inaudible as flam, 30–80
  /// is rehearsal-fine, beyond that the duet smears.
  String get verdictAr {
    final double a = driftMs.abs();
    if (estimate != null &&
        estimate!.quality == SukoonClockSyncQuality.measuring) {
      return 'لسه بنقيس ساعة ${isLocal ? 'جهازك' : nameAr}';
    }
    if (a <= 30) return 'مظبوط — الفرق مش هيتسمع';
    if (a <= 80) return 'ينفع بروفة، واللايف يستنى شبكة أهدى';
    return 'الفرق هيتسمع — قرّبوا من الراوتر وجرّبوا تاني';
  }

  SukoonRehearsalSinger copyWith({double? driftMs, bool? ready}) =>
      SukoonRehearsalSinger(
        id: id,
        nameAr: nameAr,
        partAr: partAr,
        driftMs: driftMs ?? this.driftMs,
        isLocal: isLocal,
        ready: ready ?? this.ready,
        estimate: estimate,
      );
}

/// Immutable snapshot of the rehearsal room. The host feeds fresh
/// snapshots (from its transport + estimator); the widget renders
/// one snapshot calmly. No timers live in here.
@immutable
class SukoonRehearsalRoomState {
  const SukoonRehearsalRoomState({
    required this.singers,
    this.phase = SukoonRehearsalPhase.waiting,
    this.bpm = 90,
    this.beatsPerBar = 4,
    this.countInBeats = 4,
    this.currentBeat = 0,
    this.cue,
  });

  final List<SukoonRehearsalSinger> singers;
  final SukoonRehearsalPhase phase;
  final double bpm;
  final int beatsPerBar;
  final int countInBeats;

  /// Beat within the bar (0-based) or within the count-in when
  /// [phase] is countIn. Clamped by the getters below.
  final int currentBeat;

  /// The scheduled start cue, when one is armed.
  final SukoonDuetStartCue? cue;

  int get readyCount => singers.where((s) => s.ready).length;
  bool get allReady => singers.isNotEmpty && readyCount == singers.length;

  /// Largest |drift| in the room, ms.
  double get maxAbsDriftMs => singers.isEmpty
      ? 0
      : singers.map((s) => s.driftMs.abs()).reduce(math.max);

  /// Latest minus earliest start — what the audience would hear
  /// as smear between the two furthest-apart singers.
  double get spreadMs {
    if (singers.length < 2) return 0;
    final List<double> drifts = singers.map((s) => s.driftMs).toList();
    return drifts.reduce(math.max) - drifts.reduce(math.min);
  }

  /// Room sync quality on the v28 scale, judged by spread (and
  /// «measuring» while any singer's estimate is still measuring).
  SukoonClockSyncQuality get syncQuality {
    if (singers.isEmpty ||
        singers.any(
          (s) => s.estimate?.quality == SukoonClockSyncQuality.measuring,
        )) {
      return SukoonClockSyncQuality.measuring;
    }
    final double spread = spreadMs;
    if (spread <= 30) return SukoonClockSyncQuality.excellent;
    if (spread <= 60) return SukoonClockSyncQuality.good;
    if (spread <= 120) return SukoonClockSyncQuality.fair;
    return SukoonClockSyncQuality.poor;
  }

  /// Start is honest only when everyone is ready and the spread
  /// will not smear the first note.
  bool get canStart =>
      allReady &&
      (syncQuality == SukoonClockSyncQuality.excellent ||
          syncQuality == SukoonClockSyncQuality.good ||
          syncQuality == SukoonClockSyncQuality.fair);

  int get clampedBeat => currentBeat.clamp(0, math.max(0, beatsPerBar - 1));

  /// Beats left in the count-in (0 outside countIn).
  int get countInRemaining => phase == SukoonRehearsalPhase.countIn
      ? (countInBeats - currentBeat).clamp(0, countInBeats)
      : 0;

  double get beatMs => 60000 / bpm;

  String get verdictAr {
    if (singers.isEmpty) return 'الأوضة فاضية — ادعي شريك الدويتو الأول';
    final String base =
        'أبعد صوتين عن بعض ${spreadMs.round()} مللي '
        '(${singers.length} مغني، جاهز $readyCount)';
    return switch (syncQuality) {
      SukoonClockSyncQuality.measuring =>
        'لسه بنقيس ساعات الأجهزة قبل ما نحكم على المزامنة',
      SukoonClockSyncQuality.excellent =>
        '$base — مزامنة ممتازة، ابدأوا على عدّ واحد',
      SukoonClockSyncQuality.good =>
        '$base — مزامنة كويسة، الفرق مش هيتسمع في البروفة',
      SukoonClockSyncQuality.fair =>
        '$base — مقبولة للبروفة، والمنافسة تستنى شبكة أهدى',
      SukoonClockSyncQuality.poor =>
        '$base — الفرق هيتسمع، أجّلوا البداية الموحّدة وقرّبوا من الراوتر',
    };
  }

  String get countInLabelAr => switch (phase) {
    SukoonRehearsalPhase.countIn =>
      'العدّ: $countInRemaining من $countInBeats ضربات على ${bpm.round()}',
    SukoonRehearsalPhase.singing =>
      'بنغنّي — الضربة ${clampedBeat + 1} من $beatsPerBar على ${bpm.round()}',
    _ => '${phase.labelAr} — $countInBeats ضربات عدّ على ${bpm.round()}',
  };

  SukoonRehearsalRoomState copyWith({
    List<SukoonRehearsalSinger>? singers,
    SukoonRehearsalPhase? phase,
    int? currentBeat,
  }) => SukoonRehearsalRoomState(
    singers: singers ?? this.singers,
    phase: phase ?? this.phase,
    bpm: bpm,
    beatsPerBar: beatsPerBar,
    countInBeats: countInBeats,
    currentBeat: currentBeat ?? this.currentBeat,
    cue: cue,
  );
}

/// Rehearsal room panel: verdict first, metronome beats, then one
/// offset bar per singer (centre = room clock, marker = drift,
/// scale ±150ms). Solid surfaces only — the beat is a filled dot,
/// never a glow.
class SukoonRehearsalRoomCard extends StatelessWidget {
  const SukoonRehearsalRoomCard({
    super.key,
    required this.state,
    this.onAdvanceBeat,
  });
  final SukoonRehearsalRoomState state;

  /// Host hook to step the beat (demo / manual metronome).
  final VoidCallback? onAdvanceBeat;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'أوضة البروفة',
            titleAr: 'مزامنة ${state.syncQuality.labelAr}',
            noteAr: state.verdictAr,
          ),
          // Metronome: one dot per beat, downbeat carries the seed.
          Row(
            children: <Widget>[
              for (int i = 0; i < state.beatsPerBar; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: 10),
                Container(
                  width: i == state.clampedBeat ? 14 : 9,
                  height: i == state.clampedBeat ? 14 : 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == state.clampedBeat
                        ? (i == 0 ? _gold : _sage)
                        : _hairline,
                  ),
                ),
              ],
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  state.countInLabelAr,
                  style: _body(13.5, FontWeight.w700, _sage),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (int i = 0; i < state.singers.length; i++)
            _SingerOffsetRow(
              singer: state.singers[i],
              last: i == state.singers.length - 1 && onAdvanceBeat == null,
            ),
          if (onAdvanceBeat != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAdvanceBeat,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'الضربة اللي بعدها',
                  style: _body(14, FontWeight.w800, _sage),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SingerOffsetRow extends StatelessWidget {
  const _SingerOffsetRow({required this.singer, this.last = false});
  final SukoonRehearsalSinger singer;
  final bool last;

  /// Bar scale: ±150ms maps to the track ends; beyond clamps and
  /// the label still states the real number.
  static const double _scaleMs = 150;

  @override
  Widget build(BuildContext context) {
    final double t = (singer.driftMs / _scaleMs).clamp(-1.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: _hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${singer.nameAr} · ${singer.partAr}'
                  '${singer.isLocal ? ' (انت)' : ''}',
                  style: _body(15, FontWeight.w700, _ink),
                ),
              ),
              Text(
                singer.ready ? 'جاهز' : 'لسه',
                style: _body(
                  13,
                  FontWeight.w800,
                  singer.ready ? _sage : _muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Offset track: hairline, centre tick = room clock,
          // sage marker = this singer (gold when local).
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final double w = c.maxWidth;
              final double centre = w / 2;
              // RTL: late (+) reads toward the start side visually
              // via alignment below; position math stays physical.
              final double markerX = centre + t * (centre - 7);
              return SizedBox(
                height: 16,
                child: Stack(
                  children: <Widget>[
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 7,
                      child: Container(height: 2, color: _hairline),
                    ),
                    Positioned(
                      left: centre - 1,
                      top: 2,
                      child: Container(width: 2, height: 12, color: _muted),
                    ),
                    Positioned(
                      left: markerX - 6,
                      top: 2,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: singer.isLocal ? _gold : _sage,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Text(
            '${singer.driftLabelAr} — ${singer.verdictAr}',
            style: _body(13, FontWeight.w500, _muted),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 3. QR error-correction level H + centre seed mark
// ===========================================================================

/// Thrown when a payload exceeds version 20-H byte capacity.
class SukoonQrHTooLargeException implements Exception {
  const SukoonQrHTooLargeException({
    required this.payloadBytes,
    required this.maxBytes,
  });
  final int payloadBytes;
  final int maxBytes;
  String get messageAr =>
      'الرابط $payloadBytes بايت وأكبر QR بتصحيح H (إصدار ٢٠) '
      'بيشيل $maxBytes بايت — قصّر الرابط أو استخدم تصحيح M من v28 '
      'من غير علامة في النص';
  @override
  String toString() => messageAr;
}

/// A QR code matrix at error-correction level H (~30% of codewords
/// recoverable), ready to render with a centre mark.
///
/// Byte mode, versions 1–20 auto-selected (smallest that fits),
/// mask chosen by the standard four penalty rules — the same
/// encoder structure as v28's level-M [SukoonQrCode], with the
/// level-H block table and format bits (EC indicator `10`).
/// The core is necessarily re-implemented here rather than wrapped:
/// v28's canvas/block tables are private and level M only, and an
/// H matrix differs in every codeword, not just its label.
///
/// Honest limits: byte mode only (no numeric/alphanumeric
/// compaction), versions 1–20 only (382 bytes max at H), and the
/// centre mark is safe only while it stays ≤20% of the code width
/// — [SukoonQrSeedView] clamps it there. Always scan-test the
/// printed size on a real phone; no encoder can promise a camera.
@immutable
class SukoonQrCodeH {
  const SukoonQrCodeH._({
    required this.payload,
    required this.version,
    required this.mask,
    required this.modules,
    required this.capacityBytes,
  });

  final String payload;

  /// 1..20.
  final int version;

  /// 0..7, the mask that won the penalty evaluation.
  final int mask;

  /// Row-major modules, true = dark. No quiet zone included.
  final List<List<bool>> modules;

  /// Byte capacity of this version at level H.
  final int capacityBytes;

  int get size => modules.length;
  bool isDark(int x, int y) => modules[y][x];
  int get darkCount =>
      modules.fold(0, (sum, row) => sum + row.where((m) => m).length);

  /// The 15-bit format information written into the matrix:
  /// 2 EC-indicator bits (`10` = H) + 3 mask bits, BCH(15,5),
  /// XOR-masked with 0x5412 per spec.
  int get formatInfoBits => _formatBits(mask);

  /// EC indicator bits decoded back out of a rendered matrix's
  /// format information (top-left copy). `0b10` means level H;
  /// tests assert this so the level can never silently drift.
  static int decodeFormatEcBits(List<List<bool>> modules) {
    int bits = 0;
    for (int i = 0; i <= 5; i++) {
      if (modules[i][8]) bits |= 1 << i;
    }
    if (modules[7][8]) bits |= 1 << 6;
    if (modules[8][8]) bits |= 1 << 7;
    if (modules[8][7]) bits |= 1 << 8;
    for (int i = 9; i < 15; i++) {
      if (modules[8][14 - i]) bits |= 1 << i;
    }
    final int data = (bits ^ 0x5412) >>> 10;
    return data >>> 3;
  }

  String get explanationAr =>
      'QR إصدار $version (${size}×$size وحدة)، تصحيح خطأ H '
      '(بيستحمل حوالي ٣٠٪ تلف)، قناع $mask — بيشيل لحد '
      '$capacityBytes بايت، ورابطك ${utf8.encode(payload).length} بايت';

  /// Encodes [text] as UTF-8 bytes. [forceMask] exists for tests
  /// and spec cross-checks; production callers leave it null.
  static SukoonQrCodeH encode(String text, {int? forceMask}) {
    final List<int> bytes = utf8.encode(text);
    for (int version = 1; version <= _maxVersion; version++) {
      if (bytes.length <= _byteCapacity(version)) {
        return _encodeAtVersion(text, bytes, version, forceMask);
      }
    }
    throw SukoonQrHTooLargeException(
      payloadBytes: bytes.length,
      maxBytes: _byteCapacity(_maxVersion),
    );
  }

  /// Null instead of throwing when the payload is too large.
  static SukoonQrCodeH? tryEncode(String text) {
    try {
      return encode(text);
    } on SukoonQrHTooLargeException {
      return null;
    }
  }

  static const int _maxVersion = 20;

  /// EC codewords per block, level H, versions 1..20.
  /// (Cross-checked: byte capacities come out 7, 14, 24, 34, 44,
  /// 58, 64, 84, 98, 119 … 382, matching the spec table.)
  static const List<int> _ecPerBlockH = <int>[
    17,
    28,
    22,
    16,
    22,
    28,
    26,
    26,
    24,
    28,
    24,
    28,
    22,
    24,
    24,
    30,
    28,
    28,
    26,
    28,
  ];

  /// Number of EC blocks, level H, versions 1..20.
  static const List<int> _numBlocksH = <int>[
    1,
    1,
    2,
    4,
    4,
    4,
    5,
    6,
    8,
    8,
    11,
    11,
    16,
    16,
    18,
    16,
    19,
    21,
    25,
    25,
  ];

  static int _totalCodewords(int version) {
    int result = (16 * version + 128) * version + 64;
    if (version >= 2) {
      final int numAlign = version ~/ 7 + 2;
      result -= (25 * numAlign - 10) * numAlign - 55;
      if (version >= 7) result -= 36;
    }
    return result ~/ 8;
  }

  static int _dataCodewords(int version) =>
      _totalCodewords(version) -
      _ecPerBlockH[version - 1] * _numBlocksH[version - 1];

  static int _byteCapacity(int version) {
    final int headerBits = 4 + (version <= 9 ? 8 : 16);
    return (_dataCodewords(version) * 8 - headerBits) ~/ 8;
  }

  /// Byte capacity at level H for [version] (1..20), for hosts
  /// budgeting link length before encoding.
  static int byteCapacityForVersion(int version) {
    assert(version >= 1 && version <= _maxVersion);
    return _byteCapacity(version);
  }

  /// Format bits for level H: EC indicator `10` in the top two
  /// of the five data bits, then BCH remainder, then XOR mask.
  static int _formatBits(int mask) {
    final int data = (0x2 << 3) | mask; // 0b10 = level H
    int rem = data;
    for (int i = 0; i < 10; i++) {
      rem = (rem << 1) ^ ((rem >>> 9) * 0x537);
    }
    return ((data << 10) | rem) ^ 0x5412;
  }

  static SukoonQrCodeH _encodeAtVersion(
    String text,
    List<int> bytes,
    int version,
    int? forceMask,
  ) {
    final List<int> data = _dataCodewordsFor(bytes, version);
    final List<int> codewords = _addEccAndInterleave(data, version);
    final int size = version * 4 + 17;

    List<List<bool>>? best;
    int bestMask = 0;
    int bestPenalty = 1 << 62;
    for (int mask = 0; mask < 8; mask++) {
      if (forceMask != null && mask != forceMask) continue;
      final _QrCanvasH canvas = _QrCanvasH(size);
      canvas.drawFunctionPatterns(version);
      canvas.drawCodewords(codewords, mask);
      canvas.drawFormatBits(mask);
      final int penalty = canvas.penaltyScore();
      if (penalty < bestPenalty) {
        bestPenalty = penalty;
        bestMask = mask;
        best = canvas.modules;
      }
    }
    return SukoonQrCodeH._(
      payload: text,
      version: version,
      mask: bestMask,
      modules: List<List<bool>>.unmodifiable(
        best!.map((row) => List<bool>.unmodifiable(row)),
      ),
      capacityBytes: _byteCapacity(version),
    );
  }

  /// Bitstream: mode 0100, length, bytes, terminator, pad EC/11.
  static List<int> _dataCodewordsFor(List<int> bytes, int version) {
    final int capacityBits = _dataCodewords(version) * 8;
    final List<bool> bits = <bool>[];
    void append(int value, int length) {
      for (int i = length - 1; i >= 0; i--) {
        bits.add(((value >>> i) & 1) != 0);
      }
    }

    append(0x4, 4); // byte mode
    append(bytes.length, version <= 9 ? 8 : 16);
    for (final int b in bytes) {
      append(b, 8);
    }
    append(0, math.min(4, capacityBits - bits.length));
    append(0, (8 - bits.length % 8) % 8);
    for (int pad = 0xEC; bits.length < capacityBits; pad ^= 0xEC ^ 0x11) {
      append(pad, 8);
    }
    return <int>[
      for (int i = 0; i < bits.length; i += 8)
        bits
            .sublist(i, i + 8)
            .fold(0, (acc, bit) => (acc << 1) | (bit ? 1 : 0)),
    ];
  }

  static List<int> _addEccAndInterleave(List<int> data, int version) {
    final int numBlocks = _numBlocksH[version - 1];
    final int ecLen = _ecPerBlockH[version - 1];
    final int total = _totalCodewords(version);
    final int numShortBlocks = numBlocks - total % numBlocks;
    final int shortBlockLen = total ~/ numBlocks;
    final List<List<int>> blocks = <List<int>>[];
    final List<int> divisor = _reedSolomonDivisor(ecLen);
    int k = 0;
    for (int i = 0; i < numBlocks; i++) {
      final int datLen = shortBlockLen - ecLen + (i >= numShortBlocks ? 1 : 0);
      final List<int> block = data.sublist(k, k + datLen);
      k += datLen;
      final List<int> ecc = _reedSolomonRemainder(block, divisor);
      if (i < numShortBlocks) block.add(0); // pad slot, skipped below
      blocks.add(<int>[...block, ...ecc]);
    }
    final List<int> result = <int>[];
    final int maxLen = blocks.map((b) => b.length).reduce(math.max);
    for (int i = 0; i < maxLen; i++) {
      for (int j = 0; j < blocks.length; j++) {
        if (i != shortBlockLen - ecLen || j >= numShortBlocks) {
          result.add(blocks[j][i]);
        }
      }
    }
    return result;
  }

  static List<int> _reedSolomonDivisor(int degree) {
    final List<int> result = <int>[...List<int>.filled(degree - 1, 0), 1];
    int root = 1;
    for (int i = 0; i < degree; i++) {
      for (int j = 0; j < result.length; j++) {
        result[j] = _gfMultiply(result[j], root);
        if (j + 1 < result.length) result[j] ^= result[j + 1];
      }
      root = _gfMultiply(root, 0x02);
    }
    return result;
  }

  static List<int> _reedSolomonRemainder(List<int> data, List<int> divisor) {
    final List<int> result = List<int>.filled(
      divisor.length,
      0,
      growable: true,
    );
    for (final int b in data) {
      final int factor = b ^ result.removeAt(0);
      result.add(0);
      for (int i = 0; i < result.length; i++) {
        result[i] ^= _gfMultiply(divisor[i], factor);
      }
    }
    return result;
  }

  /// GF(256) multiply, primitive polynomial x^8+x^4+x^3+x^2+1.
  static int _gfMultiply(int x, int y) {
    int z = 0;
    for (int i = 7; i >= 0; i--) {
      z = (z << 1) ^ ((z >>> 7) * 0x11D);
      if (((y >>> i) & 1) != 0) z ^= x;
    }
    return z;
  }
}

/// Mutable module canvas used only while encoding (level H twin of
/// v28's private canvas; format bits differ).
class _QrCanvasH {
  _QrCanvasH(this.size)
    : modules = List<List<bool>>.generate(
        size,
        (_) => List<bool>.filled(size, false),
      ),
      _function = List<List<bool>>.generate(
        size,
        (_) => List<bool>.filled(size, false),
      );

  final int size;
  final List<List<bool>> modules;
  final List<List<bool>> _function;

  void _setFunction(int x, int y, bool dark) {
    if (x < 0 || x >= size || y < 0 || y >= size) return;
    modules[y][x] = dark;
    _function[y][x] = true;
  }

  static bool _bit(int value, int i) => ((value >>> i) & 1) != 0;

  void drawFunctionPatterns(int version) {
    for (int i = 0; i < size; i++) {
      _setFunction(6, i, i % 2 == 0);
      _setFunction(i, 6, i % 2 == 0);
    }
    _drawFinder(3, 3);
    _drawFinder(size - 4, 3);
    _drawFinder(3, size - 4);
    final List<int> align = _alignmentPositions(version);
    for (int i = 0; i < align.length; i++) {
      for (int j = 0; j < align.length; j++) {
        final bool corner =
            (i == 0 && j == 0) ||
            (i == 0 && j == align.length - 1) ||
            (i == align.length - 1 && j == 0);
        if (!corner) _drawAlignment(align[j], align[i]);
      }
    }
    drawFormatBits(0);
    if (version >= 7) _drawVersionBits(version);
  }

  List<int> _alignmentPositions(int version) {
    if (version == 1) return const <int>[];
    final int num = version ~/ 7 + 2;
    final int step = version == 32
        ? 26
        : ((version * 4 + num * 2 + 1) ~/ (num * 2 - 2)) * 2;
    final List<int> result = List<int>.filled(num, 0);
    result[0] = 6;
    int pos = size - 7;
    for (int i = num - 1; i >= 1; i--, pos -= step) {
      result[i] = pos;
    }
    return result;
  }

  void _drawFinder(int cx, int cy) {
    for (int dy = -4; dy <= 4; dy++) {
      for (int dx = -4; dx <= 4; dx++) {
        final int dist = math.max(dx.abs(), dy.abs());
        _setFunction(cx + dx, cy + dy, dist != 2 && dist != 4);
      }
    }
  }

  void _drawAlignment(int cx, int cy) {
    for (int dy = -2; dy <= 2; dy++) {
      for (int dx = -2; dx <= 2; dx++) {
        _setFunction(cx + dx, cy + dy, math.max(dx.abs(), dy.abs()) != 1);
      }
    }
  }

  void drawFormatBits(int mask) {
    final int bits = SukoonQrCodeH._formatBits(mask);
    for (int i = 0; i <= 5; i++) {
      _setFunction(8, i, _bit(bits, i));
    }
    _setFunction(8, 7, _bit(bits, 6));
    _setFunction(8, 8, _bit(bits, 7));
    _setFunction(7, 8, _bit(bits, 8));
    for (int i = 9; i < 15; i++) {
      _setFunction(14 - i, 8, _bit(bits, i));
    }
    for (int i = 0; i < 8; i++) {
      _setFunction(size - 1 - i, 8, _bit(bits, i));
    }
    for (int i = 8; i < 15; i++) {
      _setFunction(8, size - 15 + i, _bit(bits, i));
    }
    _setFunction(8, size - 8, true); // dark module
  }

  void _drawVersionBits(int version) {
    int rem = version;
    for (int i = 0; i < 12; i++) {
      rem = (rem << 1) ^ ((rem >>> 11) * 0x1F25);
    }
    final int bits = (version << 12) | rem;
    for (int i = 0; i < 18; i++) {
      final bool dark = _bit(bits, i);
      _setFunction(size - 11 + i % 3, i ~/ 3, dark);
      _setFunction(i ~/ 3, size - 11 + i % 3, dark);
    }
  }

  void drawCodewords(List<int> codewords, int mask) {
    int i = 0;
    final int totalBits = codewords.length * 8;
    bool upward = true;
    for (int right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5;
      for (int vert = 0; vert < size; vert++) {
        for (int j = 0; j < 2; j++) {
          final int x = right - j;
          final int y = upward ? size - 1 - vert : vert;
          if (!_function[y][x]) {
            bool dark = false;
            if (i < totalBits) {
              dark = _bit(codewords[i >>> 3], 7 - (i & 7));
            }
            modules[y][x] = dark ^ _maskBit(mask, x, y);
            i++;
          }
        }
      }
      upward = !upward;
    }
  }

  static bool _maskBit(int mask, int x, int y) => switch (mask) {
    0 => (x + y) % 2 == 0,
    1 => y % 2 == 0,
    2 => x % 3 == 0,
    3 => (x + y) % 3 == 0,
    4 => (x ~/ 3 + y ~/ 2) % 2 == 0,
    5 => (x * y) % 2 + (x * y) % 3 == 0,
    6 => ((x * y) % 2 + (x * y) % 3) % 2 == 0,
    _ => ((x + y) % 2 + (x * y) % 3) % 2 == 0,
  };

  int penaltyScore() {
    int result = 0;
    for (int y = 0; y < size; y++) {
      result += _runPenalty(<bool>[
        for (int x = 0; x < size; x++) modules[y][x],
      ]);
      result += _runPenalty(<bool>[
        for (int x = 0; x < size; x++) modules[x][y],
      ]);
    }
    for (int y = 0; y < size - 1; y++) {
      for (int x = 0; x < size - 1; x++) {
        final bool c = modules[y][x];
        if (c == modules[y][x + 1] &&
            c == modules[y + 1][x] &&
            c == modules[y + 1][x + 1]) {
          result += 3;
        }
      }
    }
    for (int y = 0; y < size; y++) {
      result += _finderLikePenalty(<bool>[
        for (int x = 0; x < size; x++) modules[y][x],
      ]);
      result += _finderLikePenalty(<bool>[
        for (int x = 0; x < size; x++) modules[x][y],
      ]);
    }
    final int dark = modules.fold(
      0,
      (sum, row) => sum + row.where((m) => m).length,
    );
    final int total = size * size;
    final int k = math.max(
      0,
      ((dark * 20 - total * 10).abs() + total - 1) ~/ total - 1,
    );
    result += k * 10;
    return result;
  }

  static int _runPenalty(List<bool> line) {
    int result = 0;
    bool runColor = line.first;
    int runLen = 1;
    for (int i = 1; i < line.length; i++) {
      if (line[i] == runColor) {
        runLen++;
      } else {
        if (runLen >= 5) result += 3 + (runLen - 5);
        runColor = line[i];
        runLen = 1;
      }
    }
    if (runLen >= 5) result += 3 + (runLen - 5);
    return result;
  }

  static int _finderLikePenalty(List<bool> line) {
    const List<bool> a = <bool>[
      true,
      false,
      true,
      true,
      true,
      false,
      true,
      false,
      false,
      false,
      false,
    ];
    const List<bool> b = <bool>[
      false,
      false,
      false,
      false,
      true,
      false,
      true,
      true,
      true,
      false,
      true,
    ];
    int result = 0;
    for (int i = 0; i + 11 <= line.length; i++) {
      bool matchA = true;
      bool matchB = true;
      for (int j = 0; j < 11; j++) {
        if (line[i + j] != a[j]) matchA = false;
        if (line[i + j] != b[j]) matchB = false;
      }
      if (matchA || matchB) result += 40;
    }
    return result;
  }
}

/// Renders a [SukoonQrCodeH] with its 4-module quiet zone and the
/// Sukoon seed mark in the centre: a sage petal holding a gold
/// seed, on a cream badge so the occluded modules read as one
/// clean hole the level-H correction can repair.
///
/// [logoFraction] is clamped to ≤0.20 of the code width (quiet
/// zone excluded) — wider than that eats the correction budget
/// the mark depends on. Set [showSeed] false for a plain H code.
class SukoonQrSeedView extends StatelessWidget {
  const SukoonQrSeedView({
    super.key,
    required this.qr,
    this.moduleSize = 6,
    this.logoFraction = 0.18,
    this.showSeed = true,
    this.darkColor = _ink,
    this.lightColor = _cream,
  });

  final SukoonQrCodeH qr;
  final double moduleSize;

  /// Requested badge width as a fraction of the code width;
  /// clamped to 0..0.20 in [effectiveLogoFraction].
  final double logoFraction;
  final bool showSeed;
  final Color darkColor;
  final Color lightColor;

  /// Hard ceiling: level H repairs ~30% of codewords, but a
  /// centred badge also breaks module runs scanners rely on —
  /// 20% width (≈4% area) keeps a wide safety margin.
  static const double maxLogoFraction = 0.20;

  double get effectiveLogoFraction => logoFraction.clamp(0.0, maxLogoFraction);

  /// Badge width in modules at the effective fraction.
  double get logoModules => effectiveLogoFraction * qr.size;

  @override
  Widget build(BuildContext context) {
    final double side = (qr.size + 8) * moduleSize;
    final double badge = effectiveLogoFraction * qr.size * moduleSize;
    return Semantics(
      label: 'رمز QR بتصحيح H وعلامة البذرة: ${qr.explanationAr}',
      child: Container(
        width: side,
        height: side,
        color: lightColor,
        child: Stack(
          children: <Widget>[
            CustomPaint(
              painter: _QrPainterH(qr, moduleSize, darkColor),
              size: Size(side, side),
            ),
            if (showSeed && badge > 0)
              Center(
                child: Container(
                  width: badge,
                  height: badge,
                  decoration: BoxDecoration(
                    color: lightColor,
                    borderRadius: _petal(badge * 0.32),
                    border: Border.all(color: _hairline),
                  ),
                  child: CustomPaint(
                    painter: const _SeedMarkPainter(),
                    size: Size(badge, badge),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QrPainterH extends CustomPainter {
  const _QrPainterH(this.qr, this.moduleSize, this.darkColor);
  final SukoonQrCodeH qr;
  final double moduleSize;
  final Color darkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = darkColor;
    for (int y = 0; y < qr.size; y++) {
      for (int x = 0; x < qr.size; x++) {
        if (qr.isDark(x, y)) {
          canvas.drawRect(
            Rect.fromLTWH(
              (x + 4) * moduleSize,
              (y + 4) * moduleSize,
              moduleSize,
              moduleSize,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainterH old) =>
      old.qr != qr ||
      old.moduleSize != moduleSize ||
      old.darkColor != darkColor;
}

/// The seed mark: one sage petal (rounded square, one tight
/// corner — the library's petal radius) with the gold seed dot.
class _SeedMarkPainter extends CustomPainter {
  const _SeedMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double inset = size.width * 0.20;
    final Rect petal = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final RRect shape = RRect.fromRectAndCorners(
      petal,
      topLeft: Radius.circular(petal.width * 0.42),
      topRight: Radius.circular(petal.width * 0.42),
      bottomLeft: Radius.circular(petal.width * 0.42),
      bottomRight: Radius.circular(petal.width * 0.14),
    );
    canvas.drawRRect(shape, Paint()..color = _sage);
    canvas.drawCircle(petal.center, petal.width * 0.16, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(_SeedMarkPainter old) => false;
}

/// Playlist-style QR-H panel: code with seed first, then the
/// honest scan/hosting note as ledger rows.
class SukoonQrSeedCard extends StatelessWidget {
  const SukoonQrSeedCard({
    super.key,
    required this.qr,
    this.titleAr = 'امسح وافتح القائمة',
    this.noteAr,
    this.onShareLink,
  });
  final SukoonQrCodeH qr;
  final String titleAr;
  final String? noteAr;
  final VoidCallback? onShareLink;

  @override
  Widget build(BuildContext context) {
    final String shown = qr.payload.length > 54
        ? '${qr.payload.substring(0, 54)}…'
        : qr.payload;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _CardHead(
            kickerAr: 'QR بتصحيح H وبذرة في النص',
            titleAr: titleAr,
            noteAr: noteAr ?? qr.explanationAr,
          ),
          Center(
            child: SukoonQrSeedView(qr: qr, moduleSize: qr.size > 60 ? 3.4 : 5),
          ),
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              shown,
              style: const TextStyle(
                fontFamilyFallback: _fontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _sage,
                height: 1.8,
              ),
            ),
          ),
          _LedgerRow(
            index: '01',
            label: 'العلامة في النص',
            value: '≤٢٠٪ من العرض',
            note:
                'تصحيح H بيصلّح حوالي ٣٠٪ من الكلمات، فالبذرة الصغيرة '
                'في النص ما بتكسّرش المسح — وجرّب المسح على موبايل حقيقي '
                'قبل الطباعة',
            last: onShareLink == null,
          ),
          if (onShareLink != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onShareLink,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'شارك الرابط',
                  style: _body(14, FontWeight.w800, _sage),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 4. App Links hosting check — judge what the host fetched
// ===========================================================================

/// Severity of one hosting finding.
enum SukoonHostingSeverity { ok, warning, error }

extension SukoonHostingSeverityX on SukoonHostingSeverity {
  String get labelAr => switch (this) {
    SukoonHostingSeverity.ok => 'سليم',
    SukoonHostingSeverity.warning => 'تنبيه',
    SukoonHostingSeverity.error => 'خطأ',
  };
}

/// One checked thing: what was found, and how to fix it.
@immutable
class SukoonHostingFinding {
  const SukoonHostingFinding({
    required this.severity,
    required this.titleAr,
    required this.detailAr,
    this.fixAr,
  });
  final SukoonHostingSeverity severity;
  final String titleAr;
  final String detailAr;
  final String? fixAr;
}

/// The full verdict over one or both well-known files.
@immutable
class SukoonHostingCheckReport {
  const SukoonHostingCheckReport({
    required this.findings,
    required this.noteAr,
  });
  final List<SukoonHostingFinding> findings;

  /// What this check cannot see (redirects, TLS, CDN caching) —
  /// stated every time, so a green report is never oversold.
  final String noteAr;

  int get errorCount =>
      findings.where((f) => f.severity == SukoonHostingSeverity.error).length;
  int get warningCount =>
      findings.where((f) => f.severity == SukoonHostingSeverity.warning).length;

  /// Ready = no errors. Warnings still verify, but fix them.
  bool get isReady => errorCount == 0;

  String get verdictAr {
    if (errorCount > 0) {
      return 'الاستضافة مش جاهزة — $errorCount خطأ هيمنع التحقق، '
          'والرابط هيفتح في المتصفح بدل التطبيق';
    }
    if (warningCount > 0) {
      return 'الاستضافة هتتحقق، بس في $warningCount تنبيه يستاهل يتصلح';
    }
    return 'الاستضافة سليمة — الملفات في مكانها وبصيغتها الصح';
  }
}

/// Validates fetched `/.well-known/` content for App Links /
/// Universal Links. The host fetches (its own HTTP client, its
/// own redirect policy); this class judges URL shape, content
/// type, and JSON structure against [SukoonAppLinkConfig] when
/// given, and explains every problem in Arabic with its fix.
///
/// What it cannot judge from a body string — and says so in every
/// report: whether the server redirected, whether TLS is valid,
/// and whether a CDN serves a stale copy. Fetch without following
/// redirects and pass the raw status/body for the full picture.
class SukoonAppLinksHostingCheck {
  const SukoonAppLinksHostingCheck._();

  static const String _noteAr =
      'الفحص ده بيحكم على الرابط والمحتوى اللي جبته بس — '
      'التحويلات (redirect) وشهادة TLS وكاش الـ CDN مش باينين من النص، '
      'فاتأكد إن الجلب كان من غير تحويل وإن الرد 200';

  static final RegExp _fingerprintPattern = RegExp(
    r'^([0-9A-Fa-f]{2}:){31}[0-9A-Fa-f]{2}$',
  );

  /// Combined report over both files (either may be omitted, but
  /// then that platform is simply unchecked — and the report
  /// warns about exactly that).
  static SukoonHostingCheckReport checkBoth({
    String? assetLinksUrl,
    String? assetLinksBody,
    String? assetLinksContentType,
    String? aasaUrl,
    String? aasaBody,
    String? aasaContentType,
    SukoonAppLinkConfig? expected,
  }) {
    final List<SukoonHostingFinding> findings = <SukoonHostingFinding>[];
    if (assetLinksUrl == null || assetLinksBody == null) {
      findings.add(
        const SukoonHostingFinding(
          severity: SukoonHostingSeverity.warning,
          titleAr: 'أندرويد مش مفحوص',
          detailAr: 'ما جبتش assetlinks.json، فالتحقق على أندرويد مش مؤكد',
          fixAr: 'اجلب https://دومينك/.well-known/assetlinks.json ومرّره هنا',
        ),
      );
    } else {
      findings.addAll(
        checkAssetLinks(
          url: assetLinksUrl,
          body: assetLinksBody,
          contentType: assetLinksContentType,
          expected: expected,
        ).findings,
      );
    }
    if (aasaUrl == null || aasaBody == null) {
      findings.add(
        const SukoonHostingFinding(
          severity: SukoonHostingSeverity.warning,
          titleAr: 'iOS مش مفحوص',
          detailAr:
              'ما جبتش apple-app-site-association، فالتحقق على iOS مش مؤكد',
          fixAr: 'اجلب https://دومينك/.well-known/apple-app-site-association ومرّره هنا',
        ),
      );
    } else {
      findings.addAll(
        checkAppleAppSiteAssociation(
          url: aasaUrl,
          body: aasaBody,
          contentType: aasaContentType,
          expected: expected,
        ).findings,
      );
    }
    return SukoonHostingCheckReport(
      findings: List<SukoonHostingFinding>.unmodifiable(findings),
      noteAr: _noteAr,
    );
  }

  /// Android: `/.well-known/assetlinks.json`.
  static SukoonHostingCheckReport checkAssetLinks({
    required String url,
    required String body,
    String? contentType,
    SukoonAppLinkConfig? expected,
  }) {
    final List<SukoonHostingFinding> out = <SukoonHostingFinding>[];
    _checkUrlShape(out, url, '/.well-known/assetlinks.json', 'assetlinks.json');
    _checkContentType(out, contentType, 'assetlinks.json');
    final Object? decoded = _decodeJson(out, body, 'assetlinks.json');
    if (decoded != null) {
      if (decoded is! List<Object?> || decoded.isEmpty) {
        out.add(
          const SukoonHostingFinding(
            severity: SukoonHostingSeverity.error,
            titleAr: 'assetlinks.json مش قائمة',
            detailAr:
                'أندرويد بيستنى قائمة JSON فيها عنصر relation/target على الأقل',
            fixAr:
                'ولّد الملف بـ SukoonAppLinks.assetLinksJson وارفعه زي ما هو',
          ),
        );
      } else {
        bool relationOk = false;
        bool namespaceOk = false;
        String? packageName;
        List<String> fingerprints = const <String>[];
        for (final Object? row in decoded) {
          if (row is! Map<String, Object?>) continue;
          final Object? relation = row['relation'];
          if (relation is List<Object?> &&
              relation.contains('delegate_permission/common.handle_all_urls')) {
            relationOk = true;
          }
          final Object? target = row['target'];
          if (target is Map<String, Object?>) {
            if (target['namespace'] == 'android_app') namespaceOk = true;
            if (target['package_name'] is String) {
              packageName = target['package_name'] as String;
            }
            final Object? fps = target['sha256_cert_fingerprints'];
            if (fps is List<Object?>) {
              fingerprints = fps.whereType<String>().toList();
            }
          }
        }
        out.add(
          relationOk
              ? const SukoonHostingFinding(
                  severity: SukoonHostingSeverity.ok,
                  titleAr: 'علاقة handle_all_urls موجودة',
                  detailAr: 'أندرويد هيفهم إن التطبيق ده صاحب الروابط',
                )
              : const SukoonHostingFinding(
                  severity: SukoonHostingSeverity.error,
                  titleAr: 'علاقة handle_all_urls ناقصة',
                  detailAr:
                      'من غير delegate_permission/common.handle_all_urls '
                      'أندرويد مش هيربط الروابط بالتطبيق',
                  fixAr: 'ضيف العلاقة دي في عنصر الـ relation',
                ),
        );
        if (!namespaceOk) {
          out.add(
            const SukoonHostingFinding(
              severity: SukoonHostingSeverity.error,
              titleAr: 'namespace مش android_app',
              detailAr: 'الهدف لازم يكون namespace: android_app',
            ),
          );
        }
        if (packageName == null || packageName.isEmpty) {
          out.add(
            const SukoonHostingFinding(
              severity: SukoonHostingSeverity.error,
              titleAr: 'package_name ناقص',
              detailAr: 'الملف مش بيقول أنهي تطبيق صاحب الروابط',
            ),
          );
        } else if (expected != null && packageName != expected.androidPackage) {
          out.add(
            SukoonHostingFinding(
              severity: SukoonHostingSeverity.error,
              titleAr: 'اسم الحزمة مش مطابق',
              detailAr:
                  'الملف بيقول $packageName وانت مستني ${expected.androidPackage} '
                  '— التحقق هيفشل بصمت',
              fixAr:
                  'صحّح package_name أو حدّث إعداداتك لو الحزمة اتغيرت فعلًا',
            ),
          );
        } else {
          out.add(
            SukoonHostingFinding(
              severity: SukoonHostingSeverity.ok,
              titleAr: 'اسم الحزمة سليم',
              detailAr: packageName,
            ),
          );
        }
        if (fingerprints.isEmpty) {
          out.add(
            const SukoonHostingFinding(
              severity: SukoonHostingSeverity.error,
              titleAr: 'مفيش بصمة شهادة توقيع',
              detailAr: 'من غير sha256_cert_fingerprints أندرويد مش هيتحقق',
              fixAr: 'هات البصمة من keytool -list -v أو Play Console وضيفها',
            ),
          );
        } else {
          final List<String> bad = fingerprints
              .where((fp) => !_fingerprintPattern.hasMatch(fp.trim()))
              .toList();
          if (bad.isNotEmpty) {
            out.add(
              SukoonHostingFinding(
                severity: SukoonHostingSeverity.error,
                titleAr: 'بصمة شهادة مش بصيغة صح',
                detailAr:
                    '«${bad.first}» مش ٣٢ بايت hex مفصولة بنقطتين — '
                    'غالبًا بصمة SHA-1 أو ناقصة',
              ),
            );
          } else if (expected != null &&
              !expected.sha256CertFingerprints.any(
                (fp) => fingerprints.any(
                  (got) => got.trim().toUpperCase() == fp.trim().toUpperCase(),
                ),
              )) {
            out.add(
              const SukoonHostingFinding(
                severity: SukoonHostingSeverity.error,
                titleAr: 'بصمة التوقيع مش بصمتك',
                detailAr:
                    'البصمة المستضافة مش أي بصمة من اللي في إعداداتك — '
                    'غالبًا بصمة debug والمستضافة release أو العكس',
                fixAr: 'ضيف بصمة مفتاح التوقيع اللي النسخة المنشورة موقعة بيه',
              ),
            );
          } else {
            out.add(
              SukoonHostingFinding(
                severity: SukoonHostingSeverity.ok,
                titleAr: 'بصمات التوقيع سليمة',
                detailAr: '${fingerprints.length} بصمة بصيغة SHA-256 صح',
              ),
            );
          }
        }
      }
    }
    return SukoonHostingCheckReport(
      findings: List<SukoonHostingFinding>.unmodifiable(out),
      noteAr: _noteAr,
    );
  }

  /// iOS: `/.well-known/apple-app-site-association` (no extension).
  static SukoonHostingCheckReport checkAppleAppSiteAssociation({
    required String url,
    required String body,
    String? contentType,
    SukoonAppLinkConfig? expected,
  }) {
    final List<SukoonHostingFinding> out = <SukoonHostingFinding>[];
    _checkUrlShape(
      out,
      url,
      '/.well-known/apple-app-site-association',
      'apple-app-site-association',
    );
    _checkContentType(out, contentType, 'apple-app-site-association');
    if (utf8.encode(body).length > 128 * 1024) {
      out.add(
        const SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: 'الملف أكبر من حد آبل',
          detailAr:
              'apple-app-site-association لازم يكون أقل من ١٢٨ كيلوبايت '
              'غير مضغوط، وآبل بتتجاهل الأكبر',
        ),
      );
    }
    final Object? decoded = _decodeJson(
      out,
      body,
      'apple-app-site-association',
    );
    if (decoded != null) {
      final Object? applinks = decoded is Map<String, Object?>
          ? decoded['applinks']
          : null;
      final Object? details = applinks is Map<String, Object?>
          ? applinks['details']
          : null;
      if (details is! List<Object?> || details.isEmpty) {
        out.add(
          const SukoonHostingFinding(
            severity: SukoonHostingSeverity.error,
            titleAr: 'applinks.details ناقصة',
            detailAr:
                'آبل بتدور على applinks.details فيها appIDs ومسارات — '
                'من غيرها مفيش Universal Links',
            fixAr: 'ولّد الملف بـ SukoonAppLinks.appleAppSiteAssociation وارفعه زي ما هو',
          ),
        );
      } else {
        final List<String> appIds = <String>[];
        bool coversPath = false;
        for (final Object? row in details) {
          if (row is! Map<String, Object?>) continue;
          final Object? ids = row['appIDs'];
          if (ids is List<Object?>) appIds.addAll(ids.whereType<String>());
          final Object? single = row['appID'];
          if (single is String) appIds.add(single);
          final Object? components = row['components'];
          if (components is List<Object?>) {
            for (final Object? c in components) {
              if (c is Map<String, Object?> && c['/'] is String) {
                final String pattern = c['/'] as String;
                if (expected == null ||
                    pattern.startsWith(expected.pathPrefix)) {
                  coversPath = true;
                }
              }
            }
          }
          final Object? paths = row['paths'];
          if (paths is List<Object?>) {
            for (final String p in paths.whereType<String>()) {
              if (expected == null || p.startsWith(expected.pathPrefix)) {
                coversPath = true;
              }
            }
          }
        }
        if (appIds.isEmpty) {
          out.add(
            const SukoonHostingFinding(
              severity: SukoonHostingSeverity.error,
              titleAr: 'appIDs ناقصة',
              detailAr: 'الملف مش بيقول أنهي تطبيق صاحب الروابط',
            ),
          );
        } else if (expected != null &&
            !appIds.contains('${expected.iosTeamId}.${expected.iosBundleId}')) {
          out.add(
            SukoonHostingFinding(
              severity: SukoonHostingSeverity.error,
              titleAr: 'معرّف التطبيق مش مطابق',
              detailAr:
                  'الملف فيه ${appIds.join('، ')} وانت مستني '
                  '${expected.iosTeamId}.${expected.iosBundleId}',
              fixAr: 'اتأكد من Team ID وBundle ID في حساب المطور',
            ),
          );
        } else {
          out.add(
            SukoonHostingFinding(
              severity: SukoonHostingSeverity.ok,
              titleAr: 'معرّف التطبيق سليم',
              detailAr: appIds.join('، '),
            ),
          );
        }
        out.add(
          coversPath
              ? SukoonHostingFinding(
                  severity: SukoonHostingSeverity.ok,
                  titleAr: 'المسارات مغطية روابطك',
                  detailAr: expected == null
                      ? 'في components/paths معلنة'
                      : 'المسار ${expected.pathPrefix}/* معلن',
                )
              : SukoonHostingFinding(
                  severity: SukoonHostingSeverity.error,
                  titleAr: 'مسار الروابط مش معلن',
                  detailAr:
                      'مفيش components/paths بتغطي '
                      '${expected?.pathPrefix ?? 'مسار روابطك'} — '
                      'الروابط هتفتح في سفاري',
                  fixAr:
                      'ضيف component بصيغة {"/": "${expected?.pathPrefix ?? '/playlist'}/*"}',
                ),
        );
      }
    }
    return SukoonHostingCheckReport(
      findings: List<SukoonHostingFinding>.unmodifiable(out),
      noteAr: _noteAr,
    );
  }

  static void _checkUrlShape(
    List<SukoonHostingFinding> out,
    String url,
    String expectedPath,
    String fileLabel,
  ) {
    final Uri? uri = Uri.tryParse(url.trim());
    if (uri == null || uri.host.isEmpty) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: 'رابط $fileLabel مش مفهوم',
          detailAr: '«$url» مش رابط كامل بدومين',
        ),
      );
      return;
    }
    if (uri.scheme != 'https') {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: 'الرابط مش https',
          detailAr:
              'التحقق بيتم على https بس — ${uri.scheme} هيترفض من النظامين',
          fixAr: 'استضف الملف على https بشهادة سليمة ومن غير تحويل',
        ),
      );
    }
    if (uri.path != expectedPath) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: 'مسار $fileLabel غلط',
          detailAr:
              'المسار «${uri.path}» والمطلوب بالظبط «$expectedPath» — '
              'النظامين بيطلبوا المسار ده حرفيًا',
          fixAr: 'انقل الملف لـ $expectedPath على جذر الدومين',
        ),
      );
    } else if (uri.scheme == 'https') {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.ok,
          titleAr: 'مكان $fileLabel صح',
          detailAr: 'https://${uri.host}$expectedPath',
        ),
      );
    }
    if (uri.hasQuery || uri.hasFragment) {
      out.add(
        const SukoonHostingFinding(
          severity: SukoonHostingSeverity.warning,
          titleAr: 'الرابط فيه query/fragment',
          detailAr:
              'أنظمة التحقق بتطلب المسار النضيف — لو ده رابط الجلب '
              'بتاعك بس فتمام، بس الملف نفسه لازم يتقدّم من غيرهم',
        ),
      );
    }
    if (uri.hasPort && uri.port != 443) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: 'بورت غير قياسي',
          detailAr:
              'التحقق بيطلب البورت ٤٤٣ بس، والرابط على ${uri.port} — '
              'النظام مش هيوصله',
        ),
      );
    }
  }

  static void _checkContentType(
    List<SukoonHostingFinding> out,
    String? contentType,
    String fileLabel,
  ) {
    if (contentType == null) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.warning,
          titleAr: 'نوع المحتوى مش معروف',
          detailAr:
              'ما مررتش Content-Type بتاع $fileLabel — '
              'المفروض application/json',
          fixAr: 'مرّر هيدر Content-Type من رد الجلب عشان نفحصه',
        ),
      );
      return;
    }
    final String ct = contentType.toLowerCase();
    if (ct.contains('application/json')) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.ok,
          titleAr: 'نوع محتوى $fileLabel صح',
          detailAr: contentType,
        ),
      );
    } else if (ct.contains('text/html')) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: 'الرد صفحة HTML مش JSON',
          detailAr:
              'Content-Type هو $contentType — غالبًا صفحة خطأ أو تحويل '
              'لصفحة تسجيل دخول، والتحقق هيفشل',
          fixAr: 'اتأكد إن المسار بيرجع الملف نفسه من غير تحويل ولا حماية',
        ),
      );
    } else {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.warning,
          titleAr: 'نوع محتوى غير متوقع',
          detailAr:
              'Content-Type هو $contentType والمفروض application/json — '
              'بعض الأنظمة بتتساهل وبعضها لأ',
          fixAr: 'ظبط السيرفر يقدّم الملف بـ application/json',
        ),
      );
    }
  }

  static Object? _decodeJson(
    List<SukoonHostingFinding> out,
    String body,
    String fileLabel,
  ) {
    final String trimmed = body.trim();
    if (trimmed.isEmpty) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: '$fileLabel فاضي',
          detailAr: 'الرد وصل من غير محتوى — التحقق مستحيل',
        ),
      );
      return null;
    }
    if (trimmed.startsWith('<')) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: '$fileLabel راجع HTML',
          detailAr:
              'المحتوى بيبدأ بـ < — دي صفحة ويب (خطأ/تحويل/حماية) '
              'مش ملف JSON',
          fixAr: 'افتح الرابط في المتصفح وشوف إيه اللي بيظهر فعلًا',
        ),
      );
      return null;
    }
    try {
      return jsonDecode(trimmed);
    } on FormatException catch (e) {
      out.add(
        SukoonHostingFinding(
          severity: SukoonHostingSeverity.error,
          titleAr: '$fileLabel مش JSON سليم',
          detailAr: 'فشل التحليل: ${e.message}',
          fixAr: 'راجع الفواصل والأقواس، أو ولّد الملف من المكتبة وارفعه تاني',
        ),
      );
      return null;
    }
  }
}

/// Hosting report as a ledger: verdict first, one row per finding,
/// severity as a word (سليم/تنبيه/خطأ) — never colour alone.
class SukoonHostingCheckCard extends StatelessWidget {
  const SukoonHostingCheckCard({super.key, required this.report});
  final SukoonHostingCheckReport report;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _CardHead(
          kickerAr: 'فحص استضافة الروابط الموثقة',
          titleAr: report.isReady ? 'الاستضافة جاهزة' : 'الاستضافة ناقصها شغل',
          noteAr: report.verdictAr,
        ),
        for (int i = 0; i < report.findings.length; i++)
          _LedgerRow(
            index: (i + 1).toString().padLeft(2, '0'),
            label: report.findings[i].titleAr,
            value: report.findings[i].severity.labelAr,
            note: report.findings[i].fixAr == null
                ? report.findings[i].detailAr
                : '${report.findings[i].detailAr} — الحل: ${report.findings[i].fixAr}',
            last: i == report.findings.length - 1,
          ),
        const SizedBox(height: 8),
        Text(report.noteAr, style: _body(12.5, FontWeight.w500, _muted)),
      ],
    ),
  );
}
