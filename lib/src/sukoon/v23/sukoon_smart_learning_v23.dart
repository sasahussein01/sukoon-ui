// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v23 (part A) — smart learning notifications + morning summary.
///
/// Two calm, self-contained systems, Arabic RTL first, frosted glass,
/// black island accents, petal corners, one gold seed, **no glow**:
///
///  * [SukoonNotificationLearner] — learns from what the user actually
///    does with notifications (open / dismiss / snooze), per app, per
///    channel and per hour of day, with exponential decay so last
///    month's habits fade and this week's habits speak louder. From
///    that evidence it *suggests* channel rules — mute at night,
///    bundle low priority, promote the important, quiet hours — each
///    with an Arabic explanation and a confidence score. Nothing is
///    applied silently: the user applies or undoes every rule, and
///    the whole learner round-trips through JSON for persistence.
///  * [SukoonMorningSummary] + [SukoonMorningSummaryCard] — the calm
///    start of the day: weather, calendar, tasks, messages and a
///    music suggestion in one glass card, with a spoken version via
///    [SukoonVoiceSummaryAdapter] (the app supplies its real TTS;
///    a mock is included) and a gradual island wake-up via
///    [SukoonMorningScheduler] + [SukoonIslandScheduleAdapter]
///    (the app supplies its real island / alarm plumbing).
///
/// This file posts nothing, fetches nothing and speaks nothing by
/// itself: your app feeds events in and wires the adapters to real
/// platform services. Imports are deliberately self-contained
/// (`flutter/material` + `dart:convert` / `dart:math` only).
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v22 palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _island = Color(0xFF0B0F0C);
const Color _ivory = Color(0xFFF4F1E6);
const Color _inkDark = Color(0xFF15231A);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.4}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

/// Sukoon petal corners: three generous corners, one small seed corner.
BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

double _clamp01(double v) => v.clamp(0.0, 1.0).toDouble();

/// Frosted matte glass panel: layered translucent tint, a soft top
/// light, hairline edge and petal corners. No glow, no shadow bloom.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.dark = true,
    this.radius = 28,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final bool dark;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: dark
              ? const <Color>[Color(0xE6263328), Color(0xD9141D16)]
              : const <Color>[Color(0xF2FDFBF4), Color(0xE6F1ECDC)],
        ),
        borderRadius: _petal(radius),
        border: Border.all(color: ink.withValues(alpha: 0.10)),
      ),
      child: child,
    );
  }
}

/// The single gold seed dot — Sukoon's signature mark.
class _SeedDot extends StatelessWidget {
  const _SeedDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: const BoxDecoration(color: _gold, shape: BoxShape.circle),
  );
}

