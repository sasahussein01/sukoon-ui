// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v27 (part A) — prediction that explains itself, calmly.
///
/// Four linked pieces, all local logic on data the host app feeds in
/// (no network, no microphone, no health store inside the library):
///
///  * [SukoonRejectionPredictor] — predicts whether a notification
///    will be dismissed/rejected from per-app/channel/hour history,
///    decides deliver / defer / digest (urgent is never suppressed),
///    and explains itself in specific Arabic. [SukoonVoiceExplanation]
///    turns that explanation into a spoken script; the actual TTS is
///    an adapter the host supplies ([SukoonVoiceAdapter]), with a
///    recording mock for tests/demo.
///  * [SukoonMorningSleepLink] — links v26 sleep debt to the morning
///    summary and the island: one hero line, tonight's bedtime, a
///    capped nap suggestion, and the island pill text.
///  * [SukoonDuetScheduler] — finds rehearsal slots across singers'
///    availability and time-zone offsets, rotates parts fairly, and
///    reads live presence/latency through an adapter
///    ([SukoonDuetLiveAdapter] + mock).
///  * [SukoonPlaylistDeepLink] — a weekly playlist as a shareable,
///    checksummed, expiring deep-link payload (`sukoon://playlist/…`)
///    plus the open/validate path.
///
/// Design: anti-slop (docs/ANTI_SLOP.md v27 section). Solid calm
/// surfaces, one sage accent, gold only as the seed micro-mark,
/// ledger rows instead of equal card stacks, Arabic body line-height
/// 1.8, never letter-spaced Arabic, glass only in the island pill.
/// No glow, no gradient text, no emoji icons, no hype copy.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_smart_v26.dart';

/// Version stamp for v27 smart artifacts.
const String sukoonSmartV27Version = '27.0.0';

// Palette (file-local, mirrors v26 anti-slop tokens) -------------------------

const Color _ink = Color(0xFF15231A);
const Color _deep = Color(0xFF122019);
const Color _island = Color(0xFF0B0F0C);
const Color _sage = Color(0xFF3E5C48);
const Color _muted = Color(0xFF5A6A5C);
const Color _cream = Color(0xFFF3EFE3);
const Color _creamMuted = Color(0xB8F3EFE3);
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
  const _Seed({this.size = 7});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
  );
}

class _ActionText extends StatelessWidget {
  const _ActionText({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(label, style: _body(14, FontWeight.w800, _sage)),
    ),
  );
}

/// Solid panel: tone + hairline, no shadow, no glass (glass is
/// functional only — island/dock/sheets/media).
class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  final bool dark = false;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
    decoration: BoxDecoration(
      color: dark ? _deep : _surface,
      borderRadius: _petal(28),
      border: Border.all(color: dark ? const Color(0x33F3EFE3) : _hairline),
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
  final bool dark = false;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _cream : _ink;
    final Color muted = dark ? _creamMuted : _muted;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(
                  color: dark ? const Color(0x33F3EFE3) : _hairline,
                ),
              ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 32,
            child: Text(index, style: _body(12.5, FontWeight.w800, _gold)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: _body(15, FontWeight.w700, ink)),
                if (note != null)
                  Text(note!, style: _body(13, FontWeight.w500, muted)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(value, style: _body(15, FontWeight.w800, ink)),
        ],
      ),
    );
  }
}

String _clockLabel(int minutesOfDay) {
  final int m = ((minutesOfDay % 1440) + 1440) % 1440;
  final int h24 = m ~/ 60;
  final int min = m % 60;
  final String period = h24 < 12 ? 'صباحًا' : 'مساءً';
  int h = h24 % 12;
  if (h == 0) h = 12;
  return '$h:${min.toString().padLeft(2, '0')} $period';
}

double _clamp01(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);

// ===========================================================================
// 1. Notification rejection prediction + voice explanation
// ===========================================================================

/// What the user did with a past notification.
enum SukoonNotificationOutcome { opened, dismissed, rejected, expired }

extension SukoonNotificationOutcomeX on SukoonNotificationOutcome {
  bool get isRejection =>
      this == SukoonNotificationOutcome.dismissed ||
      this == SukoonNotificationOutcome.rejected;
  String get labelAr => switch (this) {
    SukoonNotificationOutcome.opened => 'اتفتح',
    SukoonNotificationOutcome.dismissed => 'اتشال من غير فتح',
    SukoonNotificationOutcome.rejected => 'اترفض صراحة',
    SukoonNotificationOutcome.expired => 'عدّى وقته',
  };
}

/// Urgency the sender claims. Urgent is never deferred or digested,
/// whatever the model says — prediction informs, it does not censor.
enum SukoonNotificationUrgency { low, normal, urgent }

/// One historical outcome the host app recorded.
@immutable
class SukoonRejectionEvent {
  const SukoonRejectionEvent({
    required this.appId,
    required this.channelId,
    required this.at,
    required this.outcome,
    this.urgency = SukoonNotificationUrgency.normal,
  });
  final String appId;
  final String channelId;
  final DateTime at;
  final SukoonNotificationOutcome outcome;
  final SukoonNotificationUrgency urgency;

