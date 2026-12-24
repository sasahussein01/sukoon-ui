// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 data-viz: heatmap calendar, funnel, radar, treemap bars,
// candlestick, waterfall and bullet charts. All CustomPainter-based,
// animated on mount (reduced-motion aware), theme-token coloured, and
// each carries an Arabic semantics summary of its data.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../colors.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_tokens.dart';

String _arNum(num v) {
  final String s = v == v.roundToDouble()
      ? v.round().toString()
      : v.toStringAsFixed(1);
  return s.replaceAllMapped(
    RegExp('[0-9]'),
    (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
  );
}

/// غلاف رسم متحرك — animated chart shell (mount tween + semantics).
class _AnimatedChart extends StatefulWidget {
  const _AnimatedChart({
    required this.height,
    required this.semanticsLabel,
    required this.painterBuilder,
  });

  final double height;
  final String semanticsLabel;
  final CustomPainter Function(double progress) painterBuilder;

  @override
  State<_AnimatedChart> createState() => _AnimatedChartState();
}

class _AnimatedChartState extends State<_AnimatedChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _c,
          builder: (BuildContext context, _) => CustomPaint(
            painter: widget.painterBuilder(
              SukoonMotion.bloomCurve.transform(_c.value.clamp(0.0, 1.0)),
            ),
          ),
        ),
      ),
    );
  }
}

List<Color> _palette(BuildContext context) {
  final colors = context.colors;
  return <Color>[
    colors.primary,
    colors.secondary,
    colors.tertiary,
    const Color(0xFFD97A2B),
    const Color(0xFF7A5EA8),
    const Color(0xFF3E7CB1),
    const Color(0xFFB14E6B),
  ];
}

// ---------------------------------------------------------------------------
// Heatmap calendar
// ---------------------------------------------------------------------------

/// يوم في خريطة حرارية — one heatmap day cell.
class SukoonHeatmapDay {
  const SukoonHeatmapDay({required this.date, required this.value});

  final DateTime date;

  /// القيمة (٠ = لا نشاط) — activity value (0 = none).
  final double value;
}

/// خريطة حرارية تقويمية — contribution-style heatmap calendar.
///
/// Weeks run as columns (RTL: newest at the start edge), intensity maps
/// to the primary colour ramp, today gets a seed ring. Tap a cell via
/// [onDayTap] (hit-testing is column/row based).
class SukoonHeatmapCalendar extends StatelessWidget {
  const SukoonHeatmapCalendar({
    super.key,
    required this.days,
    this.height = 150,
    this.onDayTap,
  });

