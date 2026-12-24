// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Kits v6 (part B): phone-grade kits in Sukoon's own identity —
// a device radar, compass and bubble level; a shortcuts/automation
// builder; screen-time, battery-health, focus-mode and app-library
// dashboards; and memories, notes, reminders, mail, files, translate,
// dialer, contacts and maps-sheet kits.
//
// Every kit is an original Sukoon design (calm ivory stone, sage-teal,
// golden seed highlights, petal corners) — no platform assets, names or
// trademarks. Colors come from the active theme [ColorScheme], Arabic
// strings are overridable defaults, layouts are RTL-first and fit a
// 390dp phone width, and reduced-motion is honoured throughout. All
// sample data is local; no network, no new dependencies.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../divider.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../reorderable_list.dart';
import '../../input_decorator.dart';
import '../../text_field.dart';
import '../app/sukoon_app.dart';
import '../charts/sukoon_charts.dart';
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

/// A padded petal card wrapping one kit.
class _KitCard extends StatelessWidget {
  const _KitCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.lg),
      decoration: _petalCard(context.colors),
      child: child,
    );
  }
}

/// Kit title row: title + optional subtitle, trailing widget at the end.
class _KitHeader extends StatelessWidget {
  const _KitHeader({required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: SukoonSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}

/// Small round icon button (44dp touch target by default).
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
    this.size = 44,
    this.fillColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final double size;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color bg =
        fillColor ?? (filled ? colors.primary : colors.surfaceContainerHighest);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      enabled: onTap != null,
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
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(
            icon,
            size: size * 0.5,
            color: filled || fillColor != null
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

/// Pill chip, optionally selectable.
class _KitChip extends StatelessWidget {
  const _KitChip({
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color fg = selected
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;
    final Widget chip = IntrinsicWidth(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.sm,
          vertical: SukoonSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryContainer
              : colors.surfaceContainerHighest.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(SukoonRadius.pill),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return chip;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap!();
        },
        child: chip,
      ),
    );
  }
}

/// Sukoon toggle switch (seed dot slides inside a pill track).
class _KitToggle extends StatelessWidget {
  const _KitToggle({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final bool value;
  final String label;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool reduce = context.reduceMotion;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      toggled: value,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(!value);
        },
        child: AnimatedContainer(
          duration: reduce ? Duration.zero : const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          width: 54,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? colors.primary : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
            border: Border.all(
              color: value ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: AnimatedAlign(
            duration: reduce
                ? Duration.zero
                : const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: value ? colors.onPrimary : colors.onSurfaceVariant,
                shape: BoxShape.circle,
              ),
              child: value
                  ? Icon(Icons.check_rounded, size: 15, color: colors.primary)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded search field used by library / contacts / maps kits.
class _KitSearchField extends StatelessWidget {
  const _KitSearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(SukoonRadius.pill),
      borderSide: BorderSide(color: colors.outlineVariant),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          Icons.search_rounded,
          size: 20,
          color: colors.onSurfaceVariant,
        ),
        filled: true,
        fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.6),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.md,
          vertical: SukoonSpacing.sm,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 1.6),
        ),
      ),
    );
  }
}

