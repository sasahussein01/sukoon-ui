// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v19 — the island learns what matters to *you*.
///
/// v18 gave the island a priority queue: a call preempts music because
/// the developer said so. v19 adds a calm, explainable learning layer on
/// top of that queue. [SukoonIslandUsageProfile] remembers — per activity
/// kind, with gentle time decay — what the user opens, dismisses and
/// completes. [SukoonIslandContext] describes the moment (time phase,
/// focus mode, driving, battery saver, in a call, where you are).
/// [SukoonIslandScheduler] combines base priority + learned affinity +
/// context boosts/penalties + schedule windows (quiet hours, recurring
/// windows) into one score whose every point is explained in Arabic, so
/// «لماذا ظهر هذا أولًا؟» always has an honest answer.
///
/// Everything here is deterministic pure logic (inject the clock, get the
/// same answer), persists through `toJson`/`fromJson`, and integrates
/// with the v18 [SukoonIslandQueueController] through
/// [SukoonIslandScheduler.applyToQueue] — auto-promoting and demoting
/// activities without ever letting learning bury a critical call.
///
/// Same identity as v14–v18: frosted calm, black island, petal corner,
/// one subtle gold seed, **no glow**. Arabic-first, full RTL.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_island_multi_v18.dart';

/// Part of the day, derived from the clock or set explicitly.
enum SukoonIslandTimePhase {
  dawn,
  morning,
  midday,
  afternoon,
  evening,
  night;

  /// Arabic label.
  String get labelAr => switch (this) {
    SukoonIslandTimePhase.dawn => 'الفجر',
    SukoonIslandTimePhase.morning => 'الصباح',
    SukoonIslandTimePhase.midday => 'الظهيرة',
    SukoonIslandTimePhase.afternoon => 'العصر',
    SukoonIslandTimePhase.evening => 'المساء',
    SukoonIslandTimePhase.night => 'الليل',
  };

  /// Phase for an hour of day (0–23).
  static SukoonIslandTimePhase fromHour(int hour) {
    final int h = hour % 24;
    if (h >= 4 && h < 6) return SukoonIslandTimePhase.dawn;
    if (h >= 6 && h < 11) return SukoonIslandTimePhase.morning;
    if (h >= 11 && h < 15) return SukoonIslandTimePhase.midday;
    if (h >= 15 && h < 18) return SukoonIslandTimePhase.afternoon;
    if (h >= 18 && h < 23) return SukoonIslandTimePhase.evening;
    return SukoonIslandTimePhase.night;
  }

  static SukoonIslandTimePhase fromDateTime(DateTime at) => fromHour(at.hour);
}

/// The user's declared focus state. Sleep and do-not-disturb quieten
/// everything except a critical activity (an incoming call).
enum SukoonIslandFocusMode {
  off,
  work,
  personal,
  sleep,
  doNotDisturb;

  String get labelAr => switch (this) {
    SukoonIslandFocusMode.off => 'بدون تركيز',
    SukoonIslandFocusMode.work => 'تركيز العمل',
    SukoonIslandFocusMode.personal => 'وقت شخصي',
    SukoonIslandFocusMode.sleep => 'النوم',
    SukoonIslandFocusMode.doNotDisturb => 'عدم الإزعاج',
  };

  /// Whether this mode suppresses non-critical activities wholesale.
  bool get isQuiet =>
      this == SukoonIslandFocusMode.sleep ||
      this == SukoonIslandFocusMode.doNotDisturb;
}

/// Coarse place tag supplied by the app (never raw coordinates — the
/// island only needs «at the gym», not where the gym is).
enum SukoonIslandLocationTag {
  unknown,
  home,
  work,
  gym,
  commute,
  travel,
  outdoors;

  String get labelAr => switch (this) {
    SukoonIslandLocationTag.unknown => 'مكان غير معروف',
    SukoonIslandLocationTag.home => 'البيت',
    SukoonIslandLocationTag.work => 'العمل',
    SukoonIslandLocationTag.gym => 'الصالة الرياضية',
    SukoonIslandLocationTag.commute => 'في الطريق',
    SukoonIslandLocationTag.travel => 'السفر',
    SukoonIslandLocationTag.outdoors => 'في الخارج',
  };
}

/// What the user did with an activity. Opens and completions teach the
/// island «this matters»; dismissals teach «not now, not this».
enum SukoonIslandInteraction {
  opened,
  dismissed,
  completed;

  String get labelAr => switch (this) {
    SukoonIslandInteraction.opened => 'فتح',
    SukoonIslandInteraction.dismissed => 'تجاهل',
    SukoonIslandInteraction.completed => 'إكمال',
  };
}

/// Learned usage for one activity kind.
///
/// Raw counts are kept forever (for display and persistence); the
/// *decayed* counts fade with a half-life so last month's habits do not
/// outvote this week's. [affinityAt] folds the decayed counts into a
/// bounded −1…1 signal: positive means «surface this sooner».
@immutable
class SukoonIslandKindUsage {
  const SukoonIslandKindUsage({
    this.opens = 0,
    this.dismisses = 0,
    this.completions = 0,
    this.decayedOpens = 0,
    this.decayedDismisses = 0,
    this.decayedCompletions = 0,
    this.lastInteractionAt,
  });

  final int opens;
  final int dismisses;
  final int completions;
  final double decayedOpens;
  final double decayedDismisses;
  final double decayedCompletions;
  final DateTime? lastInteractionAt;

  int get totalInteractions => opens + dismisses + completions;

  /// Decay multiplier for [elapsed] under [halfLife]: 1 now, ½ after one
  /// half-life, ¼ after two… Future timestamps never amplify (clamped).
  static double decayFactor(Duration elapsed, Duration halfLife) {
    if (halfLife <= Duration.zero || elapsed <= Duration.zero) return 1;
    final double halves = elapsed.inMicroseconds / halfLife.inMicroseconds;
    return math.pow(0.5, halves).toDouble();
  }

  /// This usage with decay materialised up to [at].
  SukoonIslandKindUsage decayedTo(DateTime at, Duration halfLife) {
    final DateTime? last = lastInteractionAt;
    if (last == null) return this;
    final double f = decayFactor(at.difference(last), halfLife);
    if (f == 1) return this;
    return SukoonIslandKindUsage(
      opens: opens,
      dismisses: dismisses,
      completions: completions,
      decayedOpens: decayedOpens * f,
      decayedDismisses: decayedDismisses * f,
      decayedCompletions: decayedCompletions * f,
      // Snapshot as of [at]: reading affinity at [at] must not decay twice.
      lastInteractionAt: at,
    );
  }

  /// Records one interaction at [at]: decay first, then add the new
  /// signal at full weight.
  SukoonIslandKindUsage record(
    SukoonIslandInteraction interaction,
    DateTime at,
    Duration halfLife,
  ) {
    final SukoonIslandKindUsage d = decayedTo(at, halfLife);
    return SukoonIslandKindUsage(
      opens: d.opens + (interaction == SukoonIslandInteraction.opened ? 1 : 0),
      dismisses:
          d.dismisses +
          (interaction == SukoonIslandInteraction.dismissed ? 1 : 0),
      completions:
          d.completions +
          (interaction == SukoonIslandInteraction.completed ? 1 : 0),
      decayedOpens:
          d.decayedOpens +
          (interaction == SukoonIslandInteraction.opened ? 1 : 0),
      decayedDismisses:
          d.decayedDismisses +
          (interaction == SukoonIslandInteraction.dismissed ? 1 : 0),
      decayedCompletions:
          d.decayedCompletions +
          (interaction == SukoonIslandInteraction.completed ? 1 : 0),
      lastInteractionAt: at,
    );
  }