  /// الأيام مرتبة زمنيًا — days in chronological order.
  final List<SukoonHeatmapDay> days;
  final double height;
  final ValueChanged<SukoonHeatmapDay>? onDayTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final double maxV = days.fold<double>(
      0,
      (double m, SukoonHeatmapDay d) => math.max(m, d.value),
    );
    final int active = days.where((SukoonHeatmapDay d) => d.value > 0).length;
    final int weeks = (days.length / 7).ceil();
    return GestureDetector(
      onTapUp: onDayTap == null
          ? null
          : (TapUpDetails details) {
              final RenderBox box = context.findRenderObject()! as RenderBox;
              final double cellW = box.size.width / math.max(weeks, 1);
              final double cellH = height / 7;
              final bool rtl = Directionality.of(context) == TextDirection.rtl;
              int col = (details.localPosition.dx / cellW).floor();
              if (rtl) col = weeks - 1 - col;
              final int row = (details.localPosition.dy / cellH).floor();
              final int index = col * 7 + row;
              if (index >= 0 && index < days.length) onDayTap!(days[index]);
            },
      child: _AnimatedChart(
        height: height,
        semanticsLabel:
            'خريطة نشاط: $active يوم نشط من ${days.length}، '
            'الأعلى ${_arNum(maxV)}',
        painterBuilder: (double p) => _HeatmapPainter(
          days: days,
          maxValue: maxV == 0 ? 1 : maxV,
          progress: p,
          base: colors.primary,
          empty: colors.surfaceContainerHighest,
          seed: colors.secondary,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  const _HeatmapPainter({
    required this.days,
    required this.maxValue,
    required this.progress,
    required this.base,
    required this.empty,
    required this.seed,
    required this.rtl,
  });

  final List<SukoonHeatmapDay> days;
  final double maxValue;
  final double progress;
  final Color base;
  final Color empty;
  final Color seed;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    final int weeks = (days.length / 7).ceil();
    final double cellW = size.width / weeks;
    final double cellH = size.height / 7;
    final double cell = math.min(cellW, cellH);
    final DateTime now = DateTime.now();
    for (int i = 0; i < days.length; i++) {
      final int col = i ~/ 7;
      final int row = i % 7;
      final int drawCol = rtl ? weeks - 1 - col : col;
      final double reveal = (progress * days.length - i).clamp(0.0, 1.0);
      if (reveal <= 0) continue;
      final double intensity = (days[i].value / maxValue).clamp(0.0, 1.0);
      final Color color = days[i].value <= 0
          ? empty
          : Color.lerp(empty, base, 0.25 + intensity * 0.75)!;
      final double inset = 1.5 + (1 - reveal) * cell * 0.3;
      final Rect rect = Rect.fromLTWH(
        drawCol * cellW + inset,
        row * cellH + inset,
        cellW - inset * 2,
        cellH - inset * 2,
      );
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: Radius.circular(cell * 0.28),
          topRight: Radius.circular(cell * 0.28),
          bottomRight: Radius.circular(cell * 0.28),
          bottomLeft: Radius.circular(cell * 0.1),
        ),
        Paint()..color = color.withValues(alpha: reveal),
      );
      final DateTime d = days[i].date;
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        canvas.drawCircle(rect.center, cell * 0.16, Paint()..color = seed);
      }
    }
  }

  @override
  bool shouldRepaint(_HeatmapPainter old) =>
      old.progress != progress || old.days != days || old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Funnel chart
// ---------------------------------------------------------------------------

/// مرحلة قمع — one funnel stage.
class SukoonFunnelStage {
  const SukoonFunnelStage({required this.label, required this.value});

  final String label;
  final double value;
}

/// رسم قمعي — funnel chart with conversion percentages between stages.
class SukoonFunnelChart extends StatelessWidget {
  const SukoonFunnelChart({super.key, required this.stages, this.height = 240});

  final List<SukoonFunnelStage> stages;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<Color> palette = _palette(context);
    final String summary = stages
        .map((SukoonFunnelStage s) => '${s.label} ${_arNum(s.value)}')
        .join('، ');
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _AnimatedChart(
          height: height,
          semanticsLabel: 'رسم قمعي: $summary',
          painterBuilder: (double p) => _FunnelPainter(
            stages: stages,
            progress: p,
            palette: palette,
            labelColor: context.colors.onSurface,
            textDirection: Directionality.of(context),
          ),
        ),
      ],
    );
  }
}

class _FunnelPainter extends CustomPainter {
  const _FunnelPainter({
    required this.stages,
    required this.progress,
    required this.palette,
    required this.labelColor,
    required this.textDirection,
  });

