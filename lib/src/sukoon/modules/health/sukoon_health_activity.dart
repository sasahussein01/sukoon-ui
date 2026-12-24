// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 health module (activity): the daily activity dashboard with
// concentric seed rings and a stats grid, the steps goal ring with a
// weekly strip, and the health score card with its breakdown. Arabic
// RTL first, theme-token driven, reduced-motion aware.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../icons.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// مقياس نشاط واحد — one activity metric feeding a ring and a stat tile.
class SukoonHealthMetric {
  const SukoonHealthMetric({
    required this.label,
    required this.value,
    required this.goal,
    required this.unit,
    required this.icon,
    this.delta,
    this.deltaPositive,
  });

  final String label;
  final double value;
  final double goal;
  final String unit;
  final IconData icon;
  final String? delta;
  final bool? deltaPositive;

  /// Fraction of the goal reached, 0..1.
  double get fraction => goal <= 0 ? 0 : (value / goal).clamp(0.0, 1.0);

  /// What remains to reach the goal (never negative).
  double get remaining => math.max(0, goal - value);

  bool get goalReached => value >= goal && goal > 0;
}

/// لوحة نشاط اليوم — activity dashboard: three concentric rings
/// (move / exercise / stand style, fully data-driven) beside a legend,
/// with a two-column stats grid underneath.
///
/// ```dart
/// SukoonHealthActivityDashboard(
///   metrics: const [
///     SukoonHealthMetric(label: 'الحركة', value: 420, goal: 600,
///       unit: 'سعرة', icon: Icons.local_fire_department_outlined),
///     ...
///   ],
/// )
/// ```
class SukoonHealthActivityDashboard extends StatelessWidget {
  const SukoonHealthActivityDashboard({
    super.key,
    required this.metrics,
    this.title = 'نشاط اليوم',
    this.subtitle,
    this.onMetricTap,
    this.showStatsGrid = true,
  });

  /// Up to three metrics become rings; all of them become stat tiles.
  final List<SukoonHealthMetric> metrics;
  final String title;
  final String? subtitle;
  final ValueChanged<SukoonHealthMetric>? onMetricTap;
  final bool showStatsGrid;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonModulePalette(scheme);
    final List<SukoonHealthMetric> rings = metrics.take(3).toList();
    final double overall = metrics.isEmpty
        ? 0
        : metrics
                  .map((SukoonHealthMetric m) => m.fraction)
                  .reduce((double a, double b) => a + b) /
              metrics.length;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel: '$title: أكملت ${sukoonArPercent(overall)} من أهداف اليوم',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.directions_run_rounded,
            title: title,
            subtitle: subtitle ?? 'أهدافك تتحقق بهدوء، خطوة بعد خطوة',
            trailing: _OverallBadge(fraction: overall),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              _ConcentricRings(metrics: rings, palette: palette),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (int i = 0; i < rings.length; i++) ...<Widget>[
                      _RingLegendRow(
                        metric: rings[i],
                        color: palette[i % palette.length],
                        onTap: onMetricTap == null
                            ? null
                            : () => onMetricTap!(rings[i]),
                      ),
                      if (i != rings.length - 1)
                        const SizedBox(height: SukoonSpacing.sm),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (showStatsGrid && metrics.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            _StatsGrid(metrics: metrics, palette: palette, onTap: onMetricTap),
          ],
        ],
      ),
    );
  }
}