  /// Decayed signal total at [at] (how much recent evidence we hold).
  double evidenceAt(DateTime at, Duration halfLife) {
    final SukoonIslandKindUsage d = decayedTo(at, halfLife);
    return d.decayedOpens + d.decayedDismisses + d.decayedCompletions;
  }

  /// How much to trust [affinityAt]: 0 with no evidence, →1 as recent
  /// interactions accumulate.
  double confidenceAt(DateTime at, Duration halfLife) {
    final double e = evidenceAt(at, halfLife);
    return e / (e + 3);
  }

  /// Learned affinity at [at], −1 (always dismissed) … 1 (always opened
  /// or completed). Completions weigh most, dismissals weigh against.
  double affinityAt(DateTime at, Duration halfLife) {
    final SukoonIslandKindUsage d = decayedTo(at, halfLife);
    final double total =
        d.decayedOpens + d.decayedDismisses + d.decayedCompletions;
    if (total <= 0) return 0;
    final double weighted =
        d.decayedOpens + 1.6 * d.decayedCompletions - 1.3 * d.decayedDismisses;
    return (weighted / (total + 2)).clamp(-1.0, 1.0);
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'opens': opens,
    'dismisses': dismisses,
    'completions': completions,
    'decayedOpens': decayedOpens,
    'decayedDismisses': decayedDismisses,
    'decayedCompletions': decayedCompletions,
    'lastInteractionAt': lastInteractionAt?.toIso8601String(),
  };

