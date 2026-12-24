// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Notify v2 (نظام إشعارات سكون): one notification model, one
// delivery API that routes to the Island, a floating banner, a toast, or
// silence — plus a full notification center with grouping, swipe actions
// and undo, and quiet-hours / focus filtering. Arabic RTL is first-class:
// swipe directions, alignments and relative times are all direction- and
// locale-aware. Reduced-motion and semantics are honoured throughout.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../filled_button.dart';
import '../../icon_button.dart';
import '../../icons.dart';
import '../../material.dart';
import '../../scaffold.dart';
import '../../snack_bar.dart';
import '../../text_button.dart';
import '../../theme_data.dart' show VisualDensity;
import '../../time.dart';
import '../app/sukoon_app.dart';
import '../island/sukoon_island.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';
import 'sukoon_feedback.dart';
import 'sukoon_haptics.dart';

/// How loudly a notification may interrupt. Higher priority breaks
/// through quiet hours (see [SukoonQuietHours.allowPriority]) and jumps
/// the Island queue.
enum SukoonNotifyPriority { low, normal, high, critical }

/// Where [SukoonNotify.show] delivers a notification.
enum SukoonNotifyChannel {
  /// The floating Sukoon Island pill (falls back to [banner] when no
  /// `SukoonIslandHost` is an ancestor of the calling context).
  island,

  /// A floating top banner (auto-dismiss, swipe up to dismiss).
  banner,

  /// A bottom toast via [SukoonToast].
  toast,

  /// Stored in the center only; nothing pops up.
  silent,
}

/// How [SukoonNotificationCenter] groups its rows.
enum SukoonNotifyGrouping { day, category, none }

/// One tappable action on a [SukoonNotification] (e.g. «رد», «أرشفة»).
class SukoonNotificationAction {
  const SukoonNotificationAction({
    required this.label,
    this.icon,
    this.onPressed,
    this.destructive = false,
  });

  /// Button label (Arabic by default in Sukoon apps).
  final String label;

  /// Optional leading icon.
  final IconData? icon;

  /// Called when tapped; the notification is also marked read.
  final VoidCallback? onPressed;

  /// Rendered in the error color when true.
  final bool destructive;
}

/// A single notification: the one model behind the Island, the banner,
/// the toast and the notification center.
///
/// ```dart
/// final n = SukoonNotification(
///   id: 'msg-42',
///   title: 'سارة',
///   body: 'وصلت الرسالة الجديدة',
///   icon: Icons.chat_bubble_rounded,
///   category: 'الرسائل',
///   priority: SukoonNotifyPriority.high,
/// );
/// SukoonNotify.show(context, n, center: center);
/// ```
class SukoonNotification {
  SukoonNotification({
    required this.id,
    required this.title,
    this.body = '',
    this.icon = Icons.notifications_rounded,
    this.category = 'عام',
    this.appName,
    DateTime? time,
    this.read = false,
    this.actions = const <SukoonNotificationAction>[],
    this.progress,
    this.imageColor,
    this.priority = SukoonNotifyPriority.normal,
    this.onTap,
  }) : time = time ?? DateTime.now();

  /// Stable identity; the center de-duplicates and dismisses by it.
  final String id;

  /// Headline (sender, app event, …).
  final String title;

  /// Supporting preview text.
  final String body;

  /// Icon shown in the petal medallion.
  final IconData icon;

  /// Grouping bucket, e.g. «الرسائل», «الطلبات», «النظام».
  final String category;

  /// Optional source app name shown next to the category.
  final String? appName;

  /// When it arrived (defaults to now).
  final DateTime time;

  /// Whether the user has seen it.
  final bool read;

  /// Inline action buttons (first one is emphasised).
  final List<SukoonNotificationAction> actions;

  /// Optional determinate progress, 0..1 (downloads, uploads, trips).
  final double? progress;

  /// Seed-art tint: when set, the medallion becomes a small painted
  /// seed/petal artwork in this color instead of a flat container —
  /// a calm placeholder where a rich image would go.
  final Color? imageColor;

  /// Interruption level.
  final SukoonNotifyPriority priority;

  /// Called when the row / banner / island is tapped.
  final VoidCallback? onTap;

  /// Progress clamped to 0..1, or null when indeterminate/absent.
  double? get progressValue => progress?.clamp(0.0, 1.0);

