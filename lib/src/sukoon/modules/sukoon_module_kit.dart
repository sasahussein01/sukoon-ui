// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 modules — shared kit: the petal card shell, section headers,
// animated rings and bars, stat tiles, chips, slider rows and Arabic
// number formatting that the health / education / finance / productivity
// modules are built from. Theme-token driven, Arabic RTL first, honours
// reduced-motion and semantics.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../icons.dart';
import '../../slider.dart';
import '../../slider_theme.dart';
import '../app/sukoon_app.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// أرقام عربية مشرقية — Arabic-Indic digits for a whole number.
String sukoonArInt(int value) => value.toString().replaceAllMapped(
  RegExp('[0-9]'),
  (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
);

/// رقم عشري بأرقام عربية — Arabic-Indic decimal with [decimals] places.
String sukoonArNum(num value, {int decimals = 0}) {
  final String fixed = value.toStringAsFixed(decimals);
  final List<String> parts = fixed.split('.');
  final String whole = _groupThousands(parts.first);
  final String frac = parts.length > 1 ? '٫${parts[1]}' : '';
  return '$whole$frac'.replaceAllMapped(
    RegExp('[0-9]'),
    (Match m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)],
  );
}

String _groupThousands(String digits) {
  final bool negative = digits.startsWith('-');
  final String body = negative ? digits.substring(1) : digits;
  final StringBuffer out = StringBuffer(negative ? '-' : '');
  for (int i = 0; i < body.length; i++) {
    if (i > 0 && (body.length - i) % 3 == 0) {
      out.write('٬');
    }
    out.write(body[i]);
  }
  return out.toString();
}

/// مبلغ بعملة — money amount with an Arabic currency suffix.
String sukoonArMoney(num value, {String currency = 'ج.م', int decimals = 0}) =>
    '${sukoonArNum(value, decimals: decimals)} $currency';

/// نسبة مئوية عربية — Arabic percentage label, e.g. ٪٧٥.
String sukoonArPercent(double fraction) =>
    '٪${sukoonArInt((fraction.clamp(0, 1) * 100).round())}';

/// لوحة ألوان الوحدات — the coordinated module palette, derived only
/// from the active [ColorScheme] so every preset stays harmonious.
List<Color> sukoonModulePalette(ColorScheme scheme) => <Color>[
  scheme.primary,
  scheme.tertiary,
  scheme.secondary,
  scheme.error,
  Color.lerp(scheme.primary, scheme.tertiary, 0.55)!,
  Color.lerp(scheme.secondary, scheme.primary, 0.5)!,
  Color.lerp(scheme.tertiary, scheme.error, 0.45)!,
  Color.lerp(scheme.primary, scheme.secondary, 0.35)!,
];

/// مدة الحركة مع احترام تقليل الحركة — animation duration that collapses
/// to zero when the user asked the OS to reduce motion.
Duration sukoonModuleMotion(BuildContext context, [Duration? base]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : (base ?? SukoonMotion.bloom);

/// بطاقة سكون الأساسية للوحدات — the petal-corner card shell every v7
/// module sits in: tonal surface, hairline outline, seed dot optional.
class SukoonModuleCard extends StatelessWidget {
  const SukoonModuleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(SukoonSpacing.md),
    this.color,
    this.seedDot = false,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  /// Shows the golden seed dot at the top-start corner.
  final bool seedDot;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    Widget card = Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: color ?? scheme.surfaceContainerLowest,
        shape: SukoonPetalBorder(
          side: BorderSide(color: scheme.outlineVariant),
        ),
        shadows: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: seedDot
          ? Stack(
              children: <Widget>[
                child,
                const PositionedDirectional(
                  top: 0,
                  start: 0,
                  child: SukoonSeedDot(size: 7),
                ),
              ],
            )
          : child,
    );
    if (onTap != null) {
      card = SukoonPressable(onTap: onTap, child: card);
    }
    if (semanticLabel != null) {
      card = Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: card,
      );
    }
    return card;
  }
}

