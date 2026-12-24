// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../app/sukoon_app.dart';
import '../sukoon_tokens.dart';

/// Sukoon Charts — original, animated data visualization in the Sukoon
/// material: calm sage-teal strokes, a golden seed dot marking the active
/// value, petal-corner bars, and Seed Bloom draw-in motion.
///
/// Everything is pure [CustomPainter] — no chart package, no new
/// dependencies. Colors default to the active theme's [ColorScheme]
/// (primary for the series, tertiary/gold for the seed), so every chart
/// follows presets, seed colors, and dark mode automatically.
///
/// Arabic RTL first: in a right-to-left [Directionality] the line and bar
/// charts mirror their time axis (the first point starts at the right,
/// where Arabic reading begins). All labels are passed in by the caller,
/// so charts speak any language. When the OS asks to reduce motion
/// ([MediaQueryData.disableAnimations]) every chart renders its final
/// state immediately, with no animation.
///
/// ```dart
/// SukoonLineChart(
///   points: const [
///     SukoonChartPoint(value: 12, label: 'السبت'),
///     SukoonChartPoint(value: 19, label: 'الأحد'),
///     SukoonChartPoint(value: 15, label: 'الاثنين'),
///   ],
/// )
/// ```

/// Formats a chart value for tooltips, labels, and semantics.
typedef SukoonValueFormatter = String Function(double value);

/// Default value formatting: whole numbers without decimals, otherwise
/// one decimal place, with thousands grouping (`1,250` / `12.5`).
String sukoonFormatValue(double value) {
  final bool whole = value == value.roundToDouble();
  final String fixed = value.abs().toStringAsFixed(whole ? 0 : 1);
  final List<String> parts = fixed.split('.');
  final StringBuffer grouped = StringBuffer();
  final String digits = parts.first;
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
    grouped.write(digits[i]);
  }
  final String sign = value < 0 ? '-' : '';
  return parts.length > 1 ? '$sign$grouped.${parts[1]}' : '$sign$grouped';
}

/// One point of a [SukoonLineChart].
@immutable
class SukoonChartPoint {
  const SukoonChartPoint({required this.value, this.label});

  /// The measured value.
  final double value;

  /// Optional category label (e.g. a day name), shown in the tooltip.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is SukoonChartPoint && other.value == value && other.label == label;

  @override
  int get hashCode => Object.hash(value, label);
}

/// One bar of a [SukoonBarChart].
@immutable
class SukoonBarData {
  const SukoonBarData({required this.value, this.label, this.color});

  /// The measured value. Negative values grow below the baseline.
  final double value;

  /// Optional category label drawn under the bar.
  final String? label;

  /// Optional bar color; defaults to the theme primary (the selected bar
  /// turns golden-seed unless a color is given here).
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is SukoonBarData &&
      other.value == value &&
      other.label == label &&
      other.color == color;

  @override
  int get hashCode => Object.hash(value, label, color);
}

/// One segment of a [SukoonDonutChart].
@immutable
class SukoonDonutSegment {
  const SukoonDonutSegment({required this.value, this.label, this.color});

  /// The segment magnitude; its sweep is proportional to the total.
  final double value;

  /// Optional segment name, shown in the center when selected.
  final String? label;

  /// Optional segment color; defaults to the Sukoon chart palette
  /// (primary, gold seed, secondary, and harmonious tints).
  final Color? color;

  @override
  bool operator ==(Object other) =>
      other is SukoonDonutSegment &&
      other.value == value &&
      other.label == label &&
      other.color == color;

  @override
  int get hashCode => Object.hash(value, label, color);
}

/// One ring of [SukoonActivityRings] (health-style progress rings).
@immutable
class SukoonRingData {
  const SukoonRingData({
    required this.value,
    this.label,
    this.color,
    this.icon,
  });

  /// Completion fraction: `0` empty, `1` a full ring. Values above `1`
  /// are clamped to a full ring.
  final double value;

  /// Optional ring name, used in semantics (e.g. 'الحركة').
  final String? label;

  /// Optional ring color; defaults to the Sukoon chart palette.
  final Color? color;

  /// Optional icon drawn at the ring's seed point (its start, at the top).
  final IconData? icon;

  @override
  bool operator ==(Object other) =>
      other is SukoonRingData &&
      other.value == value &&
      other.label == label &&
      other.color == color &&
      other.icon == icon;

  @override
  int get hashCode => Object.hash(value, label, color, icon);
}

/// The default Sukoon chart palette, derived from the active scheme:
/// jewel primary, golden seed, calm secondary, then harmonious tints so
/// multi-segment charts stay coordinated in every preset and brightness.
List<Color> sukoonChartPalette(ColorScheme scheme) => <Color>[
  scheme.primary,
  scheme.tertiary,
  scheme.secondary,
  Color.lerp(scheme.primary, scheme.tertiary, 0.45)!,
  Color.lerp(scheme.secondary, scheme.tertiary, 0.35)!,
  Color.lerp(scheme.primary, scheme.surface, 0.35)!,
  scheme.error,
  Color.lerp(scheme.tertiary, scheme.surface, 0.3)!,
];

/// Shared draw-in animation state for the charts: Seed Bloom timing,
/// instant final state under reduced motion, replay when data changes.
mixin _ChartAnimation<T extends StatefulWidget> on State<T> {
  late final AnimationController chartController = AnimationController(
    vsync: this as TickerProvider,
    duration: SukoonMotion.settle + const Duration(milliseconds: 240),
  );

  /// Curved 0→1 draw-in progress.
  Animation<double> get chartProgress =>
      CurvedAnimation(parent: chartController, curve: SukoonMotion.travelCurve);

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      chartController.value = 1;
    } else if (!_started) {
      _started = true;
      chartController.forward();
    }
  }

  /// Replays the draw-in after a data change (no-op under reduced motion).
  void replayChart() {
    if (MediaQuery.disableAnimationsOf(context)) {
      chartController.value = 1;
    } else {
      chartController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    chartController.dispose();
    super.dispose();
  }
}

