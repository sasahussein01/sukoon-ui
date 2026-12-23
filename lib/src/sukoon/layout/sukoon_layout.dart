// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../card.dart';
import '../../divider.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../expansion_tile.dart';
import '../../floating_action_button.dart';
import '../../icons.dart';
import '../../list_tile.dart';
import '../../material.dart';
import '../../slider.dart';
import '../../switch.dart';
import '../app/sukoon_app.dart';
import '../feedback/sukoon_feedback.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Section header with the golden seed dot and optional action.
class SukoonSectionHeader extends StatelessWidget {
  const SukoonSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  /// Section title.
  final String title;

  /// Optional trailing action label.
  final String? actionLabel;

  /// Action handler.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const SukoonSeedDot(),
        const SizedBox(width: SukoonSpacing.xs),
        Expanded(child: Text(title, style: context.textTheme.titleMedium)),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: context.textTheme.labelLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

/// Avatar with initials fallback, petal shape and optional status dot.
class SukoonAvatar extends StatelessWidget {
  const SukoonAvatar({
    super.key,
    this.name,
    this.image,
    this.size = 48,
    this.online,
    this.badgeCount,
  });

  /// Person name (initials are derived when no [image]).
  final String? name;

  /// Optional image.
  final ImageProvider? image;

  /// Diameter.
  final double size;

  /// Online status dot (null hides it).
  final bool? online;

  /// Notification badge count.
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final String initials = (name ?? 'س')
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((String w) => w.isEmpty ? '' : w[0])
        .join();
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          width: size,
          height: size,
          decoration: ShapeDecoration(
            color: scheme.primaryContainer,
            shape: SukoonPetalBorder(
              radius: size * 0.42,
              seedRadius: size * 0.18,
            ),
            image: image == null
                ? null
                : DecorationImage(image: image!, fit: BoxFit.cover),
          ),
          alignment: Alignment.center,
          child: image == null
              ? Text(
                  initials,
                  style: TextStyle(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: size * 0.36,
                    fontFamily: SukoonType.arabicFamily,
                  ),
                )
              : null,
        ),
        if (online != null)
          PositionedDirectional(
            bottom: -1,
            end: -1,
            child: Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: online! ? const Color(0xFF2FA36B) : scheme.outline,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2.5),
              ),
            ),
          ),
        if (badgeCount != null && badgeCount! > 0)
          PositionedDirectional(
            top: -5,
            end: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: scheme.tertiary,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badgeCount! > 99 ? '99+' : '$badgeCount',
                style: TextStyle(
                  color: scheme.onTertiary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Overlapping avatar stack with a "+N" overflow chip.
class SukoonAvatarStack extends StatelessWidget {
  const SukoonAvatarStack({
    super.key,
    required this.names,
    this.size = 40,
    this.maxVisible = 4,
  });

  /// Names to show.
  final List<String> names;

  /// Avatar diameter.
  final double size;

  /// Max avatars before the overflow chip.
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final int visible = math.min(names.length, maxVisible);
    final int extra = names.length - visible;
    return SizedBox(
      height: size,
      width: size + (visible - 1 + (extra > 0 ? 1 : 0)) * size * 0.68,
      child: Stack(
        children: <Widget>[
          for (int i = 0; i < visible; i++)
            PositionedDirectional(
              start: i * size * 0.68,
              child: SukoonAvatar(name: names[i], size: size),
            ),
          if (extra > 0)
            PositionedDirectional(
              start: visible * size * 0.68,
              child: Container(
                width: size,
                height: size,
                decoration: ShapeDecoration(
                  color: context.colors.surfaceContainerHigh,
                  shape: SukoonPetalBorder(
                    radius: size * 0.42,
                    seedRadius: size * 0.18,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Settings row with a tinted petal icon medallion.
class SukoonSettingsTile extends StatelessWidget {
  const SukoonSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
  });

  /// Leading icon.
  final IconData icon;

  /// Row title.
  final String title;

  /// Optional subtitle.
  final String? subtitle;

  /// Trailing widget (defaults to a chevron when [onTap] is set).
  final Widget? trailing;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Icon medallion tint (defaults to primary container).
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 44,
        height: 44,
        decoration: ShapeDecoration(
          color: (iconColor ?? scheme.primary).withValues(alpha: 0.13),
          shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
        ),
        child: Icon(icon, size: 21, color: iconColor ?? scheme.primary),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : Icon(
                  context.isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                )),
    );
  }
}

/// Settings row with a switch — the droplet toggle.
class SukoonToggleTile extends StatelessWidget {
  const SukoonToggleTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.iconColor,
  });

  /// Leading icon.
  final IconData icon;

  /// Row title.
  final String title;

  /// Optional subtitle.
  final String? subtitle;

  /// Switch value.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool> onChanged;

  /// Icon medallion tint.
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return SukoonSettingsTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      iconColor: iconColor,
      onTap: () => onChanged(!value),
      trailing: Switch(
        value: value,
        onChanged: (bool v) {
          HapticFeedback.selectionClick();
          onChanged(v);
        },
      ),
    );
  }
}

/// Settings row with a sculpted gold-thumb slider.
class SukoonSliderTile extends StatelessWidget {
  const SukoonSliderTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.valueLabel,
  });

  /// Leading icon.
  final IconData icon;

  /// Row title.
  final String title;

  /// Slider value.
  final double value;

  /// Called while sliding.
  final ValueChanged<double> onChanged;

  /// Minimum.
  final double min;

  /// Maximum.
  final double max;

  /// Optional value label (e.g. '62%').
  final String? valueLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: ShapeDecoration(
              color: context.colors.primary.withValues(alpha: 0.13),
              shape: const SukoonPetalBorder(radius: 16, seedRadius: 7),
            ),
            child: Icon(icon, size: 21, color: context.colors.primary),
          ),
          const SizedBox(width: SukoonSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(title, style: context.textTheme.titleSmall),
                    ),
                    if (valueLabel != null)
                      Text(
                        valueLabel!,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                  ],
                ),
                Slider(
                  value: value.clamp(min, max),
                  min: min,
                  max: max,
                  onChanged: onChanged,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// iOS-style inset grouped list: rounded group card, hairline separators,
/// optional group header/footer. Sukoon petal corners, calm surfaces.
class SukoonGroupedList extends StatelessWidget {
  const SukoonGroupedList({
    super.key,
    required this.children,
    this.header,
    this.footer,
  });

  /// Rows (usually [SukoonSettingsTile]/[SukoonToggleTile]).
  final List<Widget> children;

  /// Optional group header text.
  final String? header;

  /// Optional group footer text.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (header != null) ...<Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SukoonSpacing.md,
              bottom: SukoonSpacing.xs,
            ),
            child: Text(
              header!,
              style: context.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
        Container(
          decoration: ShapeDecoration(
            color: scheme.surfaceBright,
            shape: SukoonPetalBorder(
              radius: SukoonRadius.lg,
              seedRadius: SukoonRadius.xs,
              side: BorderSide(color: scheme.outlineVariant),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 76),
                      child: Divider(height: 1, color: scheme.outlineVariant),
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
        if (footer != null) ...<Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: SukoonSpacing.md,
              top: SukoonSpacing.xs,
            ),
            child: Text(footer!, style: context.textTheme.bodySmall),
          ),
        ],
      ],
    );
  }
}

