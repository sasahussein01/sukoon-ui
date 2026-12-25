// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v20 — the island learns your *week*, then suggests calmly.
///
/// v19 taught the island what matters in general: a per-kind affinity
/// from opens, dismissals and completions. v20 adds the missing axis —
/// *when in the week*. [SukoonIslandWeeklyPattern] learns an affinity
/// for every activity kind × weekday (1 = Monday … 7 = Sunday) ×
/// [SukoonIslandTimePhase] slot, with the same gentle half-life decay
/// as v19, so «workout on Monday evenings» and «music on Friday
/// mornings» become separate, honest signals instead of one average.
///
/// [SukoonIslandProactiveScheduler] turns that pattern into a small
/// number of ranked [SukoonIslandProactiveSuggestion]s for the next
/// day or week. Every suggestion explains itself in Arabic from the
/// actual evidence («عادةً تتمرّن مساء الاثنين — تكرّر 4 مرات»), quiet
/// hours are never crossed, weak evidence stays silent below a
/// confidence floor, and a per-day cap keeps proactivity calm rather
/// than nagging. Nothing here notifies anyone by itself: the app
/// decides what an accepted suggestion does.
///
/// Everything is deterministic pure logic (inject the clock, get the
/// same answer), persists through `toJson`/`fromJson`, and renders in
/// the house identity: frosted calm, black island, petal corner, one
/// subtle gold seed, **no glow**. Arabic-first, full RTL.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../icons.dart' show Icons;
import '../glass/sukoon_glass_tokens.dart';
import '../v18/sukoon_island_multi_v18.dart';
import '../v19/sukoon_island_learning_v19.dart';

/// Full Arabic weekday names, Monday first (index 0 = weekday 1).
const List<String> sukoonIslandWeekdayLabelsAr = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// Short Arabic weekday names for tight grids, Monday first.
const List<String> sukoonIslandWeekdayShortLabelsAr = <String>[
  'اثنين',
  'ثلاثاء',
  'أربعاء',
  'خميس',
  'جمعة',
  'سبت',
  'أحد',
];

/// Full Arabic label for a [DateTime.weekday] value (1–7).
String sukoonIslandWeekdayLabelAr(int weekday) =>
    sukoonIslandWeekdayLabelsAr[(weekday - 1).clamp(0, 6)];

/// Arabic presentation helpers for activity kinds in weekly contexts.
extension SukoonIslandKindWeeklyAr on SukoonLiveActivityKind {
  /// Short Arabic noun («تمرين», «موسيقى»…).
  String get labelAr => switch (this) {
    SukoonLiveActivityKind.music => 'موسيقى',
    SukoonLiveActivityKind.delivery => 'توصيل',
    SukoonLiveActivityKind.timer => 'مؤقّت',
    SukoonLiveActivityKind.call => 'مكالمة',
    SukoonLiveActivityKind.workout => 'تمرين',
    SukoonLiveActivityKind.flight => 'رحلة',
    SukoonLiveActivityKind.recording => 'تسجيل',
  };

  /// Present-tense Arabic verb phrase for honest routine sentences:
  /// «عادةً تتمرّن مساء الاثنين».
  String get habitAr => switch (this) {
    SukoonLiveActivityKind.music => 'تستمع إلى الموسيقى',
    SukoonLiveActivityKind.delivery => 'يصل إليك توصيل',
    SukoonLiveActivityKind.timer => 'تستخدم المؤقّت',
    SukoonLiveActivityKind.call => 'تُجري مكالمة',
    SukoonLiveActivityKind.workout => 'تتمرّن',
    SukoonLiveActivityKind.flight => 'تسافر',
    SukoonLiveActivityKind.recording => 'تُسجّل',
  };

  /// Calm matte icon for dark island surfaces.
  IconData get weeklyIcon => switch (this) {
    SukoonLiveActivityKind.music => Icons.music_note_rounded,
    SukoonLiveActivityKind.delivery => Icons.delivery_dining_rounded,
    SukoonLiveActivityKind.timer => Icons.timer_outlined,
    SukoonLiveActivityKind.call => Icons.call_rounded,
    SukoonLiveActivityKind.workout => Icons.directions_run_rounded,
    SukoonLiveActivityKind.flight => Icons.flight_rounded,
    SukoonLiveActivityKind.recording => Icons.mic_rounded,
  };

  /// Calm per-kind accent for dark surfaces. Matte, never neon.
  Color get weeklyAccent => switch (this) {
    SukoonLiveActivityKind.music => SukoonGlassColors.goldSoft,
    SukoonLiveActivityKind.delivery => SukoonGlassColors.sageSoft,
    SukoonLiveActivityKind.timer => SukoonGlassColors.sageSoft,
    SukoonLiveActivityKind.call => SukoonGlassColors.sageSoft,
    SukoonLiveActivityKind.workout => const Color(0xFFB7C9A8),
    SukoonLiveActivityKind.flight => const Color(0xFFA8BCC9),
    SukoonLiveActivityKind.recording => const Color(0xFFD08A7A),
  };
}

/// Weekly presentation helpers for [SukoonIslandTimePhase].
extension SukoonIslandPhaseWeeklyAr on SukoonIslandTimePhase {
  /// One-word Arabic label for grid headers («مساء»).
  String get shortLabelAr => switch (this) {
    SukoonIslandTimePhase.dawn => 'فجر',
    SukoonIslandTimePhase.morning => 'صباح',
    SukoonIslandTimePhase.midday => 'ظهيرة',
    SukoonIslandTimePhase.afternoon => 'عصر',
    SukoonIslandTimePhase.evening => 'مساء',
    SukoonIslandTimePhase.night => 'ليل',
  };

  /// Adverbial Arabic form for routine sentences («مساء الاثنين»).
  String get adverbAr => shortLabelAr;

  /// A representative hour inside this phase, used to place a
  /// proactive suggestion on a concrete clock time. Night maps to
  /// 23:00 of the same weekday, so a «Monday night» routine learned
  /// after midnight still suggests on Monday night.
  int get representativeHour => switch (this) {
    SukoonIslandTimePhase.dawn => 5,
    SukoonIslandTimePhase.morning => 8,
    SukoonIslandTimePhase.midday => 13,
    SukoonIslandTimePhase.afternoon => 16,
    SukoonIslandTimePhase.evening => 19,
    SukoonIslandTimePhase.night => 23,
  };
}