bool _listEquals<E>(List<E> a, List<E> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Lays out a single line of text for painters, honoring direction.
TextPainter _layoutText(
  String text,
  TextStyle style,
  TextDirection direction, {
  double maxWidth = double.infinity,
}) {
  return TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
}

// ---------------------------------------------------------------------------
// Line chart
// ---------------------------------------------------------------------------

/// An animated line chart with a smooth petal curve, gradient area fill,
/// and a touch/drag tooltip crowned by the golden seed dot.
///
/// Dragging (or tapping) scrubs through the points; the nearest point is
/// highlighted and its label/value shown in a petal-corner tooltip.
/// [onPointSelected] reports the scrubbed index (`null` when the finger
/// lifts and [keepSelection] is false).
///
/// In RTL the first point sits at the right edge. The y-axis always
/// includes zero unless [minValue]/[maxValue] say otherwise.
class SukoonLineChart extends StatefulWidget {
  const SukoonLineChart({
    super.key,
    required this.points,
    this.height = 200,
    this.color,
    this.seedColor,
    this.showGrid = true,
    this.showArea = true,
    this.showDots = false,
    this.smooth = true,
    this.minValue,
    this.maxValue,
    this.formatter = sukoonFormatValue,
    this.onPointSelected,
    this.keepSelection = false,
    this.semanticLabel,
  });

  /// The series, in reading order (first point first).
  final List<SukoonChartPoint> points;

  /// Chart height in logical pixels.
  final double height;

  /// Line color; defaults to the theme primary.
  final Color? color;

  /// Seed-dot / tooltip accent; defaults to the theme tertiary (gold).
  final Color? seedColor;

  /// Draw calm horizontal grid lines.
  final bool showGrid;

  /// Fill under the curve with a soft gradient.
  final bool showArea;

  /// Draw a small dot on every point.
  final bool showDots;

  /// Smooth the curve (Catmull-Rom style); false draws straight segments.
  final bool smooth;

  /// Fixed axis minimum; defaults to a padded data minimum (≤ 0).
  final double? minValue;

  /// Fixed axis maximum; defaults to a padded data maximum.
  final double? maxValue;

  /// Formats values in the tooltip and semantics.
  final SukoonValueFormatter formatter;

  /// Called with the scrubbed point index, or `null` on release.
  final ValueChanged<int?>? onPointSelected;

  /// Keep the tooltip visible after the finger lifts.
  final bool keepSelection;

  /// Screen-reader summary; a data summary is generated when omitted.
  final String? semanticLabel;

  @override
  State<SukoonLineChart> createState() => _SukoonLineChartState();
}

class _SukoonLineChartState extends State<SukoonLineChart>
    with SingleTickerProviderStateMixin, _ChartAnimation<SukoonLineChart> {
  int? _selected;

  @override
  void didUpdateWidget(SukoonLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(oldWidget.points, widget.points)) {
      _selected = null;
      replayChart();
    }
  }

  void _scrub(Offset local, double width) {
    if (widget.points.isEmpty) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    const double pad = 16;
    final double plotW = math.max(1, width - pad * 2);
    double t = ((local.dx - pad) / plotW).clamp(0.0, 1.0);
    if (rtl) t = 1 - t;
    final int index = widget.points.length == 1
        ? 0
        : (t * (widget.points.length - 1)).round();
    if (index != _selected) {
      setState(() => _selected = index);
      widget.onPointSelected?.call(index);
    }
  }

  void _release() {
    if (!widget.keepSelection && _selected != null) {
      setState(() => _selected = null);
      widget.onPointSelected?.call(null);
    }
  }

  String get _semantics {
    if (widget.semanticLabel != null) return widget.semanticLabel!;
    if (widget.points.isEmpty) return 'رسم بياني خطي فارغ';
    final List<double> values = <double>[
      for (final SukoonChartPoint p in widget.points) p.value,
    ];
    final double hi = values.reduce(math.max);
    final double lo = values.reduce(math.min);
    final String base =
        'رسم بياني خطي، ${values.length} نقطة، '
        'الأعلى ${widget.formatter(hi)}، الأدنى ${widget.formatter(lo)}';
    final int? sel = _selected;
    if (sel == null) return base;
    final SukoonChartPoint p = widget.points[sel];
    return '$base. المحدد: ${p.label ?? ''} ${widget.formatter(p.value)}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      label: _semantics,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => _scrub(d.localPosition, width),
            onTapUp: (_) => _release(),
            onHorizontalDragStart: (DragStartDetails d) =>
                _scrub(d.localPosition, width),
            onHorizontalDragUpdate: (DragUpdateDetails d) =>
                _scrub(d.localPosition, width),
            onHorizontalDragEnd: (_) => _release(),
            child: AnimatedBuilder(
              animation: chartProgress,
              builder: (BuildContext context, _) => SizedBox(
                height: widget.height,
                width: double.infinity,
                child: CustomPaint(
                  painter: _LineChartPainter(
                    points: widget.points,
                    progress: chartProgress.value,
                    selected: _selected,
                    color: widget.color ?? scheme.primary,
                    seed: widget.seedColor ?? scheme.tertiary,
                    gridColor: scheme.outlineVariant,
                    tooltipColor: scheme.inverseSurface,
                    tooltipTextColor: scheme.onInverseSurface,
                    labelStyle:
                        context.textTheme.labelSmall ??
                        const TextStyle(fontSize: 11),
                    showGrid: widget.showGrid,
                    showArea: widget.showArea,
                    showDots: widget.showDots,
                    smooth: widget.smooth,
                    minValue: widget.minValue,
                    maxValue: widget.maxValue,
                    formatter: widget.formatter,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter({
    required this.points,
    required this.progress,
    required this.selected,
    required this.color,
    required this.seed,
    required this.gridColor,
    required this.tooltipColor,
    required this.tooltipTextColor,
    required this.labelStyle,
    required this.showGrid,
    required this.showArea,
    required this.showDots,
    required this.smooth,
    required this.minValue,
    required this.maxValue,
    required this.formatter,
    required this.rtl,
    required this.textDirection,
  });

  final List<SukoonChartPoint> points;
  final double progress;
  final int? selected;
  final Color color;
  final Color seed;
  final Color gridColor;
  final Color tooltipColor;
  final Color tooltipTextColor;
  final TextStyle labelStyle;
  final bool showGrid;
  final bool showArea;
  final bool showDots;
  final bool smooth;
  final double? minValue;
  final double? maxValue;
  final SukoonValueFormatter formatter;
  final bool rtl;
  final TextDirection textDirection;

  static const double _padX = 16;
  static const double _padTop = 34; // room for the tooltip
  static const double _padBottom = 12;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty || size.isEmpty) return;
    final List<double> values = <double>[
      for (final SukoonChartPoint p in points) p.value,
    ];
    double lo = minValue ?? math.min(0, values.reduce(math.min));
    double hi = maxValue ?? values.reduce(math.max);
    if (hi - lo < 0.001) hi = lo + 1;
    final double pad = (hi - lo) * 0.12;
    if (minValue == null) lo -= pad * 0.4;
    if (maxValue == null) hi += pad;

    final double plotW = math.max(1, size.width - _padX * 2);
    final double plotH = math.max(1, size.height - _padTop - _padBottom);
    double xFor(int i) {
      final double t = points.length == 1 ? 0.5 : i / (points.length - 1);
      return _padX + plotW * (rtl ? 1 - t : t);
    }

    double yFor(double v) =>
        _padTop +
        plotH * (1 - (v - lo) / (hi - lo)) * progress +
        plotH * (1 - progress);

    if (showGrid) {
      final Paint grid = Paint()
        ..color = gridColor.withValues(alpha: 0.55)
        ..strokeWidth = 1;
      for (int i = 0; i <= 3; i++) {
        final double y = _padTop + plotH * i / 3;
        // Dashed hairlines: calm, never competing with the series.
        double x = _padX;
        while (x < size.width - _padX) {
          canvas.drawLine(
            Offset(x, y),
            Offset(math.min(x + 5, size.width - _padX), y),
            grid,
          );
          x += 10;
        }
      }
    }

    final List<Offset> pts = <Offset>[
      for (int i = 0; i < points.length; i++)
        Offset(xFor(i), yFor(points[i].value)),
    ];
    // Draw in reading order so the curve path is continuous in RTL too.
    final Path line = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      final Offset prev = pts[i - 1];
      final Offset curr = pts[i];
      if (smooth) {
        final Offset before = i >= 2 ? pts[i - 2] : prev;
        final Offset after = i + 1 < pts.length ? pts[i + 1] : curr;
        const double tension = 0.18;
        line.cubicTo(
          prev.dx + (curr.dx - before.dx) * tension,
          prev.dy + (curr.dy - before.dy) * tension,
          curr.dx - (after.dx - prev.dx) * tension,
          curr.dy - (after.dy - prev.dy) * tension,
          curr.dx,
          curr.dy,
        );
      } else {
        line.lineTo(curr.dx, curr.dy);
      }
    }

    final double baseline = _padTop + plotH;
    if (showArea && pts.length > 1) {
      final Path area = Path.from(line)
        ..lineTo(pts.last.dx, baseline)
        ..lineTo(pts.first.dx, baseline)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              color.withValues(alpha: 0.26 * progress),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, _padTop, size.width, plotH)),
      );
    }

    // Seed-glow under the stroke, then the stroke itself.
    canvas.drawPath(
      line,
      Paint()
        ..color = color.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (showDots) {
      for (final Offset p in pts) {
        canvas.drawCircle(p, 3.5, Paint()..color = color);
        canvas.drawCircle(
          p,
          3.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
    }

    final int? sel = selected;
    if (sel != null && sel < pts.length) {
      final Offset p = pts[sel];
      // Guide line to the baseline.
      canvas.drawLine(
        Offset(p.dx, p.dy + 8),
        Offset(p.dx, baseline),
        Paint()
          ..color = seed.withValues(alpha: 0.45)
          ..strokeWidth = 1.2,
      );
      // The golden seed dot.
      canvas.drawCircle(p, 10, Paint()..color = seed.withValues(alpha: 0.22));
      canvas.drawCircle(p, 6, Paint()..color = seed);
      canvas.drawCircle(
        p,
        6,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _paintTooltip(canvas, size, p, points[sel]);
    }
  }

  void _paintTooltip(
    Canvas canvas,
    Size size,
    Offset anchor,
    SukoonChartPoint point,
  ) {
    final String text = point.label == null || point.label!.isEmpty
        ? formatter(point.value)
        : '${point.label} · ${formatter(point.value)}';
    final TextPainter tp = _layoutText(
      text,
      labelStyle.copyWith(
        color: tooltipTextColor,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
      textDirection,
      maxWidth: size.width - 16,
    );
    const double padH = 10;
    const double padV = 6;
    final double w = tp.width + padH * 2;
    final double h = tp.height + padV * 2;
    double left = (anchor.dx - w / 2).clamp(
      4.0,
      math.max(4.0, size.width - w - 4),
    );
    double top = anchor.dy - h - 14;
    if (top < 2) top = anchor.dy + 14;
    // Petal corner: three generous corners, one small seed corner
    // pointing back toward the dot (mirrored in RTL).
    final Radius big = Radius.circular(math.min(14, h / 2));
    const Radius small = Radius.circular(4);
    final bool seedAtLeft = !rtl;
    final RRect rect = RRect.fromRectAndCorners(
      Rect.fromLTWH(left, top, w, h),
      topLeft: big,
      topRight: big,
      bottomLeft: seedAtLeft ? small : big,
      bottomRight: seedAtLeft ? big : small,
    );
    canvas.drawRRect(rect, Paint()..color = tooltipColor);
    tp.paint(canvas, Offset(left + padH, top + padV));
  }

  @override
  bool shouldRepaint(_LineChartPainter old) =>
      old.points != points ||
      old.progress != progress ||
      old.selected != selected ||
      old.color != color ||
      old.seed != seed ||
      old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Bar chart
// ---------------------------------------------------------------------------

/// An animated bar chart with petal-top bars: generous rounded crowns and
/// one small seed corner at the base, blooming upward in a gentle stagger.
///
/// Tapping a bar highlights it (golden seed, unless the bar carries its
/// own color) and shows its value above the crown; tapping it again — or
/// tapping empty space — clears the highlight. In RTL the first bar sits
/// at the right. Negative values grow below the baseline.
class SukoonBarChart extends StatefulWidget {
  const SukoonBarChart({
    super.key,
    required this.bars,
    this.height = 200,
    this.color,
    this.seedColor,
    this.showGrid = true,
    this.showLabels = true,
    this.showValues = false,
    this.maxValue,
    this.formatter = sukoonFormatValue,
    this.onBarSelected,
    this.semanticLabel,
  });

  /// The bars, in reading order.
  final List<SukoonBarData> bars;

  /// Chart height in logical pixels.
  final double height;

  /// Default bar color; defaults to the theme primary.
  final Color? color;

  /// Highlight color for the selected bar; defaults to tertiary (gold).
  final Color? seedColor;

  /// Draw calm horizontal grid lines.
  final bool showGrid;

  /// Draw each bar's label under the baseline.
  final bool showLabels;

  /// Always show values above crowns (the selected bar always does).
  final bool showValues;

  /// Fixed axis maximum; defaults to the largest value.
  final double? maxValue;

  /// Formats values above crowns and in semantics.
  final SukoonValueFormatter formatter;

  /// Called with the tapped bar index, or `null` when cleared.
  final ValueChanged<int?>? onBarSelected;

  /// Screen-reader summary; a data summary is generated when omitted.
  final String? semanticLabel;

  @override
  State<SukoonBarChart> createState() => _SukoonBarChartState();
}

class _SukoonBarChartState extends State<SukoonBarChart>
    with SingleTickerProviderStateMixin, _ChartAnimation<SukoonBarChart> {
  int? _selected;

  @override
  void didUpdateWidget(SukoonBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(oldWidget.bars, widget.bars)) {
      _selected = null;
      replayChart();
    }
  }

  void _tap(Offset local, double width) {
    if (widget.bars.isEmpty) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double slot = width / widget.bars.length;
    int index = (local.dx / slot).floor().clamp(0, widget.bars.length - 1);
    if (rtl) index = widget.bars.length - 1 - index;
    final int? next = index == _selected ? null : index;
    setState(() => _selected = next);
    widget.onBarSelected?.call(next);
  }

  String get _semantics {
    if (widget.semanticLabel != null) return widget.semanticLabel!;
    if (widget.bars.isEmpty) return 'رسم بياني بالأعمدة فارغ';
    final String items = widget.bars
        .map(
          (SukoonBarData b) =>
              '${b.label ?? ''} ${widget.formatter(b.value)}'.trim(),
        )
        .join('، ');
    return 'رسم بياني بالأعمدة: $items';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      label: _semantics,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => _tap(d.localPosition, width),
            child: AnimatedBuilder(
              animation: chartProgress,
              builder: (BuildContext context, _) => SizedBox(
                height: widget.height,
                width: double.infinity,
                child: CustomPaint(
                  painter: _BarChartPainter(
                    bars: widget.bars,
                    progress: chartProgress.value,
                    selected: _selected,
                    color: widget.color ?? scheme.primary,
                    seed: widget.seedColor ?? scheme.tertiary,
                    gridColor: scheme.outlineVariant,
                    labelColor: scheme.onSurfaceVariant,
                    valueColor: scheme.onSurface,
                    labelStyle:
                        context.textTheme.labelSmall ??
                        const TextStyle(fontSize: 11),
                    showGrid: widget.showGrid,
                    showLabels: widget.showLabels,
                    showValues: widget.showValues,
                    maxValue: widget.maxValue,
                    formatter: widget.formatter,
                    rtl: Directionality.of(context) == TextDirection.rtl,
                    textDirection: Directionality.of(context),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.bars,
    required this.progress,
    required this.selected,
    required this.color,
    required this.seed,
    required this.gridColor,
    required this.labelColor,
    required this.valueColor,
    required this.labelStyle,
    required this.showGrid,
    required this.showLabels,
    required this.showValues,
    required this.maxValue,
    required this.formatter,
    required this.rtl,
    required this.textDirection,
  });

  final List<SukoonBarData> bars;
  final double progress;
  final int? selected;
  final Color color;
  final Color seed;
  final Color gridColor;
  final Color labelColor;
  final Color valueColor;
  final TextStyle labelStyle;
  final bool showGrid;
  final bool showLabels;
  final bool showValues;
  final double? maxValue;
  final SukoonValueFormatter formatter;
  final bool rtl;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty || size.isEmpty) return;
    final double labelH = showLabels ? 22 : 6;
    const double topPad = 24; // room for the value above the crown
    final double plotH = math.max(1, size.height - topPad - labelH);
    final double hi =
        maxValue ??
        math.max(
          0.001,
          bars.map((SukoonBarData b) => b.value).reduce(math.max),
        );
    final double lo = math.min(
      0,
      bars.map((SukoonBarData b) => b.value).reduce(math.min),
    );
    final double range = (hi - lo).abs() < 0.001 ? 1 : hi - lo;
    final double baseline = topPad + plotH * (hi / range);
    final double slot = size.width / bars.length;
    final double barW = math.min(44, slot * 0.58);

    if (showGrid) {
      final Paint grid = Paint()
        ..color = gridColor.withValues(alpha: 0.55)
        ..strokeWidth = 1;
      for (int i = 0; i <= 3; i++) {
        final double y = topPad + plotH * i / 3;
        double x = 0;
        while (x < size.width) {
          canvas.drawLine(
            Offset(x, y),
            Offset(math.min(x + 5, size.width), y),
            grid,
          );
          x += 10;
        }
      }
    }
    // Baseline hairline.
    canvas.drawLine(
      Offset(0, baseline),
      Offset(size.width, baseline),
      Paint()
        ..color = gridColor
        ..strokeWidth = 1.2,
    );

    for (int i = 0; i < bars.length; i++) {
      final SukoonBarData bar = bars[i];
      final int slotIndex = rtl ? bars.length - 1 - i : i;
      final double cx = slot * slotIndex + slot / 2;
      // Gentle stagger: each bar blooms a beat after its neighbor.
      final double stagger = bars.length <= 1
          ? 1
          : ((progress * 1.35) - (i / bars.length) * 0.35).clamp(0.0, 1.0);
      final double eased = Curves.easeOutCubic.transform(stagger);
      final double fullH = plotH * (bar.value.abs() / range);
      final double h = math.max(bar.value == 0 ? 0 : 3, fullH * eased);
      final bool isSelected = selected == i;
      final bool dimmed = selected != null && !isSelected;
      Color barColor = bar.color ?? color;
      if (isSelected && bar.color == null) barColor = seed;
      if (dimmed) barColor = barColor.withValues(alpha: 0.38);

      final double top = bar.value >= 0 ? baseline - h : baseline;
      final Rect rect = Rect.fromLTWH(cx - barW / 2, top, barW, h);
      // Petal crown: big top corners, medium bottom-end, small seed
      // corner at bottom-start (mirrored in RTL / for negative bars).
      final Radius crown = Radius.circular(math.min(barW / 2, 16));
      const Radius seedCorner = Radius.circular(5);
      final Radius base = Radius.circular(math.min(barW / 2, 10));
      final bool negative = bar.value < 0;
      final RRect rrect = RRect.fromRectAndCorners(
        rect,
        topLeft: negative ? (rtl ? base : seedCorner) : crown,
        topRight: negative ? (rtl ? seedCorner : base) : crown,
        bottomLeft: negative ? crown : (rtl ? base : seedCorner),
        bottomRight: negative ? crown : (rtl ? seedCorner : base),
      );
      if (h > 0) {
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                barColor,
                Color.lerp(barColor, Colors.black, 0.12)!,
              ],
            ).createShader(rect),
        );
        if (isSelected) {
          canvas.drawRRect(
            rrect.inflate(2.5),
            Paint()
              ..color = seed.withValues(alpha: 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        }
      }

      if (showValues || isSelected) {
        final TextPainter tp = _layoutText(
          formatter(bar.value),
          labelStyle.copyWith(
            color: isSelected ? seed : valueColor,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          textDirection,
          maxWidth: slot,
        );
        final double y = negative ? baseline + h + 4 : top - tp.height - 4;
        tp.paint(canvas, Offset(cx - tp.width / 2, math.max(0, y)));
      }
      if (showLabels && bar.label != null) {
        final TextPainter tp = _layoutText(
          bar.label!,
          labelStyle.copyWith(
            color: isSelected ? valueColor : labelColor,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
          textDirection,
          maxWidth: slot - 4,
        );
        tp.paint(canvas, Offset(cx - tp.width / 2, size.height - labelH + 4));
      }
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.bars != bars ||
      old.progress != progress ||
      old.selected != selected ||
      old.color != color ||
      old.seed != seed ||
      old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Donut chart
// ---------------------------------------------------------------------------

/// An animated donut chart with rounded segment caps, a calm center
/// label, and tap-to-select segments.
///
/// Tapping a segment selects it: it thickens, the others soften, and the
/// center shows its label, value, and share. Tapping again clears.
/// Segments sweep clockwise from the top in both directions (a circle
/// has no reading direction), each separated by a hairline gap.
class SukoonDonutChart extends StatefulWidget {
  const SukoonDonutChart({
    super.key,
    required this.segments,
    this.size = 200,
    this.strokeWidth = 26,
    this.centerLabel,
    this.centerValue,
    this.formatter = sukoonFormatValue,
    this.onSegmentSelected,
    this.semanticLabel,
  });

  /// The segments; sweeps are proportional to their values.
  final List<SukoonDonutSegment> segments;

  /// Diameter in logical pixels.
  final double size;

  /// Ring thickness.
  final double strokeWidth;

  /// Small caption in the center when nothing is selected
  /// (e.g. 'الإجمالي').
  final String? centerLabel;

  /// Big center text when nothing is selected; defaults to the
  /// formatted total.
  final String? centerValue;

  /// Formats values in the center and semantics.
  final SukoonValueFormatter formatter;

  /// Called with the tapped segment index, or `null` when cleared.
  final ValueChanged<int?>? onSegmentSelected;

  /// Screen-reader summary; a data summary is generated when omitted.
  final String? semanticLabel;

  @override
  State<SukoonDonutChart> createState() => _SukoonDonutChartState();
}

class _SukoonDonutChartState extends State<SukoonDonutChart>
    with SingleTickerProviderStateMixin, _ChartAnimation<SukoonDonutChart> {
  int? _selected;

  double get _total => widget.segments.fold(
    0.0,
    (double sum, SukoonDonutSegment s) => sum + math.max(0, s.value),
  );

  @override
  void didUpdateWidget(SukoonDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(oldWidget.segments, widget.segments)) {
      _selected = null;
      replayChart();
    }
  }

  void _tap(Offset local) {
    final double total = _total;
    if (total <= 0) return;
    final Offset center = Offset(widget.size / 2, widget.size / 2);
    final Offset d = local - center;
    final double dist = d.distance;
    final double radius = widget.size / 2 - widget.strokeWidth / 2 - 4;
    if ((dist - radius).abs() > widget.strokeWidth) return;
    // Angle from the top, clockwise, 0..2π.
    double angle = math.atan2(d.dx, -d.dy);
    if (angle < 0) angle += math.pi * 2;
    double acc = 0;
    for (int i = 0; i < widget.segments.length; i++) {
      final double sweep =
          math.max(0, widget.segments[i].value) / total * math.pi * 2;
      if (angle >= acc && angle < acc + sweep) {
        final int? next = i == _selected ? null : i;
        setState(() => _selected = next);
        widget.onSegmentSelected?.call(next);
        return;
      }
      acc += sweep;
    }
  }

  String get _semantics {
    if (widget.semanticLabel != null) return widget.semanticLabel!;
    if (widget.segments.isEmpty) return 'رسم دائري فارغ';
    final double total = _total;
    final String items = widget.segments
        .map((SukoonDonutSegment s) {
          final int pct = total <= 0
              ? 0
              : (math.max(0, s.value) / total * 100).round();
          return '${s.label ?? ''} ${widget.formatter(s.value)} ($pct٪)'.trim();
        })
        .join('، ');
    return 'رسم دائري: $items';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final List<Color> palette = sukoonChartPalette(scheme);
    final int? sel = _selected;
    final SukoonDonutSegment? selectedSegment =
        sel != null && sel < widget.segments.length
        ? widget.segments[sel]
        : null;
    final double total = _total;
    final String bigText = selectedSegment != null
        ? widget.formatter(selectedSegment.value)
        : widget.centerValue ?? widget.formatter(total);
    final String? smallText = selectedSegment != null
        ? <String>[
            if (selectedSegment.label != null) selectedSegment.label!,
            if (total > 0)
              '${(math.max(0, selectedSegment.value) / total * 100).round()}٪',
          ].join(' · ')
        : widget.centerLabel;

    return Semantics(
      label: _semantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (TapDownDetails d) => _tap(d.localPosition),
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              AnimatedBuilder(
                animation: chartProgress,
                builder: (BuildContext context, _) => CustomPaint(
                  size: Size.square(widget.size),
                  painter: _DonutPainter(
                    segments: widget.segments,
                    palette: palette,
                    progress: chartProgress.value,
                    selected: _selected,
                    strokeWidth: widget.strokeWidth,
                    trackColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ),
              IgnorePointer(
                child: Padding(
                  padding: EdgeInsets.all(widget.strokeWidth + 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        bigText,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (smallText != null && smallText.isNotEmpty)
                        Text(
                          smallText,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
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

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.segments,
    required this.palette,
    required this.progress,
    required this.selected,
    required this.strokeWidth,
    required this.trackColor,
  });

  final List<SukoonDonutSegment> segments;
  final List<Color> palette;
  final double progress;
  final int? selected;
  final double strokeWidth;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double total = segments.fold(
      0.0,
      (double sum, SukoonDonutSegment s) => sum + math.max(0, s.value),
    );
    final double radius = size.width / 2 - strokeWidth / 2 - 4;
    final Rect rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
    );
    // Calm track behind everything.
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    if (total <= 0) return;

    const double gap = 0.035; // radians of breathing room
    double start = -math.pi / 2;
    for (int i = 0; i < segments.length; i++) {
      final double fraction = math.max(0, segments[i].value) / total;
      final double sweep = fraction * math.pi * 2 * progress;
      final bool isSelected = selected == i;
      final bool dimmed = selected != null && !isSelected;
      Color color = segments[i].color ?? palette[i % palette.length];
      if (dimmed) color = color.withValues(alpha: 0.35);
      final double drawSweep = math.max(0.0, sweep - gap);
      if (drawSweep > 0.001) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          drawSweep,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = isSelected ? strokeWidth + 7 : strokeWidth
            ..strokeCap = StrokeCap.round,
        );
      }
      start += fraction * math.pi * 2 * progress;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.segments != segments ||
      old.progress != progress ||
      old.selected != selected ||
      old.strokeWidth != strokeWidth;
}

// ---------------------------------------------------------------------------
// Activity rings
// ---------------------------------------------------------------------------

/// Health-style concentric progress rings — the classic triple ring for
/// move / exercise / stand, in Sukoon colors with rounded caps and a
/// soft track. Any number of rings works; three is the signature.
///
/// Each ring blooms from the top in a gentle stagger. An optional
/// [center] widget (icon, percentage, label) sits in the middle;
/// otherwise [centerLabel] is shown as calm text.
class SukoonActivityRings extends StatefulWidget {
  const SukoonActivityRings({
    super.key,
    required this.rings,
    this.size = 180,
    this.strokeWidth = 15,
    this.ringGap = 5,
    this.center,
    this.centerLabel,
    this.semanticLabel,
  });

  /// Rings from outermost to innermost.
  final List<SukoonRingData> rings;

  /// Diameter in logical pixels.
  final double size;

  /// Thickness of each ring.
  final double strokeWidth;

  /// Gap between neighboring rings.
  final double ringGap;

  /// Optional center widget (takes precedence over [centerLabel]).
  final Widget? center;

  /// Optional center text, e.g. '٨٥٪' or 'اليوم'.
  final String? centerLabel;

  /// Screen-reader summary; percentages are generated when omitted.
  final String? semanticLabel;

  @override
  State<SukoonActivityRings> createState() => _SukoonActivityRingsState();
}

class _SukoonActivityRingsState extends State<SukoonActivityRings>
    with SingleTickerProviderStateMixin, _ChartAnimation<SukoonActivityRings> {
  @override
  void didUpdateWidget(SukoonActivityRings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(oldWidget.rings, widget.rings)) replayChart();
  }

  String get _semantics {
    if (widget.semanticLabel != null) return widget.semanticLabel!;
    final String items = widget.rings
        .map((SukoonRingData r) {
          final int pct = (r.value.clamp(0.0, 1.0) * 100).round();
          return '${r.label ?? 'حلقة'} $pct٪';
        })
        .join('، ');
    return 'حلقات النشاط: $items';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      label: _semantics,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            AnimatedBuilder(
              animation: chartProgress,
              builder: (BuildContext context, _) => CustomPaint(
                size: Size.square(widget.size),
                painter: _RingsPainter(
                  rings: widget.rings,
                  palette: sukoonChartPalette(scheme),
                  progress: chartProgress.value,
                  strokeWidth: widget.strokeWidth,
                  ringGap: widget.ringGap,
                ),
              ),
            ),
            if (widget.center != null)
              IgnorePointer(child: widget.center)
            else if (widget.centerLabel != null)
              IgnorePointer(
                child: Text(
                  widget.centerLabel!,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  const _RingsPainter({
    required this.rings,
    required this.palette,
    required this.progress,
    required this.strokeWidth,
    required this.ringGap,
  });

  final List<SukoonRingData> rings;
  final List<Color> palette;
  final double progress;
  final double strokeWidth;
  final double ringGap;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    double radius = size.width / 2 - strokeWidth / 2 - 2;
    for (int i = 0; i < rings.length && radius > strokeWidth; i++) {
      final SukoonRingData ring = rings[i];
      final Color color = ring.color ?? palette[i % palette.length];
      final Rect rect = Rect.fromCircle(center: center, radius: radius);
      // Soft track in the ring's own tint.
      canvas.drawArc(
        rect,
        0,
        math.pi * 2,
        false,
        Paint()
          ..color = color.withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      final double stagger = rings.length <= 1
          ? progress
          : ((progress * 1.3) - (i / rings.length) * 0.3).clamp(0.0, 1.0);
      final double fraction = ring.value.clamp(0.0, 1.0) * stagger;
      if (fraction > 0.001) {
        canvas.drawArc(
          rect,
          -math.pi / 2,
          fraction * math.pi * 2,
          false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..strokeCap = StrokeCap.round,
        );
        // End seed dot with a white collar, like a bead on the ring.
        final double endAngle = -math.pi / 2 + fraction * math.pi * 2;
        final Offset end = Offset(
          center.dx + radius * math.cos(endAngle),
          center.dy + radius * math.sin(endAngle),
        );
        canvas.drawCircle(end, strokeWidth * 0.30, Paint()..color = color);
        canvas.drawCircle(
          end,
          strokeWidth * 0.30,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
      radius -= strokeWidth + ringGap;
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.rings != rings ||
      old.progress != progress ||
      old.strokeWidth != strokeWidth ||
      old.ringGap != ringGap;
}

// ---------------------------------------------------------------------------
// Gauge
// ---------------------------------------------------------------------------

/// A semicircular gauge with a gradient value arc (primary blooming into
/// the golden seed), a calm needle, and the value resting under the hub.
///
/// Value changes animate smoothly; under reduced motion they land
/// instantly. [label] names what is measured (e.g. 'السرعة'),
/// [unit] follows the number (e.g. 'كم/س').
class SukoonGauge extends StatelessWidget {
  const SukoonGauge({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.size = 220,
    this.strokeWidth = 18,
    this.color,
    this.seedColor,
    this.label,
    this.unit,
    this.showNeedle = true,
    this.showMinMax = true,
    this.formatter = sukoonFormatValue,
    this.semanticLabel,
  }) : assert(max > min, 'SukoonGauge max must be greater than min');

  /// Current value, clamped to [min]..[max] for display.
  final double value;

  /// Scale minimum (left end of the arc).
  final double min;

  /// Scale maximum (right end of the arc).
  final double max;

  /// Width in logical pixels; height is a little over half of it.
  final double size;

  /// Arc thickness.
  final double strokeWidth;

  /// Arc start color; defaults to the theme primary.
  final Color? color;

  /// Arc end / seed color; defaults to the theme tertiary (gold).
  final Color? seedColor;

  /// What is measured, shown under the value.
  final String? label;

  /// Unit suffix shown after the value.
  final String? unit;

  /// Draw the needle and seed hub.
  final bool showNeedle;

  /// Draw the min/max captions at the arc ends.
  final bool showMinMax;

  /// Formats the value and min/max captions.
  final SukoonValueFormatter formatter;

  /// Screen-reader summary; one is generated when omitted.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final double fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final double height = size * 0.62;
    return Semantics(
      label:
          semanticLabel ??
          '${label ?? 'مقياس'}: ${formatter(value)}${unit ?? ''} '
              'من ${formatter(min)} إلى ${formatter(max)}',
      child: SizedBox(
        width: size,
        height: height,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: fraction),
          duration: reduceMotion
              ? Duration.zero
              : SukoonMotion.settle + const Duration(milliseconds: 240),
          curve: SukoonMotion.travelCurve,
          builder: (BuildContext context, double animated, _) {
            return Stack(
              alignment: Alignment.topCenter,
              children: <Widget>[
                CustomPaint(
                  size: Size(size, height),
                  painter: _GaugePainter(
                    fraction: animated,
                    strokeWidth: strokeWidth,
                    color: color ?? scheme.primary,
                    seed: seedColor ?? scheme.tertiary,
                    trackColor: scheme.surfaceContainerHighest,
                    needleColor: scheme.onSurface,
                    labelColor: scheme.onSurfaceVariant,
                    labelStyle:
                        context.textTheme.labelSmall ??
                        const TextStyle(fontSize: 11),
                    showNeedle: showNeedle,
                    showMinMax: showMinMax,
                    minText: formatter(min),
                    maxText: formatter(max),
                    textDirection: Directionality.of(context),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: IgnorePointer(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${formatter(min + animated * (max - min))}'
                          '${unit ?? ''}',
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (label != null)
                          Text(
                            label!,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  const _GaugePainter({
    required this.fraction,
    required this.strokeWidth,
    required this.color,
    required this.seed,
    required this.trackColor,
    required this.needleColor,
    required this.labelColor,
    required this.labelStyle,
    required this.showNeedle,
    required this.showMinMax,
    required this.minText,
    required this.maxText,
    required this.textDirection,
  });

  final double fraction;
  final double strokeWidth;
  final Color color;
  final Color seed;
  final Color trackColor;
  final Color needleColor;
  final Color labelColor;
  final TextStyle labelStyle;
  final bool showNeedle;
  final bool showMinMax;
  final String minText;
  final String maxText;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2 - strokeWidth / 2 - 4;
    final Offset center = Offset(size.width / 2, radius + strokeWidth / 2 + 4);
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = trackColor.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
    if (fraction > 0.001) {
      canvas.drawArc(
        rect,
        math.pi,
        fraction * math.pi,
        false,
        Paint()
          ..shader = SweepGradient(
            center: Alignment.center,
            startAngle: math.pi,
            endAngle: math.pi * 2,
            colors: <Color>[color, seed],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }

    // Calm tick marks at quarters.
    final Paint tick = Paint()
      ..color = labelColor.withValues(alpha: 0.6)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i <= 4; i++) {
      final double angle = math.pi + i * math.pi / 4;
      final double inner = radius - strokeWidth / 2 - 7;
      final double outer = radius - strokeWidth / 2 - 2;
      canvas.drawLine(
        Offset(
          center.dx + inner * math.cos(angle),
          center.dy + inner * math.sin(angle),
        ),
        Offset(
          center.dx + outer * math.cos(angle),
          center.dy + outer * math.sin(angle),
        ),
        tick,
      );
    }

    if (showNeedle) {
      final double angle = math.pi + fraction * math.pi;
      final double needleLen = radius - strokeWidth - 8;
      final Offset tip = Offset(
        center.dx + needleLen * math.cos(angle),
        center.dy + needleLen * math.sin(angle),
      );
      canvas.drawLine(
        center,
        tip,
        Paint()
          ..color = needleColor
          ..strokeWidth = 3.4
          ..strokeCap = StrokeCap.round,
      );
      // Golden seed hub.
      canvas.drawCircle(center, 8, Paint()..color = seed);
      canvas.drawCircle(
        center,
        8,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    if (showMinMax) {
      final TextStyle style = labelStyle.copyWith(color: labelColor);
      final TextPainter minTp = _layoutText(minText, style, textDirection);
      final TextPainter maxTp = _layoutText(maxText, style, textDirection);
      minTp.paint(
        canvas,
        Offset(center.dx - radius - minTp.width / 2, center.dy + 6),
      );
      maxTp.paint(
        canvas,
        Offset(center.dx + radius - maxTp.width / 2, center.dy + 6),
      );
    }
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.seed != seed ||
      old.showNeedle != showNeedle;
}

// ---------------------------------------------------------------------------
// Sparkline
// ---------------------------------------------------------------------------

/// A tiny inline trend line with gradient area fill and a golden seed
/// dot at its end — upgraded with an animated draw-in and an optional
/// gentle pulse on the seed dot ([pulse], silenced by reduced motion).
///
/// In RTL the trend reads right-to-left like the text around it.
class SukoonSparkline extends StatefulWidget {
  const SukoonSparkline({
    super.key,
    required this.data,
    this.height = 44,
    this.color,
    this.seedColor,
    this.showArea = true,
    this.showEndDot = true,
    this.pulse = false,
    this.semanticLabel,
  });

  /// Trend values in reading order.
  final List<double> data;

  /// Height in logical pixels; width expands to fill.
  final double height;

  /// Line color; defaults to the theme primary.
  final Color? color;

  /// End seed-dot color; defaults to the theme tertiary (gold).
  final Color? seedColor;

  /// Fill under the curve with a soft gradient.
  final bool showArea;

  /// Draw the golden seed dot at the last point.
  final bool showEndDot;

  /// Gently pulse a halo around the seed dot.
  final bool pulse;

  /// Screen-reader summary; a trend summary is generated when omitted.
  final String? semanticLabel;

  @override
  State<SukoonSparkline> createState() => _SukoonSparklineState();
}

class _SukoonSparklineState extends State<SukoonSparkline>
    with TickerProviderStateMixin, _ChartAnimation<SukoonSparkline> {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(SukoonSparkline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_listEquals(oldWidget.data, widget.data)) replayChart();
    if (oldWidget.pulse != widget.pulse) _syncPulse();
  }

  void _syncPulse() {
    final bool shouldPulse =
        widget.pulse && !MediaQuery.disableAnimationsOf(context);
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat();
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  String get _semantics {
    if (widget.semanticLabel != null) return widget.semanticLabel!;
    if (widget.data.length < 2) return 'خط اتجاه';
    final String trend = widget.data.last > widget.data.first
        ? 'صاعد'
        : widget.data.last < widget.data.first
        ? 'هابط'
        : 'مستقر';
    return 'خط اتجاه $trend، آخر قيمة ${sukoonFormatValue(widget.data.last)}';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Semantics(
      label: _semantics,
      child: AnimatedBuilder(
        animation: Listenable.merge(<Listenable>[
          chartProgress,
          _pulseController,
        ]),
        builder: (BuildContext context, _) => SizedBox(
          height: widget.height,
          width: double.infinity,
          child: CustomPaint(
            painter: _SparklinePainter(
              data: widget.data,
              progress: chartProgress.value,
              pulse: _pulseController.value,
              color: widget.color ?? scheme.primary,
              seed: widget.seedColor ?? scheme.tertiary,
              showArea: widget.showArea,
              showEndDot: widget.showEndDot,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.data,
    required this.progress,
    required this.pulse,
    required this.color,
    required this.seed,
    required this.showArea,
    required this.showEndDot,
    required this.rtl,
  });

  final List<double> data;
  final double progress;
  final double pulse;
  final Color color;
  final Color seed;
  final bool showArea;
  final bool showEndDot;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2 || size.isEmpty) return;
    final double minV = data.reduce(math.min);
    final double maxV = data.reduce(math.max);
    final double range = (maxV - minV).abs() < 0.001 ? 1 : maxV - minV;
    const double padX = 6;
    final List<Offset> points = <Offset>[
      for (int i = 0; i < data.length; i++)
        Offset(
          rtl
              ? size.width -
                    padX -
                    (size.width - padX * 2) * i / (data.length - 1)
              : padX + (size.width - padX * 2) * i / (data.length - 1),
          size.height -
              5 -
              (size.height - 12) * (data[i] - minV) / range * progress,
        ),
    ];
    final Path line = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final Offset prev = points[i - 1];
      final Offset curr = points[i];
      final double midX = (prev.dx + curr.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }
    if (showArea) {
      final Path area = Path.from(line)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              color.withValues(alpha: 0.24 * progress),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      line,
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[color.withValues(alpha: 0.55), color],
        ).createShader(Offset.zero & size)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    if (showEndDot) {
      final Offset end = points.last;
      if (pulse > 0) {
        canvas.drawCircle(
          end,
          5 + pulse * 11,
          Paint()..color = seed.withValues(alpha: 0.28 * (1 - pulse)),
        );
      }
      canvas.drawCircle(end, 4.4, Paint()..color = seed);
      canvas.drawCircle(
        end,
        4.4,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      old.data != data ||
      old.progress != progress ||
      old.pulse != pulse ||
      old.color != color ||
      old.seed != seed ||
      old.rtl != rtl;
}

// ---------------------------------------------------------------------------
// Animated counter
// ---------------------------------------------------------------------------

/// A number that counts calmly to its value — Seed Bloom travel easing,
/// thousands grouping, prefix/suffix, and decimals.
///
/// Changing [value] animates from the currently displayed number to the
/// new one. Under reduced motion the final value appears immediately.
/// Screen readers always hear the final formatted value.
class SukoonAnimatedCounter extends StatelessWidget {
  const SukoonAnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.prefix = '',
    this.suffix = '',
    this.decimals = 0,
    this.groupThousands = true,
    this.duration = const Duration(milliseconds: 900),
    this.formatter,
    this.textAlign,
  });

  /// Target value.
  final double value;

  /// Text style; defaults to the theme headline.
  final TextStyle? style;

  /// Text before the number (e.g. a currency symbol).
  final String prefix;

  /// Text after the number (e.g. ' ر.س' or '٪').
  final String suffix;

  /// Decimal places (ignored when [formatter] is given).
  final int decimals;

  /// Group thousands with commas (`12,500`).
  final bool groupThousands;

  /// Count duration.
  final Duration duration;

  /// Full custom formatting; receives the animated value and replaces
  /// prefix/suffix/decimals handling.
  final SukoonValueFormatter? formatter;

  /// Text alignment.
  final TextAlign? textAlign;

  String _format(double v) {
    if (formatter != null) return formatter!(v);
    final String fixed = v.abs().toStringAsFixed(decimals);
    String body = fixed;
    if (groupThousands) {
      final List<String> parts = fixed.split('.');
      final StringBuffer grouped = StringBuffer();
      final String digits = parts.first;
      for (int i = 0; i < digits.length; i++) {
        if (i > 0 && (digits.length - i) % 3 == 0) grouped.write(',');
        grouped.write(digits[i]);
      }
      body = parts.length > 1 ? '$grouped.${parts[1]}' : '$grouped';
    }
    return '$prefix${v < 0 ? '-' : ''}$body$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: _format(value),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value),
          duration: reduceMotion ? Duration.zero : duration,
          curve: SukoonMotion.travelCurve,
          builder: (BuildContext context, double v, _) => Text(
            _format(v),
            textAlign: textAlign,
            style: style ?? context.textTheme.headlineMedium,
          ),
        ),
      ),
    );
  }
}
