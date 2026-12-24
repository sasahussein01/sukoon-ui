// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Kits v5: gamification (XP, levels, streaks, badges,
// achievements), habit tracking, a focus/Pomodoro timer, a kanban
// board, a sortable data table, signature + drawing pads, an audio
// waveform player, and offline/sync status.
//
// Same material as every Sukoon kit: calm ivory stone, sage-teal,
// golden seed highlights, petal corners, Arabic RTL first. Colors come
// from the active theme, Arabic strings are overridable defaults, and
// reduced-motion is honoured throughout. No network, no new deps.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_feedback.dart';
import '../feedback/sukoon_haptics.dart';
import '../island/sukoon_island.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Shared bits
// ---------------------------------------------------------------------------

/// Petal-corner card decoration in the Sukoon material.
BoxDecoration _petalCard(ColorScheme colors, {Color? fill}) {
  return BoxDecoration(
    color: fill ?? colors.surfaceContainerLow,
    borderRadius: SukoonRadius.petal,
    border: Border.all(color: colors.outlineVariant),
  );
}

/// Small round icon button used by the pads / player / timer.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.size = 44,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: filled ? colors.primary : colors.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: size * 0.5,
            color: filled
                ? colors.onPrimary
                : (onTap == null
                      ? colors.onSurfaceVariant.withValues(alpha: 0.4)
                      : colors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

/// Formats a duration as `mm:ss` (or `h:mm:ss` past an hour).
String sukoonFormatClock(Duration d) {
  final int total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final int h = total ~/ 3600;
  final int m = (total % 3600) ~/ 60;
  final int s = total % 60;
  final String ss = s.toString().padLeft(2, '0');
  if (h > 0) return '$h:${m.toString().padLeft(2, '0')}:$ss';
  return '${m.toString().padLeft(2, '0')}:$ss';
}

// ---------------------------------------------------------------------------
// Gamification
// ---------------------------------------------------------------------------

/// Animated XP progress bar with a level label and a golden seed dot
/// riding the fill edge.
///
/// ```dart
/// SukoonXpBar(level: 7, xp: 340, xpForNextLevel: 500)
/// ```
class SukoonXpBar extends StatelessWidget {
  const SukoonXpBar({
    super.key,
    required this.level,
    required this.xp,
    required this.xpForNextLevel,
    this.levelLabel = 'المستوى',
    this.xpLabel,
    this.height = 14,
  });

  /// Current level number.
  final int level;

  /// XP earned inside this level.
  final int xp;

  /// XP needed to reach the next level.
  final int xpForNextLevel;

  /// Word before the level number.
  final String levelLabel;

  /// Trailing caption; defaults to `xp / xpForNextLevel`.
  final String? xpLabel;

  /// Bar height.
  final double height;

  /// Fill fraction 0..1.
  double get fraction =>
      xpForNextLevel <= 0 ? 1 : (xp / xpForNextLevel).clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool reduce = context.reduceMotion;
    return Semantics(
      label: '$levelLabel $level',
      value: '${(fraction * 100).round()}%',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.workspace_premium_rounded,
                size: 18,
                color: colors.tertiary,
              ),
              const SizedBox(width: 6),
              Text(
                '$levelLabel $level',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                xpLabel ?? '$xp / $xpForNextLevel',
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double w = constraints.maxWidth;
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: fraction),
                    duration: reduce ? Duration.zero : SukoonMotion.settle,
                    curve: SukoonMotion.bloomCurve,
                    builder: (BuildContext context, double value, _) {
                      final double fillW = (w * value).clamp(0, w);
                      return Stack(
                        clipBehavior: Clip.none,
                        children: <Widget>[
                          Container(
                            width: fillW,
                            height: height,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: <Color>[
                                  colors.primary,
                                  colors.tertiary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(height),
                            ),
                          ),
                          if (fillW > 4)
                            PositionedDirectional(
                              start: fillW - height * 0.32,
                              top: height * 0.18,
                              child: Container(
                                width: height * 0.64,
                                height: height * 0.64,
                                decoration: BoxDecoration(
                                  color: colors.tertiaryContainer,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.tertiary,
                                    width: 1.6,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Circular level ring: progress arc around the level number, with the
/// golden seed dot at the arc tip.
class SukoonLevelRing extends StatelessWidget {
  const SukoonLevelRing({
    super.key,
    required this.level,
    required this.fraction,
    this.size = 96,
    this.strokeWidth = 9,
    this.levelLabel = 'المستوى',
  });

  /// Level number shown in the centre.
  final int level;

  /// Progress to the next level, 0..1.
  final double fraction;

  /// Ring diameter.
  final double size;

  /// Arc thickness.
  final double strokeWidth;

  /// Caption under the number.
  final String levelLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool reduce = context.reduceMotion;
    return Semantics(
      label: '$levelLabel $level',
      value: '${(fraction.clamp(0, 1) * 100).round()}%',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: fraction.clamp(0, 1)),
          duration: reduce ? Duration.zero : SukoonMotion.settle,
          curve: SukoonMotion.bloomCurve,
          builder: (BuildContext context, double value, _) {
            return CustomPaint(
              painter: _LevelRingPainter(
                fraction: value,
                strokeWidth: strokeWidth,
                track: colors.surfaceContainerHighest,
                arc: colors.primary,
                seed: colors.tertiary,
                seedFill: colors.tertiaryContainer,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '$level',
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      levelLabel,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LevelRingPainter extends CustomPainter {
  const _LevelRingPainter({
    required this.fraction,
    required this.strokeWidth,
    required this.track,
    required this.arc,
    required this.seed,
    required this.seedFill,
  });

  final double fraction;
  final double strokeWidth;
  final Color track;
  final Color arc;
  final Color seed;
  final Color seedFill;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    final Paint trackPaint = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);
    if (fraction > 0) {
      final Paint arcPaint = Paint()
        ..color = arc
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * fraction,
        false,
        arcPaint,
      );
      final double tip = -math.pi / 2 + 2 * math.pi * fraction;
      final Offset tipPoint =
          center + Offset(math.cos(tip), math.sin(tip)) * radius;
      canvas.drawCircle(
        tipPoint,
        strokeWidth * 0.42,
        Paint()..color = seedFill,
      );
      canvas.drawCircle(
        tipPoint,
        strokeWidth * 0.42,
        Paint()
          ..color = seed
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
  }

  @override
  bool shouldRepaint(_LevelRingPainter old) =>
      old.fraction != fraction ||
      old.track != track ||
      old.arc != arc ||
      old.seed != seed;
}

/// Streak flame: a gently pulsing flame with the day count. Goes quiet
/// (muted, no pulse) at zero or under reduced motion.
class SukoonStreakFlame extends StatefulWidget {
  const SukoonStreakFlame({
    super.key,
    required this.count,
    this.label = 'يوم متتالٍ',
    this.onTap,
  });

  /// Current streak length in days.
  final int count;

  /// Caption next to the count.
  final String label;

  /// Tap handler.
  final VoidCallback? onTap;

  @override
  State<SukoonStreakFlame> createState() => _SukoonStreakFlameState();
}

class _SukoonStreakFlameState extends State<SukoonStreakFlame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(SukoonStreakFlame old) {
    super.didUpdateWidget(old);
    _syncPulse();
  }

  void _syncPulse() {
    final bool shouldPulse = widget.count > 0 && !context.reduceMotion;
    if (shouldPulse && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!shouldPulse && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool active = widget.count > 0;
    final Color flame = active
        ? const Color(0xFFE07B39)
        : colors.onSurfaceVariant.withValues(alpha: 0.45);
    return Semantics(
      button: widget.onTap != null,
      label: '${widget.count} ${widget.label}',
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? colors.tertiaryContainer.withValues(alpha: 0.55)
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedBuilder(
                animation: _pulse,
                builder: (BuildContext context, Widget? child) {
                  final double scale =
                      1 + 0.14 * Curves.easeInOut.transform(_pulse.value);
                  return Transform.scale(scale: scale, child: child);
                },
                child: Icon(
                  Icons.local_fire_department_rounded,
                  size: 22,
                  color: flame,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.count}',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: active ? colors.onTertiaryContainer : null,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                widget.label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One achievement/badge. Locked badges render muted with a lock.
class SukoonAchievement {
  const SukoonAchievement({
    required this.id,
    required this.title,
    this.description,
    this.icon = Icons.emoji_events_rounded,
    this.unlocked = false,
    this.progress,
  });

  /// Stable id.
  final String id;

  /// Badge title.
  final String title;

  /// How it is earned.
  final String? description;

  /// Badge icon.
  final IconData icon;

  /// Whether it has been earned.
  final bool unlocked;

  /// Optional 0..1 progress toward unlocking.
  final double? progress;
}

/// Pill chip for a single badge (unlocked = gold seed, locked = muted).
class SukoonBadgeChip extends StatelessWidget {
  const SukoonBadgeChip({super.key, required this.achievement, this.onTap});

  /// The badge to show.
  final SukoonAchievement achievement;

  /// Tap handler.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool unlocked = achievement.unlocked;
    return Semantics(
      button: onTap != null,
      label: achievement.title,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: unlocked
                ? colors.tertiaryContainer
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(
              color: unlocked ? colors.tertiary : colors.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                unlocked ? achievement.icon : Icons.lock_rounded,
                size: 18,
                color: unlocked
                    ? colors.onTertiaryContainer
                    : colors.onSurfaceVariant.withValues(alpha: 0.6),
              ),
              const SizedBox(width: 6),
              Text(
                achievement.title,
                style: context.textTheme.labelLarge?.copyWith(
                  color: unlocked
                      ? colors.onTertiaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Achievements list (unlocked first, then locked with progress), as a
/// plain widget or via [SukoonAchievementsSheet.show] as a bottom sheet.
class SukoonAchievementsSheet extends StatelessWidget {
  const SukoonAchievementsSheet({
    super.key,
    required this.achievements,
    this.title = 'الإنجازات',
    this.lockedLabel = 'لم تُفتح بعد',
    this.onTap,
  });

  /// All badges, any order — unlocked sort first.
  final List<SukoonAchievement> achievements;

  /// Sheet title.
  final String title;

  /// Caption for locked badges without progress.
  final String lockedLabel;

  /// Called when a badge row is tapped.
  final ValueChanged<SukoonAchievement>? onTap;

  /// Present as a Sukoon bottom sheet.
  static Future<void> show(
    BuildContext context, {
    required List<SukoonAchievement> achievements,
    String title = 'الإنجازات',
    ValueChanged<SukoonAchievement>? onTap,
  }) {
    SukoonHaptics.play(SukoonHapticPattern.seedBloom);
    return SukoonSheets.show<void>(
      context,
      builder: (BuildContext context) => SukoonAchievementsSheet(
        achievements: achievements,
        title: title,
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<SukoonAchievement> sorted =
        List<SukoonAchievement>.of(achievements)..sort(
          (SukoonAchievement a, SukoonAchievement b) =>
              (b.unlocked ? 1 : 0) - (a.unlocked ? 1 : 0),
        );
    final int unlockedCount = sorted
        .where((SukoonAchievement a) => a.unlocked)
        .length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.emoji_events_rounded, color: colors.tertiary),
            const SizedBox(width: SukoonSpacing.xs),
            Text(
              title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              '$unlockedCount / ${sorted.length}',
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: sorted.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: SukoonSpacing.xs),
            itemBuilder: (BuildContext context, int i) {
              final SukoonAchievement a = sorted[i];
              return GestureDetector(
                onTap: onTap == null ? null : () => onTap!(a),
                child: Container(
                  padding: const EdgeInsets.all(SukoonSpacing.sm),
                  decoration: _petalCard(
                    colors,
                    fill: a.unlocked
                        ? colors.tertiaryContainer.withValues(alpha: 0.5)
                        : null,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: a.unlocked
                              ? colors.tertiaryContainer
                              : colors.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          a.unlocked ? a.icon : Icons.lock_rounded,
                          color: a.unlocked
                              ? colors.onTertiaryContainer
                              : colors.onSurfaceVariant.withValues(alpha: 0.55),
                        ),
                      ),
                      const SizedBox(width: SukoonSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              a.title,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: a.unlocked
                                    ? null
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                            if (a.description != null)
                              Text(
                                a.description!,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            if (!a.unlocked && a.progress != null) ...<Widget>[
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(99),
                                child: _MiniProgress(
                                  value: a.progress!.clamp(0, 1),
                                  color: colors.tertiary,
                                  track: colors.surfaceContainerHighest,
                                ),
                              ),
                            ] else if (!a.unlocked)
                              Text(
                                lockedLabel,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant.withValues(
                                    alpha: 0.7,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (a.unlocked)
                        Icon(Icons.check_circle_rounded, color: colors.primary),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Tiny progress bar for locked-achievement progress.
class _MiniProgress extends StatelessWidget {
  const _MiniProgress({
    required this.value,
    required this.color,
    required this.track,
  });

  /// Bar height.
  static const double height = 6;

  /// Fill 0..1.
  final double value;

  /// Fill color.
  final Color color;

  /// Track color.
  final Color track;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Stack(
          children: <Widget>[
            Container(height: height, color: track),
            Container(
              height: height,
              width: constraints.maxWidth * value,
              color: color,
            ),
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Habit tracker
// ---------------------------------------------------------------------------

/// One habit: a name, an icon, and the set of completed days
/// (date-only [DateTime]s). Immutable — toggling returns a copy.
class SukoonHabit {
  const SukoonHabit({
    required this.id,
    required this.title,
    this.icon = Icons.spa_rounded,
    this.doneDays = const <DateTime>{},
    this.color,
  });

  /// Stable id.
  final String id;

  /// Habit name, e.g. `قراءة`.
  final String title;

  /// Habit icon.
  final IconData icon;

  /// Completed days (time-of-day ignored).
  final Set<DateTime> doneDays;

  /// Accent override; theme primary by default.
  final Color? color;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Whether [day] is marked done.
  bool isDoneOn(DateTime day) =>
      doneDays.any((DateTime d) => _day(d) == _day(day));

  /// Copy with [day] toggled.
  SukoonHabit toggled(DateTime day) {
    final Set<DateTime> next = doneDays.map(_day).toSet();
    final DateTime d = _day(day);
    if (!next.remove(d)) next.add(d);
    return SukoonHabit(
      id: id,
      title: title,
      icon: icon,
      doneDays: next,
      color: color,
    );
  }

  /// Consecutive done days ending today (or yesterday, so an
  /// not-yet-done today does not break the streak visually).
  int streak({DateTime? today}) {
    final Set<DateTime> days = doneDays.map(_day).toSet();
    DateTime cursor = _day(today ?? DateTime.now());
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }
    int count = 0;
    while (days.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

/// Weekly habit tracker: one petal row per habit with seven day dots
/// (tap to toggle), plus the computed streak flame.
///
/// The widget is controlled: it renders [habits] and reports taps via
/// [onToggle]; keep the state in your app (or use [SukoonHabit.toggled]).
class SukoonHabitTracker extends StatelessWidget {
  const SukoonHabitTracker({
    super.key,
    required this.habits,
    required this.onToggle,
    this.weekStart,
    this.dayLabels = const <String>[
      'السبت',
      'الأحد',
      'الاثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
    ],
    this.today,
  });

  /// Habits to render.
  final List<SukoonHabit> habits;

  /// Called with the habit and the tapped day.
  final void Function(SukoonHabit habit, DateTime day) onToggle;

  /// First day of the shown week; defaults to the Saturday of the
  /// current week (Arabic week start).
  final DateTime? weekStart;

  /// Seven short day names, aligned with the week start.
  final List<String> dayLabels;

  /// Override "today" (tests, previews).
  final DateTime? today;

  DateTime get _start {
    if (weekStart != null) {
      return DateTime(weekStart!.year, weekStart!.month, weekStart!.day);
    }
    final DateTime now = today ?? DateTime.now();
    final DateTime day = DateTime(now.year, now.month, now.day);
    // DateTime.saturday == 6; walk back to Saturday.
    final int back = (day.weekday - DateTime.saturday) % 7;
    return day.subtract(Duration(days: back));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime start = _start;
    final DateTime todayDay = today == null
        ? DateTime.now()
        : DateTime(today!.year, today!.month, today!.day);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final SukoonHabit habit in habits) ...<Widget>[
          Container(
            padding: const EdgeInsets.all(SukoonSpacing.md),
            decoration: _petalCard(colors),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: (habit.color ?? colors.primary).withValues(
                          alpha: 0.14,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        habit.icon,
                        size: 20,
                        color: habit.color ?? colors.primary,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    Expanded(
                      child: Text(
                        habit.title,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SukoonStreakFlame(count: habit.streak(today: todayDay)),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    for (int i = 0; i < 7; i++)
                      _HabitDayDot(
                        label: dayLabels[i % dayLabels.length],
                        done: habit.isDoneOn(start.add(Duration(days: i))),
                        isToday:
                            start.add(Duration(days: i)) ==
                            DateTime(
                              todayDay.year,
                              todayDay.month,
                              todayDay.day,
                            ),
                        color: habit.color ?? colors.primary,
                        onTap: () {
                          SukoonHaptics.play(SukoonHapticPattern.tick);
                          onToggle(habit, start.add(Duration(days: i)));
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
        ],
      ],
    );
  }
}

class _HabitDayDot extends StatelessWidget {
  const _HabitDayDot({
    required this.label,
    required this.done,
    required this.isToday,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool done;
  final bool isToday;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      value: done ? 'تم' : 'لم يتم',
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: context.reduceMotion
                  ? Duration.zero
                  : SukoonMotion.quick,
              curve: SukoonMotion.bloomCurve,
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: done ? color : colors.surfaceContainerHighest,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isToday ? colors.tertiary : colors.outlineVariant,
                  width: isToday ? 2 : 1,
                ),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 19, color: colors.onPrimary)
                  : null,
            ),
            const SizedBox(height: 4),
            Text(
              label.length > 4 ? label.substring(0, 4) : label,
              style: context.textTheme.labelSmall?.copyWith(
                color: isToday ? colors.tertiary : colors.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Focus / Pomodoro
// ---------------------------------------------------------------------------

/// Pomodoro phase.
enum SukoonPomodoroPhase {
  /// Deep-work block.
  focus,

  /// Short rest between focus blocks.
  shortBreak,

  /// Long rest after a full cycle.
  longBreak,
}

/// Pure, testable Pomodoro logic. Time only moves when you call
/// [advance] with an elapsed [Duration] — the widget feeds it from a
/// timer, tests feed it directly. No clocks, no timers in here.
class SukoonPomodoroController extends ChangeNotifier {
  SukoonPomodoroController({
    this.focusDuration = const Duration(minutes: 25),
    this.shortBreakDuration = const Duration(minutes: 5),
    this.longBreakDuration = const Duration(minutes: 15),
    this.cyclesBeforeLongBreak = 4,
    this.onPhaseComplete,
  }) : _remaining = focusDuration;

  /// Length of a focus block.
  final Duration focusDuration;

  /// Length of a short break.
  final Duration shortBreakDuration;

  /// Length of a long break.
  final Duration longBreakDuration;

  /// Focus blocks per cycle before the long break.
  final int cyclesBeforeLongBreak;

  /// Called with the phase that just finished.
  final ValueChanged<SukoonPomodoroPhase>? onPhaseComplete;

  SukoonPomodoroPhase _phase = SukoonPomodoroPhase.focus;
  Duration _remaining;
  bool _running = false;
  int _completedFocus = 0;

  /// Current phase.
  SukoonPomodoroPhase get phase => _phase;

  /// Time left in the current phase.
  Duration get remaining => _remaining;

  /// Whether the clock is running.
  bool get isRunning => _running;

  /// Focus blocks completed in total.
  int get completedFocusSessions => _completedFocus;

  /// Focus blocks completed in the current cycle (0..cycles-1 shown
  /// as dots; equals [cyclesBeforeLongBreak] during the long break).
  int get cycleProgress =>
      _completedFocus % cyclesBeforeLongBreak == 0 &&
          _completedFocus > 0 &&
          _phase == SukoonPomodoroPhase.longBreak
      ? cyclesBeforeLongBreak
      : _completedFocus % cyclesBeforeLongBreak;

  /// Full length of the current phase.
  Duration get phaseDuration => switch (_phase) {
    SukoonPomodoroPhase.focus => focusDuration,
    SukoonPomodoroPhase.shortBreak => shortBreakDuration,
    SukoonPomodoroPhase.longBreak => longBreakDuration,
  };

  /// Elapsed fraction of the current phase, 0..1.
  double get fraction {
    final int total = phaseDuration.inMicroseconds;
    if (total <= 0) return 1;
    return (1 - _remaining.inMicroseconds / total).clamp(0, 1).toDouble();
  }

  /// Start or resume.
  void start() {
    if (_running) return;
    _running = true;
    notifyListeners();
  }

  /// Pause in place.
  void pause() {
    if (!_running) return;
    _running = false;
    notifyListeners();
  }

  /// Toggle running.
  void toggle() => _running ? pause() : start();

  /// Back to a fresh focus block; completed sessions reset too.
  void reset() {
    _phase = SukoonPomodoroPhase.focus;
    _remaining = focusDuration;
    _running = false;
    _completedFocus = 0;
    notifyListeners();
  }

  /// Skip to the next phase immediately (counts focus as completed).
  void skip() {
    _completePhase();
    notifyListeners();
  }

  /// Move time forward by [elapsed]. No-op while paused. Overshoot
  /// carries into the next phase, so one big step can cross several
  /// phases (each firing [onPhaseComplete]).
  void advance(Duration elapsed) {
    if (!_running || elapsed <= Duration.zero) return;
    Duration left = elapsed;
    while (left >= _remaining) {
      left -= _remaining;
      _completePhase();
      if (left == Duration.zero) break;
    }
    if (left > Duration.zero && left < _remaining) {
      _remaining -= left;
    }
    notifyListeners();
  }

  void _completePhase() {
    final SukoonPomodoroPhase finished = _phase;
    if (finished == SukoonPomodoroPhase.focus) {
      _completedFocus++;
      _phase = _completedFocus % cyclesBeforeLongBreak == 0
          ? SukoonPomodoroPhase.longBreak
          : SukoonPomodoroPhase.shortBreak;
    } else {
      _phase = SukoonPomodoroPhase.focus;
    }
    _remaining = phaseDuration;
    onPhaseComplete?.call(finished);
  }
}

/// Focus timer: ring countdown, phase label, cycle dots and
/// start/pause/reset controls. Owns a [SukoonPomodoroController] unless
/// you pass one (then you own its disposal).
///
/// [onLiveActivity] is called on every state change with the phase and
/// remaining time — wire it to `SukoonIsland.liveActivity` (or
/// [sukoonShowSyncIsland]-style presets) if you want the island to
/// mirror the timer; the widget itself assumes no host.
class SukoonFocusTimer extends StatefulWidget {
  const SukoonFocusTimer({
    super.key,
    this.controller,
    this.focusDuration = const Duration(minutes: 25),
    this.shortBreakDuration = const Duration(minutes: 5),
    this.longBreakDuration = const Duration(minutes: 15),
    this.onPhaseComplete,
    this.onLiveActivity,
    this.focusLabel = 'تركيز',
    this.shortBreakLabel = 'استراحة قصيرة',
    this.longBreakLabel = 'استراحة طويلة',
    this.startLabel = 'ابدأ',
    this.pauseLabel = 'إيقاف مؤقت',
    this.resetLabel = 'إعادة',
    this.size = 220,
  });

  /// External controller (optional).
  final SukoonPomodoroController? controller;

  /// Focus block length (ignored when [controller] is given).
  final Duration focusDuration;

  /// Short break length (ignored when [controller] is given).
  final Duration shortBreakDuration;

  /// Long break length (ignored when [controller] is given).
  final Duration longBreakDuration;

  /// Called when a phase finishes.
  final ValueChanged<SukoonPomodoroPhase>? onPhaseComplete;

  /// Island/live-activity hook: phase + remaining + running.
  final void Function(
    SukoonPomodoroPhase phase,
    Duration remaining,
    bool running,
  )?
  onLiveActivity;

  /// Phase captions.
  final String focusLabel;

  /// Short-break caption.
  final String shortBreakLabel;

  /// Long-break caption.
  final String longBreakLabel;

  /// Control captions (semantics).
  final String startLabel;

  /// Pause caption.
  final String pauseLabel;

  /// Reset caption.
  final String resetLabel;

  /// Ring diameter.
  final double size;

  @override
  State<SukoonFocusTimer> createState() => _SukoonFocusTimerState();
}

class _SukoonFocusTimerState extends State<SukoonFocusTimer> {
  late final SukoonPomodoroController _controller;
  late final bool _ownsController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        SukoonPomodoroController(
          focusDuration: widget.focusDuration,
          shortBreakDuration: widget.shortBreakDuration,
          longBreakDuration: widget.longBreakDuration,
        );
    _controller.addListener(_onTick);
  }

  SukoonPomodoroPhase? _lastPhase;

  void _onTick() {
    if (_lastPhase != null && _lastPhase != _controller.phase) {
      SukoonHaptics.play(SukoonHapticPattern.seedBloom);
      widget.onPhaseComplete?.call(_lastPhase!);
    }
    _lastPhase = _controller.phase;
    widget.onLiveActivity?.call(
      _controller.phase,
      _controller.remaining,
      _controller.isRunning,
    );
    if (mounted) setState(() {});
  }

  void _syncTimer() {
    if (_controller.isRunning && _timer == null) {
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        _controller.advance(const Duration(milliseconds: 250));
      });
    } else if (!_controller.isRunning) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.removeListener(_onTick);
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  String get _phaseLabel => switch (_controller.phase) {
    SukoonPomodoroPhase.focus => widget.focusLabel,
    SukoonPomodoroPhase.shortBreak => widget.shortBreakLabel,
    SukoonPomodoroPhase.longBreak => widget.longBreakLabel,
  };

  @override
  Widget build(BuildContext context) {
    _syncTimer();
    final ColorScheme colors = context.colors;
    final bool isFocus = _controller.phase == SukoonPomodoroPhase.focus;
    final Color arc = isFocus ? colors.primary : colors.tertiary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _LevelRingPainter(
              fraction: _controller.fraction,
              strokeWidth: 12,
              track: colors.surfaceContainerHighest,
              arc: arc,
              seed: colors.tertiary,
              seedFill: colors.tertiaryContainer,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    isFocus
                        ? Icons.center_focus_strong_rounded
                        : Icons.spa_rounded,
                    color: arc,
                    size: 26,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sukoonFormatClock(_controller.remaining),
                    style: context.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    _phaseLabel,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.md),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < _controller.cyclesBeforeLongBreak; i++)
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _controller.cycleProgress
                      ? colors.tertiary
                      : colors.surfaceContainerHighest,
                  border: Border.all(color: colors.outlineVariant),
                ),
              ),
          ],
        ),
        const SizedBox(height: SukoonSpacing.md),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _RoundButton(
              icon: Icons.replay_rounded,
              label: widget.resetLabel,
              onTap: _controller.reset,
            ),
            const SizedBox(width: SukoonSpacing.md),
            _RoundButton(
              icon: _controller.isRunning
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
              label: _controller.isRunning
                  ? widget.pauseLabel
                  : widget.startLabel,
              filled: true,
              size: 64,
              onTap: _controller.toggle,
            ),
            const SizedBox(width: SukoonSpacing.md),
            _RoundButton(
              icon: Icons.skip_next_rounded,
              label: 'تخطي',
              onTap: _controller.skip,
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Kanban
// ---------------------------------------------------------------------------

/// One kanban card.
class SukoonKanbanCard {
  const SukoonKanbanCard({
    required this.id,
    required this.title,
    this.subtitle,
    this.tagLabel,
    this.tagColor,
  });

  /// Stable id (used as drag payload identity).
  final String id;

  /// Card title.
  final String title;

  /// Optional second line.
  final String? subtitle;

  /// Optional tag chip text.
  final String? tagLabel;

  /// Tag color override.
  final Color? tagColor;
}

/// One kanban column with its cards.
class SukoonKanbanColumn {
  const SukoonKanbanColumn({
    required this.id,
    required this.title,
    this.cards = const <SukoonKanbanCard>[],
    this.accent,
  });

  /// Stable id.
  final String id;

  /// Column title, e.g. `قيد التنفيذ`.
  final String title;

  /// Cards in order.
  final List<SukoonKanbanCard> cards;

  /// Header dot color override.
  final Color? accent;
}

/// Kanban board: horizontally scrolling petal columns; cards drag
/// between columns (long-press or immediate drag via [dragDelay]).
///
/// Controlled widget — on drop it calls [onMove] with the card, source
/// and target column ids and the insertion index; your state applies
/// the move and rebuilds with new [columns].
class SukoonKanbanBoard extends StatelessWidget {
  const SukoonKanbanBoard({
    super.key,
    required this.columns,
    required this.onMove,
    this.onCardTap,
    this.columnWidth = 264,
    this.height = 420,
    this.emptyLabel = 'لا بطاقات هنا — اسحب بطاقة إلى هنا',
  });

  /// Columns in display order (start → end, so RTL reads right→left).
  final List<SukoonKanbanColumn> columns;

  /// (card, fromColumnId, toColumnId, insertIndex).
  final void Function(
    SukoonKanbanCard card,
    String fromColumnId,
    String toColumnId,
    int insertIndex,
  )
  onMove;

  /// Card tap handler.
  final ValueChanged<SukoonKanbanCard>? onCardTap;

  /// Width of each column.
  final double columnWidth;

  /// Board height.
  final double height;

  /// Hint shown in an empty column.
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.xs),
        itemCount: columns.length,
        separatorBuilder: (_, _) => const SizedBox(width: SukoonSpacing.sm),
        itemBuilder: (BuildContext context, int i) => _KanbanColumnView(
          column: columns[i],
          width: columnWidth,
          emptyLabel: emptyLabel,
          onMove: onMove,
          onCardTap: onCardTap,
        ),
      ),
    );
  }
}

class _KanbanDrag {
  const _KanbanDrag(this.card, this.fromColumnId);
  final SukoonKanbanCard card;
  final String fromColumnId;
}

class _KanbanColumnView extends StatelessWidget {
  const _KanbanColumnView({
    required this.column,
    required this.width,
    required this.emptyLabel,
    required this.onMove,
    required this.onCardTap,
  });

  final SukoonKanbanColumn column;
  final double width;
  final String emptyLabel;
  final void Function(SukoonKanbanCard, String, String, int) onMove;
  final ValueChanged<SukoonKanbanCard>? onCardTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Container(
      width: width,
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: SukoonRadius.petal,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: column.accent ?? colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  column.title,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Text(
                  '${column.cards.length}',
                  style: context.textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Expanded(
            child: ListView(
              children: <Widget>[
                for (int i = 0; i < column.cards.length; i++) ...<Widget>[
                  _KanbanDropSlot(
                    onAccept: (_KanbanDrag drag) =>
                        onMove(drag.card, drag.fromColumnId, column.id, i),
                  ),
                  _KanbanCardView(
                    card: column.cards[i],
                    fromColumnId: column.id,
                    width: width - SukoonSpacing.sm * 2,
                    onTap: onCardTap,
                  ),
                ],
                _KanbanDropSlot(
                  expanded: column.cards.isEmpty,
                  emptyLabel: column.cards.isEmpty ? emptyLabel : null,
                  onAccept: (_KanbanDrag drag) => onMove(
                    drag.card,
                    drag.fromColumnId,
                    column.id,
                    column.cards.length,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin drop target between cards; grows with a seed line while a card
/// hovers it.
class _KanbanDropSlot extends StatelessWidget {
  const _KanbanDropSlot({
    required this.onAccept,
    this.expanded = false,
    this.emptyLabel,
  });

  final ValueChanged<_KanbanDrag> onAccept;
  final bool expanded;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return DragTarget<_KanbanDrag>(
      onAcceptWithDetails: (DragTargetDetails<_KanbanDrag> details) {
        SukoonHaptics.play(SukoonHapticPattern.islandPop);
        onAccept(details.data);
      },
      builder:
          (
            BuildContext context,
            List<_KanbanDrag?> candidates,
            List<dynamic> rejected,
          ) {
            final bool hovering = candidates.isNotEmpty;
            return AnimatedContainer(
              duration: context.reduceMotion
                  ? Duration.zero
                  : SukoonMotion.quick,
              height: expanded ? 120 : (hovering ? 44 : 10),
              margin: const EdgeInsets.symmetric(vertical: 1),
              decoration: BoxDecoration(
                color: hovering
                    ? colors.primaryContainer.withValues(alpha: 0.6)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(SukoonRadius.sm),
                border: hovering || expanded
                    ? Border.all(
                        color: hovering
                            ? colors.primary
                            : colors.outlineVariant,
                      )
                    : null,
              ),
              child: emptyLabel == null
                  ? null
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.all(SukoonSpacing.sm),
                        child: Text(
                          emptyLabel!,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
            );
          },
    );
  }
}

class _KanbanCardView extends StatelessWidget {
  const _KanbanCardView({
    required this.card,
    required this.fromColumnId,
    required this.width,
    required this.onTap,
  });

  final SukoonKanbanCard card;
  final String fromColumnId;
  final double width;
  final ValueChanged<SukoonKanbanCard>? onTap;

  Widget _body(BuildContext context, {bool dragging = false}) {
    final ColorScheme colors = context.colors;
    return Container(
      width: width,
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: SukoonRadius.petalSmall,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: dragging
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (card.tagLabel != null) ...<Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: (card.tagColor ?? colors.tertiaryContainer).withValues(
                  alpha: 0.75,
                ),
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Text(
                card.tagLabel!,
                style: context.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(
            card.title,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (card.subtitle != null)
            Text(
              card.subtitle!,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<_KanbanDrag>(
      data: _KanbanDrag(card, fromColumnId),
      feedback: _DragFeedback(child: _body(context, dragging: true)),
      childWhenDragging: Opacity(opacity: 0.35, child: _body(context)),
      child: GestureDetector(
        onTap: onTap == null ? null : () => onTap!(card),
        child: _body(context),
      ),
    );
  }
}

/// Text-style ancestor for drag feedback (it renders in the overlay).
class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.child});

  /// Dragged card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: Directionality.of(context),
      child: DefaultTextStyle(
        style: context.textTheme.bodyMedium ?? const TextStyle(),
        child: child,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sortable table
// ---------------------------------------------------------------------------

/// One column of a [SukoonSortableTable].
class SukoonTableColumn {
  const SukoonTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
    this.sortable = true,
  });

  /// Header label.
  final String label;

  /// Right-align (end-align) numbers and sort numerically.
  final bool numeric;

  /// Relative width.
  final int flex;

  /// Whether tapping the header sorts by this column.
  final bool sortable;
}

/// Sortable data table in the Sukoon material: sticky petal header,
/// zebra rows, tap a header to sort ascending, tap again for
/// descending. Cell values are strings; numeric columns parse them.
///
/// (Named `SukoonSortableTable` to avoid clashing with material's
/// `DataTable`.)
class SukoonSortableTable extends StatefulWidget {
  const SukoonSortableTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.initialSortColumn,
    this.initialAscending = true,
    this.maxHeight = 420,
    this.ascendingLabel = 'تصاعدي',
    this.descendingLabel = 'تنازلي',
  });

  /// Column definitions.
  final List<SukoonTableColumn> columns;

  /// Rows of cell strings, same length as [columns].
  final List<List<String>> rows;

  /// Called with the *original* row index when a row is tapped.
  final ValueChanged<int>? onRowTap;

  /// Column sorted on first build.
  final int? initialSortColumn;

  /// Initial sort direction.
  final bool initialAscending;

  /// Scrollable body height cap (header stays sticky).
  final double maxHeight;

  /// Semantics words for sort direction.
  final String ascendingLabel;

  /// Descending semantics word.
  final String descendingLabel;

  @override
  State<SukoonSortableTable> createState() => _SukoonSortableTableState();
}

class _SukoonSortableTableState extends State<SukoonSortableTable> {
  int? _sortColumn;
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    _sortColumn = widget.initialSortColumn;
    _ascending = widget.initialAscending;
  }

  List<int> get _order {
    final List<int> order = List<int>.generate(
      widget.rows.length,
      (int i) => i,
    );
    final int? col = _sortColumn;
    if (col == null || col >= widget.columns.length) return order;
    final bool numeric = widget.columns[col].numeric;
    order.sort((int a, int b) {
      final String av = col < widget.rows[a].length ? widget.rows[a][col] : '';
      final String bv = col < widget.rows[b].length ? widget.rows[b][col] : '';
      int cmp;
      if (numeric) {
        final double an =
            double.tryParse(av.replaceAll(RegExp(r'[^0-9.\-]'), '')) ?? 0;
        final double bn =
            double.tryParse(bv.replaceAll(RegExp(r'[^0-9.\-]'), '')) ?? 0;
        cmp = an.compareTo(bn);
      } else {
        cmp = av.compareTo(bv);
      }
      return _ascending ? cmp : -cmp;
    });
    return order;
  }

  void _tapHeader(int col) {
    if (!widget.columns[col].sortable) return;
    SukoonHaptics.play(SukoonHapticPattern.tick);
    setState(() {
      if (_sortColumn == col) {
        _ascending = !_ascending;
      } else {
        _sortColumn = col;
        _ascending = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<int> order = _order;
    return Container(
      decoration: _petalCard(colors),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Sticky header.
          Container(
            color: colors.primaryContainer.withValues(alpha: 0.55),
            padding: const EdgeInsets.symmetric(
              horizontal: SukoonSpacing.md,
              vertical: SukoonSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                for (int c = 0; c < widget.columns.length; c++)
                  Expanded(
                    flex: widget.columns[c].flex,
                    child: Semantics(
                      button: widget.columns[c].sortable,
                      label: widget.columns[c].label,
                      value: _sortColumn == c
                          ? (_ascending
                                ? widget.ascendingLabel
                                : widget.descendingLabel)
                          : null,
                      child: GestureDetector(
                        onTap: () => _tapHeader(c),
                        child: Row(
                          mainAxisAlignment: widget.columns[c].numeric
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                widget.columns[c].label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ),
                            if (widget.columns[c].sortable)
                              Icon(
                                _sortColumn == c
                                    ? (_ascending
                                          ? Icons.arrow_upward_rounded
                                          : Icons.arrow_downward_rounded)
                                    : Icons.unfold_more_rounded,
                                size: 15,
                                color: _sortColumn == c
                                    ? colors.tertiary
                                    : colors.onPrimaryContainer.withValues(
                                        alpha: 0.45,
                                      ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: widget.maxHeight),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: order.length,
              itemBuilder: (BuildContext context, int i) {
                final int rowIndex = order[i];
                final List<String> row = widget.rows[rowIndex];
                return GestureDetector(
                  onTap: widget.onRowTap == null
                      ? null
                      : () => widget.onRowTap!(rowIndex),
                  child: Container(
                    color: i.isOdd
                        ? colors.surfaceContainer.withValues(alpha: 0.5)
                        : Colors.transparent,
                    padding: const EdgeInsets.symmetric(
                      horizontal: SukoonSpacing.md,
                      vertical: SukoonSpacing.sm,
                    ),
                    child: Row(
                      children: <Widget>[
                        for (int c = 0; c < widget.columns.length; c++)
                          Expanded(
                            flex: widget.columns[c].flex,
                            child: Text(
                              c < row.length ? row[c] : '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: widget.columns[c].numeric
                                  ? TextAlign.end
                                  : TextAlign.start,
                              style: context.textTheme.bodyMedium?.copyWith(
                                fontWeight: c == 0 ? FontWeight.w600 : null,
                              ),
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
    );
  }
}

// ---------------------------------------------------------------------------
// Signature pad + drawing canvas (shared stroke engine)
// ---------------------------------------------------------------------------

/// One drawn stroke: points plus the brush that made them.
class SukoonStroke {
  const SukoonStroke({
    required this.points,
    required this.color,
    required this.width,
  });

  /// Stroke points in pad coordinates.
  final List<Offset> points;

  /// Brush color.
  final Color color;

  /// Brush width.
  final double width;
}

class _StrokePainter extends CustomPainter {
  const _StrokePainter(this.strokes);

  final List<SukoonStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final SukoonStroke stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final Paint paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length == 1) {
        canvas.drawCircle(
          stroke.points.first,
          stroke.width / 2,
          Paint()..color = stroke.color,
        );
        continue;
      }
      // Quadratic smoothing through midpoints — ink, not polyline.
      final Path path = Path()
        ..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (int i = 1; i < stroke.points.length - 1; i++) {
        final Offset mid = (stroke.points[i] + stroke.points[i + 1]) / 2;
        path.quadraticBezierTo(
          stroke.points[i].dx,
          stroke.points[i].dy,
          mid.dx,
          mid.dy,
        );
      }
      path.lineTo(stroke.points.last.dx, stroke.points.last.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_StrokePainter old) => old.strokes != strokes;
}

/// Controller for [SukoonSignaturePad]: read [strokes] / [points],
/// [clear], [undo], export with [toJson].
class SukoonSignatureController extends ChangeNotifier {
  final List<SukoonStroke> _strokes = <SukoonStroke>[];

  /// All strokes, oldest first.
  List<SukoonStroke> get strokes => List<SukoonStroke>.unmodifiable(_strokes);

  /// Just the point lists: `List<List<Offset>>`.
  List<List<Offset>> get points =>
      _strokes.map((SukoonStroke s) => s.points).toList();

  /// Whether anything has been drawn.
  bool get isEmpty => _strokes.isEmpty;

  /// Add a finished (or in-progress) stroke.
  void addStroke(SukoonStroke stroke) {
    _strokes.add(stroke);
    notifyListeners();
  }

  /// Replace the last stroke (live drawing updates).
  void replaceLast(SukoonStroke stroke) {
    if (_strokes.isEmpty) {
      _strokes.add(stroke);
    } else {
      _strokes[_strokes.length - 1] = stroke;
    }
    notifyListeners();
  }

  /// Remove the last stroke.
  void undo() {
    if (_strokes.isEmpty) return;
    _strokes.removeLast();
    notifyListeners();
  }

  /// Remove everything.
  void clear() {
    if (_strokes.isEmpty) return;
    _strokes.clear();
    notifyListeners();
  }

  /// JSON export: strokes with color (ARGB int), width and [x, y] pairs.
  String toJson() => jsonEncode(<String, Object>{
    'strokes': <Map<String, Object>>[
      for (final SukoonStroke s in _strokes)
        <String, Object>{
          'color': s.color.toARGB32(),
          'width': s.width,
          'points': <List<double>>[
            for (final Offset p in s.points) <double>[p.dx, p.dy],
          ],
        },
    ],
  });
}

/// Signature pad: smooth ink on a petal card with a baseline, clear
/// and undo buttons, and point/JSON export via
/// [SukoonSignatureController].
class SukoonSignaturePad extends StatefulWidget {
  const SukoonSignaturePad({
    super.key,
    this.controller,
    this.height = 190,
    this.inkColor,
    this.strokeWidth = 2.6,
    this.hintLabel = 'وقّع هنا',
    this.clearLabel = 'مسح',
    this.undoLabel = 'تراجع',
    this.onChanged,
  });

  /// External controller (optional; you own its disposal).
  final SukoonSignatureController? controller;

  /// Pad height.
  final double height;

  /// Ink color; theme onSurface by default.
  final Color? inkColor;

  /// Ink width.
  final double strokeWidth;

  /// Placeholder shown while empty.
  final String hintLabel;

  /// Clear button semantics.
  final String clearLabel;

  /// Undo button semantics.
  final String undoLabel;

  /// Called after every stroke change.
  final ValueChanged<SukoonSignatureController>? onChanged;

  @override
  State<SukoonSignaturePad> createState() => _SukoonSignaturePadState();
}

class _SukoonSignaturePadState extends State<SukoonSignaturePad> {
  late final SukoonSignatureController _controller;
  late final bool _owns;
  List<Offset>? _current;

  @override
  void initState() {
    super.initState();
    _owns = widget.controller == null;
    _controller = widget.controller ?? SukoonSignatureController();
    _controller.addListener(_changed);
  }

  void _changed() {
    widget.onChanged?.call(_controller);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_changed);
    if (_owns) _controller.dispose();
    super.dispose();
  }

  SukoonStroke _strokeFor(List<Offset> points, BuildContext context) {
    return SukoonStroke(
      points: List<Offset>.of(points),
      color: widget.inkColor ?? context.colors.onSurface,
      width: widget.strokeWidth,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          height: widget.height,
          decoration: _petalCard(colors),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: <Widget>[
              PositionedDirectional(
                start: SukoonSpacing.lg,
                end: SukoonSpacing.lg,
                bottom: 34,
                child: Container(height: 1, color: colors.outlineVariant),
              ),
              if (_controller.isEmpty)
                Center(
                  child: Text(
                    widget.hintLabel,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (DragStartDetails d) {
                    _current = <Offset>[d.localPosition];
                    _controller.addStroke(_strokeFor(_current!, context));
                  },
                  onPanUpdate: (DragUpdateDetails d) {
                    if (_current == null) return;
                    _current!.add(d.localPosition);
                    _controller.replaceLast(_strokeFor(_current!, context));
                  },
                  onPanEnd: (_) => _current = null,
                  child: CustomPaint(
                    painter: _StrokePainter(_controller.strokes),
                    size: Size.infinite,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: SukoonSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            _RoundButton(
              icon: Icons.undo_rounded,
              label: widget.undoLabel,
              onTap: _controller.isEmpty ? null : _controller.undo,
            ),
            const SizedBox(width: SukoonSpacing.xs),
            _RoundButton(
              icon: Icons.delete_outline_rounded,
              label: widget.clearLabel,
              onTap: _controller.isEmpty ? null : _controller.clear,
            ),
          ],
        ),
      ],
    );
  }
}

/// Mini drawing canvas: seed-color palette, three brush sizes,
/// clear/undo. Shares the signature stroke engine.
class SukoonDrawingCanvas extends StatefulWidget {
  const SukoonDrawingCanvas({
    super.key,
    this.height = 260,
    this.palette,
    this.onChanged,
    this.clearLabel = 'مسح',
    this.undoLabel = 'تراجع',
  });

  /// Canvas height.
  final double height;

  /// Palette override; Sukoon seed colors by default.
  final List<Color>? palette;

  /// Called with the stroke list after changes.
  final ValueChanged<List<SukoonStroke>>? onChanged;

  /// Clear semantics.
  final String clearLabel;

  /// Undo semantics.
  final String undoLabel;

  @override
  State<SukoonDrawingCanvas> createState() => _SukoonDrawingCanvasState();
}

class _SukoonDrawingCanvasState extends State<SukoonDrawingCanvas> {
  final SukoonSignatureController _controller = SukoonSignatureController();
  int _colorIndex = 0;
  double _brush = 4;
  List<Offset>? _current;

  List<Color> _palette(ColorScheme colors) =>
      widget.palette ??
      <Color>[
        colors.primary,
        colors.tertiary,
        const Color(0xFFE07B39),
        const Color(0xFFB3261E),
        const Color(0xFF5B7DB1),
        colors.onSurface,
      ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _notify() {
    widget.onChanged?.call(_controller.strokes);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<Color> palette = _palette(colors);
    final Color ink = palette[_colorIndex % palette.length];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          height: widget.height,
          decoration: _petalCard(colors, fill: colors.surfaceContainerLowest),
          clipBehavior: Clip.antiAlias,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (DragStartDetails d) {
              _current = <Offset>[d.localPosition];
              _controller.addStroke(
                SukoonStroke(
                  points: List<Offset>.of(_current!),
                  color: ink,
                  width: _brush,
                ),
              );
              _notify();
            },
            onPanUpdate: (DragUpdateDetails d) {
              if (_current == null) return;
              _current!.add(d.localPosition);
              _controller.replaceLast(
                SukoonStroke(
                  points: List<Offset>.of(_current!),
                  color: ink,
                  width: _brush,
                ),
              );
              _notify();
            },
            onPanEnd: (_) => _current = null,
            child: CustomPaint(
              painter: _StrokePainter(_controller.strokes),
              size: Size.infinite,
            ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        Row(
          children: <Widget>[
            for (int i = 0; i < palette.length; i++)
              GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _colorIndex = i);
                },
                child: Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsetsDirectional.only(end: 8),
                  decoration: BoxDecoration(
                    color: palette[i],
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _colorIndex == i
                          ? colors.tertiary
                          : colors.outlineVariant,
                      width: _colorIndex == i ? 3 : 1,
                    ),
                  ),
                  child: _colorIndex == i
                      ? const Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            const Spacer(),
            for (final double size in <double>[2.5, 4.5, 8])
              GestureDetector(
                onTap: () => setState(() => _brush = size),
                child: Container(
                  width: 34,
                  height: 34,
                  margin: const EdgeInsetsDirectional.only(start: 4),
                  decoration: BoxDecoration(
                    color: _brush == size
                        ? colors.primaryContainer
                        : colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: size + 3,
                      height: size + 3,
                      decoration: BoxDecoration(
                        color: colors.onSurface,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(width: SukoonSpacing.xs),
            _RoundButton(
              icon: Icons.undo_rounded,
              label: widget.undoLabel,
              onTap: _controller.isEmpty
                  ? null
                  : () {
                      _controller.undo();
                      _notify();
                    },
            ),
            const SizedBox(width: SukoonSpacing.xs),
            _RoundButton(
              icon: Icons.delete_outline_rounded,
              label: widget.clearLabel,
              onTap: _controller.isEmpty
                  ? null
                  : () {
                      _controller.clear();
                      _notify();
                    },
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Audio waveform player (UI only)
// ---------------------------------------------------------------------------

/// Voice-note style waveform player UI: amplitude bars, play/pause,
/// tap-to-scrub, elapsed/total labels. Playback is yours — drive
/// [progress]/[isPlaying] from your audio engine and listen to
/// [onPlayPause]/[onSeek]. With no external progress it animates
/// locally so previews feel alive.
class SukoonWaveformPlayer extends StatefulWidget {
  const SukoonWaveformPlayer({
    super.key,
    required this.amplitudes,
    required this.duration,
    this.progress,
    this.isPlaying,
    this.onPlayPause,
    this.onSeek,
    this.playLabel = 'تشغيل',
    this.pauseLabel = 'إيقاف',
    this.height = 56,
  });

  /// Bar heights, each 0..1.
  final List<double> amplitudes;

  /// Total clip length (for the time labels).
  final Duration duration;

  /// External progress 0..1; null = internal demo progress.
  final double? progress;

  /// External playing state; null = internal toggle.
  final bool? isPlaying;

  /// Called with the requested playing state.
  final ValueChanged<bool>? onPlayPause;

  /// Called with the scrubbed fraction 0..1.
  final ValueChanged<double>? onSeek;

  /// Play semantics.
  final String playLabel;

  /// Pause semantics.
  final String pauseLabel;

  /// Waveform height.
  final double height;

  @override
  State<SukoonWaveformPlayer> createState() => _SukoonWaveformPlayerState();
}

class _SukoonWaveformPlayerState extends State<SukoonWaveformPlayer> {
  bool _playing = false;
  double _progress = 0;
  Timer? _timer;

  bool get _isPlaying => widget.isPlaying ?? _playing;
  double get _value => (widget.progress ?? _progress).clamp(0, 1).toDouble();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    final bool next = !_isPlaying;
    SukoonHaptics.play(SukoonHapticPattern.islandPop);
    widget.onPlayPause?.call(next);
    if (widget.isPlaying == null) {
      setState(() => _playing = next);
      _timer?.cancel();
      if (next && widget.progress == null) {
        _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
          if (!mounted) return;
          final double step = 100 / math.max(1, widget.duration.inMilliseconds);
          setState(() {
            _progress += step;
            if (_progress >= 1) {
              _progress = 1;
              _playing = false;
              _timer?.cancel();
            }
          });
        });
      }
    }
  }

  void _scrub(Offset local, double width) {
    if (width <= 0) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    double fraction = (local.dx / width).clamp(0, 1).toDouble();
    if (rtl) fraction = 1 - fraction;
    SukoonHaptics.play(SukoonHapticPattern.tick);
    widget.onSeek?.call(fraction);
    if (widget.progress == null) {
      setState(() => _progress = fraction);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Duration elapsed = widget.duration * _value;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      decoration: _petalCard(colors),
      child: Row(
        children: <Widget>[
          _RoundButton(
            icon: _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            label: _isPlaying ? widget.pauseLabel : widget.playLabel,
            filled: true,
            size: 48,
            onTap: _toggle,
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (TapDownDetails d) =>
                          _scrub(d.localPosition, c.maxWidth),
                      onHorizontalDragUpdate: (DragUpdateDetails d) =>
                          _scrub(d.localPosition, c.maxWidth),
                      child: SizedBox(
                        height: widget.height,
                        width: c.maxWidth,
                        child: CustomPaint(
                          painter: _WaveformPainter(
                            amplitudes: widget.amplitudes,
                            progress: _value,
                            played: colors.primary,
                            remaining: colors.surfaceContainerHighest,
                            seed: colors.tertiary,
                            rtl:
                                Directionality.of(context) == TextDirection.rtl,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    Text(
                      sukoonFormatClock(elapsed),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      sukoonFormatClock(widget.duration),
                      style: context.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.amplitudes,
    required this.progress,
    required this.played,
    required this.remaining,
    required this.seed,
    required this.rtl,
  });

  final List<double> amplitudes;
  final double progress;
  final Color played;
  final Color remaining;
  final Color seed;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (amplitudes.isEmpty) return;
    final double slot = size.width / amplitudes.length;
    final double barWidth = math.max(2, slot * 0.55);
    final int playedCount = (progress * amplitudes.length).floor();
    for (int i = 0; i < amplitudes.length; i++) {
      final int index = rtl ? amplitudes.length - 1 - i : i;
      final double amp = amplitudes[index].clamp(0.04, 1).toDouble();
      final double h = amp * size.height;
      final double x = i * slot + (slot - barWidth) / 2;
      final bool isPlayed = index < playedCount;
      final bool isHead = index == playedCount && progress > 0;
      final Paint paint = Paint()
        ..color = isHead ? seed : (isPlayed ? played : remaining);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, (size.height - h) / 2, barWidth, h),
          Radius.circular(barWidth / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.progress != progress ||
      old.amplitudes != amplitudes ||
      old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Offline / sync
// ---------------------------------------------------------------------------

/// Sync state for [SukoonOfflineBanner] and [sukoonShowSyncIsland].
enum SukoonSyncStatus {
  /// Everything is synced.
  synced,

  /// Syncing now.
  syncing,

  /// Offline, changes are queued.
  offline,

  /// Sync failed; retry is offered.
  failed,
}

/// Animated offline/sync banner: slides + fades in when [status] is
/// not [SukoonSyncStatus.synced], shows the queued-change count and a
/// retry button while offline/failed.
class SukoonOfflineBanner extends StatelessWidget {
  const SukoonOfflineBanner({
    super.key,
    required this.status,
    this.queuedCount = 0,
    this.onRetry,
    this.offlineLabel = 'أنت غير متصل — ستُحفظ تغييراتك وتُزامَن لاحقًا',
    this.syncingLabel = 'جارٍ المزامنة…',
    this.failedLabel = 'تعذّرت المزامنة',
    this.queuedLabel = 'تغيير بانتظار المزامنة',
    this.retryLabel = 'إعادة المحاولة',
  });

  /// Current sync state.
  final SukoonSyncStatus status;

  /// Number of queued changes.
  final int queuedCount;

  /// Retry handler (shown offline/failed).
  final VoidCallback? onRetry;

  /// Offline message.
  final String offlineLabel;

  /// Syncing message.
  final String syncingLabel;

  /// Failed message.
  final String failedLabel;

  /// Word after the queued count.
  final String queuedLabel;

  /// Retry button text.
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool visible = status != SukoonSyncStatus.synced;
    final (IconData icon, String message, Color accent) = switch (status) {
      SukoonSyncStatus.synced => (Icons.cloud_done_rounded, '', colors.primary),
      SukoonSyncStatus.syncing => (
        Icons.sync_rounded,
        syncingLabel,
        colors.primary,
      ),
      SukoonSyncStatus.offline => (
        Icons.cloud_off_rounded,
        offlineLabel,
        colors.tertiary,
      ),
      SukoonSyncStatus.failed => (
        Icons.sync_problem_rounded,
        failedLabel,
        colors.error,
      ),
    };
    return AnimatedSize(
      duration: context.reduceMotion ? Duration.zero : SukoonMotion.travel,
      curve: SukoonMotion.travelCurve,
      alignment: Alignment.topCenter,
      child: AnimatedOpacity(
        duration: context.reduceMotion ? Duration.zero : SukoonMotion.quick,
        opacity: visible ? 1 : 0,
        child: !visible
            ? const SizedBox(width: double.infinity, height: 0)
            : Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.md,
                  vertical: SukoonSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: SukoonRadius.petalSmall,
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Row(
                  children: <Widget>[
                    if (status == SukoonSyncStatus.syncing &&
                        !context.reduceMotion)
                      _SpinningIcon(icon: icon, color: accent)
                    else
                      Icon(icon, size: 20, color: accent),
                    const SizedBox(width: SukoonSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            message,
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (queuedCount > 0)
                            Text(
                              '$queuedCount $queuedLabel',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (onRetry != null &&
                        (status == SukoonSyncStatus.offline ||
                            status == SukoonSyncStatus.failed))
                      GestureDetector(
                        onTap: () {
                          SukoonHaptics.play(SukoonHapticPattern.tick);
                          onRetry!();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                          child: Text(
                            retryLabel,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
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

class _SpinningIcon extends StatefulWidget {
  const _SpinningIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  State<_SpinningIcon> createState() => _SpinningIconState();
}

class _SpinningIconState extends State<_SpinningIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _spin,
      child: Icon(widget.icon, size: 20, color: widget.color),
    );
  }
}

/// Show the sync state in the Sukoon Island (requires the island host,
/// e.g. `SukoonApp(island: true)`). Syncing/offline become a persistent
/// live activity you can update by calling this again with the same
/// [id]; synced/failed show a transient pill and dismiss the activity.
SukoonLiveActivity? sukoonShowSyncIsland(
  BuildContext context, {
  required SukoonSyncStatus status,
  int queuedCount = 0,
  String id = 'sukoon-sync',
  String syncedLabel = 'تمت المزامنة',
  String syncingLabel = 'جارٍ المزامنة…',
  String offlineLabel = 'غير متصل — بانتظار الاتصال',
  String failedLabel = 'تعذّرت المزامنة',
}) {
  Widget row(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            queuedCount > 0 && status != SukoonSyncStatus.synced
                ? '$text · $queuedCount'
                : text,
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
      ],
    );
  }

  switch (status) {
    case SukoonSyncStatus.syncing:
      return SukoonIsland.liveActivity(
        context,
        SukoonIslandContent(
          id: id,
          compact: row(
            Icons.sync_rounded,
            syncingLabel,
            const Color(0xFF7FD1B9),
          ),
        ),
      );
    case SukoonSyncStatus.offline:
      return SukoonIsland.liveActivity(
        context,
        SukoonIslandContent(
          id: id,
          compact: row(
            Icons.cloud_off_rounded,
            offlineLabel,
            const Color(0xFFE4B96E),
          ),
        ),
      );
    case SukoonSyncStatus.synced:
      SukoonHaptics.play(SukoonHapticPattern.success);
      SukoonIsland.show(
        context,
        SukoonIslandContent(
          compact: row(
            Icons.cloud_done_rounded,
            syncedLabel,
            const Color(0xFF7FD1B9),
          ),
        ),
      );
      return null;
    case SukoonSyncStatus.failed:
      SukoonHaptics.play(SukoonHapticPattern.warning);
      SukoonIsland.show(
        context,
        SukoonIslandContent(
          compact: row(
            Icons.sync_problem_rounded,
            failedLabel,
            const Color(0xFFF2B8B5),
          ),
          priority: SukoonIslandPriority.high,
        ),
      );
      return null;
  }
}