  factory SukoonIslandKindUsage.fromJson(Map<String, Object?> json) {
    int asInt(Object? v) => v is num ? v.toInt() : 0;
    double asDouble(Object? v) => v is num ? v.toDouble() : 0;
    final Object? last = json['lastInteractionAt'];
    return SukoonIslandKindUsage(
      opens: asInt(json['opens']),
      dismisses: asInt(json['dismisses']),
      completions: asInt(json['completions']),
      decayedOpens: asDouble(json['decayedOpens']),
      decayedDismisses: asDouble(json['decayedDismisses']),
      decayedCompletions: asDouble(json['decayedCompletions']),
      lastInteractionAt: last is String ? DateTime.tryParse(last) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandKindUsage &&
      other.opens == opens &&
      other.dismisses == dismisses &&
      other.completions == completions &&
      other.decayedOpens == decayedOpens &&
      other.decayedDismisses == decayedDismisses &&
      other.decayedCompletions == decayedCompletions &&
      other.lastInteractionAt == lastInteractionAt;

  @override
  int get hashCode => Object.hash(
    opens,
    dismisses,
    completions,
    decayedOpens,
    decayedDismisses,
    decayedCompletions,
    lastInteractionAt,
  );
}

/// What the island has learned about this user, per activity kind.
///
/// Feed it from the island's own callbacks (tap → [recordOpen], swipe
/// away → [recordDismiss], activity finished → [recordComplete]) or let
/// [SukoonIslandScheduler.ingestHistory] learn from the v18 queue's
/// history. Persist [toJson] wherever the app keeps preferences; restore
/// with [SukoonIslandUsageProfile.fromJson]. The clock is injectable so
/// tests (and replays) are fully deterministic.
class SukoonIslandUsageProfile extends ChangeNotifier {
  SukoonIslandUsageProfile({
    this.halfLife = const Duration(days: 14),
    DateTime Function()? now,
    Map<SukoonLiveActivityKind, SukoonIslandKindUsage>? initial,
  }) : _now = now ?? DateTime.now,
       _usage = Map<SukoonLiveActivityKind, SukoonIslandKindUsage>.of(
         initial ?? const <SukoonLiveActivityKind, SukoonIslandKindUsage>{},
       );

  /// How fast old habits fade. Two weeks by default: long enough to
  /// learn a routine, short enough to follow a changed one.
  final Duration halfLife;
  final DateTime Function() _now;
  final Map<SukoonLiveActivityKind, SukoonIslandKindUsage> _usage;

  /// Per-kind usage (unmodifiable snapshot).
  Map<SukoonLiveActivityKind, SukoonIslandKindUsage> get usages =>
      Map<SukoonLiveActivityKind, SukoonIslandKindUsage>.unmodifiable(_usage);

  int get totalInteractions => _usage.values.fold(
    0,
    (int sum, SukoonIslandKindUsage u) => sum + u.totalInteractions,
  );

  SukoonIslandKindUsage usageFor(SukoonLiveActivityKind kind) =>
      _usage[kind] ?? const SukoonIslandKindUsage();

  /// Learned affinity for [kind] at [at] (default: the injected clock).
  double affinityFor(SukoonLiveActivityKind kind, {DateTime? at}) =>
      usageFor(kind).affinityAt(at ?? _now(), halfLife);

  double confidenceFor(SukoonLiveActivityKind kind, {DateTime? at}) =>
      usageFor(kind).confidenceAt(at ?? _now(), halfLife);

  /// Kinds ordered by learned affinity, most-loved first. Ties break by
  /// evidence, then by kind name — always the same order for the same
  /// profile.
  List<SukoonLiveActivityKind> rankedKinds({DateTime? at}) {
    final DateTime when = at ?? _now();
    final List<SukoonLiveActivityKind> kinds =
        SukoonLiveActivityKind.values.toList()
          ..sort((SukoonLiveActivityKind a, SukoonLiveActivityKind b) {
            final int byAffinity = affinityFor(
              b,
              at: when,
            ).compareTo(affinityFor(a, at: when));
            if (byAffinity != 0) return byAffinity;
            final int byEvidence = usageFor(b)
                .evidenceAt(when, halfLife)
                .compareTo(usageFor(a).evidenceAt(when, halfLife));
            if (byEvidence != 0) return byEvidence;
            return a.name.compareTo(b.name);
          });
    return List<SukoonLiveActivityKind>.unmodifiable(kinds);
  }

  void record(
    SukoonLiveActivityKind kind,
    SukoonIslandInteraction interaction, {
    DateTime? at,
  }) {
    _usage[kind] = usageFor(kind).record(interaction, at ?? _now(), halfLife);
    notifyListeners();
  }

  void recordOpen(SukoonLiveActivityKind kind, {DateTime? at}) =>
      record(kind, SukoonIslandInteraction.opened, at: at);

  void recordDismiss(SukoonLiveActivityKind kind, {DateTime? at}) =>
      record(kind, SukoonIslandInteraction.dismissed, at: at);

  void recordComplete(SukoonLiveActivityKind kind, {DateTime? at}) =>
      record(kind, SukoonIslandInteraction.completed, at: at);

  /// Convenience for queue callbacks: learn from the activity itself.
  void recordActivity(
    SukoonLiveActivity activity,
    SukoonIslandInteraction interaction, {
    DateTime? at,
  }) => record(activity.kind, interaction, at: at);

  /// Materialises decay up to [at] in place (raw counts are kept).
  /// Affinity readings are identical before and after; this only keeps
  /// persisted numbers small and current.
  void decayAll({DateTime? at}) {
    final DateTime when = at ?? _now();
    bool changed = false;
    for (final SukoonLiveActivityKind kind in _usage.keys.toList()) {
      final SukoonIslandKindUsage decayed = _usage[kind]!.decayedTo(
        when,
        halfLife,
      );
      if (decayed != _usage[kind]) {
        _usage[kind] = decayed;
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// Forgets one kind, or everything when [kind] is omitted. The user
  /// can always ask the island to stop having learned something.
  void reset([SukoonLiveActivityKind? kind]) {
    if (kind == null) {
      if (_usage.isEmpty) return;
      _usage.clear();
    } else if (_usage.remove(kind) == null) {
      return;
    }
    notifyListeners();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'halfLifeDays': halfLife.inMicroseconds / Duration.microsecondsPerDay,
    'usage': <String, Object?>{
      for (final MapEntry<SukoonLiveActivityKind, SukoonIslandKindUsage> e
          in _usage.entries)
        e.key.name: e.value.toJson(),
    },
  };

  /// Restores a profile. Unknown kind names are ignored, so a profile
  /// written by a newer version never crashes an older build.
  factory SukoonIslandUsageProfile.fromJson(
    Map<String, Object?> json, {
    DateTime Function()? now,
    Duration? halfLife,
  }) {
    final Object? rawUsage = json['usage'];
    final Map<SukoonLiveActivityKind, SukoonIslandKindUsage> usage =
        <SukoonLiveActivityKind, SukoonIslandKindUsage>{};
    if (rawUsage is Map) {
      for (final MapEntry<Object?, Object?> e in rawUsage.entries) {
        final SukoonLiveActivityKind? kind = SukoonLiveActivityKind.values
            .where((SukoonLiveActivityKind k) => k.name == e.key)
            .firstOrNull;
        if (kind != null && e.value is Map) {
          usage[kind] = SukoonIslandKindUsage.fromJson(
            Map<String, Object?>.from(e.value! as Map<Object?, Object?>),
          );
        }
      }
    }
    final Object? rawHalfLife = json['halfLifeDays'];
    return SukoonIslandUsageProfile(
      halfLife:
          halfLife ??
          (rawHalfLife is num && rawHalfLife > 0
              ? Duration(
                  microseconds: (rawHalfLife * Duration.microsecondsPerDay)
                      .round(),
                )
              : const Duration(days: 14)),
      now: now,
      initial: usage,
    );
  }
}

/// The moment the island is deciding in.
///
/// Immutable and explicit: the app assembles it from its own signals
/// (clock, focus state, car mode, battery, call state, coarse place)
/// and hands it to the scheduler. No hidden globals, no platform calls —
/// the same context always produces the same ranking.
@immutable
class SukoonIslandContext {
  const SukoonIslandContext({
    required this.now,
    this.timePhase,
    this.focusMode = SukoonIslandFocusMode.off,
    this.isDriving = false,
    this.batterySaver = false,
    this.batteryLevel,
    this.inCall = false,
    this.locationTag = SukoonIslandLocationTag.unknown,
    this.customLocationLabel,
  }) : assert(
         batteryLevel == null || (batteryLevel >= 0 && batteryLevel <= 1),
         'batteryLevel is a 0–1 fraction',
       );

  /// Decision time; also drives schedule windows and expiry urgency.
  final DateTime now;

  /// Explicit phase, or null to derive it from [now].
  final SukoonIslandTimePhase? timePhase;
  final SukoonIslandFocusMode focusMode;
  final bool isDriving;
  final bool batterySaver;

  /// 0–1 charge fraction when known.
  final double? batteryLevel;
  final bool inCall;
  final SukoonIslandLocationTag locationTag;

  /// Free-text place («بيت أمي») shown instead of the tag label. Display
  /// only — scoring uses [locationTag].
  final String? customLocationLabel;

  SukoonIslandTimePhase get resolvedTimePhase =>
      timePhase ?? SukoonIslandTimePhase.fromDateTime(now);

  String get locationLabelAr => customLocationLabel ?? locationTag.labelAr;

  /// One-line Arabic summary for settings / explanation surfaces.
  String get summaryAr {
    final List<String> parts = <String>[
      resolvedTimePhase.labelAr,
      if (focusMode != SukoonIslandFocusMode.off) focusMode.labelAr,
      if (isDriving) 'القيادة',
      if (inCall) 'مكالمة جارية',
      if (batterySaver) 'توفير البطارية',
      if (locationTag != SukoonIslandLocationTag.unknown) locationLabelAr,
    ];
    return parts.join(' · ');
  }

  SukoonIslandContext copyWith({
    DateTime? now,
    SukoonIslandTimePhase? timePhase,
    SukoonIslandFocusMode? focusMode,
    bool? isDriving,
    bool? batterySaver,
    double? batteryLevel,
    bool? inCall,
    SukoonIslandLocationTag? locationTag,
    String? customLocationLabel,
    bool clearCustomLocationLabel = false,
  }) {
    return SukoonIslandContext(
      now: now ?? this.now,
      timePhase: timePhase ?? this.timePhase,
      focusMode: focusMode ?? this.focusMode,
      isDriving: isDriving ?? this.isDriving,
      batterySaver: batterySaver ?? this.batterySaver,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      inCall: inCall ?? this.inCall,
      locationTag: locationTag ?? this.locationTag,
      customLocationLabel: clearCustomLocationLabel
          ? null
          : (customLocationLabel ?? this.customLocationLabel),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'now': now.toIso8601String(),
    'timePhase': timePhase?.name,
    'focusMode': focusMode.name,
    'isDriving': isDriving,
    'batterySaver': batterySaver,
    'batteryLevel': batteryLevel,
    'inCall': inCall,
    'locationTag': locationTag.name,
    'customLocationLabel': customLocationLabel,
  };

  factory SukoonIslandContext.fromJson(Map<String, Object?> json) {
    T enumOr<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.where((T v) => v.name == name).firstOrNull ?? fallback;
    final Object? rawNow = json['now'];
    final Object? rawPhase = json['timePhase'];
    final Object? rawBattery = json['batteryLevel'];
    return SukoonIslandContext(
      now: rawNow is String
          ? (DateTime.tryParse(rawNow) ??
                DateTime.fromMillisecondsSinceEpoch(0))
          : DateTime.fromMillisecondsSinceEpoch(0),
      timePhase: rawPhase == null
          ? null
          : enumOr(
              SukoonIslandTimePhase.values,
              rawPhase,
              SukoonIslandTimePhase.morning,
            ),
      focusMode: enumOr(
        SukoonIslandFocusMode.values,
        json['focusMode'],
        SukoonIslandFocusMode.off,
      ),
      isDriving: json['isDriving'] == true,
      batterySaver: json['batterySaver'] == true,
      batteryLevel: rawBattery is num
          ? rawBattery.toDouble().clamp(0.0, 1.0)
          : null,
      inCall: json['inCall'] == true,
      locationTag: enumOr(
        SukoonIslandLocationTag.values,
        json['locationTag'],
        SukoonIslandLocationTag.unknown,
      ),
      customLocationLabel: json['customLocationLabel'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandContext &&
      other.now == now &&
      other.timePhase == timePhase &&
      other.focusMode == focusMode &&
      other.isDriving == isDriving &&
      other.batterySaver == batterySaver &&
      other.batteryLevel == batteryLevel &&
      other.inCall == inCall &&
      other.locationTag == locationTag &&
      other.customLocationLabel == customLocationLabel;

  @override
  int get hashCode => Object.hash(
    now,
    timePhase,
    focusMode,
    isDriving,
    batterySaver,
    batteryLevel,
    inCall,
    locationTag,
    customLocationLabel,
  );
}

/// A recurring time window that boosts or quietens activities: quiet
/// hours at night, «workout o'clock» at dawn, delivery-friendly evenings.
///
/// Times are minutes of day (0–1439); a window whose end is before its
/// start wraps past midnight (23:00 → 07:00). [weekdays] uses Dart's
/// 1 = Monday … 7 = Sunday and is empty for «every day»; for a wrapping
/// window the after-midnight part belongs to the previous day, so
/// «Friday night» really ends on Saturday morning. [kinds] empty means
/// every kind. A [isQuiet] window never suppresses a critical activity.
@immutable
class SukoonIslandScheduleWindow {
  const SukoonIslandScheduleWindow({
    required this.id,
    required this.labelAr,
    required this.startMinuteOfDay,
    required this.endMinuteOfDay,
    this.weekdays = const <int>{},
    this.kinds = const <SukoonLiveActivityKind>{},
    this.boost = 0,
    this.isQuiet = false,
  }) : assert(startMinuteOfDay >= 0 && startMinuteOfDay < 1440),
       assert(endMinuteOfDay >= 0 && endMinuteOfDay < 1440);

  /// Quiet hours: a strong penalty for everything non-critical.
  const SukoonIslandScheduleWindow.quietHours({
    this.id = 'quiet-hours',
    this.labelAr = 'ساعات الهدوء',
    int startHour = 23,
    int endHour = 7,
    this.weekdays = const <int>{},
    this.boost = -35,
  }) : startMinuteOfDay = startHour * 60,
       endMinuteOfDay = endHour * 60,
       kinds = const <SukoonLiveActivityKind>{},
       isQuiet = true;

  /// A recurring boost window for specific kinds (e.g. workout at dawn).
  const SukoonIslandScheduleWindow.recurring({
    required this.id,
    required this.labelAr,
    required int startHour,
    required int endHour,
    this.weekdays = const <int>{},
    required this.kinds,
    this.boost = 12,
  }) : startMinuteOfDay = startHour * 60,
       endMinuteOfDay = endHour * 60,
       isQuiet = false;

  final String id;
  final String labelAr;
  final int startMinuteOfDay;
  final int endMinuteOfDay;
  final Set<int> weekdays;
  final Set<SukoonLiveActivityKind> kinds;

  /// Points added while the window is active (negative to quieten).
  final double boost;
  final bool isQuiet;

  bool get wrapsMidnight => endMinuteOfDay <= startMinuteOfDay;

  /// Whether [at] falls inside the window (start inclusive, end
  /// exclusive; a zero-length window is never active).
  bool contains(DateTime at) {
    if (startMinuteOfDay == endMinuteOfDay) return false;
    final int minute = at.hour * 60 + at.minute;
    final bool inside;
    int effectiveWeekday = at.weekday;
    if (!wrapsMidnight) {
      inside = minute >= startMinuteOfDay && minute < endMinuteOfDay;
    } else if (minute >= startMinuteOfDay) {
      inside = true;
    } else if (minute < endMinuteOfDay) {
      inside = true;
      effectiveWeekday = at.weekday == 1 ? 7 : at.weekday - 1;
    } else {
      inside = false;
    }
    if (!inside) return false;
    return weekdays.isEmpty || weekdays.contains(effectiveWeekday);
  }

  bool appliesTo(SukoonLiveActivityKind kind, DateTime at) =>
      (kinds.isEmpty || kinds.contains(kind)) && contains(at);

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'labelAr': labelAr,
    'startMinuteOfDay': startMinuteOfDay,
    'endMinuteOfDay': endMinuteOfDay,
    'weekdays': weekdays.toList()..sort(),
    'kinds': kinds.map((SukoonLiveActivityKind k) => k.name).toList()..sort(),
    'boost': boost,
    'isQuiet': isQuiet,
  };

  factory SukoonIslandScheduleWindow.fromJson(Map<String, Object?> json) {
    int asInt(Object? v, int fallback) => v is num ? v.toInt() : fallback;
    final Object? rawWeekdays = json['weekdays'];
    final Object? rawKinds = json['kinds'];
    final Object? rawBoost = json['boost'];
    return SukoonIslandScheduleWindow(
      id: json['id'] as String? ?? 'window',
      labelAr: json['labelAr'] as String? ?? 'نافذة مجدولة',
      startMinuteOfDay: asInt(json['startMinuteOfDay'], 0).clamp(0, 1439),
      endMinuteOfDay: asInt(json['endMinuteOfDay'], 0).clamp(0, 1439),
      weekdays: rawWeekdays is List
          ? rawWeekdays
                .whereType<num>()
                .map((num n) => n.toInt())
                .where((int d) => d >= 1 && d <= 7)
                .toSet()
          : const <int>{},
      kinds: rawKinds is List
          ? SukoonLiveActivityKind.values
                .where((SukoonLiveActivityKind k) => rawKinds.contains(k.name))
                .toSet()
          : const <SukoonLiveActivityKind>{},
      boost: rawBoost is num ? rawBoost.toDouble() : 0,
      isQuiet: json['isQuiet'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandScheduleWindow &&
      other.id == id &&
      other.labelAr == labelAr &&
      other.startMinuteOfDay == startMinuteOfDay &&
      other.endMinuteOfDay == endMinuteOfDay &&
      other.boost == boost &&
      other.isQuiet == isQuiet &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays) &&
      other.kinds.length == kinds.length &&
      other.kinds.containsAll(kinds);

  @override
  int get hashCode => Object.hash(
    id,
    labelAr,
    startMinuteOfDay,
    endMinuteOfDay,
    boost,
    isQuiet,
    Object.hashAllUnordered(weekdays),
    Object.hashAllUnordered(kinds),
  );
}

/// Tunable scoring weights. The defaults keep the ordering honest: base
/// priority dominates, learning can move an activity by roughly one
/// priority band, and context nudges rather than shoves.
@immutable
class SukoonIslandSchedulerWeights {
  const SukoonIslandSchedulerWeights({
    this.criticalBase = 100,
    this.highBase = 70,
    this.normalBase = 45,
    this.lowBase = 20,
    this.learnedMax = 24,
    this.suppressBelow = 15,
  });

  final double criticalBase;
  final double highBase;
  final double normalBase;
  final double lowBase;

  /// Maximum points learned affinity can add or remove.
  final double learnedMax;

  /// Non-critical activities scoring below this are «suppressed»:
  /// demoted to low and kept out of the focused slot.
  final double suppressBelow;

  double baseFor(SukoonActivityPriority priority) => switch (priority) {
    SukoonActivityPriority.critical => criticalBase,
    SukoonActivityPriority.high => highBase,
    SukoonActivityPriority.normal => normalBase,
    SukoonActivityPriority.low => lowBase,
  };

  Map<String, Object?> toJson() => <String, Object?>{
    'criticalBase': criticalBase,
    'highBase': highBase,
    'normalBase': normalBase,
    'lowBase': lowBase,
    'learnedMax': learnedMax,
    'suppressBelow': suppressBelow,
  };

  factory SukoonIslandSchedulerWeights.fromJson(Map<String, Object?> json) {
    double asDouble(Object? v, double fallback) =>
        v is num ? v.toDouble() : fallback;
    const SukoonIslandSchedulerWeights d = SukoonIslandSchedulerWeights();
    return SukoonIslandSchedulerWeights(
      criticalBase: asDouble(json['criticalBase'], d.criticalBase),
      highBase: asDouble(json['highBase'], d.highBase),
      normalBase: asDouble(json['normalBase'], d.normalBase),
      lowBase: asDouble(json['lowBase'], d.lowBase),
      learnedMax: asDouble(json['learnedMax'], d.learnedMax),
      suppressBelow: asDouble(json['suppressBelow'], d.suppressBelow),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandSchedulerWeights &&
      other.criticalBase == criticalBase &&
      other.highBase == highBase &&
      other.normalBase == normalBase &&
      other.lowBase == lowBase &&
      other.learnedMax == learnedMax &&
      other.suppressBelow == suppressBelow;

  @override
  int get hashCode => Object.hash(
    criticalBase,
    highBase,
    normalBase,
    lowBase,
    learnedMax,
    suppressBelow,
  );
}

/// Which ingredient contributed a slice of a score.
enum SukoonIslandScoreComponent {
  base,
  learned,
  context,
  schedule,
  urgency;

  String get labelAr => switch (this) {
    SukoonIslandScoreComponent.base => 'الأولوية الأساسية',
    SukoonIslandScoreComponent.learned => 'ما تعلّمته الجزيرة',
    SukoonIslandScoreComponent.context => 'السياق الآن',
    SukoonIslandScoreComponent.schedule => 'الجدول',
    SukoonIslandScoreComponent.urgency => 'اقتراب الانتهاء',
  };
}

/// One explained slice of a score: points plus the Arabic reason.
@immutable
class SukoonIslandScorePart {
  const SukoonIslandScorePart({
    required this.component,
    required this.points,
    required this.reasonAr,
  });

  final SukoonIslandScoreComponent component;
  final double points;
  final String reasonAr;

  String get signedPointsAr {
    final String sign = points > 0 ? '+' : '';
    final String value = points == points.roundToDouble()
        ? points.toInt().toString()
        : points.toStringAsFixed(1);
    return '$sign$value';
  }

  @override
  String toString() => 'SukoonIslandScorePart($component, $points, $reasonAr)';
}

/// The full, explained verdict for one activity in one context.
///
/// [total] is exactly the sum of [parts] — no hidden adjustments — so
/// the explanation card can show every point. [suggestedPriority] maps
/// the total back onto the v18 priority bands; learning may promote an
/// activity to [SukoonActivityPriority.high] but never invents a
/// critical, and a critical activity is never demoted or suppressed.
@immutable
class SukoonIslandScore {
  SukoonIslandScore({
    required this.activity,
    required List<SukoonIslandScorePart> parts,
    required this.suppressBelow,
  }) : parts = List<SukoonIslandScorePart>.unmodifiable(parts);

  final SukoonLiveActivity activity;
  final List<SukoonIslandScorePart> parts;
  final double suppressBelow;

  double get total =>
      parts.fold(0.0, (double sum, SukoonIslandScorePart p) => sum + p.points);

  double pointsFor(SukoonIslandScoreComponent component) => parts
      .where((SukoonIslandScorePart p) => p.component == component)
      .fold(0.0, (double sum, SukoonIslandScorePart p) => sum + p.points);

  double get basePoints => pointsFor(SukoonIslandScoreComponent.base);
  double get learnedPoints => pointsFor(SukoonIslandScoreComponent.learned);
  double get contextPoints => pointsFor(SukoonIslandScoreComponent.context);
  double get schedulePoints => pointsFor(SukoonIslandScoreComponent.schedule);
  double get urgencyPoints => pointsFor(SukoonIslandScoreComponent.urgency);

  bool get isCritical => activity.priority == SukoonActivityPriority.critical;

  /// True when the moment says «keep this out of the way» (quiet hours,
  /// sleep focus, repeatedly dismissed…). Critical is never suppressed.
  bool get isSuppressed => !isCritical && total < suppressBelow;

  /// Priority band the score earns, with the critical guard-rails above.
  SukoonActivityPriority get suggestedPriority {
    if (isCritical) return SukoonActivityPriority.critical;
    if (isSuppressed) return SukoonActivityPriority.low;
    final double t = total;
    if (t >= 65) return SukoonActivityPriority.high;
    if (t >= 35) return SukoonActivityPriority.normal;
    return SukoonActivityPriority.low;
  }

  /// Whether applying this score would move the activity up / down a
  /// band relative to its declared priority.
  bool get promotes => suggestedPriority.rank < activity.priority.rank;
  bool get demotes => suggestedPriority.rank > activity.priority.rank;

  /// «لماذا؟» in one Arabic sentence, strongest reasons first.
  String get explanationAr {
    final List<SukoonIslandScorePart> ranked = parts.toList()
      ..sort(
        (SukoonIslandScorePart a, SukoonIslandScorePart b) =>
            b.points.abs().compareTo(a.points.abs()),
      );
    final List<String> reasons = ranked
        .where((SukoonIslandScorePart p) => p.points != 0)
        .take(3)
        .map((SukoonIslandScorePart p) => '${p.reasonAr} (${p.signedPointsAr})')
        .toList();
    // Zero-point guard-rails («quiet hours never block a call») are part
    // of the honest answer even though they move no points.
    for (final SukoonIslandScorePart p in parts) {
      if (p.points == 0 &&
          (p.reasonAr.contains('لا تحجب') || p.reasonAr.contains('لا يحجب'))) {
        reasons.add(p.reasonAr);
      }
    }
    if (reasons.isEmpty) return 'لا عوامل مؤثّرة الآن';
    return reasons.join('، ');
  }

  @override
  String toString() =>
      'SukoonIslandScore(${activity.id}, total=$total, '
      'suggested=$suggestedPriority)';
}

/// What [SukoonIslandScheduler.applyToQueue] did, for UI and logging.
@immutable
class SukoonIslandScheduleDecision {
  SukoonIslandScheduleDecision({
    required List<SukoonIslandScore> ranked,
    required this.focusedId,
    required List<String> promotedIds,
    required List<String> demotedIds,
    required List<String> suppressedIds,
    required this.respectedUserPin,
  }) : ranked = List<SukoonIslandScore>.unmodifiable(ranked),
       promotedIds = List<String>.unmodifiable(promotedIds),
       demotedIds = List<String>.unmodifiable(demotedIds),
       suppressedIds = List<String>.unmodifiable(suppressedIds);

  /// Every queued activity, best score first.
  final List<SukoonIslandScore> ranked;

  /// Activity left in the island's expanded slot, if any.
  final String? focusedId;

  /// Activities that moved up a band or entered the visible set.
  final List<String> promotedIds;

  /// Activities that moved down a band or left the visible set.
  final List<String> demotedIds;

  /// Activities the moment suppressed (kept queued, kept quiet).
  final List<String> suppressedIds;

  /// True when a manual user pin was left untouched.
  final bool respectedUserPin;

  SukoonIslandScore? get top => ranked.firstOrNull;

  String get summaryAr {
    final SukoonIslandScore? t = top;
    if (t == null) return 'لا أنشطة الآن';
    return 'الأول: ${t.activity.title} — ${t.explanationAr}';
  }
}

/// The learning scheduler: scores, ranks and re-orders island activities.
///
/// ```dart
/// final scheduler = SukoonIslandScheduler(
///   profile: profile,
///   windows: const [SukoonIslandScheduleWindow.quietHours()],
/// );
/// final decision = scheduler.applyToQueue(
///   queue,
///   SukoonIslandContext(now: DateTime.now(), isDriving: true),
/// );
/// print(decision.summaryAr); // why the top activity won, in Arabic
/// ```
///
/// Scoring is pure and deterministic. The only state the scheduler keeps
/// is adapter bookkeeping: the *declared* priority of each queued
/// activity (so repeated [applyToQueue] calls never compound a demotion)
/// and which history entries were already learned from.
class SukoonIslandScheduler {
  SukoonIslandScheduler({
    required this.profile,
    this.windows = const <SukoonIslandScheduleWindow>[],
    this.weights = const SukoonIslandSchedulerWeights(),
  });

  /// Scheduler with the default 23:00–07:00 quiet hours.
  factory SukoonIslandScheduler.withQuietHours({
    required SukoonIslandUsageProfile profile,
    int quietStartHour = 23,
    int quietEndHour = 7,
    List<SukoonIslandScheduleWindow> extraWindows =
        const <SukoonIslandScheduleWindow>[],
    SukoonIslandSchedulerWeights weights = const SukoonIslandSchedulerWeights(),
  }) {
    return SukoonIslandScheduler(
      profile: profile,
      weights: weights,
      windows: <SukoonIslandScheduleWindow>[
        SukoonIslandScheduleWindow.quietHours(
          startHour: quietStartHour,
          endHour: quietEndHour,
        ),
        ...extraWindows,
      ],
    );
  }

  final SukoonIslandUsageProfile profile;
  final List<SukoonIslandScheduleWindow> windows;
  final SukoonIslandSchedulerWeights weights;

  /// Declared priorities remembered for queue activities, by id.
  final Map<String, SukoonActivityPriority> _declaredPriority =
      <String, SukoonActivityPriority>{};

  /// History entries already folded into [profile] (dedupe keys).
  final Set<String> _learnedHistoryKeys = <String>{};

  /// Id this scheduler pinned, so it never fights a manual user pin.
  String? _adapterPinnedId;

  // ---------------------------------------------------------------- score

  /// Scores one activity in one context, with the full Arabic breakdown.
  SukoonIslandScore score(
    SukoonLiveActivity activity,
    SukoonIslandContext context,
  ) {
    final List<SukoonIslandScorePart> parts = <SukoonIslandScorePart>[];

    // 1) Base priority — what the developer declared.
    parts.add(
      SukoonIslandScorePart(
        component: SukoonIslandScoreComponent.base,
        points: weights.baseFor(activity.priority),
        reasonAr: 'أولوية ${activity.priority.label} من التطبيق',
      ),
    );

    // 2) Learned affinity — what this user actually does with this kind.
    final SukoonIslandKindUsage usage = profile.usageFor(activity.kind);
    if (usage.totalInteractions == 0) {
      parts.add(
        const SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.learned,
          points: 0,
          reasonAr: 'لا سجلّ استخدام بعد لهذا النوع',
        ),
      );
    } else {
      final double affinity = profile.affinityFor(
        activity.kind,
        at: context.now,
      );
      final double confidence = profile.confidenceFor(
        activity.kind,
        at: context.now,
      );
      // Even a little evidence counts, but full weight needs a pattern.
      final double points =
          affinity * weights.learnedMax * (0.35 + 0.65 * confidence);
      parts.add(
        SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.learned,
          points: points,
          reasonAr: points >= 0
              ? 'تفتح ${activity.kindLabel} غالبًا '
                    '(${usage.opens} فتح · ${usage.completions} إكمال)'
              : 'تتجاهل ${activity.kindLabel} غالبًا '
                    '(${usage.dismisses} تجاهل)',
        ),
      );
    }

    // 3) Context — the moment itself.
    parts.addAll(_contextParts(activity, context));

    // 4) Schedule windows — quiet hours and recurring boosts.
    bool anyWindow = false;
    for (final SukoonIslandScheduleWindow window in windows) {
      if (!window.appliesTo(activity.kind, context.now)) continue;
      anyWindow = true;
      if (window.isQuiet &&
          activity.priority == SukoonActivityPriority.critical) {
        parts.add(
          SukoonIslandScorePart(
            component: SukoonIslandScoreComponent.schedule,
            points: 0,
            reasonAr: '${window.labelAr} لا تحجب نشاطًا عاجلًا',
          ),
        );
      } else {
        parts.add(
          SukoonIslandScorePart(
            component: SukoonIslandScoreComponent.schedule,
            points: window.boost,
            reasonAr: window.isQuiet
                ? '${window.labelAr} — إبقاء الجزيرة هادئة'
                : 'نافذة «${window.labelAr}» نشطة الآن',
          ),
        );
      }
    }
    if (!anyWindow) {
      parts.add(
        const SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.schedule,
          points: 0,
          reasonAr: 'لا نوافذ مجدولة نشطة',
        ),
      );
    }

    // 5) Urgency — an activity about to finish deserves its moment.
    final Duration? remaining = activity.remainingAt(context.now);
    if (remaining != null && remaining <= const Duration(minutes: 15)) {
      parts.add(
        const SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.urgency,
          points: 18,
          reasonAr: 'ينتهي خلال ربع ساعة',
        ),
      );
    } else if (remaining != null && remaining <= const Duration(minutes: 60)) {
      parts.add(
        const SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.urgency,
          points: 10,
          reasonAr: 'ينتهي خلال ساعة',
        ),
      );
    } else if ((activity.progress ?? 0) >= 0.9) {
      parts.add(
        const SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.urgency,
          points: 8,
          reasonAr: 'أوشك على الاكتمال',
        ),
      );
    }

    return SukoonIslandScore(
      activity: activity,
      parts: parts,
      suppressBelow: weights.suppressBelow,
    );
  }

  List<SukoonIslandScorePart> _contextParts(
    SukoonLiveActivity activity,
    SukoonIslandContext context,
  ) {
    final List<SukoonIslandScorePart> parts = <SukoonIslandScorePart>[];
    final SukoonLiveActivityKind kind = activity.kind;
    final bool critical = activity.priority == SukoonActivityPriority.critical;

    void add(double points, String reasonAr) {
      if (points == 0) return;
      parts.add(
        SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.context,
          points: points,
          reasonAr: reasonAr,
        ),
      );
    }

    // In a call: the call owns the island, everything else waits.
    if (context.inCall) {
      if (kind == SukoonLiveActivityKind.call) {
        add(30, 'مكالمة جارية الآن');
      } else if (!critical) {
        add(
          kind == SukoonLiveActivityKind.timer ? -10 : -18,
          'أثناء مكالمة — الباقي ينتظر بهدوء',
        );
      }
    }

    // Driving: navigation-adjacent things up, fiddly things down.
    if (context.isDriving) {
      add(switch (kind) {
        SukoonLiveActivityKind.call => 18,
        SukoonLiveActivityKind.delivery => 10,
        SukoonLiveActivityKind.flight => 10,
        SukoonLiveActivityKind.music => 6,
        SukoonLiveActivityKind.timer => 4,
        SukoonLiveActivityKind.workout => -12,
        SukoonLiveActivityKind.recording => -12,
      }, 'أثناء القيادة');
    }

    // Focus mode.
    switch (context.focusMode) {
      case SukoonIslandFocusMode.off:
        break;
      case SukoonIslandFocusMode.work:
        add(switch (kind) {
          SukoonLiveActivityKind.timer => 10,
          SukoonLiveActivityKind.recording => 8,
          SukoonLiveActivityKind.call => critical ? 0 : -6,
          SukoonLiveActivityKind.flight => -6,
          SukoonLiveActivityKind.delivery => -8,
          SukoonLiveActivityKind.music => -10,
          SukoonLiveActivityKind.workout => -12,
        }, 'تركيز العمل');
      case SukoonIslandFocusMode.personal:
        add(switch (kind) {
          SukoonLiveActivityKind.music => 6,
          SukoonLiveActivityKind.workout => 6,
          SukoonLiveActivityKind.delivery => 4,
          SukoonLiveActivityKind.call => 4,
          SukoonLiveActivityKind.flight => 2,
          SukoonLiveActivityKind.timer => 0,
          SukoonLiveActivityKind.recording => -4,
        }, 'وقت شخصي');
      case SukoonIslandFocusMode.sleep:
      case SukoonIslandFocusMode.doNotDisturb:
        if (critical) {
          parts.add(
            SukoonIslandScorePart(
              component: SukoonIslandScoreComponent.context,
              points: 0,
              reasonAr: '${context.focusMode.labelAr} لا يحجب نشاطًا عاجلًا',
            ),
          );
        } else {
          add(
            context.focusMode == SukoonIslandFocusMode.sleep ? -30 : -40,
            '${context.focusMode.labelAr} — هدوء تام',
          );
        }
    }

    // Battery saver: sensor- and stream-heavy kinds step back.
    if (context.batterySaver) {
      add(switch (kind) {
        SukoonLiveActivityKind.workout => -8,
        SukoonLiveActivityKind.recording => -6,
        SukoonLiveActivityKind.music => -4,
        SukoonLiveActivityKind.flight => -4,
        SukoonLiveActivityKind.call => 0,
        SukoonLiveActivityKind.delivery => 0,
        SukoonLiveActivityKind.timer => 0,
      }, 'توفير البطارية');
      final double? level = context.batteryLevel;
      if (level != null &&
          level < 0.15 &&
          kind != SukoonLiveActivityKind.call) {
        add(-6, 'البطارية منخفضة جدًا');
      }
    }

    // Time phase.
    final SukoonIslandTimePhase phase = context.resolvedTimePhase;
    add(switch ((phase, kind)) {
      (SukoonIslandTimePhase.night, SukoonLiveActivityKind.workout) => -12,
      (SukoonIslandTimePhase.night, SukoonLiveActivityKind.music) => -6,
      (SukoonIslandTimePhase.night, SukoonLiveActivityKind.recording) => -6,
      (SukoonIslandTimePhase.night, SukoonLiveActivityKind.delivery) => -4,
      (SukoonIslandTimePhase.dawn, SukoonLiveActivityKind.workout) => 10,
      (SukoonIslandTimePhase.morning, SukoonLiveActivityKind.workout) => 10,
      (SukoonIslandTimePhase.morning, SukoonLiveActivityKind.timer) => 4,
      (SukoonIslandTimePhase.morning, SukoonLiveActivityKind.music) => 4,
      (SukoonIslandTimePhase.evening, SukoonLiveActivityKind.delivery) => 8,
      (SukoonIslandTimePhase.evening, SukoonLiveActivityKind.music) => 6,
      (SukoonIslandTimePhase.evening, SukoonLiveActivityKind.workout) => 4,
      _ => 0,
    }, 'وقت ${phase.labelAr}');

    // Place.
    add(switch ((context.locationTag, kind)) {
      (SukoonIslandLocationTag.gym, SukoonLiveActivityKind.workout) => 18,
      (SukoonIslandLocationTag.gym, SukoonLiveActivityKind.music) => 6,
      (SukoonIslandLocationTag.travel, SukoonLiveActivityKind.flight) => 20,
      (SukoonIslandLocationTag.travel, SukoonLiveActivityKind.delivery) => -6,
      (SukoonIslandLocationTag.commute, SukoonLiveActivityKind.flight) => 12,
      (SukoonIslandLocationTag.commute, SukoonLiveActivityKind.music) => 6,
      (SukoonIslandLocationTag.commute, SukoonLiveActivityKind.delivery) => 6,
      (SukoonIslandLocationTag.commute, SukoonLiveActivityKind.call) => 4,
      (SukoonIslandLocationTag.home, SukoonLiveActivityKind.delivery) => 8,
      (SukoonIslandLocationTag.home, SukoonLiveActivityKind.music) => 4,
      (SukoonIslandLocationTag.work, SukoonLiveActivityKind.timer) => 6,
      (SukoonIslandLocationTag.work, SukoonLiveActivityKind.recording) => 6,
      (SukoonIslandLocationTag.work, SukoonLiveActivityKind.music) => -4,
      (SukoonIslandLocationTag.outdoors, SukoonLiveActivityKind.workout) => 10,
      (SukoonIslandLocationTag.outdoors, SukoonLiveActivityKind.flight) => 4,
      _ => 0,
    }, 'في ${context.locationLabelAr}');

    if (parts.isEmpty) {
      parts.add(
        const SukoonIslandScorePart(
          component: SukoonIslandScoreComponent.context,
          points: 0,
          reasonAr: 'السياق محايد الآن',
        ),
      );
    }
    return parts;
  }

  // ----------------------------------------------------------------- rank

  /// Ranks activities best-first. Ties break by declared priority, then
  /// earliest start, then id — the same input always ranks the same way.
  List<SukoonIslandScore> rank(
    Iterable<SukoonLiveActivity> activities,
    SukoonIslandContext context,
  ) {
    final List<SukoonIslandScore> scored =
        activities.map((SukoonLiveActivity a) => score(a, context)).toList()
          ..sort((SukoonIslandScore a, SukoonIslandScore b) {
            final int byTotal = b.total.compareTo(a.total);
            if (byTotal != 0) return byTotal;
            final int byPriority = a.activity.priority.rank.compareTo(
              b.activity.priority.rank,
            );
            if (byPriority != 0) return byPriority;
            final DateTime? aStart = a.activity.startedAt;
            final DateTime? bStart = b.activity.startedAt;
            if (aStart != null && bStart != null) {
              final int byStart = aStart.compareTo(bStart);
              if (byStart != 0) return byStart;
            } else if (aStart != null) {
              return -1;
            } else if (bStart != null) {
              return 1;
            }
            return a.activity.id.compareTo(b.activity.id);
          });
    return List<SukoonIslandScore>.unmodifiable(scored);
  }

  /// The activity that should own the island right now, if any.
  SukoonLiveActivity? topActivity(
    Iterable<SukoonLiveActivity> activities,
    SukoonIslandContext context,
  ) => rank(activities, context).firstOrNull?.activity;

  /// Priority the queue should use for [activity] in [context], with the
  /// critical guard-rails (never demote critical, never invent one).
  SukoonActivityPriority effectivePriority(
    SukoonLiveActivity activity,
    SukoonIslandContext context,
  ) => score(activity, context).suggestedPriority;

  // ------------------------------------------------------- queue adapter

  /// Applies learning + context to the v18 queue: re-bands each
  /// activity's priority, auto-promotes the winner into the focused
  /// slot (pinning it unless the user pinned something themselves),
  /// demotes suppressed activities to low, and reports exactly what
  /// moved and why.
  ///
  /// Safe to call repeatedly (e.g. on every context change): declared
  /// priorities are remembered per activity id, so a demotion never
  /// compounds. Call [forgetActivity] when an id is reused for a truly
  /// new activity with a different declared priority.
  SukoonIslandScheduleDecision applyToQueue(
    SukoonIslandQueueController queue,
    SukoonIslandContext context, {
    bool pinTop = true,
    bool respectUserPin = true,
  }) {
    final List<SukoonLiveActivity> queued = queue.activities;
    final Set<String> visibleBefore = queue.visible
        .map((SukoonLiveActivity a) => a.id)
        .toSet();
    final String? primaryBefore = queue.primary?.id;

    // Remember declared priorities; forget ids that left the queue.
    final Set<String> liveIds = queued
        .map((SukoonLiveActivity a) => a.id)
        .toSet();
    _declaredPriority.removeWhere((String id, _) => !liveIds.contains(id));
    for (final SukoonLiveActivity a in queued) {
      _declaredPriority.putIfAbsent(a.id, () => a.priority);
    }

    // Score against declared priorities, not last round's verdicts.
    final List<SukoonLiveActivity> declared = queued
        .map(
          (SukoonLiveActivity a) =>
              a.copyWith(priority: _declaredPriority[a.id]),
        )
        .toList();
    final List<SukoonIslandScore> ranked = rank(declared, context);

    final List<String> promoted = <String>[];
    final List<String> demoted = <String>[];
    final List<String> suppressed = <String>[];
    for (final SukoonIslandScore s in ranked) {
      final SukoonLiveActivity current = queue.byId(s.activity.id)!;
      if (current.priority != s.suggestedPriority) {
        queue.update(current.copyWith(priority: s.suggestedPriority));
      }
      if (s.promotes) promoted.add(s.activity.id);
      if (s.demotes) demoted.add(s.activity.id);
      if (s.isSuppressed) suppressed.add(s.activity.id);
    }

    // Visible-set movement counts as promotion/demotion too.
    final Set<String> visibleAfter = queue.visible
        .map((SukoonLiveActivity a) => a.id)
        .toSet();
    for (final String id in visibleAfter.difference(visibleBefore)) {
      if (!promoted.contains(id)) promoted.add(id);
    }
    for (final String id in visibleBefore.difference(visibleAfter)) {
      if (liveIds.contains(id) && !demoted.contains(id)) demoted.add(id);
    }

    // Focus (and optionally pin) the best non-suppressed activity.
    final SukoonIslandScore? winner =
        ranked.where((SukoonIslandScore s) => !s.isSuppressed).firstOrNull ??
        ranked.firstOrNull;
    final String? userPin = queue.pinnedId;
    final bool hasUserPin =
        userPin != null &&
        userPin != _adapterPinnedId &&
        liveIds.contains(userPin);
    bool respectedUserPin = false;
    String? focusedId;
    if (winner != null) {
      if (respectUserPin && hasUserPin) {
        respectedUserPin = true;
        focusedId = userPin;
        queue.focus(userPin);
      } else if (pinTop) {
        _adapterPinnedId = winner.activity.id;
        queue.pin(winner.activity.id);
        focusedId = winner.activity.id;
      } else {
        if (_adapterPinnedId != null && queue.pinnedId == _adapterPinnedId) {
          queue.pin(null);
        }
        _adapterPinnedId = null;
        queue.focus(winner.activity.id);
        focusedId = winner.activity.id;
      }
    }

    if (winner != null &&
        primaryBefore != null &&
        winner.activity.id != primaryBefore &&
        !promoted.contains(winner.activity.id)) {
      promoted.add(winner.activity.id);
    }

    return SukoonIslandScheduleDecision(
      ranked: ranked,
      focusedId: focusedId,
      promotedIds: promoted,
      demotedIds: demoted,
      suppressedIds: suppressed,
      respectedUserPin: respectedUserPin,
    );
  }

  /// Forgets the remembered declared priority for [id] (id reuse).
  void forgetActivity(String id) => _declaredPriority.remove(id);

  /// Learns from the v18 queue's history: completions always count;
  /// removals count as dismissals only when [dismissOnRemoved] (a removal
  /// can also be the app tidying up). Each history entry is learned from
  /// exactly once, however often this is called. Returns how many new
  /// entries were folded into the profile.
  int ingestHistory(
    SukoonIslandQueueController queue, {
    bool dismissOnRemoved = false,
  }) {
    int learned = 0;
    for (final SukoonActivityHistoryEntry entry in queue.history) {
      final String key =
          '${entry.activity.id}|${entry.endedAt.toIso8601String()}|'
          '${entry.reason.name}';
      if (_learnedHistoryKeys.contains(key)) continue;
      final SukoonIslandInteraction? interaction = switch (entry.reason) {
        SukoonActivityEndReason.completed => SukoonIslandInteraction.completed,
        SukoonActivityEndReason.removed =>
          dismissOnRemoved ? SukoonIslandInteraction.dismissed : null,
        SukoonActivityEndReason.expired => null,
        SukoonActivityEndReason.replaced => null,
      };
      _learnedHistoryKeys.add(key);
      if (interaction == null) continue;
      profile.record(entry.activity.kind, interaction, at: entry.endedAt);
      learned++;
    }
    return learned;
  }

  // ---------------------------------------------------------- persistence

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'profile': profile.toJson(),
    'windows': windows
        .map((SukoonIslandScheduleWindow w) => w.toJson())
        .toList(),
    'weights': weights.toJson(),
  };

  factory SukoonIslandScheduler.fromJson(
    Map<String, Object?> json, {
    DateTime Function()? now,
  }) {
    final Object? rawProfile = json['profile'];
    final Object? rawWindows = json['windows'];
    final Object? rawWeights = json['weights'];
    return SukoonIslandScheduler(
      profile: rawProfile is Map
          ? SukoonIslandUsageProfile.fromJson(
              Map<String, Object?>.from(rawProfile),
              now: now,
            )
          : SukoonIslandUsageProfile(now: now),
      windows: rawWindows is List
          ? rawWindows
                .whereType<Map<Object?, Object?>>()
                .map(
                  (Map<Object?, Object?> w) =>
                      SukoonIslandScheduleWindow.fromJson(
                        Map<String, Object?>.from(w),
                      ),
                )
                .toList()
          : const <SukoonIslandScheduleWindow>[],
      weights: rawWeights is Map
          ? SukoonIslandSchedulerWeights.fromJson(
              Map<String, Object?>.from(rawWeights),
            )
          : const SukoonIslandSchedulerWeights(),
    );
  }
}

/// The «لماذا ظهر هذا أولًا؟» card: black-island surface, gold seed,
/// every score point listed with its Arabic reason. Matte hairlines,
/// no glow. RTL-safe; rows never overflow (reason text truncates).
class SukoonIslandScoreExplanationCard extends StatelessWidget {
  const SukoonIslandScoreExplanationCard({
    super.key,
    required this.score,
    this.contextSummaryAr,
  });

  final SukoonIslandScore score;

  /// Optional one-line context («المساء · القيادة · في البيت»).
  final String? contextSummaryAr;

  @override
  Widget build(BuildContext context) {
    final SukoonLiveActivity activity = score.activity;
    const Color ink = SukoonGlassColors.inkDark;
    final Color muted = ink.withValues(alpha: 0.62);
    return Semantics(
      container: true,
      label: 'شرح أولوية ${activity.title}: ${score.explanationAr}',
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 14),
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: sukoonGlassPetalRadius(28, Directionality.of(context)),
          border: Border.all(color: ink.withValues(alpha: 0.12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  activity.resolvedIcon,
                  size: 20,
                  color: activity.resolvedAccent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    activity.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SukoonGlassSeed(color: SukoonGlassColors.goldSoft),
                const SizedBox(width: 8),
                Text(
                  score.total.toStringAsFixed(0),
                  style: const TextStyle(
                    color: SukoonGlassColors.goldSoft,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (contextSummaryAr != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                contextSummaryAr!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
            const SizedBox(height: 10),
            for (final SukoonIslandScorePart part in score.parts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        part.reasonAr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      part.signedPointsAr,
                      style: TextStyle(
                        color: part.points > 0
                            ? SukoonGlassColors.sageSoft
                            : (part.points < 0
                                  ? const Color(0xFFD08A7A)
                                  : muted),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              score.isSuppressed
                  ? 'مؤجَّل بهدوء الآن — يبقى في القائمة دون إزعاج'
                  : 'الأولوية المقترحة: ${score.suggestedPriority.label}',
              style: const TextStyle(color: ink, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
