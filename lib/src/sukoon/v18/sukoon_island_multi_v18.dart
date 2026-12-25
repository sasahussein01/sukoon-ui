// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v18 — the island holds many live activities at once.
///
/// Until now the island showed one thing: a call *or* a timer *or* music.
/// Real life is simultaneous — music playing while food is on its way and
/// a timer counts down. [SukoonIslandQueueController] keeps every live
/// activity in a calm priority queue (a call preempts music, music never
/// preempts a call), expires stale ones, promotes the next in line when a
/// slot frees, and remembers a short history. [SukoonIslandMulti] renders
/// the queue as the familiar matte-black pill: the top activity expanded,
/// the rest as stacked mini avatars; a tap opens a sheet-like list, and
/// split mode shows two activities side by side.
///
/// Same identity as v14–v17: frosted calm, petal corner, one subtle gold
/// seed, **no glow**. Arabic-first labels, full RTL behaviour, and
/// reduced-motion is honoured everywhere.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../glass/sukoon_glass_tokens.dart';
import '../glass/sukoon_island_v5.dart' show SukoonIslandSpringCurve;

/// What a live activity is about. Drives the default icon and accent.
enum SukoonLiveActivityKind {
  music,
  delivery,
  timer,
  call,
  workout,
  flight,
  recording,
}

/// How urgently an activity wants the island. [critical] (an incoming
/// call) preempts everything; [low] (a flight in three hours) waits
/// quietly in the stack.
enum SukoonActivityPriority {
  critical,
  high,
  normal,
  low;

  /// Lower is more urgent; used for sorting.
  int get rank => index;

  /// Arabic label for chips and semantics.
  String get label => switch (this) {
    SukoonActivityPriority.critical => 'عاجل',
    SukoonActivityPriority.high => 'مهم',
    SukoonActivityPriority.normal => 'عادي',
    SukoonActivityPriority.low => 'هادئ',
  };
}

/// Why an activity left the queue (recorded in the history).
enum SukoonActivityEndReason { expired, removed, completed, replaced }

/// One simultaneous live activity: music, a delivery, a timer…
///
/// Immutable; update it through [SukoonIslandQueueController.update] or
/// [SukoonIslandQueueController.updateProgress]. Prefer the
/// [SukoonLiveActivities] recipes for Arabic-first defaults.
@immutable
class SukoonLiveActivity {
  const SukoonLiveActivity({
    required this.id,
    required this.kind,
    required this.title,
    this.subtitle,
    this.progress,
    this.valueText,
    this.priority = SukoonActivityPriority.normal,
    this.icon,
    this.emoji,
    this.accent,
    this.startedAt,
    this.expiresAt,
    this.onTap,
  });

  /// Stable identity inside the queue (e.g. `'music'`, `'order-42'`).
  final String id;
  final SukoonLiveActivityKind kind;
  final String title;
  final String? subtitle;

  /// 0–1 completion, or null for open-ended activities (a call).
  final double? progress;

  /// Short trailing value: «١٢ د», «05:00», «بوابة ٤»…
  final String? valueText;
  final SukoonActivityPriority priority;

  /// Leading glyph; falls back to a per-kind icon.
  final IconData? icon;

  /// Leading emoji, shown instead of [icon] when set.
  final String? emoji;

  /// Accent colour; falls back to a calm per-kind colour.
  final Color? accent;
  final DateTime? startedAt;

  /// When set, the queue expires the activity at this moment.
  final DateTime? expiresAt;
  final VoidCallback? onTap;

  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !expiresAt!.isAfter(now);

  /// Time left before expiry, or null when open-ended / already expired.
  Duration? remainingAt(DateTime now) {
    final DateTime? end = expiresAt;
    if (end == null || !end.isAfter(now)) return null;
    return end.difference(now);
  }

  /// Elapsed time since [startedAt], or null when unknown.
  Duration? elapsedAt(DateTime now) {
    final DateTime? start = startedAt;
    if (start == null || now.isBefore(start)) return null;
    return now.difference(start);
  }

  IconData get resolvedIcon =>
      icon ??
      switch (kind) {
        SukoonLiveActivityKind.music => Icons.music_note_rounded,
        SukoonLiveActivityKind.delivery => Icons.delivery_dining_rounded,
        SukoonLiveActivityKind.timer => Icons.timer_outlined,
        SukoonLiveActivityKind.call => Icons.call_rounded,
        SukoonLiveActivityKind.workout => Icons.directions_run_rounded,
        SukoonLiveActivityKind.flight => Icons.flight_rounded,
        SukoonLiveActivityKind.recording => Icons.mic_rounded,
      };

