// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v18 — widgets & live activities, deeper.
///
/// The island (see `sukoon_island_multi_v18.dart`) is the glance; this
/// file is everything around it: home-screen glass widgets in the three
/// classic sizes (small / medium / large — weather, calendar, music and
/// a wallet ring), the expanded lock-screen live-activity card with
/// progress and actions, a calm StandBy face, a widget gallery grid for
/// pickers, and the Dynamic Island expanded grid that shows every live
/// activity at once.
///
/// All surfaces are frosted matte glass with the petal corner and one
/// subtle gold seed — **no glow**, Arabic-first, RTL-correct, and
/// reduced-motion aware. The library renders; the app supplies data
/// (weather, balance, playback…) and handles the actions.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../colors.dart';
import '../../icons.dart';
import '../glass/sukoon_glass_surface.dart';
import '../glass/sukoon_glass_tokens.dart';
import 'sukoon_island_multi_v18.dart';

/// Home-widget footprint, mirroring the platform grid.
enum SukoonHomeWidgetSize {
  small,
  medium,
  large;

  /// Logical size on a phone home screen (points).
  Size get dimensions => switch (this) {
    SukoonHomeWidgetSize.small => const Size(158, 158),
    SukoonHomeWidgetSize.medium => const Size(338, 158),
    SukoonHomeWidgetSize.large => const Size(338, 338),
  };

  /// Grid cells occupied (columns × rows) on a 4-column home screen.
  (int, int) get gridSpan => switch (this) {
    SukoonHomeWidgetSize.small => (2, 2),
    SukoonHomeWidgetSize.medium => (4, 2),
    SukoonHomeWidgetSize.large => (4, 4),
  };

  String get label => switch (this) {
    SukoonHomeWidgetSize.small => 'صغيرة',
    SukoonHomeWidgetSize.medium => 'متوسطة',
    SukoonHomeWidgetSize.large => 'كبيرة',
  };
}

/// What a home widget shows.
enum SukoonHomeWidgetKind { weather, calendar, music, wallet }

/// Content for one home widget. Prefer [SukoonHomeWidgets] recipes.
@immutable
class SukoonHomeWidgetData {
  const SukoonHomeWidgetData({
    required this.kind,
    required this.title,
    this.subtitle,
    this.value,
    this.detail,
    this.progress,
    this.icon,
    this.emoji,
    this.accent,
    this.items = const <String>[],
  });

  final SukoonHomeWidgetKind kind;

  /// «القاهرة», «اليوم», track name, «المحفظة»…
  final String title;
  final String? subtitle;

  /// The big glanceable value: «٢٤°», «الثلاثاء ٢٥», «٤٬٢٥٠ ج»…
  final String? value;

  /// Secondary line: «مشمس، أقصى ٢٨°», «اجتماع بعد ساعة»…
  final String? detail;

  /// 0–1 — wallet ring fill, music progress, day progress…
  final double? progress;
  final IconData? icon;
  final String? emoji;
  final Color? accent;

  /// Rows for medium/large: forecast days, today's events, tracks…
  final List<String> items;

  IconData get resolvedIcon =>
      icon ??
      switch (kind) {
        SukoonHomeWidgetKind.weather => Icons.wb_sunny_rounded,
        SukoonHomeWidgetKind.calendar => Icons.calendar_month_rounded,
        SukoonHomeWidgetKind.music => Icons.music_note_rounded,
        SukoonHomeWidgetKind.wallet => Icons.account_balance_wallet_rounded,
      };

  Color get resolvedAccent =>
      accent ??
      switch (kind) {
        SukoonHomeWidgetKind.weather => SukoonGlassColors.gold,
        SukoonHomeWidgetKind.calendar => SukoonGlassColors.sage,
        SukoonHomeWidgetKind.music => SukoonGlassColors.olive,
        SukoonHomeWidgetKind.wallet => SukoonGlassColors.sage,
      };

  String get kindLabel => switch (kind) {
    SukoonHomeWidgetKind.weather => 'الطقس',
    SukoonHomeWidgetKind.calendar => 'التقويم',
    SukoonHomeWidgetKind.music => 'الموسيقى',
    SukoonHomeWidgetKind.wallet => 'المحفظة',
  };
}