  final List<SukoonFunnelStage> stages;
  final double progress;
  final List<Color> palette;
  final Color labelColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (stages.isEmpty) return;
    final double maxV = stages.first.value == 0 ? 1 : stages.first.value;
    final double rowH = size.height / stages.length;
    for (int i = 0; i < stages.length; i++) {
      final double frac = (stages[i].value / maxV).clamp(0.04, 1.0);
      final double nextFrac = i + 1 < stages.length
          ? (stages[i + 1].value / maxV).clamp(0.04, 1.0)
          : frac * 0.82;
      final double wTop = size.width * 0.92 * frac * progress;
      final double wBottom = size.width * 0.92 * nextFrac * progress;
      final double cx = size.width / 2;
      final double y = i * rowH;
      final Path path = Path()
        ..moveTo(cx - wTop / 2, y + 2)
        ..lineTo(cx + wTop / 2, y + 2)
        ..lineTo(cx + wBottom / 2, y + rowH - 2)
        ..lineTo(cx - wBottom / 2, y + rowH - 2)
        ..close();
      canvas.drawPath(
        path,
        Paint()..color = palette[i % palette.length].withValues(alpha: 0.9),
      );
      final double pct = stages.first.value == 0
          ? 0
          : stages[i].value / stages.first.value * 100;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text:
              '${stages[i].label}  ${_arNum(stages[i].value)} '
              '(${_arNum(pct.round())}٪)',
          style: const TextStyle(
            fontFamily: 'SukoonArabic',
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: textDirection,
      )..layout(maxWidth: size.width);
      if (tp.width <= wBottom - 8) {
        tp.paint(
          canvas,
          Offset(cx - tp.width / 2, y + rowH / 2 - tp.height / 2),
        );
      } else {
        // Narrow segment: label beside the funnel in label colour so it
        // stays readable instead of white-on-card.
        final TextPainter side = TextPainter(
          text: TextSpan(
            text:
                '${stages[i].label}  ${_arNum(stages[i].value)} '
                '(${_arNum(pct.round())}٪)',
            style: TextStyle(
              fontFamily: 'SukoonArabic',
              color: labelColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: textDirection,
        )..layout(maxWidth: size.width);
        final double sx = textDirection == TextDirection.rtl
            ? (cx - wTop / 2 - side.width - 10).clamp(0.0, size.width)
            : (cx + wTop / 2 + 10).clamp(0.0, size.width - side.width);
        side.paint(canvas, Offset(sx, y + rowH / 2 - side.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_FunnelPainter old) =>
      old.progress != progress || old.stages != stages;
}

// ---------------------------------------------------------------------------
// Radar chart
// ---------------------------------------------------------------------------

/// محور رادار — one radar axis with a 0…1 value.
class SukoonRadarAxis {
  const SukoonRadarAxis({required this.label, required this.value});

  final String label;

  /// ٠–١ — normalized value.
  final double value;
}

/// رسم راداري — radar / spider chart with petal-soft polygon + seed dots.
class SukoonRadarChart extends StatelessWidget {
  const SukoonRadarChart({
    super.key,
    required this.axes,
    this.compareAxes,
    this.height = 260,
  });

  final List<SukoonRadarAxis> axes;

  /// سلسلة مقارنة اختيارية — optional comparison series (same length).
  final List<SukoonRadarAxis>? compareAxes;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String summary = axes
        .map(
          (SukoonRadarAxis a) =>
              '${a.label} ${_arNum((a.value * 100).round())}٪',
        )
        .join('، ');
    return _AnimatedChart(
      height: height,
      semanticsLabel: 'رسم راداري: $summary',
      painterBuilder: (double p) => _RadarPainter(
        axes: axes,
        compare: compareAxes,
        progress: p,
        primary: colors.primary,
        secondary: colors.secondary,
        grid: colors.outlineVariant,
        labelColor: colors.onSurfaceVariant,
        textDirection: Directionality.of(context),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.axes,
    required this.compare,
    required this.progress,
    required this.primary,
    required this.secondary,
    required this.grid,
    required this.labelColor,
    required this.textDirection,
  });

  final List<SukoonRadarAxis> axes;
  final List<SukoonRadarAxis>? compare;
  final double progress;
  final Color primary;
  final Color secondary;
  final Color grid;
  final Color labelColor;
  final TextDirection textDirection;

  Offset _point(Offset center, double radius, int i, double value) {
    final double angle = -math.pi / 2 + i * 2 * math.pi / axes.length;
    return center + Offset(math.cos(angle), math.sin(angle)) * radius * value;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (axes.length < 3) return;
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 - 34;
    // Grid rings.
    for (int ring = 1; ring <= 4; ring++) {
      final Path path = Path();
      for (int i = 0; i < axes.length; i++) {
        final Offset pt = _point(center, radius, i, ring / 4);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = grid.withValues(alpha: 0.7),
      );
    }
    // Spokes + labels.
    for (int i = 0; i < axes.length; i++) {
      canvas.drawLine(
        center,
        _point(center, radius, i, 1),
        Paint()
          ..strokeWidth = 1
          ..color = grid.withValues(alpha: 0.7),
      );
      final Offset labelPt = _point(center, radius + 18, i, 1);
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: axes[i].label,
          style: TextStyle(
            fontFamily: 'SukoonArabic',
            color: labelColor,
            fontSize: 12,
          ),
        ),
        textDirection: textDirection,
      )..layout();
      tp.paint(canvas, labelPt - Offset(tp.width / 2, tp.height / 2));
    }
    void series(List<SukoonRadarAxis> data, Color color, bool fill) {
      final Path path = Path();
      for (int i = 0; i < axes.length; i++) {
        final Offset pt = _point(
          center,
          radius,
          i,
          data[i].value.clamp(0.0, 1.0) * progress,
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      if (fill) {
        canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.22));
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
      for (int i = 0; i < axes.length; i++) {
        canvas.drawCircle(
          _point(center, radius, i, data[i].value.clamp(0.0, 1.0) * progress),
          4,
          Paint()..color = color,
        );
      }
    }

    if (compare != null && compare!.length == axes.length) {
      series(compare!, secondary, false);
    }
    series(axes, primary, true);
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.progress != progress || old.axes != axes || old.compare != compare;
}

// ---------------------------------------------------------------------------
// Treemap bars
// ---------------------------------------------------------------------------

/// عنصر خريطة شجرية — one treemap item.
class SukoonTreemapItem {
  const SukoonTreemapItem({required this.label, required this.value});

  final String label;
  final double value;
}

/// أشرطة خريطة شجرية — squarified-lite treemap (proportional tiles).
class SukoonTreemapBars extends StatelessWidget {
  const SukoonTreemapBars({super.key, required this.items, this.height = 220});

  final List<SukoonTreemapItem> items;
  final double height;

  @override
  Widget build(BuildContext context) {
    final List<Color> palette = _palette(context);
    final double total = items.fold<double>(
      0,
      (double s, SukoonTreemapItem i) => s + i.value,
    );
    final String summary = items
        .map((SukoonTreemapItem i) => '${i.label} ${_arNum(i.value)}')
        .join('، ');
    return _AnimatedChart(
      height: height,
      semanticsLabel: 'خريطة نسبية، المجموع ${_arNum(total)}: $summary',
      painterBuilder: (double p) => _TreemapPainter(
        items: items,
        progress: p,
        palette: palette,
        textDirection: Directionality.of(context),
      ),
    );
  }
}

class _TreemapPainter extends CustomPainter {
  const _TreemapPainter({
    required this.items,
    required this.progress,
    required this.palette,
    required this.textDirection,
  });

  final List<SukoonTreemapItem> items;
  final double progress;
  final List<Color> palette;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;
    final List<SukoonTreemapItem> sorted = List<SukoonTreemapItem>.of(items)
      ..sort(
        (SukoonTreemapItem a, SukoonTreemapItem b) =>
            b.value.compareTo(a.value),
      );
    final double total = sorted.fold<double>(
      0,
      (double s, SukoonTreemapItem i) => s + i.value,
    );
    if (total <= 0) return;
    // Simple slice-and-dice: alternate split direction by remaining aspect.
    void layout(List<SukoonTreemapItem> list, Rect rect, int colorOffset) {
      if (list.isEmpty || rect.width < 4 || rect.height < 4) return;
      if (list.length == 1) {
        _tile(canvas, list.first, rect, colorOffset, total);
        return;
      }
      final double sum = list.fold<double>(
        0,
        (double s, SukoonTreemapItem i) => s + i.value,
      );
      // Find a split near half.
      double acc = 0;
      int split = 1;
      for (int i = 0; i < list.length - 1; i++) {
        acc += list[i].value;
        split = i + 1;
        if (acc >= sum / 2) break;
      }
      final double frac = acc / sum;
      if (rect.width >= rect.height) {
        final double w = rect.width * frac;
        layout(
          list.sublist(0, split),
          Rect.fromLTWH(rect.left, rect.top, w, rect.height),
          colorOffset,
        );
        layout(
          list.sublist(split),
          Rect.fromLTWH(rect.left + w, rect.top, rect.width - w, rect.height),
          colorOffset + split,
        );
      } else {
        final double h = rect.height * frac;
        layout(
          list.sublist(0, split),
          Rect.fromLTWH(rect.left, rect.top, rect.width, h),
          colorOffset,
        );
        layout(
          list.sublist(split),
          Rect.fromLTWH(rect.left, rect.top + h, rect.width, rect.height - h),
          colorOffset + split,
        );
      }
    }

    layout(sorted, Offset.zero & size, 0);
  }

  void _tile(
    Canvas canvas,
    SukoonTreemapItem item,
    Rect rect,
    int colorIndex,
    double total,
  ) {
    final Rect r = rect.deflate(2);
    if (r.width <= 0 || r.height <= 0) return;
    final double grow = progress;
    final Rect grown = Rect.fromCenter(
      center: r.center,
      width: r.width * grow,
      height: r.height * grow,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        grown,
        topLeft: const Radius.circular(12),
        topRight: const Radius.circular(12),
        bottomRight: const Radius.circular(12),
        bottomLeft: const Radius.circular(4),
      ),
      Paint()
        ..color = palette[colorIndex % palette.length].withValues(alpha: 0.88),
    );
    if (r.width > 56 && r.height > 36 && progress > 0.7) {
      final double pct = item.value / total * 100;
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: '${item.label}\n${_arNum(pct.round())}٪',
          style: const TextStyle(
            fontFamily: 'SukoonArabic',
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        textDirection: textDirection,
        textAlign: TextAlign.center,
      )..layout(maxWidth: r.width - 8);
      tp.paint(canvas, r.center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_TreemapPainter old) =>
      old.progress != progress || old.items != items;
}

// ---------------------------------------------------------------------------
// Candlestick chart
// ---------------------------------------------------------------------------

/// شمعة سعر — one OHLC candle.
class SukoonCandle {
  const SukoonCandle({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.label,
  });

  final double open;
  final double high;
  final double low;
  final double close;
  final String? label;

  /// هل صاعدة — close above open.
  bool get isUp => close >= open;
}

/// رسم شموع أسعار — candlestick chart with grid + last-price seed line.
class SukoonCandlestickChart extends StatelessWidget {
  const SukoonCandlestickChart({
    super.key,
    required this.candles,
    this.height = 240,
  });

  final List<SukoonCandle> candles;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String summary = candles.isEmpty
        ? 'لا بيانات'
        : 'آخر سعر ${_arNum(candles.last.close)}، '
              '${candles.last.isUp ? 'صاعد' : 'هابط'}، '
              '${candles.length} شمعة';
    return _AnimatedChart(
      height: height,
      semanticsLabel: 'رسم شموع: $summary',
      painterBuilder: (double p) => _CandlePainter(
        candles: candles,
        progress: p,
        up: colors.primary,
        down: colors.error,
        grid: colors.outlineVariant,
        seed: colors.secondary,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  const _CandlePainter({
    required this.candles,
    required this.progress,
    required this.up,
    required this.down,
    required this.grid,
    required this.seed,
    required this.rtl,
  });

  final List<SukoonCandle> candles;
  final double progress;
  final Color up;
  final Color down;
  final Color grid;
  final Color seed;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;
    double lo = candles.first.low, hi = candles.first.high;
    for (final SukoonCandle c in candles) {
      lo = math.min(lo, c.low);
      hi = math.max(hi, c.high);
    }
    final double pad = (hi - lo) * 0.08 + 0.001;
    lo -= pad;
    hi += pad;
    double y(double v) => size.height - (v - lo) / (hi - lo) * size.height;
    // Grid lines.
    for (int i = 0; i <= 4; i++) {
      final double gy = size.height * i / 4;
      canvas.drawLine(
        Offset(0, gy),
        Offset(size.width, gy),
        Paint()
          ..strokeWidth = 1
          ..color = grid.withValues(alpha: 0.55),
      );
    }
    final double slot = size.width / candles.length;
    final double bodyW = math.min(slot * 0.58, 22);
    for (int i = 0; i < candles.length; i++) {
      final SukoonCandle c = candles[i];
      final int drawI = rtl ? candles.length - 1 - i : i;
      final double cx = slot * drawI + slot / 2;
      final double reveal = (progress * candles.length - i).clamp(0.0, 1.0);
      if (reveal <= 0) continue;
      final Color color = c.isUp ? up : down;
      canvas.drawLine(
        Offset(cx, y(c.high)),
        Offset(cx, y(c.low)),
        Paint()
          ..strokeWidth = 1.6
          ..color = color.withValues(alpha: reveal),
      );
      final double top = y(math.max(c.open, c.close));
      final double bottom = y(math.min(c.open, c.close));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            cx - bodyW / 2,
            top,
            cx + bodyW / 2,
            math.max(bottom, top + 2),
          ),
          const Radius.circular(3),
        ),
        Paint()..color = color.withValues(alpha: 0.9 * reveal),
      );
    }
    // Last price dashed seed line.
    final double lastY = y(candles.last.close);
    final Paint dash = Paint()
      ..strokeWidth = 1.4
      ..color = seed.withValues(alpha: 0.8 * progress);
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(Offset(x, lastY), Offset(x + 6, lastY), dash);
    }
    canvas.drawCircle(
      Offset(rtl ? 6 : size.width - 6, lastY),
      4,
      Paint()..color = seed,
    );
  }

  @override
  bool shouldRepaint(_CandlePainter old) =>
      old.progress != progress || old.candles != candles || old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Waterfall chart
// ---------------------------------------------------------------------------

/// خطوة شلال — one waterfall step (delta; first is usually the total base).
class SukoonWaterfallStep {
  const SukoonWaterfallStep({
    required this.label,
    required this.delta,
    this.isTotal = false,
  });

  final String label;

  /// التغيّر (موجب/سالب) — signed change.
  final double delta;

  /// عمود مجموع — total column (absolute value, resets the running sum).
  final bool isTotal;
}

/// رسم شلالي — waterfall chart with connector lines.
class SukoonWaterfallChart extends StatelessWidget {
  const SukoonWaterfallChart({
    super.key,
    required this.steps,
    this.height = 240,
  });

  final List<SukoonWaterfallStep> steps;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    double running = 0;
    for (final SukoonWaterfallStep s in steps) {
      running = s.isTotal ? s.delta : running + s.delta;
    }
    return _AnimatedChart(
      height: height,
      semanticsLabel:
          'رسم شلالي: ${steps.length} خطوة، '
          'الناتج النهائي ${_arNum(running)}',
      painterBuilder: (double p) => _WaterfallPainter(
        steps: steps,
        progress: p,
        up: colors.primary,
        down: colors.error,
        total: colors.tertiary,
        grid: colors.outlineVariant,
        labelColor: colors.onSurfaceVariant,
        textDirection: Directionality.of(context),
      ),
    );
  }
}

class _WaterfallPainter extends CustomPainter {
  const _WaterfallPainter({
    required this.steps,
    required this.progress,
    required this.up,
    required this.down,
    required this.total,
    required this.grid,
    required this.labelColor,
    required this.textDirection,
  });

  final List<SukoonWaterfallStep> steps;
  final double progress;
  final Color up;
  final Color down;
  final Color total;
  final Color grid;
  final Color labelColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (steps.isEmpty) return;
    // Running ranges per step.
    final List<({double from, double to})> ranges =
        <({double from, double to})>[];
    double running = 0;
    double lo = 0, hi = 0;
    for (final SukoonWaterfallStep s in steps) {
      final double from = s.isTotal ? 0 : running;
      final double to = s.isTotal ? s.delta : running + s.delta;
      ranges.add((from: from, to: to));
      running = to;
      lo = math.min(lo, math.min(from, to));
      hi = math.max(hi, math.max(from, to));
    }
    final double pad = (hi - lo) * 0.12 + 0.001;
    lo -= pad;
    hi += pad;
    const double labelH = 20;
    final double chartH = size.height - labelH;
    double y(double v) => chartH - (v - lo) / (hi - lo) * chartH;
    final bool rtl = textDirection == TextDirection.rtl;
    final double slot = size.width / steps.length;
    final double barW = math.min(slot * 0.56, 44);
    Offset? prevTopEnd;
    for (int i = 0; i < steps.length; i++) {
      final int drawI = rtl ? steps.length - 1 - i : i;
      final double cx = slot * drawI + slot / 2;
      final ({double from, double to}) r = ranges[i];
      final double reveal = (progress * steps.length - i).clamp(0.0, 1.0);
      final double animatedTo = r.from + (r.to - r.from) * reveal;
      final double top = y(math.max(r.from, animatedTo));
      final double bottom = y(math.min(r.from, animatedTo));
      final Color color = steps[i].isTotal
          ? total
          : steps[i].delta >= 0
          ? up
          : down;
      // Connector from previous column end.
      if (prevTopEnd != null) {
        canvas.drawLine(
          prevTopEnd,
          Offset(cx + (rtl ? barW / 2 : -barW / 2), y(r.from)),
          Paint()
            ..strokeWidth = 1.2
            ..color = grid,
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(
            cx - barW / 2,
            top,
            cx + barW / 2,
            math.max(bottom, top + 3),
          ),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
          bottomRight: const Radius.circular(8),
          bottomLeft: const Radius.circular(3),
        ),
        Paint()..color = color.withValues(alpha: 0.9),
      );
      prevTopEnd = Offset(cx + (rtl ? -barW / 2 : barW / 2), y(r.to));
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: steps[i].label,
          style: TextStyle(
            fontFamily: 'SukoonArabic',
            color: labelColor,
            fontSize: 11,
          ),
        ),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: slot - 4);
      tp.paint(canvas, Offset(cx - tp.width / 2, chartH + 4));
    }
    // Zero line.
    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..strokeWidth = 1
        ..color = grid,
    );
  }

  @override
  bool shouldRepaint(_WaterfallPainter old) =>
      old.progress != progress || old.steps != steps;
}

