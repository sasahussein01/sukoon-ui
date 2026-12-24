// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 health module (body): sleep chart with stages, heart-rate
// card with a painted ECG line, water tracker with filling glasses,
// medication reminders with taken toggles, and a BMI calculator with a
// gauge. Arabic RTL first, theme-token driven, reduced-motion aware.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../color_scheme.dart';
import '../../../divider.dart';
import '../../../icons.dart';
import '../../../switch.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';
import '../sukoon_module_kit.dart';

/// مراحل النوم — sleep stages, deepest last in the legend order.
enum SukoonHealthSleepStage {
  awake('يقظة', Icons.wb_sunny_outlined),
  light('خفيف', Icons.cloud_outlined),
  rem('أحلام', Icons.auto_awesome_outlined),
  deep('عميق', Icons.nightlight_round_outlined);

  const SukoonHealthSleepStage(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// ليلة نوم واحدة — one night: total minutes per stage.
class SukoonHealthNight {
  const SukoonHealthNight({
    required this.dayLabel,
    required this.stages,
    this.bedtimeLabel,
    this.wakeLabel,
  });

  final String dayLabel;

  /// Minutes spent in each stage.
  final Map<SukoonHealthSleepStage, int> stages;
  final String? bedtimeLabel;
  final String? wakeLabel;

  int minutesOf(SukoonHealthSleepStage stage) => stages[stage] ?? 0;

  /// Total asleep minutes (awake time excluded).
  int get asleepMinutes =>
      minutesOf(SukoonHealthSleepStage.light) +
      minutesOf(SukoonHealthSleepStage.rem) +
      minutesOf(SukoonHealthSleepStage.deep);

  int get totalMinutes => stages.values.fold(0, (int a, int b) => a + b);

  /// Deep + REM share of sleep, a simple quality signal 0..1.
  double get quality => asleepMinutes == 0
      ? 0
      : (minutesOf(SukoonHealthSleepStage.deep) +
                minutesOf(SukoonHealthSleepStage.rem)) /
            asleepMinutes;
}

/// تنسيق مدة النوم — "٧ س ٢٠ د" style duration.
String sukoonHealthDurationLabel(int minutes) {
  final int h = minutes ~/ 60;
  final int m = minutes % 60;
  if (h == 0) {
    return '${sukoonArInt(m)} دقيقة';
  }
  if (m == 0) {
    return '${sukoonArInt(h)} ساعة';
  }
  return '${sukoonArInt(h)} س ${sukoonArInt(m)} د';
}

/// مخطط النوم — sleep chart: stacked stage bars per night, stage
/// legend with last-night totals, average and quality summary. Tapping
/// a bar selects that night.
class SukoonHealthSleepChart extends StatefulWidget {
  const SukoonHealthSleepChart({
    super.key,
    required this.nights,
    this.goalMinutes = 480,
    this.title = 'نومك هذا الأسبوع',
    this.onNightSelected,
  });

  final List<SukoonHealthNight> nights;
  final int goalMinutes;
  final String title;
  final ValueChanged<SukoonHealthNight>? onNightSelected;

  @override
  State<SukoonHealthSleepChart> createState() => _SukoonHealthSleepChartState();
}

class _SukoonHealthSleepChartState extends State<SukoonHealthSleepChart> {
  int _selected = -1;

  SukoonHealthNight? get _night {
    if (widget.nights.isEmpty) {
      return null;
    }
    final int index = _selected < 0
        ? widget.nights.length - 1
        : _selected.clamp(0, widget.nights.length - 1);
    return widget.nights[index];
  }

  int get _averageMinutes => widget.nights.isEmpty
      ? 0
      : widget.nights
                .map((SukoonHealthNight n) => n.asleepMinutes)
                .reduce((int a, int b) => a + b) ~/
            widget.nights.length;

  Color _stageColor(ColorScheme scheme, SukoonHealthSleepStage stage) =>
      switch (stage) {
        SukoonHealthSleepStage.awake => scheme.error.withValues(alpha: 0.75),
        SukoonHealthSleepStage.light => scheme.secondary.withValues(
          alpha: 0.55,
        ),
        SukoonHealthSleepStage.rem => scheme.tertiary,
        SukoonHealthSleepStage.deep => scheme.primary,
      };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final SukoonHealthNight? night = _night;
    final int maxMinutes = widget.nights.fold(
      widget.goalMinutes,
      (int a, SukoonHealthNight n) => math.max(a, n.totalMinutes),
    );
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title}: متوسط النوم '
          '${sukoonHealthDurationLabel(_averageMinutes)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.bedtime_outlined,
            title: widget.title,
            subtitle:
                'المتوسط ${sukoonHealthDurationLabel(_averageMinutes)} '
                '· الهدف ${sukoonHealthDurationLabel(widget.goalMinutes)}',
            trailing: night == null
                ? null
                : _QualityBadge(quality: night.quality),
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (widget.nights.isEmpty)
            const SukoonModuleEmpty(
              message: 'لا بيانات نوم بعد، ستظهر لياليك هنا بهدوء',
              icon: Icons.bedtime_outlined,
            )
          else ...<Widget>[
            SizedBox(
              height: 132,
              child: Stack(
                children: <Widget>[
                  // Goal line.
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom:
                        24 +
                        108 * (widget.goalMinutes / maxMinutes).clamp(0.0, 1.0),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: CustomPaint(
                            size: const Size(double.infinity, 1),
                            painter: _DashedLinePainter(
                              color: scheme.tertiary.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'الهدف',
                          style: context.textTheme.labelSmall?.copyWith(
                            color: scheme.tertiary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: <Widget>[
                      for (int i = 0; i < widget.nights.length; i++)
                        Expanded(
                          child: _NightBar(
                            night: widget.nights[i],
                            maxMinutes: maxMinutes,
                            selected: identical(widget.nights[i], night),
                            stageColor: (SukoonHealthSleepStage s) =>
                                _stageColor(scheme, s),
                            onTap: () {
                              setState(() => _selected = i);
                              widget.onNightSelected?.call(widget.nights[i]);
                            },
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: SukoonSpacing.md),
            if (night != null)
              _NightDetail(
                night: night,
                colorOf: (s) => _stageColor(scheme, s),
              ),
          ],
        ],
      ),
    );
  }
}

class _QualityBadge extends StatelessWidget {
  const _QualityBadge({required this.quality});

  final double quality;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final String label = quality >= 0.45
        ? 'جودة ممتازة'
        : quality >= 0.32
        ? 'جودة جيدة'
        : 'يحتاج عمقًا أكثر';
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.2;
    const double dash = 5;
    const double gap = 4;
    for (double x = 0; x < size.width; x += dash + gap) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(math.min(x + dash, size.width), size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}

class _NightBar extends StatelessWidget {
  const _NightBar({
    required this.night,
    required this.maxMinutes,
    required this.selected,
    required this.stageColor,
    required this.onTap,
  });

  final SukoonHealthNight night;
  final int maxMinutes;
  final bool selected;
  final Color Function(SukoonHealthSleepStage) stageColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    const double chartHeight = 108;
    // Bottom-up stack: deep, REM, light, awake on top.
    const List<SukoonHealthSleepStage> order = <SukoonHealthSleepStage>[
      SukoonHealthSleepStage.deep,
      SukoonHealthSleepStage.rem,
      SukoonHealthSleepStage.light,
      SukoonHealthSleepStage.awake,
    ];
    return Semantics(
      button: true,
      selected: selected,
      label:
          'ليلة ${night.dayLabel}: نمت '
          '${sukoonHealthDurationLabel(night.asleepMinutes)}',
      child: SukoonPressable(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: sukoonModuleMotion(context),
              curve: SukoonMotion.travelCurve,
              builder: (BuildContext context, double t, Widget? _) {
                return Container(
                  width: selected ? 26 : 20,
                  decoration: BoxDecoration(
                    border: selected
                        ? Border.all(color: scheme.tertiary, width: 1.6)
                        : null,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      verticalDirection: VerticalDirection.up,
                      children: <Widget>[
                        for (final SukoonHealthSleepStage stage in order)
                          if (night.minutesOf(stage) > 0)
                            Container(
                              height:
                                  chartHeight *
                                  t *
                                  (night.minutesOf(stage) / maxMinutes),
                              color: stageColor(stage),
                            ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
            Text(
              night.dayLabel,
              style: context.textTheme.labelSmall?.copyWith(
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NightDetail extends StatelessWidget {
  const _NightDetail({required this.night, required this.colorOf});

  final SukoonHealthNight night;
  final Color Function(SukoonHealthSleepStage) colorOf;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'ليلة ${night.dayLabel}',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (night.bedtimeLabel != null && night.wakeLabel != null)
                Text(
                  '${night.bedtimeLabel} ← ${night.wakeLabel}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                sukoonHealthDurationLabel(night.asleepMinutes),
                style: context.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Wrap(
            spacing: SukoonSpacing.md,
            runSpacing: 6,
            children: <Widget>[
              for (final SukoonHealthSleepStage stage
                  in SukoonHealthSleepStage.values)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: colorOf(stage),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${stage.label} '
                      '${sukoonHealthDurationLabel(night.minutesOf(stage))}',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// بطاقة نبض القلب — heart-rate card with a painted, gently scrolling
/// ECG-like line (static under reduced motion), current BPM, resting /
/// min / max facts and a zone label.
class SukoonHealthHeartCard extends StatefulWidget {
  const SukoonHealthHeartCard({
    super.key,
    required this.bpm,
    this.restingBpm,
    this.minBpm,
    this.maxBpm,
    this.history = const <double>[],
    this.title = 'نبض القلب',
    this.onTap,
  });

  final int bpm;
  final int? restingBpm;
  final int? minBpm;
  final int? maxBpm;

  /// Recent BPM samples for the sparkline row (optional).
  final List<double> history;
  final String title;
  final VoidCallback? onTap;

  /// Calm Arabic zone label for the current rate.
  String get zoneLabel => switch (bpm) {
    < 55 => 'هادئ جدًا',
    < 75 => 'منطقة الراحة',
    < 100 => 'نشاط خفيف',
    < 130 => 'حرق الدهون',
    < 160 => 'تمرين قوي',
    _ => 'ذروة الجهد',
  };

  @override
  State<SukoonHealthHeartCard> createState() => _SukoonHealthHeartCardState();
}

class _SukoonHealthHeartCardState extends State<SukoonHealthHeartCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.35;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = scheme.error;
    return SukoonModuleCard(
      onTap: widget.onTap,
      semanticLabel:
          '${widget.title}: ${sukoonArInt(widget.bpm)} نبضة في الدقيقة، '
          '${widget.zoneLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.monitor_heart_outlined,
            title: widget.title,
            subtitle: widget.zoneLabel,
            iconColor: accent,
            trailing: _LiveDot(active: _controller.isAnimating),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                sukoonArInt(widget.bpm),
                style: context.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: accent,
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 5),
                child: Text(
                  'نبضة / دقيقة',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.history.length >= 2)
                SukoonModuleSparkline(
                  points: widget.history,
                  color: accent,
                  semanticLabel: 'اتجاه النبض مؤخرًا',
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Container(
            height: 74,
            decoration: ShapeDecoration(
              color: accent.withValues(alpha: 0.06),
              shape: const SukoonPetalBorder(radius: 16, seedRadius: 6),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? _) {
                  return CustomPaint(
                    size: const Size(double.infinity, 74),
                    painter: _EcgPainter(
                      phase: _controller.value,
                      color: accent,
                      seed: scheme.tertiary,
                      grid: scheme.outlineVariant.withValues(alpha: 0.5),
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: _HeartFact(
                  label: 'أثناء الراحة',
                  value: widget.restingBpm,
                ),
              ),
              Expanded(
                child: _HeartFact(label: 'الأدنى', value: widget.minBpm),
              ),
              Expanded(
                child: _HeartFact(label: 'الأعلى', value: widget.maxBpm),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? scheme.error : scheme.outline,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          active ? 'مباشر' : 'ثابت',
          style: context.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _HeartFact extends StatelessWidget {
  const _HeartFact({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      children: <Widget>[
        Text(
          value == null ? '—' : sukoonArInt(value!),
          style: context.textTheme.titleMedium?.copyWith(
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

/// Painted ECG trace: flat, small P bump, sharp QRS spike, T bump —
/// repeated and scrolled by [phase].
class _EcgPainter extends CustomPainter {
  const _EcgPainter({
    required this.phase,
    required this.color,
    required this.seed,
    required this.grid,
    required this.rtl,
  });

  final double phase;
  final Color color;
  final Color seed;
  final Color grid;
  final bool rtl;

  double _wave(double x) {
    // One beat spans x in [0,1).
    final double t = x - x.floorToDouble();
    double bump(double center, double width, double height) {
      final double d = (t - center) / width;
      return height * math.exp(-d * d);
    }

    return bump(0.18, 0.045, 0.16) // P wave
        -
        bump(0.335, 0.012, 0.18) // Q dip
        +
        bump(0.36, 0.014, 1.0) // R spike
        -
        bump(0.39, 0.013, 0.30) // S dip
        +
        bump(0.58, 0.06, 0.28); // T wave
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Faint grid.
    final Paint gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 0.7;
    for (double x = 0; x < size.width; x += 18) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 18) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final double midY = size.height * 0.62;
    final double amp = size.height * 0.46;
    const double beatsVisible = 3.2;
    final Path path = Path();
    final int steps = math.max(2, size.width.toInt());
    for (int i = 0; i <= steps; i++) {
      final double fx = i / steps;
      final double x = rtl ? size.width * (1 - fx) : size.width * fx;
      final double y =
          midY - _wave(fx * beatsVisible + phase * beatsVisible) * amp;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.18),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    // Seed dot at the leading edge.
    final double leadFx = 1.0;
    final double leadY =
        midY - _wave(leadFx * beatsVisible + phase * beatsVisible) * amp;
    canvas.drawCircle(
      Offset(rtl ? 4 : size.width - 4, leadY),
      3.2,
      Paint()..color = seed,
    );
  }

  @override
  bool shouldRepaint(_EcgPainter old) =>
      old.phase != phase || old.color != color || old.rtl != rtl;
}

/// متعقّب الماء — water tracker: tap a glass to fill/unfill, goal ring
/// summary, quick add/remove, gentle encouragement copy.
class SukoonHealthWaterTracker extends StatefulWidget {
  const SukoonHealthWaterTracker({
    super.key,
    this.initialGlasses = 0,
    this.goalGlasses = 8,
    this.glassMl = 250,
    this.title = 'ماء اليوم',
    this.onChanged,
  });

  final int initialGlasses;
  final int goalGlasses;
  final int glassMl;
  final String title;
  final ValueChanged<int>? onChanged;

  @override
  State<SukoonHealthWaterTracker> createState() =>
      _SukoonHealthWaterTrackerState();
}

class _SukoonHealthWaterTrackerState extends State<SukoonHealthWaterTracker> {
  late int _glasses;

  @override
  void initState() {
    super.initState();
    _glasses = widget.initialGlasses.clamp(0, widget.goalGlasses);
  }

  double get _fraction =>
      widget.goalGlasses <= 0 ? 0 : _glasses / widget.goalGlasses;

  String get _encouragement => switch (_fraction) {
    >= 1 => 'أكملت هدف الماء، جسمك ممتن',
    >= 0.75 => 'اقتربت جدًا، كوب أو اثنان ويكتمل اليوم',
    >= 0.4 => 'في المنتصف، واصل على مهل',
    > 0 => 'بداية طيبة، كوب آخر الآن؟',
    _ => 'ابدأ يومك بكوب ماء',
  };

  void _set(int value) {
    final int next = value.clamp(0, widget.goalGlasses);
    if (next == _glasses) {
      return;
    }
    setState(() => _glasses = next);
    widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color water = Color.lerp(scheme.primary, scheme.secondary, 0.35)!;
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title}: ${sukoonArInt(_glasses)} من '
          '${sukoonArInt(widget.goalGlasses)} أكواب',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.water_drop_outlined,
            title: widget.title,
            subtitle: _encouragement,
            iconColor: water,
            trailing: Text(
              '${sukoonArNum(_glasses * widget.glassMl / 1000, decimals: 2)} / '
              '${sukoonArNum(widget.goalGlasses * widget.glassMl / 1000, decimals: 1)} لتر',
              style: context.textTheme.titleSmall?.copyWith(
                color: water,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              SukoonModuleRing(
                value: _fraction,
                size: 84,
                strokeWidth: 9,
                color: water,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.water_drop_rounded, size: 20, color: water),
                    Text(
                      sukoonArPercent(_fraction),
                      style: context.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Wrap(
                  spacing: SukoonSpacing.xs,
                  runSpacing: SukoonSpacing.xs,
                  children: <Widget>[
                    for (int i = 0; i < widget.goalGlasses; i++)
                      _Glass(
                        filled: i < _glasses,
                        color: water,
                        index: i,
                        onTap: () => _set(i < _glasses ? i : i + 1),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: SukoonModuleAction(
                  label: 'أضف كوبًا',
                  icon: Icons.add_rounded,
                  onTap: _glasses >= widget.goalGlasses
                      ? null
                      : () => _set(_glasses + 1),
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: SukoonModuleAction(
                  label: 'تراجع',
                  icon: Icons.undo_rounded,
                  filled: false,
                  onTap: _glasses <= 0 ? null : () => _set(_glasses - 1),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({
    required this.filled,
    required this.color,
    required this.index,
    required this.onTap,
  });

  final bool filled;
  final Color color;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      button: true,
      selected: filled,
      label: 'كوب ${sukoonArInt(index + 1)}${filled ? '، ممتلئ' : ''}',
      child: SukoonPressable(
        onTap: onTap,
        child: SizedBox(
          width: 38,
          height: 48,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: filled ? 1 : 0),
            duration: sukoonModuleMotion(context),
            curve: SukoonMotion.travelCurve,
            builder: (BuildContext context, double t, Widget? _) {
              return CustomPaint(
                painter: _GlassPainter(
                  fill: t,
                  water: color,
                  outline: filled ? color : scheme.outline,
                  seed: scheme.tertiary,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter({
    required this.fill,
    required this.water,
    required this.outline,
    required this.seed,
  });

  final double fill;
  final Color water;
  final Color outline;
  final Color seed;

  Path _glassPath(Size size) {
    // Tapered tumbler with a petal-ish rounded base.
    return Path()
      ..moveTo(3, 2)
      ..lineTo(size.width - 3, 2)
      ..lineTo(size.width - 7, size.height - 6)
      ..quadraticBezierTo(
        size.width - 8,
        size.height - 1,
        size.width - 13,
        size.height - 1,
      )
      ..lineTo(13, size.height - 1)
      ..quadraticBezierTo(8, size.height - 1, 7, size.height - 6)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Path glass = _glassPath(size);
    canvas.save();
    canvas.clipPath(glass);
    if (fill > 0) {
      final double waterTop = size.height - (size.height - 8) * fill;
      final Path surface = Path()..moveTo(0, waterTop);
      // Gentle wave on the surface.
      for (double x = 0; x <= size.width; x += 4) {
        surface.lineTo(
          x,
          waterTop + math.sin(x / size.width * math.pi * 2) * 1.6,
        );
      }
      surface
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        surface,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              water.withValues(alpha: 0.55),
              water.withValues(alpha: 0.92),
            ],
          ).createShader(Offset.zero & size),
      );
      // A seed bubble.
      canvas.drawCircle(
        Offset(size.width * 0.62, size.height - 9),
        2.4,
        Paint()..color = seed.withValues(alpha: 0.85),
      );
    }
    canvas.restore();
    canvas.drawPath(
      glass,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..color = outline,
    );
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.fill != fill || old.water != water || old.outline != outline;
}

/// دواء مجدول — one scheduled medication dose.
class SukoonHealthMedication {
  const SukoonHealthMedication({
    required this.id,
    required this.name,
    required this.doseLabel,
    required this.timeLabel,
    this.instruction,
    this.taken = false,
    this.icon = Icons.medication_outlined,
  });

  final String id;
  final String name;
  final String doseLabel;
  final String timeLabel;
  final String? instruction;
  final bool taken;
  final IconData icon;

  SukoonHealthMedication copyWith({bool? taken}) => SukoonHealthMedication(
    id: id,
    name: name,
    doseLabel: doseLabel,
    timeLabel: timeLabel,
    instruction: instruction,
    taken: taken ?? this.taken,
    icon: icon,
  );
}

/// تذكيرات الأدوية — medication reminders list with taken toggles,
/// schedule times, progress summary and an all-done celebration state.
class SukoonHealthMedicationList extends StatefulWidget {
  const SukoonHealthMedicationList({
    super.key,
    required this.medications,
    this.title = 'أدوية اليوم',
    this.onToggled,
  });

  final List<SukoonHealthMedication> medications;
  final String title;
  final void Function(SukoonHealthMedication medication, bool taken)? onToggled;

  @override
  State<SukoonHealthMedicationList> createState() =>
      _SukoonHealthMedicationListState();
}

class _SukoonHealthMedicationListState
    extends State<SukoonHealthMedicationList> {
  late List<SukoonHealthMedication> _items;

  @override
  void initState() {
    super.initState();
    _items = List<SukoonHealthMedication>.of(widget.medications);
  }

  @override
  void didUpdateWidget(SukoonHealthMedicationList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.medications != widget.medications) {
      _items = List<SukoonHealthMedication>.of(widget.medications);
    }
  }

  int get _takenCount => _items.where((m) => m.taken).length;
  bool get _allTaken => _items.isNotEmpty && _takenCount == _items.length;

  void _toggle(int index, bool taken) {
    setState(() {
      _items[index] = _items[index].copyWith(taken: taken);
    });
    widget.onToggled?.call(_items[index], taken);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title}: أخذت ${sukoonArInt(_takenCount)} من '
          '${sukoonArInt(_items.length)} جرعات',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.medication_outlined,
            title: widget.title,
            subtitle: _allTaken
                ? 'كل جرعات اليوم اكتملت، صحتك بخير'
                : 'تبقّى ${sukoonArInt(_items.length - _takenCount)} '
                      'من جرعات اليوم',
            trailing: _allTaken
                ? Icon(
                    Icons.verified_outlined,
                    color: scheme.tertiary,
                    size: 24,
                  )
                : Text(
                    '${sukoonArInt(_takenCount)}/${sukoonArInt(_items.length)}',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonModuleBar(
            value: _items.isEmpty ? 0 : _takenCount / _items.length,
            semanticLabel: 'تقدّم جرعات اليوم',
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (_items.isEmpty)
            const SukoonModuleEmpty(
              message: 'لا أدوية مجدولة اليوم، يوم هادئ',
              icon: Icons.medication_outlined,
            )
          else
            for (int i = 0; i < _items.length; i++) ...<Widget>[
              _MedicationRow(
                medication: _items[i],
                onToggle: (bool v) => _toggle(i, v),
              ),
              if (i != _items.length - 1)
                Divider(
                  height: 1,
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
            ],
        ],
      ),
    );
  }
}

class _MedicationRow extends StatelessWidget {
  const _MedicationRow({required this.medication, required this.onToggle});

  final SukoonHealthMedication medication;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool taken = medication.taken;
    return Semantics(
      container: true,
      label:
          '${medication.name}، ${medication.doseLabel}، '
          'الساعة ${medication.timeLabel}، '
          '${taken ? 'تم أخذها' : 'لم تؤخذ بعد'}',
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
        child: Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: ShapeDecoration(
                color: taken
                    ? scheme.primaryContainer
                    : scheme.surfaceContainerLow,
                shape: const SukoonPetalBorder(radius: 15, seedRadius: 6),
              ),
              child: Icon(
                taken ? Icons.check_rounded : medication.icon,
                size: 21,
                color: taken
                    ? scheme.onPrimaryContainer
                    : scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    medication.name,
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: taken ? TextDecoration.lineThrough : null,
                      color: taken ? scheme.onSurfaceVariant : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    <String>[
                      medication.doseLabel,
                      if (medication.instruction != null)
                        medication.instruction!,
                    ].join(' · '),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: scheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    medication.timeLabel,
                    style: context.textTheme.labelMedium?.copyWith(
                      color: scheme.onTertiaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SukoonSpacing.xs),
            Semantics(
              label: 'أخذت ${medication.name}',
              toggled: taken,
              child: Switch(value: taken, onChanged: onToggle),
            ),
          ],
        ),
      ),
    );
  }
}

/// تصنيف مؤشر كتلة الجسم — BMI category with Arabic label and advice.
enum SukoonHealthBmiCategory {
  underweight('نحافة', 'وجبة إضافية غنية اليوم خطوة لطيفة'),
  healthy('وزن صحي', 'أنت في المنطقة الهادئة، واصل عاداتك'),
  overweight('زيادة وزن', 'مشي قصير بعد العشاء يصنع فرقًا'),
  obese('سمنة', 'خطوات صغيرة ثابتة، واستشر طبيبك بهدوء');

  const SukoonHealthBmiCategory(this.label, this.advice);

  final String label;
  final String advice;

  static SukoonHealthBmiCategory of(double bmi) => switch (bmi) {
    < 18.5 => SukoonHealthBmiCategory.underweight,
    < 25 => SukoonHealthBmiCategory.healthy,
    < 30 => SukoonHealthBmiCategory.overweight,
    _ => SukoonHealthBmiCategory.obese,
  };
}

/// حساب مؤشر كتلة الجسم — pure BMI math, exposed for reuse and tests.
abstract final class SukoonHealthBmi {
  /// BMI = kg / m².
  static double compute({required double heightCm, required double weightKg}) {
    if (heightCm <= 0) {
      return 0;
    }
    final double m = heightCm / 100;
    return weightKg / (m * m);
  }

  /// Healthy weight range (kg) for a height: BMI 18.5–24.9.
  static ({double minKg, double maxKg}) healthyRange(double heightCm) {
    final double m = heightCm / 100;
    return (minKg: 18.5 * m * m, maxKg: 24.9 * m * m);
  }
}

/// حاسبة مؤشر كتلة الجسم — height/weight sliders, live BMI value,
/// a segmented gauge with a seed needle, category and healthy range.
class SukoonHealthBmiCalculator extends StatefulWidget {
  const SukoonHealthBmiCalculator({
    super.key,
    this.initialHeightCm = 170,
    this.initialWeightKg = 70,
    this.title = 'مؤشر كتلة الجسم',
    this.onChanged,
  });

  final double initialHeightCm;
  final double initialWeightKg;
  final String title;
  final void Function(double heightCm, double weightKg, double bmi)? onChanged;

  @override
  State<SukoonHealthBmiCalculator> createState() =>
      _SukoonHealthBmiCalculatorState();
}

class _SukoonHealthBmiCalculatorState extends State<SukoonHealthBmiCalculator> {
  late double _heightCm;
  late double _weightKg;

  @override
  void initState() {
    super.initState();
    _heightCm = widget.initialHeightCm.clamp(120, 220);
    _weightKg = widget.initialWeightKg.clamp(30, 180);
  }

  double get _bmi =>
      SukoonHealthBmi.compute(heightCm: _heightCm, weightKg: _weightKg);

  void _emit() => widget.onChanged?.call(_heightCm, _weightKg, _bmi);

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final double bmi = _bmi;
    final SukoonHealthBmiCategory category = SukoonHealthBmiCategory.of(bmi);
    final ({double minKg, double maxKg}) range = SukoonHealthBmi.healthyRange(
      _heightCm,
    );
    final Color categoryColor = switch (category) {
      SukoonHealthBmiCategory.healthy => scheme.primary,
      SukoonHealthBmiCategory.underweight => scheme.secondary,
      SukoonHealthBmiCategory.overweight => scheme.tertiary,
      SukoonHealthBmiCategory.obese => scheme.error,
    };
    return SukoonModuleCard(
      semanticLabel:
          '${widget.title}: ${sukoonArNum(bmi, decimals: 1)}، '
          '${category.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SukoonModuleHeader(
            icon: Icons.monitor_weight_outlined,
            title: widget.title,
            subtitle: category.advice,
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                sukoonArNum(bmi, decimals: 1),
                style: context.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: categoryColor,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 5),
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: SukoonSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    category.label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: categoryColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const SukoonSeedDot(size: 8),
            ],
          ),
          const SizedBox(height: SukoonSpacing.sm),
          _BmiGauge(bmi: bmi, scheme: scheme),
          const SizedBox(height: SukoonSpacing.md),
          SukoonModuleSliderRow(
            icon: Icons.height_rounded,
            label: 'الطول',
            valueLabel: '${sukoonArInt(_heightCm.round())} سم',
            value: _heightCm,
            min: 120,
            max: 220,
            divisions: 100,
            onChanged: (double v) {
              setState(() => _heightCm = v);
              _emit();
            },
          ),
          SukoonModuleSliderRow(
            icon: Icons.monitor_weight_outlined,
            label: 'الوزن',
            valueLabel: '${sukoonArNum(_weightKg, decimals: 1)} كجم',
            value: _weightKg,
            min: 30,
            max: 180,
            divisions: 300,
            color: scheme.tertiary,
            onChanged: (double v) {
              setState(() => _weightKg = v);
              _emit();
            },
          ),
          const SizedBox(height: SukoonSpacing.xs),
          SukoonModuleInfoRow(
            icon: Icons.favorite_outline_rounded,
            label: 'الوزن الصحي لطولك',
            value:
                '${sukoonArNum(range.minKg, decimals: 1)} – '
                '${sukoonArNum(range.maxKg, decimals: 1)} كجم',
            bold: true,
          ),
        ],
      ),
    );
  }
}

/// Segmented BMI gauge (14 → 40) with a seed needle; RTL aware.
class _BmiGauge extends StatelessWidget {
  const _BmiGauge({required this.bmi, required this.scheme});

  final double bmi;
  final ColorScheme scheme;

  static const double _min = 14;
  static const double _max = 40;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final List<({double from, double to, Color color, String label})> segments =
        <({double from, double to, Color color, String label})>[
          (
            from: 14,
            to: 18.5,
            color: scheme.secondary.withValues(alpha: 0.65),
            label: 'نحافة',
          ),
          (from: 18.5, to: 25, color: scheme.primary, label: 'صحي'),
          (from: 25, to: 30, color: scheme.tertiary, label: 'زيادة'),
          (from: 30, to: 40, color: scheme.error, label: 'سمنة'),
        ];
    return Semantics(
      container: true,
      label: 'مقياس مؤشر كتلة الجسم: ${sukoonArNum(bmi, decimals: 1)}',
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: _min, end: bmi.clamp(_min, _max)),
        duration: sukoonModuleMotion(context),
        curve: SukoonMotion.travelCurve,
        builder: (BuildContext context, double value, Widget? _) {
          final double fraction = (value - _min) / (_max - _min);
          return Column(
            children: <Widget>[
              SizedBox(
                height: 26,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      top: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Row(
                          children: <Widget>[
                            for (final segment in segments)
                              Expanded(
                                flex: ((segment.to - segment.from) * 10)
                                    .round(),
                                child: Container(
                                  height: 12,
                                  color: segment.color.withValues(alpha: 0.85),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Needle positioned by fraction along the bar.
                    LayoutBuilder(
                      builder:
                          (BuildContext context, BoxConstraints constraints) {
                            final double x = rtl
                                ? constraints.maxWidth * (1 - fraction)
                                : constraints.maxWidth * fraction;
                            return Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                Positioned(
                                  left: x - 9,
                                  top: 0,
                                  child: Column(
                                    children: <Widget>[
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: scheme.surfaceContainerLowest,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: scheme.tertiary,
                                            width: 2.4,
                                          ),
                                        ),
                                        child: Center(
                                          child: SukoonSeedDot(
                                            size: 6,
                                            color: scheme.tertiary,
                                          ),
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
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  for (final segment in segments)
                    Expanded(
                      flex: ((segment.to - segment.from) * 10).round(),
                      child: Text(
                        segment.label,
                        textAlign: TextAlign.center,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