/// Ready-made home-widget content with Arabic-first defaults.
abstract final class SukoonHomeWidgets {
  static SukoonHomeWidgetData weather({
    String city = 'القاهرة',
    required String temperature,
    String? condition,
    List<String> forecast = const <String>[],
  }) => SukoonHomeWidgetData(
    kind: SukoonHomeWidgetKind.weather,
    title: city,
    value: temperature,
    detail: condition,
    items: forecast,
  );

  static SukoonHomeWidgetData calendar({
    required String dayText,
    String? nextEvent,
    double? dayProgress,
    List<String> events = const <String>[],
  }) => SukoonHomeWidgetData(
    kind: SukoonHomeWidgetKind.calendar,
    title: 'اليوم',
    value: dayText,
    detail: nextEvent,
    progress: dayProgress,
    items: events,
  );

  static SukoonHomeWidgetData music({
    required String track,
    String? artist,
    double? progress,
    String? emoji,
    List<String> upNext = const <String>[],
  }) => SukoonHomeWidgetData(
    kind: SukoonHomeWidgetKind.music,
    title: track,
    subtitle: artist,
    detail: 'يُشغَّل الآن',
    progress: progress,
    emoji: emoji,
    items: upNext,
  );

  static SukoonHomeWidgetData wallet({
    required String balance,
    String? detail,
    double? ringProgress,
    List<String> rows = const <String>[],
  }) => SukoonHomeWidgetData(
    kind: SukoonHomeWidgetKind.wallet,
    title: 'المحفظة',
    value: balance,
    detail: detail,
    progress: ringProgress,
    items: rows,
  );
}

/// A frosted-glass home-screen widget in one of the three sizes.
///
/// Small is a single glance (icon, value, title); medium adds detail,
/// progress and up to two rows; large shows the full list (forecast,
/// events, queue) or, for the wallet, the big balance ring. Pass
/// [dark] for dark wallpapers / lock-screen stacks.
class SukoonHomeWidget extends StatelessWidget {
  const SukoonHomeWidget({
    super.key,
    required this.data,
    this.size = SukoonHomeWidgetSize.small,
    this.dark = false,
    this.onTap,
    this.scaleToFit = false,
  });

  final SukoonHomeWidgetData data;
  final SukoonHomeWidgetSize size;
  final bool dark;
  final VoidCallback? onTap;

  /// When true the widget fills its parent instead of using the fixed
  /// home-screen [SukoonHomeWidgetSize.dimensions] (gallery previews,
  /// tablets, in-app dashboards).
  final bool scaleToFit;

  @override
  Widget build(BuildContext context) {
    final Color ink = sukoonGlassInk(dark);
    final Widget body = switch (size) {
      SukoonHomeWidgetSize.small => _small(context, ink),
      SukoonHomeWidgetSize.medium => _medium(context, ink),
      SukoonHomeWidgetSize.large => _large(context, ink),
    };
    final Widget surface = SukoonGlassSurface(
      tokens: dark ? SukoonGlassTokens.onyxOlive : SukoonGlassTokens.ivory,
      petal: true,
      seedDot: true,
      padding: const EdgeInsets.all(18),
      onTap: onTap,
      child: body,
    );
    return Semantics(
      button: onTap != null,
      label:
          'أداة ${data.kindLabel} ${size.label}: ${data.title}'
          '${data.value == null ? '' : '، ${data.value}'}'
          '${data.detail == null ? '' : '، ${data.detail}'}',
      child: scaleToFit
          ? surface
          : SizedBox(
              width: size.dimensions.width,
              height: size.dimensions.height,
              child: surface,
            ),
    );
  }

  Widget _header(Color ink, {double iconSize = 20}) {
    return Row(
      children: <Widget>[
        if (data.emoji != null && data.emoji!.isNotEmpty)
          Text(data.emoji!, style: TextStyle(fontSize: iconSize, height: 1))
        else
          Icon(data.resolvedIcon, size: iconSize, color: data.resolvedAccent),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            data.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: ink.withValues(alpha: 0.75),
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _valueText(Color ink, double fontSize) {
    return Text(
      data.value ?? data.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        height: 1.2,
        color: ink,
      ),
    );
  }

  Widget _detailText(Color ink, {int maxLines = 2}) {
    final String? text = data.detail ?? data.subtitle;
    if (text == null) return const SizedBox.shrink();
    return Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12.5,
        height: 1.4,
        color: sukoonGlassMutedInk(dark),
      ),
    );
  }