/// عنوان قسم داخل بطاقة — icon medallion + title + subtitle + trailing.
class SukoonModuleHeader extends StatelessWidget {
  const SukoonModuleHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = iconColor ?? scheme.primary;
    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: ShapeDecoration(
            color: accent.withValues(alpha: 0.13),
            shape: const SukoonPetalBorder(radius: 15, seedRadius: 6),
          ),
          child: Icon(icon, size: 21, color: accent),
        ),
        const SizedBox(width: SukoonSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// حلقة تقدّم متحركة — animated progress ring with a seed-dot cap; the
/// signature Sukoon ring used by health, quiz results and goals.
class SukoonModuleRing extends StatelessWidget {
  const SukoonModuleRing({
    super.key,
    required this.value,
    this.size = 120,
    this.strokeWidth = 11,
    this.color,
    this.trackColor,
    this.child,
    this.semanticLabel,
  });

  /// Progress fraction 0..1.
  final double value;
  final double size;
  final double strokeWidth;
  final Color? color;
  final Color? trackColor;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget ring = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: sukoonModuleMotion(context, SukoonMotion.settle),
      curve: SukoonMotion.travelCurve,
      builder: (BuildContext context, double t, Widget? _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  value: t,
                  strokeWidth: strokeWidth,
                  color: color ?? scheme.primary,
                  track: trackColor ?? scheme.surfaceContainerHighest,
                  seed: scheme.tertiary,
                ),
              ),
              ?child,
            ],
          ),
        );
      },
    );
    if (semanticLabel == null) {
      return ring;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      value: sukoonArPercent(value),
      child: ring,
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.strokeWidth,
    required this.color,
    required this.track,
    required this.seed,
  });

  final double value;
  final double strokeWidth;
  final Color color;
  final Color track;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = (size.shortestSide - strokeWidth) / 2;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = track,
    );
    if (value <= 0) {
      return;
    }
    final double sweep = math.pi * 2 * value;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    // Golden seed dot riding the arc tip.
    final double tipAngle = -math.pi / 2 + sweep;
    final Offset tip =
        center + Offset(math.cos(tipAngle), math.sin(tipAngle)) * radius;
    canvas.drawCircle(tip, strokeWidth * 0.30, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.strokeWidth != strokeWidth;
}

/// شريط تقدّم بتلة — animated petal progress bar with a seed tip.
class SukoonModuleBar extends StatelessWidget {
  const SukoonModuleBar({
    super.key,
    required this.value,
    this.height = 9,
    this.color,
    this.trackColor,
    this.semanticLabel,
  });

