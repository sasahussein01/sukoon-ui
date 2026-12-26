// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v21 — notification designer studio, notification center,
/// channels, and the full media-queue family.
///
/// v20 gave the surfaces: [SukoonLockScreenMusicCard],
/// [SukoonIslandMusicMirror], [SukoonMediaNotificationCard] and
/// [SukoonRichNotificationCard]. v21 gives the *workshop* around them:
///
///  * [SukoonNotificationDesignerStudio] — pick a kind (media,
///    big-picture, big-text, progress, messaging, call), edit title,
///    body, actions, channel and importance, watch the live preview as
///    a system-shade card plus its black-island mirror, then export a
///    ready Dart snippet (copy callback or clipboard). Ships presets.
///  * [SukoonNotificationCenterV21] — grouped-by-channel list with
///    swipe-to-dismiss, quiet-hours toggle, per-channel toggles with
///    badge counts, clear-all and a calm empty state.
///  * [SukoonChannelSpec] + [SukoonChannelGallery] — music, messages,
///    calls, downloads, reminders and promo channels, each with
///    importance, sound, vibration, lock-screen and badge behaviour.
///  * Media queue family: [SukoonQueueSheet] (up-next, reorder with
///    buttons, swipe-remove), [SukoonLyricsViewV21] (synced lines,
///    tap to seek), [SukoonOutputPicker] (phone / Bluetooth /
///    AirPlay-like / cast rows + volume), [SukoonSleepTimerSheet],
///    and [SukoonNowPlayingV21], a shell combining square art with
///    lyrics / queue tabs.
///
/// Honesty: this is the in-app design half. The OS owns the real
/// shade, lock screen and island; Sukoon maximises what platform APIs
/// allow (see v20 header and `docs/MEDIA_NOTIFICATIONS.md`) and
/// mirrors everything inside the app. All sample data here is
/// simulated and marked as such; nothing is fetched, posted or sent —
/// interactions are local state plus callbacks your app wires to a
/// real player / notification plugin.
///
/// Calm frosted glass, black island, petal corners, one gold seed,
/// Arabic RTL first, **no glow anywhere**.
library;

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart'
    show
        Icons,
        InputDecoration,
        Material,
        MaterialType,
        OutlineInputBorder,
        SelectableText,
        TextField;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalMaterialLocalizations, GlobalWidgetsLocalizations;

import '../v20/sukoon_media_playback_v20.dart';

// ---------------------------------------------------------------------------
// Shared calm-glass chrome (file-local, mirrors the v20 media palette)
// ---------------------------------------------------------------------------

const Color _gold = Color(0xFFC9A86A);
const Color _deep = Color(0xFF3E5C48);
const Color _clay = Color(0xFF8C4A3C);

const List<String> _fontFallback = <String>[
  'packages/sukoon_ui/SukoonArabic',
  'SukoonArabic',
];

Color _ink(bool dark) =>
    dark ? const Color(0xFFF4F1E6) : const Color(0xFF15231A);

Color _muted(bool dark) => _ink(dark).withValues(alpha: 0.64);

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

bool _listEq<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Frosted matte glass panel: blur, translucent tint, hairline edge,
/// petal corners, optional gold seed dot. No glow, no shadow bloom.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.dark,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 28,
    this.seedDot = false,
    this.onTap,
  });

  final bool dark;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool seedDot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color tint = dark
        ? const Color(0xFF232B20).withValues(alpha: 0.72)
        : const Color(0xFFFBF9F1).withValues(alpha: 0.78);
    Widget panel = ClipRRect(
      borderRadius: _petal(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: _petal(radius),
            border: Border.all(color: _ink(dark).withValues(alpha: 0.10)),
          ),
          child: seedDot
              ? Stack(
                  children: <Widget>[
                    child,
                    PositionedDirectional(
                      end: 0,
                      bottom: 0,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: _gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                )
              : child,
        ),
      ),
    );
    if (onTap != null) {
      panel = GestureDetector(onTap: onTap, child: panel);
    }
    return panel;
  }
}

class _SeedDot extends StatelessWidget {
  const _SeedDot({this.size = 7, this.color = _gold});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {required this.dark, this.trailing});

  final String text;
  final bool dark;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          const _SeedDot(),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: _style(15, FontWeight.w800, _ink(dark))),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Calm pill chip used for kinds, channels, presets and options.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.dark,
    this.icon,
    this.selected = false,
    this.onTap,
    this.onRemove,
  });

  final String label;
  final bool dark;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final Color ink = _ink(dark);
    final Color fg = selected ? const Color(0xFFF7F5EC) : ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? _deep : ink.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected ? _deep : ink.withValues(alpha: 0.10),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              Text(label, style: _style(13, FontWeight.w700, fg)),
              if (onRemove != null) ...<Widget>[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onRemove,
                  child: Icon(Icons.close_rounded, size: 15, color: fg),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sukoon toggle: matte track, petal thumb, gold seed when on.
class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.value,
    required this.dark,
    required this.onChanged,
    this.label,
  });

  final bool value;
  final bool dark;
  final ValueChanged<bool> onChanged;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? _deep : _ink(dark).withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(99),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F5EC),
                borderRadius: _petal(12),
              ),
              child: value
                  ? const Center(child: _SeedDot(size: 6))
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({
    required this.icon,
    required this.dark,
    required this.label,
    this.onTap,
    this.size = 40,
    this.filled = false,
  });

  final IconData icon;
  final bool dark;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: filled
                ? _deep
                : _ink(dark).withValues(alpha: onTap == null ? 0.04 : 0.08),
            borderRadius: _petal(size * 0.38),
          ),
          child: Icon(
            icon,
            size: size * 0.52,
            color: filled
                ? const Color(0xFFF7F5EC)
                : _ink(dark).withValues(alpha: onTap == null ? 0.35 : 1),
          ),
        ),
      ),
    );
  }
}

/// Calm slider (progress / volume / scrub): hairline track, gold fill,
/// petal thumb. RTL-aware.
class _CalmSlider extends StatelessWidget {
  const _CalmSlider({
    required this.value,
    required this.dark,
    required this.onChanged,
    this.label,
  });

  final double value;
  final bool dark;
  final ValueChanged<double> onChanged;
  final String? label;

  void _set(BuildContext context, double dx, double width) {
    if (width <= 0) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    double f = (dx / width).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    onChanged(f);
  }

  @override
  Widget build(BuildContext context) {
    final double v = value.clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      label: label,
      value: '${(v * 100).round()}٪',
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) =>
                _set(context, d.localPosition.dx, c.maxWidth),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _set(context, d.localPosition.dx, c.maxWidth),
            child: SizedBox(
              height: 28,
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: <Widget>[
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: _ink(dark).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: v,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional(v * 2 - 1, 0),
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F5EC),
                        borderRadius: _petal(10),
                        border: Border.all(
                          color: _ink(dark).withValues(alpha: 0.18),
                        ),
                      ),
                      child: const Center(child: _SeedDot(size: 5)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Grab handle + title row shared by the sheet widgets.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.title,
    required this.dark,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final bool dark;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: _ink(dark).withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            const _SeedDot(size: 8),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(title, style: _style(19, FontWeight.w800, _ink(dark))),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: _style(12.5, FontWeight.w500, _muted(dark)),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ],
    );
  }
}

/// Present [child] as a calm glass bottom sheet (widgets-only route,
/// no Material scaffold required from the host).
Future<T?> sukoonShowGlassSheet<T>(
  BuildContext context, {
  required Widget child,
  bool dark = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق',
    barrierColor: const Color(0xFF0B0F0C).withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: child,
                ),
              ),
            ),
          );
        },
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
          Widget child,
        ) {
          final Animation<Offset> slide =
              Tween<Offset>(
                begin: const Offset(0, 0.12),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
  );
}

// ---------------------------------------------------------------------------
// Importance, kinds, badges, channels
// ---------------------------------------------------------------------------

/// Notification importance, mirroring Android channel importance
/// (`IMPORTANCE_MIN`…`IMPORTANCE_MAX`) with calm Arabic labels.
enum SukoonNotificationImportance {
  min('صامتة', 1, 'تظهر في الدرج فقط، بلا صوت ولا اهتزاز'),
  low('منخفضة', 2, 'بلا صوت، تظهر بهدوء في الدرج'),
  normal('عادية', 3, 'صوت خفيف، تظهر في الدرج وشاشة القفل'),
  high('عالية', 4, 'صوت واهتزاز، تنبثق فوق الشاشة'),
  max('قصوى', 5, 'تنبثق فورًا وتبقى حتى تُعالج');

  const SukoonNotificationImportance(
    this.labelAr,
    this.androidValue,
    this.descriptionAr,
  );

  final String labelAr;

  /// Android `NotificationManager.IMPORTANCE_*` value (1–5).
  final int androidValue;
  final String descriptionAr;
}

/// The six notification families the designer studio can build.
/// [media] maps to [SukoonMediaNotificationCard]; the rest map 1:1
/// onto the v20 [SukoonRichNotificationKind].
enum SukoonDesignerKind {
  media('وسائط', Icons.music_note_rounded),
  bigPicture('صورة كبيرة', Icons.photo_rounded),
  bigText('نص طويل', Icons.notes_rounded),
  progress('تقدّم', Icons.downloading_rounded),
  messaging('رسائل', Icons.chat_bubble_rounded),
  call('مكالمة', Icons.call_rounded);

  const SukoonDesignerKind(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;

  /// The v20 rich kind, or null for [media] (its own card).
  SukoonRichNotificationKind? get richKind => switch (this) {
    SukoonDesignerKind.media => null,
    SukoonDesignerKind.bigPicture => SukoonRichNotificationKind.bigPicture,
    SukoonDesignerKind.bigText => SukoonRichNotificationKind.bigText,
    SukoonDesignerKind.progress => SukoonRichNotificationKind.progress,
    SukoonDesignerKind.messaging => SukoonRichNotificationKind.messaging,
    SukoonDesignerKind.call => SukoonRichNotificationKind.call,
  };
}

/// Badge behaviour for a channel / app icon: a count, a quiet dot,
/// or nothing. Calm by default — gold seed, never a red scream.
@immutable
class SukoonBadgeSpec {
  const SukoonBadgeSpec({
    this.count = 0,
    this.showDot = false,
    this.maxCount = 99,
    this.color = _gold,
  });

  /// Unread count; 0 hides the badge unless [showDot] is set.
  final int count;

  /// Show a plain seed dot when there is nothing to count.
  final bool showDot;

  /// Counts above this render as `99+` (or your cap).
  final int maxCount;
  final Color color;

  bool get isVisible => count > 0 || showDot;
  bool get isDotOnly => count <= 0 && showDot;

  String get label => count > maxCount ? '$maxCount+' : '$count';

  SukoonBadgeSpec copyWith({int? count, bool? showDot, int? maxCount}) =>
      SukoonBadgeSpec(
        count: count ?? this.count,
        showDot: showDot ?? this.showDot,
        maxCount: maxCount ?? this.maxCount,
        color: color,
      );

  @override
  bool operator ==(Object other) =>
      other is SukoonBadgeSpec &&
      other.count == count &&
      other.showDot == showDot &&
      other.maxCount == maxCount &&
      other.color == color;

  @override
  int get hashCode => Object.hash(count, showDot, maxCount, color);
}

/// Renders a [SukoonBadgeSpec] as a gold-seed count pill / dot.
class SukoonCountBadge extends StatelessWidget {
  const SukoonCountBadge({super.key, required this.spec, this.dark = true});

  final SukoonBadgeSpec spec;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    if (!spec.isVisible) return const SizedBox.shrink();
    if (spec.isDotOnly) return _SeedDot(size: 9, color: spec.color);
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: spec.color,
        borderRadius: BorderRadius.circular(99),
      ),
      alignment: Alignment.center,
      child: Text(
        spec.label,
        style: _style(11.5, FontWeight.w800, const Color(0xFF15231A)),
      ),
    );
  }
}