// ---------------------------------------------------------------------------
// Bullet chart
// ---------------------------------------------------------------------------

/// بيان رصاصة — one bullet datum (value vs target over qualitative bands).
class SukoonBulletDatum {
  const SukoonBulletDatum({
    required this.label,
    required this.value,
    required this.target,
    required this.max,
    this.bands = const <double>[0.5, 0.75, 1.0],
  });

  final String label;
  final double value;
  final double target;
  final double max;

  /// حدود النطاقات النوعية كنسب — qualitative band edges as fractions.
  final List<double> bands;
}

/// رسم رصاصة — bullet chart rows (value bar, target tick, band backdrop).
class SukoonBulletChart extends StatelessWidget {
  const SukoonBulletChart({super.key, required this.data});

  final List<SukoonBulletDatum> data;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String summary = data
        .map(
          (SukoonBulletDatum d) =>
              '${d.label} ${_arNum(d.value)} من هدف ${_arNum(d.target)}',
        )
        .join('، ');
    return _AnimatedChart(
      height: data.length * 52.0,
      semanticsLabel: 'رسم أهداف: $summary',
      painterBuilder: (double p) => _BulletPainter(
        data: data,
        progress: p,
        bar: colors.primary,
        target: colors.secondary,
        bandColors: <Color>[
          colors.surfaceContainerHighest,
          colors.surfaceContainerHigh,
          colors.surfaceContainer,
        ],
        labelColor: colors.onSurface,
        mutedColor: colors.onSurfaceVariant,
        textDirection: Directionality.of(context),
      ),
    );
  }
}