  Map<String, Object?> toJson() => <String, Object?>{
    'appId': appId,
    'channelId': channelId,
    'at': at.toIso8601String(),
    'outcome': outcome.name,
    'urgency': urgency.name,
  };

  static SukoonRejectionEvent? fromJson(Map<String, Object?> json) {
    final Object? app = json['appId'];
    final Object? ch = json['channelId'];
    final Object? at = json['at'];
    if (app is! String || ch is! String || at is! String) return null;
    final DateTime? when = DateTime.tryParse(at);
    if (when == null) return null;
    SukoonNotificationOutcome outcome = SukoonNotificationOutcome.expired;
    for (final SukoonNotificationOutcome o
        in SukoonNotificationOutcome.values) {
      if (o.name == json['outcome']) outcome = o;
    }
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal;
    for (final SukoonNotificationUrgency u
        in SukoonNotificationUrgency.values) {
      if (u.name == json['urgency']) urgency = u;
    }
    return SukoonRejectionEvent(
      appId: app,
      channelId: ch,
      at: when,
      outcome: outcome,
      urgency: urgency,
    );
  }
}

/// What to do with the incoming notification.
enum SukoonRejectionAction { deliverNow, deferToBetterHour, addToDigest }

extension SukoonRejectionActionX on SukoonRejectionAction {
  String get labelAr => switch (this) {
    SukoonRejectionAction.deliverNow => 'وصّله دلوقتي',
    SukoonRejectionAction.deferToBetterHour => 'أجّله لساعة أحسن',
    SukoonRejectionAction.addToDigest => 'حطّه في الملخص',
  };
}

/// One named reason behind a prediction, with its signed pull.
@immutable
class SukoonRejectionFactor {
  const SukoonRejectionFactor({
    required this.labelAr,
    required this.detailAr,
    required this.pull,
  });

  /// e.g. «ساعة الرفض».
  final String labelAr;

  /// Specific: «رفضت ٩ من ١٢ إشعار عروض الساعة ٩ صباحًا».
  final String detailAr;

  /// -1 (pushes to deliver) … +1 (pushes to reject).
  final double pull;
}

/// The prediction: probability, decision, and the reasons in Arabic.
@immutable
class SukoonRejectionPrediction {
  const SukoonRejectionPrediction({
    required this.rejectionProbability,
    required this.action,
    required this.suggestedHour,
    required this.factors,
    required this.sampleSize,
    required this.urgentOverride,
  });

  /// 0..1 — probability the user dismisses/rejects if delivered now.
  final double rejectionProbability;
  final SukoonRejectionAction action;

  /// Best nearby hour (0..23) when deferring; else the current hour.
  final int suggestedHour;
  final List<SukoonRejectionFactor> factors;

  /// History rows that informed this (honesty: small n = weak claim).
  final int sampleSize;

  /// True when urgency forced delivery despite a high probability.
  final bool urgentOverride;

  int get rejectionPercent => (rejectionProbability * 100).round();

  String get headlineAr {
    if (urgentOverride) {
      return 'عاجل — هيوصل دلوقتي رغم إن احتمال رفضه $rejectionPercent٪';
    }
    return switch (action) {
      SukoonRejectionAction.deliverNow =>
        'احتمال الرفض $rejectionPercent٪ — وصّله دلوقتي',
      SukoonRejectionAction.deferToBetterHour =>
        'احتمال الرفض $rejectionPercent٪ — أجّله لـ${_clockLabel(suggestedHour * 60)}',
      SukoonRejectionAction.addToDigest =>
        'احتمال الرفض $rejectionPercent٪ — مكانه الملخص مش الجزيرة',
    };
  }

  String get explanationAr {
    final StringBuffer b = StringBuffer(headlineAr);
    for (final SukoonRejectionFactor f in factors) {
      b.write('. ${f.detailAr}');
    }
    if (sampleSize < 5) {
      b.write('. وده مبني على $sampleSize إشعار بس، فلسه بنتعلم');
    }
    b.write('.');
    return b.toString();
  }
}

/// Predicts notification rejection from recorded outcomes.
///
/// Model (deliberately inspectable, no black box): Laplace-smoothed
/// rejection rate for the (app, channel) pair, blended with the
/// same-hour rate and the overall rate by sample size; explicit
/// rejections weigh double. Decision thresholds: <0.45 deliver,
/// 0.45–0.75 defer to the best hour in the next 12, >0.75 digest.
/// Urgent always delivers. Quiet hours push non-urgent to digest.
class SukoonRejectionPredictor {
  SukoonRejectionPredictor({
    List<SukoonRejectionEvent> history = const <SukoonRejectionEvent>[],
    this.quietStartHour = 23,
    this.quietEndHour = 7,
    DateTime Function()? clock,
  }) : _history = List<SukoonRejectionEvent>.of(history),
       _clock = clock ?? DateTime.now;

  final List<SukoonRejectionEvent> _history;
  final DateTime Function() _clock;

