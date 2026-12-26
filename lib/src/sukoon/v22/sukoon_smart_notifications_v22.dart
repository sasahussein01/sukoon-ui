// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v22 — smart notifications: auto-grouping, a calm morning
/// summary, and per-channel delivery rules (quiet hours, digest,
/// hourly caps) with a deterministic decision engine.
///
///  * [SukoonSmartNotification] — one notification as data (app,
///    channel, category, v21 [SukoonNotificationImportance], time,
///    read state). Your app feeds these from its real notification
///    plugin / push payloads; nothing here posts or fetches anything.
///  * [SukoonAutoGrouper] — collapses bursts from the same app +
///    channel into [SukoonNotificationGroup]s so the shade stays calm.
///  * [SukoonMorningSummary] + [SukoonMorningSummaryCard] — "صباح
///    الخير، عندك ١٢ إشعارًا" with the highlights that actually matter
///    and how many the quiet hours held back.
///  * [SukoonChannelRule] + [SukoonChannelRuleEngine] — pure decision
///    logic: deliver now, fold into a group, hold for the digest, or
///    silence — with urgent (max-importance) items always breaking
///    through when the rule allows it.
///  * [SukoonSmartNotificationCenter] — the assembled surface:
///    morning summary header, auto groups you can expand, mark-read,
///    and channel-rule toggles. Self-contained simulated demo data
///    when no [SukoonSmartNotificationCenter.items] are passed.
///
/// Calm frosted glass, black island accents, petal corners, one gold
/// seed, Arabic RTL first, **no glow anywhere**.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';

import '../v21/sukoon_media_notif_v21.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20/v21 palette)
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

TextStyle _style(double size, FontWeight w, Color c, {double height = 1.35}) =>
    TextStyle(
      fontFamilyFallback: _fontFallback,
      fontSize: size,
      fontWeight: w,
      color: c,
      height: height,
    );

BorderRadius _petal(double r) => BorderRadius.only(
  topRight: Radius.circular(r),
  topLeft: Radius.circular(r),
  bottomLeft: Radius.circular(r),
  bottomRight: Radius.circular(r * 0.32),
);

