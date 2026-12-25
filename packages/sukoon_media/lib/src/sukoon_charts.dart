// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// fl_chart bridge: Sukoon-styled line/bar charts from plain value
// lists — seed-gradient fill, calm grid, Arabic-friendly labels.
// For full control drop to fl_chart directly; these cover 90% of
// dashboard/wallet cards with zero chart boilerplate.

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

/// أعلى قيمة للمحور مع هامش — padded chart max (pure, tested).
double sukoonChartMaxY(List<double> values) {
  if (values.isEmpty) return 1;
  final double max = values.reduce(math.max);
  if (max <= 0) return 1;
  return max * 1.2;
}

/// خطوة محور لطيفة — "nice" axis interval (1/2/5 × 10ⁿ, pure, tested).
double sukoonNiceInterval(double maxY, {int targetSteps = 4}) {
  if (maxY <= 0 || targetSteps <= 0) return 1;
  final double raw = maxY / targetSteps;
  final double magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  final double normalized = raw / magnitude;
  // Geometric midpoints between 1/2/5/10 pick the nearest nice step.
  final double nice = normalized <= 1.41
      ? 1
      : normalized <= 3.16
      ? 2
      : normalized <= 7.07
      ? 5
      : 10;
  return nice * magnitude;
}

/// تسمية قيمة مضغوطة — compact axis label (pure, tested).
String sukoonChartLabel(double value) {
  final double abs = value.abs();
  if (abs >= 1000000) return '${_trim(value / 1000000)}م';
  if (abs >= 1000) return '${_trim(value / 1000)}ألف';
  return _trim(value);
}

String _trim(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

FlTitlesData _titles(
  BuildContext context,
  List<String>? labels,
  double interval,
) {
  final TextStyle style = (context.textTheme.labelSmall ?? const TextStyle())
      .copyWith(color: context.colors.onSurfaceVariant);
  return FlTitlesData(
    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: interval,
        reservedSize: 42,
        getTitlesWidget: (double value, TitleMeta meta) =>
            Text(sukoonChartLabel(value), style: style),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: labels != null && labels.isNotEmpty,
        interval: 1,
        reservedSize: 28,
        getTitlesWidget: (double value, TitleMeta meta) {
          final int i = value.round();
          if (labels == null || i < 0 || i >= labels.length) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(labels[i], style: style),
          );
        },
      ),
    ),
  );
}

Widget _emptyChart(BuildContext context, double height, String message) {
  return SizedBox(
    height: height,
    child: Center(
      child: Text(
        message,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}

/// رسم خطي سكون — calm line chart (fl_chart) from a value list.
class SukoonFlLine extends StatelessWidget {
  const SukoonFlLine({
    super.key,
    required this.values,
    this.labels,
    this.color,
    this.height = 200,
    this.curved = true,
    this.filled = true,
    this.showDots = false,
    this.emptyMessage = 'لا بيانات للرسم بعد',
  });

  final List<double> values;
  final List<String>? labels;
  final Color? color;
  final double height;
  final bool curved;
  final bool filled;
  final bool showDots;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return _emptyChart(context, height, emptyMessage);
    final Color line = color ?? context.colors.primary;
    final double maxY = sukoonChartMaxY(values);
    final double interval = sukoonNiceInterval(maxY);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (double value) => FlLine(
              color: context.colors.outlineVariant.withValues(alpha: 0.5),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, labels, interval),
          lineTouchData: const LineTouchData(enabled: true),
          lineBarsData: <LineChartBarData>[
            LineChartBarData(
              spots: <FlSpot>[
                for (int i = 0; i < values.length; i++)
                  FlSpot(i.toDouble(), values[i]),
              ],
              isCurved: curved,
              curveSmoothness: 0.3,
              color: line,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: showDots),
              belowBarData: BarAreaData(
                show: filled,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    line.withValues(alpha: 0.28),
                    line.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: SukoonMotion.settle,
        curve: SukoonMotion.bloomCurve,
      ),
    );
  }
}

/// رسم أعمدة سكون — calm bar chart (fl_chart), petal-rounded rods,
/// the tallest bar carries the seed emphasis color.
class SukoonFlBar extends StatelessWidget {
  const SukoonFlBar({
    super.key,
    required this.values,
    this.labels,
    this.color,
    this.highlightColor,
    this.height = 200,
    this.barWidth = 18,
    this.emptyMessage = 'لا بيانات للرسم بعد',
  });

  final List<double> values;
  final List<String>? labels;
  final Color? color;
  final Color? highlightColor;
  final double height;
  final double barWidth;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return _emptyChart(context, height, emptyMessage);
    final Color base = color ?? context.colors.primaryContainer;
    final Color highlight = highlightColor ?? context.colors.primary;
    final double maxValue = values.reduce(math.max);
    final double maxY = sukoonChartMaxY(values);
    final double interval = sukoonNiceInterval(maxY);
    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (double value) => FlLine(
              color: context.colors.outlineVariant.withValues(alpha: 0.5),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: _titles(context, labels, interval),
          barTouchData: BarTouchData(enabled: true),
          barGroups: <BarChartGroupData>[
            for (int i = 0; i < values.length; i++)
              BarChartGroupData(
                x: i,
                barRods: <BarChartRodData>[
                  BarChartRodData(
                    toY: values[i],
                    width: barWidth,
                    color: values[i] == maxValue && maxValue > 0
                        ? highlight
                        : base,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                      bottom: Radius.circular(4),
                    ),
                  ),
                ],
              ),
          ],
        ),
        duration: SukoonMotion.settle,
        curve: SukoonMotion.bloomCurve,
      ),
    );
  }
}