/// One notification channel: the unit Android lets users tune, and
/// the unit Sukoon groups by. Immutable; [copyWith] to edit.
@immutable
class SukoonChannelSpec {
  const SukoonChannelSpec({
    required this.id,
    required this.nameAr,
    required this.descriptionAr,
    required this.icon,
    this.importance = SukoonNotificationImportance.normal,
    this.soundEnabled = true,
    this.soundNameAr = 'نغمة سكون الهادئة',
    this.vibrationEnabled = true,
    this.showOnLockScreen = true,
    this.badge = const SukoonBadgeSpec(),
    this.seedColor = _deep,
    this.enabled = true,
  });

  /// Stable channel id (Android channel id / iOS category id).
  final String id;
  final String nameAr;
  final String descriptionAr;
  final IconData icon;
  final SukoonNotificationImportance importance;
  final bool soundEnabled;
  final String soundNameAr;
  final bool vibrationEnabled;
  final bool showOnLockScreen;
  final SukoonBadgeSpec badge;

  /// Petal-tile tint for this channel in galleries and groups.
  final Color seedColor;

  /// Master per-channel switch (mirrors the system setting).
  final bool enabled;

  SukoonChannelSpec copyWith({
    SukoonNotificationImportance? importance,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? showOnLockScreen,
    SukoonBadgeSpec? badge,
    bool? enabled,
  }) => SukoonChannelSpec(
    id: id,
    nameAr: nameAr,
    descriptionAr: descriptionAr,
    icon: icon,
    importance: importance ?? this.importance,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    soundNameAr: soundNameAr,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    showOnLockScreen: showOnLockScreen ?? this.showOnLockScreen,
    badge: badge ?? this.badge,
    seedColor: seedColor,
    enabled: enabled ?? this.enabled,
  );

  /// Dart snippet that recreates this channel spec.
  String toDartCode() =>
      "SukoonChannelSpec(\n"
      "  id: '$id',\n"
      "  nameAr: '$nameAr',\n"
      "  descriptionAr: '$descriptionAr',\n"
      "  icon: Icons.${_iconName(icon)},\n"
      "  importance: SukoonNotificationImportance.${importance.name},\n"
      "  soundEnabled: $soundEnabled,\n"
      "  vibrationEnabled: $vibrationEnabled,\n"
      "  showOnLockScreen: $showOnLockScreen,\n"
      ")";

  @override
  bool operator ==(Object other) =>
      other is SukoonChannelSpec &&
      other.id == id &&
      other.importance == importance &&
      other.soundEnabled == soundEnabled &&
      other.vibrationEnabled == vibrationEnabled &&
      other.showOnLockScreen == showOnLockScreen &&
      other.badge == badge &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(
    id,
    importance,
    soundEnabled,
    vibrationEnabled,
    showOnLockScreen,
    badge,
    enabled,
  );

  /// The six house channels. SIMULATED badge counts for previews.
  static const List<SukoonChannelSpec> presets = <SukoonChannelSpec>[
    SukoonChannelSpec(
      id: 'music',
      nameAr: 'الموسيقى',
      descriptionAr: 'تشغيل الوسائط وعناصر التحكّم',
      icon: Icons.music_note_rounded,
      importance: SukoonNotificationImportance.low,
      soundEnabled: false,
      vibrationEnabled: false,
      badge: SukoonBadgeSpec(showDot: true),
    ),
    SukoonChannelSpec(
      id: 'messages',
      nameAr: 'الرسائل',
      descriptionAr: 'المحادثات والردود السريعة',
      icon: Icons.chat_bubble_rounded,
      importance: SukoonNotificationImportance.high,
      badge: SukoonBadgeSpec(count: 4),
    ),
    SukoonChannelSpec(
      id: 'calls',
      nameAr: 'المكالمات',
      descriptionAr: 'المكالمات الواردة والفائتة',
      icon: Icons.call_rounded,
      importance: SukoonNotificationImportance.max,
      badge: SukoonBadgeSpec(count: 1),
      seedColor: _clay,
    ),
    SukoonChannelSpec(
      id: 'downloads',
      nameAr: 'التنزيلات',
      descriptionAr: 'تقدّم التنزيل والرفع',
      icon: Icons.downloading_rounded,
      importance: SukoonNotificationImportance.low,
      soundEnabled: false,
      vibrationEnabled: false,
      showOnLockScreen: false,
      badge: SukoonBadgeSpec(count: 2),
    ),
    SukoonChannelSpec(
      id: 'reminders',
      nameAr: 'التذكيرات',
      descriptionAr: 'المواعيد والمهام في وقتها',
      icon: Icons.notifications_rounded,
      importance: SukoonNotificationImportance.normal,
      badge: SukoonBadgeSpec(count: 3),
    ),
    SukoonChannelSpec(
      id: 'promo',
      nameAr: 'العروض',
      descriptionAr: 'أخبار وعروض — بهدوء، وبإذنك',
      icon: Icons.local_offer_rounded,
      importance: SukoonNotificationImportance.min,
      soundEnabled: false,
      vibrationEnabled: false,
      showOnLockScreen: false,
      badge: SukoonBadgeSpec(),
    ),
  ];

  static SukoonChannelSpec byId(String id) => presets.firstWhere(
    (SukoonChannelSpec c) => c.id == id,
    orElse: () => presets.first,
  );
}

String _iconName(IconData icon) {
  // Best-effort name for code export; unknown icons fall back calmly.
  if (icon == Icons.music_note_rounded) return 'music_note_rounded';
  if (icon == Icons.chat_bubble_rounded) return 'chat_bubble_rounded';
  if (icon == Icons.call_rounded) return 'call_rounded';
  if (icon == Icons.downloading_rounded) return 'downloading_rounded';
  if (icon == Icons.notifications_rounded) return 'notifications_rounded';
  if (icon == Icons.local_offer_rounded) return 'local_offer_rounded';
  if (icon == Icons.photo_rounded) return 'photo_rounded';
  if (icon == Icons.notes_rounded) return 'notes_rounded';
  return 'notifications_rounded';
}