class _OverallBadge extends StatelessWidget {
  const _OverallBadge({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool done = fraction >= 1;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: (done ? scheme.tertiary : scheme.primary).withValues(
          alpha: 0.13,
        ),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            done ? Icons.emoji_events_outlined : Icons.spa_outlined,
            size: 15,
            color: done ? scheme.tertiary : scheme.primary,
          ),
          const SizedBox(width: 4),
          Text(
            done ? 'اكتمل اليوم' : sukoonArPercent(fraction),
            style: context.textTheme.labelMedium?.copyWith(
              color: done ? scheme.tertiary : scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConcentricRings extends StatelessWidget {
  const _ConcentricRings({required this.metrics, required this.palette});

  final List<SukoonHealthMetric> metrics;
  final List<Color> palette;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: sukoonModuleMotion(context, SukoonMotion.settle),
      curve: SukoonMotion.travelCurve,
      builder: (BuildContext context, double t, Widget? _) {
        return CustomPaint(
          size: const Size.square(148),
          painter: _ConcentricPainter(
            fractions: metrics
                .map((SukoonHealthMetric m) => m.fraction * t)
                .toList(),
            colors: <Color>[
              for (int i = 0; i < metrics.length; i++)
                palette[i % palette.length],
            ],
            track: scheme.surfaceContainerHighest,
            seed: scheme.tertiary,
          ),
        );
      },
    );
  }
}

class _ConcentricPainter extends CustomPainter {
  const _ConcentricPainter({
    required this.fractions,
    required this.colors,
    required this.track,
    required this.seed,
  });

  final List<double> fractions;
  final List<Color> colors;
  final Color track;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    const double stroke = 13;
    const double gap = 5;
    for (int i = 0; i < fractions.length; i++) {
      final double radius =
          (size.shortestSide - stroke) / 2 - i * (stroke + gap);
      if (radius <= stroke) {
        break;
      }
      final Rect rect = Rect.fromCircle(center: center, radius: radius);
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = track.withValues(alpha: 0.75),
      );
      final double value = fractions[i].clamp(0.0, 1.0);
      if (value <= 0) {
        continue;
      }
      final double sweep = math.pi * 2 * value;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..color = colors[i],
      );
      final double tip = -math.pi / 2 + sweep;
      canvas.drawCircle(
        center + Offset(math.cos(tip), math.sin(tip)) * radius,
        3.4,
        Paint()..color = seed,
      );
    }
    // Calm seed at the very centre.
    canvas.drawCircle(center, 5, Paint()..color = seed);
    canvas.drawCircle(
      center,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = seed.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(_ConcentricPainter old) =>
      old.fractions != fractions || old.colors != colors;
}

class _RingLegendRow extends StatelessWidget {
  const _RingLegendRow({required this.metric, required this.color, this.onTap});