  /// Quiet window [quietStartHour, quietEndHour) wrapping midnight.
  final int quietStartHour;
  final int quietEndHour;

  List<SukoonRejectionEvent> get history =>
      List<SukoonRejectionEvent>.unmodifiable(_history);

  void record(SukoonRejectionEvent event) => _history.add(event);

  bool isQuietHour(int hour) {
    if (quietStartHour == quietEndHour) return false;
    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }
    return hour >= quietStartHour || hour < quietEndHour;
  }

  double _rate(Iterable<SukoonRejectionEvent> rows) {
    double rejected = 0;
    double total = 0;
    for (final SukoonRejectionEvent e in rows) {
      final double w = e.outcome == SukoonNotificationOutcome.rejected ? 2 : 1;
      total += w;
      if (e.outcome.isRejection) rejected += w;
    }
    // Laplace smoothing: unseen pairs start at 0.5, not 0 or 1.
    return (rejected + 1) / (total + 2);
  }

  SukoonRejectionPrediction predict({
    required String appId,
    required String channelId,
    SukoonNotificationUrgency urgency = SukoonNotificationUrgency.normal,
    DateTime? at,
  }) {
    final DateTime when = at ?? _clock();
    final List<SukoonRejectionEvent> pair = _history
        .where((e) => e.appId == appId && e.channelId == channelId)
        .toList();
    final List<SukoonRejectionEvent> sameHour = pair
        .where((e) => e.at.hour == when.hour)
        .toList();
    final double pairRate = _rate(pair);
    final double hourRate = _rate(sameHour);
    final double overallRate = _rate(_history);
    // Blend by evidence: pair dominates, hour refines, overall anchors.
    final double pairW = pair.length / (pair.length + 4);
    final double hourW = sameHour.length / (sameHour.length + 6) * 0.35;
    double p =
        pairRate * pairW +
        hourRate * hourW +
        overallRate * (1 - pairW - hourW).clamp(0.0, 1.0);
    if (urgency == SukoonNotificationUrgency.low) p += 0.06;
    p = _clamp01(p);

    final int rejectedPair = pair.where((e) => e.outcome.isRejection).length;
    final int openedPair = pair
        .where((e) => e.outcome == SukoonNotificationOutcome.opened)
        .length;
    final List<SukoonRejectionFactor> factors = <SukoonRejectionFactor>[
      SukoonRejectionFactor(
        labelAr: 'تاريخ القناة',
        detailAr: pair.isEmpty
            ? 'أول إشعار من $appId/$channelId — مفيش تاريخ لسه'
            : 'من $appId/$channelId رفضت $rejectedPair وفتحت $openedPair '
                  'من آخر ${pair.length} إشعار',
        pull: (pairRate - 0.5) * 2,
      ),
      if (sameHour.length >= 2)
        SukoonRejectionFactor(
          labelAr: 'ساعة الرفض',
          detailAr:
              'الساعة ${_clockLabel(when.hour * 60)} رفضت '
              '${sameHour.where((e) => e.outcome.isRejection).length} '
              'من ${sameHour.length} إشعار من نفس القناة',
          pull: (hourRate - 0.5) * 2,
        ),
      if (isQuietHour(when.hour))
        const SukoonRejectionFactor(
          labelAr: 'ساعات الهدوء',
          detailAr: 'دلوقتي جوه ساعات الهدوء اللي اخترتها',
          pull: 0.8,
        ),
    ];

    final bool urgent = urgency == SukoonNotificationUrgency.urgent;
    SukoonRejectionAction action;
    int suggested = when.hour;
    if (urgent) {
      action = SukoonRejectionAction.deliverNow;
    } else if (isQuietHour(when.hour) || p > 0.75) {
      action = SukoonRejectionAction.addToDigest;
    } else if (p >= 0.45) {
      action = SukoonRejectionAction.deferToBetterHour;
      suggested = bestHour(appId: appId, channelId: channelId, from: when);
    } else {
      action = SukoonRejectionAction.deliverNow;
    }
    return SukoonRejectionPrediction(
      rejectionProbability: p,
      action: action,
      suggestedHour: suggested,
      factors: List<SukoonRejectionFactor>.unmodifiable(factors),
      sampleSize: pair.length,
      urgentOverride: urgent && p >= 0.45,
    );
  }

  /// Hour in the next 12 with the lowest historical rejection rate
  /// for this pair (ties → sooner). Quiet hours are skipped.
  int bestHour({
    required String appId,
    required String channelId,
    DateTime? from,
  }) {
    final DateTime start = from ?? _clock();
    int best = start.hour;
    double bestRate = double.infinity;
    for (int step = 1; step <= 12; step++) {
      final int hour = (start.hour + step) % 24;
      if (isQuietHour(hour)) continue;
      final double rate = _rate(
        _history.where(
          (e) =>
              e.appId == appId && e.channelId == channelId && e.at.hour == hour,
        ),
      );
      if (rate < bestRate - 0.001) {
        bestRate = rate;
        best = hour;
      }
    }
    return best;
  }

  String encodeHistory() => jsonEncode(<String, Object?>{
    'version': sukoonSmartV27Version,
    'events': _history.map((e) => e.toJson()).toList(),
  });

  /// Never throws on corrupt data: bad rows are skipped.
  static SukoonRejectionPredictor decodeHistory(
    String encoded, {
    DateTime Function()? clock,
  }) {
    try {
      final Object? decoded = jsonDecode(encoded);
      if (decoded is Map<String, Object?>) {
        final Object? rows = decoded['events'];
        if (rows is List<Object?>) {
          return SukoonRejectionPredictor(
            clock: clock,
            history: <SukoonRejectionEvent>[
              for (final Object? row in rows)
                if (row is Map<String, Object?> &&
                    SukoonRejectionEvent.fromJson(row) != null)
                  SukoonRejectionEvent.fromJson(row)!,
            ],
          );
        }
      }
    } on FormatException {
      // fall through to empty
    }
    return SukoonRejectionPredictor(clock: clock);
  }
}