  /// Calm per-kind accent for dark surfaces. Matte, never neon.
  Color get resolvedAccent =>
      accent ??
      switch (kind) {
        SukoonLiveActivityKind.music => SukoonGlassColors.goldSoft,
        SukoonLiveActivityKind.delivery => SukoonGlassColors.sageSoft,
        SukoonLiveActivityKind.timer => SukoonGlassColors.sageSoft,
        SukoonLiveActivityKind.call => SukoonGlassColors.sageSoft,
        SukoonLiveActivityKind.workout => const Color(0xFFB7C9A8),
        SukoonLiveActivityKind.flight => const Color(0xFFA8BCC9),
        SukoonLiveActivityKind.recording => const Color(0xFFD08A7A),
      };

  String get kindLabel => switch (kind) {
    SukoonLiveActivityKind.music => 'موسيقى',
    SukoonLiveActivityKind.delivery => 'توصيل',
    SukoonLiveActivityKind.timer => 'مؤقّت',
    SukoonLiveActivityKind.call => 'مكالمة',
    SukoonLiveActivityKind.workout => 'تمرين',
    SukoonLiveActivityKind.flight => 'رحلة',
    SukoonLiveActivityKind.recording => 'تسجيل',
  };

  SukoonLiveActivity copyWith({
    String? title,
    String? subtitle,
    double? progress,
    String? valueText,
    SukoonActivityPriority? priority,
    IconData? icon,
    String? emoji,
    Color? accent,
    DateTime? startedAt,
    DateTime? expiresAt,
    VoidCallback? onTap,
  }) {
    return SukoonLiveActivity(
      id: id,
      kind: kind,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      progress: progress ?? this.progress,
      valueText: valueText ?? this.valueText,
      priority: priority ?? this.priority,
      icon: icon ?? this.icon,
      emoji: emoji ?? this.emoji,
      accent: accent ?? this.accent,
      startedAt: startedAt ?? this.startedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      onTap: onTap ?? this.onTap,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonLiveActivity &&
      other.id == id &&
      other.kind == kind &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.progress == progress &&
      other.valueText == valueText &&
      other.priority == priority &&
      other.icon == icon &&
      other.emoji == emoji &&
      other.accent == accent &&
      other.startedAt == startedAt &&
      other.expiresAt == expiresAt;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    title,
    subtitle,
    progress,
    valueText,
    priority,
    icon,
    emoji,
    accent,
    startedAt,
    expiresAt,
  );

  @override
  String toString() => 'SukoonLiveActivity($id, $kind, $priority, "$title")';
}

/// Ready-made activities with Arabic-first defaults and sensible
/// priorities (calls critical, deliveries high, flights low…).
abstract final class SukoonLiveActivities {
  static SukoonLiveActivity music({
    String id = 'music',
    required String title,
    String? artist,
    double? progress,
    String? emoji,
    DateTime? startedAt,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.music,
    title: title,
    subtitle: artist ?? 'يُشغَّل الآن',
    progress: progress,
    emoji: emoji,
    startedAt: startedAt,
    onTap: onTap,
  );

  static SukoonLiveActivity delivery({
    String id = 'delivery',
    required String title,
    String? subtitle,
    double? progress,
    String? etaText,
    DateTime? expiresAt,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.delivery,
    title: title,
    subtitle: subtitle ?? 'في الطريق إليك',
    progress: progress,
    valueText: etaText,
    priority: SukoonActivityPriority.high,
    expiresAt: expiresAt,
    onTap: onTap,
  );

  static SukoonLiveActivity timer({
    String id = 'timer',
    String label = 'المؤقّت',
    required String remainingText,
    required double progress,
    DateTime? expiresAt,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.timer,
    title: label,
    subtitle: 'المتبقّي',
    progress: progress,
    valueText: remainingText,
    priority: SukoonActivityPriority.high,
    expiresAt: expiresAt,
    onTap: onTap,
  );

  static SukoonLiveActivity call({
    String id = 'call',
    required String name,
    String? timerText,
    bool incoming = true,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.call,
    title: name,
    subtitle: incoming ? 'مكالمة واردة' : 'مكالمة جارية',
    valueText: timerText,
    priority: SukoonActivityPriority.critical,
    emoji: name.isEmpty ? null : name.characters.first,
    onTap: onTap,
  );

  static SukoonLiveActivity workout({
    String id = 'workout',
    String title = 'الجري',
    String? subtitle,
    double? progress,
    String? valueText,
    DateTime? startedAt,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.workout,
    title: title,
    subtitle: subtitle ?? 'تمرين جارٍ',
    progress: progress,
    valueText: valueText,
    startedAt: startedAt,
    onTap: onTap,
  );

  static SukoonLiveActivity flight({
    String id = 'flight',
    required String route,
    String? gateText,
    double? progress,
    DateTime? expiresAt,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.flight,
    title: route,
    subtitle: 'رحلتك القادمة',
    progress: progress,
    valueText: gateText,
    priority: SukoonActivityPriority.low,
    expiresAt: expiresAt,
    onTap: onTap,
  );

  static SukoonLiveActivity recording({
    String id = 'recording',
    String durationText = '00:00',
    DateTime? startedAt,
    VoidCallback? onTap,
  }) => SukoonLiveActivity(
    id: id,
    kind: SukoonLiveActivityKind.recording,
    title: 'جارٍ التسجيل',
    valueText: durationText,
    priority: SukoonActivityPriority.high,
    startedAt: startedAt,
    onTap: onTap,
  );
}

/// A finished activity kept in the queue's short history.
@immutable
class SukoonActivityHistoryEntry {
  const SukoonActivityHistoryEntry({
    required this.activity,
    required this.endedAt,
    required this.reason,
  });

  final SukoonLiveActivity activity;
  final DateTime endedAt;
  final SukoonActivityEndReason reason;
}

/// Recorded when a more urgent activity takes the island from another,
/// so the widget can play the preemption morph exactly once.
@immutable
class SukoonPreemption {
  const SukoonPreemption({
    required this.sequence,
    required this.incomingId,
    required this.displacedId,
    required this.at,
  });

  /// Monotonic counter; a new value means a new preemption happened.
  final int sequence;
  final String incomingId;
  final String displacedId;
  final DateTime at;
}

/// Priority queue of simultaneous live activities.
///
/// Sorting: pinned activity first, then priority (critical → low), then
/// earliest [SukoonLiveActivity.startedAt], then insertion order — so the
/// order is always stable and predictable. [visible] is the first
/// [maxVisible]; the rest wait in [overflow] and are *promoted*
/// automatically when a visible slot frees (removal or expiry).
///
/// Expiry is driven manually with [tick] (ideal for tests and for apps
/// that already have a clock) or automatically with `autoTick: true`.
/// [now] is injectable for deterministic tests.
class SukoonIslandQueueController extends ChangeNotifier {
  SukoonIslandQueueController({
    this.maxVisible = 3,
    this.historyLimit = 12,
    DateTime Function()? now,
    bool autoTick = false,
    this.tickInterval = const Duration(seconds: 1),
    Iterable<SukoonLiveActivity> initial = const <SukoonLiveActivity>[],
  }) : assert(maxVisible > 0),
       _now = now ?? DateTime.now {
    for (final SukoonLiveActivity a in initial) {
      _insert(a);
    }
    if (autoTick) startAutoTick();
  }

  /// How many activities the island shows before collapsing to «+N».
  final int maxVisible;

  /// Maximum entries kept in [history].
  final int historyLimit;
  final Duration tickInterval;
  final DateTime Function() _now;

  final Map<String, SukoonLiveActivity> _byId = <String, SukoonLiveActivity>{};
  final Map<String, int> _seq = <String, int>{};
  int _nextSeq = 0;
  final List<SukoonActivityHistoryEntry> _history =
      <SukoonActivityHistoryEntry>[];
  Timer? _timer;
  String? _pinnedId;
  String? _focusedId;
  String? _lastPromotedId;
  SukoonPreemption? _lastPreemption;
  int _preemptionSeq = 0;

  /// All activities, priority-sorted (unmodifiable).
  List<SukoonLiveActivity> get activities {
    final List<SukoonLiveActivity> list = _byId.values.toList()..sort(_compare);
    return List<SukoonLiveActivity>.unmodifiable(list);
  }

  /// The first [maxVisible] activities — what the island renders.
  List<SukoonLiveActivity> get visible {
    final List<SukoonLiveActivity> all = activities;
    return List<SukoonLiveActivity>.unmodifiable(
      all.take(math.min(maxVisible, all.length)),
    );
  }

  /// Activities waiting behind the visible ones.
  List<SukoonLiveActivity> get overflow {
    final List<SukoonLiveActivity> all = activities;
    if (all.length <= maxVisible) return const <SukoonLiveActivity>[];
    return List<SukoonLiveActivity>.unmodifiable(all.sublist(maxVisible));
  }

  /// The activity the island expands: the focused one if still present,
  /// otherwise the top of the queue.
  SukoonLiveActivity? get primary {
    final List<SukoonLiveActivity> all = activities;
    if (all.isEmpty) return null;
    final String? focus = _focusedId;
    if (focus != null) {
      for (final SukoonLiveActivity a in all) {
        if (a.id == focus) return a;
      }
    }
    return all.first;
  }

  SukoonLiveActivity? byId(String id) => _byId[id];
  bool contains(String id) => _byId.containsKey(id);
  int get length => _byId.length;
  bool get isEmpty => _byId.isEmpty;
  bool get isNotEmpty => _byId.isNotEmpty;
  String? get pinnedId => _pinnedId;
  String? get focusedId => primary?.id;

  /// Id of the activity most recently promoted into the visible set.
  String? get lastPromotedId => _lastPromotedId;

  /// The most recent priority preemption, if any.
  SukoonPreemption? get lastPreemption => _lastPreemption;

  /// Finished activities, newest first.
  List<SukoonActivityHistoryEntry> get history =>
      List<SukoonActivityHistoryEntry>.unmodifiable(_history);

  bool get autoTicking => _timer != null;

  int _compare(SukoonLiveActivity a, SukoonLiveActivity b) {
    final bool aPinned = a.id == _pinnedId;
    final bool bPinned = b.id == _pinnedId;
    if (aPinned != bPinned) return aPinned ? -1 : 1;
    final int byPriority = a.priority.rank.compareTo(b.priority.rank);
    if (byPriority != 0) return byPriority;
    final DateTime? aStart = a.startedAt;
    final DateTime? bStart = b.startedAt;
    if (aStart != null && bStart != null) {
      final int byStart = aStart.compareTo(bStart);
      if (byStart != 0) return byStart;
    } else if (aStart != null) {
      return -1;
    } else if (bStart != null) {
      return 1;
    }
    return (_seq[a.id] ?? 0).compareTo(_seq[b.id] ?? 0);
  }

  void _insert(SukoonLiveActivity activity) {
    _byId[activity.id] = activity;
    _seq.putIfAbsent(activity.id, () => _nextSeq++);
  }

  Set<String> _visibleIds() =>
      visible.map((SukoonLiveActivity a) => a.id).toSet();

  void _recordHistory(
    SukoonLiveActivity activity,
    SukoonActivityEndReason reason,
  ) {
    _history.insert(
      0,
      SukoonActivityHistoryEntry(
        activity: activity,
        endedAt: _now(),
        reason: reason,
      ),
    );
    if (_history.length > historyLimit) {
      _history.removeRange(historyLimit, _history.length);
    }
  }

  /// After a mutation, note any overflow activity that entered the
  /// visible set (promotion) relative to [beforeVisible].
  void _notePromotion(Set<String> beforeVisible) {
    for (final SukoonLiveActivity a in visible) {
      if (beforeVisible.isNotEmpty && !beforeVisible.contains(a.id)) {
        _lastPromotedId = a.id;
        return;
      }
    }
  }

  /// Adds [activity] (replacing any with the same id). Returns true when
  /// it landed in the visible set. If it takes the top slot from a less
  /// urgent activity, a [SukoonPreemption] is recorded for the morph.
  bool add(SukoonLiveActivity activity) {
    final SukoonLiveActivity? previousTop = activities.firstOrNull;
    final Set<String> beforeVisible = _visibleIds();
    final SukoonLiveActivity? replaced = _byId[activity.id];
    if (replaced != null) {
      _recordHistory(replaced, SukoonActivityEndReason.replaced);
    }
    _insert(activity);
    final SukoonLiveActivity? newTop = activities.firstOrNull;
    if (previousTop != null &&
        newTop != null &&
        newTop.id == activity.id &&
        previousTop.id != activity.id &&
        activity.priority.rank < previousTop.priority.rank) {
      _lastPreemption = SukoonPreemption(
        sequence: ++_preemptionSeq,
        incomingId: activity.id,
        displacedId: previousTop.id,
        at: _now(),
      );
      // A preempting call also takes focus; the displaced activity
      // stays visible in the stack, it is not deleted.
      _focusedId = activity.id;
    }
    _notePromotion(beforeVisible);
    notifyListeners();
    return _visibleIds().contains(activity.id);
  }

  /// Adds many activities with a single notification.
  void addAll(Iterable<SukoonLiveActivity> items) {
    for (final SukoonLiveActivity a in items) {
      final SukoonLiveActivity? replaced = _byId[a.id];
      if (replaced != null) {
        _recordHistory(replaced, SukoonActivityEndReason.replaced);
      }
      _insert(a);
    }
    notifyListeners();
  }

  /// Replaces the activity with the same id (no-op if absent, unless
  /// [addIfMissing]). Priority changes re-sort and may preempt.
  void update(SukoonLiveActivity activity, {bool addIfMissing = false}) {
    if (!_byId.containsKey(activity.id)) {
      if (addIfMissing) add(activity);
      return;
    }
    final SukoonLiveActivity? previousTop = activities.firstOrNull;
    _byId[activity.id] = activity;
    final SukoonLiveActivity? newTop = activities.firstOrNull;
    if (previousTop != null &&
        newTop != null &&
        newTop.id == activity.id &&
        previousTop.id != activity.id &&
        activity.priority.rank < previousTop.priority.rank) {
      _lastPreemption = SukoonPreemption(
        sequence: ++_preemptionSeq,
        incomingId: activity.id,
        displacedId: previousTop.id,
        at: _now(),
      );
      _focusedId = activity.id;
    }
    notifyListeners();
  }

  /// Convenience tick update: progress / value / subtitle in place.
  void updateProgress(
    String id, {
    double? progress,
    String? valueText,
    String? subtitle,
    String? title,
  }) {
    final SukoonLiveActivity? current = _byId[id];
    if (current == null) return;
    _byId[id] = current.copyWith(
      progress: progress,
      valueText: valueText,
      subtitle: subtitle,
      title: title,
    );
    notifyListeners();
  }

  /// Removes an activity into history; the next overflow activity is
  /// promoted into the visible set automatically.
  bool remove(
    String id, {
    SukoonActivityEndReason reason = SukoonActivityEndReason.removed,
  }) {
    final SukoonLiveActivity? existing = _byId[id];
    if (existing == null) return false;
    final Set<String> beforeVisible = _visibleIds();
    _byId.remove(id);
    _seq.remove(id);
    if (_pinnedId == id) _pinnedId = null;
    if (_focusedId == id) _focusedId = null;
    _recordHistory(existing, reason);
    _notePromotion(beforeVisible);
    notifyListeners();
    return true;
  }

  /// Marks an activity finished (delivery arrived, timer done…).
  bool complete(String id) =>
      remove(id, reason: SukoonActivityEndReason.completed);

  void clear({bool keepHistory = true}) {
    if (_byId.isEmpty) return;
    if (keepHistory) {
      for (final SukoonLiveActivity a in activities) {
        _recordHistory(a, SukoonActivityEndReason.removed);
      }
    }
    _byId.clear();
    _seq.clear();
    _pinnedId = null;
    _focusedId = null;
    notifyListeners();
  }

  void clearHistory() {
    if (_history.isEmpty) return;
    _history.clear();
    notifyListeners();
  }

  /// Pins [id] to the top regardless of priority (user intent wins),
  /// or unpins with null. A later critical preemption still takes focus.
  void pin(String? id) {
    if (_pinnedId == id) return;
    _pinnedId = id;
    if (id != null) _focusedId = id;
    notifyListeners();
  }

  /// Manually promotes [id]: pins it to the top and focuses it.
  void promote(String id) {
    if (!_byId.containsKey(id)) return;
    _lastPromotedId = id;
    pin(id);
  }

  /// Focuses [id] (the expanded slot) without changing sort order.
  void focus(String id) {
    if (!_byId.containsKey(id) || _focusedId == id) return;
    _focusedId = id;
    notifyListeners();
  }

  /// Cycles focus through the visible activities (tap-to-cycle).
  /// Returns the newly focused activity, if any.
  SukoonLiveActivity? cycleFocus() {
    final List<SukoonLiveActivity> vis = visible;
    if (vis.isEmpty) return null;
    final String? current = primary?.id;
    final int index = vis.indexWhere((SukoonLiveActivity a) => a.id == current);
    final SukoonLiveActivity next = vis[(index + 1) % vis.length];
    _focusedId = next.id;
    notifyListeners();
    return next;
  }

  /// Expires every activity whose [SukoonLiveActivity.expiresAt] has
  /// passed at [at] (defaults to the injected clock). Expired activities
  /// move to history and overflow activities are promoted. Returns the
  /// expired activities.
  List<SukoonLiveActivity> tick([DateTime? at]) {
    final DateTime now = at ?? _now();
    final List<SukoonLiveActivity> expired = activities
        .where((SukoonLiveActivity a) => a.isExpiredAt(now))
        .toList();
    if (expired.isEmpty) return const <SukoonLiveActivity>[];
    final Set<String> beforeVisible = _visibleIds();
    for (final SukoonLiveActivity a in expired) {
      _byId.remove(a.id);
      _seq.remove(a.id);
      if (_pinnedId == a.id) _pinnedId = null;
      if (_focusedId == a.id) _focusedId = null;
      _recordHistory(a, SukoonActivityEndReason.expired);
    }
    _notePromotion(beforeVisible);
    notifyListeners();
    return List<SukoonLiveActivity>.unmodifiable(expired);
  }

  /// Starts a periodic expiry timer ([tickInterval]).
  void startAutoTick() {
    _timer?.cancel();
    _timer = Timer.periodic(tickInterval, (_) => tick());
  }

  void stopAutoTick() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    stopAutoTick();
    super.dispose();
  }
}

/// How [SukoonIslandMulti] lays out simultaneous activities.
enum SukoonIslandMultiMode {
  /// Top activity expanded, the rest stacked as mini avatars.
  stacked,

  /// Two activities side by side in one wide pill (extra ones as «+N»).
  split,
}

/// The multi-activity island: one matte-black pill, many live things.
///
/// Stacked mode expands the primary activity and stacks the others as
/// overlapping mini avatars — tapping a mini avatar focuses it, tapping
/// the pill opens a sheet-like list of everything (tap a row to focus,
/// ✕ to dismiss), and the swap button cycles focus. Split mode puts the
/// top two side by side. When a critical activity preempts, the pill
/// morphs with the damped-spring curve and a brief accent edge (a
/// hairline, never a glow).
class SukoonIslandMulti extends StatefulWidget {
  const SukoonIslandMulti({
    super.key,
    required this.controller,
    this.mode = SukoonIslandMultiMode.stacked,
    this.initiallyExpanded = false,
    this.maxWidth = 400,
    this.onActivityTap,
    this.onDismissActivity,
  });

  final SukoonIslandQueueController controller;
  final SukoonIslandMultiMode mode;
  final bool initiallyExpanded;
  final double maxWidth;

  /// Called when an activity body/row is tapped (after focusing it).
  final ValueChanged<SukoonLiveActivity>? onActivityTap;

  /// Called when the user dismisses an activity from the list panel.
  /// Defaults to removing it from the controller.
  final ValueChanged<SukoonLiveActivity>? onDismissActivity;

  @override
  State<SukoonIslandMulti> createState() => _SukoonIslandMultiState();
}

class _SukoonIslandMultiState extends State<SukoonIslandMulti> {
  late bool _expanded = widget.initiallyExpanded;
  int _seenPreemptionSeq = 0;

  SukoonIslandQueueController get _c => widget.controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (BuildContext context, Widget? child) {
        final bool reduced =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        final List<SukoonLiveActivity> all = _c.activities;
        final SukoonLiveActivity? primary = _c.primary;
        final SukoonPreemption? preemption = _c.lastPreemption;
        final bool justPreempted =
            preemption != null && preemption.sequence > _seenPreemptionSeq;
        if (justPreempted) {
          // Consume after this frame so the morph plays once.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() => _seenPreemptionSeq = preemption.sequence);
            }
          });
        }

        final Widget content;
        if (primary == null) {
          content = _compactEmpty(context);
        } else if (_expanded) {
          content = _listPanel(context, all, primary);
        } else if (widget.mode == SukoonIslandMultiMode.split &&
            all.length >= 2) {
          content = _split(context, all);
        } else {
          content = _stacked(context, all, primary);
        }

        final String key =
            '${primary?.id ?? 'empty'}-${widget.mode.name}-$_expanded-'
            '${all.length}';
        Widget pill = AnimatedSize(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 540),
          curve: const SukoonIslandSpringCurve(),
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: reduced
                ? Duration.zero
                : const Duration(milliseconds: 320),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (Widget child, Animation<double> anim) =>
                FadeTransition(
                  opacity: anim,
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.96, end: 1).animate(anim),
                    child: child,
                  ),
                ),
            child: KeyedSubtree(key: ValueKey<String>(key), child: content),
          ),
        );
        if (justPreempted && !reduced && primary != null) {
          // Preemption morph: a gentle spring swell + accent hairline.
          pill = TweenAnimationBuilder<double>(
            key: ValueKey<int>(preemption.sequence),
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 620),
            curve: const SukoonIslandSpringCurve(),
            builder: (BuildContext context, double t, Widget? child) {
              final double swell = 1 + 0.035 * math.sin(t * math.pi);
              return Transform.scale(scale: swell, child: child);
            },
            child: pill,
          );
        }
        return Semantics(
          button: primary != null,
          label: _semanticsLabel(all, primary),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.maxWidth),
            child: pill,
          ),
        );
      },
    );
  }

  String _semanticsLabel(
    List<SukoonLiveActivity> all,
    SukoonLiveActivity? primary,
  ) {
    if (primary == null) return 'جزيرة سكون، لا أنشطة مباشرة';
    final StringBuffer b = StringBuffer(
      '${primary.kindLabel}: ${primary.title}',
    );
    if (primary.subtitle != null) b.write('، ${primary.subtitle}');
    if (primary.valueText != null) b.write('، ${primary.valueText}');
    if (all.length > 1) {
      b.write('، و${all.length - 1} أنشطة أخرى مباشرة');
    }
    b.write(_expanded ? '، اضغط للإغلاق' : '، اضغط لعرض الكل');
    return b.toString();
  }

  BoxDecoration _pillDecoration(
    BuildContext context,
    double radius, {
    Color? edgeAccent,
  }) {
    return BoxDecoration(
      color: SukoonGlassColors.island,
      borderRadius: sukoonGlassPetalRadius(radius, Directionality.of(context)),
      border: edgeAccent == null
          ? null
          : Border.all(color: edgeAccent.withValues(alpha: 0.55), width: 1),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: const Color(0xFF101208).withValues(alpha: 0.22),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget _compactEmpty(BuildContext context) {
    return Container(
      key: const ValueKey<String>('island-multi-empty'),
      width: 118,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: BorderRadius.circular(99),
      ),
      child: const Row(
        children: <Widget>[SukoonGlassSeed(size: 6), Spacer(), _LensDot()],
      ),
    );
  }

  /// Leading tile: emoji/initial or icon on a calm accent ground.
  Widget _tile(BuildContext context, SukoonLiveActivity a, {double size = 42}) {
    final bool hasEmoji = a.emoji != null && a.emoji!.isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: a.accent ?? SukoonGlassColors.sage,
        borderRadius: sukoonGlassPetalRadius(
          size * 0.36,
          Directionality.of(context),
        ),
      ),
      alignment: Alignment.center,
      child: hasEmoji
          ? Text(
              a.emoji!,
              style: TextStyle(
                fontSize: size * 0.44,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1,
              ),
            )
          : Icon(a.resolvedIcon, color: Colors.white, size: size * 0.52),
    );
  }

  Widget _titleBlock(SukoonLiveActivity a, {bool compact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          a.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: compact ? 13.5 : 15,
            fontWeight: FontWeight.w700,
            height: 1.3,
            color: SukoonGlassColors.inkDark,
          ),
        ),
        if (a.subtitle != null)
          Text(
            a.subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 11.5 : 12.5,
              height: 1.35,
              color: SukoonGlassColors.inkDark.withValues(alpha: 0.65),
            ),
          ),
      ],
    );
  }

  Widget _progressBar(SukoonLiveActivity a) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        child: Stack(
          children: <Widget>[
            Container(color: Colors.white.withValues(alpha: 0.16)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: (a.progress ?? 0).clamp(0.0, 1.0),
              child: Container(color: a.resolvedAccent),
            ),
          ],
        ),
      ),
    );
  }

  /// Overlapping mini avatars for the non-primary activities.
  Widget _miniStack(
    BuildContext context,
    List<SukoonLiveActivity> others,
    int overflowCount,
  ) {
    final List<SukoonLiveActivity> shown = others.take(3).toList();
    final int extra = others.length - shown.length + overflowCount;
    const double size = 26;
    const double overlap = 9;
    final double width = shown.isEmpty
        ? 0
        : size +
              (shown.length - 1) * (size - overlap) +
              (extra > 0 ? size - overlap + 4 : 0);
    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = 0; i < shown.length; i++)
            PositionedDirectional(
              start: i * (size - overlap),
              child: Semantics(
                button: true,
                label: 'إظهار ${shown[i].kindLabel}: ${shown[i].title}',
                child: GestureDetector(
                  onTap: () {
                    _c.focus(shown[i].id);
                    widget.onActivityTap?.call(shown[i]);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: shown[i].accent ?? SukoonGlassColors.sage,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: SukoonGlassColors.island,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: shown[i].emoji != null && shown[i].emoji!.isNotEmpty
                        ? Text(
                            shown[i].emoji!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1,
                            ),
                          )
                        : Icon(
                            shown[i].resolvedIcon,
                            size: 13,
                            color: Colors.white,
                          ),
                  ),
                ),
              ),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: shown.length * (size - overlap),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(color: SukoonGlassColors.island, width: 2),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: SukoonGlassColors.inkDark,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stacked(
    BuildContext context,
    List<SukoonLiveActivity> all,
    SukoonLiveActivity primary,
  ) {
    final List<SukoonLiveActivity> others = all
        .where((SukoonLiveActivity a) => a.id != primary.id)
        .toList();
    final bool preempting =
        _c.lastPreemption != null &&
        _c.lastPreemption!.incomingId == primary.id &&
        _c.lastPreemption!.sequence > _seenPreemptionSeq;
    return GestureDetector(
      onTap: () {
        if (all.length > 1) {
          setState(() => _expanded = true);
        } else {
          primary.onTap?.call();
          widget.onActivityTap?.call(primary);
        }
      },
      onLongPress: all.length > 1 ? () => _c.cycleFocus() : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        key: const ValueKey<String>('island-multi-stacked'),
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        decoration: _pillDecoration(
          context,
          30,
          edgeAccent: preempting ? primary.resolvedAccent : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                _tile(context, primary),
                const SizedBox(width: 12),
                Expanded(child: _titleBlock(primary)),
                if (primary.valueText != null) ...<Widget>[
                  const SizedBox(width: 8),
                  Text(
                    primary.valueText!,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: primary.resolvedAccent,
                    ),
                  ),
                ],
                if (others.isNotEmpty) ...<Widget>[
                  const SizedBox(width: 10),
                  _miniStack(context, others, 0),
                ] else ...<Widget>[
                  const SizedBox(width: 10),
                  const SukoonGlassSeed(size: 7),
                ],
              ],
            ),
            if (primary.progress != null) ...<Widget>[
              const SizedBox(height: 11),
              _progressBar(primary),
            ],
          ],
        ),
      ),
    );
  }

  Widget _splitHalf(BuildContext context, SukoonLiveActivity a) {
    return Semantics(
      button: true,
      label: '${a.kindLabel}: ${a.title}',
      child: GestureDetector(
        onTap: () {
          _c.focus(a.id);
          a.onTap?.call();
          widget.onActivityTap?.call(a);
        },
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _tile(context, a, size: 32),
                const SizedBox(width: 9),
                Expanded(child: _titleBlock(a, compact: true)),
                if (a.valueText != null)
                  Text(
                    a.valueText!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: a.resolvedAccent,
                    ),
                  ),
              ],
            ),
            if (a.progress != null) ...<Widget>[
              const SizedBox(height: 9),
              _progressBar(a),
            ],
          ],
        ),
      ),
    );
  }

  Widget _split(BuildContext context, List<SukoonLiveActivity> all) {
    final SukoonLiveActivity first = all[0];
    final SukoonLiveActivity second = all[1];
    final int extra = all.length - 2;
    return GestureDetector(
      onTap: () => setState(() => _expanded = true),
      behavior: HitTestBehavior.opaque,
      child: Container(
        key: const ValueKey<String>('island-multi-split'),
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
        decoration: _pillDecoration(context, 30),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: _splitHalf(context, first)),
            Container(
              width: 1,
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              color: Colors.white.withValues(alpha: 0.14),
            ),
            Expanded(child: _splitHalf(context, second)),
            if (extra > 0) ...<Widget>[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '+$extra',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SukoonGlassColors.inkDark,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _listPanel(
    BuildContext context,
    List<SukoonLiveActivity> all,
    SukoonLiveActivity primary,
  ) {
    return Container(
      key: const ValueKey<String>('island-multi-list'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: _pillDecoration(context, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SukoonGlassSeed(size: 7),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'الأنشطة المباشرة (${all.length})',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: SukoonGlassColors.inkDark,
                  ),
                ),
              ),
              if (all.length > 1)
                _panelButton(
                  icon: Icons.swap_horiz_rounded,
                  label: 'التبديل بين الأنشطة',
                  onTap: () => _c.cycleFocus(),
                ),
              _panelButton(
                icon: Icons.close_rounded,
                label: 'إغلاق القائمة',
                onTap: () => setState(() => _expanded = false),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final SukoonLiveActivity a in all)
            _listRow(context, a, isPrimary: a.id == primary.id),
        ],
      ),
    );
  }

  Widget _panelButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsetsDirectional.only(start: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: SukoonGlassColors.inkDark),
        ),
      ),
    );
  }

  Widget _listRow(
    BuildContext context,
    SukoonLiveActivity a, {
    required bool isPrimary,
  }) {
    return Semantics(
      button: true,
      selected: isPrimary,
      label: '${a.kindLabel}: ${a.title}، أولوية ${a.priority.label}',
      child: GestureDetector(
        onTap: () {
          _c.focus(a.id);
          setState(() => _expanded = false);
          a.onTap?.call();
          widget.onActivityTap?.call(a);
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isPrimary ? 0.13 : 0.06),
            borderRadius: sukoonGlassPetalRadius(
              18,
              Directionality.of(context),
            ),
            border: isPrimary
                ? Border.all(
                    color: a.resolvedAccent.withValues(alpha: 0.5),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _tile(context, a, size: 36),
                  const SizedBox(width: 11),
                  Expanded(child: _titleBlock(a, compact: true)),
                  if (a.priority == SukoonActivityPriority.critical ||
                      a.priority == SukoonActivityPriority.high) ...<Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: a.resolvedAccent.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        a.priority.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: a.resolvedAccent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (a.valueText != null)
                    Text(
                      a.valueText!,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: a.resolvedAccent,
                      ),
                    ),
                  Semantics(
                    button: true,
                    label: 'إنهاء ${a.title}',
                    child: GestureDetector(
                      onTap: () {
                        if (widget.onDismissActivity != null) {
                          widget.onDismissActivity!(a);
                        } else {
                          _c.remove(a.id);
                        }
                        if (_c.isEmpty) setState(() => _expanded = false);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 8),
                        child: Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: SukoonGlassColors.inkDark.withValues(
                            alpha: 0.55,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (a.progress != null) ...<Widget>[
                const SizedBox(height: 9),
                _progressBar(a),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Camera lens dot inside the empty compact island.
class _LensDot extends StatelessWidget {
  const _LensDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: SukoonGlassColors.islandLens,
        shape: BoxShape.circle,
      ),
    );
  }
}