/// Learned evidence for one kind in one weekly slot
/// (weekday × time phase).
///
/// Raw [interactions] are kept forever (for honest «تكرّر N مرات»
/// explanations and persistence); the decayed positive/negative
/// weights fade with a half-life so a routine abandoned two months
/// ago stops outvoting this month's. Opens count +1, completions
/// +1.6 (finishing is the strongest «this matters» signal), and
/// dismissals count against the slot.
@immutable
class SukoonIslandWeeklyCell {
  const SukoonIslandWeeklyCell({
    required this.weekday,
    required this.phase,
    this.decayedPositive = 0,
    this.decayedNegative = 0,
    this.interactions = 0,
    this.lastInteractionAt,
  }) : assert(weekday >= 1 && weekday <= 7);

  /// 1 = Monday … 7 = Sunday, as in [DateTime.weekday].
  final int weekday;
  final SukoonIslandTimePhase phase;

  /// Decayed weight of opens/completions in this slot.
  final double decayedPositive;

  /// Decayed weight of dismissals in this slot.
  final double decayedNegative;

  /// Raw interaction count ever recorded in this slot.
  final int interactions;

  final DateTime? lastInteractionAt;

  String get weekdayLabelAr => sukoonIslandWeekdayLabelAr(weekday);

  /// This cell with decay materialised up to [at].
  SukoonIslandWeeklyCell decayedTo(DateTime at, Duration halfLife) {
    final DateTime? last = lastInteractionAt;
    if (last == null) return this;
    final double f = SukoonIslandKindUsage.decayFactor(
      at.difference(last),
      halfLife,
    );
    if (f == 1) return this;
    return SukoonIslandWeeklyCell(
      weekday: weekday,
      phase: phase,
      decayedPositive: decayedPositive * f,
      decayedNegative: decayedNegative * f,
      interactions: interactions,
      // Snapshot as of [at]: reading at [at] must not decay twice.
      lastInteractionAt: at,
    );
  }

  /// Records one interaction at [at]: decay first, then add the new
  /// signal at full weight.
  SukoonIslandWeeklyCell record(
    SukoonIslandInteraction interaction,
    DateTime at,
    Duration halfLife,
  ) {
    final SukoonIslandWeeklyCell d = decayedTo(at, halfLife);
    final double positive = switch (interaction) {
      SukoonIslandInteraction.opened => 1,
      SukoonIslandInteraction.completed => 1.6,
      SukoonIslandInteraction.dismissed => 0,
    };
    final double negative = interaction == SukoonIslandInteraction.dismissed
        ? 1.3
        : 0;
    return SukoonIslandWeeklyCell(
      weekday: weekday,
      phase: phase,
      decayedPositive: d.decayedPositive + positive,
      decayedNegative: d.decayedNegative + negative,
      interactions: d.interactions + 1,
      lastInteractionAt: at,
    );
  }

  /// Decayed evidence total at [at] (how much recent signal we hold).
  double evidenceAt(DateTime at, Duration halfLife) {
    final SukoonIslandWeeklyCell d = decayedTo(at, halfLife);
    return d.decayedPositive + d.decayedNegative;
  }

  /// How much to trust [affinityAt]: 0 with no evidence, →1 as recent
  /// interactions in this exact slot accumulate.
  double confidenceAt(DateTime at, Duration halfLife) {
    final double e = evidenceAt(at, halfLife);
    return e / (e + 3);
  }