/// Host-supplied text-to-speech. The library never speaks by itself:
/// the app wires its TTS engine (or none) behind this adapter.
abstract interface class SukoonVoiceAdapter {
  Future<void> speak(String scriptAr, {double rate = 0.95});
  Future<void> stop();
}

/// Recording mock: stores scripts instead of speaking. For tests,
/// demo, and apps that show the script as text first.
class SukoonRecordingVoiceAdapter implements SukoonVoiceAdapter {
  final List<String> spokenScripts = <String>[];
  int stopCount = 0;
  bool get isSpeaking => spokenScripts.isNotEmpty && stopCount == 0;

  @override
  Future<void> speak(String scriptAr, {double rate = 0.95}) async {
    spokenScripts.add(scriptAr);
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

/// Builds the spoken script for a prediction and speaks it through
/// an adapter. Script rules: numbers spoken as digits the TTS can
/// read, one idea per sentence, under ~35 words, no symbols.
class SukoonVoiceExplanation {
  const SukoonVoiceExplanation({required this.adapter});
  final SukoonVoiceAdapter adapter;

  String scriptFor(SukoonRejectionPrediction prediction) {
    final String action = switch (prediction.action) {
      SukoonRejectionAction.deliverNow => 'هنوصّله دلوقتي',
      SukoonRejectionAction.deferToBetterHour =>
        'هنأجّله للساعة ${_clockLabel(prediction.suggestedHour * 60)}',
      SukoonRejectionAction.addToDigest => 'هنحطّه في ملخص الصباح',
    };
    final String why = prediction.factors.isEmpty
        ? ''
        : ' لأن ${prediction.factors.first.detailAr}';
    final String urgent = prediction.urgentOverride
        ? ' وهو عاجل، فمش هيتأجل مهما كان'
        : '';
    return 'احتمال إنك ترفض الإشعار ده '
        '${prediction.rejectionPercent} في المية$why. '
        '$action$urgent.';
  }

  Future<String> explain(SukoonRejectionPrediction prediction) async {
    final String script = scriptFor(prediction);
    await adapter.speak(script);
    return script;
  }
}

/// Solid panel: probability hero, decision, factor ledger rows, and
/// the voice script (shown as text; speaking needs the adapter).
class SukoonRejectionPredictionCard extends StatelessWidget {
  const SukoonRejectionPredictionCard({
    super.key,
    required this.prediction,
    this.voiceScriptAr,
    this.onSpeak,
  });
  final SukoonRejectionPrediction prediction;
  final String? voiceScriptAr;
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                'توقع الرفض قبل ما يزعجك',
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('${prediction.rejectionPercent}٪', style: _title(44, _ink)),
          Text(prediction.headlineAr, style: _body(15, FontWeight.w600, _ink)),
          const SizedBox(height: 8),
          for (int i = 0; i < prediction.factors.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label: prediction.factors[i].labelAr,
              value: prediction.factors[i].pull >= 0
                  ? 'يدفع للرفض'
                  : 'يدفع للفتح',
              note: prediction.factors[i].detailAr,
              last: i == prediction.factors.length - 1,
            ),
          if (voiceScriptAr != null) ...<Widget>[
            const SizedBox(height: 12),
            Text('هيتقال صوتًا:', style: _body(12.5, FontWeight.w700, _sage)),
            Text(voiceScriptAr!, style: _body(14, FontWeight.w500, _muted)),
            if (onSpeak != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _ActionText(label: 'اسمع الشرح', onTap: onSpeak!),
              ),
          ],
        ],
      ),
    );
  }
}

// ===========================================================================
// 2. Sleep debt linked to morning summary + island
// ===========================================================================

/// Morning summary lines derived from sleep debt — the link v26
/// computed but never wired into the morning or the island.
@immutable
class SukoonMorningSleepSummary {
  const SukoonMorningSleepSummary({
    required this.heroLineAr,
    required this.tonightLineAr,
    required this.napLineAr,
    required this.islandTextAr,
    required this.debtHours,
    required this.bedtimeLabelAr,
    required this.showInIsland,
  });