/// Stat card with animated counter, delta chip and optional sparkline.
class SukoonStatCard extends StatelessWidget {
  const SukoonStatCard({
    super.key,
    required this.label,
    required this.value,
    this.suffix = '',
    this.delta,
    this.icon,
    this.sparkline,
    this.onTap,
  });

  /// Metric label.
  final String label;

  /// Metric value (animated count-up).
  final double value;

  /// Value suffix.
  final String suffix;

  /// Delta text, e.g. '+12%'. Leading '-' renders as negative.
  final String? delta;

  /// Optional icon.
  final IconData? icon;

  /// Optional sparkline data.
  final List<double>? sparkline;

  /// Tap handler.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    final bool negative = delta?.startsWith('-') ?? false;
    final Widget card = Card(
      child: Padding(
        padding: const EdgeInsets.all(SukoonSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 20, color: scheme.primary),
                  const SizedBox(width: SukoonSpacing.xs),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (delta != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: (negative ? scheme.error : scheme.primary)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      delta!,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: negative ? scheme.error : scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.sm),
            SukoonAnimatedCounter(
              value: value,
              suffix: suffix,
              style: context.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (sparkline != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.sm),
              SukoonSparkline(data: sparkline!, height: 36),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return card;
    return SukoonPressable(onTap: onTap, child: card);
  }
}

/// Tiny inline chart with a soft area fill and seed-dot endpoint.
class SukoonSparkline extends StatelessWidget {
  const SukoonSparkline({
    super.key,
    required this.data,
    this.height = 44,
    this.color,
  });

  /// Data points.
  final List<double> data;

  /// Chart height.
  final double height;

  /// Line color (defaults to primary).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          data: data,
          color: color ?? context.colors.primary,
          seed: context.colors.tertiary,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.data,
    required this.color,
    required this.seed,
  });

  final List<double> data;
  final Color color;
  final Color seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final double minV = data.reduce(math.min);
    final double maxV = data.reduce(math.max);
    final double range = (maxV - minV).abs() < 0.001 ? 1 : maxV - minV;
    final List<Offset> points = <Offset>[
      for (int i = 0; i < data.length; i++)
        Offset(
          size.width * i / (data.length - 1),
          size.height - 4 - (size.height - 10) * (data[i] - minV) / range,
        ),
    ];
    final Path line = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final Offset prev = points[i - 1];
      final Offset curr = points[i];
      final double midX = (prev.dx + curr.dx) / 2;
      line.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }
    final Path area = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(points.last, 4, Paint()..color = seed);
    canvas.drawCircle(
      points.last,
      4,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) => old.data != data;
}