/// Frosted matte glass panel: blur, translucent tint, hairline edge,
/// petal corners. No glow, no shadow bloom.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.dark = true,
    this.radius = 26,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final bool dark;
  final double radius;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return ClipRRect(
      borderRadius: _petal(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: dark
                ? const Color(0xFF1C241C).withValues(alpha: 0.82)
                : const Color(0xFFFBF9F1).withValues(alpha: 0.85),
            borderRadius: _petal(radius),
            border: Border.all(color: ink.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _SeedDot extends StatelessWidget {
  const _SeedDot({this.size = 8, this.color = _gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _CountPill extends StatelessWidget {
  const _CountPill(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 24),
    height: 24,
    padding: const EdgeInsets.symmetric(horizontal: 7),
    decoration: BoxDecoration(
      color: _gold,
      borderRadius: BorderRadius.circular(99),
    ),
    alignment: Alignment.center,
    child: Text(
      count > 99 ? '99+' : '$count',
      style: _style(12, FontWeight.w800, _inkDark),
    ),
  );
}

/// Small calm switch (gold seed when on). No Material Switch chrome.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.value,
    required this.onChanged,
    this.dark = true,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    return Semantics(
      toggled: value,
      button: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: 50,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? _deep : ink.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: ink.withValues(alpha: 0.12)),
          ),
          alignment: value
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? _gold : (dark ? _ivory : _inkDark),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

String _timeLabel(DateTime t, DateTime now) {
  final Duration d = now.difference(t);
  if (d.inMinutes < 1) return 'الآن';
  if (d.inMinutes < 60) return 'قبل ${d.inMinutes} د';
  if (d.inHours < 24) return 'قبل ${d.inHours} س';
  return 'قبل ${d.inDays} يوم';
}

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

/// One notification as plain data. Feed these from your push payloads
/// or local-notification log; Sukoon groups, summarises and decides.
@immutable
class SukoonSmartNotification {
  const SukoonSmartNotification({
    required this.id,
    required this.appName,
    required this.title,
    this.body = '',
    required this.channelId,
    this.category = 'general',
    this.importance = SukoonNotificationImportance.normal,
    required this.receivedAt,
    this.isRead = false,
  });

  final String id;
  final String appName;
  final String title;
  final String body;

  /// v21 channel id (`music`, `messages`, `calls`, … or your own).
  final String channelId;

  /// Free-form category (`chat`, `promo`, `otp`, …) for your rules.
  final String category;
  final SukoonNotificationImportance importance;
  final DateTime receivedAt;
  final bool isRead;

  /// Urgent = max importance (calls, alarms). The rule engine lets
  /// these break quiet hours when the rule allows it.
  bool get isUrgent => importance == SukoonNotificationImportance.max;

  SukoonSmartNotification copyWith({bool? isRead}) => SukoonSmartNotification(
    id: id,
    appName: appName,
    title: title,
    body: body,
    channelId: channelId,
    category: category,
    importance: importance,
    receivedAt: receivedAt,
    isRead: isRead ?? this.isRead,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonSmartNotification &&
      other.id == id &&
      other.appName == appName &&
      other.title == title &&
      other.body == body &&
      other.channelId == channelId &&
      other.category == category &&
      other.importance == importance &&
      other.receivedAt == receivedAt &&
      other.isRead == isRead;

  @override
  int get hashCode => Object.hash(
    id,
    appName,
    title,
    body,
    channelId,
    category,
    importance,
    receivedAt,
    isRead,
  );
}

/// A collapsed burst from one app + channel. [latest], [unreadCount]
/// and [summaryTitle] are derived from [items] unless you pass them
/// explicitly (e.g. when mirroring a system group summary).
@immutable
class SukoonNotificationGroup {
  SukoonNotificationGroup({
    required this.key,
    required this.appName,
    required this.channelId,
    required List<SukoonSmartNotification> items,
    SukoonSmartNotification? latest,
    int? unreadCount,
    String? summaryTitle,
  }) : items = List<SukoonSmartNotification>.unmodifiable(items),
       latest = latest ?? _latestOf(items),
       unreadCount =
           unreadCount ??
           items.where((SukoonSmartNotification n) => !n.isRead).length,
       summaryTitle = summaryTitle ?? _summaryOf(appName, items);

  /// Stable group key (`appName|channelId`, or `appName|channelId|id`
  /// for a lone notification that did not reach the group threshold).
  final String key;
  final String appName;
  final String channelId;

  /// Newest first (the grouper sorts; hand-built groups keep order).
  final List<SukoonSmartNotification> items;
  final SukoonSmartNotification latest;
  final int unreadCount;
  final String summaryTitle;

  bool get isSingle => items.length == 1;
  bool get hasUnread => unreadCount > 0;

  static SukoonSmartNotification _latestOf(
    List<SukoonSmartNotification> items,
  ) {
    assert(items.isNotEmpty, 'A notification group needs at least one item');
    SukoonSmartNotification best = items.first;
    for (final SukoonSmartNotification n in items) {
      if (n.receivedAt.isAfter(best.receivedAt)) best = n;
    }
    return best;
  }

  static String _summaryOf(
    String appName,
    List<SukoonSmartNotification> items,
  ) {
    if (items.length == 1) return items.first.title;
    return '$appName — ${items.length} إشعارات';
  }
}

/// Collapses notification bursts into calm groups.
abstract final class SukoonAutoGrouper {
  /// Groups [items] by app + channel. A bucket with at least
  /// [minGroupSize] items becomes one group; smaller buckets stay as
  /// single-item groups so nothing is ever dropped. Groups are sorted
  /// newest-first; items inside a group are newest-first too.
  static List<SukoonNotificationGroup> group(
    List<SukoonSmartNotification> items, {
    int minGroupSize = 3,
  }) {
    final Map<String, List<SukoonSmartNotification>> buckets =
        <String, List<SukoonSmartNotification>>{};
    for (final SukoonSmartNotification n in items) {
      buckets
          .putIfAbsent(
            '${n.appName}|${n.channelId}',
            () => <SukoonSmartNotification>[],
          )
          .add(n);
    }
    final List<SukoonNotificationGroup> out = <SukoonNotificationGroup>[];
    for (final MapEntry<String, List<SukoonSmartNotification>> e
        in buckets.entries) {
      final List<SukoonSmartNotification> sorted =
          List<SukoonSmartNotification>.of(e.value)..sort(
            (SukoonSmartNotification a, SukoonSmartNotification b) =>
                b.receivedAt.compareTo(a.receivedAt),
          );
      if (sorted.length >= minGroupSize) {
        out.add(
          SukoonNotificationGroup(
            key: e.key,
            appName: sorted.first.appName,
            channelId: sorted.first.channelId,
            items: sorted,
          ),
        );
      } else {
        for (final SukoonSmartNotification n in sorted) {
          out.add(
            SukoonNotificationGroup(
              key: '${e.key}|${n.id}',
              appName: n.appName,
              channelId: n.channelId,
              items: <SukoonSmartNotification>[n],
            ),
          );
        }
      }
    }
    out.sort(
      (SukoonNotificationGroup a, SukoonNotificationGroup b) =>
          b.latest.receivedAt.compareTo(a.latest.receivedAt),
    );
    return out;
  }
}

/// The calm morning digest: how much arrived, what matters, and how
/// much the quiet hours held back for you.
@immutable
class SukoonMorningSummary {
  const SukoonMorningSummary({
    required this.date,
    required this.total,
    required this.unread,
    required this.groups,
    this.highlights = const <String>[],
    this.quietHeld = 0,
  });

  final DateTime date;
  final int total;
  final int unread;

  /// The auto-groups behind the summary (see [groupCount]).
  final List<SukoonNotificationGroup> groups;

  /// Up to three "app: title" lines, urgent first, then newest.
  final List<String> highlights;

  /// Notifications quiet hours held back overnight.
  final int quietHeld;

  int get groupCount => groups.length;
  bool get isCalm => unread == 0;

  /// Builds a summary from raw [items]. [quietHeld] is supplied by
  /// your scheduler (how many it silenced/digested overnight).
  static SukoonMorningSummary build(
    List<SukoonSmartNotification> items, {
    DateTime? date,
    int quietHeld = 0,
  }) {
    final List<SukoonSmartNotification> unreadItems =
        items.where((SukoonSmartNotification n) => !n.isRead).toList()
          ..sort((SukoonSmartNotification a, SukoonSmartNotification b) {
            final int byImportance = b.importance.androidValue.compareTo(
              a.importance.androidValue,
            );
            if (byImportance != 0) return byImportance;
            return b.receivedAt.compareTo(a.receivedAt);
          });
    return SukoonMorningSummary(
      date: date ?? DateTime.now(),
      total: items.length,
      unread: unreadItems.length,
      groups: SukoonAutoGrouper.group(items),
      highlights: unreadItems
          .take(3)
          .map((SukoonSmartNotification n) => '${n.appName}: ${n.title}')
          .toList(),
      quietHeld: quietHeld,
    );
  }
}

/// Per-channel delivery policy: quiet window, digest mode, hourly cap,
/// auto-grouping, and whether urgent items may break through.
@immutable
class SukoonChannelRule {
  const SukoonChannelRule({
    required this.channelId,
    this.quietStartHour = 23,
    this.quietEndHour = 7,
    this.digest = true,
    this.maxPerHour = 6,
    this.autoGroup = true,
    this.allowUrgent = true,
  });

  final String channelId;

  /// Quiet window start/end (0–23). Windows may wrap midnight
  /// (23 → 7). Equal start/end disables quiet hours.
  final int quietStartHour;
  final int quietEndHour;

  /// Hold quiet/capped items for a digest instead of silencing them.
  final bool digest;

  /// Delivery cap per hour; 0 or negative means unlimited.
  final int maxPerHour;

  /// Fold bursts from this channel into one group notification.
  final bool autoGroup;

  /// Let max-importance items break quiet hours and caps.
  final bool allowUrgent;

  bool get quietEnabled => quietStartHour != quietEndHour;

  bool isQuietAt(DateTime time) {
    if (!quietEnabled) return false;
    final int h = time.hour;
    if (quietStartHour < quietEndHour) {
      return h >= quietStartHour && h < quietEndHour;
    }
    return h >= quietStartHour || h < quietEndHour;
  }

  SukoonChannelRule copyWith({
    int? quietStartHour,
    int? quietEndHour,
    bool? digest,
    int? maxPerHour,
    bool? autoGroup,
    bool? allowUrgent,
  }) => SukoonChannelRule(
    channelId: channelId,
    quietStartHour: quietStartHour ?? this.quietStartHour,
    quietEndHour: quietEndHour ?? this.quietEndHour,
    digest: digest ?? this.digest,
    maxPerHour: maxPerHour ?? this.maxPerHour,
    autoGroup: autoGroup ?? this.autoGroup,
    allowUrgent: allowUrgent ?? this.allowUrgent,
  );

  @override
  bool operator ==(Object other) =>
      other is SukoonChannelRule &&
      other.channelId == channelId &&
      other.quietStartHour == quietStartHour &&
      other.quietEndHour == quietEndHour &&
      other.digest == digest &&
      other.maxPerHour == maxPerHour &&
      other.autoGroup == autoGroup &&
      other.allowUrgent == allowUrgent;

  @override
  int get hashCode => Object.hash(
    channelId,
    quietStartHour,
    quietEndHour,
    digest,
    maxPerHour,
    autoGroup,
    allowUrgent,
  );
}

/// What the engine decided for one incoming notification.
enum SukoonDeliveryDecision {
  deliver('يُسلَّم الآن'),
  group('يُجمَّع مع إخوته'),
  digest('يُحفظ للملخّص'),
  silence('يُسكَت بهدوء');

  const SukoonDeliveryDecision(this.labelAr);

  final String labelAr;
}

/// Pure, deterministic delivery decisions. Order of checks:
/// urgent breakthrough → quiet hours → hourly cap → burst grouping →
/// deliver. Wire the result to your notification plugin; Sukoon only
/// decides, your app delivers.
abstract final class SukoonChannelRuleEngine {
  /// Pending same-channel items at which a new one folds into a group
  /// (so the third in a burst groups when [SukoonChannelRule.autoGroup]).
  static const int groupThreshold = 2;

  static SukoonDeliveryDecision decide({
    required SukoonSmartNotification item,
    required SukoonChannelRule rule,
    required DateTime now,
    int deliveredThisHour = 0,
    int sameChannelPending = 0,
  }) {
    if (item.isUrgent && rule.allowUrgent) {
      return SukoonDeliveryDecision.deliver;
    }
    if (rule.isQuietAt(now)) {
      return rule.digest
          ? SukoonDeliveryDecision.digest
          : SukoonDeliveryDecision.silence;
    }
    if (rule.maxPerHour > 0 && deliveredThisHour >= rule.maxPerHour) {
      return rule.digest
          ? SukoonDeliveryDecision.digest
          : SukoonDeliveryDecision.silence;
    }
    if (rule.autoGroup && sameChannelPending >= groupThreshold) {
      return SukoonDeliveryDecision.group;
    }
    return SukoonDeliveryDecision.deliver;
  }
}

// ---------------------------------------------------------------------------
// Morning summary card
// ---------------------------------------------------------------------------

/// "صباح الخير" digest card: totals, highlights, quiet-held count.
/// Calm glass with a gold seed; tap opens your full center.
class SukoonMorningSummaryCard extends StatelessWidget {
  const SukoonMorningSummaryCard({
    super.key,
    required this.summary,
    this.onOpen,
    this.dark = true,
  });

  final SukoonMorningSummary summary;
  final VoidCallback? onOpen;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final SukoonMorningSummary s = summary;
    return Semantics(
      button: onOpen != null,
      label: 'ملخّص الصباح',
      child: GestureDetector(
        onTap: onOpen,
        child: _Glass(
          dark: dark,
          radius: 30,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _gold.withValues(alpha: 0.18),
                      borderRadius: _petal(16),
                    ),
                    child: const Icon(
                      Icons.wb_sunny_rounded,
                      color: _gold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'صباح الخير',
                          style: _style(20, FontWeight.w800, ink),
                        ),
                        Text(
                          s.isCalm
                              ? 'لا شيء جديد — صباحك هادئ'
                              : '${s.unread} غير مقروء من ${s.total} '
                                    'في ${s.groupCount} مجموعات',
                          style: _style(13.5, FontWeight.w500, muted),
                        ),
                      ],
                    ),
                  ),
                  if (s.unread > 0) _CountPill(s.unread),
                ],
              ),
              if (s.highlights.isNotEmpty) ...<Widget>[
                const SizedBox(height: 14),
                for (final String h in s.highlights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Padding(
                          padding: EdgeInsets.only(top: 6),
                          child: _SeedDot(size: 7),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            h,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _style(14.5, FontWeight.w600, ink),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (s.quietHeld > 0) ...<Widget>[
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Icon(Icons.nightlight_round, size: 17, color: muted),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'ساعات الهدوء حجزت ${s.quietHeld} إشعارات '
                        'حتى تستيقظ',
                        style: _style(13, FontWeight.w500, muted),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Smart notification center
// ---------------------------------------------------------------------------

/// The assembled smart center: morning-summary header, auto-grouped
/// notifications (expand a group, tap an item to mark it read), and
/// per-channel rule toggles (quiet hours / digest / auto-group) whose
/// live decision for a sample incoming item is shown under each rule.
///
/// Pass [items] from your real notification log, or leave null for the
/// self-contained simulated demo set. State is local; wire
/// [onMarkRead] / [onRuleChanged] to persist to your backend/plugin.
class SukoonSmartNotificationCenter extends StatefulWidget {
  const SukoonSmartNotificationCenter({
    super.key,
    this.items,
    this.quietHeld = 4,
    this.onMarkRead,
    this.onRuleChanged,
    this.dark = true,
  });

  final List<SukoonSmartNotification>? items;

  /// Held-back count shown in the morning summary header.
  final int quietHeld;
  final ValueChanged<SukoonSmartNotification>? onMarkRead;
  final ValueChanged<SukoonChannelRule>? onRuleChanged;
  final bool dark;

  @override
  State<SukoonSmartNotificationCenter> createState() =>
      _SukoonSmartNotificationCenterState();
}

class _SukoonSmartNotificationCenterState
    extends State<SukoonSmartNotificationCenter> {
  late List<SukoonSmartNotification> _items;
  final Set<String> _expanded = <String>{};
  final Map<String, SukoonChannelRule> _rules = <String, SukoonChannelRule>{};

  @override
  void initState() {
    super.initState();
    _items = List<SukoonSmartNotification>.of(
      widget.items ?? _demoItems(DateTime.now()),
    );
    for (final SukoonSmartNotification n in _items) {
      _rules.putIfAbsent(
        n.channelId,
        () => SukoonChannelRule(channelId: n.channelId),
      );
    }
  }

  /// SIMULATED demo notifications (marked as such; nothing is fetched).
  static List<SukoonSmartNotification> _demoItems(DateTime now) {
    SukoonSmartNotification n(
      String id,
      String app,
      String title,
      String body,
      String channel,
      int minutesAgo, {
      SukoonNotificationImportance importance =
          SukoonNotificationImportance.normal,
      bool read = false,
    }) => SukoonSmartNotification(
      id: id,
      appName: app,
      title: title,
      body: body,
      channelId: channel,
      category: channel,
      importance: importance,
      receivedAt: now.subtract(Duration(minutes: minutesAgo)),
      isRead: read,
    );
    return <SukoonSmartNotification>[
      n(
        'm1',
        'سكون',
        'سارة',
        'وصلت البيت، الطريق كان هادئًا',
        'messages',
        6,
        importance: SukoonNotificationImportance.high,
      ),
      n(
        'm2',
        'سكون',
        'سارة',
        'أرسلت لك صور الحديقة',
        'messages',
        9,
        importance: SukoonNotificationImportance.high,
      ),
      n('m3', 'سكون', 'خالد', 'اجتماع الغد اتأكد', 'messages', 22),
      n('m4', 'سكون', 'خالد', 'هجيب القهوة معايا', 'messages', 25),
      n(
        'p1',
        'متجر الزيتون',
        'خصم ٢٠٪ اليوم',
        'على زيت الزيتون البكر',
        'promo',
        40,
        importance: SukoonNotificationImportance.min,
      ),
      n(
        'p2',
        'متجر الزيتون',
        'وصل جديد',
        'تمور المدينة الفاخرة',
        'promo',
        90,
        importance: SukoonNotificationImportance.min,
      ),
      n(
        'p3',
        'متجر الزيتون',
        'شحنتك في الطريق',
        'تصل قبل المغرب',
        'promo',
        140,
        importance: SukoonNotificationImportance.low,
      ),
      n(
        'c1',
        'الهاتف',
        'مكالمة فائتة — أمّي',
        'قبل ساعة تقريبًا',
        'calls',
        64,
        importance: SukoonNotificationImportance.max,
      ),
      n(
        'r1',
        'التقويم',
        'تذكير: مراجعة الإطلاق',
        'اليوم ١٢ ظهرًا',
        'reminders',
        120,
      ),
      n(
        'mu1',
        'سكون ميوزك',
        'ليل الزيتون',
        'فرقة الساحل — تُشغَّل الآن',
        'music',
        2,
        importance: SukoonNotificationImportance.low,
        read: true,
      ),
    ];
  }

  void _markRead(SukoonSmartNotification item) {
    if (item.isRead) return;
    setState(() {
      _items = _items
          .map(
            (SukoonSmartNotification n) =>
                n.id == item.id ? n.copyWith(isRead: true) : n,
          )
          .toList();
    });
    widget.onMarkRead?.call(item.copyWith(isRead: true));
  }

  void _markGroupRead(SukoonNotificationGroup group) {
    final Set<String> ids = group.items
        .map((SukoonSmartNotification n) => n.id)
        .toSet();
    setState(() {
      _items = _items
          .map(
            (SukoonSmartNotification n) =>
                ids.contains(n.id) ? n.copyWith(isRead: true) : n,
          )
          .toList();
    });
  }

  void _updateRule(SukoonChannelRule rule) {
    setState(() => _rules[rule.channelId] = rule);
    widget.onRuleChanged?.call(rule);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final DateTime now = DateTime.now();
    final SukoonMorningSummary summary = SukoonMorningSummary.build(
      _items,
      date: now,
      quietHeld: widget.quietHeld,
    );
    final List<SukoonNotificationGroup> groups = summary.groups;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const _SeedDot(size: 9),
            const SizedBox(width: 9),
            Text(
              'مركز الإشعارات الذكي',
              style: _style(23, FontWeight.w800, ink),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'تُجمَّع الضوضاء، ويبقى المهم فقط في المقدمة',
          style: _style(14, FontWeight.w500, muted),
        ),
        const SizedBox(height: 16),
        SukoonMorningSummaryCard(summary: summary, dark: dark),
        const SizedBox(height: 22),
        Text('الإشعارات', style: _style(17, FontWeight.w800, ink)),
        const SizedBox(height: 10),
        if (groups.isEmpty)
          _Glass(
            dark: dark,
            child: Text(
              'لا إشعارات — هدوء تام',
              style: _style(15, FontWeight.w600, muted),
            ),
          )
        else
          for (final SukoonNotificationGroup g in groups) ...<Widget>[
            _groupCard(g, now, dark),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 12),
        Text('قواعد القنوات', style: _style(17, FontWeight.w800, ink)),
        const SizedBox(height: 4),
        Text(
          'ساعات هدوء ١١م–٧ص، ملخّص صباحي، وتجميع تلقائي — '
          'والعاجل دائمًا يمر',
          style: _style(13.5, FontWeight.w500, muted),
        ),
        const SizedBox(height: 10),
        for (final SukoonChannelRule rule in _rules.values) ...<Widget>[
          _ruleCard(rule, now, dark),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _groupCard(SukoonNotificationGroup g, DateTime now, bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final SukoonChannelSpec channel = SukoonChannelSpec.byId(g.channelId);
    final bool expanded = _expanded.contains(g.key);
    return _Glass(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (g.isSingle) {
                _markRead(g.latest);
              } else {
                setState(() {
                  if (expanded) {
                    _expanded.remove(g.key);
                  } else {
                    _expanded.add(g.key);
                  }
                });
              }
            },
            child: Row(
              children: <Widget>[
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: channel.seedColor.withValues(alpha: 0.22),
                    borderRadius: _petal(15),
                  ),
                  child: Icon(channel.icon, size: 21, color: ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              g.isSingle ? g.latest.title : g.summaryTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _style(16, FontWeight.w800, ink),
                            ),
                          ),
                          if (g.hasUnread) ...<Widget>[
                            const SizedBox(width: 8),
                            const _SeedDot(size: 7),
                          ],
                        ],
                      ),
                      Text(
                        g.isSingle
                            ? '${g.appName} · ${_timeLabel(g.latest.receivedAt, now)}'
                                  '${g.latest.body.isEmpty ? '' : ' — ${g.latest.body}'}'
                            : 'الأحدث: ${g.latest.title} · '
                                  '${_timeLabel(g.latest.receivedAt, now)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _style(13.5, FontWeight.w500, muted),
                      ),
                    ],
                  ),
                ),
                if (!g.isSingle) ...<Widget>[
                  if (g.unreadCount > 0) _CountPill(g.unreadCount),
                  const SizedBox(width: 6),
                  Icon(
                    expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: muted,
                    size: 24,
                  ),
                ],
              ],
            ),
          ),
          if (expanded && !g.isSingle) ...<Widget>[
            const SizedBox(height: 12),
            for (final SukoonSmartNotification n in g.items)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _markRead(n),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: _SeedDot(
                          size: 7,
                          color: n.isRead
                              ? muted.withValues(alpha: 0.35)
                              : _gold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              n.title,
                              style: _style(
                                15,
                                n.isRead ? FontWeight.w500 : FontWeight.w700,
                                n.isRead ? muted : ink,
                              ),
                            ),
                            if (n.body.isNotEmpty)
                              Text(
                                n.body,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: _style(13.5, FontWeight.w500, muted),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        _timeLabel(n.receivedAt, now),
                        style: _style(12, FontWeight.w500, muted),
                      ),
                    ],
                  ),
                ),
              ),
            GestureDetector(
              onTap: () => _markGroupRead(g),
              child: Text(
                'تعليم الكل كمقروء',
                style: _style(13.5, FontWeight.w800, _gold),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _ruleCard(SukoonChannelRule rule, DateTime now, bool dark) {
    final Color ink = dark ? _ivory : _inkDark;
    final Color muted = ink.withValues(alpha: 0.64);
    final SukoonChannelSpec channel = SukoonChannelSpec.byId(rule.channelId);
    // Live preview: what would happen to a sample item arriving now
    // as the third in a burst on this channel.
    final SukoonDeliveryDecision preview = SukoonChannelRuleEngine.decide(
      item: SukoonSmartNotification(
        id: 'preview',
        appName: channel.nameAr,
        title: 'معاينة',
        channelId: rule.channelId,
        receivedAt: now,
      ),
      rule: rule,
      now: now,
      sameChannelPending: SukoonChannelRuleEngine.groupThreshold,
    );
    Widget row(String label, bool value, ValueChanged<bool> onChanged) =>
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(label, style: _style(14.5, FontWeight.w600, ink)),
              ),
              _Toggle(value: value, onChanged: onChanged, dark: dark),
            ],
          ),
        );
    return _Glass(
      dark: dark,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(channel.icon, size: 20, color: ink),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  channel.nameAr,
                  style: _style(16, FontWeight.w800, ink),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _island,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  preview.labelAr,
                  style: _style(12, FontWeight.w700, _ivory),
                ),
              ),
            ],
          ),
          row(
            'ساعات الهدوء ١١م–٧ص',
            rule.quietEnabled,
            (bool v) => _updateRule(
              rule.copyWith(
                quietStartHour: v ? 23 : 0,
                quietEndHour: v ? 7 : 0,
              ),
            ),
          ),
          row(
            'ملخّص بدل الإسكات',
            rule.digest,
            (bool v) => _updateRule(rule.copyWith(digest: v)),
          ),
          row(
            'تجميع تلقائي للانفجارات',
            rule.autoGroup,
            (bool v) => _updateRule(rule.copyWith(autoGroup: v)),
          ),
          const SizedBox(height: 10),
          Text(
            'حد أقصى ${rule.maxPerHour} في الساعة · '
            'العاجل ${rule.allowUrgent ? 'يمر دائمًا' : 'ينتظر كغيره'}',
            style: _style(12.5, FontWeight.w500, muted),
          ),
        ],
      ),
    );
  }
}