/// Initials avatar in a petal-ish rounded square.
class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({
    required this.name,
    this.size = 46,
    this.seed = 0,
    this.icon,
  });

  final String name;
  final double size;
  final int seed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<Color> fills = <Color>[
      colors.primaryContainer,
      colors.secondaryContainer,
      colors.tertiaryContainer,
    ];
    final List<Color> inks = <Color>[
      colors.onPrimaryContainer,
      colors.onSecondaryContainer,
      colors.onTertiaryContainer,
    ];
    final int i = seed.abs() % fills.length;
    final String initial = name.trim().isEmpty
        ? '؟'
        : name.trim().characters.first;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fills[i],
        borderRadius: SukoonRadius.petalSmall,
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(icon, size: size * 0.52, color: inks[i])
          : Text(
              initial,
              style: context.textTheme.titleMedium?.copyWith(
                color: inks[i],
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// 1. Radar / compass / level
// ---------------------------------------------------------------------------

/// One nearby device on [SukoonRadarKit].
class SukoonRadarDevice {
  const SukoonRadarDevice({
    required this.name,
    required this.icon,
    required this.distanceMeters,
    required this.angleDegrees,
    this.detail,
  });

  /// Device name, e.g. `سماعاتي`.
  final String name;

  /// Device glyph.
  final IconData icon;

  /// Distance from the phone, in metres.
  final double distanceMeters;

  /// Bearing on the radar: 0° is up (north), growing clockwise.
  final double angleDegrees;

  /// Optional detail line, e.g. battery or signal.
  final String? detail;
}

/// Nearby-device radar: a sweeping seed-gold beam over concentric
/// distance rings, device pins that bloom as the beam passes, and a
/// tappable device list underneath.
///
/// ```dart
/// SukoonRadarKit(onDeviceSelected: (d) => openDevice(d))
/// ```
///
/// Reduced-motion renders a still radar with the beam parked.
class SukoonRadarKit extends StatefulWidget {
  const SukoonRadarKit({
    super.key,
    this.devices = defaultDevices,
    this.maxRangeMeters = 30,
    this.title = 'الأجهزة القريبة',
    this.subtitle = 'جارٍ البحث حولك…',
    this.onDeviceSelected,
  });

  /// Devices to plot.
  final List<SukoonRadarDevice> devices;

  /// Distance mapped to the outer ring.
  final double maxRangeMeters;

  /// Card title.
  final String title;

  /// Card subtitle.
  final String subtitle;

  /// Called when a pin or list row is tapped.
  final ValueChanged<SukoonRadarDevice>? onDeviceSelected;

  /// Calm Arabic sample devices.
  static const List<SukoonRadarDevice> defaultDevices = <SukoonRadarDevice>[
    SukoonRadarDevice(
      name: 'سماعات سكون',
      icon: Icons.headphones_rounded,
      distanceMeters: 3.2,
      angleDegrees: 40,
      detail: 'البطارية ٨٢٪',
    ),
    SukoonRadarDevice(
      name: 'ساعتي',
      icon: Icons.watch_rounded,
      distanceMeters: 6.5,
      angleDegrees: 150,
      detail: 'متصلة',
    ),
    SukoonRadarDevice(
      name: 'مكبر الصالون',
      icon: Icons.speaker_rounded,
      distanceMeters: 12,
      angleDegrees: 235,
      detail: 'إشارة قوية',
    ),
    SukoonRadarDevice(
      name: 'لوحة المفاتيح',
      icon: Icons.keyboard_rounded,
      distanceMeters: 18,
      angleDegrees: 315,
      detail: 'إشارة متوسطة',
    ),
  ];

  @override
  State<SukoonRadarKit> createState() => _SukoonRadarKitState();
}

class _SukoonRadarKitState extends State<SukoonRadarKit>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  SukoonRadarDevice? _selected;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _sweep.stop();
      _sweep.value = 0.12;
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  void _select(SukoonRadarDevice device) {
    HapticFeedback.selectionClick();
    setState(() => _selected = device);
    widget.onDeviceSelected?.call(device);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: widget.subtitle,
            trailing: _KitChip(
              label: '${widget.devices.length} أجهزة',
              icon: Icons.radar_rounded,
              selected: true,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: SizedBox(
              width: 264,
              height: 264,
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (BuildContext context, Widget? child) {
                  final double beam = _sweep.value * 360;
                  return Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _RadarPainter(
                            beamDegrees: beam,
                            ring: colors.primary.withValues(alpha: 0.28),
                            fill: colors.primaryContainer.withValues(
                              alpha: 0.35,
                            ),
                            beamColor: colors.tertiary,
                          ),
                        ),
                      ),
                      // Centre: this phone.
                      Center(
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: colors.surface, width: 3),
                          ),
                          child: Icon(
                            Icons.smartphone_rounded,
                            size: 17,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                      for (final SukoonRadarDevice d in widget.devices)
                        _pin(context, d, beam),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < widget.devices.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: SukoonSpacing.xs),
            _deviceRow(context, widget.devices[i]),
          ],
        ],
      ),
    );
  }

  Widget _pin(BuildContext context, SukoonRadarDevice d, double beam) {
    final ColorScheme colors = context.colors;
    const double size = 264;
    final double fraction = (d.distanceMeters / widget.maxRangeMeters).clamp(
      0.14,
      0.92,
    );
    final double rad = (d.angleDegrees - 90) * math.pi / 180;
    final double r = fraction * size / 2;
    final double x = size / 2 + r * math.cos(rad);
    final double y = size / 2 + r * math.sin(rad);
    // Bloom as the beam passes the pin's bearing.
    double delta = (beam - d.angleDegrees) % 360;
    if (delta < 0) delta += 360;
    final double glow = delta < 70 ? 1 - delta / 70 : 0;
    final bool selected = _selected == d;
    final double pin = 38 + glow * 6;
    return Positioned(
      left: x - pin / 2,
      top: y - pin / 2,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        button: true,
        selected: selected,
        label: '${d.name}، على بعد ${d.distanceMeters} متر',
        child: GestureDetector(
          onTap: () => _select(d),
          child: Container(
            width: pin,
            height: pin,
            decoration: BoxDecoration(
              color: selected ? colors.tertiary : colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.tertiary.withValues(alpha: 0.35 + glow * 0.65),
                width: 1.6 + glow * 1.6,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.tertiary.withValues(alpha: glow * 0.45),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Icon(
              d.icon,
              size: 19,
              color: selected ? colors.onTertiary : colors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _deviceRow(BuildContext context, SukoonRadarDevice d) {
    final ColorScheme colors = context.colors;
    final bool selected = _selected == d;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: selected,
      label: d.name,
      child: GestureDetector(
        onTap: () => _select(d),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: SukoonSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: selected
                ? colors.primaryContainer.withValues(alpha: 0.65)
                : colors.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: Row(
            children: <Widget>[
              Icon(d.icon, size: 22, color: colors.primary),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      d.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (d.detail != null)
                      Text(
                        d.detail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              _KitChip(
                label: '${d.distanceMeters.toStringAsFixed(1)} م',
                icon: Icons.straighten_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  const _RadarPainter({
    required this.beamDegrees,
    required this.ring,
    required this.fill,
    required this.beamColor,
  });

  final double beamDegrees;
  final Color ring;
  final Color fill;
  final Color beamColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = fill);
    final Paint ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ring;
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(center, radius * i / 3, ringPaint);
    }
    // Cross hairs.
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      ringPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      ringPaint,
    );
    // Sweeping beam: layered wedges fading behind the leading edge.
    final Rect rect = Rect.fromCircle(center: center, radius: radius);
    for (int i = 0; i < 18; i++) {
      final double start = (beamDegrees - 90 - i * 3.2) * math.pi / 180;
      canvas.drawArc(
        rect,
        start,
        3.4 * math.pi / 180,
        true,
        Paint()..color = beamColor.withValues(alpha: 0.30 * (1 - i / 18)),
      );
    }
    final double edge = (beamDegrees - 90) * math.pi / 180;
    canvas.drawLine(
      center,
      center + Offset(math.cos(edge), math.sin(edge)) * radius,
      Paint()
        ..color = beamColor
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.beamDegrees != beamDegrees ||
      old.ring != ring ||
      old.fill != fill ||
      old.beamColor != beamColor;
}

/// Arabic eight-wind cardinal name for a [heading] in degrees
/// (0° = شمال, 90° = شرق, …). Headings wrap into 0..360.
String sukoonCompassCardinal(double heading) {
  const List<String> winds = <String>[
    'شمال',
    'شمال شرقي',
    'شرق',
    'جنوب شرقي',
    'جنوب',
    'جنوب غربي',
    'غرب',
    'شمال غربي',
  ];
  final double wrapped = ((heading % 360) + 360) % 360;
  return winds[((wrapped + 22.5) ~/ 45) % 8];
}

/// Compass kit: drag sideways to rotate the heading; the dial turns
/// under a fixed seed needle, with a degrees + Arabic cardinal readout.
///
/// ```dart
/// SukoonCompassKit(initialHeading: 42, onHeadingChanged: print)
/// ```
class SukoonCompassKit extends StatefulWidget {
  const SukoonCompassKit({
    super.key,
    this.initialHeading = 32,
    this.title = 'البوصلة',
    this.onHeadingChanged,
  });

  /// Starting heading in degrees (0 = north, clockwise).
  final double initialHeading;

  /// Card title.
  final String title;

  /// Called with the wrapped 0..360 heading while dragging.
  final ValueChanged<double>? onHeadingChanged;

  @override
  State<SukoonCompassKit> createState() => _SukoonCompassKitState();
}

class _SukoonCompassKitState extends State<SukoonCompassKit> {
  late double _heading = _wrap(widget.initialHeading);

  static double _wrap(double deg) => ((deg % 360) + 360) % 360;

  void _drag(DragUpdateDetails details) {
    setState(() => _heading = _wrap(_heading + details.delta.dx * 0.6));
    widget.onHeadingChanged?.call(_heading);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final String cardinal = sukoonCompassCardinal(_heading);
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: 'اسحب لتدوير الاتجاه',
            trailing: Icon(
              Icons.explore_rounded,
              color: colors.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: 'الاتجاه ${_heading.round()} درجة، $cardinal',
              child: GestureDetector(
                onHorizontalDragUpdate: _drag,
                child: SizedBox(
                  width: 252,
                  height: 252,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _CompassPainter(
                            heading: _heading,
                            tick: colors.onSurfaceVariant,
                            major: colors.primary,
                            face: colors.surfaceContainerHighest.withValues(
                              alpha: 0.55,
                            ),
                            ring: colors.outlineVariant,
                          ),
                        ),
                      ),
                      for (final (String label, double at)
                          in <(String, double)>[
                            ('ش', 0),
                            ('شرق', 90),
                            ('ج', 180),
                            ('غرب', 270),
                          ])
                        _cardinalMark(context, label, at),
                      // Fixed needle.
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.navigation_rounded,
                              size: 34,
                              color: colors.tertiary,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_heading.round()}°',
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              cardinal,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _RoundButton(
                icon: Icons.remove_rounded,
                label: 'تدوير عكس الاتجاه',
                onTap: () {
                  setState(() => _heading = _wrap(_heading - 15));
                  widget.onHeadingChanged?.call(_heading);
                },
              ),
              const SizedBox(width: SukoonSpacing.md),
              _KitChip(label: cardinal, icon: Icons.explore_rounded),
              const SizedBox(width: SukoonSpacing.md),
              _RoundButton(
                icon: Icons.add_rounded,
                label: 'تدوير مع الاتجاه',
                onTap: () {
                  setState(() => _heading = _wrap(_heading + 15));
                  widget.onHeadingChanged?.call(_heading);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cardinalMark(BuildContext context, String label, double at) {
    final ColorScheme colors = context.colors;
    const double size = 252;
    final double rad = (at - _heading - 90) * math.pi / 180;
    final double r = size / 2 - 26;
    final double x = size / 2 + r * math.cos(rad);
    final double y = size / 2 + r * math.sin(rad);
    return Positioned(
      left: x - 22,
      top: y - 13,
      width: 44,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: context.textTheme.titleSmall?.copyWith(
          color: at == 0 ? colors.tertiary : colors.onSurfaceVariant,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter({
    required this.heading,
    required this.tick,
    required this.major,
    required this.face,
    required this.ring,
  });

  final double heading;
  final Color tick;
  final Color major;
  final Color face;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = face);
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = ring,
    );
    for (int deg = 0; deg < 360; deg += 5) {
      final bool isMajor = deg % 45 == 0;
      final double rad = (deg - heading - 90) * math.pi / 180;
      final Offset dir = Offset(math.cos(rad), math.sin(rad));
      final double inner = radius - (isMajor ? 18 : 11);
      canvas.drawLine(
        center + dir * inner,
        center + dir * (radius - 5),
        Paint()
          ..color = isMajor ? major : tick.withValues(alpha: 0.55)
          ..strokeWidth = isMajor ? 2.6 : 1.4
          ..strokeCap = StrokeCap.round,
      );
    }
    // Seed marker at north.
    final double north = (-heading - 90) * math.pi / 180;
    canvas.drawCircle(
      center + Offset(math.cos(north), math.sin(north)) * (radius - 5),
      4,
      Paint()..color = major,
    );
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.heading != heading ||
      old.tick != tick ||
      old.major != major ||
      old.face != face ||
      old.ring != ring;
}

/// Bubble level: drag to tilt; the golden bubble drifts inside the
/// rings and the readout shows the tilt angle. Within 1.5° the kit
/// declares the surface level (مستوٍ) and the bubble turns sage.
///
/// ```dart
/// SukoonLevelKit(onTiltChanged: (tilt) => print(tilt))
/// ```
class SukoonLevelKit extends StatefulWidget {
  const SukoonLevelKit({
    super.key,
    this.title = 'ميزان التسوية',
    this.onTiltChanged,
  });

  /// Card title.
  final String title;

  /// Called with the tilt in degrees (dx = sideways, dy = forward).
  final ValueChanged<Offset>? onTiltChanged;

  @override
  State<SukoonLevelKit> createState() => _SukoonLevelKitState();
}

class _SukoonLevelKitState extends State<SukoonLevelKit> {
  Offset _tilt = const Offset(6, -4);
  static const double _maxTilt = 30;

  double get _angle => _tilt.distance;
  bool get _level => _angle <= 1.5;

  void _drag(DragUpdateDetails details) {
    setState(() {
      _tilt = Offset(
        (_tilt.dx + details.delta.dx * 0.18).clamp(-_maxTilt, _maxTilt),
        (_tilt.dy + details.delta.dy * 0.18).clamp(-_maxTilt, _maxTilt),
      );
    });
    widget.onTiltChanged?.call(_tilt);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color bubble = _level ? colors.primary : colors.tertiary;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: 'اسحب لمحاكاة الميل',
            trailing: _KitChip(
              label: _level ? 'مستوٍ' : 'مائل',
              icon: _level
                  ? Icons.check_circle_rounded
                  : Icons.swap_horiz_rounded,
              selected: _level,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Center(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label:
                  'زاوية الميل ${_angle.toStringAsFixed(1)} درجة'
                  '${_level ? '، السطح مستوٍ' : ''}',
              child: GestureDetector(
                onPanUpdate: _drag,
                child: SizedBox(
                  width: 240,
                  height: 240,
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _LevelPainter(
                            ring: colors.primary.withValues(alpha: 0.3),
                            fill: colors.primaryContainer.withValues(
                              alpha: 0.35,
                            ),
                            target: bubble,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment(
                          (_tilt.dx / _maxTilt) * 0.72,
                          (_tilt.dy / _maxTilt) * 0.72,
                        ),
                        child: AnimatedContainer(
                          duration: context.reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 160),
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: const Alignment(-0.35, -0.4),
                              colors: <Color>[
                                bubble.withValues(alpha: 0.55),
                                bubble,
                              ],
                            ),
                            border: Border.all(color: colors.surface, width: 3),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: bubble.withValues(alpha: 0.4),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            _level
                                ? Icons.check_rounded
                                : Icons.circle_outlined,
                            color: colors.onPrimary,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: _readout(
                  context,
                  'الميل الكلي',
                  '${_angle.toStringAsFixed(1)}°',
                ),
              ),
              Expanded(
                child: _readout(
                  context,
                  'جانبي',
                  '${_tilt.dx.abs().toStringAsFixed(1)}°',
                ),
              ),
              Expanded(
                child: _readout(
                  context,
                  'أمامي',
                  '${_tilt.dy.abs().toStringAsFixed(1)}°',
                ),
              ),
              _RoundButton(
                icon: Icons.restart_alt_rounded,
                label: 'تصفير الميزان',
                size: 40,
                onTap: () {
                  setState(() => _tilt = Offset.zero);
                  widget.onTiltChanged?.call(_tilt);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _readout(BuildContext context, String label, String value) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: context.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _LevelPainter extends CustomPainter {
  const _LevelPainter({
    required this.ring,
    required this.fill,
    required this.target,
  });

  final Color ring;
  final Color fill;
  final Color target;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2;
    canvas.drawCircle(center, radius, Paint()..color = fill);
    final Paint ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = ring;
    for (final double f in <double>[1, 0.66, 0.34]) {
      canvas.drawCircle(center, radius * f, ringPaint);
    }
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      ringPaint,
    );
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      ringPaint,
    );
    // Centre target ring the bubble must settle into.
    canvas.drawCircle(
      center,
      30,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = target,
    );
  }

  @override
  bool shouldRepaint(_LevelPainter old) =>
      old.ring != ring || old.fill != fill || old.target != target;
}

// ---------------------------------------------------------------------------
// 2. Shortcuts / automation builder
// ---------------------------------------------------------------------------

/// What a [SukoonShortcutBlock] does.
enum SukoonShortcutKind {
  /// Opens an app.
  openApp,

  /// Sends a message.
  sendMessage,

  /// Toggles a focus mode.
  focusMode,

  /// Plays media.
  playMedia,

  /// Sets a timer.
  timer,

  /// Controls a smart-home device.
  smartHome,

  /// Runs a conditional branch.
  condition,

  /// Waits before the next step.
  wait,
}

/// One step in a [SukoonShortcutsBuilder] automation.
class SukoonShortcutBlock {
  const SukoonShortcutBlock({
    required this.kind,
    required this.label,
    required this.icon,
    this.detail,
  });

  /// Step category (drives the accent colour).
  final SukoonShortcutKind kind;

  /// Step title, e.g. `افتح تطبيق الموسيقى`.
  final String label;

  /// Step glyph.
  final IconData icon;

  /// Optional detail line under the label.
  final String? detail;

  @override
  bool operator ==(Object other) =>
      other is SukoonShortcutBlock &&
      other.kind == kind &&
      other.label == label &&
      other.icon == icon &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(kind, label, icon, detail);
}

/// Automation builder: a fixed trigger block on top, then action
/// blocks you can add from the palette, remove, and drag to reorder.
/// The run button walks the steps with a seed-gold highlight.
///
/// ```dart
/// SukoonShortcutsBuilder(
///   onChanged: (blocks) => save(blocks),
///   onRunComplete: () => toast('انتهى'),
/// )
/// ```
class SukoonShortcutsBuilder extends StatefulWidget {
  const SukoonShortcutsBuilder({
    super.key,
    this.title = 'اختصار الصباح',
    this.triggerLabel = 'عند إيقاف المنبّه',
    this.triggerIcon = Icons.alarm_rounded,
    this.initialBlocks = defaultBlocks,
    this.palette = defaultPalette,
    this.onChanged,
    this.onRunComplete,
  });

  /// Card title.
  final String title;

  /// Trigger block label.
  final String triggerLabel;

  /// Trigger block glyph.
  final IconData triggerIcon;

  /// Starting action blocks.
  final List<SukoonShortcutBlock> initialBlocks;

  /// Blocks offered in the add palette.
  final List<SukoonShortcutBlock> palette;

  /// Called with the full block list after add / remove / reorder.
  final ValueChanged<List<SukoonShortcutBlock>>? onChanged;

  /// Called when a run finishes its last step.
  final VoidCallback? onRunComplete;

  /// Default morning routine.
  static const List<SukoonShortcutBlock> defaultBlocks = <SukoonShortcutBlock>[
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.smartHome,
      label: 'افتح الستائر',
      icon: Icons.blinds_rounded,
      detail: 'غرفة النوم',
    ),
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.playMedia,
      label: 'شغّل قائمة الهدوء',
      icon: Icons.music_note_rounded,
      detail: 'صوت منخفض',
    ),
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.sendMessage,
      label: 'أرسل صباح الخير',
      icon: Icons.chat_bubble_rounded,
      detail: 'إلى العائلة',
    ),
  ];

  /// Default add-palette.
  static const List<SukoonShortcutBlock> defaultPalette = <SukoonShortcutBlock>[
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.openApp,
      label: 'افتح تطبيقًا',
      icon: Icons.apps_rounded,
    ),
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.focusMode,
      label: 'فعّل وضع التركيز',
      icon: Icons.nightlight_round,
    ),
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.timer,
      label: 'مؤقّت ١٠ دقائق',
      icon: Icons.timer_rounded,
    ),
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.condition,
      label: 'إذا كان الطقس ممطرًا',
      icon: Icons.alt_route_rounded,
    ),
    SukoonShortcutBlock(
      kind: SukoonShortcutKind.wait,
      label: 'انتظر دقيقة',
      icon: Icons.hourglass_bottom_rounded,
    ),
  ];

  @override
  State<SukoonShortcutsBuilder> createState() => _SukoonShortcutsBuilderState();
}

class _SukoonShortcutsBuilderState extends State<SukoonShortcutsBuilder> {
  late final List<SukoonShortcutBlock> _blocks = List<SukoonShortcutBlock>.of(
    widget.initialBlocks,
  );
  int _runningIndex = -1;
  Timer? _runTimer;

  bool get _running => _runningIndex >= 0;

  @override
  void dispose() {
    _runTimer?.cancel();
    super.dispose();
  }

  void _emit() =>
      widget.onChanged?.call(List<SukoonShortcutBlock>.unmodifiable(_blocks));

  void _add(SukoonShortcutBlock block) {
    setState(() => _blocks.add(block));
    _emit();
  }

  void _remove(int index) {
    setState(() => _blocks.removeAt(index));
    _emit();
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final SukoonShortcutBlock block = _blocks.removeAt(oldIndex);
      _blocks.insert(newIndex, block);
    });
    HapticFeedback.selectionClick();
    _emit();
  }

  void _run() {
    if (_running || _blocks.isEmpty) return;
    HapticFeedback.mediumImpact();
    final Duration step = context.reduceMotion
        ? const Duration(milliseconds: 60)
        : const Duration(milliseconds: 520);
    setState(() => _runningIndex = 0);
    _runTimer = Timer.periodic(step, (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_runningIndex >= _blocks.length - 1) {
        timer.cancel();
        setState(() => _runningIndex = -1);
        widget.onRunComplete?.call();
      } else {
        HapticFeedback.selectionClick();
        setState(() => _runningIndex++);
      }
    });
  }

  Color _kindColor(ColorScheme colors, SukoonShortcutKind kind) {
    return switch (kind) {
      SukoonShortcutKind.openApp => colors.primary,
      SukoonShortcutKind.sendMessage => colors.secondary,
      SukoonShortcutKind.focusMode => colors.tertiary,
      SukoonShortcutKind.playMedia => colors.primary,
      SukoonShortcutKind.timer => colors.secondary,
      SukoonShortcutKind.smartHome => colors.tertiary,
      SukoonShortcutKind.condition => colors.primary,
      SukoonShortcutKind.wait => colors.onSurfaceVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: 'اسحب الخطوات لترتيبها',
            trailing: _RoundButton(
              icon: _running
                  ? Icons.hourglass_top_rounded
                  : Icons.play_arrow_rounded,
              label: 'تشغيل الاختصار',
              filled: true,
              onTap: _running || _blocks.isEmpty ? null : _run,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          // Trigger block (fixed, not reorderable).
          Container(
            padding: const EdgeInsets.all(SukoonSpacing.sm),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[colors.primary, colors.secondary],
              ),
              borderRadius: SukoonRadius.petalSmall,
            ),
            child: Row(
              children: <Widget>[
                Icon(widget.triggerIcon, color: colors.onPrimary, size: 26),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'المُشغِّل',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.onPrimary.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.triggerLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.bolt_rounded,
                  color: colors.onPrimary.withValues(alpha: 0.85),
                  size: 20,
                ),
              ],
            ),
          ),
          _connector(context),
          if (_blocks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.md),
              child: Text(
                'لا خطوات بعد — أضف خطوة من الأسفل',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _blocks.length,
              onReorderItem: _reorder,
              itemBuilder: (BuildContext context, int index) {
                return Column(
                  key: ValueKey<String>('block-$index-${_blocks[index].label}'),
                  children: <Widget>[
                    _blockRow(context, index),
                    if (index < _blocks.length - 1) _connector(context),
                  ],
                );
              },
            ),
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'أضف خطوة',
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final SukoonShortcutBlock block in widget.palette)
                _KitChip(
                  label: block.label,
                  icon: Icons.add_rounded,
                  onTap: _running ? null : () => _add(block),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _connector(BuildContext context) {
    return Center(
      child: Container(
        width: 2.5,
        height: 18,
        decoration: BoxDecoration(
          color: context.colors.primary.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _blockRow(BuildContext context, int index) {
    final ColorScheme colors = context.colors;
    final SukoonShortcutBlock block = _blocks[index];
    final bool active = index == _runningIndex;
    final Color accent = _kindColor(colors, block.kind);
    return AnimatedContainer(
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: active
            ? colors.tertiaryContainer
            : colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: SukoonRadius.petalSmall,
        border: Border.all(
          color: active ? colors.tertiary : colors.outlineVariant,
          width: active ? 2 : 1,
        ),
        boxShadow: active
            ? <BoxShadow>[
                BoxShadow(
                  color: colors.tertiary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ]
            : const <BoxShadow>[],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: SukoonRadius.petalSmall,
            ),
            child: Icon(
              active ? Icons.play_arrow_rounded : block.icon,
              color: accent,
              size: 21,
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${index + 1}. ${block.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (block.detail != null)
                  Text(
                    block.detail!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          _RoundButton(
            icon: Icons.close_rounded,
            label: 'حذف خطوة ${block.label}',
            size: 36,
            onTap: _running ? null : () => _remove(index),
          ),
          ReorderableDragStartListener(
            index: index,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: 'اسحب لإعادة ترتيب ${block.label}',
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 2),
                child: Icon(
                  Icons.drag_handle_rounded,
                  color: colors.onSurfaceVariant,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Dashboards: screen time / battery health / focus / app library
// ---------------------------------------------------------------------------

/// One app category row in [SukoonScreenTimeDashboard].
class SukoonUsageCategory {
  const SukoonUsageCategory({
    required this.name,
    required this.icon,
    required this.minutes,
  });

  /// Category name, e.g. `تواصل اجتماعي`.
  final String name;

  /// Category glyph.
  final IconData icon;

  /// Minutes used today.
  final int minutes;
}

/// Screen-time dashboard: today's total, pickups and notifications,
/// and animated usage bars per app category.
///
/// ```dart
/// SukoonScreenTimeDashboard(pickups: 64, notifications: 112)
/// ```
class SukoonScreenTimeDashboard extends StatelessWidget {
  const SukoonScreenTimeDashboard({
    super.key,
    this.categories = defaultCategories,
    this.pickups = 58,
    this.notifications = 96,
    this.title = 'وقت الشاشة',
    this.subtitle = 'اليوم',
  });

  /// Usage per category.
  final List<SukoonUsageCategory> categories;

  /// Times the phone was picked up.
  final int pickups;

  /// Notifications received.
  final int notifications;

  /// Card title.
  final String title;

  /// Card subtitle.
  final String subtitle;

  /// Sample usage.
  static const List<SukoonUsageCategory> defaultCategories =
      <SukoonUsageCategory>[
        SukoonUsageCategory(
          name: 'تواصل اجتماعي',
          icon: Icons.forum_rounded,
          minutes: 132,
        ),
        SukoonUsageCategory(
          name: 'فيديو',
          icon: Icons.play_circle_rounded,
          minutes: 94,
        ),
        SukoonUsageCategory(
          name: 'إنتاجية',
          icon: Icons.work_rounded,
          minutes: 71,
        ),
        SukoonUsageCategory(
          name: 'قراءة وأخبار',
          icon: Icons.menu_book_rounded,
          minutes: 43,
        ),
        SukoonUsageCategory(
          name: 'ألعاب',
          icon: Icons.sports_esports_rounded,
          minutes: 26,
        ),
      ];

  static String _formatMinutes(int minutes) {
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    if (h == 0) return '$m د';
    return m == 0 ? '$h س' : '$h س $m د';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final int total = categories.fold<int>(
      0,
      (int sum, SukoonUsageCategory c) => sum + c.minutes,
    );
    final int maxMinutes = categories.fold<int>(
      1,
      (int m, SukoonUsageCategory c) => math.max(m, c.minutes),
    );
    final List<Color> palette = <Color>[
      colors.primary,
      colors.tertiary,
      colors.secondary,
      colors.primary.withValues(alpha: 0.65),
      colors.tertiary.withValues(alpha: 0.65),
    ];
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: title,
            subtitle: subtitle,
            trailing: Icon(
              Icons.hourglass_top_rounded,
              color: colors.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    _formatMinutes(total),
                    maxLines: 1,
                    style: context.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Text(
                    'إجمالي اليوم',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < categories.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: SukoonSpacing.sm),
            _usageRow(
              context,
              categories[i],
              categories[i].minutes / maxMinutes,
              palette[i % palette.length],
            ),
          ],
          const SizedBox(height: SukoonSpacing.lg),
          Row(
            children: <Widget>[
              Expanded(
                child: _statTile(
                  context,
                  Icons.pan_tool_alt_rounded,
                  '$pickups',
                  'مرة التقطت الهاتف',
                ),
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: _statTile(
                  context,
                  Icons.notifications_rounded,
                  '$notifications',
                  'إشعارًا وصل إليك',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _usageRow(
    BuildContext context,
    SukoonUsageCategory category,
    double fraction,
    Color color,
  ) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: '${category.name}: ${_formatMinutes(category.minutes)}',
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: SukoonRadius.petalSmall,
            ),
            child: Icon(category.icon, size: 20, color: color),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      _formatMinutes(category.minutes),
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    return Stack(
                      children: <Widget>[
                        Container(
                          height: 9,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                        ),
                        AnimatedContainer(
                          duration: context.reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          height: 9,
                          width: c.maxWidth * fraction.clamp(0.03, 1),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                color.withValues(alpha: 0.75),
                                color,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.pill,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statTile(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final ColorScheme colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: SukoonRadius.petalSmall,
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 24, color: colors.primary),
          const SizedBox(width: SukoonSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  value,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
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

/// Battery-health dashboard: maximum-capacity percentage with a ring,
/// charge cycles, and a monthly capacity bar chart (reuses
/// [SukoonBarChart] from the charts pack).
///
/// ```dart
/// SukoonBatteryHealthDashboard(healthPercent: 91, cycles: 412)
/// ```
class SukoonBatteryHealthDashboard extends StatelessWidget {
  const SukoonBatteryHealthDashboard({
    super.key,
    this.healthPercent = 92,
    this.cycles = 386,
    this.monthlyCapacity = const <double>[
      100,
      100,
      99,
      99,
      98,
      97,
      96,
      95,
      94,
      93,
      92,
      92,
    ],
    this.title = 'صحة البطارية',
    this.subtitle = 'السعة القصوى مقارنة ببطارية جديدة',
  });

  /// Maximum capacity as a percentage of design capacity (0..100).
  final int healthPercent;

  /// Completed charge cycles.
  final int cycles;

  /// Monthly maximum-capacity history for the bar chart.
  final List<double> monthlyCapacity;

  /// Card title.
  final String title;

  /// Card subtitle.
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool healthy = healthPercent >= 80;
    final Color accent = healthy ? colors.primary : colors.error;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: title,
            subtitle: subtitle,
            trailing: _KitChip(
              label: healthy ? 'حالة جيدة' : 'تحتاج صيانة',
              icon: healthy
                  ? Icons.battery_full_rounded
                  : Icons.battery_alert_rounded,
              selected: healthy,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              SukoonActivityRings(
                size: 118,
                strokeWidth: 13,
                rings: <SukoonRingData>[
                  SukoonRingData(
                    value: healthPercent / 100,
                    label: 'السعة القصوى',
                    color: accent,
                    icon: Icons.bolt_rounded,
                  ),
                ],
                center: Text(
                  '$healthPercent٪',
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                semanticLabel: 'السعة القصوى $healthPercent بالمئة',
              ),
              const SizedBox(width: SukoonSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _fact(
                      context,
                      Icons.autorenew_rounded,
                      '$cycles دورة شحن',
                      'دورات مكتملة حتى الآن',
                    ),
                    const SizedBox(height: SukoonSpacing.sm),
                    _fact(
                      context,
                      Icons.battery_charging_full_rounded,
                      'شحن محسّن مفعّل',
                      'يتوقف عند ٨٠٪ ليلًا لحماية البطارية',
                    ),
                    const SizedBox(height: SukoonSpacing.sm),
                    _fact(
                      context,
                      Icons.thermostat_rounded,
                      'حرارة طبيعية',
                      'أداء الذروة متاح بالكامل',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'السعة عبر الشهور',
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          SukoonBarChart(
            height: 132,
            showGrid: false,
            bars: <SukoonBarData>[
              for (int i = 0; i < monthlyCapacity.length; i++)
                SukoonBarData(
                  value: monthlyCapacity[i],
                  label: i % 3 == 0 ? '${i + 1}' : null,
                ),
            ],
            maxValue: 105,
            semanticLabel: 'رسم بياني لسعة البطارية عبر الشهور',
          ),
        ],
      ),
    );
  }

  Widget _fact(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final ColorScheme colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 21, color: colors.primary),
        const SizedBox(width: SukoonSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One focus mode in [SukoonFocusModesPicker].
class SukoonFocusMode {
  const SukoonFocusMode({
    required this.id,
    required this.name,
    required this.icon,
    required this.allowedApps,
    this.schedule,
  });

  /// Stable id, e.g. `work`.
  final String id;

  /// Mode name, e.g. `العمل`.
  final String name;

  /// Mode glyph.
  final IconData icon;

  /// Apps allowed to notify in this mode.
  final List<String> allowedApps;

  /// Optional schedule line, e.g. `٩ص – ٥م`.
  final String? schedule;
}

/// Focus-modes picker: work / sleep / personal / driving cards, an
/// on-off toggle for the selected mode, and allowed-app chips you can
/// add or remove per mode.
///
/// ```dart
/// SukoonFocusModesPicker(onModeChanged: (mode, on) => apply(mode, on))
/// ```
class SukoonFocusModesPicker extends StatefulWidget {
  const SukoonFocusModesPicker({
    super.key,
    this.modes = defaultModes,
    this.title = 'أوضاع التركيز',
    this.onModeChanged,
  });

  /// Available modes.
  final List<SukoonFocusMode> modes;

  /// Card title.
  final String title;

  /// Called when a mode is toggled on or off.
  final void Function(SukoonFocusMode mode, bool enabled)? onModeChanged;

  /// Default four modes.
  static const List<SukoonFocusMode> defaultModes = <SukoonFocusMode>[
    SukoonFocusMode(
      id: 'work',
      name: 'العمل',
      icon: Icons.work_rounded,
      allowedApps: <String>['البريد', 'التقويم', 'المحادثات'],
      schedule: 'الأحد – الخميس، ٩ص – ٥م',
    ),
    SukoonFocusMode(
      id: 'sleep',
      name: 'النوم',
      icon: Icons.bedtime_rounded,
      allowedApps: <String>['المنبّه', 'المكالمات العائلية'],
      schedule: '١١م – ٧ص',
    ),
    SukoonFocusMode(
      id: 'personal',
      name: 'شخصي',
      icon: Icons.spa_rounded,
      allowedApps: <String>['الموسيقى', 'الصور', 'القراءة'],
    ),
    SukoonFocusMode(
      id: 'driving',
      name: 'القيادة',
      icon: Icons.directions_car_rounded,
      allowedApps: <String>['الخرائط', 'الموسيقى'],
      schedule: 'عند الاتصال بالسيارة',
    ),
  ];

  @override
  State<SukoonFocusModesPicker> createState() => _SukoonFocusModesPickerState();
}

class _SukoonFocusModesPickerState extends State<SukoonFocusModesPicker> {
  late SukoonFocusMode _selected = widget.modes.first;
  final Set<String> _enabled = <String>{};
  late final Map<String, Set<String>> _allowed = <String, Set<String>>{
    for (final SukoonFocusMode m in widget.modes)
      m.id: Set<String>.of(m.allowedApps),
  };

  static const List<String> _appPool = <String>[
    'البريد',
    'التقويم',
    'المحادثات',
    'الموسيقى',
    'الصور',
    'القراءة',
    'الخرائط',
    'المنبّه',
    'المكالمات العائلية',
    'الأخبار',
  ];

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool on = _enabled.contains(_selected.id);
    final Set<String> allowed = _allowed[_selected.id] ?? <String>{};
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: on
                ? 'وضع ${_selected.name} مفعّل الآن'
                : 'اختر وضعًا وفعّله',
            trailing: _KitToggle(
              value: on,
              label: 'تفعيل وضع ${_selected.name}',
              onChanged: (bool value) {
                setState(() {
                  if (value) {
                    _enabled.add(_selected.id);
                  } else {
                    _enabled.remove(_selected.id);
                  }
                });
                widget.onModeChanged?.call(_selected, value);
              },
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.modes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: SukoonSpacing.sm,
              crossAxisSpacing: SukoonSpacing.sm,
              childAspectRatio: 2.05,
            ),
            itemBuilder: (BuildContext context, int index) =>
                _modeCard(context, widget.modes[index]),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'تطبيقات مسموح لها بالإشعار في وضع ${_selected.name}',
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Wrap(
            spacing: SukoonSpacing.xs,
            runSpacing: SukoonSpacing.xs,
            children: <Widget>[
              for (final String app in _appPool)
                _KitChip(
                  label: app,
                  icon: allowed.contains(app)
                      ? Icons.check_rounded
                      : Icons.add_rounded,
                  selected: allowed.contains(app),
                  onTap: () => setState(() {
                    if (allowed.contains(app)) {
                      allowed.remove(app);
                    } else {
                      allowed.add(app);
                    }
                    _allowed[_selected.id] = allowed;
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeCard(BuildContext context, SukoonFocusMode mode) {
    final ColorScheme colors = context.colors;
    final bool selected = mode.id == _selected.id;
    final bool on = _enabled.contains(mode.id);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: selected,
      label: 'وضع ${mode.name}${on ? '، مفعّل' : ''}',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selected = mode);
        },
        child: AnimatedContainer(
          duration: context.reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 240),
          padding: const EdgeInsets.all(SukoonSpacing.sm),
          decoration: BoxDecoration(
            color: selected
                ? colors.primaryContainer.withValues(alpha: 0.8)
                : colors.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: on ? colors.primary : colors.surface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  mode.icon,
                  size: 22,
                  color: on ? colors.onPrimary : colors.primary,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      mode.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      on ? 'مفعّل' : (mode.schedule ?? 'يدوي'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: on ? colors.primary : colors.onSurfaceVariant,
                        fontWeight: on ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One app in [SukoonAppLibrary].
class SukoonLibraryApp {
  const SukoonLibraryApp({required this.name, required this.icon});

  /// App name.
  final String name;

  /// App glyph.
  final IconData icon;
}

/// One category folder in [SukoonAppLibrary].
class SukoonAppCategory {
  const SukoonAppCategory({required this.name, required this.apps});

  /// Category name, e.g. `إنتاجية`.
  final String name;

  /// Apps inside the folder.
  final List<SukoonLibraryApp> apps;
}

/// App library: category folders in a grid (tap one to unfold its
/// apps) plus a search field that filters every app across folders.
///
/// ```dart
/// SukoonAppLibrary(onAppSelected: (app) => launch(app))
/// ```
class SukoonAppLibrary extends StatefulWidget {
  const SukoonAppLibrary({
    super.key,
    this.categories = defaultCategories,
    this.title = 'مكتبة التطبيقات',
    this.searchHint = 'ابحث في التطبيقات',
    this.onAppSelected,
  });

  /// Category folders.
  final List<SukoonAppCategory> categories;

  /// Card title.
  final String title;

  /// Search field hint.
  final String searchHint;

  /// Called when an app tile is tapped.
  final ValueChanged<SukoonLibraryApp>? onAppSelected;

  /// Sample library.
  static const List<SukoonAppCategory> defaultCategories = <SukoonAppCategory>[
    SukoonAppCategory(
      name: 'إنتاجية',
      apps: <SukoonLibraryApp>[
        SukoonLibraryApp(name: 'الملاحظات', icon: Icons.note_alt_rounded),
        SukoonLibraryApp(name: 'التقويم', icon: Icons.calendar_month_rounded),
        SukoonLibraryApp(name: 'الملفات', icon: Icons.folder_rounded),
        SukoonLibraryApp(name: 'البريد', icon: Icons.mail_rounded),
      ],
    ),
    SukoonAppCategory(
      name: 'ترفيه',
      apps: <SukoonLibraryApp>[
        SukoonLibraryApp(name: 'الموسيقى', icon: Icons.music_note_rounded),
        SukoonLibraryApp(name: 'الفيديو', icon: Icons.play_circle_rounded),
        SukoonLibraryApp(name: 'الألعاب', icon: Icons.sports_esports_rounded),
        SukoonLibraryApp(name: 'الكتب', icon: Icons.menu_book_rounded),
      ],
    ),
    SukoonAppCategory(
      name: 'صحة ولياقة',
      apps: <SukoonLibraryApp>[
        SukoonLibraryApp(name: 'النشاط', icon: Icons.directions_run_rounded),
        SukoonLibraryApp(name: 'النوم', icon: Icons.bedtime_rounded),
        SukoonLibraryApp(name: 'التأمل', icon: Icons.spa_rounded),
      ],
    ),
    SukoonAppCategory(
      name: 'سفر وخرائط',
      apps: <SukoonLibraryApp>[
        SukoonLibraryApp(name: 'الخرائط', icon: Icons.map_rounded),
        SukoonLibraryApp(name: 'الطقس', icon: Icons.wb_sunny_rounded),
        SukoonLibraryApp(name: 'البوصلة', icon: Icons.explore_rounded),
      ],
    ),
  ];

  @override
  State<SukoonAppLibrary> createState() => _SukoonAppLibraryState();
}

class _SukoonAppLibraryState extends State<SukoonAppLibrary> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String? _openCategory;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SukoonLibraryApp> get _filtered {
    final String q = _query.trim();
    if (q.isEmpty) return const <SukoonLibraryApp>[];
    return <SukoonLibraryApp>[
      for (final SukoonAppCategory c in widget.categories)
        for (final SukoonLibraryApp app in c.apps)
          if (app.name.contains(q)) app,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool searching = _query.trim().isNotEmpty;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: 'مرتّبة تلقائيًا حسب النوع',
          ),
          const SizedBox(height: SukoonSpacing.md),
          _KitSearchField(
            controller: _search,
            hint: widget.searchHint,
            onChanged: (String value) => setState(() => _query = value),
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (searching) ...<Widget>[
            if (_filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.lg),
                child: Text(
                  'لا نتائج عن «${_query.trim()}»',
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              _appGrid(context, _filtered),
          ] else ...<Widget>[
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: SukoonSpacing.sm,
                crossAxisSpacing: SukoonSpacing.sm,
                childAspectRatio: 1.28,
              ),
              itemBuilder: (BuildContext context, int index) =>
                  _folder(context, widget.categories[index], index),
            ),
            if (_openCategory != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.md),
              Text(
                _openCategory!,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: SukoonSpacing.xs),
              _appGrid(
                context,
                widget.categories
                    .firstWhere(
                      (SukoonAppCategory c) => c.name == _openCategory,
                    )
                    .apps,
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _folder(BuildContext context, SukoonAppCategory category, int seed) {
    final ColorScheme colors = context.colors;
    final bool open = _openCategory == category.name;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: open,
      label: 'مجلد ${category.name}، ${category.apps.length} تطبيقات',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _openCategory = open ? null : category.name);
        },
        child: Container(
          padding: const EdgeInsets.all(SukoonSpacing.sm),
          decoration: BoxDecoration(
            color: open
                ? colors.primaryContainer.withValues(alpha: 0.75)
                : colors.surfaceContainerHighest.withValues(alpha: 0.55),
            borderRadius: SukoonRadius.petal,
            border: Border.all(
              color: open ? colors.primary : colors.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: <Widget>[
                    for (int i = 0; i < 4; i++)
                      if (i < category.apps.length)
                        Container(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: SukoonRadius.petalSmall,
                          ),
                          child: Icon(
                            category.apps[i].icon,
                            size: 20,
                            color: colors.primary,
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                  ],
                ),
              ),
              const SizedBox(height: SukoonSpacing.xs),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${category.apps.length}',
                    style: context.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appGrid(BuildContext context, List<SukoonLibraryApp> apps) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: apps.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: SukoonSpacing.sm,
        crossAxisSpacing: SukoonSpacing.sm,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (BuildContext context, int index) =>
          _appTile(context, apps[index], index),
    );
  }

  Widget _appTile(BuildContext context, SukoonLibraryApp app, int seed) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: app.name,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onAppSelected?.call(app);
        },
        child: Column(
          children: <Widget>[
            _InitialsAvatar(
              name: app.name,
              icon: app.icon,
              size: 54,
              seed: seed,
            ),
            const SizedBox(height: 5),
            Text(
              app.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textTheme.labelMedium?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Memories / notes / reminders / mail / files
// ---------------------------------------------------------------------------

/// One memory card in [SukoonMemoriesCarousel].
class SukoonMemory {
  const SukoonMemory({
    required this.title,
    required this.dateLabel,
    required this.icon,
    this.place,
  });

  /// Memory title, e.g. `غروب على النيل`.
  final String title;

  /// Date line, e.g. `قبل عام — ٢٤ ديسمبر`.
  final String dateLabel;

  /// Glyph drawn over the gradient "photo".
  final IconData icon;

  /// Optional place line.
  final String? place;
}

/// Memories carousel: swipeable gradient photo cards (no network
/// images — layered Sukoon gradients with a seed sun) with title,
/// date and page dots.
///
/// ```dart
/// SukoonMemoriesCarousel(onMemorySelected: (m) => open(m))
/// ```
class SukoonMemoriesCarousel extends StatefulWidget {
  const SukoonMemoriesCarousel({
    super.key,
    this.memories = defaultMemories,
    this.title = 'الذكريات',
    this.onMemorySelected,
  });

  /// Memory cards.
  final List<SukoonMemory> memories;

  /// Card title.
  final String title;

  /// Called when a card is tapped.
  final ValueChanged<SukoonMemory>? onMemorySelected;

  /// Sample memories.
  static const List<SukoonMemory> defaultMemories = <SukoonMemory>[
    SukoonMemory(
      title: 'غروب على النيل',
      dateLabel: 'قبل عام — ديسمبر',
      icon: Icons.wb_twilight_rounded,
      place: 'الكورنيش',
    ),
    SukoonMemory(
      title: 'رحلة البحر الأحمر',
      dateLabel: 'قبل عامين — أغسطس',
      icon: Icons.waves_rounded,
      place: 'الغردقة',
    ),
    SukoonMemory(
      title: 'عيد ميلاد أمي',
      dateLabel: 'قبل ٣ أعوام — مارس',
      icon: Icons.cake_rounded,
      place: 'بيت العائلة',
    ),
    SukoonMemory(
      title: 'أول ثلج',
      dateLabel: 'قبل ٤ أعوام — يناير',
      icon: Icons.ac_unit_rounded,
      place: 'سانت كاترين',
    ),
  ];

  @override
  State<SukoonMemoriesCarousel> createState() => _SukoonMemoriesCarouselState();
}

class _SukoonMemoriesCarouselState extends State<SukoonMemoriesCarousel> {
  final PageController _pages = PageController(viewportFraction: 0.92);
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: 'لحظات تستحق أن تعود',
            trailing: Icon(
              Icons.auto_awesome_rounded,
              color: colors.tertiary,
              size: 24,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SizedBox(
            height: 228,
            child: PageView.builder(
              controller: _pages,
              itemCount: widget.memories.length,
              onPageChanged: (int page) => setState(() => _page = page),
              itemBuilder: (BuildContext context, int index) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: _memoryCard(context, widget.memories[index], index),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (int i = 0; i < widget.memories.length; i++)
                AnimatedContainer(
                  duration: context.reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page ? colors.tertiary : colors.outlineVariant,
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _memoryCard(BuildContext context, SukoonMemory memory, int seed) {
    final ColorScheme colors = context.colors;
    final List<List<Color>> gradients = <List<Color>>[
      <Color>[colors.tertiary, colors.primary],
      <Color>[colors.primary, colors.secondary],
      <Color>[colors.secondary, colors.tertiary],
      <Color>[colors.primary.withValues(alpha: 0.8), colors.tertiary],
    ];
    final List<Color> gradient = gradients[seed % gradients.length];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: '${memory.title}، ${memory.dateLabel}',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onMemorySelected?.call(memory);
        },
        child: ClipRRect(
          borderRadius: SukoonRadius.petal,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: gradient,
                  ),
                ),
              ),
              // Seed sun + horizon hills, drawn — never a stock photo.
              PositionedDirectional(
                top: 26,
                end: 30,
                child: Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.tertiaryContainer.withValues(alpha: 0.9),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.tertiary.withValues(alpha: 0.55),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: -40,
                right: -40,
                bottom: -70,
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.14),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.elliptical(320, 90),
                    ),
                  ),
                ),
              ),
              Center(
                child: Icon(
                  memory.icon,
                  size: 54,
                  color: colors.onPrimary.withValues(alpha: 0.92),
                ),
              ),
              PositionedDirectional(
                start: SukoonSpacing.md,
                end: SukoonSpacing.md,
                bottom: SukoonSpacing.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      memory.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      memory.place == null
                          ? memory.dateLabel
                          : '${memory.dateLabel} • ${memory.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One note in [SukoonNotesKit].
class SukoonNote {
  const SukoonNote({
    required this.title,
    required this.body,
    required this.folder,
    this.pinned = false,
    this.checklist = const <String>[],
    this.dateLabel = 'اليوم',
  });

  /// Note title.
  final String title;

  /// Note preview text.
  final String body;

  /// Folder the note lives in.
  final String folder;

  /// Pinned notes float to the top section.
  final bool pinned;

  /// Optional checklist items (rendered with toggle circles).
  final List<String> checklist;

  /// Date line.
  final String dateLabel;
}

/// Notes kit: folder chips filter the list, pinned notes get their
/// own section, and a checklist note toggles its items in place.
///
/// ```dart
/// SukoonNotesKit(onNoteSelected: (note) => openEditor(note))
/// ```
class SukoonNotesKit extends StatefulWidget {
  const SukoonNotesKit({
    super.key,
    this.notes = defaultNotes,
    this.title = 'الملاحظات',
    this.onNoteSelected,
  });

  /// Notes to show.
  final List<SukoonNote> notes;

  /// Card title.
  final String title;

  /// Called when a note card is tapped.
  final ValueChanged<SukoonNote>? onNoteSelected;

  /// Sample notes.
  static const List<SukoonNote> defaultNotes = <SukoonNote>[
    SukoonNote(
      title: 'أفكار مشروع سكون',
      body: 'واجهة هادئة، حركة بذرة، وجزيرة حيّة…',
      folder: 'عمل',
      pinned: true,
      dateLabel: 'أمس',
    ),
    SukoonNote(
      title: 'قائمة التسوق',
      body: 'احتياجات الأسبوع',
      folder: 'شخصي',
      pinned: true,
      checklist: <String>['قهوة', 'تمر', 'خبز بلدي', 'نعناع'],
    ),
    SukoonNote(
      title: 'ملخص اجتماع الاثنين',
      body: 'اتفقنا على إطلاق النسخة التجريبية…',
      folder: 'عمل',
      dateLabel: 'الاثنين',
    ),
    SukoonNote(
      title: 'أماكن للزيارة',
      body: 'وادي الريان، سيوة، دهب في الشتاء…',
      folder: 'شخصي',
      dateLabel: 'قبل أسبوع',
    ),
  ];

  @override
  State<SukoonNotesKit> createState() => _SukoonNotesKitState();
}

class _SukoonNotesKitState extends State<SukoonNotesKit> {
  String _folder = 'الكل';
  final Set<String> _checked = <String>{};

  List<String> get _folders => <String>[
    'الكل',
    ...<String>{for (final SukoonNote n in widget.notes) n.folder},
  ];

  List<SukoonNote> get _visible => <SukoonNote>[
    for (final SukoonNote n in widget.notes)
      if (_folder == 'الكل' || n.folder == _folder) n,
  ];

  @override
  Widget build(BuildContext context) {
    final List<SukoonNote> pinned = _visible
        .where((SukoonNote n) => n.pinned)
        .toList();
    final List<SukoonNote> rest = _visible
        .where((SukoonNote n) => !n.pinned)
        .toList();
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: '${widget.notes.length} ملاحظات',
            trailing: _RoundButton(
              icon: Icons.edit_note_rounded,
              label: 'ملاحظة جديدة',
              filled: true,
              size: 40,
              onTap: () {},
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final String folder in _folders) ...<Widget>[
                  _KitChip(
                    label: folder,
                    icon: folder == 'الكل'
                        ? Icons.folder_open_rounded
                        : Icons.folder_rounded,
                    selected: _folder == folder,
                    onTap: () => setState(() => _folder = folder),
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                ],
              ],
            ),
          ),
          if (pinned.isNotEmpty) ...<Widget>[
            _sectionLabel(context, 'المثبّتة', Icons.push_pin_rounded),
            for (final SukoonNote note in pinned) ...<Widget>[
              _noteCard(context, note),
              const SizedBox(height: SukoonSpacing.xs),
            ],
          ],
          if (rest.isNotEmpty) ...<Widget>[
            _sectionLabel(context, 'الأخيرة', Icons.schedule_rounded),
            for (final SukoonNote note in rest) ...<Widget>[
              _noteCard(context, note),
              const SizedBox(height: SukoonSpacing.xs),
            ],
          ],
          if (_visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.lg),
              child: Text(
                'لا ملاحظات في هذا المجلد',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(
        top: SukoonSpacing.md,
        bottom: SukoonSpacing.xs,
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 16, color: context.colors.tertiary),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _noteCard(BuildContext context, SukoonNote note) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: note.title,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onNoteSelected?.call(note);
        },
        child: Container(
          padding: const EdgeInsets.all(SukoonSpacing.sm),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (note.pinned)
                    Icon(
                      Icons.push_pin_rounded,
                      size: 16,
                      color: colors.tertiary,
                    ),
                  const SizedBox(width: 6),
                  Text(
                    note.dateLabel,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                note.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (note.checklist.isNotEmpty) ...<Widget>[
                const SizedBox(height: SukoonSpacing.xs),
                for (final String item in note.checklist)
                  _checklistRow(context, note, item),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _checklistRow(BuildContext context, SukoonNote note, String item) {
    final ColorScheme colors = context.colors;
    final String key = '${note.title}/$item';
    final bool done = _checked.contains(key);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      toggled: done,
      label: item,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            if (done) {
              _checked.remove(key);
            } else {
              _checked.add(key);
            }
          });
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: <Widget>[
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? colors.primary : Colors.transparent,
                  border: Border.all(
                    color: done ? colors.primary : colors.outline,
                    width: 1.6,
                  ),
                ),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: colors.onPrimary,
                      )
                    : null,
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: Text(
                  item,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: done ? colors.onSurfaceVariant : colors.onSurface,
                    decoration: done
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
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

/// One reminder in [SukoonRemindersKit].
class SukoonReminder {
  const SukoonReminder({
    required this.title,
    this.dueLabel,
    this.flagged = false,
    this.completed = false,
    this.list = 'شخصي',
  });

  /// Reminder title.
  final String title;

  /// Optional due line, e.g. `اليوم ٦م`.
  final String? dueLabel;

  /// Flagged reminders count into the flagged smart list.
  final bool flagged;

  /// Starts completed.
  final bool completed;

  /// List the reminder belongs to.
  final String list;
}

/// Reminders kit: smart-list counts (today / scheduled / flagged /
/// completed) over reminder rows with complete + flag toggles.
///
/// ```dart
/// SukoonRemindersKit(onReminderToggled: (r, done) => sync(r, done))
/// ```
class SukoonRemindersKit extends StatefulWidget {
  const SukoonRemindersKit({
    super.key,
    this.reminders = defaultReminders,
    this.title = 'التذكيرات',
    this.onReminderToggled,
  });

  /// Reminders to show.
  final List<SukoonReminder> reminders;

  /// Card title.
  final String title;

  /// Called when a reminder is completed / reopened.
  final void Function(SukoonReminder reminder, bool completed)?
  onReminderToggled;

  /// Sample reminders.
  static const List<SukoonReminder> defaultReminders = <SukoonReminder>[
    SukoonReminder(title: 'اتصل بأمي', dueLabel: 'اليوم ٦م', flagged: true),
    SukoonReminder(title: 'راجع عرض المشروع', dueLabel: 'اليوم ٨م'),
    SukoonReminder(title: 'احجز تذاكر السفر', dueLabel: 'الخميس'),
    SukoonReminder(title: 'اسقِ النباتات', dueLabel: 'غدًا صباحًا'),
    SukoonReminder(title: 'ادفع فاتورة الكهرباء', completed: true),
  ];

  @override
  State<SukoonRemindersKit> createState() => _SukoonRemindersKitState();
}

class _SukoonRemindersKitState extends State<SukoonRemindersKit> {
  late final List<bool> _completed = <bool>[
    for (final SukoonReminder r in widget.reminders) r.completed,
  ];
  late final List<bool> _flagged = <bool>[
    for (final SukoonReminder r in widget.reminders) r.flagged,
  ];

  @override
  Widget build(BuildContext context) {
    final int open = _completed.where((bool c) => !c).length;
    final int flagged = _flagged.where((bool f) => f).length;
    final int done = _completed.where((bool c) => c).length;
    final int scheduled = widget.reminders
        .where((SukoonReminder r) => r.dueLabel != null)
        .length;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: '$open تذكيرات مفتوحة',
            trailing: _RoundButton(
              icon: Icons.add_rounded,
              label: 'تذكير جديد',
              filled: true,
              size: 40,
              onTap: () {},
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: _smartList(
                  context,
                  Icons.today_rounded,
                  'اليوم',
                  open,
                  context.colors.primary,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: _smartList(
                  context,
                  Icons.calendar_month_rounded,
                  'مجدولة',
                  scheduled,
                  context.colors.secondary,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: _smartList(
                  context,
                  Icons.flag_rounded,
                  'مُعلَّمة',
                  flagged,
                  context.colors.tertiary,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              Expanded(
                child: _smartList(
                  context,
                  Icons.check_circle_rounded,
                  'منجزة',
                  done,
                  context.colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          for (int i = 0; i < widget.reminders.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, color: context.colors.outlineVariant),
            _reminderRow(context, i),
          ],
        ],
      ),
    );
  }

  Widget _smartList(
    BuildContext context,
    IconData icon,
    String label,
    int count,
    Color color,
  ) {
    final ColorScheme colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: SukoonRadius.petalSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: color),
              const Spacer(),
              Text(
                '$count',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reminderRow(BuildContext context, int index) {
    final ColorScheme colors = context.colors;
    final SukoonReminder reminder = widget.reminders[index];
    final bool done = _completed[index];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
      child: Row(
        children: <Widget>[
          Semantics(
            container: true,
            explicitChildNodes: true,
            toggled: done,
            label: 'إكمال ${reminder.title}',
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _completed[index] = !done);
                widget.onReminderToggled?.call(reminder, !done);
              },
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? colors.primary : Colors.transparent,
                  border: Border.all(
                    color: done ? colors.primary : colors.outline,
                    width: 1.8,
                  ),
                ),
                child: done
                    ? Icon(
                        Icons.check_rounded,
                        size: 17,
                        color: colors.onPrimary,
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  reminder.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: done ? colors.onSurfaceVariant : colors.onSurface,
                    decoration: done
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                if (reminder.dueLabel != null)
                  Text(
                    reminder.dueLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            toggled: _flagged[index],
            label: 'تعليم ${reminder.title} بعلم',
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _flagged[index] = !_flagged[index]);
              },
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  _flagged[index]
                      ? Icons.flag_rounded
                      : Icons.outlined_flag_rounded,
                  size: 21,
                  color: _flagged[index]
                      ? colors.tertiary
                      : colors.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What happened to a swiped [SukoonMailMessage].
enum SukoonMailAction {
  /// Swiped to archive.
  archive,

  /// Swiped to delete.
  delete,
}

/// One message in [SukoonMailKit].
class SukoonMailMessage {
  const SukoonMailMessage({
    required this.id,
    required this.sender,
    required this.subject,
    required this.preview,
    required this.timeLabel,
    this.unread = false,
    this.vip = false,
  });

  /// Stable id (Dismissible key).
  final String id;

  /// Sender name.
  final String sender;

  /// Subject line.
  final String subject;

  /// Preview snippet.
  final String preview;

  /// Time line, e.g. `٩:٤١ ص`.
  final String timeLabel;

  /// Unread messages get a seed dot and bolder subject.
  final bool unread;

  /// VIP senders get a golden badge.
  final bool vip;
}

/// Mail kit: message rows with unread seed dots and VIP badges;
/// swipe one way to archive, the other to delete ([Dismissible]).
///
/// ```dart
/// SukoonMailKit(onMailAction: (mail, action) => apply(mail, action))
/// ```
class SukoonMailKit extends StatefulWidget {
  const SukoonMailKit({
    super.key,
    this.messages = defaultMessages,
    this.title = 'البريد الوارد',
    this.onMailAction,
    this.onMessageSelected,
  });

  /// Messages to show.
  final List<SukoonMailMessage> messages;

  /// Card title.
  final String title;

  /// Called after a swipe removes a message.
  final void Function(SukoonMailMessage message, SukoonMailAction action)?
  onMailAction;

  /// Called when a row is tapped.
  final ValueChanged<SukoonMailMessage>? onMessageSelected;

  /// Sample inbox.
  static const List<SukoonMailMessage> defaultMessages = <SukoonMailMessage>[
    SukoonMailMessage(
      id: 'm1',
      sender: 'سارة أحمد',
      subject: 'تصميم الواجهة الجديد جاهز',
      preview: 'راجعت كل الشاشات وأضفت ملاحظاتي…',
      timeLabel: '٩:٤١ ص',
      unread: true,
      vip: true,
    ),
    SukoonMailMessage(
      id: 'm2',
      sender: 'فريق سكون',
      subject: 'إصدار جديد متاح الآن',
      preview: 'اكتشف ما تغيّر في هذا الأسبوع…',
      timeLabel: '٨:١٥ ص',
      unread: true,
    ),
    SukoonMailMessage(
      id: 'm3',
      sender: 'شركة الطيران',
      subject: 'تأكيد حجز رحلتك',
      preview: 'رحلتك إلى دبي يوم الخميس…',
      timeLabel: 'أمس',
    ),
    SukoonMailMessage(
      id: 'm4',
      sender: 'المكتبة',
      subject: 'كتابك المحجوز وصل',
      preview: 'يمكنك استلامه خلال ثلاثة أيام…',
      timeLabel: 'أمس',
    ),
  ];

  @override
  State<SukoonMailKit> createState() => _SukoonMailKitState();
}

class _SukoonMailKitState extends State<SukoonMailKit> {
  late final List<SukoonMailMessage> _messages = List<SukoonMailMessage>.of(
    widget.messages,
  );

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final int unread = _messages
        .where((SukoonMailMessage m) => m.unread)
        .length;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: unread == 0
                ? 'لا رسائل غير مقروءة'
                : '$unread رسائل غير مقروءة — اسحب للأرشفة أو الحذف',
            trailing: _RoundButton(
              icon: Icons.edit_rounded,
              label: 'رسالة جديدة',
              filled: true,
              size: 40,
              onTap: () {},
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (_messages.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.lg),
              child: Column(
                children: <Widget>[
                  Icon(
                    Icons.mark_email_read_rounded,
                    size: 40,
                    color: colors.primary,
                  ),
                  const SizedBox(height: SukoonSpacing.xs),
                  Text(
                    'صندوق الوارد فارغ — أحسنت!',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          else
            for (int i = 0; i < _messages.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(height: SukoonSpacing.xs),
              _dismissibleRow(context, _messages[i], i),
            ],
        ],
      ),
    );
  }

  Widget _dismissibleRow(
    BuildContext context,
    SukoonMailMessage message,
    int seed,
  ) {
    final ColorScheme colors = context.colors;
    return Dismissible(
      key: ValueKey<String>('mail-${message.id}'),
      background: _swipeBackground(
        context,
        colors.primary,
        Icons.archive_rounded,
        'أرشفة',
        AlignmentDirectional.centerStart,
      ),
      secondaryBackground: _swipeBackground(
        context,
        colors.error,
        Icons.delete_rounded,
        'حذف',
        AlignmentDirectional.centerEnd,
      ),
      onDismissed: (DismissDirection direction) {
        final SukoonMailAction action = direction == DismissDirection.startToEnd
            ? SukoonMailAction.archive
            : SukoonMailAction.delete;
        HapticFeedback.mediumImpact();
        setState(() => _messages.remove(message));
        widget.onMailAction?.call(message, action);
      },
      child: _mailRow(context, message, seed),
    );
  }

  Widget _swipeBackground(
    BuildContext context,
    Color color,
    IconData icon,
    String label,
    AlignmentDirectional alignment,
  ) {
    final ColorScheme colors = context.colors;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.lg),
      decoration: BoxDecoration(
        color: color,
        borderRadius: SukoonRadius.petalSmall,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: colors.onPrimary, size: 22),
          const SizedBox(width: 6),
          Text(
            label,
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mailRow(BuildContext context, SukoonMailMessage message, int seed) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label:
          '${message.sender}: ${message.subject}'
          '${message.unread ? '، غير مقروءة' : ''}',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onMessageSelected?.call(message);
        },
        child: Container(
          padding: const EdgeInsets.all(SukoonSpacing.sm),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  _InitialsAvatar(name: message.sender, seed: seed),
                  if (message.unread)
                    PositionedDirectional(
                      top: -2,
                      end: -2,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: colors.tertiary,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.surface, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            message.sender,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: message.unread
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (message.vip) ...<Widget>[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(
                                SukoonRadius.pill,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.star_rounded,
                                  size: 12,
                                  color: colors.onTertiaryContainer,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  'مهم',
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: colors.onTertiaryContainer,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(width: 6),
                        Text(
                          message.timeLabel,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: message.unread
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                    Text(
                      message.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One file in [SukoonFilesKit].
class SukoonFileItem {
  const SukoonFileItem({
    required this.name,
    required this.icon,
    required this.sizeLabel,
    required this.dateLabel,
    this.tagColor,
  });

  /// File name.
  final String name;

  /// File-type glyph.
  final IconData icon;

  /// Size line, e.g. `٢٫٤ م.ب`.
  final String sizeLabel;

  /// Date line.
  final String dateLabel;

  /// Optional colour-tag dot.
  final Color? tagColor;
}

/// Files kit: grid/list toggle over files with colour-tag dots.
///
/// ```dart
/// SukoonFilesKit(onFileSelected: (file) => open(file))
/// ```
class SukoonFilesKit extends StatefulWidget {
  const SukoonFilesKit({
    super.key,
    this.files = defaultFiles,
    this.title = 'الملفات',
    this.onFileSelected,
  });

  /// Files to show.
  final List<SukoonFileItem> files;

  /// Card title.
  final String title;

  /// Called when a file is tapped.
  final ValueChanged<SukoonFileItem>? onFileSelected;

  /// Sample files.
  static const List<SukoonFileItem> defaultFiles = <SukoonFileItem>[
    SukoonFileItem(
      name: 'عرض المشروع.pdf',
      icon: Icons.picture_as_pdf_rounded,
      sizeLabel: '٢٫٤ م.ب',
      dateLabel: 'اليوم',
      tagColor: Color(0xFFE4B96E),
    ),
    SukoonFileItem(
      name: 'ميزانية الربع.xlsx',
      icon: Icons.table_chart_rounded,
      sizeLabel: '٨٤٠ ك.ب',
      dateLabel: 'أمس',
      tagColor: Color(0xFF7FD1B9),
    ),
    SukoonFileItem(
      name: 'صور الرحلة.zip',
      icon: Icons.folder_zip_rounded,
      sizeLabel: '١٢٠ م.ب',
      dateLabel: 'قبل أسبوع',
    ),
    SukoonFileItem(
      name: 'تسجيل الاجتماع.m4a',
      icon: Icons.audio_file_rounded,
      sizeLabel: '١٨ م.ب',
      dateLabel: 'قبل أسبوع',
      tagColor: Color(0xFFF2B8B5),
    ),
    SukoonFileItem(
      name: 'مسودة المقال.docx',
      icon: Icons.description_rounded,
      sizeLabel: '٩٦ ك.ب',
      dateLabel: 'قبل شهر',
    ),
    SukoonFileItem(
      name: 'شعار سكون.svg',
      icon: Icons.image_rounded,
      sizeLabel: '٤٢ ك.ب',
      dateLabel: 'قبل شهر',
      tagColor: Color(0xFF7FD1B9),
    ),
  ];

  @override
  State<SukoonFilesKit> createState() => _SukoonFilesKitState();
}

class _SukoonFilesKitState extends State<SukoonFilesKit> {
  bool _grid = true;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: '${widget.files.length} ملفات',
            trailing: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(SukoonRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _viewToggle(
                    context,
                    Icons.grid_view_rounded,
                    'عرض شبكي',
                    _grid,
                    () => setState(() => _grid = true),
                  ),
                  _viewToggle(
                    context,
                    Icons.view_list_rounded,
                    'عرض قائمة',
                    !_grid,
                    () => setState(() => _grid = false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          if (_grid)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.files.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: SukoonSpacing.sm,
                crossAxisSpacing: SukoonSpacing.sm,
                childAspectRatio: 0.74,
              ),
              itemBuilder: (BuildContext context, int index) =>
                  _fileTile(context, widget.files[index], index),
            )
          else
            for (int i = 0; i < widget.files.length; i++) ...<Widget>[
              if (i > 0) Divider(height: 1, color: colors.outlineVariant),
              _fileRow(context, widget.files[i], i),
            ],
        ],
      ),
    );
  }

  Widget _viewToggle(
    BuildContext context,
    IconData icon,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          width: 40,
          height: 32,
          decoration: BoxDecoration(
            color: active ? colors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Icon(
            icon,
            size: 19,
            color: active ? colors.primary : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _tagDot(SukoonFileItem file) {
    if (file.tagColor == null) return const SizedBox.shrink();
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: file.tagColor, shape: BoxShape.circle),
    );
  }

  Widget _fileTile(BuildContext context, SukoonFileItem file, int seed) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: file.name,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onFileSelected?.call(file);
        },
        child: Container(
          padding: const EdgeInsets.all(SukoonSpacing.xs),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: SukoonRadius.petalSmall,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  _InitialsAvatar(
                    name: file.name,
                    icon: file.icon,
                    size: 50,
                    seed: seed,
                  ),
                  PositionedDirectional(
                    bottom: -2,
                    end: -2,
                    child: _tagDot(file),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                file.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                file.sizeLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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

  Widget _fileRow(BuildContext context, SukoonFileItem file, int seed) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: file.name,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onFileSelected?.call(file);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
          child: Row(
            children: <Widget>[
              _InitialsAvatar(
                name: file.name,
                icon: file.icon,
                size: 44,
                seed: seed,
              ),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${file.sizeLabel} • ${file.dateLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _tagDot(file),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Translate / dialer / contacts / maps sheet
// ---------------------------------------------------------------------------

/// Translate kit: two language panes with a swap button between them,
/// an editable source, a pulsing mic button, and a small built-in
/// phrase dictionary (bring your own engine via [onTranslate]).
///
/// ```dart
/// SukoonTranslateKit(onTranslate: (text, from, to) => myEngine(text))
/// ```
class SukoonTranslateKit extends StatefulWidget {
  const SukoonTranslateKit({
    super.key,
    this.fromLanguage = 'العربية',
    this.toLanguage = 'English',
    this.initialText = 'صباح الخير',
    this.title = 'الترجمة',
    this.onTranslate,
    this.onMicTap,
  });

  /// Source language label.
  final String fromLanguage;

  /// Target language label.
  final String toLanguage;

  /// Starting source text.
  final String initialText;

  /// Card title.
  final String title;

  /// Optional translation engine: return the translated text.
  final String Function(String text, String from, String to)? onTranslate;

  /// Called when the mic toggles listening on.
  final VoidCallback? onMicTap;

  @override
  State<SukoonTranslateKit> createState() => _SukoonTranslateKitState();
}

class _SukoonTranslateKitState extends State<SukoonTranslateKit>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _source = TextEditingController(
    text: widget.initialText,
  );
  late String _from = widget.fromLanguage;
  late String _to = widget.toLanguage;
  String _result = '';
  bool _listening = false;
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  static const Map<String, String> _dictionary = <String, String>{
    'صباح الخير': 'Good morning',
    'مساء الخير': 'Good evening',
    'شكرًا لك': 'Thank you',
    'كيف حالك؟': 'How are you?',
    'أين أقرب محطة؟': 'Where is the nearest station?',
    'good morning': 'صباح الخير',
    'thank you': 'شكرًا لك',
    'how are you?': 'كيف حالك؟',
  };

  @override
  void initState() {
    super.initState();
    _result = _translate(widget.initialText);
  }

  @override
  void dispose() {
    _source.dispose();
    _pulse.dispose();
    super.dispose();
  }

  String _translate(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return '';
    if (widget.onTranslate != null) {
      return widget.onTranslate!(trimmed, _from, _to);
    }
    return _dictionary[trimmed] ??
        _dictionary[trimmed.toLowerCase()] ??
        '«$trimmed»';
  }

  void _swap() {
    HapticFeedback.mediumImpact();
    setState(() {
      final String lang = _from;
      _from = _to;
      _to = lang;
      final String previous = _result;
      _source.text = previous;
      _result = _translate(previous);
    });
  }

  void _toggleMic() {
    HapticFeedback.selectionClick();
    setState(() => _listening = !_listening);
    if (_listening) {
      widget.onMicTap?.call();
      if (!context.reduceMotion) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: 'ترجمة فورية بين اللغتين',
            trailing: Icon(
              Icons.translate_rounded,
              color: colors.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            children: <Widget>[
              Expanded(child: _languagePill(context, _from, true)),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.xs,
                ),
                child: _RoundButton(
                  icon: Icons.swap_horiz_rounded,
                  label: 'تبديل اللغتين',
                  filled: true,
                  size: 42,
                  onTap: _swap,
                ),
              ),
              Expanded(child: _languagePill(context, _to, false)),
            ],
          ),
          const SizedBox(height: SukoonSpacing.md),
          _pane(
            context,
            label: _from,
            child: TextField(
              controller: _source,
              maxLines: 3,
              minLines: 2,
              onChanged: (String value) =>
                  setState(() => _result = _translate(value)),
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'اكتب هنا…',
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          _pane(
            context,
            label: _to,
            filled: true,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: 'الترجمة: $_result',
              child: Text(
                _result.isEmpty ? 'ستظهر الترجمة هنا' : _result,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _result.isEmpty
                      ? colors.onSurfaceVariant
                      : colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              AnimatedBuilder(
                animation: _pulse,
                builder: (BuildContext context, Widget? child) {
                  final double glow = _listening ? _pulse.value : 0;
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: colors.tertiary.withValues(alpha: glow * 0.55),
                          blurRadius: 8 + glow * 22,
                          spreadRadius: glow * 7,
                        ),
                      ],
                    ),
                    child: child,
                  );
                },
                child: _RoundButton(
                  icon: _listening ? Icons.stop_rounded : Icons.mic_rounded,
                  label: _listening ? 'إيقاف الاستماع' : 'ترجمة صوتية',
                  filled: _listening,
                  size: 58,
                  fillColor: _listening ? colors.tertiary : null,
                  onTap: _toggleMic,
                ),
              ),
              const SizedBox(width: SukoonSpacing.md),
              Flexible(
                child: _KitChip(
                  label: _listening ? 'جارٍ الاستماع…' : 'اضغط وتحدّث',
                  icon: Icons.graphic_eq_rounded,
                  selected: _listening,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _languagePill(BuildContext context, String label, bool source) {
    final ColorScheme colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.sm,
        vertical: SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: source
            ? colors.surfaceContainerHighest.withValues(alpha: 0.7)
            : colors.primaryContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _pane(
    BuildContext context, {
    required String label,
    required Widget child,
    bool filled = false,
  }) {
    final ColorScheme colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.md),
      decoration: BoxDecoration(
        color: filled
            ? colors.primaryContainer.withValues(alpha: 0.55)
            : colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: SukoonRadius.petalSmall,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Dialer kit: number display with backspace, a 3×4 keypad with
/// Arabic letter hints, and a big call button.
///
/// ```dart
/// SukoonDialerKit(onCall: (number) => dial(number))
/// ```
class SukoonDialerKit extends StatefulWidget {
  const SukoonDialerKit({
    super.key,
    this.initialNumber = '',
    this.title = 'لوحة الاتصال',
    this.onCall,
    this.onNumberChanged,
  });

  /// Starting number.
  final String initialNumber;

  /// Card title.
  final String title;

  /// Called with the number when the call button is tapped.
  final ValueChanged<String>? onCall;

  /// Called as digits are typed / deleted.
  final ValueChanged<String>? onNumberChanged;

  @override
  State<SukoonDialerKit> createState() => _SukoonDialerKitState();
}

class _SukoonDialerKitState extends State<SukoonDialerKit> {
  late String _number = widget.initialNumber;

  static const List<(String, String)> _keys = <(String, String)>[
    ('1', ''),
    ('2', 'أ ب ت'),
    ('3', 'ث ج ح'),
    ('4', 'خ د ذ'),
    ('5', 'ر ز س'),
    ('6', 'ش ص ض'),
    ('7', 'ط ظ ع'),
    ('8', 'غ ف ق'),
    ('9', 'ك ل م'),
    ('*', ''),
    ('0', '+'),
    ('#', ''),
  ];

  void _press(String key) {
    HapticFeedback.selectionClick();
    setState(() => _number += key);
    widget.onNumberChanged?.call(_number);
  }

  void _backspace() {
    if (_number.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _number = _number.substring(0, _number.length - 1));
    widget.onNumberChanged?.call(_number);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(title: widget.title),
          const SizedBox(height: SukoonSpacing.md),
          Container(
            constraints: const BoxConstraints(minHeight: 64),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: SukoonRadius.petalSmall,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      _number.isEmpty ? 'أدخل الرقم' : _number,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: _number.isEmpty
                            ? colors.onSurfaceVariant
                            : colors.onSurface,
                      ),
                    ),
                  ),
                ),
                _RoundButton(
                  icon: Icons.backspace_rounded,
                  label: 'حذف آخر رقم',
                  size: 42,
                  onTap: _number.isEmpty ? null : _backspace,
                ),
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _keys.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: SukoonSpacing.sm,
              crossAxisSpacing: SukoonSpacing.sm,
              childAspectRatio: 1.55,
            ),
            itemBuilder: (BuildContext context, int index) {
              final (String digit, String letters) = _keys[index];
              return Semantics(
                container: true,
                explicitChildNodes: true,
                button: true,
                label: 'رقم $digit',
                child: GestureDetector(
                  onTap: () => _press(digit),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(
                        alpha: 0.55,
                      ),
                      borderRadius: SukoonRadius.petalSmall,
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          digit,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (letters.isNotEmpty)
                          Text(
                            letters,
                            style: context.textTheme.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: SukoonSpacing.lg),
          Center(
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              button: true,
              label: 'اتصال',
              child: GestureDetector(
                onTap: _number.isEmpty
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        widget.onCall?.call(_number);
                      },
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: <Color>[colors.primary, colors.secondary],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.call_rounded,
                    size: 32,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One contact in [SukoonContactsKit].
class SukoonContact {
  const SukoonContact({
    required this.name,
    required this.phone,
    this.favorite = false,
  });

  /// Contact name.
  final String name;

  /// Phone line.
  final String phone;

  /// Favourites get a golden star.
  final bool favorite;
}

/// Contacts kit: search field over an alphabetically grouped list.
///
/// ```dart
/// SukoonContactsKit(onContactSelected: (c) => call(c))
/// ```
class SukoonContactsKit extends StatefulWidget {
  const SukoonContactsKit({
    super.key,
    this.contacts = defaultContacts,
    this.title = 'جهات الاتصال',
    this.searchHint = 'ابحث عن جهة اتصال',
    this.onContactSelected,
  });

  /// Contacts to show.
  final List<SukoonContact> contacts;

  /// Card title.
  final String title;

  /// Search field hint.
  final String searchHint;

  /// Called when a contact row is tapped.
  final ValueChanged<SukoonContact>? onContactSelected;

  /// Sample contacts.
  static const List<SukoonContact> defaultContacts = <SukoonContact>[
    SukoonContact(name: 'أحمد سامي', phone: '0100 123 4567', favorite: true),
    SukoonContact(name: 'أسماء خليل', phone: '0111 234 5678'),
    SukoonContact(name: 'خالد منصور', phone: '0122 345 6789'),
    SukoonContact(name: 'سارة أحمد', phone: '0109 876 5432', favorite: true),
    SukoonContact(name: 'عمر فاروق', phone: '0155 111 2233'),
    SukoonContact(name: 'مريم حسن', phone: '0106 777 8899'),
    SukoonContact(name: 'يوسف ناصر', phone: '0127 000 1122'),
  ];

  @override
  State<SukoonContactsKit> createState() => _SukoonContactsKitState();
}

class _SukoonContactsKitState extends State<SukoonContactsKit> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Map<String, List<SukoonContact>> get _grouped {
    final String q = _query.trim();
    final List<SukoonContact> visible = <SukoonContact>[
      for (final SukoonContact c in widget.contacts)
        if (q.isEmpty || c.name.contains(q) || c.phone.contains(q)) c,
    ]..sort((SukoonContact a, SukoonContact b) => a.name.compareTo(b.name));
    final Map<String, List<SukoonContact>> groups =
        <String, List<SukoonContact>>{};
    for (final SukoonContact c in visible) {
      final String letter = c.name.trim().characters.first;
      groups.putIfAbsent(letter, () => <SukoonContact>[]).add(c);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Map<String, List<SukoonContact>> groups = _grouped;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(
            title: widget.title,
            subtitle: '${widget.contacts.length} جهات اتصال',
          ),
          const SizedBox(height: SukoonSpacing.md),
          _KitSearchField(
            controller: _search,
            hint: widget.searchHint,
            onChanged: (String value) => setState(() => _query = value),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.lg),
              child: Text(
                'لا نتائج عن «${_query.trim()}»',
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            )
          else
            for (final MapEntry<String, List<SukoonContact>> group
                in groups.entries) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(
                  top: SukoonSpacing.sm,
                  bottom: 2,
                ),
                child: Text(
                  group.key,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colors.tertiary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (int i = 0; i < group.value.length; i++) ...<Widget>[
                if (i > 0) Divider(height: 1, color: colors.outlineVariant),
                _contactRow(context, group.value[i], i),
              ],
            ],
        ],
      ),
    );
  }

  Widget _contactRow(BuildContext context, SukoonContact contact, int seed) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: true,
      label: contact.name,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onContactSelected?.call(contact);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SukoonSpacing.xs),
          child: Row(
            children: <Widget>[
              _InitialsAvatar(name: contact.name, seed: seed),
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            contact.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (contact.favorite) ...<Widget>[
                          const SizedBox(width: 5),
                          Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: colors.tertiary,
                          ),
                        ],
                      ],
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        contact.phone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _RoundButton(
                icon: Icons.call_rounded,
                label: 'اتصال بـ${contact.name}',
                size: 40,
                onTap: () => widget.onContactSelected?.call(contact),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One place pin in [SukoonMapsSheetKit].
class SukoonMapPlace {
  const SukoonMapPlace({
    required this.name,
    required this.icon,
    required this.x,
    required this.y,
    required this.distanceLabel,
    required this.etaLabel,
    this.ratingLabel,
  });

  /// Place name.
  final String name;

  /// Place glyph.
  final IconData icon;

  /// Horizontal position on the canvas, 0..1.
  final double x;

  /// Vertical position on the canvas, 0..1.
  final double y;

  /// Distance line, e.g. `١٫٢ كم`.
  final String distanceLabel;

  /// ETA line, e.g. `٦ دقائق`.
  final String etaLabel;

  /// Optional rating, e.g. `٤٫٨`.
  final String? ratingLabel;
}

/// Maps sheet kit: a hand-drawn map canvas (roads, a river, park
/// blobs and place pins — pure [CustomPainter], no map tiles), a
/// floating search bar, a selected-place card and direction steps.
///
/// ```dart
/// SukoonMapsSheetKit(onDirections: (place) => navigate(place))
/// ```
class SukoonMapsSheetKit extends StatefulWidget {
  const SukoonMapsSheetKit({
    super.key,
    this.places = defaultPlaces,
    this.steps = defaultSteps,
    this.title = 'الخرائط',
    this.searchHint = 'ابحث عن مكان',
    this.onPlaceSelected,
    this.onDirections,
  });

  /// Place pins.
  final List<SukoonMapPlace> places;

  /// Direction steps for the selected place.
  final List<String> steps;

  /// Card title.
  final String title;

  /// Search bar hint.
  final String searchHint;

  /// Called when a pin is tapped.
  final ValueChanged<SukoonMapPlace>? onPlaceSelected;

  /// Called when the directions button is tapped.
  final ValueChanged<SukoonMapPlace>? onDirections;

  /// Sample places.
  static const List<SukoonMapPlace> defaultPlaces = <SukoonMapPlace>[
    SukoonMapPlace(
      name: 'مقهى سكون',
      icon: Icons.coffee_rounded,
      x: 0.30,
      y: 0.34,
      distanceLabel: '٤٥٠ م',
      etaLabel: '٥ دقائق مشيًا',
      ratingLabel: '٤٫٩',
    ),
    SukoonMapPlace(
      name: 'حديقة النيل',
      icon: Icons.park_rounded,
      x: 0.68,
      y: 0.31,
      distanceLabel: '١٫٢ كم',
      etaLabel: '٦ دقائق بالسيارة',
      ratingLabel: '٤٫٨',
    ),
    SukoonMapPlace(
      name: 'مكتبة المدينة',
      icon: Icons.local_library_rounded,
      x: 0.55,
      y: 0.62,
      distanceLabel: '٨٠٠ م',
      etaLabel: '٩ دقائق مشيًا',
      ratingLabel: '٤٫٧',
    ),
    SukoonMapPlace(
      name: 'محطة المترو',
      icon: Icons.subway_rounded,
      x: 0.20,
      y: 0.74,
      distanceLabel: '٦٠٠ م',
      etaLabel: '٧ دقائق مشيًا',
    ),
  ];

  /// Sample direction steps.
  static const List<String> defaultSteps = <String>[
    'اتجه شمالًا في شارع النيل لمسافة ٢٠٠ متر',
    'انعطف يمينًا عند الإشارة',
    'تابع ١٥٠ مترًا — الوجهة على يسارك',
  ];

  @override
  State<SukoonMapsSheetKit> createState() => _SukoonMapsSheetKitState();
}

class _SukoonMapsSheetKitState extends State<SukoonMapsSheetKit> {
  final TextEditingController _search = TextEditingController();
  late SukoonMapPlace _selected = widget.places.first;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SukoonMapPlace> get _visiblePlaces {
    final String q = _query.trim();
    if (q.isEmpty) return widget.places;
    return widget.places
        .where((SukoonMapPlace p) => p.name.contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return _KitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _KitHeader(title: widget.title, subtitle: 'حولك الآن'),
          const SizedBox(height: SukoonSpacing.md),
          ClipRRect(
            borderRadius: SukoonRadius.petal,
            child: SizedBox(
              height: 272,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  return Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _MapPainter(
                            land: colors.surfaceContainerHighest.withValues(
                              alpha: 0.65,
                            ),
                            road: colors.surface,
                            roadEdge: colors.outlineVariant,
                            park: colors.primaryContainer.withValues(
                              alpha: 0.85,
                            ),
                            river: colors.secondaryContainer,
                            route: colors.tertiary,
                          ),
                        ),
                      ),
                      // "You are here" seed.
                      Positioned(
                        left: c.maxWidth * 0.46 - 11,
                        top: 272 * 0.52 - 11,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surface,
                              width: 3.5,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: colors.primary.withValues(alpha: 0.45),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                        ),
                      ),
                      for (final SukoonMapPlace place in _visiblePlaces)
                        _pin(context, place, c.maxWidth),
                      PositionedDirectional(
                        top: SukoonSpacing.sm,
                        start: SukoonSpacing.sm,
                        end: SukoonSpacing.sm,
                        child: _KitSearchField(
                          controller: _search,
                          hint: widget.searchHint,
                          onChanged: (String value) =>
                              setState(() => _query = value),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: SukoonSpacing.md),
          _placeCard(context),
          const SizedBox(height: SukoonSpacing.md),
          Text(
            'الاتجاهات إلى ${_selected.name}',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          for (int i = 0; i < widget.steps.length; i++) _stepRow(context, i),
        ],
      ),
    );
  }

  Widget _pin(BuildContext context, SukoonMapPlace place, double width) {
    final ColorScheme colors = context.colors;
    final bool selected = place == _selected;
    final double size = selected ? 46 : 38;
    return Positioned(
      left: width * place.x - size / 2,
      top: 272 * place.y - size / 2,
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        button: true,
        selected: selected,
        label: place.name,
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selected = place);
            widget.onPlaceSelected?.call(place);
          },
          child: AnimatedContainer(
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: selected ? colors.tertiary : colors.surface,
              borderRadius: SukoonRadius.petalSmall,
              border: Border.all(
                color: selected ? colors.tertiary : colors.outlineVariant,
                width: 1.6,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: colors.shadow.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              place.icon,
              size: selected ? 24 : 20,
              color: selected ? colors.onTertiary : colors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _placeCard(BuildContext context) {
    final ColorScheme colors = context.colors;
    final SukoonMapPlace place = _selected;
    return Container(
      padding: const EdgeInsets.all(SukoonSpacing.sm),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: SukoonRadius.petalSmall,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          _InitialsAvatar(name: place.name, icon: place.icon, size: 50),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${place.distanceLabel} • ${place.etaLabel}'
                  '${place.ratingLabel == null ? '' : ' • ★ ${place.ratingLabel}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            container: true,
            explicitChildNodes: true,
            button: true,
            label: 'الاتجاهات إلى ${place.name}',
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                widget.onDirections?.call(place);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SukoonSpacing.md,
                  vertical: SukoonSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.directions_rounded,
                      size: 18,
                      color: colors.onPrimary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'انطلق',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepRow(BuildContext context, int index) {
    final ColorScheme colors = context.colors;
    final bool last = index == widget.steps.length - 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: last ? colors.tertiary : colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: last
                  ? Icon(Icons.flag_rounded, size: 14, color: colors.onTertiary)
                  : Text(
                      '${index + 1}',
                      style: context.textTheme.labelMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
            if (!last)
              Container(
                width: 2.5,
                height: 26,
                color: colors.primary.withValues(alpha: 0.4),
              ),
          ],
        ),
        const SizedBox(width: SukoonSpacing.sm),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3, bottom: SukoonSpacing.xs),
            child: Text(
              widget.steps[index],
              style: context.textTheme.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.land,
    required this.road,
    required this.roadEdge,
    required this.park,
    required this.river,
    required this.route,
  });

  final Color land;
  final Color road;
  final Color roadEdge;
  final Color park;
  final Color river;
  final Color route;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = land);

    // Park blobs.
    final Paint parkPaint = Paint()..color = park;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.58, h * 0.06, w * 0.36, h * 0.34),
        const Radius.circular(36),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.58, w * 0.30, h * 0.36),
        const Radius.circular(36),
      ),
      parkPaint,
    );

    // River sweeping down the start edge.
    final Path riverPath = Path()
      ..moveTo(w * 0.10, -10)
      ..cubicTo(w * 0.02, h * 0.3, w * 0.20, h * 0.55, w * 0.08, h + 10);
    canvas.drawPath(
      riverPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 26
        ..strokeCap = StrokeCap.round
        ..color = river,
    );

    // Roads: edge pass then surface pass for a casing effect.
    final List<Path> roads = <Path>[
      Path()
        ..moveTo(-10, h * 0.38)
        ..cubicTo(w * 0.3, h * 0.30, w * 0.62, h * 0.46, w + 10, h * 0.36),
      Path()
        ..moveTo(w * 0.44, -10)
        ..cubicTo(w * 0.40, h * 0.35, w * 0.52, h * 0.65, w * 0.46, h + 10),
      Path()
        ..moveTo(-10, h * 0.82)
        ..cubicTo(w * 0.35, h * 0.74, w * 0.7, h * 0.88, w + 10, h * 0.78),
      Path()
        ..moveTo(w * 0.78, -10)
        ..cubicTo(w * 0.72, h * 0.4, w * 0.84, h * 0.7, w * 0.76, h + 10),
    ];
    for (final Path roadPath in roads) {
      canvas.drawPath(
        roadPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 17
          ..strokeCap = StrokeCap.round
          ..color = roadEdge,
      );
      canvas.drawPath(
        roadPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 13
          ..strokeCap = StrokeCap.round
          ..color = road,
      );
    }

    // Dashed seed-gold route from "you" toward the first place.
    final Path routePath = Path()
      ..moveTo(w * 0.46, h * 0.52)
      ..cubicTo(w * 0.40, h * 0.44, w * 0.34, h * 0.40, w * 0.30, h * 0.34);
    final Paint routePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..color = route;
    for (final ui.PathMetric metric in routePath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, math.min(distance + 9, metric.length)),
          routePaint,
        );
        distance += 16;
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.land != land ||
      old.road != road ||
      old.roadEdge != roadEdge ||
      old.park != park ||
      old.river != river ||
      old.route != route;
}