/// Black island pill with the gold seed, used as a calm header chip.
class _IslandPill extends StatelessWidget {
  const _IslandPill({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _island,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _ivory.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _SeedDot(),
          const SizedBox(width: 8),
          if (icon != null) ...<Widget>[
            Icon(icon, size: 15, color: _ivory),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              softWrap: true,
              overflow: TextOverflow.ellipsis,
              style: _style(12.5, FontWeight.w600, _ivory),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// 1. Smart learning notifications
// ===========================================================================

/// What the user did with one notification.
enum SukoonNotificationAction {
  /// Tapped / opened it — a strong "this matters" signal.
  opened,

  /// Swiped it away unread — a strong "not now / not this" signal.
  dismissed,

  /// Snoozed it — "matters, but later": a mild positive signal.
  snoozed,
}

/// Importance of a notification, 0 (silent) … 3 (urgent), mirroring the
/// usual platform scale. Urgent (3) always breaks through applied rules.
typedef SukoonImportance = int;

/// One observed interaction with one notification.
///
/// Your app creates these from its real notification plugin callbacks
/// (tap, dismiss, snooze) and hands them to [SukoonNotificationLearner].
@immutable
class SukoonNotificationEvent {
  const SukoonNotificationEvent({
    required this.appId,
    required this.channelId,
    required this.action,
    required this.at,
    this.appName,
    this.channelName,
    this.importance = 1,
  });

  factory SukoonNotificationEvent.fromJson(Map<String, Object?> json) {
    return SukoonNotificationEvent(
      appId: json['appId']! as String,
      channelId: json['channelId']! as String,
      action: SukoonNotificationAction.values.byName(json['action']! as String),
      at: DateTime.parse(json['at']! as String),
      appName: json['appName'] as String?,
      channelName: json['channelName'] as String?,
      importance: (json['importance'] as num?)?.toInt() ?? 1,
    );
  }

  /// Stable app identifier, e.g. a package name.
  final String appId;

  /// Stable channel identifier inside the app.
  final String channelId;

  final SukoonNotificationAction action;

  /// When the interaction happened (local time drives hour learning).
  final DateTime at;

  /// Human app name for Arabic explanations, e.g. «واتساب».
  final String? appName;

  /// Human channel name, e.g. «العروض».
  final String? channelName;

  /// 0 silent … 3 urgent.
  final SukoonImportance importance;

  String get displayApp => appName ?? appId;
  String get displayChannel => channelName ?? channelId;

  /// Night window used across v23: 22:00 – 05:59.
  bool get isNight => at.hour >= 22 || at.hour < 6;

  Map<String, Object?> toJson() => <String, Object?>{
    'appId': appId,
    'channelId': channelId,
    'action': action.name,
    'at': at.toIso8601String(),
    if (appName != null) 'appName': appName,
    if (channelName != null) 'channelName': channelName,
    'importance': importance,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonNotificationEvent &&
      other.appId == appId &&
      other.channelId == channelId &&
      other.action == action &&
      other.at == at &&
      other.importance == importance;

  @override
  int get hashCode => Object.hash(appId, channelId, action, at, importance);
}

/// Decayed evidence summary for one app + channel pair.
@immutable
class SukoonChannelStats {
  const SukoonChannelStats({
    required this.appId,
    required this.channelId,
    required this.displayApp,
    required this.displayChannel,
    required this.rawOpens,
    required this.rawDismisses,
    required this.rawSnoozes,
    required this.weightedOpens,
    required this.weightedDismisses,
    required this.weightedSnoozes,
    required this.nightRawTotal,
    required this.nightRawDismisses,
    required this.importantRawOpens,
    required this.score,
  });

  final String appId;
  final String channelId;
  final String displayApp;
  final String displayChannel;

  final int rawOpens;
  final int rawDismisses;
  final int rawSnoozes;

  /// Counts after exponential decay — recent behaviour weighs more.
  final double weightedOpens;
  final double weightedDismisses;
  final double weightedSnoozes;

  /// Interactions that happened inside the night window (22:00–05:59).
  final int nightRawTotal;
  final int nightRawDismisses;

  /// Opens of importance ≥ 2 notifications — "promote me" evidence.
  final int importantRawOpens;

  /// 0…1 engagement score. 0.5 is neutral / not enough evidence;
  /// higher means the user welcomes this channel, lower means they
  /// mostly push it away.
  final double score;

  int get rawTotal => rawOpens + rawDismisses + rawSnoozes;
  double get weightedTotal =>
      weightedOpens + weightedDismisses + weightedSnoozes;

  double get openRate => rawTotal == 0 ? 0 : rawOpens / rawTotal;
  double get dismissRate => rawTotal == 0 ? 0 : rawDismisses / rawTotal;
  double get nightDismissRate =>
      nightRawTotal == 0 ? 0 : nightRawDismisses / nightRawTotal;

  /// Arabic one-liner for insight surfaces, e.g.
  /// «تفتح ٨ من كل ١٠ إشعارات من هذه القناة».
  String get summaryAr {
    if (rawTotal == 0) return 'لا توجد بيانات بعد عن هذه القناة';
    final int perTen = (openRate * 10).round();
    return 'تفتح $perTen من كل ١٠ إشعارات من «$displayChannel» '
        'في $displayApp';
  }
}

/// The kinds of rule the learner can suggest. Suggestions are never
/// applied silently — the user confirms each one.
enum SukoonSuggestedRuleKind {
  /// Silence this channel inside the night window.
  muteAtNight,

  /// Fold this channel's low-importance items into a periodic bundle.
  bundleLowPriority,

  /// Surface this channel's important items prominently (island first).
  promoteImportant,

  /// Global quiet hours across channels the user ignores at night.
  quietHours,
}

/// Lifecycle of a suggested rule.
enum SukoonRuleState { suggested, applied, undone }

/// One suggested (or applied) channel rule, with its Arabic reasoning.
@immutable
class SukoonSuggestedRule {
  const SukoonSuggestedRule({
    required this.id,
    required this.kind,
    required this.titleAr,
    required this.explanationAr,
    required this.confidence,
    this.appId,
    this.channelId,
    this.displayApp,
    this.displayChannel,
    this.startHour,
    this.endHour,
    this.bundleWindowMinutes,
    this.evidenceTotal = 0,
    this.evidenceDismisses = 0,
    this.evidenceOpens = 0,
    this.state = SukoonRuleState.suggested,
    this.createdAt,
  });

  factory SukoonSuggestedRule.fromJson(Map<String, Object?> json) {
    return SukoonSuggestedRule(
      id: json['id']! as String,
      kind: SukoonSuggestedRuleKind.values.byName(json['kind']! as String),
      titleAr: json['titleAr']! as String,
      explanationAr: json['explanationAr']! as String,
      confidence: (json['confidence']! as num).toDouble(),
      appId: json['appId'] as String?,
      channelId: json['channelId'] as String?,
      displayApp: json['displayApp'] as String?,
      displayChannel: json['displayChannel'] as String?,
      startHour: (json['startHour'] as num?)?.toInt(),
      endHour: (json['endHour'] as num?)?.toInt(),
      bundleWindowMinutes: (json['bundleWindowMinutes'] as num?)?.toInt(),
      evidenceTotal: (json['evidenceTotal'] as num?)?.toInt() ?? 0,
      evidenceDismisses: (json['evidenceDismisses'] as num?)?.toInt() ?? 0,
      evidenceOpens: (json['evidenceOpens'] as num?)?.toInt() ?? 0,
      state: SukoonRuleState.values.byName(
        (json['state'] as String?) ?? 'suggested',
      ),
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt']! as String),
    );
  }

  /// Deterministic id: re-suggesting the same rule yields the same id,
  /// so apply/undo state survives re-computation and persistence.
  final String id;
  final SukoonSuggestedRuleKind kind;

  /// Short Arabic title, e.g. «كتم «العروض» ليلًا».
  final String titleAr;

  /// Arabic explanation grounded in the observed evidence.
  final String explanationAr;

  /// 0…1 — how strongly the evidence supports this rule.
  final double confidence;

  /// Null for global rules ([SukoonSuggestedRuleKind.quietHours]).
  final String? appId;
  final String? channelId;
  final String? displayApp;
  final String? displayChannel;

  /// Window for night / quiet rules (hours, may wrap past midnight).
  final int? startHour;
  final int? endHour;

  /// Digest cadence for bundle rules.
  final int? bundleWindowMinutes;

  /// Raw evidence behind the suggestion.
  final int evidenceTotal;
  final int evidenceDismisses;
  final int evidenceOpens;

  final SukoonRuleState state;
  final DateTime? createdAt;

  bool get isApplied => state == SukoonRuleState.applied;

  /// Confidence as an Arabic percentage label, e.g. «ثقة ٨٦٪».
  String get confidenceLabelAr => 'ثقة ${(confidence * 100).round()}٪';

  bool coversHour(int hour) {
    final int? start = startHour;
    final int? end = endHour;
    if (start == null || end == null) return true;
    if (start == end) return true;
    if (start < end) return hour >= start && hour < end;
    return hour >= start || hour < end; // wraps past midnight
  }

  SukoonSuggestedRule copyWith({SukoonRuleState? state}) {
    return SukoonSuggestedRule(
      id: id,
      kind: kind,
      titleAr: titleAr,
      explanationAr: explanationAr,
      confidence: confidence,
      appId: appId,
      channelId: channelId,
      displayApp: displayApp,
      displayChannel: displayChannel,
      startHour: startHour,
      endHour: endHour,
      bundleWindowMinutes: bundleWindowMinutes,
      evidenceTotal: evidenceTotal,
      evidenceDismisses: evidenceDismisses,
      evidenceOpens: evidenceOpens,
      state: state ?? this.state,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'kind': kind.name,
    'titleAr': titleAr,
    'explanationAr': explanationAr,
    'confidence': confidence,
    if (appId != null) 'appId': appId,
    if (channelId != null) 'channelId': channelId,
    if (displayApp != null) 'displayApp': displayApp,
    if (displayChannel != null) 'displayChannel': displayChannel,
    if (startHour != null) 'startHour': startHour,
    if (endHour != null) 'endHour': endHour,
    if (bundleWindowMinutes != null) 'bundleWindowMinutes': bundleWindowMinutes,
    'evidenceTotal': evidenceTotal,
    'evidenceDismisses': evidenceDismisses,
    'evidenceOpens': evidenceOpens,
    'state': state.name,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonSuggestedRule && other.id == id && other.state == state;

  @override
  int get hashCode => Object.hash(id, state);
}

/// What an applied-rule set decides for one incoming notification.
enum SukoonDeliveryDecision {
  /// Deliver normally.
  deliver,

  /// Deliver prominently — island first, above the fold.
  promote,

  /// Hold and fold into the next calm bundle / digest.
  bundle,

  /// Silence it (still visible in the shade, no sound or island).
  mute,
}

/// Persistence seam for the learner's JSON. The app supplies real
/// storage (file, preferences, database); a mock is included.
abstract interface class SukoonNotificationLearningStore {
  Future<void> save(String json);
  Future<String?> load();
}

/// In-memory [SukoonNotificationLearningStore] for demos and tests.
class SukoonInMemoryLearningStore implements SukoonNotificationLearningStore {
  String? _json;

  @override
  Future<void> save(String json) async => _json = json;

  @override
  Future<String?> load() async => _json;
}

/// Learns notification habits and suggests calm channel rules.
///
/// Feed it every open / dismiss / snooze via [record]. Evidence decays
/// exponentially with [halfLifeDays]: an interaction from one half-life
/// ago counts half as much as today's, so the learner follows the
/// user's current life instead of freezing old habits forever.
///
/// Scores are Bayesian-smoothed toward neutral (0.5), so a channel with
/// two opens does not outrank a channel with two hundred.
class SukoonNotificationLearner {
  SukoonNotificationLearner({
    this.halfLifeDays = 14,
    this.minSamplesForSuggestion = 6,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  factory SukoonNotificationLearner.fromJson(
    Map<String, Object?> json, {
    DateTime Function()? clock,
  }) {
    final SukoonNotificationLearner learner = SukoonNotificationLearner(
      halfLifeDays: (json['halfLifeDays'] as num?)?.toDouble() ?? 14,
      minSamplesForSuggestion:
          (json['minSamplesForSuggestion'] as num?)?.toInt() ?? 6,
      clock: clock,
    );
    final List<Object?> events =
        (json['events'] as List<Object?>?) ?? const <Object?>[];
    for (final Object? raw in events) {
      learner.record(
        SukoonNotificationEvent.fromJson(
          (raw! as Map<Object?, Object?>).cast<String, Object?>(),
        ),
      );
    }
    final List<Object?> rules =
        (json['rules'] as List<Object?>?) ?? const <Object?>[];
    for (final Object? raw in rules) {
      final SukoonSuggestedRule rule = SukoonSuggestedRule.fromJson(
        (raw! as Map<Object?, Object?>).cast<String, Object?>(),
      );
      learner._rules[rule.id] = rule;
    }
    return learner;
  }

  /// Decode a learner previously produced by [encode].
  factory SukoonNotificationLearner.decode(
    String source, {
    DateTime Function()? clock,
  }) {
    return SukoonNotificationLearner.fromJson(
      (jsonDecode(source) as Map<Object?, Object?>).cast<String, Object?>(),
      clock: clock,
    );
  }

  /// Days after which an interaction counts half as much.
  final double halfLifeDays;

  /// Minimum raw interactions before a rule may be suggested.
  final int minSamplesForSuggestion;

  final DateTime Function() _clock;
  final List<SukoonNotificationEvent> _events = <SukoonNotificationEvent>[];
  final Map<String, SukoonSuggestedRule> _rules =
      <String, SukoonSuggestedRule>{};

  List<SukoonNotificationEvent> get events =>
      List<SukoonNotificationEvent>.unmodifiable(_events);

  int get eventCount => _events.length;

  // --- recording -----------------------------------------------------------

  void record(SukoonNotificationEvent event) => _events.add(event);

  void recordOpen({
    required String appId,
    required String channelId,
    String? appName,
    String? channelName,
    SukoonImportance importance = 1,
    DateTime? at,
  }) => record(
    SukoonNotificationEvent(
      appId: appId,
      channelId: channelId,
      action: SukoonNotificationAction.opened,
      at: at ?? _clock(),
      appName: appName,
      channelName: channelName,
      importance: importance,
    ),
  );

  void recordDismiss({
    required String appId,
    required String channelId,
    String? appName,
    String? channelName,
    SukoonImportance importance = 1,
    DateTime? at,
  }) => record(
    SukoonNotificationEvent(
      appId: appId,
      channelId: channelId,
      action: SukoonNotificationAction.dismissed,
      at: at ?? _clock(),
      appName: appName,
      channelName: channelName,
      importance: importance,
    ),
  );

  void recordSnooze({
    required String appId,
    required String channelId,
    String? appName,
    String? channelName,
    SukoonImportance importance = 1,
    DateTime? at,
  }) => record(
    SukoonNotificationEvent(
      appId: appId,
      channelId: channelId,
      action: SukoonNotificationAction.snoozed,
      at: at ?? _clock(),
      appName: appName,
      channelName: channelName,
      importance: importance,
    ),
  );

  /// Drop evidence older than [maxAge] (default: six half-lives, where
  /// the remaining weight is under 2%). Returns how many were dropped.
  int prune({Duration? maxAge, DateTime? now}) {
    final DateTime ref = now ?? _clock();
    final Duration limit = maxAge ?? Duration(days: (halfLifeDays * 6).ceil());
    final int before = _events.length;
    _events.removeWhere((SukoonNotificationEvent e) {
      return ref.difference(e.at) > limit;
    });
    return before - _events.length;
  }

  // --- decay + scoring -----------------------------------------------------

  /// Exponential decay weight of an event observed at [at], relative
  /// to [now]. Future events (clock skew) count fully.
  double decayWeight(DateTime at, {DateTime? now}) {
    final DateTime ref = now ?? _clock();
    final double ageDays =
        ref.difference(at).inMicroseconds / Duration.microsecondsPerDay;
    if (ageDays <= 0) return 1;
    return math.pow(0.5, ageDays / halfLifeDays).toDouble();
  }

  /// Bayesian-smoothed engagement from decayed counts. Snoozes count
  /// as a mild positive (0.35); the prior is two neutral samples.
  static double _scoreFrom(double opens, double dismisses, double snoozes) {
    final double positive = opens + snoozes * 0.35;
    final double negative = dismisses + snoozes * 0.15;
    return _clamp01((positive + 1) / (positive + negative + 2));
  }

  bool _matches(
    SukoonNotificationEvent e, {
    String? appId,
    String? channelId,
    int? hour,
  }) {
    if (appId != null && e.appId != appId) return false;
    if (channelId != null && e.channelId != channelId) return false;
    if (hour != null && e.at.hour != hour) return false;
    return true;
  }

  double _scoreWhere({
    String? appId,
    String? channelId,
    int? hour,
    DateTime? now,
  }) {
    double opens = 0, dismisses = 0, snoozes = 0;
    for (final SukoonNotificationEvent e in _events) {
      if (!_matches(e, appId: appId, channelId: channelId, hour: hour)) {
        continue;
      }
      final double w = decayWeight(e.at, now: now);
      switch (e.action) {
        case SukoonNotificationAction.opened:
          opens += w;
        case SukoonNotificationAction.dismissed:
          dismisses += w;
        case SukoonNotificationAction.snoozed:
          snoozes += w;
      }
    }
    return _scoreFrom(opens, dismisses, snoozes);
  }

  /// 0…1 engagement score for one channel (0.5 = neutral / unknown).
  double channelScore(String appId, String channelId, {DateTime? now}) =>
      _scoreWhere(appId: appId, channelId: channelId, now: now);

  /// 0…1 engagement score across every channel of one app.
  double appScore(String appId, {DateTime? now}) =>
      _scoreWhere(appId: appId, now: now);

  /// 0…1 engagement at one hour of day (0–23), across everything.
  double hourScore(int hour, {DateTime? now}) =>
      _scoreWhere(hour: hour, now: now);

  /// 0…1 engagement for one channel at one hour of day.
  double channelHourScore(
    String appId,
    String channelId,
    int hour, {
    DateTime? now,
  }) => _scoreWhere(appId: appId, channelId: channelId, hour: hour, now: now);

  /// 24 hourly engagement scores (index = hour) for one channel, or
  /// globally when [appId]/[channelId] are omitted.
  List<double> hourlyProfile({
    String? appId,
    String? channelId,
    DateTime? now,
  }) {
    return List<double>.generate(
      24,
      (int h) =>
          _scoreWhere(appId: appId, channelId: channelId, hour: h, now: now),
    );
  }

  /// Full evidence snapshot for one channel.
  SukoonChannelStats statsFor(String appId, String channelId, {DateTime? now}) {
    int rawOpens = 0, rawDismisses = 0, rawSnoozes = 0;
    int nightTotal = 0, nightDismisses = 0, importantOpens = 0;
    double wOpens = 0, wDismisses = 0, wSnoozes = 0;
    String displayApp = appId, displayChannel = channelId;
    for (final SukoonNotificationEvent e in _events) {
      if (e.appId != appId || e.channelId != channelId) continue;
      displayApp = e.displayApp;
      displayChannel = e.displayChannel;
      final double w = decayWeight(e.at, now: now);
      switch (e.action) {
        case SukoonNotificationAction.opened:
          rawOpens++;
          wOpens += w;
          if (e.importance >= 2) importantOpens++;
        case SukoonNotificationAction.dismissed:
          rawDismisses++;
          wDismisses += w;
        case SukoonNotificationAction.snoozed:
          rawSnoozes++;
          wSnoozes += w;
      }
      if (e.isNight) {
        nightTotal++;
        if (e.action == SukoonNotificationAction.dismissed) nightDismisses++;
      }
    }
    return SukoonChannelStats(
      appId: appId,
      channelId: channelId,
      displayApp: displayApp,
      displayChannel: displayChannel,
      rawOpens: rawOpens,
      rawDismisses: rawDismisses,
      rawSnoozes: rawSnoozes,
      weightedOpens: wOpens,
      weightedDismisses: wDismisses,
      weightedSnoozes: wSnoozes,
      nightRawTotal: nightTotal,
      nightRawDismisses: nightDismisses,
      importantRawOpens: importantOpens,
      score: _scoreFrom(wOpens, wDismisses, wSnoozes),
    );
  }

  /// Stats for every known channel, most welcomed first.
  List<SukoonChannelStats> allChannelStats({DateTime? now}) {
    final Set<String> seen = <String>{};
    final List<SukoonChannelStats> out = <SukoonChannelStats>[];
    for (final SukoonNotificationEvent e in _events) {
      if (seen.add('${e.appId}\u0000${e.channelId}')) {
        out.add(statsFor(e.appId, e.channelId, now: now));
      }
    }
    out.sort(
      (SukoonChannelStats a, SukoonChannelStats b) =>
          b.score.compareTo(a.score),
    );
    return out;
  }

  // --- rule suggestion -----------------------------------------------------

  /// Confidence grows with both effect size and sample size: a perfect
  /// rate on 6 samples is a hint, on 60 it is a near-certainty.
  double _confidence(double rate, int samples) {
    final double sampleFactor = 1 - math.exp(-samples / 18);
    return _clamp01(0.35 + 0.65 * rate * sampleFactor + 0.15 * sampleFactor);
  }

  /// Suggest rules from the current evidence, strongest first.
  ///
  /// Already-applied rules keep their applied state in the result;
  /// undone rules are suggested again only if [includeUndone] is true,
  /// so undoing is respected instead of nagging.
  List<SukoonSuggestedRule> suggestRules({
    DateTime? now,
    bool includeUndone = false,
  }) {
    final DateTime ref = now ?? _clock();
    final List<SukoonSuggestedRule> fresh = <SukoonSuggestedRule>[];

    for (final SukoonChannelStats s in allChannelStats(now: ref)) {
      // Mute at night: the user keeps pushing this channel away at night.
      if (s.nightRawTotal >= minSamplesForSuggestion &&
          s.nightDismissRate >= 0.6) {
        fresh.add(
          SukoonSuggestedRule(
            id: 'muteAtNight:${s.appId}:${s.channelId}:22-6',
            kind: SukoonSuggestedRuleKind.muteAtNight,
            appId: s.appId,
            channelId: s.channelId,
            displayApp: s.displayApp,
            displayChannel: s.displayChannel,
            startHour: 22,
            endHour: 6,
            titleAr: 'كتم «${s.displayChannel}» ليلًا',
            explanationAr:
                'تجاهلت ${s.nightRawDismisses} من ${s.nightRawTotal} '
                'إشعارات «${s.displayChannel}» في ${s.displayApp} بعد '
                'العاشرة مساءً. سنكتمها من ١٠ مساءً حتى ٦ صباحًا، '
                'وتبقى موجودة في الظل لتقرأها صباحًا.',
            confidence: _confidence(s.nightDismissRate, s.nightRawTotal),
            evidenceTotal: s.nightRawTotal,
            evidenceDismisses: s.nightRawDismisses,
            evidenceOpens: s.rawOpens,
            createdAt: ref,
          ),
        );
      }

      // Bundle low priority: mostly dismissed, rarely opened, and not
      // a channel whose important items the user actually reads.
      if (s.rawTotal >= minSamplesForSuggestion &&
          s.dismissRate >= 0.55 &&
          s.openRate <= 0.3 &&
          s.importantRawOpens <= 1) {
        fresh.add(
          SukoonSuggestedRule(
            id: 'bundleLowPriority:${s.appId}:${s.channelId}',
            kind: SukoonSuggestedRuleKind.bundleLowPriority,
            appId: s.appId,
            channelId: s.channelId,
            displayApp: s.displayApp,
            displayChannel: s.displayChannel,
            bundleWindowMinutes: 180,
            titleAr: 'تجميع «${s.displayChannel}» بهدوء',
            explanationAr:
                'فتحت ${s.rawOpens} فقط من ${s.rawTotal} إشعارات '
                '«${s.displayChannel}» في ${s.displayApp} وتجاهلت '
                '${s.rawDismisses}. سنجمعها في ملخص هادئ كل ٣ ساعات '
                'بدل أن تقاطعك واحدة واحدة.',
            confidence: _confidence(s.dismissRate, s.rawTotal),
            evidenceTotal: s.rawTotal,
            evidenceDismisses: s.rawDismisses,
            evidenceOpens: s.rawOpens,
            createdAt: ref,
          ),
        );
      }

      // Promote important: the user reliably opens this channel,
      // especially its important items.
      if (s.rawTotal >= minSamplesForSuggestion &&
          s.openRate >= 0.65 &&
          s.score >= 0.65) {
        fresh.add(
          SukoonSuggestedRule(
            id: 'promoteImportant:${s.appId}:${s.channelId}',
            kind: SukoonSuggestedRuleKind.promoteImportant,
            appId: s.appId,
            channelId: s.channelId,
            displayApp: s.displayApp,
            displayChannel: s.displayChannel,
            titleAr: 'إبراز المهم من «${s.displayChannel}»',
            explanationAr:
                'تفتح ${s.rawOpens} من ${s.rawTotal} إشعارات '
                '«${s.displayChannel}» في ${s.displayApp}'
                '${s.importantRawOpens > 0 ? '، منها ${s.importantRawOpens} مهمة' : ''}. '
                'سنبرز المهم منها في الجزيرة أولًا حتى لا يفوتك.',
            confidence: _confidence(s.openRate, s.rawTotal),
            evidenceTotal: s.rawTotal,
            evidenceDismisses: s.rawDismisses,
            evidenceOpens: s.rawOpens,
            createdAt: ref,
          ),
        );
      }
    }

    // Global quiet hours: across everything, night is for sleeping.
    int nightTotal = 0, nightDismisses = 0;
    for (final SukoonNotificationEvent e in _events) {
      if (!e.isNight) continue;
      nightTotal++;
      if (e.action == SukoonNotificationAction.dismissed) nightDismisses++;
    }
    if (nightTotal >= minSamplesForSuggestion * 2 &&
        nightTotal > 0 &&
        nightDismisses / nightTotal >= 0.6) {
      fresh.add(
        SukoonSuggestedRule(
          id: 'quietHours:global:23-7',
          kind: SukoonSuggestedRuleKind.quietHours,
          startHour: 23,
          endHour: 7,
          titleAr: 'ساعات هدوء من ١١ مساءً حتى ٧ صباحًا',
          explanationAr:
              'تجاهلت $nightDismisses من $nightTotal إشعارًا وصلك '
              'ليلًا من كل التطبيقات. سنهدّئ كل شيء من ١١ مساءً حتى '
              '٧ صباحًا، والعاجل فقط سيمر، وتصلك الخلاصة صباحًا.',
          confidence: _confidence(nightDismisses / nightTotal, nightTotal),
          evidenceTotal: nightTotal,
          evidenceDismisses: nightDismisses,
          createdAt: ref,
        ),
      );
    }

    // Merge with remembered state (applied / undone survive recompute).
    final List<SukoonSuggestedRule> out = <SukoonSuggestedRule>[];
    for (final SukoonSuggestedRule rule in fresh) {
      final SukoonSuggestedRule? remembered = _rules[rule.id];
      final SukoonSuggestedRule merged = remembered == null
          ? rule
          : rule.copyWith(state: remembered.state);
      _rules[rule.id] = merged;
      if (merged.state == SukoonRuleState.undone && !includeUndone) continue;
      out.add(merged);
    }
    out.sort(
      (SukoonSuggestedRule a, SukoonSuggestedRule b) =>
          b.confidence.compareTo(a.confidence),
    );
    return out;
  }

  // --- apply / undo --------------------------------------------------------

  /// Every rule the learner currently remembers, in any state.
  List<SukoonSuggestedRule> get knownRules =>
      List<SukoonSuggestedRule>.unmodifiable(_rules.values);

  List<SukoonSuggestedRule> get appliedRules => _rules.values
      .where((SukoonSuggestedRule r) => r.isApplied)
      .toList(growable: false);

  SukoonRuleState? ruleState(String ruleId) => _rules[ruleId]?.state;

  bool isRuleApplied(String ruleId) =>
      _rules[ruleId]?.state == SukoonRuleState.applied;

  /// Apply a suggested rule. Returns the applied copy.
  SukoonSuggestedRule applyRule(SukoonSuggestedRule rule) {
    final SukoonSuggestedRule applied = rule.copyWith(
      state: SukoonRuleState.applied,
    );
    _rules[rule.id] = applied;
    return applied;
  }

  /// Undo a rule by id. Returns the undone copy, or null if unknown.
  /// Undone rules stop being suggested (see [suggestRules]).
  SukoonSuggestedRule? undoRule(String ruleId) {
    final SukoonSuggestedRule? rule = _rules[ruleId];
    if (rule == null) return null;
    final SukoonSuggestedRule undone = rule.copyWith(
      state: SukoonRuleState.undone,
    );
    _rules[ruleId] = undone;
    return undone;
  }

  /// Forget an undone rule entirely, so it may be suggested afresh.
  void forgetRule(String ruleId) => _rules.remove(ruleId);

  /// Decide what applied rules do with one incoming notification.
  /// Urgent (importance 3) always delivers, promoted.
  SukoonDeliveryDecision decide({
    required String appId,
    required String channelId,
    required int hour,
    SukoonImportance importance = 1,
  }) {
    if (importance >= 3) return SukoonDeliveryDecision.promote;
    bool bundle = false;
    bool promote = false;
    for (final SukoonSuggestedRule rule in appliedRules) {
      final bool sameChannel =
          rule.appId == appId && rule.channelId == channelId;
      switch (rule.kind) {
        case SukoonSuggestedRuleKind.muteAtNight:
          if (sameChannel && rule.coversHour(hour)) {
            return SukoonDeliveryDecision.mute;
          }
        case SukoonSuggestedRuleKind.quietHours:
          if (rule.coversHour(hour) && importance < 2) {
            return SukoonDeliveryDecision.mute;
          }
        case SukoonSuggestedRuleKind.bundleLowPriority:
          if (sameChannel && importance <= 1) bundle = true;
        case SukoonSuggestedRuleKind.promoteImportant:
          if (sameChannel && importance >= 2) promote = true;
      }
    }
    if (promote) return SukoonDeliveryDecision.promote;
    if (bundle) return SukoonDeliveryDecision.bundle;
    return SukoonDeliveryDecision.deliver;
  }

  // --- persistence ---------------------------------------------------------

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 23,
    'halfLifeDays': halfLifeDays,
    'minSamplesForSuggestion': minSamplesForSuggestion,
    'events': _events
        .map((SukoonNotificationEvent e) => e.toJson())
        .toList(growable: false),
    'rules': _rules.values
        .map((SukoonSuggestedRule r) => r.toJson())
        .toList(growable: false),
  };

  /// JSON string form, ready for any storage the app prefers.
  String encode() => jsonEncode(toJson());

  Future<void> persistTo(SukoonNotificationLearningStore store) =>
      store.save(encode());

  static Future<SukoonNotificationLearner?> restoreFrom(
    SukoonNotificationLearningStore store, {
    DateTime Function()? clock,
  }) async {
    final String? json = await store.load();
    if (json == null || json.isEmpty) return null;
    return SukoonNotificationLearner.decode(json, clock: clock);
  }
}

// ===========================================================================
// 2. Morning summary — model
// ===========================================================================

/// The five calm sections a morning summary can carry.
enum SukoonSummarySectionKind { weather, calendar, tasks, messages, music }

@immutable
class SukoonWeatherSnapshot {
  const SukoonWeatherSnapshot({
    required this.cityAr,
    required this.conditionAr,
    required this.temperatureC,
    this.highC,
    this.lowC,
    this.rainChancePercent = 0,
  });

  factory SukoonWeatherSnapshot.fromJson(Map<String, Object?> json) {
    return SukoonWeatherSnapshot(
      cityAr: json['cityAr']! as String,
      conditionAr: json['conditionAr']! as String,
      temperatureC: (json['temperatureC']! as num).toDouble(),
      highC: (json['highC'] as num?)?.toDouble(),
      lowC: (json['lowC'] as num?)?.toDouble(),
      rainChancePercent: (json['rainChancePercent'] as num?)?.toInt() ?? 0,
    );
  }

  final String cityAr;
  final String conditionAr;
  final double temperatureC;
  final double? highC;
  final double? lowC;
  final int rainChancePercent;

  String get spokenAr =>
      'الجو في $cityAr $conditionAr، الحرارة ${temperatureC.round()} درجة'
      '${rainChancePercent >= 30 ? '، واحتمال المطر $rainChancePercent بالمئة' : ''}';

  Map<String, Object?> toJson() => <String, Object?>{
    'cityAr': cityAr,
    'conditionAr': conditionAr,
    'temperatureC': temperatureC,
    if (highC != null) 'highC': highC,
    if (lowC != null) 'lowC': lowC,
    'rainChancePercent': rainChancePercent,
  };
}

@immutable
class SukoonCalendarItem {
  const SukoonCalendarItem({
    required this.titleAr,
    required this.startsAt,
    this.locationAr,
  });

  factory SukoonCalendarItem.fromJson(Map<String, Object?> json) {
    return SukoonCalendarItem(
      titleAr: json['titleAr']! as String,
      startsAt: DateTime.parse(json['startsAt']! as String),
      locationAr: json['locationAr'] as String?,
    );
  }

  final String titleAr;
  final DateTime startsAt;
  final String? locationAr;

  Map<String, Object?> toJson() => <String, Object?>{
    'titleAr': titleAr,
    'startsAt': startsAt.toIso8601String(),
    if (locationAr != null) 'locationAr': locationAr,
  };
}

@immutable
class SukoonTaskItem {
  const SukoonTaskItem({
    required this.titleAr,
    this.dueAt,
    this.done = false,
    this.priority = 1,
  });

  factory SukoonTaskItem.fromJson(Map<String, Object?> json) {
    return SukoonTaskItem(
      titleAr: json['titleAr']! as String,
      dueAt: json['dueAt'] == null
          ? null
          : DateTime.parse(json['dueAt']! as String),
      done: (json['done'] as bool?) ?? false,
      priority: (json['priority'] as num?)?.toInt() ?? 1,
    );
  }

  final String titleAr;
  final DateTime? dueAt;
  final bool done;

  /// 0 low … 2 high.
  final int priority;

  Map<String, Object?> toJson() => <String, Object?>{
    'titleAr': titleAr,
    if (dueAt != null) 'dueAt': dueAt!.toIso8601String(),
    'done': done,
    'priority': priority,
  };
}

@immutable
class SukoonMessageDigest {
  const SukoonMessageDigest({
    required this.appNameAr,
    required this.senderAr,
    required this.previewAr,
    this.unreadCount = 1,
    this.important = false,
  });

  factory SukoonMessageDigest.fromJson(Map<String, Object?> json) {
    return SukoonMessageDigest(
      appNameAr: json['appNameAr']! as String,
      senderAr: json['senderAr']! as String,
      previewAr: json['previewAr']! as String,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 1,
      important: (json['important'] as bool?) ?? false,
    );
  }

  final String appNameAr;
  final String senderAr;
  final String previewAr;
  final int unreadCount;
  final bool important;

  Map<String, Object?> toJson() => <String, Object?>{
    'appNameAr': appNameAr,
    'senderAr': senderAr,
    'previewAr': previewAr,
    'unreadCount': unreadCount,
    'important': important,
  };
}

@immutable
class SukoonMusicSuggestion {
  const SukoonMusicSuggestion({
    required this.titleAr,
    required this.artistAr,
    this.moodAr,
    this.duration,
  });

  factory SukoonMusicSuggestion.fromJson(Map<String, Object?> json) {
    return SukoonMusicSuggestion(
      titleAr: json['titleAr']! as String,
      artistAr: json['artistAr']! as String,
      moodAr: json['moodAr'] as String?,
      duration: json['durationSeconds'] == null
          ? null
          : Duration(seconds: (json['durationSeconds']! as num).toInt()),
    );
  }

  final String titleAr;
  final String artistAr;
  final String? moodAr;
  final Duration? duration;

  Map<String, Object?> toJson() => <String, Object?>{
    'titleAr': titleAr,
    'artistAr': artistAr,
    if (moodAr != null) 'moodAr': moodAr,
    if (duration != null) 'durationSeconds': duration!.inSeconds,
  };
}

/// The assembled morning summary: weather, calendar, tasks, messages
/// and music — whatever the app can supply; empty sections simply
/// disappear from the card and from the spoken version.
@immutable
class SukoonMorningSummary {
  const SukoonMorningSummary({
    required this.date,
    this.userNameAr,
    this.weather,
    this.calendar = const <SukoonCalendarItem>[],
    this.tasks = const <SukoonTaskItem>[],
    this.messages = const <SukoonMessageDigest>[],
    this.music,
    this.heldNotifications = 0,
  });

  factory SukoonMorningSummary.fromJson(Map<String, Object?> json) {
    List<T> list<T>(String key, T Function(Map<String, Object?>) decode) {
      final List<Object?> raw =
          (json[key] as List<Object?>?) ?? const <Object?>[];
      return raw
          .map(
            (Object? e) =>
                decode((e! as Map<Object?, Object?>).cast<String, Object?>()),
          )
          .toList(growable: false);
    }

    return SukoonMorningSummary(
      date: DateTime.parse(json['date']! as String),
      userNameAr: json['userNameAr'] as String?,
      weather: json['weather'] == null
          ? null
          : SukoonWeatherSnapshot.fromJson(
              (json['weather']! as Map<Object?, Object?>)
                  .cast<String, Object?>(),
            ),
      calendar: list<SukoonCalendarItem>(
        'calendar',
        SukoonCalendarItem.fromJson,
      ),
      tasks: list<SukoonTaskItem>('tasks', SukoonTaskItem.fromJson),
      messages: list<SukoonMessageDigest>(
        'messages',
        SukoonMessageDigest.fromJson,
      ),
      music: json['music'] == null
          ? null
          : SukoonMusicSuggestion.fromJson(
              (json['music']! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
      heldNotifications: (json['heldNotifications'] as num?)?.toInt() ?? 0,
    );
  }

  /// Calm simulated data for showcases; real apps pass real sections.
  factory SukoonMorningSummary.demo({DateTime? date}) {
    final DateTime day = date ?? DateTime.now();
    DateTime at(int h, int m) => DateTime(day.year, day.month, day.day, h, m);
    return SukoonMorningSummary(
      date: day,
      weather: const SukoonWeatherSnapshot(
        cityAr: 'القاهرة',
        conditionAr: 'مشمس وهادئ',
        temperatureC: 24,
        highC: 28,
        lowC: 17,
      ),
      calendar: <SukoonCalendarItem>[
        SukoonCalendarItem(
          titleAr: 'اجتماع الفريق',
          startsAt: at(10, 0),
          locationAr: 'مكالمات الفيديو',
        ),
        SukoonCalendarItem(titleAr: 'طبيب الأسنان', startsAt: at(17, 30)),
      ],
      tasks: const <SukoonTaskItem>[
        SukoonTaskItem(titleAr: 'مراجعة تصميم الشاشة الرئيسية', priority: 2),
        SukoonTaskItem(titleAr: 'شراء قهوة', priority: 0),
      ],
      messages: const <SukoonMessageDigest>[
        SukoonMessageDigest(
          appNameAr: 'واتساب',
          senderAr: 'أمي',
          previewAr: 'صباح الخير، كلّمني لما تصحى',
          unreadCount: 2,
          important: true,
        ),
        SukoonMessageDigest(
          appNameAr: 'البريد',
          senderAr: 'فريق العمل',
          previewAr: 'ملخص اجتماع الأمس',
          unreadCount: 3,
        ),
      ],
      music: const SukoonMusicSuggestion(
        titleAr: 'قهوة الصباح',
        artistAr: 'قائمة سكون الهادئة',
        moodAr: 'هادئ ودافئ',
      ),
      heldNotifications: 12,
    );
  }

  final DateTime date;
  final String? userNameAr;
  final SukoonWeatherSnapshot? weather;
  final List<SukoonCalendarItem> calendar;
  final List<SukoonTaskItem> tasks;
  final List<SukoonMessageDigest> messages;
  final SukoonMusicSuggestion? music;

  /// How many notifications quiet hours held back overnight.
  final int heldNotifications;

  String get greetingAr =>
      userNameAr == null ? 'صباح الخير' : 'صباح الخير يا $userNameAr';

  List<SukoonTaskItem> get openTasks =>
      tasks.where((SukoonTaskItem t) => !t.done).toList(growable: false);

  /// Open tasks, most important first.
  List<SukoonTaskItem> get topTasks {
    final List<SukoonTaskItem> open = openTasks.toList()
      ..sort((SukoonTaskItem a, SukoonTaskItem b) {
        return b.priority.compareTo(a.priority);
      });
    return open;
  }

  int get totalUnread =>
      messages.fold(0, (int sum, SukoonMessageDigest m) => sum + m.unreadCount);

  SukoonCalendarItem? get nextEvent {
    if (calendar.isEmpty) return null;
    final List<SukoonCalendarItem> sorted = calendar.toList()
      ..sort(
        (SukoonCalendarItem a, SukoonCalendarItem b) =>
            a.startsAt.compareTo(b.startsAt),
      );
    return sorted.first;
  }

  /// Sections that actually have something to say, in display order.
  List<SukoonSummarySectionKind> get presentSections =>
      <SukoonSummarySectionKind>[
        if (weather != null) SukoonSummarySectionKind.weather,
        if (calendar.isNotEmpty) SukoonSummarySectionKind.calendar,
        if (openTasks.isNotEmpty) SukoonSummarySectionKind.tasks,
        if (messages.isNotEmpty) SukoonSummarySectionKind.messages,
        if (music != null) SukoonSummarySectionKind.music,
      ];

  /// One calm headline, e.g. «عندك اجتماعان و٥ رسائل، والجو مشمس».
  String get headlineAr {
    final List<String> parts = <String>[];
    if (calendar.isNotEmpty) {
      parts.add(
        calendar.length == 1
            ? 'موعد واحد اليوم'
            : '${calendar.length} مواعيد اليوم',
      );
    }
    if (openTasks.isNotEmpty) {
      parts.add(
        openTasks.length == 1 ? 'مهمة واحدة' : '${openTasks.length} مهام',
      );
    }
    if (totalUnread > 0) {
      parts.add(totalUnread == 1 ? 'رسالة واحدة' : '$totalUnread رسائل');
    }
    if (parts.isEmpty) return 'يوم هادئ، لا شيء ينتظرك';
    return 'عندك ${parts.join(' و')}';
  }

  static String _timeAr(DateTime t) {
    final int h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final String period = t.hour < 12 ? 'صباحًا' : 'مساءً';
    final String minute = t.minute.toString().padLeft(2, '0');
    return '$h12:$minute $period';
  }

  /// The full spoken version, ready to hand to a TTS adapter.
  String spokenTextAr() {
    final List<String> lines = <String>['$greetingAr. $headlineAr.'];
    if (weather != null) lines.add('${weather!.spokenAr}.');
    final SukoonCalendarItem? next = nextEvent;
    if (next != null) {
      lines.add(
        'أول موعد: ${next.titleAr} الساعة ${_timeAr(next.startsAt)}'
        '${next.locationAr == null ? '' : ' في ${next.locationAr}'}.',
      );
    }
    if (topTasks.isNotEmpty) {
      lines.add('أهم مهمة: ${topTasks.first.titleAr}.');
    }
    final List<SukoonMessageDigest> important = messages
        .where((SukoonMessageDigest m) => m.important)
        .toList(growable: false);
    for (final SukoonMessageDigest m in important) {
      lines.add('رسالة مهمة من ${m.senderAr} على ${m.appNameAr}.');
    }
    if (heldNotifications > 0) {
      lines.add(
        'هدّأنا $heldNotifications إشعارًا أثناء الليل، '
        'موجودة في الظل متى أردتها.',
      );
    }
    if (music != null) {
      lines.add(
        'واقتراحنا الموسيقي لصباحك: ${music!.titleAr} '
        'من ${music!.artistAr}. يومك سعيد.',
      );
    }
    return lines.join(' ');
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'date': date.toIso8601String(),
    if (userNameAr != null) 'userNameAr': userNameAr,
    if (weather != null) 'weather': weather!.toJson(),
    'calendar': calendar
        .map((SukoonCalendarItem c) => c.toJson())
        .toList(growable: false),
    'tasks': tasks
        .map((SukoonTaskItem t) => t.toJson())
        .toList(growable: false),
    'messages': messages
        .map((SukoonMessageDigest m) => m.toJson())
        .toList(growable: false),
    if (music != null) 'music': music!.toJson(),
    'heldNotifications': heldNotifications,
  };

  String encode() => jsonEncode(toJson());

  static SukoonMorningSummary decode(String source) {
    return SukoonMorningSummary.fromJson(
      (jsonDecode(source) as Map<Object?, Object?>).cast<String, Object?>(),
    );
  }
}

// ===========================================================================
// 3. Voice adapter — the app supplies real TTS, we supply the text
// ===========================================================================

/// Text-to-speech seam for the morning summary. Implement this with
/// your platform TTS (or use [SukoonCallbackVoiceSummaryAdapter]).
abstract interface class SukoonVoiceSummaryAdapter {
  Future<void> speak(String textAr, {String languageCode = 'ar-EG'});
  Future<void> stop();
  bool get isSpeaking;
}

/// Wraps app-supplied TTS callbacks into a [SukoonVoiceSummaryAdapter].
class SukoonCallbackVoiceSummaryAdapter implements SukoonVoiceSummaryAdapter {
  SukoonCallbackVoiceSummaryAdapter({
    required Future<void> Function(String textAr, String languageCode) onSpeak,
    Future<void> Function()? onStop,
  }) : _onSpeak = onSpeak,
       _onStop = onStop;

  final Future<void> Function(String textAr, String languageCode) _onSpeak;
  final Future<void> Function()? _onStop;
  bool _speaking = false;

  @override
  bool get isSpeaking => _speaking;

  @override
  Future<void> speak(String textAr, {String languageCode = 'ar-EG'}) async {
    _speaking = true;
    try {
      await _onSpeak(textAr, languageCode);
    } finally {
      _speaking = false;
    }
  }

  @override
  Future<void> stop() async {
    _speaking = false;
    await _onStop?.call();
  }
}

/// Mock voice adapter: records what would have been spoken.
/// For demos, previews and tests — it makes no sound.
class SukoonMockVoiceSummaryAdapter implements SukoonVoiceSummaryAdapter {
  SukoonMockVoiceSummaryAdapter({this.simulatedDelay = Duration.zero});

  final Duration simulatedDelay;
  final List<String> utterances = <String>[];
  int stopCount = 0;
  bool _speaking = false;

  @override
  bool get isSpeaking => _speaking;

  String? get lastUtterance => utterances.isEmpty ? null : utterances.last;

  @override
  Future<void> speak(String textAr, {String languageCode = 'ar-EG'}) async {
    _speaking = true;
    utterances.add(textAr);
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    _speaking = false;
  }

  @override
  Future<void> stop() async {
    _speaking = false;
    stopCount++;
  }
}

// ===========================================================================
// 4. Island scheduling — gradual wake-up expansion
// ===========================================================================

/// How far the black island has opened at one step of the morning.
enum SukoonIslandStage {
  /// Just the gold seed dot breathing in the island.
  seed,

  /// A small pill: greeting only.
  pill,

  /// Expanded: weather + first event at a glance.
  expanded,

  /// The full morning summary card.
  fullCard,
}

/// One step of a gradual island expansion plan.
@immutable
class SukoonIslandExpansionStep {
  const SukoonIslandExpansionStep({
    required this.stage,
    required this.offsetFromWake,
    required this.labelAr,
    this.widthFactor = 0.4,
    this.height = 36,
  });

  factory SukoonIslandExpansionStep.fromJson(Map<String, Object?> json) {
    return SukoonIslandExpansionStep(
      stage: SukoonIslandStage.values.byName(json['stage']! as String),
      offsetFromWake: Duration(
        seconds: (json['offsetSeconds']! as num).toInt(),
      ),
      labelAr: json['labelAr']! as String,
      widthFactor: (json['widthFactor'] as num?)?.toDouble() ?? 0.4,
      height: (json['height'] as num?)?.toDouble() ?? 36,
    );
  }

  final SukoonIslandStage stage;

  /// Negative = before the wake time (the gentle lead-in).
  final Duration offsetFromWake;
  final String labelAr;

  /// Island width as a fraction of screen width (0…1).
  final double widthFactor;

  /// Island height in logical pixels for this stage.
  final double height;

  DateTime at(DateTime wakeAt) => wakeAt.add(offsetFromWake);

  Map<String, Object?> toJson() => <String, Object?>{
    'stage': stage.name,
    'offsetSeconds': offsetFromWake.inSeconds,
    'labelAr': labelAr,
    'widthFactor': widthFactor,
    'height': height,
  };
}

/// A complete gradual-expansion plan for one morning.
@immutable
class SukoonIslandExpansionPlan {
  const SukoonIslandExpansionPlan({
    required this.id,
    required this.wakeAt,
    required this.steps,
  });

  factory SukoonIslandExpansionPlan.fromJson(Map<String, Object?> json) {
    final List<Object?> rawSteps =
        (json['steps'] as List<Object?>?) ?? const <Object?>[];
    return SukoonIslandExpansionPlan(
      id: json['id']! as String,
      wakeAt: DateTime.parse(json['wakeAt']! as String),
      steps: rawSteps
          .map(
            (Object? e) => SukoonIslandExpansionStep.fromJson(
              (e! as Map<Object?, Object?>).cast<String, Object?>(),
            ),
          )
          .toList(growable: false),
    );
  }

  final String id;
  final DateTime wakeAt;

  /// Steps in chronological order.
  final List<SukoonIslandExpansionStep> steps;

  DateTime get startsAt => steps.isEmpty ? wakeAt : steps.first.at(wakeAt);

  DateTime get endsAt => steps.isEmpty ? wakeAt : steps.last.at(wakeAt);

  /// The stage the island should show at [moment], or null before the
  /// plan begins. After the last step it stays on the full card.
  SukoonIslandExpansionStep? stepAt(DateTime moment) {
    SukoonIslandExpansionStep? current;
    for (final SukoonIslandExpansionStep step in steps) {
      if (!moment.isBefore(step.at(wakeAt))) current = step;
    }
    return current;
  }

  bool isCompleteAt(DateTime moment) =>
      steps.isNotEmpty && !moment.isBefore(endsAt);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'wakeAt': wakeAt.toIso8601String(),
    'steps': steps
        .map((SukoonIslandExpansionStep s) => s.toJson())
        .toList(growable: false),
  };

  String encode() => jsonEncode(toJson());
}

/// Island / alarm plumbing seam. The app implements this with its
/// real island surface, exact alarms or local notifications; Sukoon
/// only decides *what* should appear and *when*.
abstract interface class SukoonIslandScheduleAdapter {
  /// Register a whole expansion plan with the platform.
  Future<void> schedule(SukoonIslandExpansionPlan plan);

  /// Cancel a previously scheduled plan by id.
  Future<void> cancel(String planId);

  /// Show one stage right now (e.g. when a scheduled step fires).
  Future<void> showStage(
    SukoonIslandExpansionPlan plan,
    SukoonIslandExpansionStep step,
  );
}

/// Wraps app-supplied callbacks into a [SukoonIslandScheduleAdapter].
class SukoonCallbackIslandScheduleAdapter
    implements SukoonIslandScheduleAdapter {
  SukoonCallbackIslandScheduleAdapter({
    required Future<void> Function(SukoonIslandExpansionPlan plan) onSchedule,
    Future<void> Function(String planId)? onCancel,
    Future<void> Function(
      SukoonIslandExpansionPlan plan,
      SukoonIslandExpansionStep step,
    )?
    onShowStage,
  }) : _onSchedule = onSchedule,
       _onCancel = onCancel,
       _onShowStage = onShowStage;

  final Future<void> Function(SukoonIslandExpansionPlan plan) _onSchedule;
  final Future<void> Function(String planId)? _onCancel;
  final Future<void> Function(
    SukoonIslandExpansionPlan plan,
    SukoonIslandExpansionStep step,
  )?
  _onShowStage;

  @override
  Future<void> schedule(SukoonIslandExpansionPlan plan) => _onSchedule(plan);

  @override
  Future<void> cancel(String planId) async => _onCancel?.call(planId);

  @override
  Future<void> showStage(
    SukoonIslandExpansionPlan plan,
    SukoonIslandExpansionStep step,
  ) async => _onShowStage?.call(plan, step);
}

/// Mock island adapter: records plans and stages. For demos/tests.
class SukoonMockIslandScheduleAdapter implements SukoonIslandScheduleAdapter {
  final List<SukoonIslandExpansionPlan> scheduled =
      <SukoonIslandExpansionPlan>[];
  final List<String> cancelledIds = <String>[];
  final List<SukoonIslandStage> shownStages = <SukoonIslandStage>[];

  @override
  Future<void> schedule(SukoonIslandExpansionPlan plan) async {
    scheduled.removeWhere((SukoonIslandExpansionPlan p) => p.id == plan.id);
    scheduled.add(plan);
  }

  @override
  Future<void> cancel(String planId) async {
    cancelledIds.add(planId);
    scheduled.removeWhere((SukoonIslandExpansionPlan p) => p.id == planId);
  }

  @override
  Future<void> showStage(
    SukoonIslandExpansionPlan plan,
    SukoonIslandExpansionStep step,
  ) async {
    shownStages.add(step.stage);
  }
}

/// Builds gradual island wake-up plans around a chosen wake time.
///
/// The island does not slam open with the alarm: the gold seed appears
/// a few minutes early, grows into a greeting pill, expands with the
/// weather and first event at wake time, then settles into the full
/// summary card — calm by construction.
class SukoonMorningScheduler {
  SukoonMorningScheduler({
    required this.wakeHour,
    this.wakeMinute = 0,
    this.leadMinutes = 10,
    this.adapter,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    assert(wakeHour >= 0 && wakeHour <= 23, 'wakeHour must be 0–23');
    assert(wakeMinute >= 0 && wakeMinute <= 59, 'wakeMinute must be 0–59');
  }

  final int wakeHour;
  final int wakeMinute;

  /// Minutes before wake time when the seed first appears.
  final int leadMinutes;

  /// Optional platform adapter; without one, plans are still built
  /// and can be handed to any scheduler the app prefers.
  final SukoonIslandScheduleAdapter? adapter;

  final DateTime Function() _clock;

  String get wakeLabelAr {
    final int h12 = wakeHour % 12 == 0 ? 12 : wakeHour % 12;
    final String period = wakeHour < 12 ? 'صباحًا' : 'مساءً';
    return '$h12:${wakeMinute.toString().padLeft(2, '0')} $period';
  }

  /// The next wake moment strictly after [from] (default: now),
  /// counting the lead-in: if today's seed moment has already passed,
  /// the next plan is tomorrow's.
  DateTime nextWakeAfter([DateTime? from]) {
    final DateTime ref = from ?? _clock();
    DateTime wake = DateTime(
      ref.year,
      ref.month,
      ref.day,
      wakeHour,
      wakeMinute,
    );
    final DateTime seedAt = wake.subtract(Duration(minutes: leadMinutes));
    if (!ref.isBefore(seedAt)) {
      wake = wake.add(const Duration(days: 1));
    }
    return wake;
  }

  /// The gradual expansion steps, shared by every plan.
  List<SukoonIslandExpansionStep> buildSteps() {
    return <SukoonIslandExpansionStep>[
      SukoonIslandExpansionStep(
        stage: SukoonIslandStage.seed,
        offsetFromWake: Duration(minutes: -leadMinutes),
        labelAr: 'بذرة ذهبية تتنفس بهدوء',
        widthFactor: 0.16,
        height: 30,
      ),
      const SukoonIslandExpansionStep(
        stage: SukoonIslandStage.pill,
        offsetFromWake: Duration(minutes: -2),
        labelAr: 'صباح الخير',
        widthFactor: 0.42,
        height: 38,
      ),
      const SukoonIslandExpansionStep(
        stage: SukoonIslandStage.expanded,
        offsetFromWake: Duration.zero,
        labelAr: 'الجو وأول موعد',
        widthFactor: 0.78,
        height: 84,
      ),
      const SukoonIslandExpansionStep(
        stage: SukoonIslandStage.fullCard,
        offsetFromWake: Duration(minutes: 3),
        labelAr: 'خلاصة الصباح كاملة',
        widthFactor: 0.94,
        height: 320,
      ),
    ];
  }

  /// Build the plan for the morning of [day] (date part only).
  SukoonIslandExpansionPlan planFor(DateTime day) {
    final DateTime wake = DateTime(
      day.year,
      day.month,
      day.day,
      wakeHour,
      wakeMinute,
    );
    return SukoonIslandExpansionPlan(
      id: 'morning-${wake.year}-${wake.month}-${wake.day}',
      wakeAt: wake,
      steps: buildSteps(),
    );
  }

  /// Build and (if an adapter is wired) schedule the next morning.
  Future<SukoonIslandExpansionPlan> scheduleNext({DateTime? from}) async {
    final SukoonIslandExpansionPlan plan = planFor(nextWakeAfter(from));
    await adapter?.schedule(plan);
    return plan;
  }

  Future<void> cancel(SukoonIslandExpansionPlan plan) async {
    await adapter?.cancel(plan.id);
  }
}

// ===========================================================================
// 5. Widgets — calm frosted glass, Arabic RTL, no glow
// ===========================================================================

IconData _sectionIcon(SukoonSummarySectionKind kind) {
  switch (kind) {
    case SukoonSummarySectionKind.weather:
      return Icons.wb_sunny_outlined;
    case SukoonSummarySectionKind.calendar:
      return Icons.calendar_month_outlined;
    case SukoonSummarySectionKind.tasks:
      return Icons.check_circle_outline;
    case SukoonSummarySectionKind.messages:
      return Icons.chat_bubble_outline;
    case SukoonSummarySectionKind.music:
      return Icons.music_note_outlined;
  }
}

String _sectionTitleAr(SukoonSummarySectionKind kind) {
  switch (kind) {
    case SukoonSummarySectionKind.weather:
      return 'الجو';
    case SukoonSummarySectionKind.calendar:
      return 'مواعيدك';
    case SukoonSummarySectionKind.tasks:
      return 'مهامك';
    case SukoonSummarySectionKind.messages:
      return 'رسائلك';
    case SukoonSummarySectionKind.music:
      return 'موسيقى صباحك';
  }
}

/// The morning summary as one calm glass card: black island greeting
/// pill with the gold seed, headline, then weather / calendar /
/// tasks / messages / music rows. Wire [voiceAdapter] to let the
/// user hear the summary; without one the listen button is hidden
/// unless [onListen] is supplied.
class SukoonMorningSummaryCard extends StatefulWidget {
  const SukoonMorningSummaryCard({
    super.key,
    required this.summary,
    this.dark = true,
    this.voiceAdapter,
    this.onListen,
    this.onSectionTap,
    this.onMusicTap,
  });

  final SukoonMorningSummary summary;
  final bool dark;
  final SukoonVoiceSummaryAdapter? voiceAdapter;
  final VoidCallback? onListen;
  final ValueChanged<SukoonSummarySectionKind>? onSectionTap;
  final VoidCallback? onMusicTap;

  @override
  State<SukoonMorningSummaryCard> createState() =>
      _SukoonMorningSummaryCardState();
}

class _SukoonMorningSummaryCardState extends State<SukoonMorningSummaryCard> {
  bool _speaking = false;

  Future<void> _toggleListen() async {
    final SukoonVoiceSummaryAdapter? adapter = widget.voiceAdapter;
    if (adapter == null) {
      widget.onListen?.call();
      return;
    }
    if (_speaking) {
      await adapter.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    setState(() => _speaking = true);
    try {
      await adapter.speak(widget.summary.spokenTextAr());
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SukoonMorningSummary s = widget.summary;
    final Color ink = widget.dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.62);
    final bool canListen =
        widget.voiceAdapter != null || widget.onListen != null;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: widget.dark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                _IslandPill(
                  label: s.greetingAr,
                  icon: Icons.wb_twilight_outlined,
                ),
                const Spacer(),
                if (canListen)
                  IconButton(
                    tooltip: _speaking ? 'إيقاف' : 'اسمع الخلاصة',
                    onPressed: _toggleListen,
                    icon: Icon(
                      _speaking
                          ? Icons.stop_circle_outlined
                          : Icons.volume_up_outlined,
                      color: _gold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(s.headlineAr, style: _style(21, FontWeight.w700, ink)),
            if (s.heldNotifications > 0) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                'هدّأنا ${s.heldNotifications} إشعارًا أثناء الليل',
                style: _style(13, FontWeight.w500, muted),
              ),
            ],
            for (final SukoonSummarySectionKind kind in s.presentSections)
              _sectionRow(kind, ink, muted),
          ],
        ),
      ),
    );
  }

  Widget _sectionRow(SukoonSummarySectionKind kind, Color ink, Color muted) {
    final SukoonMorningSummary s = widget.summary;
    final String detail;
    switch (kind) {
      case SukoonSummarySectionKind.weather:
        final SukoonWeatherSnapshot w = s.weather!;
        detail =
            '${w.cityAr} · ${w.conditionAr} · ${w.temperatureC.round()}°'
            '${w.highC == null ? '' : '  (العظمى ${w.highC!.round()}°)'}';
      case SukoonSummarySectionKind.calendar:
        final SukoonCalendarItem next = s.nextEvent!;
        detail =
            '${next.titleAr} · ${SukoonMorningSummary._timeAr(next.startsAt)}'
            '${s.calendar.length > 1 ? ' · وبعده ${s.calendar.length - 1}' : ''}';
      case SukoonSummarySectionKind.tasks:
        detail =
            '${s.topTasks.first.titleAr}'
            '${s.openTasks.length > 1 ? ' · و${s.openTasks.length - 1} أخرى' : ''}';
      case SukoonSummarySectionKind.messages:
        final SukoonMessageDigest first = s.messages.firstWhere(
          (SukoonMessageDigest m) => m.important,
          orElse: () => s.messages.first,
        );
        detail =
            '${s.totalUnread} غير مقروءة · أهمها من ${first.senderAr} '
            'على ${first.appNameAr}';
      case SukoonSummarySectionKind.music:
        detail =
            '${s.music!.titleAr} · ${s.music!.artistAr}'
            '${s.music!.moodAr == null ? '' : ' · ${s.music!.moodAr}'}';
    }

    return GestureDetector(
      onTap: () {
        if (kind == SukoonSummarySectionKind.music) {
          widget.onMusicTap?.call();
        }
        widget.onSectionTap?.call(kind);
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: _deep.withValues(alpha: widget.dark ? 0.55 : 0.14),
                borderRadius: _petal(13),
                border: Border.all(color: ink.withValues(alpha: 0.08)),
              ),
              child: Icon(_sectionIcon(kind), size: 19, color: _gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _sectionTitleAr(kind),
                    style: _style(13, FontWeight.w700, ink),
                  ),
                  const SizedBox(height: 2),
                  Text(detail, style: _style(13.5, FontWeight.w500, muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One suggested rule as a calm glass card: Arabic title and
/// explanation, a quiet confidence bar, and apply / undo actions.
/// The parent owns the learner and rebuilds with the new state.
class SukoonSuggestedRuleCard extends StatelessWidget {
  const SukoonSuggestedRuleCard({
    super.key,
    required this.rule,
    this.dark = true,
    this.onApply,
    this.onUndo,
  });

  final SukoonSuggestedRule rule;
  final bool dark;
  final ValueChanged<SukoonSuggestedRule>? onApply;
  final ValueChanged<SukoonSuggestedRule>? onUndo;

  IconData get _icon {
    switch (rule.kind) {
      case SukoonSuggestedRuleKind.muteAtNight:
        return Icons.nightlight_outlined;
      case SukoonSuggestedRuleKind.bundleLowPriority:
        return Icons.layers_outlined;
      case SukoonSuggestedRuleKind.promoteImportant:
        return Icons.star_outline;
      case SukoonSuggestedRuleKind.quietHours:
        return Icons.bedtime_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.66);
    final bool applied = rule.isApplied;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        radius: 24,
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(_icon, size: 20, color: _gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    rule.titleAr,
                    style: _style(16, FontWeight.w700, ink),
                  ),
                ),
                if (applied) const _SeedDot(),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              rule.explanationAr,
              style: _style(13.5, FontWeight.w500, muted),
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Text(
                  rule.confidenceLabelAr,
                  style: _style(12, FontWeight.w600, muted),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: rule.confidence,
                      minHeight: 5,
                      backgroundColor: ink.withValues(alpha: 0.10),
                      valueColor: const AlwaysStoppedAnimation<Color>(_gold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: applied
                  ? OutlinedButton.icon(
                      onPressed: onUndo == null ? null : () => onUndo!(rule),
                      icon: const Icon(Icons.undo, size: 16),
                      label: const Text('تراجع عن القاعدة'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ink,
                        side: BorderSide(color: ink.withValues(alpha: 0.25)),
                        shape: RoundedRectangleBorder(borderRadius: _petal(16)),
                      ),
                    )
                  : FilledButton.icon(
                      onPressed: onApply == null ? null : () => onApply!(rule),
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('طبّق القاعدة'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _deep,
                        foregroundColor: _ivory,
                        shape: RoundedRectangleBorder(borderRadius: _petal(16)),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The assembled smart-learning surface: channel scores the learner
/// has formed, plus its suggested rules with apply / undo wired to
/// the learner itself. Rebuilds in place; [onChanged] lets the app
/// persist after every change.
class SukoonSmartLearningPanel extends StatefulWidget {
  const SukoonSmartLearningPanel({
    super.key,
    required this.learner,
    this.dark = true,
    this.onChanged,
  });

  final SukoonNotificationLearner learner;
  final bool dark;
  final VoidCallback? onChanged;

  @override
  State<SukoonSmartLearningPanel> createState() =>
      _SukoonSmartLearningPanelState();
}

class _SukoonSmartLearningPanelState extends State<SukoonSmartLearningPanel> {
  @override
  Widget build(BuildContext context) {
    final Color ink = widget.dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.62);
    final List<SukoonChannelStats> stats = widget.learner.allChannelStats();
    final List<SukoonSuggestedRule> rules = widget.learner.suggestRules();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const _IslandPill(
            label: 'التعلم الذكي للإشعارات',
            icon: Icons.auto_awesome_outlined,
          ),
          const SizedBox(height: 16),
          if (stats.isEmpty)
            _Glass(
              dark: widget.dark,
              child: Text(
                'لسه بنتعلم عاداتك. افتح الإشعارات المهمة وتجاهل '
                'المزعجة، وسنقترح قواعد هادئة تناسبك.',
                style: _style(14, FontWeight.w500, muted),
              ),
            )
          else
            _Glass(
              dark: widget.dark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'قنواتك كما نراها',
                    style: _style(15, FontWeight.w700, ink),
                  ),
                  for (final SukoonChannelStats s in stats.take(6))
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${s.displayChannel} · ${s.displayApp}',
                                  style: _style(13.5, FontWeight.w600, ink),
                                ),
                                Text(
                                  s.summaryAr,
                                  style: _style(12, FontWeight.w500, muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 72,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: s.score,
                                minHeight: 5,
                                backgroundColor: ink.withValues(alpha: 0.10),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  _gold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          if (rules.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            Text('اقتراحات هادئة لك', style: _style(15, FontWeight.w700, ink)),
            for (final SukoonSuggestedRule rule in rules)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SukoonSuggestedRuleCard(
                  rule: rule,
                  dark: widget.dark,
                  onApply: (SukoonSuggestedRule r) {
                    setState(() => widget.learner.applyRule(r));
                    widget.onChanged?.call();
                  },
                  onUndo: (SukoonSuggestedRule r) {
                    setState(() => widget.learner.undoRule(r.id));
                    widget.onChanged?.call();
                  },
                ),
              ),
          ],
        ],
      ),
    );
  }
}
