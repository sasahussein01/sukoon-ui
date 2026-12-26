// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v24 — delivery timing, evening summary, unlock-and-read,
/// and island quick replies.
///
/// Four calm systems, Arabic RTL first, frosted glass, black island,
/// petal corners, one gold seed, **no glow anywhere**:
///
///  * [SukoonDeliveryPredictor] — learns, per app/channel, the hours at
///    which you actually open notifications (a 24-bin histogram with
///    exponential decay, so this week speaks louder than last month).
///    [SukoonDeliveryPredictor.predictBestWindow] names the best
///    delivery window with a confidence and an Arabic reason;
///    [SukoonDeliveryPredictor.decideDelivery] turns an incoming
///    notification into deliver-now / hold-until / fold-into-digest.
///    Urgent is **never** held, quiet hours are respected, and the
///    whole predictor round-trips through JSON.
///  * [SukoonEveningSummary] + [SukoonEveningSummaryCard] — the calm
///    close of the day: what got done, a preview of tomorrow, the
///    unread digest, and one gentle wind-down suggestion, with a
///    spoken Arabic version via
///    [SukoonEveningSummary.spokenTextArabic].
///  * [SukoonUnlockReadSession] — the morning summary read aloud only
///    after unlock: a locked → unlocking → reading → done/paused
///    state machine that reads items sequentially through an adapter
///    your app supplies (biometrics + TTS; a mock is included),
///    expands the island step by step, and resumes cleanly after an
///    interruption instead of starting over.
///  * [SukoonIslandQuickReplyBar] + [SukoonQuickReplyLearner] —
///    suggested Arabic replies inside the black island, a custom-input
///    field, and a learner that ranks the replies you actually pick
///    higher next time (per conversation context, JSON-persisted).
///
/// Honesty: this file posts nothing, speaks nothing and authenticates
/// nothing by itself. Your app feeds open events in, applies the
/// delivery decisions to its real notification plumbing, and wires the
/// unlock/TTS adapter to platform services. Sample data is simulated
/// demo content and is marked as such.
///
/// Everything is deterministic: time comes from an injectable
/// [SukoonClockV24], never from a hidden `DateTime.now()` deep inside
/// a decision (the default clock is the only place `now` is read).
library;

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../ink_well.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../material.dart';
import '../../progress_indicator.dart';
import '../../text_field.dart';

import '../glass/sukoon_glass_tokens.dart';

// ---------------------------------------------------------------------------
// Shared plumbing
// ---------------------------------------------------------------------------

/// Injectable clock. Tests pass a fixed time; apps may pass
/// `DateTime.now` (the default) or a timezone-aware source.
typedef SukoonClockV24 = DateTime Function();

/// Cream ink used on the deep-green evening panel and black island.
const Color _cream = Color(0xFFF2F0E6);

/// Muted cream for secondary text on dark glass.
const Color _creamMuted = Color(0xB8F2F0E6);

/// Deep-green panel gradient (dark, calm, screenshot-friendly).
const LinearGradient _eveningGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: <Color>[Color(0xFF1C4636), Color(0xFF10281F)],
);

/// Arabic label for an hour of day, e.g. `7 مساءً`, `12 ظهرًا`.
String _arabicHour(int hour) {
  final int h = hour % 24;
  if (h == 0) return '12 منتصف الليل';
  if (h == 12) return '12 ظهرًا';
  if (h < 12) return '$h صباحًا';
  return '${h - 12} مساءً';
}

/// `7:30 مساءً` style label for a [DateTime].
String _arabicClock(DateTime t) {
  final int h24 = t.hour;
  final int h12 = h24 % 12 == 0 ? 12 : h24 % 12;
  final String minute = t.minute.toString().padLeft(2, '0');
  final String suffix = h24 == 0 ? 'منتصف الليل' : (h24 < 12 ? 'صباحًا' : 'مساءً');
  return '$h12:$minute $suffix';
}