/// Vertical timeline with seed nodes.
class SukoonTimeline extends StatelessWidget {
  const SukoonTimeline({super.key, required this.items});

  /// Timeline entries.
  final List<({String title, String? subtitle, bool done})> items;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      children: <Widget>[
        for (int i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Column(
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: items[i].done
                            ? scheme.primary
                            : scheme.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: items[i].done
                          ? Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: scheme.onPrimary,
                            )
                          : Center(
                              child: SukoonSeedDot(
                                size: 7,
                                color: scheme.tertiary,
                              ),
                            ),
                    ),
                    if (i < items.length - 1)
                      Expanded(
                        child: Container(
                          width: 2.5,
                          color: items[i].done
                              ? scheme.primary.withValues(alpha: 0.45)
                              : scheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: SukoonSpacing.md),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < items.length - 1 ? SukoonSpacing.lg : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          items[i].title,
                          style: context.textTheme.titleSmall,
                        ),
                        if (items[i].subtitle != null)
                          Text(
                            items[i].subtitle!,
                            style: context.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Accordion group (FAQ style) with petal cards.
class SukoonAccordion extends StatelessWidget {
  const SukoonAccordion({super.key, required this.items});

  /// Question/answer pairs.
  final List<({String title, String body})> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < items.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: SukoonSpacing.sm),
          ExpansionTile(
            title: Text(items[i].title),
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  items[i].body,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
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

/// Speed-dial FAB: petal main button, blooming mini actions.
class SukoonSpeedDialFab extends StatefulWidget {
  const SukoonSpeedDialFab({
    super.key,
    required this.actions,
    this.icon = Icons.add_rounded,
  });

  /// Mini actions.
  final List<({IconData icon, String label, VoidCallback onTap})> actions;

  /// Main button icon.
  final IconData icon;

  @override
  State<SukoonSpeedDialFab> createState() => _SukoonSpeedDialFabState();
}

class _SukoonSpeedDialFabState extends State<SukoonSpeedDialFab> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (_open)
          for (int i = widget.actions.length - 1; i >= 0; i--)
            SukoonBloomIn(
              index: widget.actions.length - 1 - i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: SukoonSpacing.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: ShapeDecoration(
                        color: scheme.surfaceBright,
                        shape: const SukoonPetalBorder(
                          radius: 14,
                          seedRadius: 6,
                        ),
                      ),
                      child: Text(
                        widget.actions[i].label,
                        style: context.textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: SukoonSpacing.sm),
                    FloatingActionButton.small(
                      heroTag: 'sukoon-dial-$i',
                      onPressed: () {
                        setState(() => _open = false);
                        widget.actions[i].onTap();
                      },
                      child: Icon(widget.actions[i].icon),
                    ),
                  ],
                ),
              ),
            ),
        FloatingActionButton(
          heroTag: 'sukoon-dial-main',
          onPressed: () {
            HapticFeedback.selectionClick();
            setState(() => _open = !_open);
          },
          child: AnimatedRotation(
            turns: _open ? 0.125 : 0,
            duration: SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            child: Icon(widget.icon),
          ),
        ),
      ],
    );
  }
}

/// Page indicator dots with a stretching seed pill for the active page.
class SukoonPageDots extends StatelessWidget {
  const SukoonPageDots({super.key, required this.count, required this.index});

  /// Page count.
  final int count;

  /// Active page.
  final int index;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          AnimatedContainer(
            duration: SukoonMotion.bloom,
            curve: SukoonMotion.bloomCurve,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 26 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index
                  ? scheme.tertiary
                  : scheme.outline.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
      ],
    );
  }
}

/// Swipeable carousel with page dots.
class SukoonCarousel extends StatefulWidget {
  const SukoonCarousel({
    super.key,
    required this.children,
    this.height = 190,
    this.onPageChanged,
  });

  /// Pages.
  final List<Widget> children;

  /// Carousel height.
  final double height;

  /// Called with the new page index.
  final ValueChanged<int>? onPageChanged;

  @override
  State<SukoonCarousel> createState() => _SukoonCarouselState();
}

class _SukoonCarouselState extends State<SukoonCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.children.length,
            onPageChanged: (int i) {
              setState(() => _index = i);
              widget.onPageChanged?.call(i);
            },
            itemBuilder: (BuildContext context, int i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: widget.children[i],
            ),
          ),
        ),
        const SizedBox(height: SukoonSpacing.sm),
        SukoonPageDots(count: widget.children.length, index: _index),
      ],
    );
  }
}