  final SukoonHealthMetric metric;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget row = Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: ShapeDecoration(
            color: color.withValues(alpha: 0.14),
            shape: const SukoonPetalBorder(radius: 13, seedRadius: 5),
          ),
          child: Icon(metric.icon, size: 18, color: color),
        ),
        const SizedBox(width: SukoonSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                metric.label,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                metric.goalReached
                    ? 'تحقق الهدف، أحسنت'
                    : 'تبقّى ${sukoonArNum(metric.remaining)} ${metric.unit}',
                style: context.textTheme.bodySmall?.copyWith(
                  color: metric.goalReached
                      ? scheme.tertiary
                      : scheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Text(
          '${sukoonArNum(metric.value)}/${sukoonArNum(metric.goal)}',
          style: context.textTheme.titleSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    final Widget labelled = Semantics(
      container: true,
      label:
          '${metric.label}: ${sukoonArNum(metric.value)} من '
          '${sukoonArNum(metric.goal)} ${metric.unit}',
      button: onTap != null,
      child: row,
    );
    return onTap == null
        ? labelled
        : SukoonPressable(onTap: onTap, child: labelled);
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.metrics, required this.palette, this.onTap});

  final List<SukoonHealthMetric> metrics;
  final List<Color> palette;
  final ValueChanged<SukoonHealthMetric>? onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int columns = constraints.maxWidth > 520 ? 4 : 2;
        final double tileWidth =
            (constraints.maxWidth - SukoonSpacing.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: SukoonSpacing.sm,
          runSpacing: SukoonSpacing.sm,
          children: <Widget>[
            for (int i = 0; i < metrics.length; i++)
              SizedBox(
                width: tileWidth,
                child: SukoonModuleStat(
                  icon: metrics[i].icon,
                  value: '${sukoonArNum(metrics[i].value)} ${metrics[i].unit}',
                  label: metrics[i].label,
                  delta: metrics[i].delta,
                  deltaPositive: metrics[i].deltaPositive,
                  color: palette[i % palette.length],
                  onTap: onTap == null ? null : () => onTap!(metrics[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// خطوات الأسبوع — one day of step history for the weekly strip.
class SukoonHealthDaySteps {
  const SukoonHealthDaySteps({required this.dayLabel, required this.steps});

  final String dayLabel;
  final int steps;
}

/// حلقة هدف الخطوات — steps goal ring with distance / calories /
/// active-minutes row and an optional weekly bar strip.
///
/// ```dart
/// SukoonHealthStepsGoal(steps: 7430, goal: 10000, week: [...])
/// ```
class SukoonHealthStepsGoal extends StatelessWidget {
  const SukoonHealthStepsGoal({
    super.key,
    required this.steps,
    this.goal = 10000,
    this.distanceKm,
    this.calories,
    this.activeMinutes,
    this.week = const <SukoonHealthDaySteps>[],
    this.onTap,
  });

  final int steps;
  final int goal;

  /// Derived from steps when omitted (≈0.00075 km per step).
  final double? distanceKm;

  /// Derived from steps when omitted (≈0.04 kcal per step).
  final int? calories;
  final int? activeMinutes;
  final List<SukoonHealthDaySteps> week;
  final VoidCallback? onTap;

  double get fraction => goal <= 0 ? 0 : (steps / goal).clamp(0.0, 1.0);
  int get remaining => math.max(0, goal - steps);
  double get _distance => distanceKm ?? steps * 0.00075;
  int get _calories => calories ?? (steps * 0.04).round();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      onTap: onTap,
      semanticLabel:
          'الخطوات: ${sukoonArInt(steps)} من ${sukoonArInt(goal)}، '
          'تبقّى ${sukoonArInt(remaining)} خطوة',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.directions_walk_rounded,
            title: 'خطوات اليوم',
            subtitle: remaining == 0
                ? 'وصلت إلى هدفك، يومك اكتمل'
                : 'تبقّى ${sukoonArInt(remaining)} خطوة على الهدف',
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: SukoonModuleRing(
              value: fraction,
              size: 168,
              strokeWidth: 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const SukoonSeedDot(size: 7),
                  const SizedBox(height: 4),
                  Text(
                    sukoonArInt(steps),
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  Text(
                    'من ${sukoonArInt(goal)} خطوة',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sukoonArPercent(fraction),
                    style: context.textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: _MiniFact(
                  icon: Icons.route_outlined,
                  value: '${sukoonArNum(_distance, decimals: 1)} كم',
                  label: 'المسافة',
                ),
              ),
              Expanded(
                child: _MiniFact(
                  icon: Icons.local_fire_department_outlined,
                  value: '${sukoonArInt(_calories)} سعرة',
                  label: 'الحرق',
                ),
              ),
              Expanded(
                child: _MiniFact(
                  icon: Icons.timer_outlined,
                  value: activeMinutes == null
                      ? '—'
                      : '${sukoonArInt(activeMinutes!)} د',
                  label: 'دقائق نشطة',
                ),
              ),
            ],
          ),
          if (week.isNotEmpty) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            _WeekStrip(week: week, goal: goal),
          ],
        ],
      ),
    );
  }
}

class _MiniFact extends StatelessWidget {
  const _MiniFact({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      children: <Widget>[
        Icon(icon, size: 19, color: scheme.primary),
        const SizedBox(height: 3),
        Text(
          value,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.week, required this.goal});

  final List<SukoonHealthDaySteps> week;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final int maxSteps = week
        .map((SukoonHealthDaySteps d) => d.steps)
        .fold(goal, math.max);
    return Semantics(
      container: true,
      label:
          'خطوات الأسبوع: ${week.map((SukoonHealthDaySteps d) => '${d.dayLabel} ${sukoonArInt(d.steps)}').join('، ')}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final SukoonHealthDaySteps day in week)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 56,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(
                          begin: 0,
                          end: maxSteps == 0
                              ? 0
                              : (day.steps / maxSteps).clamp(0.06, 1.0),
                        ),
                        duration: sukoonModuleMotion(context),
                        curve: SukoonMotion.travelCurve,
                        builder: (BuildContext context, double t, Widget? _) {
                          final bool hit = day.steps >= goal;
                          return Container(
                            width: 16,
                            height: 56 * t,
                            decoration: BoxDecoration(
                              color: hit
                                  ? scheme.tertiary
                                  : scheme.primary.withValues(alpha: 0.75),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                                bottom: Radius.circular(3),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    day.dayLabel,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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

/// مكوّن في نقاط الصحة — one contributor to the health score.
class SukoonHealthScorePart {
  const SukoonHealthScorePart({
    required this.label,
    required this.score,
    required this.icon,
    this.hint,
  });

  final String label;

  /// 0..100.
  final double score;
  final IconData icon;

  /// Gentle improvement hint shown when the part is the weakest.
  final String? hint;
}

/// بطاقة نقاط الصحة — health score ring (weighted average of parts)
/// with a per-part breakdown and a kind hint for the weakest area.
class SukoonHealthScoreCard extends StatelessWidget {
  const SukoonHealthScoreCard({
    super.key,
    required this.parts,
    this.title = 'نقاط صحتك',
    this.onPartTap,
  });

  final List<SukoonHealthScorePart> parts;
  final String title;
  final ValueChanged<SukoonHealthScorePart>? onPartTap;

  /// Weighted (equal) average score, 0..100.
  double get score => parts.isEmpty
      ? 0
      : parts
                .map((SukoonHealthScorePart p) => p.score.clamp(0.0, 100.0))
                .reduce((double a, double b) => a + b) /
            parts.length;

  String get verdict => switch (score) {
    >= 85 => 'ممتاز، واصل بهذا الهدوء',
    >= 70 => 'جيد جدًا، اقتربت من القمة',
    >= 50 => 'في الطريق الصحيح',
    _ => 'بداية لطيفة، خطوة صغيرة اليوم',
  };

  SukoonHealthScorePart? get weakest => parts.isEmpty
      ? null
      : parts.reduce(
          (SukoonHealthScorePart a, SukoonHealthScorePart b) =>
              a.score <= b.score ? a : b,
        );

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonModulePalette(scheme);
    final SukoonHealthScorePart? weak = weakest;
    return SukoonModuleCard(
      seedDot: true,
      semanticLabel: '$title: ${sukoonArInt(score.round())} من ١٠٠، $verdict',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.favorite_outline_rounded,
            title: title,
            subtitle: verdict,
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SukoonModuleRing(
                value: score / 100,
                size: 118,
                strokeWidth: 12,
                color: score >= 70 ? scheme.primary : scheme.tertiary,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      sukoonArInt(score.round()),
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    Text(
                      'من ١٠٠',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < parts.length; i++) ...<Widget>[
                      _ScorePartRow(
                        part: parts[i],
                        color: palette[i % palette.length],
                        onTap: onPartTap == null
                            ? null
                            : () => onPartTap!(parts[i]),
                      ),
                      if (i != parts.length - 1)
                        const SizedBox(height: SukoonSpacing.sm),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (weak?.hint != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
              decoration: ShapeDecoration(
                color: scheme.tertiaryContainer.withValues(alpha: 0.55),
                shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 19,
                    color: scheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  Expanded(
                    child: Text(
                      weak!.hint!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onTertiaryContainer,
                        height: 1.45,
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

class _ScorePartRow extends StatelessWidget {
  const _ScorePartRow({required this.part, required this.color, this.onTap});

  final SukoonHealthScorePart part;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget row = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(part.icon, size: 17, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                part.label,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              sukoonArInt(part.score.round()),
              style: context.textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              ' / ١٠٠',
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        SukoonModuleBar(
          value: part.score / 100,
          height: 7,
          color: color,
          semanticLabel: part.label,
        ),
      ],
    );
    return onTap == null ? row : SukoonPressable(onTap: onTap, child: row);
  }
}