/// Frosted-glass shell with petal corners and a hairline edge.
/// Self-contained colours so it renders on any backdrop (golden-safe).
class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child, this.padding = const EdgeInsets.all(18)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final BorderRadius petal = sukoonGlassPetalRadius(28, Directionality.of(context));
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: _eveningGradient,
        borderRadius: petal,
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10)),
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
              border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 0.8),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Small section heading: gold seed + Arabic title.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SukoonGlassSeed(size: 8, color: SukoonGlassColors.goldSoft),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(color: _cream, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Notification delivery-time prediction
// ---------------------------------------------------------------------------

/// How much an incoming notification may wait.
enum SukoonDeliveryUrgencyV24 {
  /// Can wait for the digest.
  low,

  /// Normal: may be held briefly for a better window.
  normal,

  /// Important: delivered now unless quiet hours say otherwise.
  high,

  /// Never held, never digested, quiet hours do not apply.
  urgent,
}

/// Quiet hours, e.g. 23:00 → 07:00 (wrapping past midnight is normal).
@immutable
class SukoonQuietHoursV24 {
  const SukoonQuietHoursV24({
    this.startHour = 23,
    this.startMinute = 0,
    this.endHour = 7,
    this.endMinute = 0,
    this.enabled = true,
  });

  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final bool enabled;

  int get _start => startHour * 60 + startMinute;
  int get _end => endHour * 60 + endMinute;

  /// Whether [t] falls inside quiet hours.
  bool contains(DateTime t) {
    if (!enabled || _start == _end) return false;
    final int m = t.hour * 60 + t.minute;
    return _start < _end ? (m >= _start && m < _end) : (m >= _start || m < _end);
  }

  /// The moment quiet hours next end at or after [t]
  /// (returns [t] itself when [t] is not quiet).
  DateTime nextEnd(DateTime t) {
    if (!contains(t)) return t;
    DateTime end = DateTime(t.year, t.month, t.day, endHour, endMinute);
    if (!end.isAfter(t)) end = end.add(const Duration(days: 1));
    return end;
  }

  /// `من 11 مساءً إلى 7 صباحًا`
  String get labelArabic => 'من ${_arabicHour(startHour)} إلى ${_arabicHour(endHour)}';

  Map<String, Object?> toJson() => <String, Object?>{
    'startHour': startHour,
    'startMinute': startMinute,
    'endHour': endHour,
    'endMinute': endMinute,
    'enabled': enabled,
  };

  factory SukoonQuietHoursV24.fromJson(Map<String, Object?> json) {
    return SukoonQuietHoursV24(
      startHour: (json['startHour'] as num?)?.toInt() ?? 23,
      startMinute: (json['startMinute'] as num?)?.toInt() ?? 0,
      endHour: (json['endHour'] as num?)?.toInt() ?? 7,
      endMinute: (json['endMinute'] as num?)?.toInt() ?? 0,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonQuietHoursV24 &&
      other.startHour == startHour &&
      other.startMinute == startMinute &&
      other.endHour == endHour &&
      other.endMinute == endMinute &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(startHour, startMinute, endHour, endMinute, enabled);
}

/// One notification your app is about to post, described for a decision.
@immutable
class SukoonIncomingNotificationV24 {
  const SukoonIncomingNotificationV24({
    required this.id,
    required this.appId,
    required this.channelId,
    required this.title,
    this.body = '',
    this.urgency = SukoonDeliveryUrgencyV24.normal,
    this.expiresAt,
  });

  final String id;
  final String appId;
  final String channelId;
  final String title;
  final String body;
  final SukoonDeliveryUrgencyV24 urgency;

  /// After this moment the notification is useless (a code, a train).
  /// A hold that would pass expiry is shortened or dropped.
  final DateTime? expiresAt;

  /// Learning key: `appId/channelId`.
  String get channelKey => '$appId/$channelId';
}

/// A predicted best delivery window: `[startHour, endHour)` local time,
/// wrapping past midnight when [endHour] <= [startHour].
@immutable
class SukoonDeliveryWindowV24 {
  const SukoonDeliveryWindowV24({
    required this.startHour,
    required this.endHour,
    required this.confidence,
    required this.sampleWeight,
    required this.reasonArabic,
    this.isColdStart = false,
  });

  final int startHour;

  /// Exclusive end hour, 0–23 (may be <= [startHour] when wrapping).
  final int endHour;

  /// 0–1. Low while the predictor is still learning.
  final double confidence;

  /// Decayed open-event weight behind this prediction.
  final double sampleWeight;

  /// Plain-Arabic explanation, ready to show the user.
  final String reasonArabic;

  /// True when there was too little evidence and a calm default
  /// (early evening) was used instead of learned behaviour.
  final bool isColdStart;

  bool containsHour(int hour) {
    final int h = hour % 24;
    return startHour < endHour ? (h >= startHour && h < endHour) : (h >= startHour || h < endHour);
  }

  /// Next moment this window opens at or after [from]
  /// ([from] itself when already inside the window).
  DateTime nextStart(DateTime from) {
    if (containsHour(from.hour)) return from;
    DateTime start = DateTime(from.year, from.month, from.day, startHour);
    if (!start.isAfter(from)) start = start.add(const Duration(days: 1));
    return start;
  }

  /// `بين 7 مساءً و9 مساءً`
  String get labelArabic => 'بين ${_arabicHour(startHour)} و${_arabicHour(endHour)}';

  @override
  String toString() =>
      'SukoonDeliveryWindowV24($startHour→$endHour, '
      'confidence ${confidence.toStringAsFixed(2)})';
}

/// What the predictor decided to do with a notification.
enum SukoonDeliveryActionV24 {
  /// Post it right now.
  deliverNow,

  /// Hold it until [SukoonDeliveryDecisionV24.deliverAt].
  holdUntil,

  /// Fold it into the next digest at
  /// [SukoonDeliveryDecisionV24.deliverAt].
  digest,
}

/// A delivery decision with its Arabic explanation.
@immutable
class SukoonDeliveryDecisionV24 {
  const SukoonDeliveryDecisionV24({
    required this.action,
    required this.deliverAt,
    required this.window,
    required this.reasonArabic,
  });

  final SukoonDeliveryActionV24 action;

  /// When to post (== decision time for [SukoonDeliveryActionV24.deliverNow]).
  final DateTime deliverAt;

  /// The predicted window the decision was based on.
  final SukoonDeliveryWindowV24 window;

  final String reasonArabic;

  double get confidence => window.confidence;

  /// Short Arabic chip label: `الآن` / `يُؤجَّل` / `في الملخص`.
  String get actionLabelArabic => switch (action) {
    SukoonDeliveryActionV24.deliverNow => 'يصل الآن',
    SukoonDeliveryActionV24.holdUntil => 'يُؤجَّل لوقت أنسب',
    SukoonDeliveryActionV24.digest => 'يدخل الملخص',
  };
}

/// Decayed 24-bin open-hour histogram for one learning key.
class _HourHistogram {
  _HourHistogram(this.bins, this.lastDecayAt);

  factory _HourHistogram.empty(DateTime at) => _HourHistogram(List<double>.filled(24, 0), at);

  final List<double> bins;
  DateTime lastDecayAt;

  double get total => bins.fold(0, (double a, double b) => a + b);

  void decayTo(DateTime at, double halfLifeDays) {
    if (!at.isAfter(lastDecayAt)) return;
    final double days = at.difference(lastDecayAt).inMicroseconds / Duration.microsecondsPerDay;
    final double factor = math.pow(0.5, days / halfLifeDays).toDouble();
    for (int i = 0; i < 24; i++) {
      bins[i] *= factor;
    }
    lastDecayAt = at;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'bins': bins,
    'lastDecayAt': lastDecayAt.toIso8601String(),
  };

  factory _HourHistogram.fromJson(Map<String, Object?> json) {
    final List<Object?> raw = (json['bins'] as List<Object?>?) ?? const <Object?>[];
    final List<double> bins = List<double>.generate(
      24,
      (int i) => i < raw.length ? (raw[i] as num).toDouble() : 0,
    );
    return _HourHistogram(
      bins,
      DateTime.tryParse(json['lastDecayAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

/// Learns when you open each app/channel and predicts calm delivery.
///
/// Feed it [recordOpen] whenever a notification is opened (and
/// optionally [recordDismiss] for a weak negative signal). Ask it
/// [predictBestWindow] for display, and [decideDelivery] for every
/// incoming notification. Persist with [encode]/[SukoonDeliveryPredictor.decode].
class SukoonDeliveryPredictor {
  SukoonDeliveryPredictor({
    SukoonClockV24? clock,
    this.halfLifeDays = 14,
    this.quietHours = const SukoonQuietHoursV24(),
    this.digestHours = const <int>[8, 13, 20],
    this.windowHours = 2,
    this.maxHold = const Duration(hours: 4),
  }) : _clock = clock ?? DateTime.now;

  final SukoonClockV24 _clock;

  /// Days for old open-evidence to lose half its weight.
  final double halfLifeDays;

  final SukoonQuietHoursV24 quietHours;

  /// Local hours at which digests are delivered (sorted, 0–23).
  final List<int> digestHours;

  /// Width of the predicted best window, in hours.
  final int windowHours;

  /// A normal notification is never held longer than this for a window.
  final Duration maxHold;

  /// channelKey → histogram. App-level and global fallbacks are derived
  /// by summing, so evidence is never double-counted in storage.
  final Map<String, _HourHistogram> _byChannel = <String, _HourHistogram>{};

  /// Minimum decayed weight before a channel's own histogram is trusted
  /// over the app-level / global fallback.
  static const double _minTrustedWeight = 3;

  // -- learning -----------------------------------------------------------

  /// Record that a notification from [appId]/[channelId] was opened.
  void recordOpen({required String appId, required String channelId, DateTime? at, double weight = 1}) {
    final DateTime t = at ?? _clock();
    final _HourHistogram h = _histogramFor('$appId/$channelId', t);
    h.decayTo(t, halfLifeDays);
    h.bins[t.hour] += weight;
  }

  /// Record a dismissal: weak evidence this hour is a bad time.
  /// Subtracts a little from the hour (floored at zero), never deletes
  /// the channel's history.
  void recordDismiss({required String appId, required String channelId, DateTime? at, double weight = 0.35}) {
    final DateTime t = at ?? _clock();
    final _HourHistogram h = _histogramFor('$appId/$channelId', t);
    h.decayTo(t, halfLifeDays);
    h.bins[t.hour] = math.max(0, h.bins[t.hour] - weight);
  }

  _HourHistogram _histogramFor(String key, DateTime at) =>
      _byChannel.putIfAbsent(key, () => _HourHistogram.empty(at));

  /// Decayed 24-bin histogram that would back a prediction for
  /// [appId]/[channelId] (channel → app → global fallback), for charts.
  List<double> histogramFor({required String appId, required String channelId, DateTime? at}) =>
      List<double>.unmodifiable(_evidenceBins(appId, channelId, at ?? _clock()).bins);

  ({List<double> bins, String scopeArabic}) _evidenceBins(String appId, String channelId, DateTime at) {
    List<double> sumWhere(bool Function(String key) test) {
      final List<double> out = List<double>.filled(24, 0);
      _byChannel.forEach((String key, _HourHistogram h) {
        if (!test(key)) return;
        h.decayTo(at, halfLifeDays);
        for (int i = 0; i < 24; i++) {
          out[i] += h.bins[i];
        }
      });
      return out;
    }

    final List<double> channel = sumWhere((String k) => k == '$appId/$channelId');
    if (_sum(channel) >= _minTrustedWeight) {
      return (bins: channel, scopeArabic: 'لهذه القناة');
    }
    final List<double> app = sumWhere((String k) => k.startsWith('$appId/'));
    if (_sum(app) >= _minTrustedWeight) {
      return (bins: app, scopeArabic: 'لهذا التطبيق');
    }
    final List<double> all = sumWhere((String k) => true);
    if (_sum(all) >= _minTrustedWeight) {
      return (bins: all, scopeArabic: 'لعاداتك عمومًا');
    }
    // Not enough evidence anywhere: return the strongest partial signal
    // so the caller can still report an honest low confidence.
    final List<double> best = <List<double>>[
      channel,
      app,
      all,
    ].reduce((List<double> a, List<double> b) => _sum(a) >= _sum(b) ? a : b);
    return (bins: best, scopeArabic: 'لسه بنتعلم');
  }

  static double _sum(List<double> bins) => bins.fold(0, (double a, double b) => a + b);

  // -- prediction ---------------------------------------------------------

  /// The window in which [appId]/[channelId] notifications are most
  /// likely to be opened, with confidence and an Arabic reason.
  SukoonDeliveryWindowV24 predictBestWindow({
    required String appId,
    required String channelId,
    DateTime? at,
  }) {
    final DateTime t = at ?? _clock();
    final ({List<double> bins, String scopeArabic}) evidence = _evidenceBins(appId, channelId, t);
    final double total = _sum(evidence.bins);

    if (total < _minTrustedWeight) {
      return SukoonDeliveryWindowV24(
        startHour: 19,
        endHour: 19 + windowHours,
        confidence: 0.15 + 0.1 * (total / _minTrustedWeight),
        sampleWeight: total,
        isColdStart: true,
        reasonArabic:
            'لسه بنتعلم عاداتك ${evidence.scopeArabic}، فاخترنا أول المساء '
            'كوقت هادئ افتراضي لحد ما تتجمع إشارات أكتر.',
      );
    }

    // Circular smoothing so a 19:55 habit also lifts the 20:00 bin.
    final List<double> smooth = List<double>.generate(24, (int i) {
      return 0.25 * evidence.bins[(i + 23) % 24] +
          0.5 * evidence.bins[i] +
          0.25 * evidence.bins[(i + 1) % 24];
    });

    int bestStart = 0;
    double bestScore = -1;
    for (int start = 0; start < 24; start++) {
      double score = 0;
      for (int k = 0; k < windowHours; k++) {
        score += smooth[(start + k) % 24];
      }
      if (score > bestScore) {
        bestScore = score;
        bestStart = start;
      }
    }

    final double share = (bestScore / total).clamp(0, 1).toDouble();
    // Confidence needs both concentration and enough evidence.
    final double evidenceFactor = total / (total + 4);
    final double confidence = (0.3 + 0.7 * share) * evidenceFactor.clamp(0, 1).toDouble();
    final int endHour = (bestStart + windowHours) % 24;
    final int percent = (share * 100).round();

    return SukoonDeliveryWindowV24(
      startHour: bestStart,
      endHour: endHour,
      confidence: confidence.clamp(0, 0.98).toDouble(),
      sampleWeight: total,
      reasonArabic:
          'غالبًا بتفتح إشعارات ${evidence.scopeArabic} '
          'بين ${_arabicHour(bestStart)} و${_arabicHour(endHour)} '
          '(حوالي $percent٪ من مرات الفتح)، فده أنسب وقت للتوصيل.',
    );
  }

  /// Next digest moment strictly after [from].
  DateTime nextDigestAt(DateTime from) {
    final List<int> hours = List<int>.of(digestHours)..sort();
    for (final int h in hours) {
      final DateTime candidate = DateTime(from.year, from.month, from.day, h);
      if (candidate.isAfter(from)) return candidate;
    }
    return DateTime(from.year, from.month, from.day + 1, hours.first);
  }

  // -- decision -----------------------------------------------------------

  /// Decide what to do with [notification] at [now] (default: clock).
  ///
  /// Rules, in order: urgent always delivers now; an expiring
  /// notification is never held past its expiry; quiet hours hold
  /// everything else until they end (low urgency goes to the digest);
  /// inside the predicted window, or while confidence is low, deliver
  /// now; otherwise hold briefly for the window if it opens within
  /// [maxHold], else low urgency digests and normal delivers now
  /// rather than waiting half a day for a maybe.
  SukoonDeliveryDecisionV24 decideDelivery(SukoonIncomingNotificationV24 notification, {DateTime? now}) {
    final DateTime t = now ?? _clock();
    final SukoonDeliveryWindowV24 window = predictBestWindow(
      appId: notification.appId,
      channelId: notification.channelId,
      at: t,
    );

    SukoonDeliveryDecisionV24 make(SukoonDeliveryActionV24 action, DateTime at, String reason) =>
        SukoonDeliveryDecisionV24(action: action, deliverAt: at, window: window, reasonArabic: reason);

    if (notification.urgency == SukoonDeliveryUrgencyV24.urgent) {
      return make(
        SukoonDeliveryActionV24.deliverNow,
        t,
        'إشعار عاجل، والعاجل لا يُؤجَّل أبدًا — يصل الآن حتى في أوقات الهدوء.',
      );
    }

    final DateTime? expiry = notification.expiresAt;
    final bool expiresSoon = expiry != null && expiry.difference(t) < const Duration(minutes: 45);
    if (expiresSoon) {
      return make(
        SukoonDeliveryActionV24.deliverNow,
        t,
        'الإشعار ده له وقت انتهاء قريب (${_arabicClock(expiry)})، '
        'فالتأجيل هيضيّع فايدته — يصل الآن.',
      );
    }

    if (quietHours.contains(t)) {
      final DateTime quietEnd = quietHours.nextEnd(t);
      if (notification.urgency == SukoonDeliveryUrgencyV24.low) {
        final DateTime digestAt = nextDigestAt(quietEnd);
        return make(
          SukoonDeliveryActionV24.digest,
          digestAt,
          'إحنا في أوقات الهدوء (${quietHours.labelArabic}) والإشعار '
          'مش مستعجل، فهيدخل ملخص ${_arabicClock(digestAt)}.',
        );
      }
      final DateTime holdTo = expiry != null && expiry.isBefore(quietEnd) ? t : quietEnd;
      if (holdTo == t) {
        return make(
          SukoonDeliveryActionV24.deliverNow,
          t,
          'أوقات هدوء، لكن الإشعار هينتهي قبل ما تخلص — يصل الآن.',
        );
      }
      return make(
        SukoonDeliveryActionV24.holdUntil,
        holdTo,
        'إحنا في أوقات الهدوء (${quietHours.labelArabic})، '
        'فهنستنى لحد ${_arabicClock(holdTo)}.',
      );
    }

    if (window.containsHour(t.hour)) {
      return make(
        SukoonDeliveryActionV24.deliverNow,
        t,
        'دلوقتي جوه أنسب وقت للتوصيل (${window.labelArabic}) — يصل الآن.',
      );
    }

    if (window.isColdStart || window.confidence < 0.35) {
      if (notification.urgency == SukoonDeliveryUrgencyV24.low) {
        final DateTime digestAt = nextDigestAt(t);
        return make(
          SukoonDeliveryActionV24.digest,
          digestAt,
          'لسه معندناش إشارات كفاية للتنبؤ، والإشعار مش مستعجل، '
          'فالأهدى إنه يدخل ملخص ${_arabicClock(digestAt)}.',
        );
      }
      return make(
        SukoonDeliveryActionV24.deliverNow,
        t,
        'لسه بنتعلم عادات فتحك للقناة دي، فمش هنأجل على تخمين — يصل الآن.',
      );
    }

    final DateTime windowStart = window.nextStart(t);
    final Duration wait = windowStart.difference(t);
    if (notification.urgency == SukoonDeliveryUrgencyV24.high) {
      return make(
        SukoonDeliveryActionV24.deliverNow,
        t,
        'إشعار مهم، فمش هنستنى نافذة ${_arabicHour(window.startHour)} '
        'رغم إنها الأنسب عادةً — يصل الآن.',
      );
    }
    if (wait <= maxHold && (expiry == null || windowStart.isBefore(expiry))) {
      return make(
        SukoonDeliveryActionV24.holdUntil,
        windowStart,
        '${window.reasonArabic} هنأجله لحد ${_arabicClock(windowStart)}.',
      );
    }
    if (notification.urgency == SukoonDeliveryUrgencyV24.low) {
      final DateTime digestAt = nextDigestAt(t);
      return make(
        SukoonDeliveryActionV24.digest,
        digestAt,
        'أنسب وقت (${window.labelArabic}) بعيد، والإشعار مش مستعجل، '
        'فيدخل ملخص ${_arabicClock(digestAt)} بدل ما يزعجك دلوقتي.',
      );
    }
    return make(
      SukoonDeliveryActionV24.deliverNow,
      t,
      'أنسب وقت (${window.labelArabic}) بعيد أكتر من حد التأجيل، '
      'فالأفيد إنه يصل الآن بدل ما يستنى نص يوم.',
    );
  }

  // -- persistence --------------------------------------------------------

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 24,
    'halfLifeDays': halfLifeDays,
    'quietHours': quietHours.toJson(),
    'digestHours': digestHours,
    'windowHours': windowHours,
    'maxHoldMinutes': maxHold.inMinutes,
    'channels': _byChannel.map((String k, _HourHistogram v) => MapEntry<String, Object?>(k, v.toJson())),
  };

  factory SukoonDeliveryPredictor.fromJson(Map<String, Object?> json, {SukoonClockV24? clock}) {
    final SukoonDeliveryPredictor predictor = SukoonDeliveryPredictor(
      clock: clock,
      halfLifeDays: (json['halfLifeDays'] as num?)?.toDouble() ?? 14,
      quietHours: SukoonQuietHoursV24.fromJson(
        (json['quietHours'] as Map<Object?, Object?>?)?.cast<String, Object?>() ?? const <String, Object?>{},
      ),
      digestHours: ((json['digestHours'] as List<Object?>?) ?? const <Object?>[8, 13, 20])
          .map((Object? e) => (e as num).toInt())
          .toList(),
      windowHours: (json['windowHours'] as num?)?.toInt() ?? 2,
      maxHold: Duration(minutes: (json['maxHoldMinutes'] as num?)?.toInt() ?? 240),
    );
    final Map<String, Object?> channels =
        (json['channels'] as Map<Object?, Object?>?)?.cast<String, Object?>() ?? const <String, Object?>{};
    channels.forEach((String key, Object? value) {
      if (value is Map<Object?, Object?>) {
        predictor._byChannel[key] = _HourHistogram.fromJson(value.cast<String, Object?>());
      }
    });
    return predictor;
  }

  /// JSON string form, ready for shared_preferences / a file.
  String encode() => jsonEncode(toJson());

  /// Inverse of [encode]. Throws [FormatException] on bad input.
  factory SukoonDeliveryPredictor.decode(String source, {SukoonClockV24? clock}) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('SukoonDeliveryPredictor: not a JSON map');
    }
    return SukoonDeliveryPredictor.fromJson(decoded.cast<String, Object?>(), clock: clock);
  }
}

// ---------------------------------------------------------------------------
// 2. Evening summary
// ---------------------------------------------------------------------------

/// Kind of a finished-today item (drives its icon in the card).
enum SukoonEveningItemKindV24 {
  task,
  meeting,
  message,
  health,
  finance,
  other;

  String get labelArabic => switch (this) {
    SukoonEveningItemKindV24.task => 'مهمة',
    SukoonEveningItemKindV24.meeting => 'اجتماع',
    SukoonEveningItemKindV24.message => 'رسائل',
    SukoonEveningItemKindV24.health => 'صحة',
    SukoonEveningItemKindV24.finance => 'ماليات',
    SukoonEveningItemKindV24.other => 'أخرى',
  };

  IconData get icon => switch (this) {
    SukoonEveningItemKindV24.task => Icons.check_circle_outline,
    SukoonEveningItemKindV24.meeting => Icons.groups_outlined,
    SukoonEveningItemKindV24.message => Icons.chat_bubble_outline,
    SukoonEveningItemKindV24.health => Icons.favorite_border,
    SukoonEveningItemKindV24.finance => Icons.account_balance_wallet_outlined,
    SukoonEveningItemKindV24.other => Icons.spa_outlined,
  };
}

/// One thing that got done today.
@immutable
class SukoonEveningDoneItemV24 {
  const SukoonEveningDoneItemV24({
    required this.title,
    this.detail = '',
    this.kind = SukoonEveningItemKindV24.task,
  });

  final String title;
  final String detail;
  final SukoonEveningItemKindV24 kind;

  Map<String, Object?> toJson() => <String, Object?>{'title': title, 'detail': detail, 'kind': kind.name};

  factory SukoonEveningDoneItemV24.fromJson(Map<String, Object?> json) {
    return SukoonEveningDoneItemV24(
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      kind: SukoonEveningItemKindV24.values.firstWhere(
        (SukoonEveningItemKindV24 k) => k.name == json['kind'],
        orElse: () => SukoonEveningItemKindV24.other,
      ),
    );
  }
}

/// One thing waiting tomorrow (preview only — tonight stays calm).
@immutable
class SukoonTomorrowItemV24 {
  const SukoonTomorrowItemV24({
    required this.title,
    this.timeLabel = '',
    this.detail = '',
    this.isFirstOfDay = false,
  });

  final String title;

  /// Pre-formatted Arabic time, e.g. `9 صباحًا`.
  final String timeLabel;
  final String detail;

  /// Marks the first commitment of tomorrow (shown with the seed).
  final bool isFirstOfDay;

  Map<String, Object?> toJson() => <String, Object?>{
    'title': title,
    'timeLabel': timeLabel,
    'detail': detail,
    'isFirstOfDay': isFirstOfDay,
  };

  factory SukoonTomorrowItemV24.fromJson(Map<String, Object?> json) {
    return SukoonTomorrowItemV24(
      title: json['title'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      isFirstOfDay: json['isFirstOfDay'] as bool? ?? false,
    );
  }
}

/// Unread messages from one app, folded into one calm line.
@immutable
class SukoonUnreadDigestV24 {
  const SukoonUnreadDigestV24({required this.appName, required this.count, this.preview = ''});

  final String appName;
  final int count;
  final String preview;

  /// `واتساب: 3 رسائل غير مقروءة`
  String get lineArabic => '$appName: $count ${count == 1 ? 'رسالة غير مقروءة' : 'رسائل غير مقروءة'}';

  Map<String, Object?> toJson() => <String, Object?>{'appName': appName, 'count': count, 'preview': preview};

  factory SukoonUnreadDigestV24.fromJson(Map<String, Object?> json) {
    return SukoonUnreadDigestV24(
      appName: json['appName'] as String? ?? '',
      count: (json['count'] as num?)?.toInt() ?? 0,
      preview: json['preview'] as String? ?? '',
    );
  }
}

/// How the wind-down suggestion asks you to slow down.
enum SukoonWindDownKindV24 {
  breathe,
  walk,
  read,
  stretch,
  screenBreak,
  earlySleep;

  IconData get icon => switch (this) {
    SukoonWindDownKindV24.breathe => Icons.air,
    SukoonWindDownKindV24.walk => Icons.directions_walk,
    SukoonWindDownKindV24.read => Icons.menu_book_outlined,
    SukoonWindDownKindV24.stretch => Icons.self_improvement,
    SukoonWindDownKindV24.screenBreak => Icons.phone_disabled_outlined,
    SukoonWindDownKindV24.earlySleep => Icons.bedtime_outlined,
  };
}

/// One gentle suggestion for closing the day.
@immutable
class SukoonWindDownSuggestionV24 {
  const SukoonWindDownSuggestionV24({
    required this.titleArabic,
    required this.detailArabic,
    required this.minutes,
    this.kind = SukoonWindDownKindV24.breathe,
  });

  final String titleArabic;
  final String detailArabic;
  final int minutes;
  final SukoonWindDownKindV24 kind;

  /// Deterministic pick from the shape of the day — no randomness, so
  /// the same evening always suggests the same calm thing.
  ///
  /// [screenMinutes] today's screen time, [stressLevel] 0–1 if your app
  /// tracks it, [sleepHour] the user's usual bedtime hour (0–23),
  /// [now] injectable for tests.
  factory SukoonWindDownSuggestionV24.suggest({
    int screenMinutes = 0,
    double stressLevel = 0,
    int sleepHour = 23,
    DateTime? now,
  }) {
    final DateTime t = now ?? DateTime.now();
    final int minutesToSleep = ((sleepHour - t.hour) % 24) * 60 - t.minute;
    if (minutesToSleep >= 0 && minutesToSleep <= 45) {
      return const SukoonWindDownSuggestionV24(
        titleArabic: 'قرّب وقت النوم',
        detailArabic:
            'خفّف الإضاءة وسيب الموبايل على الشاحن بعيد عن السرير، '
            'وبكرة يبدأ على رواقة.',
        minutes: 10,
        kind: SukoonWindDownKindV24.earlySleep,
      );
    }
    if (screenMinutes >= 360) {
      return const SukoonWindDownSuggestionV24(
        titleArabic: 'استراحة من الشاشة',
        detailArabic:
            'يومك كان طويل قدام الشاشات. اقفل الإشعارات ربع ساعة '
            'واعمل مشروب دافئ على مهلك.',
        minutes: 15,
        kind: SukoonWindDownKindV24.screenBreak,
      );
    }
    if (stressLevel >= 0.7) {
      return const SukoonWindDownSuggestionV24(
        titleArabic: 'تنفّس على مهلك',
        detailArabic:
            'أربع عدّات شهيق، أربع عدّات حبس، وست عدّات زفير. '
            'كررها خمس مرات وسيب كتافك تنزل.',
        minutes: 5,
        kind: SukoonWindDownKindV24.breathe,
      );
    }
    if (t.hour >= 18 && t.hour <= 21) {
      return const SukoonWindDownSuggestionV24(
        titleArabic: 'مشية قصيرة',
        detailArabic:
            'عشر دقائق مشي حوالين البيت هتفرّغ دماغك من اليوم '
            'وتجهّزك لنوم أعمق.',
        minutes: 10,
        kind: SukoonWindDownKindV24.walk,
      );
    }
    return const SukoonWindDownSuggestionV24(
      titleArabic: 'صفحات قبل النوم',
      detailArabic:
          'اقرأ كام صفحة من كتاب بتحبه، بعيد عن أخبار اليوم '
          'وملخصاته.',
      minutes: 15,
      kind: SukoonWindDownKindV24.read,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'titleArabic': titleArabic,
    'detailArabic': detailArabic,
    'minutes': minutes,
    'kind': kind.name,
  };

  factory SukoonWindDownSuggestionV24.fromJson(Map<String, Object?> json) {
    return SukoonWindDownSuggestionV24(
      titleArabic: json['titleArabic'] as String? ?? '',
      detailArabic: json['detailArabic'] as String? ?? '',
      minutes: (json['minutes'] as num?)?.toInt() ?? 10,
      kind: SukoonWindDownKindV24.values.firstWhere(
        (SukoonWindDownKindV24 k) => k.name == json['kind'],
        orElse: () => SukoonWindDownKindV24.breathe,
      ),
    );
  }
}

/// The evening summary model: done today, tomorrow preview, unread
/// digest, and one wind-down suggestion.
@immutable
class SukoonEveningSummary {
  const SukoonEveningSummary({
    required this.date,
    this.greetingName = '',
    this.doneToday = const <SukoonEveningDoneItemV24>[],
    this.tomorrow = const <SukoonTomorrowItemV24>[],
    this.unread = const <SukoonUnreadDigestV24>[],
    this.windDown = const SukoonWindDownSuggestionV24(
      titleArabic: 'تنفّس على مهلك',
      detailArabic: 'خد نفس عميق وسيب اليوم يعدّي.',
      minutes: 5,
    ),
    this.plannedToday = 0,
  });

  /// The evening this summary belongs to.
  final DateTime date;

  /// Optional first name for the greeting (`مساء الخير يا …`).
  final String greetingName;

  final List<SukoonEveningDoneItemV24> doneToday;
  final List<SukoonTomorrowItemV24> tomorrow;
  final List<SukoonUnreadDigestV24> unread;
  final SukoonWindDownSuggestionV24 windDown;

  /// How many things were planned today (0 = unknown, hide the ratio).
  final int plannedToday;

  int get totalUnread => unread.fold(0, (int a, SukoonUnreadDigestV24 u) => a + u.count);

  /// 0–1 completion of today's plan, or null when unknown.
  double? get completionRatio =>
      plannedToday <= 0 ? null : (doneToday.length / plannedToday).clamp(0, 1).toDouble();

  String get greetingArabic => greetingName.isEmpty ? 'مساء الخير' : 'مساء الخير يا $greetingName';

  /// `أنجزت 4 من 5 حاجات النهاردة — يوم يستاهل يتقفل بهدوء.`
  String get completionLineArabic {
    if (doneToday.isEmpty) {
      return 'يوم هادئ من غير إنجازات مسجلة، وده عادي — الراحة إنجاز برضه.';
    }
    if (plannedToday > 0) {
      return 'أنجزت ${doneToday.length} من $plannedToday حاجات النهاردة — '
          'يوم يستاهل يتقفل بهدوء.';
    }
    return 'أنجزت ${doneToday.length} حاجات النهاردة — '
        'يوم يستاهل يتقفل بهدوء.';
  }

  /// The whole summary as one spoken Arabic paragraph, ready for TTS.
  String spokenTextArabic() {
    final StringBuffer out = StringBuffer()
      ..write('$greetingArabic. ')
      ..write('$completionLineArabic ');
    if (doneToday.isNotEmpty) {
      out.write('اللي خلص: ${doneToday.map((SukoonEveningDoneItemV24 d) => d.title).join('، ')}. ');
    }
    if (totalUnread > 0) {
      out.write(
        'عندك $totalUnread رسائل غير مقروءة، '
        'أكترها من ${unread.reduce((SukoonUnreadDigestV24 a, SukoonUnreadDigestV24 b) => a.count >= b.count ? a : b).appName}، '
        'وهي مستنياك لبكرة من غير استعجال. ',
      );
    } else {
      out.write('صندوق رسائلك فاضي، مفيش حاجة مستنياك. ');
    }
    if (tomorrow.isNotEmpty) {
      final SukoonTomorrowItemV24 first = tomorrow.firstWhere(
        (SukoonTomorrowItemV24 t) => t.isFirstOfDay,
        orElse: () => tomorrow.first,
      );
      out.write(
        'بكرة عندك ${tomorrow.length} حاجات، أولها ${first.title}'
        '${first.timeLabel.isEmpty ? '' : ' الساعة ${first.timeLabel}'}. ',
      );
    }
    out.write(
      'وآخر حاجة قبل ما تقفل اليوم: ${windDown.titleArabic}. '
      '${windDown.detailArabic}',
    );
    return out.toString();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'date': date.toIso8601String(),
    'greetingName': greetingName,
    'doneToday': doneToday.map((SukoonEveningDoneItemV24 d) => d.toJson()).toList(),
    'tomorrow': tomorrow.map((SukoonTomorrowItemV24 t) => t.toJson()).toList(),
    'unread': unread.map((SukoonUnreadDigestV24 u) => u.toJson()).toList(),
    'windDown': windDown.toJson(),
    'plannedToday': plannedToday,
  };

  factory SukoonEveningSummary.fromJson(Map<String, Object?> json) {
    List<T> list<T>(String key, T Function(Map<String, Object?>) parse) {
      final List<Object?> raw = (json[key] as List<Object?>?) ?? const <Object?>[];
      return raw
          .whereType<Map<Object?, Object?>>()
          .map((Map<Object?, Object?> m) => parse(m.cast<String, Object?>()))
          .toList();
    }

    return SukoonEveningSummary(
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      greetingName: json['greetingName'] as String? ?? '',
      doneToday: list('doneToday', SukoonEveningDoneItemV24.fromJson),
      tomorrow: list('tomorrow', SukoonTomorrowItemV24.fromJson),
      unread: list('unread', SukoonUnreadDigestV24.fromJson),
      windDown: SukoonWindDownSuggestionV24.fromJson(
        (json['windDown'] as Map<Object?, Object?>?)?.cast<String, Object?>() ?? const <String, Object?>{},
      ),
      plannedToday: (json['plannedToday'] as num?)?.toInt() ?? 0,
    );
  }

  /// Simulated demo content for catalogs and golden screenshots.
  /// This is **not** real user data.
  factory SukoonEveningSummary.sample({DateTime? date}) {
    return SukoonEveningSummary(
      date: date ?? DateTime(2026, 12, 26, 21, 30),
      greetingName: 'صديقي',
      plannedToday: 5,
      doneToday: const <SukoonEveningDoneItemV24>[
        SukoonEveningDoneItemV24(title: 'خلّصت تقرير المشروع', detail: 'واتبعت للفريق قبل الضهر'),
        SukoonEveningDoneItemV24(
          title: 'اجتماع الفريق الأسبوعي',
          detail: 'اتفقنا على خطة الأسبوع الجاي',
          kind: SukoonEveningItemKindV24.meeting,
        ),
        SukoonEveningDoneItemV24(
          title: 'مشيت ٦٠٠٠ خطوة',
          detail: 'أكتر من هدف اليوم',
          kind: SukoonEveningItemKindV24.health,
        ),
        SukoonEveningDoneItemV24(title: 'دفعت فاتورة الكهرباء', kind: SukoonEveningItemKindV24.finance),
      ],
      tomorrow: const <SukoonTomorrowItemV24>[
        SukoonTomorrowItemV24(title: 'تمرين الصبح', timeLabel: '7 صباحًا', isFirstOfDay: true),
        SukoonTomorrowItemV24(
          title: 'مكالمة مع العميل',
          timeLabel: '11 صباحًا',
          detail: 'مراجعة النسخة الأخيرة',
        ),
        SukoonTomorrowItemV24(title: 'عشاء عائلي', timeLabel: '8 مساءً'),
      ],
      unread: const <SukoonUnreadDigestV24>[
        SukoonUnreadDigestV24(appName: 'واتساب', count: 3, preview: 'تمام، نشوفك بكرة إن شاء الله'),
        SukoonUnreadDigestV24(appName: 'البريد', count: 2),
      ],
      windDown: const SukoonWindDownSuggestionV24(
        titleArabic: 'مشية قصيرة',
        detailArabic:
            'عشر دقائق مشي حوالين البيت هتفرّغ دماغك من اليوم '
            'وتجهّزك لنوم أعمق.',
        minutes: 10,
        kind: SukoonWindDownKindV24.walk,
      ),
    );
  }
}

/// The evening summary as a calm deep-green glass card.
/// Self-contained colours; renders standalone in a golden screenshot.
class SukoonEveningSummaryCard extends StatelessWidget {
  const SukoonEveningSummaryCard({
    super.key,
    required this.summary,
    this.onWindDownTap,
    this.onUnreadTap,
    this.onSpeakTap,
  });

  final SukoonEveningSummary summary;
  final VoidCallback? onWindDownTap;
  final VoidCallback? onUnreadTap;

  /// Optional "اسمع الملخص" action; wire it to your TTS with
  /// [SukoonEveningSummary.spokenTextArabic].
  final VoidCallback? onSpeakTap;

  @override
  Widget build(BuildContext context) {
    final double? ratio = summary.completionRatio;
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
                const Icon(Icons.nightlight_round, color: SukoonGlassColors.goldSoft, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        summary.greetingArabic,
                        style: const TextStyle(
                          color: _cream,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      Text(
                        'ملخص المساء · ${_arabicClock(summary.date)}',
                        style: const TextStyle(color: _creamMuted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                if (onSpeakTap != null)
                  IconButton(
                    onPressed: onSpeakTap,
                    icon: const Icon(Icons.volume_up_outlined, color: _cream, size: 20),
                    tooltip: 'اسمع الملخص',
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              summary.completionLineArabic,
              style: const TextStyle(color: _cream, fontSize: 14.5, height: 1.55),
            ),
            if (ratio != null) ...<Widget>[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 6,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  valueColor: const AlwaysStoppedAnimation<Color>(SukoonGlassColors.goldSoft),
                ),
              ),
            ],
            if (summary.doneToday.isNotEmpty) ...<Widget>[
              const SizedBox(height: 18),
              const _SectionTitle('اللي خلص النهاردة'),
              const SizedBox(height: 8),
              for (final SukoonEveningDoneItemV24 item in summary.doneToday) _DoneRow(item: item),
            ],
            if (summary.tomorrow.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              const _SectionTitle('بكرة على مهلك'),
              const SizedBox(height: 8),
              for (final SukoonTomorrowItemV24 item in summary.tomorrow) _TomorrowRow(item: item),
            ],
            if (summary.unread.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              const _SectionTitle('رسائل مستنية لبكرة'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final SukoonUnreadDigestV24 u in summary.unread)
                    _UnreadChip(digest: u, onTap: onUnreadTap),
                ],
              ),
            ],
            const SizedBox(height: 18),
            _WindDownTile(suggestion: summary.windDown, onTap: onWindDownTap),
          ],
        ),
      ),
    );
  }
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({required this.item});

  final SukoonEveningDoneItemV24 item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(item.kind.icon, color: SukoonGlassColors.sageSoft, size: 19),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.title,
                  style: const TextStyle(
                    color: _cream,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
                if (item.detail.isNotEmpty)
                  Text(item.detail, style: const TextStyle(color: _creamMuted, fontSize: 12.5, height: 1.4)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: SukoonGlassSeed(size: 6, color: SukoonGlassColors.goldSoft),
          ),
        ],
      ),
    );
  }
}