  SukoonNotification copyWith({
    String? title,
    String? body,
    IconData? icon,
    String? category,
    String? appName,
    DateTime? time,
    bool? read,
    List<SukoonNotificationAction>? actions,
    double? progress,
    Color? imageColor,
    SukoonNotifyPriority? priority,
    VoidCallback? onTap,
  }) {
    return SukoonNotification(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      appName: appName ?? this.appName,
      time: time ?? this.time,
      read: read ?? this.read,
      actions: actions ?? this.actions,
      progress: progress ?? this.progress,
      imageColor: imageColor ?? this.imageColor,
      priority: priority ?? this.priority,
      onTap: onTap ?? this.onTap,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonNotification && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'SukoonNotification($id, $title)';
}

/// Quiet hours / focus window: inside it, only notifications at or above
/// [allowPriority] may interrupt; the rest are stored silently.
///
/// Overnight windows wrap midnight (`start: 23:00, end: 07:00`).
/// `start == end` means quiet all day.
class SukoonQuietHours {
  const SukoonQuietHours({
    required this.start,
    required this.end,
    this.allowPriority = SukoonNotifyPriority.critical,
    this.enabled = true,
  });

  /// A calm default night window, 23:00 → 07:00.
  static const SukoonQuietHours night = SukoonQuietHours(
    start: TimeOfDay(hour: 23, minute: 0),
    end: TimeOfDay(hour: 7, minute: 0),
  );

  /// Window start (inclusive).
  final TimeOfDay start;

  /// Window end (exclusive).
  final TimeOfDay end;

  /// Minimum priority allowed to interrupt inside the window.
  final SukoonNotifyPriority allowPriority;

  /// Master switch.
  final bool enabled;

  static int _minutes(TimeOfDay t) => t.hour * 60 + t.minute;

  /// Whether [at] falls inside the quiet window. Pure.
  bool isQuietAt(DateTime at) {
    if (!enabled) return false;
    final int now = at.hour * 60 + at.minute;
    final int s = _minutes(start);
    final int e = _minutes(end);
    if (s == e) return true; // all day
    if (s < e) return now >= s && now < e;
    return now >= s || now < e; // overnight wrap
  }

  /// Whether a notification of [priority] may interrupt at [at]. Pure.
  bool shouldDeliver({
    required DateTime at,
    SukoonNotifyPriority priority = SukoonNotifyPriority.normal,
  }) {
    if (!isQuietAt(at)) return true;
    return priority.index >= allowPriority.index;
  }

  SukoonQuietHours copyWith({
    TimeOfDay? start,
    TimeOfDay? end,
    SukoonNotifyPriority? allowPriority,
    bool? enabled,
  }) {
    return SukoonQuietHours(
      start: start ?? this.start,
      end: end ?? this.end,
      allowPriority: allowPriority ?? this.allowPriority,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// Pure delivery decision used by [SukoonNotify.show]: with no
/// [quietHours] everything delivers; inside the window only priorities
/// at/above [SukoonQuietHours.allowPriority] do.
bool sukoonNotifyShouldDeliver({
  required DateTime at,
  SukoonNotifyPriority priority = SukoonNotifyPriority.normal,
  SukoonQuietHours? quietHours,
}) {
  if (quietHours == null) return true;
  return quietHours.shouldDeliver(at: at, priority: priority);
}

/// Arabic relative time: «الآن», «قبل ٥ دقائق», «قبل ساعتين», «أمس»,
/// «قبل ٣ أيام», then a plain `d/m` date. Pure and testable.
String sukoonRelativeTimeArabic(DateTime time, {DateTime? now}) {
  final DateTime ref = now ?? DateTime.now();
  final Duration diff = ref.difference(time);
  if (diff.isNegative || diff.inSeconds < 45) return 'الآن';
  String digits(int v) => v.toString().replaceAllMapped(
    RegExp('[0-9]'),
    (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
  );
  String unit(int v, String one, String two, String few, String many) {
    if (v == 1) return 'قبل $one';
    if (v == 2) return 'قبل $two';
    if (v <= 10) return 'قبل ${digits(v)} $few';
    return 'قبل ${digits(v)} $many';
  }

  if (diff.inMinutes < 60) {
    return unit(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق', 'دقيقة');
  }
  if (diff.inHours < 24) {
    return unit(diff.inHours, 'ساعة', 'ساعتين', 'ساعات', 'ساعة');
  }
  final DateTime day = DateTime(time.year, time.month, time.day);
  final DateTime refDay = DateTime(ref.year, ref.month, ref.day);
  final int days = refDay.difference(day).inDays;
  if (days <= 1) return 'أمس';
  if (days < 7) return unit(days, 'يوم', 'يومين', 'أيام', 'يومًا');
  return '${digits(time.day)}/${digits(time.month)}';
}

/// The notification store: a [ChangeNotifier] holding every
/// notification, newest first, with read state, removal (undo-friendly)
/// and grouping for [SukoonNotificationCenter].
class SukoonNotifyCenter extends ChangeNotifier {
  SukoonNotifyCenter([Iterable<SukoonNotification> initial = const []]) {
    _items.addAll(initial);
    _sort();
  }

  final List<SukoonNotification> _items = <SukoonNotification>[];

  void _sort() => _items.sort((a, b) => b.time.compareTo(a.time));

  /// All notifications, newest first (unmodifiable view).
  List<SukoonNotification> get notifications =>
      List<SukoonNotification>.unmodifiable(_items);

  /// How many are still unread.
  int get unreadCount => _items.where((n) => !n.read).length;

  bool get isEmpty => _items.isEmpty;
  int get length => _items.length;

  SukoonNotification? byId(String id) {
    for (final SukoonNotification n in _items) {
      if (n.id == id) return n;
    }
    return null;
  }

  int indexOf(String id) => _items.indexWhere((n) => n.id == id);

  /// Add (or replace, when the id already exists — e.g. progress
  /// updates for the same download).
  void add(SukoonNotification notification) {
    _items.removeWhere((n) => n.id == notification.id);
    _items.add(notification);
    _sort();
    notifyListeners();
  }

  void addAll(Iterable<SukoonNotification> notifications) {
    for (final SukoonNotification n in notifications) {
      _items.removeWhere((e) => e.id == n.id);
      _items.add(n);
    }
    _sort();
    notifyListeners();
  }

  /// Re-insert at a previous position — the undo path for swipe removal.
  void insert(int index, SukoonNotification notification) {
    _items.removeWhere((n) => n.id == notification.id);
    _items.insert(index.clamp(0, _items.length), notification);
    notifyListeners();
  }

  void markRead(String id) {
    final int i = indexOf(id);
    if (i < 0 || _items[i].read) return;
    _items[i] = _items[i].copyWith(read: true);
    notifyListeners();
  }

  void markUnread(String id) {
    final int i = indexOf(id);
    if (i < 0 || !_items[i].read) return;
    _items[i] = _items[i].copyWith(read: false);
    notifyListeners();
  }

  /// Mark everything read, or only one [category].
  void markAllRead({String? category}) {
    bool changed = false;
    for (int i = 0; i < _items.length; i++) {
      if (!_items[i].read &&
          (category == null || _items[i].category == category)) {
        _items[i] = _items[i].copyWith(read: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// Remove by id; returns the removed item (for undo), or null.
  SukoonNotification? remove(String id) {
    final int i = indexOf(id);
    if (i < 0) return null;
    final SukoonNotification removed = _items.removeAt(i);
    notifyListeners();
    return removed;
  }

  /// Clear all, or only the read ones with [onlyRead].
  void clear({bool onlyRead = false}) {
    if (_items.isEmpty) return;
    if (onlyRead) {
      _items.removeWhere((n) => n.read);
    } else {
      _items.clear();
    }
    notifyListeners();
  }

  /// Grouped by category; groups ordered by their newest item.
  Map<String, List<SukoonNotification>> groupedByCategory() {
    final Map<String, List<SukoonNotification>> out =
        <String, List<SukoonNotification>>{};
    for (final SukoonNotification n in _items) {
      out.putIfAbsent(n.category, () => <SukoonNotification>[]).add(n);
    }
    return out;
  }

  /// Grouped under «اليوم» / «أمس» / «أقدم» relative to [now].
  Map<String, List<SukoonNotification>> groupedByDay({DateTime? now}) {
    final DateTime ref = now ?? DateTime.now();
    final DateTime today = DateTime(ref.year, ref.month, ref.day);
    final Map<String, List<SukoonNotification>> out =
        <String, List<SukoonNotification>>{};
    for (final SukoonNotification n in _items) {
      final DateTime day = DateTime(n.time.year, n.time.month, n.time.day);
      final int delta = today.difference(day).inDays;
      final String label = delta <= 0
          ? 'اليوم'
          : delta == 1
          ? 'أمس'
          : 'أقدم';
      out.putIfAbsent(label, () => <SukoonNotification>[]).add(n);
    }
    return out;
  }

  /// Grouping dispatcher used by the center widget.
  Map<String, List<SukoonNotification>> grouped(
    SukoonNotifyGrouping grouping, {
    DateTime? now,
  }) {
    return switch (grouping) {
      SukoonNotifyGrouping.category => groupedByCategory(),
      SukoonNotifyGrouping.day => groupedByDay(now: now),
      SukoonNotifyGrouping.none => <String, List<SukoonNotification>>{
        '': List<SukoonNotification>.of(_items),
      },
    };
  }
}

/// Unified delivery: store in the center, respect quiet hours, then
/// route to Island / banner / toast / silence.
///
/// ```dart
/// SukoonNotify.show(context, n,
///     channel: SukoonNotifyChannel.banner,
///     center: center, quietHours: SukoonQuietHours.night);
/// ```
abstract final class SukoonNotify {
  static OverlayEntry? _bannerEntry;

  /// Deliver [notification]; returns the channel actually used
  /// ([SukoonNotifyChannel.silent] when quiet hours held it back, or
  /// banner when the Island has no host in this context).
  static SukoonNotifyChannel show(
    BuildContext context,
    SukoonNotification notification, {
    SukoonNotifyChannel channel = SukoonNotifyChannel.island,
    SukoonNotifyCenter? center,
    SukoonQuietHours? quietHours,
    DateTime? now,
    Duration duration = const Duration(seconds: 5),
  }) {
    center?.add(notification);
    final bool deliver = sukoonNotifyShouldDeliver(
      at: now ?? DateTime.now(),
      priority: notification.priority,
      quietHours: quietHours,
    );
    if (!deliver || channel == SukoonNotifyChannel.silent) {
      return SukoonNotifyChannel.silent;
    }
    void tapped() {
      center?.markRead(notification.id);
      notification.onTap?.call();
    }

    switch (channel) {
      case SukoonNotifyChannel.island:
        final bool hasHost =
            context.findAncestorWidgetOfExactType<SukoonIslandHost>() != null;
        if (!hasHost) {
          banner(context, notification, duration: duration, onTap: tapped);
          return SukoonNotifyChannel.banner;
        }
        SukoonIsland.show(
          context,
          SukoonIslandContent(
            id: 'sukoon-notify-${notification.id}',
            duration: duration,
            priority: switch (notification.priority) {
              SukoonNotifyPriority.low => SukoonIslandPriority.low,
              SukoonNotifyPriority.normal => SukoonIslandPriority.normal,
              SukoonNotifyPriority.high => SukoonIslandPriority.high,
              SukoonNotifyPriority.critical => SukoonIslandPriority.critical,
            },
            onTap: tapped,
            compact: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(notification.icon, size: 19, color: _islandAccent),
                const SizedBox(width: SukoonSpacing.xs),
                Flexible(
                  child: Text(
                    notification.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: SukoonType.arabicFamily,
                      fontFamilyFallback: <String>[SukoonType.latinFamily],
                    ),
                  ),
                ),
                if (!notification.read) ...<Widget>[
                  const SizedBox(width: SukoonSpacing.xs),
                  const SukoonSeedDot(size: 7),
                ],
              ],
            ),
            expanded: _IslandExpanded(notification: notification),
            expandedHeight: notification.actions.isEmpty ? 118 : 158,
          ),
        );
        return SukoonNotifyChannel.island;
      case SukoonNotifyChannel.banner:
        banner(context, notification, duration: duration, onTap: tapped);
        return SukoonNotifyChannel.banner;
      case SukoonNotifyChannel.toast:
        final SukoonNotificationAction? first = notification.actions.isEmpty
            ? null
            : notification.actions.first;
        SukoonToast.show(
          context,
          notification.body.isEmpty
              ? notification.title
              : '${notification.title} — ${notification.body}',
          icon: notification.icon,
          actionLabel: first?.label,
          onAction: first == null
              ? null
              : () {
                  center?.markRead(notification.id);
                  first.onPressed?.call();
                },
          duration: duration,
        );
        return SukoonNotifyChannel.toast;
      case SukoonNotifyChannel.silent:
        return SukoonNotifyChannel.silent;
    }
  }

  static const Color _islandAccent = Color(0xFF7FD1B9);

  /// Show the floating top banner directly (replaces any current one).
  static void banner(
    BuildContext context,
    SukoonNotification notification, {
    Duration duration = const Duration(seconds: 5),
    VoidCallback? onTap,
  }) {
    dismissBanner();
    final OverlayState overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => Positioned(
        top: MediaQuery.paddingOf(context).top + SukoonSpacing.sm,
        left: SukoonSpacing.md,
        right: SukoonSpacing.md,
        child: SukoonNotifyBanner(
          notification: notification,
          duration: duration,
          onTap: onTap,
          onDismissed: () {
            if (_bannerEntry == entry) _bannerEntry = null;
            entry.remove();
          },
        ),
      ),
    );
    _bannerEntry = entry;
    overlay.insert(entry);
  }

  /// Remove the current banner, if any.
  static void dismissBanner() {
    _bannerEntry?.remove();
    _bannerEntry = null;
  }
}

class _IslandExpanded extends StatelessWidget {
  const _IslandExpanded({required this.notification});

  final SukoonNotification notification;

  @override
  Widget build(BuildContext context) {
    const TextStyle title = TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      fontFamily: SukoonType.arabicFamily,
      fontFamilyFallback: <String>[SukoonType.latinFamily],
    );
    final TextStyle sub = TextStyle(
      color: Colors.white.withValues(alpha: 0.72),
      fontSize: 13,
      fontFamily: SukoonType.arabicFamily,
      fontFamilyFallback: <String>[SukoonType.latinFamily],
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: const ShapeDecoration(
                color: Color(0xFF1E4A3C),
                shape: SukoonPetalBorder(radius: 18, seedRadius: 8),
              ),
              child: Icon(
                notification.icon,
                color: SukoonNotify._islandAccent,
                size: 24,
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(notification.title, style: title, maxLines: 1),
                  if (notification.body.isNotEmpty)
                    Text(
                      notification.body,
                      style: sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Text(sukoonRelativeTimeArabic(notification.time), style: sub),
          ],
        ),
        if (notification.actions.isNotEmpty) ...<Widget>[
          const SizedBox(height: SukoonSpacing.sm),
          Wrap(
            spacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonNotificationAction a in notification.actions)
                TextButton(
                  onPressed: () {
                    SukoonIsland.dismiss();
                    a.onPressed?.call();
                  },
                  child: Text(a.label),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The floating top banner: petal card, auto-dismiss after [duration],
/// swipe up (or the close button) to dismiss, tap to act.
class SukoonNotifyBanner extends StatefulWidget {
  const SukoonNotifyBanner({
    super.key,
    required this.notification,
    this.duration = const Duration(seconds: 5),
    this.onTap,
    this.onDismissed,
  });

  final SukoonNotification notification;

  /// Auto-dismiss delay; [Duration.zero] keeps it until dismissed.
  final Duration duration;

  /// Tap handler (defaults to the notification's own onTap).
  final VoidCallback? onTap;

  /// Called once the banner has left (auto, swipe, close, or tap).
  final VoidCallback? onDismissed;

  @override
  State<SukoonNotifyBanner> createState() => _SukoonNotifyBannerState();
}

class _SukoonNotifyBannerState extends State<SukoonNotifyBanner> {
  Timer? _timer;
  double _dragDy = 0;
  bool _gone = false;
  bool _entered = false;

  @override
  void initState() {
    super.initState();
    if (widget.duration > Duration.zero) {
      _timer = Timer(widget.duration, _dismiss);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _dismiss() {
    if (_gone) return;
    _gone = true;
    _timer?.cancel();
    widget.onDismissed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduce = context.reduceMotion;
    return Semantics(
      container: true,
      button: true,
      label: 'إشعار: ${widget.notification.title}. ${widget.notification.body}',
      onTap: () {
        (widget.onTap ?? widget.notification.onTap)?.call();
        _dismiss();
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          (widget.onTap ?? widget.notification.onTap)?.call();
          _dismiss();
        },
        onVerticalDragUpdate: (DragUpdateDetails d) {
          setState(() => _dragDy = math.min(0, _dragDy + d.delta.dy));
        },
        onVerticalDragEnd: (DragEndDetails d) {
          if (_dragDy < -36 || (d.primaryVelocity ?? 0) < -420) {
            _dismiss();
          } else {
            setState(() => _dragDy = 0);
          }
        },
        child: AnimatedSlide(
          offset: Offset(0, _entered ? _dragDy / 160 : -1.4),
          duration: reduce
              ? Duration.zero
              : _dragDy == 0
              ? SukoonMotion.settle
              : const Duration(milliseconds: 60),
          curve: SukoonMotion.bloomCurve,
          child: AnimatedOpacity(
            opacity: _entered ? 1 : 0,
            duration: reduce ? Duration.zero : SukoonMotion.bloom,
            child: Material(
              color: Colors.transparent,
              child: _NotificationCard(
                notification: widget.notification,
                elevated: true,
                onClose: _dismiss,
                onAction: (_) => _dismiss(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared rich row/card: medallion (or seed art), title, body, meta line,
/// progress, priority chip, unread seed dot, action buttons.
class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    this.elevated = false,
    this.onClose,
    this.onAction,
  });

  final SukoonNotification notification;
  final bool elevated;
  final VoidCallback? onClose;

  /// Notified after an action runs (banner dismisses itself).
  final void Function(SukoonNotificationAction action)? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final SukoonNotification n = notification;
    final Color tint = n.imageColor ?? scheme.primary;
    final String meta = <String>[
      if (n.appName != null && n.appName!.isNotEmpty) n.appName!,
      n.category,
      sukoonRelativeTimeArabic(n.time),
    ].join(' • ');
    return Container(
      decoration: ShapeDecoration(
        color: n.read
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          seedRadius: 9,
          side: BorderSide(
            color: n.read
                ? scheme.outlineVariant
                : scheme.primary.withValues(alpha: 0.35),
          ),
        ),
        shadows: elevated
            ? <BoxShadow>[
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _Medallion(notification: n, tint: tint),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: n.read
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (n.priority == SukoonNotifyPriority.critical ||
                            n.priority == SukoonNotifyPriority.high)
                          _PriorityChip(priority: n.priority),
                        if (!n.read) ...<Widget>[
                          const SizedBox(width: SukoonSpacing.xs),
                          const SukoonSeedDot(size: 8),
                        ],
                        if (onClose != null)
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'إغلاق',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: onClose,
                          ),
                      ],
                    ),
                    if (n.body.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      meta,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (n.progressValue != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Semantics(
              label: 'التقدم',
              value: '${(n.progressValue! * 100).round()}٪',
              child: Row(
                children: <Widget>[
                  Expanded(child: _SeedProgress(value: n.progressValue!)),
                  const SizedBox(width: SukoonSpacing.xs),
                  Text(
                    '${(n.progressValue! * 100).round()}٪',
                    style: context.textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ],
          if (n.actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xs),
            Wrap(
              spacing: SukoonSpacing.xs,
              runSpacing: SukoonSpacing.xxs,
              children: <Widget>[
                for (int i = 0; i < n.actions.length; i++)
                  if (i == 0 && !n.actions[i].destructive)
                    FilledButton.tonalIcon(
                      onPressed: () {
                        n.actions[i].onPressed?.call();
                        onAction?.call(n.actions[i]);
                      },
                      icon: n.actions[i].icon == null
                          ? const SizedBox.shrink()
                          : Icon(n.actions[i].icon, size: 17),
                      label: Text(n.actions[i].label),
                    )
                  else
                    TextButton.icon(
                      style: n.actions[i].destructive
                          ? TextButton.styleFrom(foregroundColor: scheme.error)
                          : null,
                      onPressed: () {
                        n.actions[i].onPressed?.call();
                        onAction?.call(n.actions[i]);
                      },
                      icon: n.actions[i].icon == null
                          ? const SizedBox.shrink()
                          : Icon(n.actions[i].icon, size: 17),
                      label: Text(n.actions[i].label),
                    ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  const _PriorityChip({required this.priority});

  final SukoonNotifyPriority priority;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final bool critical = priority == SukoonNotifyPriority.critical;
    final Color bg = critical
        ? scheme.errorContainer
        : scheme.tertiaryContainer;
    final Color fg = critical
        ? scheme.onErrorContainer
        : scheme.onTertiaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: ShapeDecoration(
        color: bg,
        shape: const SukoonPetalBorder(radius: 999, seedRadius: 999),
      ),
      child: Text(
        critical ? 'عاجل' : 'مهم',
        style: context.textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SeedProgress extends StatelessWidget {
  const _SeedProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        return Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            AnimatedContainer(
              duration: context.reduceMotion
                  ? Duration.zero
                  : SukoonMotion.settle,
              curve: SukoonMotion.travelCurve,
              height: 6,
              width: c.maxWidth * value,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            PositionedDirectional(
              start: (c.maxWidth * value - 5).clamp(0, c.maxWidth - 10),
              top: -2,
              child: const SukoonSeedDot(size: 10),
            ),
          ],
        );
      },
    );
  }
}

/// Petal medallion; with [SukoonNotification.imageColor] it paints a
/// small seed-art placeholder (petals + golden seed) behind the icon.
class _Medallion extends StatelessWidget {
  const _Medallion({required this.notification, required this.tint});

  final SukoonNotification notification;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final bool art = notification.imageColor != null;
    return Container(
      width: 48,
      height: 48,
      decoration: ShapeDecoration(
        color: art
            ? tint.withValues(alpha: 0.16)
            : scheme.primaryContainer.withValues(alpha: 0.75),
        shape: const SukoonPetalBorder(radius: 18, seedRadius: 8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (art)
            Positioned.fill(
              child: CustomPaint(painter: _SeedArtPainter(color: tint)),
            ),
          Icon(
            notification.icon,
            size: 23,
            color: art ? tint : scheme.onPrimaryContainer,
          ),
        ],
      ),
    );
  }
}

class _SeedArtPainter extends CustomPainter {
  const _SeedArtPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final Paint petal = Paint()..color = color.withValues(alpha: 0.28);
    for (int i = 0; i < 5; i++) {
      final double a = i * math.pi * 2 / 5 - math.pi / 2;
      final Offset p = c + Offset(math.cos(a), math.sin(a)) * size.width * 0.27;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a + math.pi / 2);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * 0.24,
          height: size.width * 0.42,
        ),
        petal,
      );
      canvas.restore();
    }
    canvas.drawCircle(
      c,
      size.width * 0.11,
      Paint()..color = color.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_SeedArtPainter old) => old.color != color;
}

/// The notification center: grouped rich rows, working swipe-to-dismiss
/// (start side = أرشفة, end side = حذف, both RTL-aware with undo),
/// mark-all-read, clear-all, and a calm empty state.
///
/// ```dart
/// SukoonNotificationCenter(controller: center)
/// ```
class SukoonNotificationCenter extends StatelessWidget {
  const SukoonNotificationCenter({
    super.key,
    required this.controller,
    this.grouping = SukoonNotifyGrouping.day,
    this.title = 'الإشعارات',
    this.showHeader = true,
    this.emptyTitle = 'لا إشعارات بعد',
    this.emptyMessage = 'حين يصلك جديد سيظهر هنا بهدوء.',
    this.onTapNotification,
    this.padding = const EdgeInsets.all(SukoonSpacing.page),
  });

  /// The store to render (listens and rebuilds automatically).
  final SukoonNotifyCenter controller;

  /// Day / category / flat grouping.
  final SukoonNotifyGrouping grouping;

  final String title;
  final bool showHeader;
  final String emptyTitle;
  final String emptyMessage;

  /// Extra tap hook (the item is marked read and its own onTap runs).
  final void Function(SukoonNotification notification)? onTapNotification;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, Widget? _) {
        final scheme = context.colors;
        final Map<String, List<SukoonNotification>> groups = controller.grouped(
          grouping,
        );
        // Flatten to header/row items for ListView.builder.
        final List<Object> items = <Object>[];
        groups.forEach((String label, List<SukoonNotification> list) {
          if (label.isNotEmpty) items.add(label);
          items.addAll(list);
        });
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (showHeader)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  SukoonSpacing.page,
                  SukoonSpacing.md,
                  SukoonSpacing.page,
                  SukoonSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        title,
                        style: context.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (controller.unreadCount > 0) ...<Widget>[
                      const SizedBox(width: SukoonSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 2,
                        ),
                        decoration: ShapeDecoration(
                          color: scheme.primary,
                          shape: const SukoonPetalBorder(
                            radius: 999,
                            seedRadius: 999,
                          ),
                        ),
                        child: Text(
                          '${controller.unreadCount}',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    TextButton.icon(
                      onPressed: controller.unreadCount == 0
                          ? null
                          : () {
                              unawaited(SukoonHaptics.tick());
                              controller.markAllRead();
                            },
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: const Text('قراءة الكل'),
                    ),
                    IconButton(
                      tooltip: 'مسح الكل',
                      onPressed: controller.isEmpty ? null : controller.clear,
                      icon: const Icon(Icons.delete_sweep_outlined),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: controller.isEmpty
                  ? _EmptyCenter(title: emptyTitle, message: emptyMessage)
                  : ListView.builder(
                      padding: padding,
                      itemCount: items.length,
                      itemBuilder: (BuildContext context, int i) {
                        final Object item = items[i];
                        if (item is String) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: SukoonSpacing.md,
                              bottom: SukoonSpacing.xs,
                            ),
                            child: Row(
                              children: <Widget>[
                                const SukoonSeedDot(size: 7),
                                const SizedBox(width: SukoonSpacing.xs),
                                Text(
                                  item,
                                  style: context.textTheme.titleSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        final SukoonNotification n = item as SukoonNotification;
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: SukoonSpacing.sm,
                          ),
                          child: _DismissibleRow(
                            notification: n,
                            controller: controller,
                            onTap: () {
                              controller.markRead(n.id);
                              n.onTap?.call();
                              onTapNotification?.call(n);
                            },
                            onAction: (_) => controller.markRead(n.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DismissibleRow extends StatelessWidget {
  const _DismissibleRow({
    required this.notification,
    required this.controller,
    required this.onTap,
    required this.onAction,
  });

  final SukoonNotification notification;
  final SukoonNotifyCenter controller;
  final VoidCallback onTap;
  final void Function(SukoonNotificationAction action) onAction;

  Widget _panel(
    BuildContext context, {
    required Color color,
    required IconData icon,
    required String label,
    required AlignmentGeometry alignment,
  }) {
    return Container(
      decoration: ShapeDecoration(
        color: color,
        shape: const SukoonPetalBorder(radius: SukoonRadius.md, seedRadius: 9),
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.lg),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontFamily: SukoonType.arabicFamily,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final SukoonNotification n = notification;
    return Dismissible(
      key: ValueKey<String>('sukoon-notify-${n.id}'),
      direction: DismissDirection.horizontal,
      dismissThresholds: const <DismissDirection, double>{
        DismissDirection.startToEnd: 0.35,
        DismissDirection.endToStart: 0.35,
      },
      movementDuration: context.reduceMotion
          ? const Duration(milliseconds: 60)
          : SukoonMotion.bloom,
      resizeDuration: context.reduceMotion
          ? const Duration(milliseconds: 60)
          : SukoonMotion.quick,
      background: _panel(
        context,
        color: scheme.primary,
        icon: Icons.archive_outlined,
        label: 'أرشفة',
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _panel(
        context,
        color: scheme.error,
        icon: Icons.delete_outline_rounded,
        label: 'حذف',
        alignment: AlignmentDirectional.centerEnd,
      ),
      onDismissed: (DismissDirection direction) {
        final int index = controller.indexOf(n.id);
        final SukoonNotification? removed = controller.remove(n.id);
        if (removed == null) return;
        unawaited(SukoonHaptics.tick());
        final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(
          context,
        );
        messenger?.showSnackBar(
          SnackBar(
            content: Text(
              direction == DismissDirection.startToEnd
                  ? 'تمت أرشفة الإشعار'
                  : 'تم حذف الإشعار',
            ),
            action: SnackBarAction(
              label: 'تراجع',
              onPressed: () =>
                  controller.insert(index < 0 ? 0 : index, removed),
            ),
          ),
        );
      },
      child: Semantics(
        container: true,
        button: true,
        label:
            '${n.read ? 'إشعار' : 'إشعار غير مقروء'}: ${n.title}. '
            '${n.body} ${sukoonRelativeTimeArabic(n.time)}',
        onTap: onTap,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: _NotificationCard(notification: n, onAction: onAction),
        ),
      ),
    );
  }
}

class _EmptyCenter extends StatelessWidget {
  const _EmptyCenter({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SukoonSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: ShapeDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.55),
                shape: const SukoonPetalBorder(radius: 36, seedRadius: 14),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _SeedArtPainter(color: scheme.primary),
                    ),
                  ),
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 40,
                    color: scheme.onPrimaryContainer,
                  ),
                ],
              ),
            ),
            const SizedBox(height: SukoonSpacing.md),
            Text(
              title,
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: SukoonSpacing.xxs),
            Text(
              message,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