  /// Slot affinity at [at], −1 (always dismissed here) … 1 (always
  /// opened/completed here). The +2 prior keeps a single interaction
  /// modest; repetition in the same slot is what raises it.
  double affinityAt(DateTime at, Duration halfLife) {
    final SukoonIslandWeeklyCell d = decayedTo(at, halfLife);
    final double total = d.decayedPositive + d.decayedNegative;
    if (total <= 0) return 0;
    return ((d.decayedPositive - d.decayedNegative) / (total + 2)).clamp(
      -1.0,
      1.0,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'weekday': weekday,
    'phase': phase.name,
    'decayedPositive': decayedPositive,
    'decayedNegative': decayedNegative,
    'interactions': interactions,
    'lastInteractionAt': lastInteractionAt?.toIso8601String(),
  };

  factory SukoonIslandWeeklyCell.fromJson(Map<String, Object?> json) {
    double asDouble(Object? v) => v is num ? v.toDouble() : 0;
    final Object? rawWeekday = json['weekday'];
    final Object? rawInteractions = json['interactions'];
    final Object? last = json['lastInteractionAt'];
    return SukoonIslandWeeklyCell(
      weekday: rawWeekday is num ? rawWeekday.toInt().clamp(1, 7) : 1,
      phase:
          SukoonIslandTimePhase.values
              .where((SukoonIslandTimePhase p) => p.name == json['phase'])
              .firstOrNull ??
          SukoonIslandTimePhase.morning,
      decayedPositive: math.max(0, asDouble(json['decayedPositive'])),
      decayedNegative: math.max(0, asDouble(json['decayedNegative'])),
      interactions: rawInteractions is num
          ? math.max(0, rawInteractions.toInt())
          : 0,
      lastInteractionAt: last is String ? DateTime.tryParse(last) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandWeeklyCell &&
      other.weekday == weekday &&
      other.phase == phase &&
      other.decayedPositive == decayedPositive &&
      other.decayedNegative == decayedNegative &&
      other.interactions == interactions &&
      other.lastInteractionAt == lastInteractionAt;

  @override
  int get hashCode => Object.hash(
    weekday,
    phase,
    decayedPositive,
    decayedNegative,
    interactions,
    lastInteractionAt,
  );
}

/// One scored weekly slot for one kind: the unit of «your routines».
@immutable
class SukoonIslandWeeklySlot {
  const SukoonIslandWeeklySlot({
    required this.kind,
    required this.weekday,
    required this.phase,
    required this.affinity,
    required this.confidence,
    required this.evidence,
    required this.interactions,
  });

  final SukoonLiveActivityKind kind;

  /// 1 = Monday … 7 = Sunday.
  final int weekday;
  final SukoonIslandTimePhase phase;

  /// −1…1 learned affinity for this exact slot.
  final double affinity;

  /// 0…1 trust in [affinity] from recent evidence volume.
  final double confidence;

  /// Decayed evidence weight behind this slot.
  final double evidence;

  /// Raw interactions ever recorded in this slot.
  final int interactions;

  /// Ranking score: a loved slot we barely know about ranks below a
  /// liked slot we know well.
  double get score => affinity * confidence;

  String get weekdayLabelAr => sukoonIslandWeekdayLabelAr(weekday);

  /// «مساء الاثنين»
  String get whenAr => '${phase.adverbAr} $weekdayLabelAr';

  /// Honest Arabic routine sentence from the actual evidence:
  /// «عادةً تتمرّن مساء الاثنين — تكرّر 4 مرات في الأسابيع الأخيرة».
  String get routineAr {
    final String base = 'عادةً ${kind.habitAr} $whenAr';
    if (interactions < 2) return base;
    return '$base — تكرّر $interactions مرات في الأسابيع الأخيرة';
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandWeeklySlot &&
      other.kind == kind &&
      other.weekday == weekday &&
      other.phase == phase &&
      other.affinity == affinity &&
      other.confidence == confidence &&
      other.evidence == evidence &&
      other.interactions == interactions;

  @override
  int get hashCode => Object.hash(
    kind,
    weekday,
    phase,
    affinity,
    confidence,
    evidence,
    interactions,
  );

  @override
  String toString() =>
      'SukoonIslandWeeklySlot(${kind.name}, $whenAr, '
      'affinity: ${affinity.toStringAsFixed(2)}, '
      'confidence: ${confidence.toStringAsFixed(2)})';
}

/// What the island has learned about *when in the week* each kind
/// matters to this user.
///
/// Feed it from the island's own callbacks with the interaction's
/// timestamp — [record] buckets it into weekday × time phase — or
/// replay stored history at startup. Persist [toJson] wherever the
/// app keeps preferences; restore with
/// [SukoonIslandWeeklyPattern.fromJson]. The clock is injectable so
/// tests (and replays) are fully deterministic.
///
/// The default half-life is four weeks: a weekly routine needs a few
/// repetitions to be believed, and a routine abandoned for a month
/// should quietly stop being suggested.
class SukoonIslandWeeklyPattern extends ChangeNotifier {
  SukoonIslandWeeklyPattern({
    this.halfLife = const Duration(days: 28),
    DateTime Function()? now,
    Map<SukoonLiveActivityKind, List<SukoonIslandWeeklyCell>>? initial,
  }) : _now = now ?? DateTime.now {
    if (initial != null) {
      for (final MapEntry<SukoonLiveActivityKind, List<SukoonIslandWeeklyCell>>
          e
          in initial.entries) {
        for (final SukoonIslandWeeklyCell cell in e.value) {
          _cells.putIfAbsent(
            e.key,
            () => <int, SukoonIslandWeeklyCell>{},
          )[_key(cell.weekday, cell.phase)] = cell;
        }
      }
    }
  }

  /// How fast old weekly habits fade (four weeks by default).
  final Duration halfLife;
  final DateTime Function() _now;
  final Map<SukoonLiveActivityKind, Map<int, SukoonIslandWeeklyCell>> _cells =
      <SukoonLiveActivityKind, Map<int, SukoonIslandWeeklyCell>>{};

  static int _key(int weekday, SukoonIslandTimePhase phase) =>
      weekday * 10 + phase.index;

  /// Raw interactions ever recorded, across all kinds and slots.
  int get totalInteractions => _cells.values.fold(
    0,
    (int sum, Map<int, SukoonIslandWeeklyCell> bySlot) =>
        sum +
        bySlot.values.fold(
          0,
          (int s, SukoonIslandWeeklyCell c) => s + c.interactions,
        ),
  );

  int interactionsFor(SukoonLiveActivityKind kind) =>
      (_cells[kind]?.values ?? const <SukoonIslandWeeklyCell>[]).fold(
        0,
        (int s, SukoonIslandWeeklyCell c) => s + c.interactions,
      );

  /// The learned cell for one slot, or an empty cell when nothing
  /// was ever recorded there.
  SukoonIslandWeeklyCell cellFor(
    SukoonLiveActivityKind kind,
    int weekday,
    SukoonIslandTimePhase phase,
  ) =>
      _cells[kind]?[_key(weekday, phase)] ??
      SukoonIslandWeeklyCell(weekday: weekday, phase: phase);

  /// All non-empty cells for [kind] (unmodifiable, slot order).
  List<SukoonIslandWeeklyCell> cellsFor(SukoonLiveActivityKind kind) {
    final List<SukoonIslandWeeklyCell> cells =
        (_cells[kind]?.values ?? const <SukoonIslandWeeklyCell>[]).toList()
          ..sort((SukoonIslandWeeklyCell a, SukoonIslandWeeklyCell b) {
            final int byDay = a.weekday.compareTo(b.weekday);
            return byDay != 0 ? byDay : a.phase.index.compareTo(b.phase.index);
          });
    return List<SukoonIslandWeeklyCell>.unmodifiable(cells);
  }

  /// Records one timestamped interaction. The weekday and time phase
  /// are taken from [at] (default: the injected clock), so replaying
  /// history teaches the same pattern as living it.
  void record(
    SukoonLiveActivityKind kind,
    SukoonIslandInteraction interaction, {
    DateTime? at,
  }) {
    final DateTime when = at ?? _now();
    final SukoonIslandTimePhase phase = SukoonIslandTimePhase.fromDateTime(
      when,
    );
    final Map<int, SukoonIslandWeeklyCell> bySlot = _cells.putIfAbsent(
      kind,
      () => <int, SukoonIslandWeeklyCell>{},
    );
    final int key = _key(when.weekday, phase);
    bySlot[key] =
        (bySlot[key] ??
                SukoonIslandWeeklyCell(weekday: when.weekday, phase: phase))
            .record(interaction, when, halfLife);
    notifyListeners();
  }

  void recordOpen(SukoonLiveActivityKind kind, {DateTime? at}) =>
      record(kind, SukoonIslandInteraction.opened, at: at);

  void recordDismiss(SukoonLiveActivityKind kind, {DateTime? at}) =>
      record(kind, SukoonIslandInteraction.dismissed, at: at);

  void recordComplete(SukoonLiveActivityKind kind, {DateTime? at}) =>
      record(kind, SukoonIslandInteraction.completed, at: at);

  /// Affinity of [kind] in the slot containing [at] (its weekday and
  /// time phase), −1…1. This is the «does Monday evening mean
  /// workout for this user?» reading.
  double affinityAt(SukoonLiveActivityKind kind, DateTime at) => cellFor(
    kind,
    at.weekday,
    SukoonIslandTimePhase.fromDateTime(at),
  ).affinityAt(at, halfLife);

  /// Confidence in [affinityAt] for the slot containing [at], 0…1.
  double confidenceAt(SukoonLiveActivityKind kind, DateTime at) => cellFor(
    kind,
    at.weekday,
    SukoonIslandTimePhase.fromDateTime(at),
  ).confidenceAt(at, halfLife);

  /// Overall confidence that we know [kind]'s weekly rhythm at [at]
  /// (default: the injected clock), from its total decayed evidence
  /// across all slots. 0 = never seen, →1 = a well-observed rhythm.
  double confidenceFor(SukoonLiveActivityKind kind, {DateTime? at}) {
    final DateTime when = at ?? _now();
    final double e = cellsFor(kind).fold(
      0.0,
      (double s, SukoonIslandWeeklyCell c) => s + c.evidenceAt(when, halfLife),
    );
    return e / (e + 6);
  }

  /// Overall pattern confidence at the injected clock: the mean
  /// [confidenceFor] over kinds with any recorded evidence.
  double get confidence {
    final List<SukoonLiveActivityKind> seen = SukoonLiveActivityKind.values
        .where((SukoonLiveActivityKind k) => interactionsFor(k) > 0)
        .toList();
    if (seen.isEmpty) return 0;
    return seen.fold(
          0.0,
          (double s, SukoonLiveActivityKind k) => s + confidenceFor(k),
        ) /
        seen.length;
  }

  SukoonIslandWeeklySlot _slot(
    SukoonLiveActivityKind kind,
    SukoonIslandWeeklyCell cell,
    DateTime at,
  ) => SukoonIslandWeeklySlot(
    kind: kind,
    weekday: cell.weekday,
    phase: cell.phase,
    affinity: cell.affinityAt(at, halfLife),
    confidence: cell.confidenceAt(at, halfLife),
    evidence: cell.evidenceAt(at, halfLife),
    interactions: cell.interactions,
  );

  static int _compareSlots(SukoonIslandWeeklySlot a, SukoonIslandWeeklySlot b) {
    final int byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final int byAffinity = b.affinity.compareTo(a.affinity);
    if (byAffinity != 0) return byAffinity;
    final int byKind = a.kind.name.compareTo(b.kind.name);
    if (byKind != 0) return byKind;
    final int byDay = a.weekday.compareTo(b.weekday);
    return byDay != 0 ? byDay : a.phase.index.compareTo(b.phase.index);
  }

  /// The strongest positively-learned slots for [kind] at [at]
  /// (default: the injected clock), best first. Slots the user
  /// dismisses in never appear here — a routine is something they
  /// actually do. Ties break deterministically.
  List<SukoonIslandWeeklySlot> strongestSlots(
    SukoonLiveActivityKind kind, {
    DateTime? at,
    int limit = 3,
    double minConfidence = 0,
  }) {
    final DateTime when = at ?? _now();
    final List<SukoonIslandWeeklySlot> slots =
        cellsFor(kind)
            .map((SukoonIslandWeeklyCell c) => _slot(kind, c, when))
            .where(
              (SukoonIslandWeeklySlot s) =>
                  s.affinity > 0 && s.confidence >= minConfidence,
            )
            .toList()
          ..sort(_compareSlots);
    return List<SukoonIslandWeeklySlot>.unmodifiable(
      slots.take(math.max(0, limit)),
    );
  }

  /// The user's top routines across all kinds at [at] (default: the
  /// injected clock), best first — the «إيقاعك الأسبوعي» list.
  List<SukoonIslandWeeklySlot> topRoutines({
    DateTime? at,
    int limit = 5,
    double minConfidence = 0,
  }) {
    final DateTime when = at ?? _now();
    final List<SukoonIslandWeeklySlot> slots = <SukoonIslandWeeklySlot>[
      for (final SukoonLiveActivityKind kind in SukoonLiveActivityKind.values)
        ...strongestSlots(
          kind,
          at: when,
          limit: 42,
          minConfidence: minConfidence,
        ),
    ]..sort(_compareSlots);
    return List<SukoonIslandWeeklySlot>.unmodifiable(
      slots.take(math.max(0, limit)),
    );
  }

  /// Heatmap data for [kind] at [at] (default: the injected clock):
  /// 7 rows (Monday…Sunday) × 6 columns ([SukoonIslandTimePhase]
  /// order), each value 0…1 relative to the kind's strongest slot
  /// (which is exactly 1). Dismissed/empty slots are 0. Relative
  /// scaling keeps a light-but-real routine visible next to a heavy
  /// one; use [affinityAt] when absolute strength matters.
  List<List<double>> heatmapFor(SukoonLiveActivityKind kind, {DateTime? at}) {
    final DateTime when = at ?? _now();
    final List<List<double>> raw = List<List<double>>.generate(
      7,
      (int day) =>
          List<double>.generate(SukoonIslandTimePhase.values.length, (int p) {
            final SukoonIslandWeeklyCell cell = cellFor(
              kind,
              day + 1,
              SukoonIslandTimePhase.values[p],
            );
            final double affinity = cell.affinityAt(when, halfLife);
            if (affinity <= 0) return 0;
            return affinity * cell.confidenceAt(when, halfLife);
          }),
    );
    double maxValue = 0;
    for (final List<double> row in raw) {
      for (final double v in row) {
        if (v > maxValue) maxValue = v;
      }
    }
    if (maxValue <= 0) return raw;
    return <List<double>>[
      for (final List<double> row in raw)
        <double>[for (final double v in row) v / maxValue],
    ];
  }

  /// Materialises decay up to [at] in place (raw counts are kept).
  /// Readings are identical before and after; this only keeps
  /// persisted numbers small and current.
  void decayAll({DateTime? at}) {
    final DateTime when = at ?? _now();
    bool changed = false;
    for (final Map<int, SukoonIslandWeeklyCell> bySlot in _cells.values) {
      for (final int key in bySlot.keys.toList()) {
        final SukoonIslandWeeklyCell decayed = bySlot[key]!.decayedTo(
          when,
          halfLife,
        );
        if (decayed != bySlot[key]) {
          bySlot[key] = decayed;
          changed = true;
        }
      }
    }
    if (changed) notifyListeners();
  }

  /// Forgets one kind's weekly pattern, or everything when [kind] is
  /// omitted. The user can always ask the island to stop having
  /// learned their rhythm.
  void reset([SukoonLiveActivityKind? kind]) {
    if (kind == null) {
      if (_cells.isEmpty) return;
      _cells.clear();
    } else if (_cells.remove(kind) == null) {
      return;
    }
    notifyListeners();
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'halfLifeDays': halfLife.inMicroseconds / Duration.microsecondsPerDay,
    'cells': <String, Object?>{
      for (final SukoonLiveActivityKind kind in SukoonLiveActivityKind.values)
        if (cellsFor(kind).isNotEmpty)
          kind.name: <Map<String, Object?>>[
            for (final SukoonIslandWeeklyCell c in cellsFor(kind)) c.toJson(),
          ],
    },
  };

  /// Restores a pattern. Unknown kind/phase names are ignored, so a
  /// pattern written by a newer version never crashes an older build.
  factory SukoonIslandWeeklyPattern.fromJson(
    Map<String, Object?> json, {
    DateTime Function()? now,
    Duration? halfLife,
  }) {
    final Map<SukoonLiveActivityKind, List<SukoonIslandWeeklyCell>> initial =
        <SukoonLiveActivityKind, List<SukoonIslandWeeklyCell>>{};
    final Object? rawCells = json['cells'];
    if (rawCells is Map) {
      for (final MapEntry<Object?, Object?> e in rawCells.entries) {
        final SukoonLiveActivityKind? kind = SukoonLiveActivityKind.values
            .where((SukoonLiveActivityKind k) => k.name == e.key)
            .firstOrNull;
        if (kind == null || e.value is! List) continue;
        initial[kind] = <SukoonIslandWeeklyCell>[
          for (final Object? raw in e.value! as List<Object?>)
            if (raw is Map)
              SukoonIslandWeeklyCell.fromJson(Map<String, Object?>.from(raw)),
        ];
      }
    }
    final Object? rawHalfLife = json['halfLifeDays'];
    return SukoonIslandWeeklyPattern(
      halfLife:
          halfLife ??
          (rawHalfLife is num && rawHalfLife > 0
              ? Duration(
                  microseconds: (rawHalfLife * Duration.microsecondsPerDay)
                      .round(),
                )
              : const Duration(days: 28)),
      now: now,
      initial: initial,
    );
  }
}

/// One calm proactive suggestion: «at this time, this kind, because
/// your own weeks say so». Immutable; the app decides what accepting
/// it does (start the activity, open a screen, schedule a reminder).
@immutable
class SukoonIslandProactiveSuggestion {
  const SukoonIslandProactiveSuggestion({
    required this.kind,
    required this.suggestedAt,
    required this.reasonAr,
    required this.confidence,
    this.affinity = 0,
  }) : assert(confidence >= 0 && confidence <= 1);

  final SukoonLiveActivityKind kind;

  /// When the suggestion is for (a concrete future clock time).
  final DateTime suggestedAt;

  /// Honest Arabic explanation built from the actual evidence,
  /// e.g. «عادةً تتمرّن مساء الاثنين — تكرّر 4 مرات في الأسابيع الأخيرة».
  final String reasonAr;

  /// 0…1 trust in the underlying weekly slot.
  final double confidence;

  /// −1…1 learned affinity of the underlying weekly slot.
  final double affinity;

  int get weekday => suggestedAt.weekday;
  SukoonIslandTimePhase get phase =>
      SukoonIslandTimePhase.fromDateTime(suggestedAt);
  String get weekdayLabelAr => sukoonIslandWeekdayLabelAr(weekday);

  /// «تمرين · مساء الاثنين»
  String get titleAr => '${kind.labelAr} · ${phase.adverbAr} $weekdayLabelAr';

  /// «الاثنين 19:00» — 24-hour clock, no locale guessing.
  String get timeAr {
    final String hh = suggestedAt.hour.toString().padLeft(2, '0');
    final String mm = suggestedAt.minute.toString().padLeft(2, '0');
    return '$weekdayLabelAr $hh:$mm';
  }

  /// Ranking score used by the scheduler.
  double get score => affinity * confidence;

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.name,
    'suggestedAt': suggestedAt.toIso8601String(),
    'reasonAr': reasonAr,
    'confidence': confidence,
    'affinity': affinity,
  };

  factory SukoonIslandProactiveSuggestion.fromJson(Map<String, Object?> json) {
    double asDouble(Object? v) => v is num ? v.toDouble() : 0;
    final Object? rawAt = json['suggestedAt'];
    return SukoonIslandProactiveSuggestion(
      kind:
          SukoonLiveActivityKind.values
              .where((SukoonLiveActivityKind k) => k.name == json['kind'])
              .firstOrNull ??
          SukoonLiveActivityKind.timer,
      suggestedAt:
          (rawAt is String ? DateTime.tryParse(rawAt) : null) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      reasonAr: json['reasonAr'] as String? ?? '',
      confidence: asDouble(json['confidence']).clamp(0.0, 1.0),
      affinity: asDouble(json['affinity']).clamp(-1.0, 1.0),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonIslandProactiveSuggestion &&
      other.kind == kind &&
      other.suggestedAt == suggestedAt &&
      other.reasonAr == reasonAr &&
      other.confidence == confidence &&
      other.affinity == affinity;

  @override
  int get hashCode =>
      Object.hash(kind, suggestedAt, reasonAr, confidence, affinity);

  @override
  String toString() =>
      'SukoonIslandProactiveSuggestion(${kind.name}, $timeAr, '
      'confidence: ${confidence.toStringAsFixed(2)})';
}

/// Turns a [SukoonIslandWeeklyPattern] into a few ranked, explained
/// proactive suggestions — and otherwise stays silent.
///
/// Guardrails, all deterministic with an injected clock:
///  * a slot must clear [minConfidence] (weak evidence never nags);
///  * suggestions never land inside [quietHours] (default 23:00–07:00,
///    pass `null` to disable, or your own window);
///  * at most [maxPerDay] suggestions per calendar day and at most
///    [maxPerKindPerDay] per kind per day, strongest first;
///  * only future slots inside the horizon are suggested, each at
///    its phase's representative hour.
class SukoonIslandProactiveScheduler {
  SukoonIslandProactiveScheduler({
    required this.pattern,
    this.quietHours = const SukoonIslandScheduleWindow.quietHours(),
    this.minConfidence = 0.35,
    this.maxPerDay = 2,
    this.maxPerKindPerDay = 1,
    this.kinds,
    DateTime Function()? now,
  }) : assert(minConfidence >= 0 && minConfidence <= 1),
       assert(maxPerDay >= 0),
       assert(maxPerKindPerDay >= 0),
       _now = now ?? DateTime.now;

  final SukoonIslandWeeklyPattern pattern;

  /// Window suggestions must avoid; `null` disables quiet hours.
  final SukoonIslandScheduleWindow? quietHours;

  /// Confidence floor for a slot to be suggested at all.
  final double minConfidence;

  /// Calm cap: suggestions per calendar day.
  final int maxPerDay;

  /// Calm cap: suggestions per kind per calendar day.
  final int maxPerKindPerDay;

  /// Kinds eligible for proactive suggestions; `null` means all.
  /// (Many apps exclude [SukoonLiveActivityKind.call] here.)
  final Set<SukoonLiveActivityKind>? kinds;

  final DateTime Function() _now;

  /// Whether [at] falls inside the configured quiet hours.
  bool isQuietAt(DateTime at) => quietHours?.contains(at) ?? false;

  /// Ranked suggestions in `(from, from + horizon]`, strongest
  /// first (score, then earliest, then kind name — always the same
  /// order for the same pattern and clock). [from] defaults to the
  /// injected clock.
  List<SukoonIslandProactiveSuggestion> suggestions({
    DateTime? from,
    Duration horizon = const Duration(hours: 24),
    int? maxSuggestions,
  }) {
    final DateTime start = from ?? _now();
    if (horizon <= Duration.zero || maxPerDay == 0) {
      return const <SukoonIslandProactiveSuggestion>[];
    }
    final DateTime end = start.add(horizon);
    final List<SukoonIslandProactiveSuggestion> candidates =
        <SukoonIslandProactiveSuggestion>[];

    // Walk every calendar day the horizon touches; each learned slot
    // on that weekday becomes one candidate at its phase hour.
    DateTime day = DateTime(start.year, start.month, start.day);
    final DateTime lastDay = DateTime(end.year, end.month, end.day);
    while (!day.isAfter(lastDay)) {
      for (final SukoonLiveActivityKind kind in SukoonLiveActivityKind.values) {
        if (kinds != null && !kinds!.contains(kind)) continue;
        for (final SukoonIslandTimePhase phase
            in SukoonIslandTimePhase.values) {
          final DateTime at = DateTime(
            day.year,
            day.month,
            day.day,
            phase.representativeHour,
          );
          if (!at.isAfter(start) || at.isAfter(end)) continue;
          if (isQuietAt(at)) continue;
          final SukoonIslandWeeklyCell cell = pattern.cellFor(
            kind,
            day.weekday,
            phase,
          );
          if (cell.interactions == 0) continue;
          final double confidence = cell.confidenceAt(at, pattern.halfLife);
          if (confidence < minConfidence) continue;
          final double affinity = cell.affinityAt(at, pattern.halfLife);
          if (affinity <= 0) continue;
          final SukoonIslandWeeklySlot slot = SukoonIslandWeeklySlot(
            kind: kind,
            weekday: day.weekday,
            phase: phase,
            affinity: affinity,
            confidence: confidence,
            evidence: cell.evidenceAt(at, pattern.halfLife),
            interactions: cell.interactions,
          );
          candidates.add(
            SukoonIslandProactiveSuggestion(
              kind: kind,
              suggestedAt: at,
              reasonAr: slot.routineAr,
              confidence: confidence,
              affinity: affinity,
            ),
          );
        }
      }
      day = DateTime(day.year, day.month, day.day + 1);
    }

    candidates.sort((
      SukoonIslandProactiveSuggestion a,
      SukoonIslandProactiveSuggestion b,
    ) {
      final int byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      final int byTime = a.suggestedAt.compareTo(b.suggestedAt);
      if (byTime != 0) return byTime;
      return a.kind.name.compareTo(b.kind.name);
    });

    // Apply the calm caps in ranked order, so a capped-out day keeps
    // its strongest suggestions, not merely its earliest.
    final List<SukoonIslandProactiveSuggestion> kept =
        <SukoonIslandProactiveSuggestion>[];
    final Map<String, int> perDay = <String, int>{};
    final Map<String, int> perKindDay = <String, int>{};
    for (final SukoonIslandProactiveSuggestion s in candidates) {
      final String dayKey =
          '${s.suggestedAt.year}-${s.suggestedAt.month}-${s.suggestedAt.day}';
      final String kindKey = '$dayKey:${s.kind.name}';
      if ((perDay[dayKey] ?? 0) >= maxPerDay) continue;
      if ((perKindDay[kindKey] ?? 0) >= maxPerKindPerDay) continue;
      perDay[dayKey] = (perDay[dayKey] ?? 0) + 1;
      perKindDay[kindKey] = (perKindDay[kindKey] ?? 0) + 1;
      kept.add(s);
      if (maxSuggestions != null && kept.length >= maxSuggestions) break;
    }
    return List<SukoonIslandProactiveSuggestion>.unmodifiable(kept);
  }

  /// Ranked suggestions for the next 24 hours from [from].
  List<SukoonIslandProactiveSuggestion> next24h({DateTime? from}) =>
      suggestions(from: from);

  /// Ranked suggestions for the next seven days from [from].
  List<SukoonIslandProactiveSuggestion> nextWeek({DateTime? from}) =>
      suggestions(from: from, horizon: const Duration(days: 7));
}

/// Shared black-island card shell: petal corner, hairline edge,
/// matte fill — depth from tone, never from glow.
class _WeeklyIslandCard extends StatelessWidget {
  const _WeeklyIslandCard({required this.child, this.semanticsLabel});

  final Widget child;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: SukoonGlassColors.island,
          borderRadius: sukoonGlassPetalRadius(28, Directionality.of(context)),
          border: Border.all(
            color: SukoonGlassColors.inkDark.withValues(alpha: 0.12),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _WeeklyCardHeader extends StatelessWidget {
  const _WeeklyCardHeader({
    required this.icon,
    required this.iconColor,
    required this.titleAr,
    this.subtitleAr,
  });

  final IconData icon;
  final Color iconColor;
  final String titleAr;
  final String? subtitleAr;

  @override
  Widget build(BuildContext context) {
    const Color ink = SukoonGlassColors.inkDark;
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                titleAr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitleAr != null)
                Text(
                  subtitleAr!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink.withValues(alpha: 0.62),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        const SukoonGlassSeed(color: SukoonGlassColors.goldSoft),
      ],
    );
  }
}

/// The weekly rhythm of one kind as a calm 7 × 6 heatmap:
/// weekdays down the side, time phases across the top, sage depth
/// for learned strength and the single gold seed on the strongest
/// slot. Rebuilds itself when the [pattern] learns something new.
class SukoonIslandWeeklyHeatmap extends StatelessWidget {
  const SukoonIslandWeeklyHeatmap({
    super.key,
    required this.pattern,
    required this.kind,
    this.at,
    this.titleAr,
  });

  final SukoonIslandWeeklyPattern pattern;
  final SukoonLiveActivityKind kind;

  /// Reading time for decay; defaults to the pattern's clock.
  final DateTime? at;

  /// Card title; defaults to «نمط الأسبوع · تمرين».
  final String? titleAr;

  static const double _dayLabelWidth = 46;
  static const double _cellHeight = 22;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pattern,
      builder: (BuildContext context, Widget? _) {
        final List<List<double>> grid = pattern.heatmapFor(kind, at: at);
        final List<SukoonIslandWeeklySlot> strongest = pattern.strongestSlots(
          kind,
          at: at,
          limit: 1,
        );
        final bool hasPattern = strongest.isNotEmpty;
        const Color ink = SukoonGlassColors.inkDark;
        final Color muted = ink.withValues(alpha: 0.62);

        return _WeeklyIslandCard(
          semanticsLabel: hasPattern
              ? 'خريطة نمط ${kind.labelAr} الأسبوعي: الأقوى '
                    '${strongest.first.whenAr}'
              : 'خريطة نمط ${kind.labelAr} الأسبوعي: لا نمط بعد',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _WeeklyCardHeader(
                icon: kind.weeklyIcon,
                iconColor: kind.weeklyAccent,
                titleAr: titleAr ?? 'نمط الأسبوع · ${kind.labelAr}',
                subtitleAr: hasPattern
                    ? 'الأقوى: ${strongest.first.whenAr}'
                    : 'لا نمط بعد — كلّما استخدمت الجزيرة تعلّمت إيقاعك',
              ),
              const SizedBox(height: 14),
              // Phase header, aligned with the cells below it.
              Row(
                children: <Widget>[
                  const SizedBox(width: _dayLabelWidth),
                  for (final SukoonIslandTimePhase phase
                      in SukoonIslandTimePhase.values)
                    Expanded(
                      child: Text(
                        phase.shortLabelAr,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              for (int day = 0; day < 7; day++) ...<Widget>[
                Row(
                  children: <Widget>[
                    SizedBox(
                      width: _dayLabelWidth,
                      child: Text(
                        sukoonIslandWeekdayShortLabelsAr[day],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: muted, fontSize: 11.5),
                      ),
                    ),
                    for (
                      int p = 0;
                      p < SukoonIslandTimePhase.values.length;
                      p++
                    )
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 2,
                            end: 2,
                          ),
                          child: _HeatCell(
                            value: grid[day][p],
                            height: _cellHeight,
                          ),
                        ),
                      ),
                  ],
                ),
                if (day < 6) const SizedBox(height: 4),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// One heatmap cell: matte sage depth by value; the strongest slot
/// (value 1) carries the gold seed instead of any glow.
class _HeatCell extends StatelessWidget {
  const _HeatCell({required this.value, required this.height});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bool strongest = value >= 0.999;
    final Color fill = strongest
        ? SukoonGlassColors.gold.withValues(alpha: 0.85)
        : SukoonGlassColors.sageSoft.withValues(
            alpha: 0.08 + 0.62 * value.clamp(0.0, 1.0),
          );
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: sukoonGlassPetalRadius(8, Directionality.of(context)),
        border: Border.all(
          color: SukoonGlassColors.inkDark.withValues(alpha: 0.07),
        ),
      ),
      child: strongest
          ? const Center(
              child: SukoonGlassSeed(size: 6, color: SukoonGlassColors.island),
            )
          : null,
    );
  }
}

/// One proactive suggestion as a calm black-island card: what, when,
/// the honest Arabic reason, how confident the island is — and two
/// quiet choices. Accepting/dismissing is the app's business; this
/// card only reports the tap through [onAccept]/[onDismiss].
class SukoonIslandProactiveCard extends StatelessWidget {
  const SukoonIslandProactiveCard({
    super.key,
    required this.suggestion,
    this.onAccept,
    this.onDismiss,
    this.acceptLabelAr = 'ابدأ الآن',
    this.dismissLabelAr = 'ليس الآن',
  });

  final SukoonIslandProactiveSuggestion suggestion;
  final ValueChanged<SukoonIslandProactiveSuggestion>? onAccept;
  final ValueChanged<SukoonIslandProactiveSuggestion>? onDismiss;
  final String acceptLabelAr;
  final String dismissLabelAr;

  @override
  Widget build(BuildContext context) {
    const Color ink = SukoonGlassColors.inkDark;
    final Color muted = ink.withValues(alpha: 0.62);
    final int confidencePercent = (suggestion.confidence * 100).round();
    return _WeeklyIslandCard(
      semanticsLabel:
          'اقتراح هادئ: ${suggestion.titleAr}. ${suggestion.reasonAr}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _WeeklyCardHeader(
            icon: suggestion.kind.weeklyIcon,
            iconColor: suggestion.kind.weeklyAccent,
            titleAr: suggestion.titleAr,
            subtitleAr: 'اقتراح هادئ · ${suggestion.timeAr}',
          ),
          const SizedBox(height: 10),
          Text(
            suggestion.reasonAr,
            style: TextStyle(color: muted, fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 12),
          // Wrap, not Row: at large text scales the chip and buttons
          // fold onto two lines instead of overflowing.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              // Confidence, stated plainly — never dressed up.
              Container(
                padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 5),
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: 0.08),
                  borderRadius: sukoonGlassPetalRadius(
                    12,
                    Directionality.of(context),
                  ),
                  border: Border.all(color: ink.withValues(alpha: 0.12)),
                ),
                child: Text(
                  'ثقة $confidencePercent٪',
                  style: const TextStyle(
                    color: SukoonGlassColors.goldSoft,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onDismiss != null)
                _ProactiveButton(
                  labelAr: dismissLabelAr,
                  filled: false,
                  onTap: () => onDismiss!(suggestion),
                ),
              if (onAccept != null)
                _ProactiveButton(
                  labelAr: acceptLabelAr,
                  filled: true,
                  onTap: () => onAccept!(suggestion),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProactiveButton extends StatelessWidget {
  const _ProactiveButton({
    required this.labelAr,
    required this.filled,
    required this.onTap,
  });

  final String labelAr;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: labelAr,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 16, 9),
          decoration: BoxDecoration(
            color: filled
                ? SukoonGlassColors.gold
                : SukoonGlassColors.inkDark.withValues(alpha: 0.06),
            borderRadius: sukoonGlassPetalRadius(
              16,
              Directionality.of(context),
            ),
            border: Border.all(
              color: filled
                  ? SukoonGlassColors.gold
                  : SukoonGlassColors.inkDark.withValues(alpha: 0.18),
            ),
          ),
          child: Text(
            labelAr,
            style: TextStyle(
              color: filled
                  ? SukoonGlassColors.island
                  : SukoonGlassColors.inkDark,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// «إيقاعك الأسبوعي» — the top learned routines across all kinds,
/// each with its honest Arabic sentence and a quiet confidence bar.
/// Rebuilds itself when the [pattern] learns something new.
class SukoonIslandWeeklyInsightCard extends StatelessWidget {
  const SukoonIslandWeeklyInsightCard({
    super.key,
    required this.pattern,
    this.at,
    this.limit = 3,
    this.titleAr = 'إيقاعك الأسبوعي',
  });

  final SukoonIslandWeeklyPattern pattern;

  /// Reading time for decay; defaults to the pattern's clock.
  final DateTime? at;

  /// How many routines to list.
  final int limit;
  final String titleAr;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pattern,
      builder: (BuildContext context, Widget? _) {
        final List<SukoonIslandWeeklySlot> routines = pattern.topRoutines(
          at: at,
          limit: limit,
        );
        const Color ink = SukoonGlassColors.inkDark;
        final Color muted = ink.withValues(alpha: 0.62);
        return _WeeklyIslandCard(
          semanticsLabel: routines.isEmpty
              ? '$titleAr: لا روتين متعلَّم بعد'
              : '$titleAr: ${routines.first.routineAr}',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _WeeklyCardHeader(
                icon: Icons.calendar_view_week_rounded,
                iconColor: SukoonGlassColors.sageSoft,
                titleAr: titleAr,
                subtitleAr: routines.isEmpty
                    ? null
                    : 'ما تعلّمته الجزيرة من أسابيعك',
              ),
              const SizedBox(height: 12),
              if (routines.isEmpty)
                Text(
                  'لا روتين بعد — كلّما استخدمت الجزيرة في أوقاتك '
                  'المعتادة، ظهر إيقاعك هنا بهدوء.',
                  style: TextStyle(color: muted, fontSize: 13, height: 1.5),
                )
              else
                for (int i = 0; i < routines.length; i++) ...<Widget>[
                  _RoutineRow(slot: routines[i], rank: i + 1),
                  if (i < routines.length - 1) const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({required this.slot, required this.rank});

  final SukoonIslandWeeklySlot slot;
  final int rank;

  @override
  Widget build(BuildContext context) {
    const Color ink = SukoonGlassColors.inkDark;
    final int confidencePercent = (slot.confidence * 100).round();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: ink.withValues(alpha: 0.08),
            borderRadius: sukoonGlassPetalRadius(
              12,
              Directionality.of(context),
            ),
          ),
          child: Icon(
            slot.kind.weeklyIcon,
            size: 18,
            color: slot.kind.weeklyAccent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      slot.routineAr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$confidencePercent٪',
                    style: const TextStyle(
                      color: SukoonGlassColors.goldSoft,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Quiet confidence track: matte sage fill, no glow.
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: Container(
                  height: 4,
                  color: ink.withValues(alpha: 0.1),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: slot.confidence.clamp(0.0, 1.0),
                    child: Container(color: SukoonGlassColors.sageSoft),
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