  final double value;
  final double height;
  final Color? color;
  final Color? trackColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Widget bar = TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: sukoonModuleMotion(context),
      curve: SukoonMotion.travelCurve,
      builder: (BuildContext context, double t, Widget? _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: ColoredBox(
                    color: trackColor ?? scheme.surfaceContainerHighest,
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: t,
                  alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          color ?? scheme.primary,
                          Color.lerp(
                            color ?? scheme.primary,
                            scheme.tertiary,
                            0.35,
                          )!,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (semanticLabel == null) {
      return bar;
    }
    return Semantics(
      container: true,
      label: semanticLabel,
      value: sukoonArPercent(value),
      child: bar,
    );
  }
}

/// بلاطة إحصائية — one stat: icon, big value, small label, optional delta.
class SukoonModuleStat extends StatelessWidget {
  const SukoonModuleStat({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.delta,
    this.deltaPositive,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String value;
  final String label;

  /// Small change label, e.g. ‎+٪١٢‎.
  final String? delta;

  /// True = good (primary), false = bad (error), null = neutral.
  final bool? deltaPositive;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = color ?? scheme.primary;
    final Color deltaColor = switch (deltaPositive) {
      true => scheme.primary,
      false => scheme.error,
      null => scheme.onSurfaceVariant,
    };
    final Widget tile = Container(
      padding: const EdgeInsetsDirectional.all(SukoonSpacing.sm),
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLow,
        shape: SukoonPetalBorder(
          radius: SukoonRadius.md,
          seedRadius: 8,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 19, color: accent),
              const Spacer(),
              if (delta != null)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: deltaColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    delta!,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: deltaColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            value,
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
    final Widget wrapped = Semantics(
      container: true,
      label: '$label: $value${delta != null ? '، $delta' : ''}',
      button: onTap != null,
      child: tile,
    );
    return onTap == null
        ? wrapped
        : SukoonPressable(onTap: onTap, child: wrapped);
  }
}

/// شريحة اختيار — selectable filter chip with seed dot when active.
class SukoonModuleChip extends StatelessWidget {
  const SukoonModuleChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  /// Optional count badge shown after the label.
  final int? count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: count == null ? label : '$label، ${sukoonArInt(count!)}',
      child: SukoonPressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: sukoonModuleMotion(context, SukoonMotion.quick),
          curve: SukoonMotion.travelCurve,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: SukoonSpacing.xs,
          ),
          decoration: ShapeDecoration(
            color: selected ? scheme.primary : scheme.surfaceContainerLow,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.pill,
              seedRadius: SukoonRadius.pill,
              side: BorderSide(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) ...<Widget>[
                SukoonSeedDot(size: 6, color: scheme.tertiaryContainer),
                const SizedBox(width: 6),
              ],
              if (icon != null) ...<Widget>[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: context.textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: fg.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                  child: Text(
                    sukoonArInt(count!),
                    style: context.textTheme.labelSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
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

/// صف منزلق بقيمة — labelled slider row used by calculators.
class SukoonModuleSliderRow extends StatelessWidget {
  const SukoonModuleSliderRow({
    super.key,
    required this.icon,
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.color,
  });

  final IconData icon;
  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final int? divisions;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Color accent = color ?? scheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 18, color: accent),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: SukoonSpacing.xs,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Text(
                valueLabel,
                style: context.textTheme.labelLarge?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: accent,
            thumbColor: accent,
            inactiveTrackColor: accent.withValues(alpha: 0.18),
            overlayColor: accent.withValues(alpha: 0.12),
          ),
          child: Semantics(
            label: label,
            value: valueLabel,
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

/// خط مصغّر — tiny sparkline with soft area fill and seed end-dot.
class SukoonModuleSparkline extends StatelessWidget {
  const SukoonModuleSparkline({
    super.key,
    required this.points,
    this.width = 84,
    this.height = 32,
    this.color,
    this.semanticLabel,
  });

  final List<double> points;
  final double width;
  final double height;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final Widget line = CustomPaint(
      size: Size(width, height),
      painter: _SparkPainter(
        points: points,
        color: color ?? scheme.primary,
        seed: scheme.tertiary,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
    );
    if (semanticLabel == null) {
      return line;
    }
    return Semantics(container: true, label: semanticLabel, child: line);
  }
}

class _SparkPainter extends CustomPainter {
  const _SparkPainter({
    required this.points,
    required this.color,
    required this.seed,
    required this.rtl,
  });

  final List<double> points;
  final Color color;
  final Color seed;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }
    final double minV = points.reduce(math.min);
    final double maxV = points.reduce(math.max);
    final double span = (maxV - minV).abs() < 0.0001 ? 1 : maxV - minV;
    Offset at(int i) {
      final double fx = i / (points.length - 1);
      final double x = rtl ? size.width * (1 - fx) : size.width * fx;
      final double y =
          size.height - 3 - ((points[i] - minV) / span) * (size.height - 6);
      return Offset(x, y);
    }

    final Path line = Path()..moveTo(at(0).dx, at(0).dy);
    for (int i = 1; i < points.length; i++) {
      final Offset p = at(i);
      final Offset prev = at(i - 1);
      final double midX = (prev.dx + p.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, p.dy, p.dx, p.dy);
    }
    final Path area = Path.from(line)
      ..lineTo(at(points.length - 1).dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.14));
    canvas.drawPath(
      line,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    canvas.drawCircle(at(points.length - 1), 3, Paint()..color = seed);
  }

  @override
  bool shouldRepaint(_SparkPainter old) =>
      old.points != points || old.color != color || old.rtl != rtl;
}

/// زر إجراء أساسي للوحدات — full-width calm primary action with seed dot.
class SukoonModuleAction extends StatelessWidget {
  const SukoonModuleAction({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool enabled = onTap != null;
    final Color bg = filled
        ? (enabled ? scheme.primary : scheme.surfaceContainerHighest)
        : scheme.surfaceContainerLow;
    final Color fg = filled
        ? (enabled ? scheme.onPrimary : scheme.onSurfaceVariant)
        : scheme.primary;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: SukoonPressable(
        onTap: onTap,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: bg,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.md,
              seedRadius: 8,
              side: BorderSide(color: filled ? bg : scheme.outlineVariant),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 19, color: fg),
                const SizedBox(width: SukoonSpacing.xs),
              ],
              Text(
                label,
                style: context.textTheme.titleSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              SukoonSeedDot(
                size: 6,
                color: filled ? scheme.tertiaryContainer : scheme.tertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// صف معلومة: تسمية وقيمة — label/value row with dotted leader feel.
class SukoonModuleInfoRow extends StatelessWidget {
  const SukoonModuleInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
    this.icon,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 17, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              color: valueColor,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// حالة فارغة هادئة داخل وحدة — calm inline empty line with seed art.
class SukoonModuleEmpty extends StatelessWidget {
  const SukoonModuleEmpty({
    super.key,
    required this.message,
    this.icon = Icons.spa_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        vertical: SukoonSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 34, color: scheme.outline),
          const SizedBox(height: SukoonSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          const SukoonSeedDot(size: 6),
        ],
      ),
    );
  }
}