  Widget _progressLine() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: SizedBox(
        height: 5,
        child: Stack(
          children: <Widget>[
            Container(color: sukoonGlassInk(dark).withValues(alpha: 0.14)),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: (data.progress ?? 0).clamp(0.0, 1.0),
              child: Container(color: data.resolvedAccent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _small(BuildContext context, Color ink) {
    if (data.kind == SukoonHomeWidgetKind.wallet && data.progress != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _header(ink),
          const Spacer(),
          Center(
            child: SukoonWalletRing(
              progress: data.progress!,
              size: 74,
              color: data.resolvedAccent,
              dark: dark,
              centerText: data.value,
            ),
          ),
          const Spacer(),
          _detailText(ink),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _header(ink),
        const Spacer(),
        _valueText(ink, 28),
        const SizedBox(height: 4),
        _detailText(ink, maxLines: 1),
        if (data.progress != null) ...<Widget>[
          const SizedBox(height: 10),
          _progressLine(),
        ],
      ],
    );
  }

  Widget _medium(BuildContext context, Color ink) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _header(ink),
              const Spacer(),
              _valueText(ink, 26),
              const SizedBox(height: 3),
              _detailText(ink, maxLines: 1),
              if (data.progress != null) ...<Widget>[
                const SizedBox(height: 10),
                _progressLine(),
              ],
            ],
          ),
        ),
        if (data.kind == SukoonHomeWidgetKind.wallet &&
            data.progress != null) ...<Widget>[
          const SizedBox(width: 16),
          Center(
            child: SukoonWalletRing(
              progress: data.progress!,
              size: 92,
              color: data.resolvedAccent,
              dark: dark,
            ),
          ),
        ] else if (data.items.isNotEmpty) ...<Widget>[
          const SizedBox(width: 16),
          Expanded(flex: 4, child: _itemRows(ink, maxRows: 3)),
        ],
      ],
    );
  }

  Widget _large(BuildContext context, Color ink) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _header(ink, iconSize: 22),
        const SizedBox(height: 14),
        if (data.kind == SukoonHomeWidgetKind.wallet && data.progress != null)
          Center(
            child: SukoonWalletRing(
              progress: data.progress!,
              size: 148,
              strokeWidth: 12,
              color: data.resolvedAccent,
              dark: dark,
              centerText: data.value,
              centerSubtext: data.detail,
            ),
          )
        else ...<Widget>[
          _valueText(ink, 40),
          const SizedBox(height: 4),
          _detailText(ink),
          if (data.progress != null) ...<Widget>[
            const SizedBox(height: 12),
            _progressLine(),
          ],
        ],
        if (data.items.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Expanded(child: _itemRows(ink, maxRows: 6)),
        ] else
          const Spacer(),
      ],
    );
  }

  Widget _itemRows(Color ink, {required int maxRows}) {
    final List<String> rows = data.items.take(maxRows).toList();
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0)
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 7),
              color: ink.withValues(alpha: 0.1),
            ),
          Row(
            children: <Widget>[
              SukoonGlassSeed(size: 5, color: data.resolvedAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  rows[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: ink.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The wallet balance ring: a calm arc (sage, or gold near the goal)
/// around a centred value. No glow — depth is the track contrast.
class SukoonWalletRing extends StatelessWidget {
  const SukoonWalletRing({
    super.key,
    required this.progress,
    this.size = 96,
    this.strokeWidth = 9,
    this.color = SukoonGlassColors.sage,
    this.dark = false,
    this.centerText,
    this.centerSubtext,
  });

  /// 0–1 of the goal/budget reached.
  final double progress;
  final double size;
  final double strokeWidth;
  final Color color;
  final bool dark;
  final String? centerText;
  final String? centerSubtext;

  @override
  Widget build(BuildContext context) {
    final bool reduced =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final Color ink = sukoonGlassInk(dark);
    return Semantics(
      label:
          'حلقة المحفظة: ${(progress.clamp(0.0, 1.0) * 100).round()}٪'
          '${centerText == null ? '' : '، $centerText'}',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
          duration: reduced ? Duration.zero : const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? child) {
            return CustomPaint(
              painter: _RingPainter(
                progress: value,
                color: color,
                track: ink.withValues(alpha: 0.13),
                strokeWidth: strokeWidth,
              ),
              child: child,
            );
          },
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(strokeWidth + 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    centerText ??
                        '${(progress.clamp(0.0, 1.0) * 100).round()}٪',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: size * 0.19,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: ink,
                    ),
                  ),
                  if (centerSubtext != null)
                    Text(
                      centerSubtext!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: size * 0.105,
                        height: 1.3,
                        color: sukoonGlassMutedInk(dark),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final Paint trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = track;
    final Paint arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
    // Gold seed at the arc's head — the one signature mark.
    if (progress > 0.01) {
      final double angle = -math.pi / 2 + math.pi * 2 * progress;
      final Offset centre = rect.center;
      final double r = rect.width / 2;
      final Offset head = Offset(
        centre.dx + r * math.cos(angle),
        centre.dy + r * math.sin(angle),
      );
      canvas.drawCircle(
        head,
        strokeWidth * 0.32,
        Paint()..color = SukoonGlassColors.gold,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.strokeWidth != strokeWidth;
}

/// One tappable action on a live-activity card (pause, stop, call…).
@immutable
class SukoonLiveAction {
  const SukoonLiveAction({
    required this.label,
    required this.icon,
    this.onPressed,
    this.primary = false,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  /// Filled sage ground (the main action).
  final bool primary;

  /// Muted clay ground (stop / decline), never bright red.
  final bool destructive;
}

/// The expanded lock-screen live-activity card: frosted dark glass,
/// leading tile, progress with elapsed/remaining, and action buttons.
///
/// Feed it any [SukoonLiveActivity] from the island queue — the same
/// model drives island, lock screen and StandBy, so they never drift.
class SukoonLockLiveActivityCard extends StatelessWidget {
  const SukoonLockLiveActivityCard({
    super.key,
    required this.activity,
    this.actions = const <SukoonLiveAction>[],
    this.now,
    this.onTap,
    this.dark = true,
  });

  final SukoonLiveActivity activity;
  final List<SukoonLiveAction> actions;

  /// Injectable clock for elapsed/remaining text (tests, previews).
  final DateTime? now;
  final VoidCallback? onTap;
  final bool dark;

  String _formatDuration(Duration d) {
    final int minutes = d.inMinutes;
    final int seconds = d.inSeconds % 60;
    if (minutes >= 60) {
      return '${d.inHours}:${(minutes % 60).toString().padLeft(2, '0')}'
          ':${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}'
        ':${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final DateTime clock = now ?? DateTime.now();
    final Color ink = sukoonGlassInk(dark);
    final Color muted = sukoonGlassMutedInk(dark);
    final Duration? elapsed = activity.elapsedAt(clock);
    final Duration? remaining = activity.remainingAt(clock);
    final bool hasEmoji = activity.emoji != null && activity.emoji!.isNotEmpty;

    return Semantics(
      button: onTap != null,
      label:
          'نشاط مباشر ${activity.kindLabel}: ${activity.title}'
          '${activity.subtitle == null ? '' : '، ${activity.subtitle}'}',
      child: SukoonGlassSurface(
        tokens: dark ? SukoonGlassTokens.midnight : SukoonGlassTokens.ivory,
        petal: true,
        seedDot: true,
        padding: const EdgeInsets.all(18),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: activity.accent ?? SukoonGlassColors.sage,
                    borderRadius: sukoonGlassPetalRadius(
                      17,
                      Directionality.of(context),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: hasEmoji
                      ? Text(
                          activity.emoji!,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            height: 1,
                          ),
                        )
                      : Icon(
                          activity.resolvedIcon,
                          color: Colors.white,
                          size: 24,
                        ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        activity.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                          color: ink,
                        ),
                      ),
                      if (activity.subtitle != null)
                        Text(
                          activity.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: muted,
                          ),
                        ),
                    ],
                  ),
                ),
                if (activity.priority == SukoonActivityPriority.critical ||
                    activity.priority == SukoonActivityPriority.high)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: activity.resolvedAccent.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      activity.priority.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: activity.resolvedAccent,
                      ),
                    ),
                  ),
                if (activity.valueText != null) ...<Widget>[
                  const SizedBox(width: 10),
                  Text(
                    activity.valueText!,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: activity.resolvedAccent,
                    ),
                  ),
                ],
              ],
            ),
            if (activity.progress != null) ...<Widget>[
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: SizedBox(
                  height: 6,
                  child: Stack(
                    children: <Widget>[
                      Container(color: ink.withValues(alpha: 0.15)),
                      FractionallySizedBox(
                        alignment: AlignmentDirectional.centerStart,
                        widthFactor: activity.progress!.clamp(0.0, 1.0),
                        child: Container(color: activity.resolvedAccent),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Row(
                children: <Widget>[
                  Text(
                    elapsed == null ? '' : _formatDuration(elapsed),
                    style: TextStyle(fontSize: 11.5, color: muted),
                  ),
                  const Spacer(),
                  Text(
                    remaining == null
                        ? '${(activity.progress!.clamp(0.0, 1.0) * 100).round()}٪'
                        : '-${_formatDuration(remaining)}',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ],
            if (actions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  for (int i = 0; i < actions.length; i++) ...<Widget>[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(child: _actionButton(context, actions[i], ink)),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    BuildContext context,
    SukoonLiveAction action,
    Color ink,
  ) {
    final Color background = action.destructive
        ? const Color(0xFF9A4A3C)
        : action.primary
        ? SukoonGlassColors.sage
        : ink.withValues(alpha: 0.12);
    final Color foreground = (action.primary || action.destructive)
        ? Colors.white
        : ink;
    return Semantics(
      button: true,
      enabled: action.onPressed != null,
      label: action.label,
      child: GestureDetector(
        onTap: action.onPressed,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: background,
            borderRadius: sukoonGlassPetalRadius(
              16,
              Directionality.of(context),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(action.icon, size: 19, color: foreground),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  action.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// StandBy face: the phone on its side, charging — a big calm clock,
/// the date, and optionally the top live activity beneath. Matte black,
/// ivory ink, one gold seed. Dim by design for a bedside table.
class SukoonStandByWidget extends StatelessWidget {
  const SukoonStandByWidget({
    super.key,
    required this.timeText,
    this.dateText,
    this.activity,
    this.accent = SukoonGlassColors.goldSoft,
    this.onTap,
  });

  /// «٠٩:٤١» — formatted by the app (locale, numerals).
  final String timeText;
  final String? dateText;

  /// The activity to keep an eye on (timer, delivery…) if any.
  final SukoonLiveActivity? activity;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final SukoonLiveActivity? a = activity;
    return Semantics(
      button: onTap != null,
      label:
          'وضع الاستعداد: الساعة $timeText'
          '${dateText == null ? '' : '، $dateText'}'
          '${a == null ? '' : '، ${a.kindLabel}: ${a.title}'}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
          decoration: BoxDecoration(
            color: SukoonGlassColors.island,
            borderRadius: sukoonGlassPetalRadius(
              36,
              Directionality.of(context),
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        SukoonGlassSeed(size: 8, color: accent),
                        if (dateText != null) ...<Widget>[
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(
                              dateText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: SukoonGlassColors.inkDark.withValues(
                                  alpha: 0.65,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        timeText,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 84,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                          color: SukoonGlassColors.inkDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (a != null) ...<Widget>[
                const SizedBox(width: 24),
                Container(
                  width: 1,
                  height: 110,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            a.resolvedIcon,
                            size: 18,
                            color: a.resolvedAccent,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              a.kindLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: a.resolvedAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        a.valueText ?? a.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                          color: SukoonGlassColors.inkDark,
                        ),
                      ),
                      if (a.subtitle != null)
                        Text(
                          a.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: SukoonGlassColors.inkDark.withValues(
                              alpha: 0.65,
                            ),
                          ),
                        ),
                      if (a.progress != null) ...<Widget>[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: SizedBox(
                            height: 5,
                            child: Stack(
                              children: <Widget>[
                                Container(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                                FractionallySizedBox(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: a.progress!.clamp(0.0, 1.0),
                                  child: Container(color: a.resolvedAccent),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One entry in the [SukoonWidgetGallery]: content plus chosen size.
@immutable
class SukoonWidgetGalleryEntry {
  const SukoonWidgetGalleryEntry({
    required this.data,
    this.size = SukoonHomeWidgetSize.small,
  });

  final SukoonHomeWidgetData data;
  final SukoonHomeWidgetSize size;
}

/// Widget picker gallery: a calm grid of home widgets with size labels,
/// like the system widget sheet. Medium/large entries span both columns.
class SukoonWidgetGallery extends StatelessWidget {
  const SukoonWidgetGallery({
    super.key,
    required this.entries,
    this.title = 'معرض الأدوات',
    this.dark = false,
    this.onSelect,
  });

  final List<SukoonWidgetGalleryEntry> entries;
  final String? title;
  final bool dark;
  final ValueChanged<SukoonWidgetGalleryEntry>? onSelect;

  @override
  Widget build(BuildContext context) {
    final Color ink = sukoonGlassInk(dark);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (title != null) ...<Widget>[
          Row(
            children: <Widget>[
              const SukoonGlassSeed(size: 7),
              const SizedBox(width: 8),
              Text(
                title!,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            const double gap = 14;
            final double columnWidth = (constraints.maxWidth - gap) / 2;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (final SukoonWidgetGalleryEntry entry in entries)
                  SizedBox(
                    width: entry.size == SukoonHomeWidgetSize.small
                        ? columnWidth
                        : constraints.maxWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AspectRatio(
                          aspectRatio:
                              entry.size.dimensions.width /
                              entry.size.dimensions.height,
                          child: SukoonHomeWidget(
                            data: entry.data,
                            size: entry.size,
                            dark: dark,
                            scaleToFit: true,
                            onTap: onSelect == null
                                ? null
                                : () => onSelect!(entry),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          '${entry.data.kindLabel} • ${entry.size.label}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sukoonGlassMutedInk(dark),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Dynamic Island expanded grid: every live activity as a dark glass
/// tile in a two-column grid — the long-press island view. The primary
/// (first) tile is marked with its accent hairline and the gold seed.
class SukoonIslandExpandedGrid extends StatelessWidget {
  const SukoonIslandExpandedGrid({
    super.key,
    required this.activities,
    this.columns = 2,
    this.onActivityTap,
    this.emptyText = 'لا أنشطة مباشرة الآن',
  });

  /// Priority-sorted activities (e.g. `controller.activities`).
  final List<SukoonLiveActivity> activities;
  final int columns;
  final ValueChanged<SukoonLiveActivity>? onActivityTap;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SukoonGlassColors.island,
        borderRadius: sukoonGlassPetalRadius(32, Directionality.of(context)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF101208).withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: activities.isEmpty
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SukoonGlassSeed(size: 7),
                const SizedBox(width: 10),
                Text(
                  emptyText,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: SukoonGlassColors.inkDark.withValues(alpha: 0.7),
                  ),
                ),
              ],
            )
          : LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                const double gap = 12;
                final int cols = math.max(1, columns);
                final double tileWidth =
                    (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: <Widget>[
                    for (int i = 0; i < activities.length; i++)
                      SizedBox(
                        width: tileWidth,
                        child: _tile(context, activities[i], isPrimary: i == 0),
                      ),
                  ],
                );
              },
            ),
    );
  }

  Widget _tile(
    BuildContext context,
    SukoonLiveActivity a, {
    required bool isPrimary,
  }) {
    final bool hasEmoji = a.emoji != null && a.emoji!.isNotEmpty;
    return Semantics(
      button: onActivityTap != null,
      selected: isPrimary,
      label:
          '${a.kindLabel}: ${a.title}'
          '${a.valueText == null ? '' : '، ${a.valueText}'}',
      child: GestureDetector(
        onTap: onActivityTap == null ? null : () => onActivityTap!(a),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: isPrimary ? 0.13 : 0.07),
            borderRadius: sukoonGlassPetalRadius(
              22,
              Directionality.of(context),
            ),
            border: isPrimary
                ? Border.all(
                    color: a.resolvedAccent.withValues(alpha: 0.55),
                    width: 1,
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: a.accent ?? SukoonGlassColors.sage,
                      borderRadius: sukoonGlassPetalRadius(
                        13,
                        Directionality.of(context),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: hasEmoji
                        ? Text(
                            a.emoji!,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1,
                            ),
                          )
                        : Icon(a.resolvedIcon, color: Colors.white, size: 19),
                  ),
                  const Spacer(),
                  if (isPrimary) const SukoonGlassSeed(size: 6),
                  if (a.valueText != null) ...<Widget>[
                    const SizedBox(width: 8),
                    Text(
                      a.valueText!,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: a.resolvedAccent,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 11),
              Text(
                a.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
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
                    fontSize: 12,
                    height: 1.35,
                    color: SukoonGlassColors.inkDark.withValues(alpha: 0.62),
                  ),
                ),
              if (a.progress != null) ...<Widget>[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    height: 5,
                    child: Stack(
                      children: <Widget>[
                        Container(color: Colors.white.withValues(alpha: 0.16)),
                        FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: a.progress!.clamp(0.0, 1.0),
                          child: Container(color: a.resolvedAccent),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