String _escapeDart(String s) =>
    s.replaceAll(r'\', r'\\').replaceAll("'", r"\'").replaceAll(r'$', r'\$');

// ---------------------------------------------------------------------------
// Designer draft + presets + code export
// ---------------------------------------------------------------------------

/// The editable notification the studio owns. Immutable value type;
/// [toDartCode] exports exactly what the preview shows.
@immutable
class SukoonNotificationDraft {
  const SukoonNotificationDraft({
    this.kind = SukoonDesignerKind.media,
    this.title = 'ليل الزيتون',
    this.body = 'فرقة الساحل',
    this.appName = 'سكون ميوزك',
    this.actions = const <String>[],
    this.channelId = 'music',
    this.importance = SukoonNotificationImportance.low,
    this.progress = 0.62,
    this.timeLabel = 'الآن',
  });

  final SukoonDesignerKind kind;
  final String title;
  final String body;
  final String appName;

  /// Up to three action labels (Android shade limit).
  final List<String> actions;
  final String channelId;
  final SukoonNotificationImportance importance;

  /// 0–1, used by [SukoonDesignerKind.progress] and media position.
  final double progress;
  final String timeLabel;

  SukoonChannelSpec get channel => SukoonChannelSpec.byId(channelId);

  /// The draft as a now-playing track (media preview + island mirror).
  SukoonNowPlaying get asTrack => SukoonNowPlaying(
    title: title.isEmpty ? 'بدون عنوان' : title,
    artist: body.isEmpty ? appName : body,
    position: Duration(
      milliseconds: (222000 * progress.clamp(0.0, 1.0)).round(),
    ),
    duration: const Duration(minutes: 3, seconds: 42),
    isPlaying: true,
  );

  SukoonNotificationDraft copyWith({
    SukoonDesignerKind? kind,
    String? title,
    String? body,
    String? appName,
    List<String>? actions,
    String? channelId,
    SukoonNotificationImportance? importance,
    double? progress,
    String? timeLabel,
  }) => SukoonNotificationDraft(
    kind: kind ?? this.kind,
    title: title ?? this.title,
    body: body ?? this.body,
    appName: appName ?? this.appName,
    actions: actions ?? this.actions,
    channelId: channelId ?? this.channelId,
    importance: importance ?? this.importance,
    progress: progress ?? this.progress,
    timeLabel: timeLabel ?? this.timeLabel,
  );

  /// Ready-to-paste Dart that recreates this notification design.
  String toDartCode() {
    final StringBuffer b = StringBuffer()
      ..writeln(
        '// قناة: ${channel.nameAr} (${channel.id}) — '
        'أهمية ${importance.labelAr} '
        '(Android IMPORTANCE = ${importance.androidValue})',
      );
    if (kind == SukoonDesignerKind.media) {
      b
        ..writeln('SukoonMediaNotificationCard(')
        ..writeln('  track: const SukoonNowPlaying(')
        ..writeln("    title: '${_escapeDart(title)}',")
        ..writeln("    artist: '${_escapeDart(body)}',")
        ..writeln('    isPlaying: true,')
        ..writeln('  ),')
        ..writeln("  appName: '${_escapeDart(appName)}',")
        ..writeln('  onPlayPause: () {},')
        ..writeln('  onNext: () {},')
        ..writeln('  onPrevious: () {},')
        ..write(')');
    } else {
      b
        ..writeln('SukoonRichNotificationCard(')
        ..writeln('  kind: SukoonRichNotificationKind.${kind.richKind!.name},')
        ..writeln("  title: '${_escapeDart(title)}',")
        ..writeln("  body: '${_escapeDart(body)}',")
        ..writeln("  appName: '${_escapeDart(appName)}',")
        ..writeln("  timeLabel: '${_escapeDart(timeLabel)}',");
      if (kind == SukoonDesignerKind.progress) {
        b.writeln('  progress: ${progress.toStringAsFixed(2)},');
      }
      if (actions.isNotEmpty) {
        final String list = actions
            .map((String a) => "'${_escapeDart(a)}'")
            .join(', ');
        b.writeln('  actions: const <String>[$list],');
      }
      b
        ..writeln('  onAction: (String action) {},')
        ..write(')');
    }
    return b.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonNotificationDraft &&
      other.kind == kind &&
      other.title == title &&
      other.body == body &&
      other.appName == appName &&
      _listEq(other.actions, actions) &&
      other.channelId == channelId &&
      other.importance == importance &&
      other.progress == progress &&
      other.timeLabel == timeLabel;

  @override
  int get hashCode => Object.hash(
    kind,
    title,
    body,
    appName,
    Object.hashAll(actions),
    channelId,
    importance,
    progress,
    timeLabel,
  );
}

/// A named starting point in the designer studio.
@immutable
class SukoonNotificationPreset {
  const SukoonNotificationPreset({required this.labelAr, required this.draft});

  final String labelAr;
  final SukoonNotificationDraft draft;

  static const List<SukoonNotificationPreset> presets =
      <SukoonNotificationPreset>[
        SukoonNotificationPreset(
          labelAr: 'أغنية تُشغَّل',
          draft: SukoonNotificationDraft(),
        ),
        SukoonNotificationPreset(
          labelAr: 'صورة من العائلة',
          draft: SukoonNotificationDraft(
            kind: SukoonDesignerKind.bigPicture,
            title: 'أمّي أرسلت صورة',
            body: 'من حديقة البيت، قبل المغرب بقليل',
            appName: 'سكون',
            actions: <String>['رد', 'حفظ'],
            channelId: 'messages',
            importance: SukoonNotificationImportance.high,
          ),
        ),
        SukoonNotificationPreset(
          labelAr: 'تذكير طويل',
          draft: SukoonNotificationDraft(
            kind: SukoonDesignerKind.bigText,
            title: 'اجتماع الغد',
            body:
                'نراجع خطة الإطلاق، ونحسم موعد النسخة التجريبية، '
                'ونوزّع مهام الأسبوع بهدوء قبل الظهر.',
            appName: 'سكون',
            actions: <String>['تأكيد', 'تأجيل ساعة'],
            channelId: 'reminders',
            importance: SukoonNotificationImportance.normal,
          ),
        ),
        SukoonNotificationPreset(
          labelAr: 'تنزيل جارٍ',
          draft: SukoonNotificationDraft(
            kind: SukoonDesignerKind.progress,
            title: 'جارٍ تنزيل الحلقة',
            body: 'بودكاست سكون — الحلقة ١٢',
            appName: 'سكون بودكاست',
            actions: <String>['إيقاف مؤقت', 'إلغاء'],
            channelId: 'downloads',
            importance: SukoonNotificationImportance.low,
            progress: 0.62,
          ),
        ),
        SukoonNotificationPreset(
          labelAr: 'رسالة جديدة',
          draft: SukoonNotificationDraft(
            kind: SukoonDesignerKind.messaging,
            title: 'سارة',
            body: 'وصلت البيت، الطريق كان هادئًا اليوم',
            appName: 'سكون',
            actions: <String>['رد', 'تمّت القراءة'],
            channelId: 'messages',
            importance: SukoonNotificationImportance.high,
          ),
        ),
        SukoonNotificationPreset(
          labelAr: 'مكالمة واردة',
          draft: SukoonNotificationDraft(
            kind: SukoonDesignerKind.call,
            title: 'خالد',
            body: 'مكالمة واردة — سكون',
            appName: 'سكون',
            channelId: 'calls',
            importance: SukoonNotificationImportance.max,
          ),
        ),
      ];
}

// ---------------------------------------------------------------------------
// Center / queue / lyrics / output models
// ---------------------------------------------------------------------------

/// One item in [SukoonNotificationCenterV21].
@immutable
class SukoonCenterItem {
  const SukoonCenterItem({
    required this.id,
    required this.channelId,
    required this.kind,
    required this.title,
    required this.body,
    this.timeLabel = 'الآن',
    this.progress,
    this.actions = const <String>[],
    this.read = false,
  });

  final String id;
  final String channelId;
  final SukoonDesignerKind kind;
  final String title;
  final String body;
  final String timeLabel;
  final double? progress;
  final List<String> actions;
  final bool read;

  SukoonCenterItem copyWith({bool? read, double? progress}) => SukoonCenterItem(
    id: id,
    channelId: channelId,
    kind: kind,
    title: title,
    body: body,
    timeLabel: timeLabel,
    progress: progress ?? this.progress,
    actions: actions,
    read: read ?? this.read,
  );

  /// SIMULATED sample inbox for previews and the demo.
  static const List<SukoonCenterItem> samples = <SukoonCenterItem>[
    SukoonCenterItem(
      id: 'n1',
      channelId: 'music',
      kind: SukoonDesignerKind.media,
      title: 'ليل الزيتون',
      body: 'فرقة الساحل',
    ),
    SukoonCenterItem(
      id: 'n2',
      channelId: 'messages',
      kind: SukoonDesignerKind.messaging,
      title: 'سارة',
      body: 'وصلت البيت، الطريق كان هادئًا اليوم',
      timeLabel: 'قبل ٥ د',
      actions: <String>['رد', 'تمّت القراءة'],
    ),
    SukoonCenterItem(
      id: 'n3',
      channelId: 'messages',
      kind: SukoonDesignerKind.messaging,
      title: 'مجموعة العائلة',
      body: 'أمّي: العشاء يوم الجمعة عندنا',
      timeLabel: 'قبل ساعة',
      actions: <String>['رد'],
      read: true,
    ),
    SukoonCenterItem(
      id: 'n4',
      channelId: 'calls',
      kind: SukoonDesignerKind.call,
      title: 'خالد',
      body: 'مكالمة فائتة',
      timeLabel: 'قبل ساعتين',
      actions: <String>['معاودة الاتصال'],
    ),
    SukoonCenterItem(
      id: 'n5',
      channelId: 'downloads',
      kind: SukoonDesignerKind.progress,
      title: 'جارٍ تنزيل الحلقة',
      body: 'بودكاست سكون — الحلقة ١٢',
      timeLabel: 'الآن',
      progress: 0.62,
      actions: <String>['إيقاف مؤقت', 'إلغاء'],
    ),
    SukoonCenterItem(
      id: 'n6',
      channelId: 'reminders',
      kind: SukoonDesignerKind.bigText,
      title: 'اجتماع الغد',
      body: 'نراجع خطة الإطلاق ونحسم موعد النسخة التجريبية قبل الظهر.',
      timeLabel: 'غدًا ١٠ ص',
      actions: <String>['تأكيد', 'تأجيل ساعة'],
    ),
    SukoonCenterItem(
      id: 'n7',
      channelId: 'reminders',
      kind: SukoonDesignerKind.bigText,
      title: 'شرب الماء',
      body: 'كوب ماء بهدوء، ثم نكمل',
      timeLabel: 'قبل ٣ ساعات',
      read: true,
    ),
    SukoonCenterItem(
      id: 'n8',
      channelId: 'promo',
      kind: SukoonDesignerKind.bigPicture,
      title: 'ثيمات جديدة',
      body: 'ثلاثة ثيمات هادئة وصلت إلى مكتبة سكون',
      timeLabel: 'أمس',
      read: true,
    ),
  ];
}

/// One entry in the play queue: a v20 track plus stable identity.
@immutable
class SukoonQueueItem {
  const SukoonQueueItem({required this.id, required this.track, this.sourceAr});

  final String id;
  final SukoonNowPlaying track;

  /// Where it came from («من قائمة: مساء هادئ»).
  final String? sourceAr;

  /// SIMULATED sample queue.
  static const List<SukoonQueueItem> samples = <SukoonQueueItem>[
    SukoonQueueItem(
      id: 'q1',
      sourceAr: 'من قائمة: مساء هادئ',
      track: SukoonNowPlaying(
        title: 'ليل الزيتون',
        artist: 'فرقة الساحل',
        album: 'ساحل هادئ',
        position: Duration(minutes: 1, seconds: 24),
      ),
    ),
    SukoonQueueItem(
      id: 'q2',
      sourceAr: 'من قائمة: مساء هادئ',
      track: SukoonNowPlaying(
        title: 'موج خفيف',
        artist: 'ليان حدّاد',
        album: 'ماء وملح',
        duration: Duration(minutes: 4, seconds: 5),
        artColors: <Color>[Color(0xFF2F4A4A), Color(0xFF9DB8A4)],
      ),
    ),
    SukoonQueueItem(
      id: 'q3',
      sourceAr: 'لأنك سمعت: فرقة الساحل',
      track: SukoonNowPlaying(
        title: 'باب الحديقة',
        artist: 'فرقة الساحل',
        album: 'ساحل هادئ',
        duration: Duration(minutes: 3, seconds: 18),
        artColors: <Color>[Color(0xFF5A4A2F), Color(0xFFC9A86A)],
      ),
    ),
    SukoonQueueItem(
      id: 'q4',
      sourceAr: 'من قائمة: مساء هادئ',
      track: SukoonNowPlaying(
        title: 'قهوة الصباح',
        artist: 'عمر ناصر',
        album: 'أيام بطيئة',
        duration: Duration(minutes: 2, seconds: 57),
        artColors: <Color>[Color(0xFF4A3428), Color(0xFFB98A5E)],
      ),
    ),
    SukoonQueueItem(
      id: 'q5',
      sourceAr: 'لأنك سمعت: ليان حدّاد',
      track: SukoonNowPlaying(
        title: 'نافذة مفتوحة',
        artist: 'ليان حدّاد',
        album: 'ماء وملح',
        duration: Duration(minutes: 4, seconds: 31),
        artColors: <Color>[Color(0xFF33413A), Color(0xFF8FA98F)],
      ),
    ),
  ];
}

/// One synced lyric line.
@immutable
class SukoonLyricLine {
  const SukoonLyricLine({
    required this.at,
    required this.text,
    this.translationAr,
  });

  final Duration at;
  final String text;
  final String? translationAr;

  /// SIMULATED sample lyrics (original lines for the demo).
  static const List<SukoonLyricLine> samples = <SukoonLyricLine>[
    SukoonLyricLine(at: Duration.zero, text: 'على مهلٍ يمشي الليلُ في الحارة'),
    SukoonLyricLine(
      at: Duration(seconds: 18),
      text: 'وزيتونةٌ تحفظُ للدارِ أسراره',
    ),
    SukoonLyricLine(
      at: Duration(seconds: 36),
      text: 'نسيمُ البحرِ يطرقُ بابَنا خفيفًا',
    ),
    SukoonLyricLine(
      at: Duration(seconds: 54),
      text: 'ويتركُ عندَ العتبةِ أخباره',
    ),
    SukoonLyricLine(
      at: Duration(minutes: 1, seconds: 12),
      text: 'يا ليلُ كنْ هادئًا كما عهدناك',
    ),
    SukoonLyricLine(
      at: Duration(minutes: 1, seconds: 30),
      text: 'فالقلبُ تعلّمَ أن يسكنَ جواره',
    ),
    SukoonLyricLine(
      at: Duration(minutes: 1, seconds: 48),
      text: 'على مهلٍ يمشي الليلُ في الحارة',
    ),
    SukoonLyricLine(
      at: Duration(minutes: 2, seconds: 6),
      text: 'ونجمٌ صغيرٌ يدلُّ السائرينَ لداره',
    ),
  ];
}

/// Audio output families in [SukoonOutputPicker].
enum SukoonOutputKind {
  phone('هذا الهاتف', Icons.smartphone_rounded),
  bluetooth('بلوتوث', Icons.bluetooth_rounded),
  airplay('بثّ لاسلكي', Icons.airplay_rounded),
  cast('بثّ للشاشة', Icons.cast_rounded),
  wired('سلكي', Icons.headphones_rounded);

  const SukoonOutputKind(this.labelAr, this.icon);

  final String labelAr;
  final IconData icon;
}

/// One selectable audio output.
@immutable
class SukoonOutputDevice {
  const SukoonOutputDevice({
    required this.id,
    required this.nameAr,
    required this.kind,
    this.detailAr,
    this.batteryPercent,
  });

  final String id;
  final String nameAr;
  final SukoonOutputKind kind;
  final String? detailAr;

  /// 0–100 when the device reports it.
  final int? batteryPercent;

  /// SIMULATED sample outputs.
  static const List<SukoonOutputDevice> samples = <SukoonOutputDevice>[
    SukoonOutputDevice(
      id: 'phone',
      nameAr: 'هذا الهاتف',
      kind: SukoonOutputKind.phone,
      detailAr: 'سمّاعة الهاتف',
    ),
    SukoonOutputDevice(
      id: 'buds',
      nameAr: 'سمّاعات سكون',
      kind: SukoonOutputKind.bluetooth,
      detailAr: 'متصلة — إلغاء ضوضاء هادئ',
      batteryPercent: 82,
    ),
    SukoonOutputDevice(
      id: 'living',
      nameAr: 'مكبّر غرفة الجلوس',
      kind: SukoonOutputKind.airplay,
      detailAr: 'بثّ لاسلكي — نفس الشبكة',
    ),
    SukoonOutputDevice(
      id: 'tv',
      nameAr: 'تلفاز الصالون',
      kind: SukoonOutputKind.cast,
      detailAr: 'بثّ للشاشة',
    ),
    SukoonOutputDevice(
      id: 'wired',
      nameAr: 'سمّاعة سلكية',
      kind: SukoonOutputKind.wired,
      detailAr: 'منفذ USB-C',
    ),
  ];
}

// ---------------------------------------------------------------------------
// Notification designer studio
// ---------------------------------------------------------------------------

/// Design a notification and see it exactly as Sukoon renders it:
/// controls on one side, a live system-shade card with its black
/// island mirror in the middle, and exportable Dart code.
///
/// Pick the kind (media / big-picture / big-text / progress /
/// messaging / call), edit title, body, app name, up to three
/// actions, channel and importance; every keystroke re-renders the
/// preview and the snippet. [onCopyCode] receives the snippet when
/// the copy button is tapped (clipboard is used when omitted).
/// [onDraftChanged] fires on every edit so a host can persist it.
///
/// Honesty: the preview mirrors what Android/iOS allow apps to style
/// (MediaStyle, BigPicture, MessagingStyle, CallStyle…); the OS owns
/// the real shade. Wire the exported design to your notification
/// plugin / `sukoon_device` templates for the system half.
class SukoonNotificationDesignerStudio extends StatefulWidget {
  const SukoonNotificationDesignerStudio({
    super.key,
    this.initialDraft,
    this.channels = SukoonChannelSpec.presets,
    this.presets = SukoonNotificationPreset.presets,
    this.dark = true,
    this.height = 740,
    this.onCopyCode,
    this.onDraftChanged,
    this.onAction,
  });

  final SukoonNotificationDraft? initialDraft;
  final List<SukoonChannelSpec> channels;
  final List<SukoonNotificationPreset> presets;
  final bool dark;

  /// Height of the wide three-pane layout (narrow stacks naturally).
  final double height;
  final ValueChanged<String>? onCopyCode;
  final ValueChanged<SukoonNotificationDraft>? onDraftChanged;

  /// Preview action taps (shade card buttons, transport).
  final ValueChanged<String>? onAction;

  @override
  State<SukoonNotificationDesignerStudio> createState() =>
      _SukoonNotificationDesignerStudioState();
}

class _SukoonNotificationDesignerStudioState
    extends State<SukoonNotificationDesignerStudio> {
  late SukoonNotificationDraft _draft;
  late final TextEditingController _title;
  late final TextEditingController _body;
  late final TextEditingController _appName;
  late final TextEditingController _newAction;
  bool _previewDark = true;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft ?? const SukoonNotificationDraft();
    _previewDark = widget.dark;
    _title = TextEditingController(text: _draft.title);
    _body = TextEditingController(text: _draft.body);
    _appName = TextEditingController(text: _draft.appName);
    _newAction = TextEditingController();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _appName.dispose();
    _newAction.dispose();
    super.dispose();
  }

  void _apply(SukoonNotificationDraft next, {bool syncFields = false}) {
    setState(() {
      _draft = next;
      _copied = false;
      if (syncFields) {
        _title.text = next.title;
        _body.text = next.body;
        _appName.text = next.appName;
      }
    });
    widget.onDraftChanged?.call(next);
  }

  Future<void> _copy() async {
    final String code = _draft.toDartCode();
    if (widget.onCopyCode != null) {
      widget.onCopyCode!(code);
    } else {
      await Clipboard.setData(ClipboardData(text: code));
    }
    if (mounted) setState(() => _copied = true);
  }

  void _addAction() {
    final String a = _newAction.text.trim();
    if (a.isEmpty || _draft.actions.length >= 3) return;
    _newAction.clear();
    _apply(_draft.copyWith(actions: <String>[..._draft.actions, a]));
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: _style(14, FontWeight.w500, _muted(widget.dark)),
    filled: true,
    fillColor: _ink(widget.dark).withValues(alpha: 0.06),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: _petal(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: _petal(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: _petal(16),
      borderSide: const BorderSide(color: _gold, width: 1.4),
    ),
  );

  Widget _fieldLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 7, top: 16),
    child: Text(text, style: _style(13, FontWeight.w800, _muted(widget.dark))),
  );

  Widget _controlsPane() {
    final bool dark = widget.dark;
    return _Glass(
      dark: dark,
      seedDot: true,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SectionLabel('استوديو تصميم الإشعارات', dark: dark),
            Text(
              'اختر النوع، عدّل النص، وشاهد المعاينة والكود يتحدثان فورا.',
              style: _style(13, FontWeight.w500, _muted(dark), height: 1.5),
            ),
            _fieldLabel('نقطة بداية'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonNotificationPreset p in widget.presets)
                  _Chip(
                    label: p.labelAr,
                    dark: dark,
                    icon: p.draft.kind.icon,
                    selected: _draft == p.draft,
                    onTap: () => _apply(p.draft, syncFields: true),
                  ),
              ],
            ),
            _fieldLabel('النوع'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonDesignerKind k in SukoonDesignerKind.values)
                  _Chip(
                    label: k.labelAr,
                    dark: dark,
                    icon: k.icon,
                    selected: _draft.kind == k,
                    onTap: () => _apply(_draft.copyWith(kind: k)),
                  ),
              ],
            ),
            _fieldLabel('العنوان'),
            TextField(
              key: const ValueKey<String>('sukoon-designer-title'),
              controller: _title,
              style: _style(15, FontWeight.w700, _ink(dark)),
              decoration: _fieldDecoration('عنوان الإشعار'),
              onChanged: (String v) => _apply(_draft.copyWith(title: v)),
            ),
            _fieldLabel('النص'),
            TextField(
              key: const ValueKey<String>('sukoon-designer-body'),
              controller: _body,
              maxLines: 3,
              style: _style(14.5, FontWeight.w500, _ink(dark), height: 1.5),
              decoration: _fieldDecoration('نص الإشعار'),
              onChanged: (String v) => _apply(_draft.copyWith(body: v)),
            ),
            _fieldLabel('اسم التطبيق'),
            TextField(
              controller: _appName,
              style: _style(14.5, FontWeight.w700, _ink(dark)),
              decoration: _fieldDecoration('سكون'),
              onChanged: (String v) => _apply(_draft.copyWith(appName: v)),
            ),
            if (_draft.kind != SukoonDesignerKind.media &&
                _draft.kind != SukoonDesignerKind.call) ...<Widget>[
              _fieldLabel('الأزرار (حتى ٣)'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String a in _draft.actions)
                    _Chip(
                      label: a,
                      dark: dark,
                      selected: true,
                      onRemove: () => _apply(
                        _draft.copyWith(
                          actions: _draft.actions
                              .where((String x) => x != a)
                              .toList(),
                        ),
                      ),
                    ),
                  if (_draft.actions.isEmpty)
                    Text(
                      'لا أزرار بعد',
                      style: _style(12.5, FontWeight.w500, _muted(dark)),
                    ),
                ],
              ),
              if (_draft.actions.length < 3) ...<Widget>[
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _newAction,
                        style: _style(14, FontWeight.w600, _ink(dark)),
                        decoration: _fieldDecoration('زر جديد…'),
                        onSubmitted: (_) => _addAction(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _IconBtn(
                      icon: Icons.add_rounded,
                      dark: dark,
                      label: 'إضافة زر',
                      filled: true,
                      onTap: _addAction,
                    ),
                  ],
                ),
              ],
            ],
            if (_draft.kind == SukoonDesignerKind.progress ||
                _draft.kind == SukoonDesignerKind.media) ...<Widget>[
              _fieldLabel(
                _draft.kind == SukoonDesignerKind.media
                    ? 'موضع التشغيل'
                    : 'نسبة التقدّم',
              ),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _CalmSlider(
                      value: _draft.progress,
                      dark: dark,
                      label: 'التقدّم',
                      onChanged: (double v) =>
                          _apply(_draft.copyWith(progress: v)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${(_draft.progress * 100).round()}٪',
                    style: _style(13, FontWeight.w800, _ink(dark)),
                  ),
                ],
              ),
            ],
            _fieldLabel('القناة'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonChannelSpec c in widget.channels)
                  _Chip(
                    label: c.nameAr,
                    dark: dark,
                    icon: c.icon,
                    selected: _draft.channelId == c.id,
                    onTap: () => _apply(
                      _draft.copyWith(
                        channelId: c.id,
                        importance: c.importance,
                      ),
                    ),
                  ),
              ],
            ),
            _fieldLabel('الأهمية'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final SukoonNotificationImportance i
                    in SukoonNotificationImportance.values)
                  _Chip(
                    label: i.labelAr,
                    dark: dark,
                    selected: _draft.importance == i,
                    onTap: () => _apply(_draft.copyWith(importance: i)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _draft.importance.descriptionAr,
              style: _style(12.5, FontWeight.w500, _muted(dark), height: 1.5),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'معاينة داكنة',
                    style: _style(13.5, FontWeight.w700, _ink(dark)),
                  ),
                ),
                _Toggle(
                  value: _previewDark,
                  dark: dark,
                  label: 'معاينة داكنة',
                  onChanged: (bool v) => setState(() => _previewDark = v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Black island mirror for non-media kinds.
  Widget _islandMirror() {
    if (_draft.kind == SukoonDesignerKind.media) {
      return SukoonIslandMusicMirror(
        track: _draft.asTrack,
        expanded: true,
        onPlayPause: () => widget.onAction?.call('playPause'),
      );
    }
    const Color ink = Color(0xFFF4F1E6);
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0F0C),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _draft.channel.seedColor,
              borderRadius: _petal(14),
            ),
            child: Icon(_draft.kind.icon, color: ink, size: 20),
          ),
          const SizedBox(width: 11),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _draft.title.isEmpty ? 'بدون عنوان' : _draft.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style(14.5, FontWeight.w800, ink),
                ),
                Text(
                  _draft.body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style(
                    12.5,
                    FontWeight.w500,
                    ink.withValues(alpha: 0.66),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          const _SeedDot(size: 8),
        ],
      ),
    );
  }

  Widget _shadeCard() {
    if (_draft.kind == SukoonDesignerKind.media) {
      return SukoonMediaNotificationCard(
        track: _draft.asTrack,
        appName: _draft.appName.isEmpty ? 'سكون ميوزك' : _draft.appName,
        dark: _previewDark,
        onPlayPause: () => widget.onAction?.call('playPause'),
        onNext: () => widget.onAction?.call('next'),
        onPrevious: () => widget.onAction?.call('previous'),
      );
    }
    return SukoonRichNotificationCard(
      kind: _draft.kind.richKind!,
      title: _draft.title.isEmpty ? 'بدون عنوان' : _draft.title,
      body: _draft.body,
      appName: _draft.appName.isEmpty ? 'سكون' : _draft.appName,
      timeLabel: _draft.timeLabel,
      progress: _draft.kind == SukoonDesignerKind.progress
          ? _draft.progress
          : null,
      actions: _draft.actions,
      dark: _previewDark,
      onAction: widget.onAction,
    );
  }

  Widget _previewPane() {
    final bool dark = widget.dark;
    return _Glass(
      dark: dark,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SectionLabel(
              'معاينة حيّة',
              dark: dark,
              trailing: Text(
                '${_draft.channel.nameAr} · ${_draft.importance.labelAr}',
                style: _style(12.5, FontWeight.w700, _muted(dark)),
              ),
            ),
            // Phone shade mock: island on top, shade card below.
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _previewDark
                      ? const <Color>[Color(0xFF141A13), Color(0xFF0B0F0C)]
                      : const <Color>[Color(0xFFE9E4D2), Color(0xFFF4F1E6)],
                ),
                borderRadius: _petal(36),
                border: Border.all(
                  color: _ink(_previewDark).withValues(alpha: 0.10),
                ),
              ),
              child: Column(
                children: <Widget>[
                  _islandMirror(),
                  const SizedBox(height: 22),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      'درج الإشعارات',
                      style: _style(12, FontWeight.w800, _muted(_previewDark)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _shadeCard(),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Icon(
                        _draft.channel.soundEnabled
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        size: 16,
                        color: _muted(_previewDark),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _draft.channel.soundEnabled
                            ? _draft.channel.soundNameAr
                            : 'بلا صوت',
                        style: _style(
                          12,
                          FontWeight.w600,
                          _muted(_previewDark),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Icon(
                        Icons.vibration_rounded,
                        size: 16,
                        color: _muted(_previewDark),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _draft.channel.vibrationEnabled
                            ? 'اهتزاز'
                            : 'بلا اهتزاز',
                        style: _style(
                          12,
                          FontWeight.w600,
                          _muted(_previewDark),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.lock_rounded,
                        size: 15,
                        color: _muted(_previewDark),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _draft.channel.showOnLockScreen
                            ? 'على شاشة القفل'
                            : 'مخفي عن القفل',
                        style: _style(
                          12,
                          FontWeight.w600,
                          _muted(_previewDark),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'الجزيرة السوداء في الأعلى مرآة داخل التطبيق؛ الدرج الحقيقي '
              'يملكه النظام، وسكون يستغلّ ما تسمح به واجهات المنصّة.',
              style: _style(12.5, FontWeight.w500, _muted(dark), height: 1.55),
            ),
          ],
        ),
      ),
    );
  }

  Widget _codePane() {
    final bool dark = widget.dark;
    return _Glass(
      dark: dark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SectionLabel(
            'كود Dart جاهز',
            dark: dark,
            trailing: _Chip(
              label: _copied ? 'تم النسخ' : 'نسخ الكود',
              dark: dark,
              icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
              selected: _copied,
              onTap: _copy,
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark
                    ? const Color(0xFF10150F).withValues(alpha: 0.85)
                    : const Color(0xFF15231A).withValues(alpha: 0.05),
                borderRadius: _petal(18),
                border: Border.all(color: _ink(dark).withValues(alpha: 0.08)),
              ),
              child: SingleChildScrollView(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(
                    _draft.toDartCode(),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontFamilyFallback: _fontFallback,
                      fontSize: 12.5,
                      height: 1.55,
                      color: dark
                          ? const Color(0xFFE8E2CE)
                          : const Color(0xFF243528),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'الصق الكود في تطبيقك، وصِل الأزرار بمنطقك — التصميم يأتي جاهزًا.',
            style: _style(12.5, FontWeight.w500, _muted(dark), height: 1.5),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Self-contained Material + Arabic localizations so TextField works
    // even when the host provides neither (as in the recipe studio).
    return Localizations(
      locale: const Locale('ar'),
      delegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      child: Material(
        type: MaterialType.transparency,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              if (c.maxWidth >= 1024) {
                return SizedBox(
                  height: widget.height,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(width: 324, child: _controlsPane()),
                      const SizedBox(width: 16),
                      Expanded(child: _previewPane()),
                      const SizedBox(width: 16),
                      SizedBox(width: 348, child: _codePane()),
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _controlsPane(),
                  const SizedBox(height: 16),
                  _previewPane(),
                  const SizedBox(height: 16),
                  SizedBox(height: 340, child: _codePane()),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Notification center
// ---------------------------------------------------------------------------

/// The in-app notification center: items grouped by channel, swipe
/// to dismiss, quiet-hours toggle, per-channel toggles with live
/// badge counts, clear-all, and a calm empty state.
///
/// Owns local state seeded from [items] / [channels] (simulated
/// samples by default) and reports every change through [onChanged];
/// action taps report through [onItemAction]. Nothing is posted to
/// the OS here — wire the callbacks to your notification plugin.
class SukoonNotificationCenterV21 extends StatefulWidget {
  const SukoonNotificationCenterV21({
    super.key,
    this.items,
    this.channels = SukoonChannelSpec.presets,
    this.dark = true,
    this.quietHoursInitially = false,
    this.onChanged,
    this.onItemAction,
    this.onQuietHoursChanged,
  });

  /// Initial items; [SukoonCenterItem.samples] when omitted.
  final List<SukoonCenterItem>? items;
  final List<SukoonChannelSpec> channels;
  final bool dark;
  final bool quietHoursInitially;
  final ValueChanged<List<SukoonCenterItem>>? onChanged;
  final void Function(String action, SukoonCenterItem item)? onItemAction;
  final ValueChanged<bool>? onQuietHoursChanged;

  @override
  State<SukoonNotificationCenterV21> createState() =>
      _SukoonNotificationCenterV21State();
}

class _SukoonNotificationCenterV21State
    extends State<SukoonNotificationCenterV21> {
  late List<SukoonCenterItem> _items;
  late Map<String, bool> _channelOn;
  late bool _quiet;
  int _quietRange = 0;

  static const List<String> _quietRanges = <String>[
    '١٠ مساءً – ٧ صباحًا',
    '١١ مساءً – ٦ صباحًا',
    '٩ مساءً – ٨ صباحًا',
  ];

  @override
  void initState() {
    super.initState();
    _items = List<SukoonCenterItem>.of(
      widget.items ?? SukoonCenterItem.samples,
    );
    _channelOn = <String, bool>{
      for (final SukoonChannelSpec c in widget.channels) c.id: c.enabled,
    };
    _quiet = widget.quietHoursInitially;
  }

  int _unreadFor(String channelId) => _items
      .where((SukoonCenterItem i) => i.channelId == channelId && !i.read)
      .length;

  int get _totalUnread => _items.where((SukoonCenterItem i) => !i.read).length;

  void _emit() =>
      widget.onChanged?.call(List<SukoonCenterItem>.unmodifiable(_items));

  void _dismiss(SukoonCenterItem item) {
    setState(() => _items.removeWhere((SukoonCenterItem i) => i.id == item.id));
    _emit();
    widget.onItemAction?.call('dismiss', item);
  }

  void _markRead(SukoonCenterItem item) {
    if (item.read) return;
    setState(() {
      _items = _items
          .map(
            (SukoonCenterItem i) =>
                i.id == item.id ? i.copyWith(read: true) : i,
          )
          .toList();
    });
    _emit();
  }

  void _clearAll() {
    setState(() => _items = <SukoonCenterItem>[]);
    _emit();
  }

  void _clearGroup(String channelId) {
    setState(
      () =>
          _items.removeWhere((SukoonCenterItem i) => i.channelId == channelId),
    );
    _emit();
  }

  Widget _itemCard(SukoonCenterItem item) {
    final bool dark = widget.dark;
    final Widget card;
    if (item.kind == SukoonDesignerKind.media) {
      card = SukoonMediaNotificationCard(
        track: SukoonNowPlaying(title: item.title, artist: item.body),
        dark: dark,
        onPlayPause: () => widget.onItemAction?.call('playPause', item),
        onNext: () => widget.onItemAction?.call('next', item),
        onPrevious: () => widget.onItemAction?.call('previous', item),
      );
    } else {
      card = SukoonRichNotificationCard(
        kind: item.kind.richKind!,
        title: item.title,
        body: item.body,
        timeLabel: item.timeLabel,
        progress: item.progress,
        actions: item.actions,
        dark: dark,
        onAction: (String a) => widget.onItemAction?.call(a, item),
      );
    }
    return Dismissible(
      key: ValueKey<String>('sukoon-center-${item.id}'),
      background: Container(
        decoration: BoxDecoration(
          color: _clay.withValues(alpha: 0.88),
          borderRadius: _petal(28),
        ),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.only(start: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.delete_outline_rounded,
              color: Color(0xFFF7F5EC),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              'تجاهل',
              style: _style(14, FontWeight.w800, const Color(0xFFF7F5EC)),
            ),
          ],
        ),
      ),
      onDismissed: (_) => _dismiss(item),
      child: GestureDetector(
        onTap: () => _markRead(item),
        child: Stack(
          children: <Widget>[
            Opacity(opacity: item.read ? 0.72 : 1, child: card),
            if (!item.read)
              const PositionedDirectional(
                top: 14,
                end: 14,
                child: _SeedDot(size: 9),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final List<SukoonChannelSpec> visibleChannels = widget.channels
        .where(
          (SukoonChannelSpec c) =>
              (_channelOn[c.id] ?? true) &&
              _items.any((SukoonCenterItem i) => i.channelId == c.id),
        )
        .toList();
    final bool allHidden = _items.isNotEmpty && visibleChannels.isEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const _SeedDot(size: 9),
              const SizedBox(width: 9),
              Text(
                'مركز الإشعارات',
                style: _style(22, FontWeight.w800, _ink(dark)),
              ),
              const SizedBox(width: 10),
              SukoonCountBadge(
                spec: SukoonBadgeSpec(count: _totalUnread),
                dark: dark,
              ),
              const Spacer(),
              _Chip(
                label: 'مسح الكل',
                dark: dark,
                icon: Icons.clear_all_rounded,
                onTap: _items.isEmpty ? null : _clearAll,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Quiet hours.
          _Glass(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: _deep,
                        borderRadius: _petal(15),
                      ),
                      child: const Icon(
                        Icons.nightlight_round,
                        color: Color(0xFFF7F5EC),
                        size: 21,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'ساعات الهدوء',
                            style: _style(16, FontWeight.w800, _ink(dark)),
                          ),
                          Text(
                            _quiet
                                ? 'الأصوات صامتة الآن — المكالمات تمرّ وحدها'
                                : 'كتم الأصوات ليلًا، عدا المكالمات',
                            style: _style(12.5, FontWeight.w500, _muted(dark)),
                          ),
                        ],
                      ),
                    ),
                    _Toggle(
                      value: _quiet,
                      dark: dark,
                      label: 'ساعات الهدوء',
                      onChanged: (bool v) {
                        setState(() => _quiet = v);
                        widget.onQuietHoursChanged?.call(v);
                      },
                    ),
                  ],
                ),
                if (_quiet) ...<Widget>[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (int i = 0; i < _quietRanges.length; i++)
                        _Chip(
                          label: _quietRanges[i],
                          dark: dark,
                          icon: Icons.schedule_rounded,
                          selected: _quietRange == i,
                          onTap: () => setState(() => _quietRange = i),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Per-channel toggles with badge counts.
          _Glass(
            dark: dark,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _SectionLabel('القنوات', dark: dark),
                for (final SukoonChannelSpec c in widget.channels)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: c.seedColor,
                            borderRadius: _petal(13),
                          ),
                          child: Icon(
                            c.icon,
                            color: const Color(0xFFF7F5EC),
                            size: 19,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                c.nameAr,
                                style: _style(
                                  14.5,
                                  FontWeight.w800,
                                  _ink(dark),
                                ),
                              ),
                              Text(
                                'أهمية ${c.importance.labelAr}',
                                style: _style(
                                  12,
                                  FontWeight.w500,
                                  _muted(dark),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SukoonCountBadge(
                          spec: SukoonBadgeSpec(count: _unreadFor(c.id)),
                          dark: dark,
                        ),
                        const SizedBox(width: 12),
                        _Toggle(
                          value: _channelOn[c.id] ?? true,
                          dark: dark,
                          label: 'قناة ${c.nameAr}',
                          onChanged: (bool v) =>
                              setState(() => _channelOn[c.id] = v),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (_items.isEmpty)
            _Glass(
              dark: dark,
              seedDot: true,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                children: <Widget>[
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: _deep.withValues(alpha: 0.16),
                      borderRadius: _petal(24),
                    ),
                    child: Icon(
                      Icons.notifications_off_rounded,
                      size: 30,
                      color: dark ? const Color(0xFF9DB8A4) : _deep,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'كل شيء هادئ',
                    style: _style(19, FontWeight.w800, _ink(dark)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'لا إشعارات الآن. حين يصل شيء مهم، سيظهر هنا بهدوء.',
                    textAlign: TextAlign.center,
                    style: _style(
                      13.5,
                      FontWeight.w500,
                      _muted(dark),
                      height: 1.55,
                    ),
                  ),
                  if (widget.items == null) ...<Widget>[
                    const SizedBox(height: 18),
                    _Chip(
                      label: 'استعادة العيّنة',
                      dark: dark,
                      icon: Icons.restart_alt_rounded,
                      onTap: () => setState(
                        () => _items = List<SukoonCenterItem>.of(
                          SukoonCenterItem.samples,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )
          else if (allHidden)
            _Glass(
              dark: dark,
              padding: const EdgeInsets.all(22),
              child: Text(
                'كل القنوات مغلقة الآن — الإشعارات محفوظة وتعود عند فتح قناة.',
                textAlign: TextAlign.center,
                style: _style(14, FontWeight.w600, _muted(dark), height: 1.55),
              ),
            )
          else
            for (final SukoonChannelSpec c in visibleChannels) ...<Widget>[
              Row(
                children: <Widget>[
                  Icon(c.icon, size: 17, color: _muted(dark)),
                  const SizedBox(width: 7),
                  Text(
                    c.nameAr,
                    style: _style(15, FontWeight.w800, _ink(dark)),
                  ),
                  const SizedBox(width: 8),
                  SukoonCountBadge(
                    spec: SukoonBadgeSpec(count: _unreadFor(c.id)),
                    dark: dark,
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _clearGroup(c.id),
                    child: Text(
                      'مسح المجموعة',
                      style: _style(12.5, FontWeight.w700, _muted(dark)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final SukoonCenterItem item in _items.where(
                (SukoonCenterItem i) => i.channelId == c.id,
              )) ...<Widget>[_itemCard(item), const SizedBox(height: 10)],
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Channel gallery
// ---------------------------------------------------------------------------

/// One channel as a glass card: petal icon tile, importance pill,
/// sound / vibration / lock-screen / badge behaviour at a glance.
class SukoonChannelSpecCard extends StatelessWidget {
  const SukoonChannelSpecCard({
    super.key,
    required this.channel,
    this.dark = true,
    this.selected = false,
    this.onTap,
    this.onToggleEnabled,
  });

  final SukoonChannelSpec channel;
  final bool dark;
  final bool selected;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleEnabled;

  Widget _meta(IconData icon, String label, bool on) {
    final Color c = on ? _ink(dark) : _muted(dark).withValues(alpha: 0.55);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 15, color: c),
        const SizedBox(width: 4),
        Text(label, style: _style(11.5, FontWeight.w700, c)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final SukoonChannelSpec c = channel;
    return _Glass(
      dark: dark,
      radius: 26,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: c.seedColor,
                      borderRadius: _petal(17),
                    ),
                    child: Icon(
                      c.icon,
                      color: const Color(0xFFF7F5EC),
                      size: 24,
                    ),
                  ),
                  if (c.badge.isVisible)
                    PositionedDirectional(
                      top: -6,
                      end: -6,
                      child: SukoonCountBadge(spec: c.badge, dark: dark),
                    ),
                ],
              ),
              const Spacer(),
              if (onToggleEnabled != null)
                _Toggle(
                  value: c.enabled,
                  dark: dark,
                  label: 'تفعيل قناة ${c.nameAr}',
                  onChanged: onToggleEnabled!,
                )
              else if (selected)
                const _SeedDot(size: 9),
            ],
          ),
          const SizedBox(height: 12),
          Text(c.nameAr, style: _style(16.5, FontWeight.w800, _ink(dark))),
          const SizedBox(height: 3),
          Text(
            c.descriptionAr,
            style: _style(12.5, FontWeight.w500, _muted(dark), height: 1.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'أهمية ${c.importance.labelAr}',
                  style: _style(
                    11.5,
                    FontWeight.w800,
                    dark ? _gold : const Color(0xFF7A5E2E),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _ink(dark).withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  c.id,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ).copyWith(color: _muted(dark)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: <Widget>[
              _meta(
                c.soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                c.soundEnabled ? 'صوت' : 'صامت',
                c.soundEnabled,
              ),
              _meta(
                Icons.vibration_rounded,
                c.vibrationEnabled ? 'اهتزاز' : 'بلا اهتزاز',
                c.vibrationEnabled,
              ),
              _meta(
                Icons.lock_rounded,
                c.showOnLockScreen ? 'شاشة القفل' : 'مخفي عن القفل',
                c.showOnLockScreen,
              ),
              _meta(
                Icons.circle_rounded,
                c.badge.isVisible ? 'شارة' : 'بلا شارة',
                c.badge.isVisible,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Gallery of the house channels (music, messages, calls, downloads,
/// reminders, promo) with selection and optional enable toggles.
class SukoonChannelGallery extends StatefulWidget {
  const SukoonChannelGallery({
    super.key,
    this.channels = SukoonChannelSpec.presets,
    this.dark = true,
    this.selectedId,
    this.showToggles = false,
    this.onChannelTap,
    this.onChannelToggle,
  });

  final List<SukoonChannelSpec> channels;
  final bool dark;
  final String? selectedId;
  final bool showToggles;
  final ValueChanged<SukoonChannelSpec>? onChannelTap;
  final void Function(SukoonChannelSpec channel, bool enabled)? onChannelToggle;

  @override
  State<SukoonChannelGallery> createState() => _SukoonChannelGalleryState();
}

class _SukoonChannelGalleryState extends State<SukoonChannelGallery> {
  late List<SukoonChannelSpec> _channels;
  String? _selected;

  @override
  void initState() {
    super.initState();
    _channels = List<SukoonChannelSpec>.of(widget.channels);
    _selected = widget.selectedId;
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final SukoonChannelSpec? selected = _selected == null
        ? null
        : _channels
              .where((SukoonChannelSpec c) => c.id == _selected)
              .firstOrNull;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SectionLabel(
            'قنوات الإشعارات',
            dark: dark,
            trailing: Text(
              '${_channels.length} قنوات',
              style: _style(12.5, FontWeight.w700, _muted(dark)),
            ),
          ),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final int cols = c.maxWidth >= 760
                  ? 3
                  : c.maxWidth >= 470
                  ? 2
                  : 1;
              const double gap = 14;
              final double w = (c.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: <Widget>[
                  for (final SukoonChannelSpec ch in _channels)
                    SizedBox(
                      width: w,
                      child: SukoonChannelSpecCard(
                        channel: ch,
                        dark: dark,
                        selected: _selected == ch.id,
                        onTap: () {
                          setState(() => _selected = ch.id);
                          widget.onChannelTap?.call(ch);
                        },
                        onToggleEnabled: widget.showToggles
                            ? (bool v) {
                                setState(() {
                                  _channels = _channels
                                      .map(
                                        (SukoonChannelSpec x) => x.id == ch.id
                                            ? x.copyWith(enabled: v)
                                            : x,
                                      )
                                      .toList();
                                });
                                widget.onChannelToggle?.call(ch, v);
                              }
                            : null,
                      ),
                    ),
                ],
              );
            },
          ),
          if (selected != null) ...<Widget>[
            const SizedBox(height: 16),
            _Glass(
              dark: dark,
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Row(
                children: <Widget>[
                  const _SeedDot(size: 8),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'قناة ${selected.nameAr}: أهمية '
                      '${selected.importance.labelAr} — '
                      '${selected.importance.descriptionAr}.',
                      style: _style(
                        13,
                        FontWeight.w600,
                        _ink(dark),
                        height: 1.55,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Media queue
// ---------------------------------------------------------------------------

/// Up-next queue sheet: now-playing row pinned on top, upcoming
/// tracks with reorder buttons (calm, accessible — no drag hunting)
/// and swipe-to-remove. Shuffle / repeat toggles included.
///
/// Owns local state seeded from [items]; every change reports the
/// full new list through [onChanged]. Present it with
/// [sukoonShowGlassSheet] or drop it inline.
class SukoonQueueSheet extends StatefulWidget {
  const SukoonQueueSheet({
    super.key,
    this.items,
    this.currentIndex = 0,
    this.dark = true,
    this.onChanged,
    this.onPlayItem,
    this.onAction,
  });

  /// Initial queue; [SukoonQueueItem.samples] when omitted.
  final List<SukoonQueueItem>? items;
  final int currentIndex;
  final bool dark;
  final ValueChanged<List<SukoonQueueItem>>? onChanged;
  final void Function(SukoonQueueItem item, int index)? onPlayItem;

  /// 'shuffle' / 'repeat' / 'clear' taps.
  final ValueChanged<String>? onAction;

  /// Present as a glass bottom sheet.
  static Future<void> show(
    BuildContext context, {
    List<SukoonQueueItem>? items,
    int currentIndex = 0,
    bool dark = true,
    ValueChanged<List<SukoonQueueItem>>? onChanged,
    void Function(SukoonQueueItem item, int index)? onPlayItem,
  }) => sukoonShowGlassSheet<void>(
    context,
    dark: dark,
    child: SukoonQueueSheet(
      items: items,
      currentIndex: currentIndex,
      dark: dark,
      onChanged: onChanged,
      onPlayItem: onPlayItem,
    ),
  );

  @override
  State<SukoonQueueSheet> createState() => _SukoonQueueSheetState();
}

class _SukoonQueueSheetState extends State<SukoonQueueSheet> {
  late List<SukoonQueueItem> _items;
  late int _current;
  bool _shuffle = false;
  bool _repeat = false;

  @override
  void initState() {
    super.initState();
    _items = List<SukoonQueueItem>.of(widget.items ?? SukoonQueueItem.samples);
    _current = _items.isEmpty
        ? 0
        : widget.currentIndex.clamp(0, _items.length - 1);
  }

  void _emit() =>
      widget.onChanged?.call(List<SukoonQueueItem>.unmodifiable(_items));

  void _move(int index, int delta) {
    final int target = index + delta;
    if (target < 0 || target >= _items.length) return;
    // The playing track stays pinned; reorder only what's up next.
    if (index == _current || target == _current) return;
    setState(() {
      final SukoonQueueItem item = _items.removeAt(index);
      _items.insert(target, item);
    });
    _emit();
  }

  void _remove(SukoonQueueItem item) {
    setState(() {
      final int idx = _items.indexWhere((SukoonQueueItem i) => i.id == item.id);
      _items.removeWhere((SukoonQueueItem i) => i.id == item.id);
      if (idx >= 0 && idx < _current) _current -= 1;
      if (_current >= _items.length) {
        _current = _items.isEmpty ? 0 : _items.length - 1;
      }
    });
    _emit();
  }

  Widget _row(SukoonQueueItem item, int index) {
    final bool dark = widget.dark;
    final bool isCurrent = index == _current;
    final bool played = index < _current;
    final Widget content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isCurrent
            ? _gold.withValues(alpha: dark ? 0.14 : 0.20)
            : _ink(dark).withValues(alpha: 0.045),
        borderRadius: _petal(20),
        border: Border.all(
          color: isCurrent
              ? _gold.withValues(alpha: 0.45)
              : _ink(dark).withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: <Widget>[
          SukoonAlbumArt(track: item.track, size: 48, radius: 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (isCurrent) ...<Widget>[
                      const _SeedDot(size: 7),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        item.track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _style(
                          15,
                          FontWeight.w800,
                          _ink(dark).withValues(alpha: played ? 0.55 : 1),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  isCurrent
                      ? 'يُشغَّل الآن · ${item.track.artist}'
                      : '${item.track.artist}'
                            '${item.sourceAr == null ? '' : ' · ${item.sourceAr}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _style(12.5, FontWeight.w500, _muted(dark)),
                ),
              ],
            ),
          ),
          Text(
            SukoonNowPlaying.formatTime(item.track.duration),
            style: _style(12.5, FontWeight.w700, _muted(dark)),
          ),
          const SizedBox(width: 6),
          if (!isCurrent) ...<Widget>[
            _IconBtn(
              icon: Icons.keyboard_arrow_up_rounded,
              dark: dark,
              label: 'تقديم ${item.track.title}',
              size: 34,
              onTap: index - 1 == _current || index == 0
                  ? null
                  : () => _move(index, -1),
            ),
            const SizedBox(width: 4),
            _IconBtn(
              icon: Icons.keyboard_arrow_down_rounded,
              dark: dark,
              label: 'تأخير ${item.track.title}',
              size: 34,
              onTap: index >= _items.length - 1 ? null : () => _move(index, 1),
            ),
          ] else
            Icon(
              item.track.isPlaying
                  ? Icons.graphic_eq_rounded
                  : Icons.pause_rounded,
              size: 22,
              color: _gold,
            ),
        ],
      ),
    );
    if (isCurrent) {
      return GestureDetector(
        onTap: () => widget.onPlayItem?.call(item, index),
        child: content,
      );
    }
    return Dismissible(
      key: ValueKey<String>('sukoon-queue-${item.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        decoration: BoxDecoration(
          color: _clay.withValues(alpha: 0.88),
          borderRadius: _petal(20),
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 18),
        child: const Icon(
          Icons.playlist_remove_rounded,
          color: Color(0xFFF7F5EC),
          size: 24,
        ),
      ),
      onDismissed: (_) => _remove(item),
      child: GestureDetector(
        onTap: () {
          setState(() => _current = index);
          widget.onPlayItem?.call(item, index);
        },
        child: content,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final int upNext = _items.isEmpty
        ? 0
        : (_items.length - _current - 1).clamp(0, _items.length);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        radius: 32,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SheetHeader(
              title: 'التالي في القائمة',
              subtitle: _items.isEmpty
                  ? 'القائمة فارغة'
                  : '$upNext بعد الحالي · اسحب للإزالة',
              dark: dark,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _IconBtn(
                    icon: Icons.shuffle_rounded,
                    dark: dark,
                    label: 'تشغيل عشوائي',
                    filled: _shuffle,
                    onTap: () {
                      setState(() => _shuffle = !_shuffle);
                      widget.onAction?.call('shuffle');
                    },
                  ),
                  const SizedBox(width: 8),
                  _IconBtn(
                    icon: Icons.repeat_rounded,
                    dark: dark,
                    label: 'تكرار',
                    filled: _repeat,
                    onTap: () {
                      setState(() => _repeat = !_repeat);
                      widget.onAction?.call('repeat');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.queue_music_rounded,
                      size: 36,
                      color: _muted(dark),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'لا شيء في القائمة',
                      style: _style(16, FontWeight.w800, _ink(dark)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'أضف أغنية وستظهر هنا بهدوء.',
                      style: _style(13, FontWeight.w500, _muted(dark)),
                    ),
                    if (widget.items == null) ...<Widget>[
                      const SizedBox(height: 14),
                      _Chip(
                        label: 'استعادة العيّنة',
                        dark: dark,
                        icon: Icons.restart_alt_rounded,
                        onTap: () => setState(() {
                          _items = List<SukoonQueueItem>.of(
                            SukoonQueueItem.samples,
                          );
                          _current = 0;
                        }),
                      ),
                    ],
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 9),
                  itemBuilder: (BuildContext context, int i) =>
                      _row(_items[i], i),
                ),
              ),
            if (_items.length > 1) ...<Widget>[
              const SizedBox(height: 14),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _Chip(
                  label: 'مسح التالي',
                  dark: dark,
                  icon: Icons.clear_all_rounded,
                  onTap: () {
                    setState(() {
                      final SukoonQueueItem keep = _items[_current];
                      _items = <SukoonQueueItem>[keep];
                      _current = 0;
                    });
                    _emit();
                    widget.onAction?.call('clear');
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Synced lyrics
// ---------------------------------------------------------------------------

/// Synced lyrics: the active line is large and inked with a gold
/// seed, past lines recede, the view auto-scrolls to keep the active
/// line centred, and tapping a line seeks ([onLineTap]).
///
/// Named `…V21` because kits v6a already exports a `SukoonLyricsView`.
class SukoonLyricsViewV21 extends StatefulWidget {
  const SukoonLyricsViewV21({
    super.key,
    this.lines = SukoonLyricLine.samples,
    this.position = const Duration(minutes: 1, seconds: 24),
    this.dark = true,
    this.height = 320,
    this.onLineTap,
  });

  final List<SukoonLyricLine> lines;
  final Duration position;
  final bool dark;
  final double height;
  final ValueChanged<SukoonLyricLine>? onLineTap;

  /// Index of the line active at [position] (−1 before the first).
  static int activeIndex(List<SukoonLyricLine> lines, Duration position) {
    int active = -1;
    for (int i = 0; i < lines.length; i++) {
      if (position >= lines[i].at) active = i;
    }
    return active;
  }

  @override
  State<SukoonLyricsViewV21> createState() => _SukoonLyricsViewV21State();
}

class _SukoonLyricsViewV21State extends State<SukoonLyricsViewV21> {
  static const double _lineExtent = 62;
  final ScrollController _scroll = ScrollController();
  int _lastActive = -2;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToActive(int active) {
    if (active < 0 || active == _lastActive || !_scroll.hasClients) return;
    _lastActive = active;
    final double target =
        (active * _lineExtent - widget.height / 2 + _lineExtent / 2).clamp(
          0.0,
          _scroll.position.maxScrollExtent,
        );
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    final int active = SukoonLyricsViewV21.activeIndex(
      widget.lines,
      widget.position,
    );
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _scrollToActive(active),
    );
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        radius: 28,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SectionLabel(
              'كلمات الأغنية',
              dark: dark,
              trailing: Text(
                SukoonNowPlaying.formatTime(widget.position),
                style: _style(12.5, FontWeight.w700, _muted(dark)),
              ),
            ),
            SizedBox(
              height: widget.height,
              child: widget.lines.isEmpty
                  ? Center(
                      child: Text(
                        'لا كلمات متزامنة لهذه الأغنية بعد',
                        style: _style(14, FontWeight.w600, _muted(dark)),
                      ),
                    )
                  : ListView.builder(
                      controller: _scroll,
                      itemExtent: _lineExtent,
                      itemCount: widget.lines.length,
                      itemBuilder: (BuildContext context, int i) {
                        final SukoonLyricLine line = widget.lines[i];
                        final bool isActive = i == active;
                        final bool past = i < active;
                        return GestureDetector(
                          onTap: () => widget.onLineTap?.call(line),
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 300),
                            opacity: isActive
                                ? 1
                                : past
                                ? 0.42
                                : 0.68,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  width: isActive ? 9 : 5,
                                  height: isActive ? 9 : 5,
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? _gold
                                        : _ink(dark).withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 300,
                                        ),
                                        style: _style(
                                          isActive ? 21 : 16.5,
                                          isActive
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          _ink(dark),
                                          height: 1.4,
                                        ),
                                        child: Text(
                                          line.text,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (line.translationAr != null)
                                        Text(
                                          line.translationAr!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: _style(
                                            12.5,
                                            FontWeight.w500,
                                            _muted(dark),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  SukoonNowPlaying.formatTime(line.at),
                                  style: _style(
                                    11.5,
                                    FontWeight.w600,
                                    _muted(dark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Output picker
// ---------------------------------------------------------------------------

/// Audio output picker: phone, Bluetooth, AirPlay-like wireless,
/// cast and wired rows with battery pills, plus a calm volume slider.
class SukoonOutputPicker extends StatefulWidget {
  const SukoonOutputPicker({
    super.key,
    this.devices = SukoonOutputDevice.samples,
    this.selectedId = 'buds',
    this.volume = 0.55,
    this.dark = true,
    this.onSelect,
    this.onVolumeChanged,
  });

  final List<SukoonOutputDevice> devices;
  final String selectedId;
  final double volume;
  final bool dark;
  final ValueChanged<SukoonOutputDevice>? onSelect;
  final ValueChanged<double>? onVolumeChanged;

  static Future<void> show(
    BuildContext context, {
    bool dark = true,
    ValueChanged<SukoonOutputDevice>? onSelect,
  }) => sukoonShowGlassSheet<void>(
    context,
    dark: dark,
    child: SukoonOutputPicker(dark: dark, onSelect: onSelect),
  );

  @override
  State<SukoonOutputPicker> createState() => _SukoonOutputPickerState();
}

class _SukoonOutputPickerState extends State<SukoonOutputPicker> {
  late String _selected;
  late double _volume;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedId;
    _volume = widget.volume.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        radius: 32,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SheetHeader(
              title: 'إخراج الصوت',
              subtitle: 'اختر أين يُسمَع الصوت',
              dark: dark,
            ),
            const SizedBox(height: 16),
            for (final SukoonOutputDevice d in widget.devices) ...<Widget>[
              GestureDetector(
                onTap: () {
                  setState(() => _selected = d.id);
                  widget.onSelect?.call(d);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _selected == d.id
                        ? _gold.withValues(alpha: dark ? 0.14 : 0.20)
                        : _ink(dark).withValues(alpha: 0.045),
                    borderRadius: _petal(20),
                    border: Border.all(
                      color: _selected == d.id
                          ? _gold.withValues(alpha: 0.45)
                          : _ink(dark).withValues(alpha: 0.06),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _selected == d.id
                              ? _deep
                              : _ink(dark).withValues(alpha: 0.10),
                          borderRadius: _petal(15),
                        ),
                        child: Icon(
                          d.kind.icon,
                          size: 22,
                          color: _selected == d.id
                              ? const Color(0xFFF7F5EC)
                              : _ink(dark),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              d.nameAr,
                              style: _style(15, FontWeight.w800, _ink(dark)),
                            ),
                            Text(
                              _selected == d.id
                                  ? 'متصل الآن · ${d.kind.labelAr}'
                                  : (d.detailAr ?? d.kind.labelAr),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _style(
                                12.5,
                                FontWeight.w500,
                                _muted(dark),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (d.batteryPercent != null) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _ink(dark).withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.battery_std_rounded,
                                size: 14,
                                color: _muted(dark),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${d.batteryPercent}٪',
                                style: _style(
                                  11.5,
                                  FontWeight.w800,
                                  _muted(dark),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      if (_selected == d.id)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 22,
                          color: _gold,
                        )
                      else
                        Icon(
                          Icons.circle_outlined,
                          size: 20,
                          color: _muted(dark).withValues(alpha: 0.6),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 9),
            ],
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Icon(
                  _volume == 0
                      ? Icons.volume_off_rounded
                      : _volume < 0.5
                      ? Icons.volume_down_rounded
                      : Icons.volume_up_rounded,
                  size: 20,
                  color: _muted(dark),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CalmSlider(
                    value: _volume,
                    dark: dark,
                    label: 'مستوى الصوت',
                    onChanged: (double v) {
                      setState(() => _volume = v);
                      widget.onVolumeChanged?.call(v);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(_volume * 100).round()}٪',
                  style: _style(13, FontWeight.w800, _ink(dark)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sleep timer
// ---------------------------------------------------------------------------

/// Sleep-timer sheet: calm duration choices, end-of-track / chapter,
/// and a gentle fade-out toggle. [onSelect] receives null for "off",
/// [Duration.zero] for end-of-track, otherwise the chosen duration.
class SukoonSleepTimerSheet extends StatefulWidget {
  const SukoonSleepTimerSheet({
    super.key,
    this.dark = true,
    this.initial,
    this.onSelect,
  });

  final bool dark;

  /// Initially selected duration (null = off).
  final Duration? initial;
  final void Function(Duration? duration, bool fadeOut)? onSelect;

  static Future<void> show(
    BuildContext context, {
    bool dark = true,
    void Function(Duration? duration, bool fadeOut)? onSelect,
  }) => sukoonShowGlassSheet<void>(
    context,
    dark: dark,
    child: SukoonSleepTimerSheet(dark: dark, onSelect: onSelect),
  );

  @override
  State<SukoonSleepTimerSheet> createState() => _SukoonSleepTimerSheetState();
}

class _SukoonSleepTimerSheetState extends State<SukoonSleepTimerSheet> {
  // -1 = off, 0 = end of track, >0 = minutes.
  late int _choice;
  bool _fadeOut = true;

  static const List<int> _minutes = <int>[5, 10, 15, 30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    _choice = widget.initial == null ? -1 : widget.initial!.inMinutes;
  }

  Duration? get _selected => _choice < 0 ? null : Duration(minutes: _choice);

  String get _summary => switch (_choice) {
    -1 => 'المؤقّت متوقف — سيستمر التشغيل',
    0 => 'سيتوقف عند نهاية الأغنية أو الفصل الحالي',
    _ =>
      'سيتوقف التشغيل بعد $_choice دقيقة'
          '${_fadeOut ? ' مع خفض تدريجي للصوت' : ''}',
  };

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: _Glass(
        dark: dark,
        radius: 32,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _SheetHeader(
              title: 'مؤقّت النوم',
              subtitle: 'يتوقف التشغيل بهدوء وأنت نائم',
              dark: dark,
              trailing: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _deep,
                  borderRadius: _petal(15),
                ),
                child: const Icon(
                  Icons.bedtime_rounded,
                  color: Color(0xFFF7F5EC),
                  size: 21,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: <Widget>[
                _Chip(
                  label: 'متوقف',
                  dark: dark,
                  icon: Icons.power_settings_new_rounded,
                  selected: _choice == -1,
                  onTap: () => setState(() => _choice = -1),
                ),
                for (final int m in _minutes)
                  _Chip(
                    label: '$m دقيقة',
                    dark: dark,
                    icon: Icons.schedule_rounded,
                    selected: _choice == m,
                    onTap: () => setState(() => _choice = m),
                  ),
                _Chip(
                  label: 'نهاية الأغنية / الفصل',
                  dark: dark,
                  icon: Icons.skip_next_rounded,
                  selected: _choice == 0,
                  onTap: () => setState(() => _choice = 0),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'خفض تدريجي للصوت',
                        style: _style(14.5, FontWeight.w800, _ink(dark)),
                      ),
                      Text(
                        'يهدأ الصوت في آخر دقيقة قبل التوقف',
                        style: _style(12.5, FontWeight.w500, _muted(dark)),
                      ),
                    ],
                  ),
                ),
                _Toggle(
                  value: _fadeOut,
                  dark: dark,
                  label: 'خفض تدريجي للصوت',
                  onChanged: (bool v) => setState(() => _fadeOut = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: dark ? 0.12 : 0.18),
                borderRadius: _petal(16),
              ),
              child: Row(
                children: <Widget>[
                  const _SeedDot(size: 8),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _summary,
                      style: _style(13.5, FontWeight.w700, _ink(dark)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => widget.onSelect?.call(_selected, _fadeOut),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: _deep,
                  borderRadius: _petal(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  _choice < 0 ? 'إيقاف المؤقّت' : 'تفعيل المؤقّت',
                  style: _style(15.5, FontWeight.w800, const Color(0xFFF7F5EC)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Now-playing shell v21
// ---------------------------------------------------------------------------

enum _NowTab { art, lyrics, queue }

/// The v21 now-playing shell in one widget: black island mirror on
/// top, square album art with lyrics / queue tabs, scrubber,
/// transport, and output + sleep-timer sheets wired in.
///
/// Local state (playing, position, favourite, tab, queue index) is
/// simulated and reported through callbacks — connect them to your
/// real player. `const SukoonNowPlayingV21()` already renders a
/// complete calm player with sample data.
class SukoonNowPlayingV21 extends StatefulWidget {
  const SukoonNowPlayingV21({
    super.key,
    this.track,
    this.queue,
    this.lyrics = SukoonLyricLine.samples,
    this.dark = true,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.onSeek,
    this.onFavorite,
    this.onQueueChanged,
    this.onOutputSelected,
    this.onSleepTimer,
    this.onAction,
  });

  /// Initial track; first queue item / sample when omitted.
  final SukoonNowPlaying? track;

  /// Play queue; [SukoonQueueItem.samples] when omitted.
  final List<SukoonQueueItem>? queue;
  final List<SukoonLyricLine> lyrics;
  final bool dark;
  final VoidCallback? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final ValueChanged<Duration>? onSeek;
  final ValueChanged<bool>? onFavorite;
  final ValueChanged<List<SukoonQueueItem>>? onQueueChanged;
  final ValueChanged<SukoonOutputDevice>? onOutputSelected;
  final void Function(Duration? duration, bool fadeOut)? onSleepTimer;

  /// 'share' / 'more' and other secondary taps.
  final ValueChanged<String>? onAction;

  @override
  State<SukoonNowPlayingV21> createState() => _SukoonNowPlayingV21State();
}

class _SukoonNowPlayingV21State extends State<SukoonNowPlayingV21> {
  late List<SukoonQueueItem> _queue;
  late SukoonNowPlaying _track;
  int _index = 0;
  _NowTab _tab = _NowTab.art;
  Duration? _sleep;

  @override
  void initState() {
    super.initState();
    _queue = List<SukoonQueueItem>.of(widget.queue ?? SukoonQueueItem.samples);
    _track =
        widget.track ??
        (_queue.isNotEmpty
            ? _queue.first.track
            : const SukoonNowPlaying(
                title: 'ليل الزيتون',
                artist: 'فرقة الساحل',
              ));
  }

  void _playIndex(int index) {
    if (index < 0 || index >= _queue.length) return;
    setState(() {
      _index = index;
      _track = _queue[index].track.copyWith(
        position: Duration.zero,
        isPlaying: true,
      );
    });
  }

  Widget _pane(double artSize) {
    final bool dark = widget.dark;
    switch (_tab) {
      case _NowTab.art:
        return Column(
          key: const ValueKey<String>('now-art'),
          children: <Widget>[
            SukoonAlbumArt(track: _track, size: artSize, radius: 34),
            const SizedBox(height: 18),
            Text(
              _track.title,
              textAlign: TextAlign.center,
              style: _style(24, FontWeight.w800, _ink(dark)),
            ),
            const SizedBox(height: 3),
            Text(
              _track.album == null
                  ? _track.artist
                  : '${_track.artist} · ${_track.album}',
              textAlign: TextAlign.center,
              style: _style(15, FontWeight.w600, _muted(dark)),
            ),
          ],
        );
      case _NowTab.lyrics:
        return SukoonLyricsViewV21(
          key: const ValueKey<String>('now-lyrics'),
          lines: widget.lyrics,
          position: _track.position,
          dark: dark,
          height: artSize - 44,
          onLineTap: (SukoonLyricLine line) {
            setState(() => _track = _track.copyWith(position: line.at));
            widget.onSeek?.call(line.at);
          },
        );
      case _NowTab.queue:
        return SukoonQueueSheet(
          key: const ValueKey<String>('now-queue'),
          items: _queue,
          currentIndex: _index,
          dark: dark,
          onChanged: (List<SukoonQueueItem> q) {
            _queue = q;
            widget.onQueueChanged?.call(q);
          },
          onPlayItem: (SukoonQueueItem item, int i) => _playIndex(i),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = widget.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints c) {
          final double artSize = (c.maxWidth - 8).clamp(240.0, 348.0);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: SukoonIslandMusicMirror(
                  track: _track,
                  expanded: true,
                  onPlayPause: () {
                    setState(
                      () => _track = _track.copyWith(
                        isPlaying: !_track.isPlaying,
                      ),
                    );
                    widget.onPlayPause?.call();
                  },
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _Chip(
                    label: 'الغلاف',
                    dark: dark,
                    icon: Icons.album_rounded,
                    selected: _tab == _NowTab.art,
                    onTap: () => setState(() => _tab = _NowTab.art),
                  ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: 'الكلمات',
                    dark: dark,
                    icon: Icons.lyrics_rounded,
                    selected: _tab == _NowTab.lyrics,
                    onTap: () => setState(() => _tab = _NowTab.lyrics),
                  ),
                  const SizedBox(width: 8),
                  _Chip(
                    label: 'القائمة',
                    dark: dark,
                    icon: Icons.queue_music_rounded,
                    selected: _tab == _NowTab.queue,
                    onTap: () => setState(() => _tab = _NowTab.queue),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _pane(artSize),
              ),
              const SizedBox(height: 20),
              _Glass(
                dark: dark,
                radius: 30,
                seedDot: true,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  children: <Widget>[
                    if (_tab != _NowTab.art) ...<Widget>[
                      Text(
                        '${_track.title} — ${_track.artist}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _style(16, FontWeight.w800, _ink(dark)),
                      ),
                      const SizedBox(height: 10),
                    ],
                    _CalmSlider(
                      value: _track.progress,
                      dark: dark,
                      label: 'موضع التشغيل',
                      onChanged: (double v) {
                        final Duration pos = Duration(
                          milliseconds: (_track.duration.inMilliseconds * v)
                              .round(),
                        );
                        setState(() => _track = _track.copyWith(position: pos));
                        widget.onSeek?.call(pos);
                      },
                    ),
                    Row(
                      children: <Widget>[
                        Text(
                          SukoonNowPlaying.formatTime(_track.position),
                          style: _style(12.5, FontWeight.w700, _muted(dark)),
                        ),
                        const Spacer(),
                        if (_sleep != null) ...<Widget>[
                          const Icon(
                            Icons.bedtime_rounded,
                            size: 15,
                            color: _gold,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _sleep == Duration.zero
                                ? 'نوم: نهاية الأغنية'
                                : 'نوم بعد ${_sleep!.inMinutes} د',
                            style: _style(12, FontWeight.w700, _gold),
                          ),
                          const Spacer(),
                        ],
                        Text(
                          '-${SukoonNowPlaying.formatTime(_track.duration - _track.position)}',
                          style: _style(12.5, FontWeight.w700, _muted(dark)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _IconBtn(
                          icon: Icons.skip_previous_rounded,
                          dark: dark,
                          label: 'السابق',
                          size: 52,
                          onTap: () {
                            if (_index > 0) _playIndex(_index - 1);
                            widget.onPrevious?.call();
                          },
                        ),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: () {
                            setState(
                              () => _track = _track.copyWith(
                                isPlaying: !_track.isPlaying,
                              ),
                            );
                            widget.onPlayPause?.call();
                          },
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: _deep,
                              borderRadius: _petal(26),
                            ),
                            child: Icon(
                              _track.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 38,
                              color: const Color(0xFFF7F5EC),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        _IconBtn(
                          icon: Icons.skip_next_rounded,
                          dark: dark,
                          label: 'التالي',
                          size: 52,
                          onTap: () {
                            if (_index < _queue.length - 1) {
                              _playIndex(_index + 1);
                            }
                            widget.onNext?.call();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _IconBtn(
                          icon: Icons.airplay_rounded,
                          dark: dark,
                          label: 'إخراج الصوت',
                          onTap: () => SukoonOutputPicker.show(
                            context,
                            dark: dark,
                            onSelect: widget.onOutputSelected,
                          ),
                        ),
                        _IconBtn(
                          icon: Icons.bedtime_rounded,
                          dark: dark,
                          label: 'مؤقّت النوم',
                          filled: _sleep != null,
                          onTap: () => SukoonSleepTimerSheet.show(
                            context,
                            dark: dark,
                            onSelect: (Duration? d, bool fade) {
                              setState(() => _sleep = d);
                              widget.onSleepTimer?.call(d, fade);
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                        _IconBtn(
                          icon: _track.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          dark: dark,
                          label: 'المفضّلة',
                          filled: _track.isFavorite,
                          onTap: () {
                            final bool next = !_track.isFavorite;
                            setState(
                              () => _track = _track.copyWith(isFavorite: next),
                            );
                            widget.onFavorite?.call(next);
                          },
                        ),
                        _IconBtn(
                          icon: Icons.share_rounded,
                          dark: dark,
                          label: 'مشاركة',
                          onTap: () => widget.onAction?.call('share'),
                        ),
                        _IconBtn(
                          icon: Icons.more_horiz_rounded,
                          dark: dark,
                          label: 'المزيد',
                          onTap: () => widget.onAction?.call('more'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