class _TomorrowRow extends StatelessWidget {
  const _TomorrowRow({required this.item});

  final SukoonTomorrowItemV24 item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          if (item.isFirstOfDay)
            const SukoonGlassSeed(size: 8, color: SukoonGlassColors.goldSoft)
          else
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: SukoonGlassColors.sageSoft.withValues(alpha: 0.7)),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.detail.isEmpty ? item.title : '${item.title} — ${item.detail}',
              style: const TextStyle(color: _cream, fontSize: 14),
            ),
          ),
          if (item.timeLabel.isNotEmpty)
            Text(item.timeLabel, style: const TextStyle(color: _creamMuted, fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _UnreadChip extends StatelessWidget {
  const _UnreadChip({required this.digest, this.onTap});

  final SukoonUnreadDigestV24 digest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.mark_email_unread_outlined, color: SukoonGlassColors.sageSoft, size: 16),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  digest.lineArabic,
                  style: const TextStyle(color: _cream, fontSize: 12.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WindDownTile extends StatelessWidget {
  const _WindDownTile({required this.suggestion, this.onTap});

  final SukoonWindDownSuggestionV24 suggestion;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = sukoonGlassPetalRadius(20, Directionality.of(context));
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: Colors.white.withValues(alpha: 0.13)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: SukoonGlassColors.gold.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(suggestion.kind.icon, color: SukoonGlassColors.goldSoft, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            suggestion.titleArabic,
                            style: const TextStyle(color: _cream, fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          '${suggestion.minutes} دقائق',
                          style: const TextStyle(
                            color: SukoonGlassColors.goldSoft,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      suggestion.detailArabic,
                      style: const TextStyle(color: _creamMuted, fontSize: 13, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Morning summary unlock-and-read
// ---------------------------------------------------------------------------

/// Lifecycle of an unlock-and-read session.
enum SukoonUnlockReadStateV24 {
  /// Waiting for the user to unlock; nothing is read aloud.
  locked,

  /// Authentication in progress (biometrics / PIN via the adapter).
  unlocking,

  /// Reading items sequentially.
  reading,

  /// Interrupted (call, pause tap, TTS error). [SukoonUnlockReadSession.resume]
  /// continues from the current item, never from the top.
  paused,

  /// Every item was read.
  done,
}

/// One item of the morning summary to be read aloud after unlock.
@immutable
class SukoonUnlockReadItemV24 {
  const SukoonUnlockReadItemV24({
    required this.id,
    required this.title,
    required this.spokenText,
    this.detail = '',
  });

  final String id;

  /// Short title shown in the island while this item is read.
  final String title;

  /// Full Arabic sentence handed to the TTS adapter.
  final String spokenText;

  final String detail;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'spokenText': spokenText,
    'detail': detail,
  };

  factory SukoonUnlockReadItemV24.fromJson(Map<String, Object?> json) {
    return SukoonUnlockReadItemV24(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      spokenText: json['spokenText'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
    );
  }
}

/// Platform services the app supplies: real authentication and real TTS.
/// Sukoon ships only the state machine and the island choreography.
abstract interface class SukoonUnlockReadAdapterV24 {
  /// Ask the OS to authenticate (biometrics / PIN). True = unlocked.
  Future<bool> authenticate();

  /// Speak one item; completes when the utterance finishes.
  /// Throwing pauses the session so it can resume this same item.
  Future<void> speak(SukoonUnlockReadItemV24 item);

  /// Stop any in-flight utterance (pause / cancel).
  Future<void> stopSpeaking();
}

/// Test/demo adapter: records what would have been spoken.
class SukoonMockUnlockReadAdapterV24 implements SukoonUnlockReadAdapterV24 {
  SukoonMockUnlockReadAdapterV24({
    this.authResult = true,
    this.failOnItemId,
    this.speakDelay = Duration.zero,
  });

  bool authResult;

  /// When set, [speak] throws once for this item id (then succeeds),
  /// to exercise pause-and-resume.
  String? failOnItemId;
  Duration speakDelay;

  final List<String> spokenItemIds = <String>[];
  int authenticateCalls = 0;
  int stopCalls = 0;
  bool _alreadyFailed = false;

  @override
  Future<bool> authenticate() async {
    authenticateCalls++;
    return authResult;
  }

  @override
  Future<void> speak(SukoonUnlockReadItemV24 item) async {
    if (speakDelay > Duration.zero) {
      await Future<void>.delayed(speakDelay);
    }
    if (item.id == failOnItemId && !_alreadyFailed) {
      _alreadyFailed = true;
      throw StateError('mock TTS failure');
    }
    spokenItemIds.add(item.id);
  }

  @override
  Future<void> stopSpeaking() async {
    stopCalls++;
  }
}

/// How wide the island stands at each step of the session.
enum SukoonUnlockIslandStepV24 { compact, peek, expanded, reading, done }

/// Island geometry for one step — the app animates between these.
@immutable
class SukoonUnlockIslandStepPlanV24 {
  const SukoonUnlockIslandStepPlanV24({
    required this.step,
    required this.widthFactor,
    required this.height,
    required this.labelArabic,
  });

  final SukoonUnlockIslandStepV24 step;

  /// Fraction of screen width the island should occupy (0–1).
  final double widthFactor;
  final double height;
  final String labelArabic;

  /// The full choreography, locked → done.
  static const List<SukoonUnlockIslandStepPlanV24> choreography = <SukoonUnlockIslandStepPlanV24>[
    SukoonUnlockIslandStepPlanV24(
      step: SukoonUnlockIslandStepV24.compact,
      widthFactor: 0.34,
      height: 36,
      labelArabic: 'مقفل',
    ),
    SukoonUnlockIslandStepPlanV24(
      step: SukoonUnlockIslandStepV24.peek,
      widthFactor: 0.52,
      height: 48,
      labelArabic: 'بيفتح…',
    ),
    SukoonUnlockIslandStepPlanV24(
      step: SukoonUnlockIslandStepV24.expanded,
      widthFactor: 0.78,
      height: 76,
      labelArabic: 'ملخص الصباح',
    ),
    SukoonUnlockIslandStepPlanV24(
      step: SukoonUnlockIslandStepV24.reading,
      widthFactor: 0.92,
      height: 104,
      labelArabic: 'بيقرأ لك',
    ),
    SukoonUnlockIslandStepPlanV24(
      step: SukoonUnlockIslandStepV24.done,
      widthFactor: 0.52,
      height: 48,
      labelArabic: 'خلصنا، صباحك هادئ',
    ),
  ];

  static SukoonUnlockIslandStepPlanV24 forState(SukoonUnlockReadStateV24 state) {
    final SukoonUnlockIslandStepV24 step = switch (state) {
      SukoonUnlockReadStateV24.locked => SukoonUnlockIslandStepV24.compact,
      SukoonUnlockReadStateV24.unlocking => SukoonUnlockIslandStepV24.peek,
      SukoonUnlockReadStateV24.reading => SukoonUnlockIslandStepV24.reading,
      SukoonUnlockReadStateV24.paused => SukoonUnlockIslandStepV24.expanded,
      SukoonUnlockReadStateV24.done => SukoonUnlockIslandStepV24.done,
    };
    return choreography.firstWhere((SukoonUnlockIslandStepPlanV24 p) => p.step == step);
  }
}

/// Reads the morning summary aloud, only after unlock, item by item.
///
/// State machine: locked → unlocking → reading → done, with paused
/// reachable from reading (pause tap, interruption, adapter error) and
/// [resume] returning to reading at the same item. A failed unlock
/// returns to locked and reads nothing. Listen via [ChangeNotifier]
/// to drive the island; [islandPlan] gives its current geometry.
class SukoonUnlockReadSession extends ChangeNotifier {
  SukoonUnlockReadSession({required this.items, required this.adapter, SukoonClockV24? clock})
    : _clock = clock ?? DateTime.now;

  final List<SukoonUnlockReadItemV24> items;
  final SukoonUnlockReadAdapterV24 adapter;
  final SukoonClockV24 _clock;

  SukoonUnlockReadStateV24 _state = SukoonUnlockReadStateV24.locked;
  int _currentIndex = 0;
  final Set<String> _completedIds = <String>{};
  String? _pauseReasonArabic;
  DateTime? _startedAt;
  int _generation = 0;
  bool _pauseRequested = false;

  SukoonUnlockReadStateV24 get state => _state;

  /// Index of the item being read (or next to read when paused).
  int get currentIndex => _currentIndex;

  SukoonUnlockReadItemV24? get currentItem => _currentIndex < items.length ? items[_currentIndex] : null;

  Set<String> get completedIds => Set<String>.unmodifiable(_completedIds);

  /// Why reading paused, in Arabic, for the island.
  String? get pauseReasonArabic => _pauseReasonArabic;

  DateTime? get startedAt => _startedAt;

  /// 0–1 share of items fully read.
  double get progress => items.isEmpty ? 1 : _completedIds.length / items.length;

  SukoonUnlockIslandStepPlanV24 get islandPlan => SukoonUnlockIslandStepPlanV24.forState(_state);

  /// Arabic status line for the island.
  String get statusArabic => switch (_state) {
    SukoonUnlockReadStateV24.locked => 'افتح القفل عشان تسمع ملخص الصباح',
    SukoonUnlockReadStateV24.unlocking => 'بيتحقق منك…',
    SukoonUnlockReadStateV24.reading => 'بيقرأ: ${currentItem?.title ?? ''}',
    SukoonUnlockReadStateV24.paused => _pauseReasonArabic ?? 'واقفين هنا، كمّل لما تحب',
    SukoonUnlockReadStateV24.done => 'خلصنا، صباحك هادئ',
  };

  void _setState(SukoonUnlockReadStateV24 next) {
    _state = next;
    notifyListeners();
  }

  /// Unlock, then read every remaining item sequentially.
  /// Returns false (staying locked) when authentication fails.
  Future<bool> unlockAndRead() async {
    if (_state == SukoonUnlockReadStateV24.reading || _state == SukoonUnlockReadStateV24.unlocking) {
      return false;
    }
    if (_state == SukoonUnlockReadStateV24.done) return true;
    if (_state == SukoonUnlockReadStateV24.paused) {
      await resume();
      return true;
    }
    _setState(SukoonUnlockReadStateV24.unlocking);
    final bool ok = await adapter.authenticate();
    if (!ok) {
      _pauseReasonArabic = 'القفل ما اتفتحش، جرّب تاني';
      _setState(SukoonUnlockReadStateV24.locked);
      return false;
    }
    _startedAt ??= _clock();
    await _readRemaining();
    return true;
  }

  /// Pause after the current utterance is stopped. The current item
  /// is *not* marked complete, so [resume] re-reads it from its start.
  Future<void> pause({String reasonArabic = 'وقفت القراءة مؤقتًا'}) async {
    if (_state != SukoonUnlockReadStateV24.reading) return;
    _pauseRequested = true;
    _pauseReasonArabic = reasonArabic;
    await adapter.stopSpeaking();
    _setState(SukoonUnlockReadStateV24.paused);
  }

  /// Continue from the current item after a pause/interruption.
  Future<void> resume() async {
    if (_state != SukoonUnlockReadStateV24.paused) return;
    _pauseReasonArabic = null;
    await _readRemaining();
  }

  /// Back to locked, forgetting progress (e.g. a new morning).
  void reset() {
    _generation++;
    _pauseRequested = false;
    _currentIndex = 0;
    _completedIds.clear();
    _pauseReasonArabic = null;
    _startedAt = null;
    _setState(SukoonUnlockReadStateV24.locked);
  }

  Future<void> _readRemaining() async {
    final int generation = ++_generation;
    _pauseRequested = false;
    _setState(SukoonUnlockReadStateV24.reading);
    while (_currentIndex < items.length) {
      if (generation != _generation) return; // reset() superseded us
      if (_pauseRequested) {
        _setState(SukoonUnlockReadStateV24.paused);
        return;
      }
      final SukoonUnlockReadItemV24 item = items[_currentIndex];
      notifyListeners();
      try {
        await adapter.speak(item);
      } catch (_) {
        if (generation != _generation) return;
        _pauseReasonArabic =
            'القراءة اتقطعت عند «${item.title}»، '
            'هنكمّل من نفس النقطة';
        _setState(SukoonUnlockReadStateV24.paused);
        return;
      }
      if (generation != _generation) return;
      if (_pauseRequested) {
        // Paused mid-utterance: do not mark complete; resume re-reads.
        _setState(SukoonUnlockReadStateV24.paused);
        return;
      }
      _completedIds.add(item.id);
      _currentIndex++;
      notifyListeners();
    }
    _setState(SukoonUnlockReadStateV24.done);
  }

  /// Snapshot for surviving process death mid-summary.
  Map<String, Object?> toJson() => <String, Object?>{
    'state': _state.name,
    'currentIndex': _currentIndex,
    'completedIds': _completedIds.toList(),
    'pauseReasonArabic': _pauseReasonArabic,
    'startedAt': _startedAt?.toIso8601String(),
  };

  /// Restore progress into a fresh session (same [items]/[adapter]).
  /// A session saved mid-reading restores as paused — it never starts
  /// speaking on its own after a restart.
  void restore(Map<String, Object?> json) {
    _generation++;
    _currentIndex = ((json['currentIndex'] as num?)?.toInt() ?? 0).clamp(0, items.length);
    _completedIds
      ..clear()
      ..addAll(((json['completedIds'] as List<Object?>?) ?? const <Object?>[]).whereType<String>());
    _pauseReasonArabic = json['pauseReasonArabic'] as String?;
    _startedAt = DateTime.tryParse(json['startedAt'] as String? ?? '');
    final String saved = json['state'] as String? ?? 'locked';
    _state = switch (saved) {
      'done' => SukoonUnlockReadStateV24.done,
      'reading' || 'paused' => SukoonUnlockReadStateV24.paused,
      _ => SukoonUnlockReadStateV24.locked,
    };
    notifyListeners();
  }
}

/// The black island while unlocking/reading: status, current item,
/// progress dots, and pause/resume. Self-contained; golden-safe.
class SukoonUnlockReadIslandV24 extends StatelessWidget {
  const SukoonUnlockReadIslandV24({super.key, required this.session, this.onUnlockTap});

  final SukoonUnlockReadSession session;
  final VoidCallback? onUnlockTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: session,
      builder: (BuildContext context, Widget? _) {
        final SukoonUnlockReadStateV24 state = session.state;
        final IconData icon = switch (state) {
          SukoonUnlockReadStateV24.locked => Icons.lock_outline,
          SukoonUnlockReadStateV24.unlocking => Icons.fingerprint,
          SukoonUnlockReadStateV24.reading => Icons.graphic_eq,
          SukoonUnlockReadStateV24.paused => Icons.pause_circle_outline,
          SukoonUnlockReadStateV24.done => Icons.wb_sunny_outlined,
        };
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
            decoration: BoxDecoration(
              color: SukoonGlassColors.island,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(icon, color: SukoonGlassColors.goldSoft, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        session.statusArabic,
                        style: const TextStyle(
                          color: _cream,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SukoonGlassSeed(size: 7, color: SukoonGlassColors.goldSoft),
                  ],
                ),
                if (session.items.isNotEmpty && state != SukoonUnlockReadStateV24.locked) ...<Widget>[
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < session.items.length; i++) ...<Widget>[
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              color: session.completedIds.contains(session.items[i].id)
                                  ? SukoonGlassColors.goldSoft
                                  : (i == session.currentIndex && state == SukoonUnlockReadStateV24.reading
                                        ? SukoonGlassColors.sageSoft
                                        : Colors.white.withValues(alpha: 0.18)),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ),
                        if (i < session.items.length - 1) const SizedBox(width: 5),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    if (state == SukoonUnlockReadStateV24.locked)
                      _IslandButton(
                        label: 'افتح واسمع الملخص',
                        icon: Icons.lock_open_outlined,
                        onTap: onUnlockTap ?? () => session.unlockAndRead(),
                      ),
                    if (state == SukoonUnlockReadStateV24.reading)
                      _IslandButton(label: 'إيقاف مؤقت', icon: Icons.pause, onTap: () => session.pause()),
                    if (state == SukoonUnlockReadStateV24.paused)
                      _IslandButton(
                        label: 'كمّل من هنا',
                        icon: Icons.play_arrow,
                        onTap: () => session.resume(),
                      ),
                    if (state == SukoonUnlockReadStateV24.done)
                      const Text(
                        'كل حاجة اتقالت، يومك يبدأ على رواقة',
                        style: TextStyle(color: _creamMuted, fontSize: 12.5),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IslandButton extends StatelessWidget {
  const _IslandButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, color: _cream, size: 16),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(color: _cream, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Island quick replies
// ---------------------------------------------------------------------------

/// Flavour of a suggested reply (for grouping/analytics).
enum SukoonQuickReplyKindV24 { thanks, agree, later, question, decline, custom }

/// One suggested reply shown in the island.
@immutable
class SukoonQuickReply {
  const SukoonQuickReply({required this.id, required this.text, this.kind = SukoonQuickReplyKindV24.custom});

  final String id;
  final String text;
  final SukoonQuickReplyKindV24 kind;

  /// Calm Arabic defaults, in a sensible starting order. The learner
  /// re-ranks them as the user picks.
  static const List<SukoonQuickReply> suggestedDefaults = <SukoonQuickReply>[
    SukoonQuickReply(id: 'thanks', text: 'شكرًا جدًا', kind: SukoonQuickReplyKindV24.thanks),
    SukoonQuickReply(id: 'ok', text: 'تمام، اتفقنا', kind: SukoonQuickReplyKindV24.agree),
    SukoonQuickReply(id: 'later', text: 'هرد عليك بعد شوية', kind: SukoonQuickReplyKindV24.later),
    SukoonQuickReply(id: 'onway', text: 'أنا في الطريق', kind: SukoonQuickReplyKindV24.agree),
    SukoonQuickReply(id: 'call', text: 'ممكن نتكلم مكالمة؟', kind: SukoonQuickReplyKindV24.question),
    SukoonQuickReply(id: 'sorry', text: 'آسف، مش هقدر النهاردة', kind: SukoonQuickReplyKindV24.decline),
    SukoonQuickReply(id: 'great', text: 'ممتاز، بالتوفيق', kind: SukoonQuickReplyKindV24.thanks),
    SukoonQuickReply(id: 'seen', text: 'وصلت، هراجعها وأرد', kind: SukoonQuickReplyKindV24.later),
  ];

  Map<String, Object?> toJson() => <String, Object?>{'id': id, 'text': text, 'kind': kind.name};

  factory SukoonQuickReply.fromJson(Map<String, Object?> json) {
    return SukoonQuickReply(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      kind: SukoonQuickReplyKindV24.values.firstWhere(
        (SukoonQuickReplyKindV24 k) => k.name == json['kind'],
        orElse: () => SukoonQuickReplyKindV24.custom,
      ),
    );
  }

  @override
  bool operator ==(Object other) => other is SukoonQuickReply && other.id == id && other.text == text;

  @override
  int get hashCode => Object.hash(id, text);
}

/// Learns which quick replies you actually pick and ranks them first.
///
/// Scores decay with a half-life (recent picks speak louder) and are
/// kept per [contextKey] (e.g. a contact or app id) plus globally, so
/// «أنا في الطريق» can lead for family while «تمام، اتفقنا» leads at
/// work. Deterministic given the injected clock; JSON-persisted.
class SukoonQuickReplyLearner {
  SukoonQuickReplyLearner({SukoonClockV24? clock, this.halfLifeDays = 30}) : _clock = clock ?? DateTime.now;

  final SukoonClockV24 _clock;
  final double halfLifeDays;

  /// contextKey ('' = global) → replyId → decayed score.
  final Map<String, Map<String, double>> _scores = <String, Map<String, double>>{};
  DateTime? _lastDecayAt;

  void _decayTo(DateTime at) {
    final DateTime? last = _lastDecayAt;
    _lastDecayAt = at;
    if (last == null || !at.isAfter(last)) return;
    final double days = at.difference(last).inMicroseconds / Duration.microsecondsPerDay;
    final double factor = math.pow(0.5, days / halfLifeDays).toDouble();
    for (final Map<String, double> byId in _scores.values) {
      byId.updateAll((String _, double v) => v * factor);
      byId.removeWhere((String _, double v) => v < 0.01);
    }
  }

  /// Record that [reply] was chosen (optionally in [contextKey]).
  /// Custom typed replies are learned too, keyed by their text.
  void recordChosen(SukoonQuickReply reply, {String contextKey = '', DateTime? at}) {
    final DateTime t = at ?? _clock();
    _decayTo(t);
    // Global evidence counts half; in-context evidence counts full
    // (and is doubled again in scoreFor), so a reply typed once for
    // this conversation outranks a global favourite here.
    final Map<String, double> global = _scores.putIfAbsent('', () => <String, double>{});
    global[reply.id] = (global[reply.id] ?? 0) + 0.5;
    if (contextKey.isNotEmpty) {
      final Map<String, double> byId = _scores.putIfAbsent(contextKey, () => <String, double>{});
      byId[reply.id] = (byId[reply.id] ?? 0) + 1;
    }
  }

  /// Convenience for a custom typed reply.
  void recordCustomChosen(String text, {String contextKey = '', DateTime? at}) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return;
    recordChosen(
      SukoonQuickReply(id: 'custom:$trimmed', text: trimmed),
      contextKey: contextKey,
      at: at,
    );
  }

  /// Current score: context evidence counts double, global once.
  double scoreFor(SukoonQuickReply reply, {String contextKey = '', DateTime? at}) {
    _decayTo(at ?? _clock());
    final double global = _scores['']?[reply.id] ?? 0;
    final double contextual = contextKey.isEmpty ? 0 : (_scores[contextKey]?[reply.id] ?? 0);
    return global + 2 * contextual;
  }

  /// [replies] re-ordered best-first. Ties keep the input order
  /// (stable), so a fresh learner returns the defaults untouched.
  /// Frequently chosen custom replies are merged in when
  /// [includeLearnedCustom] is true.
  List<SukoonQuickReply> rank(
    List<SukoonQuickReply> replies, {
    String contextKey = '',
    bool includeLearnedCustom = true,
    DateTime? at,
  }) {
    final DateTime t = at ?? _clock();
    final List<SukoonQuickReply> pool = List<SukoonQuickReply>.of(replies);
    if (includeLearnedCustom) {
      final Set<String> known = pool.map((SukoonQuickReply r) => r.id).toSet();
      final Set<String> customIds = <String>{
        ...?_scores['']?.keys,
        if (contextKey.isNotEmpty) ...?_scores[contextKey]?.keys,
      }.where((String id) => id.startsWith('custom:') && !known.contains(id)).toSet();
      for (final String id in customIds) {
        pool.add(SukoonQuickReply(id: id, text: id.substring(7)));
      }
    }
    final List<(int, SukoonQuickReply, double)> scored = <(int, SukoonQuickReply, double)>[
      for (int i = 0; i < pool.length; i++) (i, pool[i], scoreFor(pool[i], contextKey: contextKey, at: t)),
    ];
    scored.sort(((int, SukoonQuickReply, double) a, (int, SukoonQuickReply, double) b) {
      final int byScore = b.$3.compareTo(a.$3);
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
    return scored.map(((int, SukoonQuickReply, double) e) => e.$2).toList();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 24,
    'halfLifeDays': halfLifeDays,
    'lastDecayAt': _lastDecayAt?.toIso8601String(),
    'scores': _scores,
  };

  factory SukoonQuickReplyLearner.fromJson(Map<String, Object?> json, {SukoonClockV24? clock}) {
    final SukoonQuickReplyLearner learner = SukoonQuickReplyLearner(
      clock: clock,
      halfLifeDays: (json['halfLifeDays'] as num?)?.toDouble() ?? 30,
    );
    learner._lastDecayAt = DateTime.tryParse(json['lastDecayAt'] as String? ?? '');
    final Map<String, Object?> scores =
        (json['scores'] as Map<Object?, Object?>?)?.cast<String, Object?>() ?? const <String, Object?>{};
    scores.forEach((String context, Object? byId) {
      if (byId is Map<Object?, Object?>) {
        learner._scores[context] = byId.map(
          (Object? id, Object? v) => MapEntry<String, double>('$id', (v as num).toDouble()),
        );
      }
    });
    return learner;
  }

  String encode() => jsonEncode(toJson());

  factory SukoonQuickReplyLearner.decode(String source, {SukoonClockV24? clock}) {
    final Object? decoded = jsonDecode(source);
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('SukoonQuickReplyLearner: not a JSON map');
    }
    return SukoonQuickReplyLearner.fromJson(decoded.cast<String, Object?>(), clock: clock);
  }
}

/// Quick replies inside the black island: suggested chips (ranked by
/// [learner] when supplied), a custom-input field, and a send button.
/// Sending calls [onSend] with the final text and teaches the learner.
class SukoonIslandQuickReplyBar extends StatefulWidget {
  const SukoonIslandQuickReplyBar({
    super.key,
    required this.onSend,
    this.replies = SukoonQuickReply.suggestedDefaults,
    this.learner,
    this.contextKey = '',
    this.senderLabelArabic = '',
    this.incomingPreview = '',
    this.hintArabic = 'اكتب ردك…',
    this.maxVisible = 4,
  });

  /// Called with the chosen/typed reply text. Your app sends it.
  final ValueChanged<String> onSend;

  final List<SukoonQuickReply> replies;

  /// When supplied, chips are ranked by it and picks are recorded.
  final SukoonQuickReplyLearner? learner;

  /// Conversation context for ranking/learning (contact or app id).
  final String contextKey;

  /// e.g. `أحمد` — shown as «رد سريع على أحمد».
  final String senderLabelArabic;

  /// The incoming message being answered, shown muted above the chips.
  final String incomingPreview;

  final String hintArabic;

  /// Chips shown before the «المزيد» expander.
  final int maxVisible;

  @override
  State<SukoonIslandQuickReplyBar> createState() => _SukoonIslandQuickReplyBarState();
}

class _SukoonIslandQuickReplyBarState extends State<SukoonIslandQuickReplyBar> {
  final TextEditingController _controller = TextEditingController();
  bool _expanded = false;
  String? _justSent;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<SukoonQuickReply> get _ranked =>
      widget.learner?.rank(widget.replies, contextKey: widget.contextKey) ?? widget.replies;

  void _sendReply(SukoonQuickReply reply) {
    widget.learner?.recordChosen(reply, contextKey: widget.contextKey);
    setState(() => _justSent = reply.text);
    widget.onSend(reply.text);
  }

  void _sendCustom() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.learner?.recordCustomChosen(text, contextKey: widget.contextKey);
    _controller.clear();
    setState(() => _justSent = text);
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final List<SukoonQuickReply> ranked = _ranked;
    final List<SukoonQuickReply> visible = _expanded ? ranked : ranked.take(widget.maxVisible).toList();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Icon(Icons.reply_outlined, color: SukoonGlassColors.goldSoft, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.senderLabelArabic.isEmpty ? 'رد سريع' : 'رد سريع على ${widget.senderLabelArabic}',
                    style: const TextStyle(color: _cream, fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                const SukoonGlassSeed(size: 7, color: SukoonGlassColors.goldSoft),
              ],
            ),
            if (widget.incomingPreview.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                widget.incomingPreview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _creamMuted, fontSize: 12.5, height: 1.45),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonQuickReply reply in visible)
                  _ReplyChip(reply: reply, selected: _justSent == reply.text, onTap: () => _sendReply(reply)),
                if (!_expanded && ranked.length > widget.maxVisible)
                  _ReplyChip(
                    reply: const SukoonQuickReply(id: '__more', text: 'المزيد'),
                    selected: false,
                    muted: true,
                    onTap: () => setState(() => _expanded = true),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendCustom(),
                    style: const TextStyle(color: _cream, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: widget.hintArabic,
                      hintStyle: const TextStyle(color: _creamMuted, fontSize: 13.5),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(99),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(99),
                        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(99),
                        borderSide: const BorderSide(color: SukoonGlassColors.goldSoft, width: 1.1),
                      ),
                    ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: SukoonGlassColors.gold,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: _sendCustom,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(Icons.send, color: Color(0xFF141A14), size: 19),
                    ),
                  ),
                ),
              ],
            ),
            if (_justSent != null) ...<Widget>[
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  const Icon(Icons.check_circle_outline, color: SukoonGlassColors.sageSoft, size: 15),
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

class _ReplyChip extends StatelessWidget {
  const _ReplyChip({required this.reply, required this.selected, required this.onTap, this.muted = false});

  final SukoonQuickReply reply;
  final bool selected;
  final bool muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? SukoonGlassColors.gold.withValues(alpha: 0.30)
          : Colors.white.withValues(alpha: muted ? 0.04 : 0.09),
      borderRadius: BorderRadius.circular(99),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? SukoonGlassColors.goldSoft : Colors.white.withValues(alpha: 0.14),
            ),
          ),
          child: Text(
            reply.text,
            style: TextStyle(
              color: muted ? _creamMuted : _cream,
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