  /// The one specific line that leads the morning summary.
  final String heroLineAr;
  final String tonightLineAr;

  /// Capped nap advice (never >30 min, never after 15:00) or null.
  final String? napLineAr;

  /// Short island pill text (functional glass surface).
  final String islandTextAr;
  final double debtHours;
  final String bedtimeLabelAr;

  /// Island shows only when debt is real (≥0.5h) — calm by default.
  final bool showInIsland;

  List<String> get summaryLinesAr => <String>[
    heroLineAr,
    tonightLineAr,
    if (napLineAr != null) napLineAr!,
  ];
}

class SukoonMorningSleepLink {
  const SukoonMorningSleepLink({required this.sleepDebt});
  final SukoonSleepDebt sleepDebt;

  SukoonMorningSleepSummary summarize({DateTime? morning}) {
    final double debt = sleepDebt.debtHours;
    final String bedtime = sleepDebt.recommendedBedtimeLabel;
    final int shift = sleepDebt.shiftTonightMinutes;
    final double lastNight = sleepDebt.nights.isEmpty
        ? 0
        : sleepDebt.nights.last.actualHours;
    final String hero = debt < 0.25
        ? 'نمت ${lastNight.toStringAsFixed(1)} ساعة — مفيش دين نوم النهاردة'
        : 'نمت ${lastNight.toStringAsFixed(1)} ساعة، ودين النوم '
              '${debt.toStringAsFixed(1)} ساعة (${sleepDebt.severityLabelAr})';
    final String tonight = shift > 0
        ? 'النهاردة نام $bedtime — بدري $shift دقيقة عن عادتك، '
              'والدين يخلص في حوالي ${sleepDebt.nightsToRepay} ليلة'
        : 'النهاردة نام $bedtime زي عادتك، مفيش تعديل مطلوب';
    String? nap;
    if (debt >= 2) {
      final int napMinutes = math.min(30, (debt * 10).round());
      nap =
          'قيلولة $napMinutes دقيقة قبل ٣ العصر تعوّض جزء، '
          'وأكتر من كده هيبوّظ نوم الليلة';
    }
    return SukoonMorningSleepSummary(
      heroLineAr: hero,
      tonightLineAr: tonight,
      napLineAr: nap,
      islandTextAr: debt < 0.25
          ? 'نوم متوازن · نام $bedtime'
          : 'دين نوم ${debt.toStringAsFixed(1)} ساعة · نام $bedtime',
      debtHours: debt,
      bedtimeLabelAr: bedtime,
      showInIsland: debt >= 0.5,
    );
  }
}