class _BulletPainter extends CustomPainter {
  const _BulletPainter({
    required this.data,
    required this.progress,
    required this.bar,
    required this.target,
    required this.bandColors,
    required this.labelColor,
    required this.mutedColor,
    required this.textDirection,
  });

  final List<SukoonBulletDatum> data;
  final double progress;
  final Color bar;
  final Color target;
  final List<Color> bandColors;
  final Color labelColor;
  final Color mutedColor;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final bool rtl = textDirection == TextDirection.rtl;
    const double labelW = 92;
    const double rowH = 52;
    final double chartW = size.width - labelW - 8;
    final double chartX = rtl ? 8 : labelW;
    for (int i = 0; i < data.length; i++) {
      final SukoonBulletDatum d = data[i];
      final double y = i * rowH;
      // Label.
      final TextPainter label = TextPainter(
        text: TextSpan(
          text: d.label,
          style: TextStyle(
            fontFamily: 'SukoonArabic',
            color: labelColor,
            fontSize: 13,
          ),
        ),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: labelW - 8);
      label.paint(canvas, Offset(rtl ? size.width - label.width : 0, y + 6));
      final TextPainter value = TextPainter(
        text: TextSpan(
          text: '${_arNum(d.value)} / ${_arNum(d.target)}',
          style: TextStyle(
            fontFamily: 'SukoonArabic',
            color: mutedColor,
            fontSize: 11,
          ),
        ),
        textDirection: textDirection,
      )..layout(maxWidth: labelW - 8);
      value.paint(canvas, Offset(rtl ? size.width - value.width : 0, y + 26));
      // Bands (widest first).
      final List<double> bands = List<double>.of(d.bands)..sort();
      for (int b = bands.length - 1; b >= 0; b--) {
        final double w = chartW * bands[b].clamp(0.0, 1.0);
        final double x = rtl ? chartX + chartW - w : chartX;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y + 10, w, 22),
            const Radius.circular(8),
          ),
          Paint()..color = bandColors[b % bandColors.length],
        );
      }
      // Value bar.
      final double vw = chartW * (d.value / d.max).clamp(0.0, 1.0) * progress;
      final double vx = rtl ? chartX + chartW - vw : chartX;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(vx, y + 15, vw, 12),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
          bottomRight: const Radius.circular(6),
          bottomLeft: const Radius.circular(2),
        ),
        Paint()..color = bar,
      );
      // Target tick + seed dot.
      final double tx = rtl
          ? chartX + chartW * (1 - (d.target / d.max).clamp(0.0, 1.0))
          : chartX + chartW * (d.target / d.max).clamp(0.0, 1.0);
      canvas.drawLine(
        Offset(tx, y + 6),
        Offset(tx, y + 36),
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = target,
      );
      canvas.drawCircle(Offset(tx, y + 21), 4.5, Paint()..color = target);
    }
  }

  @override
  bool shouldRepaint(_BulletPainter old) =>
      old.progress != progress || old.data != data;
}