/// Morning panel (solid) + island pill (functional glass/black).
class SukoonMorningSleepCard extends StatelessWidget {
  const SukoonMorningSleepCard({super.key, required this.summary});
  final SukoonMorningSleepSummary summary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (summary.showInIsland)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: _island,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const _Seed(size: 6),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    summary.islandTextAr,
                    style: _body(13, FontWeight.w700, _cream),
                  ),
                ),
              ],
            ),
          ),
        if (summary.showInIsland) const SizedBox(height: 12),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('صباحك من نومك', style: _body(12.5, FontWeight.w700, _sage)),
              const SizedBox(height: 4),
              Text(summary.heroLineAr, style: _title(20, _ink)),
              const SizedBox(height: 8),
              _LedgerRow(
                index: '01',
                label: 'موعد الليلة',
                value: summary.bedtimeLabelAr,
                note: summary.tonightLineAr,
                last: summary.napLineAr == null,
              ),
              if (summary.napLineAr != null)
                _LedgerRow(
                  index: '02',
                  label: 'قيلولة محسوبة',
                  value: 'قبل ٣ العصر',
                  note: summary.napLineAr,
                  last: true,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// 3. Duet scheduling + live adapters
// ===========================================================================

/// A singer's weekly availability in their own local time.
@immutable
class SukoonDuetAvailability {
  const SukoonDuetAvailability({
    required this.singerId,
    required this.nameAr,
    required this.utcOffsetMinutes,
    required this.windows,
  });
  final String singerId;
  final String nameAr;

  /// e.g. Cairo +120, Riyadh +180, London 0/+60.
  final int utcOffsetMinutes;

  /// (weekday 1=Mon..7=Sun, startMinute, endMinute) local windows.
  final List<(int, int, int)> windows;
}

/// One proposed rehearsal slot, in UTC and per-singer local labels.
@immutable
class SukoonDuetSlot {
  const SukoonDuetSlot({
    required this.utcStart,
    required this.durationMinutes,
    required this.localLabelsAr,
    required this.score,
  });
  final DateTime utcStart;
  final int durationMinutes;

  /// singerId → «الخميس ٨:٠٠ مساءً عندك».
  final Map<String, String> localLabelsAr;

  /// 0..1 — evening-ness across singers (penalizes 3am slots).
  final double score;

  String get labelAr =>
      '$durationMinutes دقيقة · ${localLabelsAr.values.join(' · ')}';
}

/// Finds slots where every singer is available, converting offsets.
/// Fairness: [rotateParts] cycles lead/harmony so nobody is always
/// the harmony. Pure logic; presence/latency come via the adapter.
class SukoonDuetScheduler {
  const SukoonDuetScheduler({required this.singers});
  final List<SukoonDuetAvailability> singers;

  static const List<String> _weekdaysAr = <String>[
    'الاتنين',
    'التلات',
    'الأربع',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  /// Next [count] slots at/after [fromUtc], 30-min grid, best first
  /// within each day (evening for everyone beats merely possible).
  List<SukoonDuetSlot> propose({
    required DateTime fromUtc,
    int durationMinutes = 45,
    int count = 3,
    int searchDays = 14,
  }) {
    if (singers.isEmpty) return const <SukoonDuetSlot>[];
    final List<SukoonDuetSlot> found = <SukoonDuetSlot>[];
    DateTime cursor = DateTime.utc(
      fromUtc.year,
      fromUtc.month,
      fromUtc.day,
      fromUtc.hour,
      (fromUtc.minute ~/ 30) * 30,
    );
    if (cursor.isBefore(fromUtc)) {
      cursor = cursor.add(const Duration(minutes: 30));
    }
    final DateTime limit = fromUtc.add(Duration(days: searchDays));
    while (cursor.isBefore(limit) && found.length < count * 4) {
      if (_allAvailable(cursor, durationMinutes)) {
        found.add(_slot(cursor, durationMinutes));
        cursor = cursor.add(const Duration(hours: 12));
      } else {
        cursor = cursor.add(const Duration(minutes: 30));
      }
    }
    found.sort((a, b) {
      final int byDay = a.utcStart.day.compareTo(b.utcStart.day);
      if (byDay != 0 && a.utcStart.difference(b.utcStart).inDays.abs() > 1) {
        return a.utcStart.compareTo(b.utcStart);
      }
      return b.score.compareTo(a.score);
    });
    // Keep chronological sanity: return earliest [count] after scoring
    // only same-day alternatives against each other.
    final List<SukoonDuetSlot> byTime = List<SukoonDuetSlot>.of(found)
      ..sort((a, b) => a.utcStart.compareTo(b.utcStart));
    return List<SukoonDuetSlot>.unmodifiable(byTime.take(count));
  }

  bool _allAvailable(DateTime utcStart, int durationMinutes) {
    for (final SukoonDuetAvailability s in singers) {
      final DateTime local = utcStart.add(
        Duration(minutes: s.utcOffsetMinutes),
      );
      final int startMin = local.hour * 60 + local.minute;
      final int endMin = startMin + durationMinutes;
      final bool ok = s.windows.any(
        (w) => w.$1 == local.weekday && startMin >= w.$2 && endMin <= w.$3,
      );
      if (!ok) return false;
    }
    return true;
  }

  SukoonDuetSlot _slot(DateTime utcStart, int durationMinutes) {
    final Map<String, String> labels = <String, String>{};
    double scoreSum = 0;
    for (final SukoonDuetAvailability s in singers) {
      final DateTime local = utcStart.add(
        Duration(minutes: s.utcOffsetMinutes),
      );
      labels[s.singerId] =
          '${s.nameAr}: ${_weekdaysAr[local.weekday - 1]} '
          '${_clockLabel(local.hour * 60 + local.minute)}';
      // Evening (18–22) = 1, afternoon = .7, morning = .4, night = .1.
      final int h = local.hour;
      scoreSum += (h >= 18 && h <= 22)
          ? 1
          : (h >= 12 && h < 18)
          ? 0.7
          : (h >= 7 && h < 12)
          ? 0.4
          : 0.1;
    }
    return SukoonDuetSlot(
      utcStart: utcStart,
      durationMinutes: durationMinutes,
      localLabelsAr: Map<String, String>.unmodifiable(labels),
      score: singers.isEmpty ? 0 : scoreSum / singers.length,
    );
  }

  /// Fair part rotation: session [sessionIndex] shifts who leads.
  Map<String, SukoonDuetPart> rotateParts(int sessionIndex) {
    const List<SukoonDuetPart> cycle = <SukoonDuetPart>[
      SukoonDuetPart.lead,
      SukoonDuetPart.harmony,
      SukoonDuetPart.chorus,
      SukoonDuetPart.bass,
      SukoonDuetPart.adlib,
      SukoonDuetPart.rap,
    ];
    final Map<String, SukoonDuetPart> out = <String, SukoonDuetPart>{};
    for (int i = 0; i < singers.length; i++) {
      out[singers[i].singerId] = cycle[(i + sessionIndex) % cycle.length];
    }
    return Map<String, SukoonDuetPart>.unmodifiable(out);
  }
}

/// Live presence/latency for a duet room. Host wires WebRTC/socket;
/// the library only consumes snapshots.
abstract interface class SukoonDuetLiveAdapter {
  Future<SukoonDuetLiveSnapshot> snapshot();
}

@immutable
class SukoonDuetLiveSnapshot {
  const SukoonDuetLiveSnapshot({
    required this.onlineSingerIds,
    required this.latencyMsBySinger,
    required this.at,
  });
  final Set<String> onlineSingerIds;
  final Map<String, int> latencyMsBySinger;
  final DateTime at;

  /// Fairness verdict: latency spread the scoring must compensate.
  int get latencySpreadMs {
    if (latencyMsBySinger.isEmpty) return 0;
    final List<int> v = latencyMsBySinger.values.toList()..sort();
    return v.last - v.first;
  }

  String get verdictAr {
    if (onlineSingerIds.isEmpty) return 'مفيش حد أونلاين دلوقتي';
    final int spread = latencySpreadMs;
    if (spread <= 40) return 'الشبكة عادلة — فرق التأخير $spread مللي ثانية بس';
    if (spread <= 120) {
      return 'فرق تأخير $spread مللي ثانية — النقاط هتتعوّض تلقائيًا';
    }
    return 'فرق تأخير $spread مللي ثانية كبير — البروفة أأمن من المنافسة';
  }
}

/// Deterministic mock adapter for demo/tests.
class SukoonMockDuetLiveAdapter implements SukoonDuetLiveAdapter {
  SukoonMockDuetLiveAdapter({
    required this.onlineSingerIds,
    required this.latencyMsBySinger,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;
  final Set<String> onlineSingerIds;
  final Map<String, int> latencyMsBySinger;
  final DateTime Function() _clock;

  @override
  Future<SukoonDuetLiveSnapshot> snapshot() async => SukoonDuetLiveSnapshot(
    onlineSingerIds: onlineSingerIds,
    latencyMsBySinger: latencyMsBySinger,
    at: _clock(),
  );
}

/// Scheduling panel: proposed slots as ledger rows + live verdict.
class SukoonDuetScheduleCard extends StatelessWidget {
  const SukoonDuetScheduleCard({
    super.key,
    required this.slots,
    this.live,
    this.partsAr,
  });
  final List<SukoonDuetSlot> slots;
  final SukoonDuetLiveSnapshot? live;
  final Map<String, String>? partsAr;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                'مواعيد تناسب الكل',
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            slots.isEmpty
                ? 'مفيش موعد مشترك الأسبوعين الجايين'
                : 'أقرب ${slots.length} مواعيد بروفة',
            style: _title(20, _ink),
          ),
          const SizedBox(height: 8),
          if (slots.isEmpty)
            Text(
              'وسّعوا نوافذ الإتاحة أو قلّلوا مدة البروفة لـ٣٠ دقيقة.',
              style: _body(14, FontWeight.w500, _muted),
            ),
          for (int i = 0; i < slots.length; i++)
            _LedgerRow(
              index: '0${i + 1}',
              label: slots[i].labelAr,
              value: '${(slots[i].score * 100).round()}٪',
              note: 'ملاءمة المساء لكل المغنين',
              last: i == slots.length - 1 && live == null,
            ),
          if (live != null)
            _LedgerRow(
              index: 'حي',
              label: 'الشبكة دلوقتي',
              value: '${live!.onlineSingerIds.length} أونلاين',
              note: live!.verdictAr,
              last: true,
            ),
          if (partsAr != null && partsAr!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'توزيع الأدوار بالتناوب: '
              '${partsAr!.entries.map((e) => '${e.key} ${e.value}').join(' · ')}',
              style: _body(13.5, FontWeight.w500, _muted),
            ),
          ],
        ],
      ),
    );
  }
}

// ===========================================================================
// 4. Weekly playlist deep link (share / open payload)
// ===========================================================================

/// Result of opening a playlist deep link.
@immutable
class SukoonPlaylistOpenResult {
  const SukoonPlaylistOpenResult({
    required this.ok,
    required this.messageAr,
    this.playlist,
  });
  final bool ok;
  final String messageAr;
  final SukoonWeeklySharePlaylist? playlist;
}

/// `sukoon://playlist/v1.<base64url-json>.<fnv1a-checksum>`
///
/// The payload is the v26 weekly playlist JSON plus issued/expiry
/// stamps. Checksum catches truncation/tampering in chat apps;
/// expiry keeps old links honest. No server involved — opening is
/// pure validation + decode, so it works offline and in tests.
class SukoonPlaylistDeepLink {
  const SukoonPlaylistDeepLink._();

  static const String scheme = 'sukoon';
  static const String host = 'playlist';
  static const String versionTag = 'v1';

  static String _checksum(String payload) {
    int hash = 0x811c9dc5;
    for (final int byte in utf8.encode(payload)) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static String encode(
    SukoonWeeklySharePlaylist playlist, {
    DateTime? issuedAt,
    Duration validFor = const Duration(days: 14),
  }) {
    final DateTime issued = issuedAt ?? DateTime.now();
    final Map<String, Object?> body = <String, Object?>{
      'v': 1,
      'issuedAt': issued.toIso8601String(),
      'expiresAt': issued.add(validFor).toIso8601String(),
      'playlist': playlist.toJson(),
    };
    final String payload = base64Url
        .encode(utf8.encode(jsonEncode(body)))
        .replaceAll('=', '');
    return '$scheme://$host/$versionTag.$payload.${_checksum(payload)}';
  }

  /// Share text: specific Arabic lines + the link (no hype).
  static String shareTextAr(
    SukoonWeeklySharePlaylist playlist, {
    DateTime? issuedAt,
  }) {
    final String link = encode(playlist, issuedAt: issuedAt);
    return '${playlist.titleAr} — ${playlist.tracks.length} أغنية، '
        '${playlist.durationLabelAr}.\n'
        'افتحها في سكون: $link';
  }

  static SukoonPlaylistOpenResult open(String link, {DateTime? now}) {
    final Uri? uri = Uri.tryParse(link.trim());
    if (uri == null || uri.scheme != scheme || uri.host != host) {
      return const SukoonPlaylistOpenResult(
        ok: false,
        messageAr:
            'ده مش رابط قائمة سكون — اتأكد إنه بيبدأ بـ sukoon://playlist',
      );
    }
    final List<String> parts = uri.pathSegments.isEmpty
        ? const <String>[]
        : uri.pathSegments.first.split('.');
    if (parts.length != 3 || parts[0] != versionTag) {
      return const SukoonPlaylistOpenResult(
        ok: false,
        messageAr:
            'صيغة الرابط قديمة أو ناقصة — اطلب رابط جديد من صاحب القائمة',
      );
    }
    final String payload = parts[1];
    if (_checksum(payload) != parts[2]) {
      return const SukoonPlaylistOpenResult(
        ok: false,
        messageAr: 'الرابط وصل ناقص أو متعدّل — انسخه كامل زي ما اتبعت',
      );
    }
    try {
      String padded = payload;
      while (padded.length % 4 != 0) {
        padded += '=';
      }
      final Object? decoded = jsonDecode(utf8.decode(base64Url.decode(padded)));
      if (decoded is! Map<String, Object?>) {
        return const SukoonPlaylistOpenResult(
          ok: false,
          messageAr: 'محتوى الرابط مش مفهوم — اطلب رابط جديد',
        );
      }
      final DateTime? expires = DateTime.tryParse(
        '${decoded['expiresAt'] ?? ''}',
      );
      final DateTime at = now ?? DateTime.now();
      if (expires != null && at.isAfter(expires)) {
        return SukoonPlaylistOpenResult(
          ok: false,
          messageAr:
              'الرابط انتهى يوم ${expires.day}/${expires.month} — '
              'القائمة الأسبوعية بتتجدد، اطلب رابط الأسبوع ده',
        );
      }
      final Object? raw = decoded['playlist'];
      if (raw is! Map<String, Object?>) {
        return const SukoonPlaylistOpenResult(
          ok: false,
          messageAr: 'الرابط من غير قائمة — اطلب رابط جديد',
        );
      }
      final SukoonWeeklySharePlaylist? playlist =
          SukoonWeeklySharePlaylist.fromJson(raw);
      if (playlist == null || playlist.tracks.isEmpty) {
        return const SukoonPlaylistOpenResult(
          ok: false,
          messageAr: 'القائمة فاضية أو بياناتها ناقصة',
        );
      }
      return SukoonPlaylistOpenResult(
        ok: true,
        messageAr:
            'اتفتحت «${playlist.titleAr}» — ${playlist.tracks.length} '
            'أغنية، ${playlist.durationLabelAr}',
        playlist: playlist,
      );
    } on FormatException {
      return const SukoonPlaylistOpenResult(
        ok: false,
        messageAr: 'محتوى الرابط تالف — انسخه كامل أو اطلب رابط جديد',
      );
    }
  }
}

/// Playlist + deep-link panel: tracks as ledger rows (varied by
/// duration, not equal tiles), link shown truncated with its expiry.
class SukoonPlaylistDeepLinkCard extends StatelessWidget {
  const SukoonPlaylistDeepLinkCard({
    super.key,
    required this.playlist,
    required this.link,
    this.onShare,
  });
  final SukoonWeeklySharePlaylist playlist;
  final String link;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final String shown = link.length > 54 ? '${link.substring(0, 54)}…' : link;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _Seed(),
              const SizedBox(width: 8),
              Text(
                playlist.weekLabelAr,
                style: _body(12.5, FontWeight.w700, _sage),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(playlist.titleAr, style: _title(22, _ink)),
          Text(
            '${playlist.tracks.length} أغنية · ${playlist.durationLabelAr}',
            style: _body(14, FontWeight.w500, _muted),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < playlist.tracks.length; i++)
            _LedgerRow(
              index: '${i + 1}'.padLeft(2, '0'),
              label: playlist.tracks[i].titleAr,
              value:
                  '${playlist.tracks[i].durationMinutes.toStringAsFixed(1)} د',
              note:
                  '${playlist.tracks[i].artistAr} · '
                  '${playlist.tracks[i].moodAr}',
              last: i == playlist.tracks.length - 1,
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
          if (onShare != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _ActionText(label: 'شارك الرابط', onTap: onShare!),
            ),
        ],
      ),
    );
  }
}
