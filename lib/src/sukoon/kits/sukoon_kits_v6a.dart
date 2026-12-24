// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon Kits v6 (part A): phone-grade surfaces, reimagined the Sukoon
// way — home-screen widgets + stacks + jiggle edit grid, a standby
// clock, a control center, a lock screen, a pay sheet + wallet passes,
// a camera kit, and music / podcast / voice-memo surfaces.
//
// Original Sukoon designs throughout: calm ivory stone, sage-teal,
// golden seed highlights, petal corners, glass where it earns its keep,
// Arabic RTL first. Colors come from the active theme, Arabic strings
// are overridable defaults, and reduced-motion is honoured everywhere.
// No network, no new dependencies, no third-party assets or marks.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../progress_indicator.dart';
import '../app/sukoon_app.dart';
import '../charts/sukoon_charts.dart';
import '../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Shared bits
// ---------------------------------------------------------------------------

bool _reduce(BuildContext context) => MediaQuery.disableAnimationsOf(context);

Duration _dur(BuildContext context, Duration d) =>
    _reduce(context) ? Duration.zero : d;

const List<ui.FontFeature> _tabular = <ui.FontFeature>[
  ui.FontFeature.tabularFigures(),
];

const List<String> _weekdaysAr = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _monthsAr = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// `9:41` style clock text (12-hour, no suffix).
String _clockText(DateTime t) {
  final int h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')}';
}

/// `الخميس، ٢٤ ديسمبر` style Arabic date text (Latin digits).
String _arabicDate(DateTime t) =>
    '${_weekdaysAr[t.weekday - 1]}، ${t.day} ${_monthsAr[t.month - 1]}';

String _mmss(Duration d) {
  final int total = d.inSeconds < 0 ? 0 : d.inSeconds;
  final int m = total ~/ 60;
  final int s = total % 60;
  return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

/// Frosted glass panel: real backdrop blur, translucent theme surface,
/// hairline rim, petal corners.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.radius = SukoonRadius.xl,
    this.padding,
    this.alpha = 0.55,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final BorderRadius border = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: border,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: alpha),
            borderRadius: border,
            border: Border.all(color: colors.onSurface.withValues(alpha: 0.10)),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Small round glass / filled icon button with an Arabic semantics label.
class _RoundBtn extends StatelessWidget {
  const _RoundBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 44,
    this.fill,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final Color? fill;
  final Color? iconColor;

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
            color: fill ?? colors.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: size * 0.48,
            color: iconColor ?? colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Gradient artwork tile with a soft seed-glow orb — Sukoon's stand-in
/// for photos / album art when no image is supplied.
class _ArtTile extends StatelessWidget {
  const _ArtTile({required this.colors, this.icon, this.radius = 18});

  final List<Color> colors;
  final IconData? icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -14,
            end: -10,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ),
          if (icon != null)
            Center(
              child: Icon(
                icon,
                size: 30,
                color: Colors.white.withValues(alpha: 0.92),
              ),
            ),
        ],
      ),
    );
  }
}

List<Color> _seedGradient(ColorScheme c) => <Color>[
  c.primary,
  c.tertiary,
  c.secondary,
];

// ---------------------------------------------------------------------------
// 1. Home widgets
// ---------------------------------------------------------------------------

/// Home-screen widget footprint.
enum SukoonWidgetSize {
  /// One cell (roughly square).
  small,

  /// Two cells wide, one tall.
  medium,

  /// Two cells wide, two tall.
  large,
}

extension on SukoonWidgetSize {
  double get height => switch (this) {
    SukoonWidgetSize.small => 176,
    SukoonWidgetSize.medium => 186,
    SukoonWidgetSize.large => 372,
  };
}

/// The Sukoon home-widget shell: petal corners, optional gradient wash
/// with a seed-glow orb, title row, and press feedback.
///
/// Width comes from the parent (a grid cell, a row, a stack); [size]
/// fixes the height so widgets line up like real home-screen cells.
class SukoonHomeWidget extends StatelessWidget {
  const SukoonHomeWidget({
    super.key,
    required this.child,
    this.size = SukoonWidgetSize.small,
    this.title,
    this.icon,
    this.gradientColors,
    this.backgroundColor,
    this.foregroundColor,
    this.onTap,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(SukoonSpacing.md),
  });

  /// Widget body, laid out under the optional title row.
  final Widget child;

  /// Footprint; controls the fixed height.
  final SukoonWidgetSize size;

  /// Small caps-style title shown at the top (e.g. 'الطقس').
  final String? title;

  /// Optional title icon.
  final IconData? icon;

  /// When set (2+ colors), paints a diagonal gradient wash and the
  /// foreground defaults to white.
  final List<Color>? gradientColors;

  /// Flat fill when no gradient is given.
  final Color? backgroundColor;

  /// Text/icon color override.
  final Color? foregroundColor;

  /// Tap handler.
  final VoidCallback? onTap;

  /// Screen-reader label; defaults to [title].
  final String? semanticLabel;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool gradient = gradientColors != null && gradientColors!.length > 1;
    final Color fg =
        foregroundColor ?? (gradient ? Colors.white : colors.onSurface);
    final Widget body = Container(
      height: size.height,
      decoration: BoxDecoration(
        color: gradient
            ? null
            : (backgroundColor ?? colors.surfaceContainerLow),
        gradient: gradient
            ? LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: gradientColors!,
              )
            : null,
        borderRadius: SukoonRadius.petalLarge,
        border: Border.all(
          color: gradient
              ? Colors.white.withValues(alpha: 0.18)
              : colors.outlineVariant,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: SukoonRadius.petalLarge.resolve(
          Directionality.of(context),
        ),
        child: Stack(
          children: <Widget>[
            if (gradient)
              PositionedDirectional(
                top: -36,
                end: -24,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
              ),
            Padding(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (title != null) ...<Widget>[
                    Row(
                      children: <Widget>[
                        if (icon != null) ...<Widget>[
                          Icon(
                            icon,
                            size: 15,
                            color: fg.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Flexible(
                          child: Text(
                            title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: fg.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                  ],
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: fg),
                      child: IconTheme.merge(
                        data: IconThemeData(color: fg),
                        child: child,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      button: onTap != null,
      label: semanticLabel ?? title,
      child: GestureDetector(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: body,
      ),
    );
  }
}

/// One hour in [SukoonWeatherWidget]'s forecast strip.
class SukoonHourForecast {
  const SukoonHourForecast({
    required this.hourLabel,
    required this.temp,
    this.icon = Icons.wb_sunny_rounded,
  });

  /// e.g. 'الآن' or '٣م'.
  final String hourLabel;

  /// Temperature in degrees.
  final int temp;

  /// Condition icon.
  final IconData icon;
}

/// Weather home widget: big temperature, condition, high/low, and an
/// hourly strip on medium/large.
class SukoonWeatherWidget extends StatelessWidget {
  const SukoonWeatherWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.city = 'القاهرة',
    this.temp = 28,
    this.condition = 'مشمس غالبًا',
    this.high = 31,
    this.low = 19,
    this.icon = Icons.wb_sunny_rounded,
    this.hourly = const <SukoonHourForecast>[
      SukoonHourForecast(hourLabel: 'الآن', temp: 28),
      SukoonHourForecast(hourLabel: '١م', temp: 30),
      SukoonHourForecast(hourLabel: '٢م', temp: 31),
      SukoonHourForecast(hourLabel: '٣م', temp: 30, icon: Icons.cloud_rounded),
      SukoonHourForecast(hourLabel: '٤م', temp: 28, icon: Icons.cloud_rounded),
    ],
    this.onTap,
  });

  final SukoonWidgetSize size;
  final String city;
  final int temp;
  final String condition;
  final int high;
  final int low;
  final IconData icon;
  final List<SukoonHourForecast> hourly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return SukoonHomeWidget(
      size: size,
      title: city,
      icon: Icons.location_on_rounded,
      gradientColors: <Color>[colors.primary, colors.tertiary],
      onTap: onTap,
      semanticLabel: 'الطقس في $city: $temp درجة، $condition',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    '$temp°',
                    style: context.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w300,
                      fontFeatures: _tabular,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Icon(icon, size: 30, color: Colors.white),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            condition,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'العظمى $high° · الصغرى $low°',
            style: context.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              fontFeatures: _tabular,
            ),
          ),
          if (size != SukoonWidgetSize.small && hourly.isNotEmpty) ...<Widget>[
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (final SukoonHourForecast h in hourly.take(5))
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        h.hourLabel,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Icon(h.icon, size: 15, color: Colors.white),
                      const SizedBox(height: 3),
                      Text(
                        '${h.temp}°',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One event row in [SukoonCalendarWidget].
class SukoonCalendarEvent {
  const SukoonCalendarEvent({
    required this.time,
    required this.title,
    this.color,
  });

  /// e.g. '١٠:٠٠'.
  final String time;

  /// Event title.
  final String title;

  /// Accent bar color; defaults to the theme primary.
  final Color? color;
}

/// Calendar home widget: weekday, big day number, upcoming events.
class SukoonCalendarWidget extends StatelessWidget {
  const SukoonCalendarWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.date,
    this.events = const <SukoonCalendarEvent>[
      SukoonCalendarEvent(time: '١٠:٠٠', title: 'اجتماع الفريق'),
      SukoonCalendarEvent(time: '١٢:٣٠', title: 'غداء مع سارة'),
      SukoonCalendarEvent(time: '١٦:٠٠', title: 'تمرين الجري'),
    ],
    this.onTap,
  });

  final SukoonWidgetSize size;

  /// Defaults to today.
  final DateTime? date;
  final List<SukoonCalendarEvent> events;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime d = date ?? DateTime.now();
    final int shown = size == SukoonWidgetSize.large ? 4 : 2;
    return SukoonHomeWidget(
      size: size,
      title: 'التقويم',
      icon: Icons.calendar_month_rounded,
      onTap: onTap,
      semanticLabel: 'التقويم: ${_arabicDate(d)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _weekdaysAr[d.weekday - 1],
            style: context.textTheme.labelLarge?.copyWith(
              color: colors.error,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${d.day}',
            style: context.textTheme.displaySmall?.copyWith(
              fontSize: 36,
              fontWeight: FontWeight.w300,
              fontFeatures: _tabular,
              height: 1.05,
            ),
          ),
          const Spacer(),
          for (final SukoonCalendarEvent e in events.take(shown))
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 3.5,
                    height: 18,
                    decoration: BoxDecoration(
                      color: e.color ?? colors.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          e.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          e.time,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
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

/// One device row in [SukoonBatteryWidget].
class SukoonBatteryDevice {
  const SukoonBatteryDevice({
    required this.name,
    required this.percent,
    this.icon = Icons.headphones_rounded,
  });

  final String name;

  /// 0–100.
  final int percent;
  final IconData icon;
}

/// Battery home widget: a charge ring for the phone plus device rows.
class SukoonBatteryWidget extends StatelessWidget {
  const SukoonBatteryWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.percent = 82,
    this.charging = false,
    this.devices = const <SukoonBatteryDevice>[
      SukoonBatteryDevice(name: 'السماعات', percent: 64),
      SukoonBatteryDevice(
        name: 'الساعة',
        percent: 47,
        icon: Icons.watch_rounded,
      ),
    ],
    this.onTap,
  });

  final SukoonWidgetSize size;

  /// Phone charge, 0–100.
  final int percent;
  final bool charging;
  final List<SukoonBatteryDevice> devices;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final Color ringColor = percent <= 20 ? colors.error : colors.primary;
    return SukoonHomeWidget(
      size: size,
      title: 'البطارية',
      icon: Icons.battery_full_rounded,
      onTap: onTap,
      semanticLabel:
          'البطارية $percent بالمئة${charging ? '، جارٍ الشحن' : ''}',
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 54,
            height: 54,
            child: CustomPaint(
              painter: _ChargeRingPainter(
                fraction: percent / 100,
                color: ringColor,
                track: colors.surfaceContainerHighest,
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '$percent٪',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: _tabular,
                      ),
                    ),
                    Icon(
                      charging
                          ? Icons.bolt_rounded
                          : Icons.phone_android_rounded,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: SukoonSpacing.sm),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final SukoonBatteryDevice d in devices.take(3))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: <Widget>[
                        Icon(d.icon, size: 15, color: colors.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                        Text(
                          '${d.percent}٪',
                          style: context.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: _tabular,
                          ),
                        ),
                      ],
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

class _ChargeRingPainter extends CustomPainter {
  const _ChargeRingPainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  final double fraction;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 - 5;
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, base..color = track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * fraction.clamp(0.0, 1.0),
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_ChargeRingPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}

/// Activity home widget: the three Sukoon rings with Arabic labels.
class SukoonActivityWidget extends StatelessWidget {
  const SukoonActivityWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.move = 0.78,
    this.exercise = 0.55,
    this.stand = 0.9,
    this.moveText = '٤٢٠/٥٤٠ سعرة',
    this.exerciseText = '٢٢/٤٠ دقيقة',
    this.standText = '١١/١٢ ساعة',
    this.onTap,
  });

  final SukoonWidgetSize size;

  /// Ring fractions 0–1.
  final double move;
  final double exercise;
  final double stand;
  final String moveText;
  final String exerciseText;
  final String standText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<(String, String, Color)> rows = <(String, String, Color)>[
      ('الحركة', moveText, colors.error),
      ('التمرين', exerciseText, colors.primary),
      ('الوقوف', standText, colors.tertiary),
    ];
    return SukoonHomeWidget(
      size: size,
      title: 'النشاط',
      icon: Icons.directions_run_rounded,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool narrow = constraints.maxWidth < 230;
          final Widget rings = SukoonActivityRings(
            size: size == SukoonWidgetSize.large ? 150 : 84,
            strokeWidth: 10,
            ringGap: 3,
            rings: <SukoonRingData>[
              SukoonRingData(value: move, label: 'الحركة', color: colors.error),
              SukoonRingData(
                value: exercise,
                label: 'التمرين',
                color: colors.primary,
              ),
              SukoonRingData(
                value: stand,
                label: 'الوقوف',
                color: colors.tertiary,
              ),
            ],
          );
          final Widget labels = Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (String label, String value, Color c) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        label,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: c,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
          if (narrow) {
            return Center(child: rings);
          }
          return Row(
            children: <Widget>[
              rings,
              const SizedBox(width: SukoonSpacing.sm),
              Expanded(child: labels),
            ],
          );
        },
      ),
    );
  }
}

/// Music home widget: artwork, track, progress and transport controls.
class SukoonMusicWidget extends StatefulWidget {
  const SukoonMusicWidget({
    super.key,
    this.size = SukoonWidgetSize.medium,
    this.title = 'ليالي السكون',
    this.artist = 'فرقة النور',
    this.progress = 0.42,
    this.initiallyPlaying = false,
    this.onPlayPause,
    this.onNext,
    this.onPrevious,
    this.onTap,
  });

  final SukoonWidgetSize size;
  final String title;
  final String artist;

  /// 0–1.
  final double progress;
  final bool initiallyPlaying;
  final ValueChanged<bool>? onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onTap;

  @override
  State<SukoonMusicWidget> createState() => _SukoonMusicWidgetState();
}

class _SukoonMusicWidgetState extends State<SukoonMusicWidget> {
  late bool _playing = widget.initiallyPlaying;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return SukoonHomeWidget(
      size: widget.size,
      gradientColors: <Color>[
        colors.primaryContainer,
        colors.tertiaryContainer,
      ],
      foregroundColor: colors.onPrimaryContainer,
      onTap: widget.onTap,
      semanticLabel: 'الموسيقى: ${widget.title} — ${widget.artist}',
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 92,
            height: 92,
            child: _ArtTile(
              colors: _seedGradient(colors),
              icon: Icons.album_rounded,
              radius: 20,
            ),
          ),
          const SizedBox(width: SukoonSpacing.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  widget.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: widget.progress.clamp(0.0, 1.0),
                    minHeight: 5,
                    backgroundColor: colors.onPrimaryContainer.withValues(
                      alpha: 0.18,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _RoundBtn(
                      icon: Icons.skip_previous_rounded,
                      label: 'السابق',
                      size: 38,
                      fill: Colors.transparent,
                      iconColor: colors.onPrimaryContainer,
                      onTap: widget.onPrevious ?? () {},
                    ),
                    _RoundBtn(
                      icon: _playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      label: _playing ? 'إيقاف مؤقت' : 'تشغيل',
                      size: 46,
                      fill: colors.primary,
                      iconColor: colors.onPrimary,
                      onTap: () {
                        setState(() => _playing = !_playing);
                        widget.onPlayPause?.call(_playing);
                      },
                    ),
                    _RoundBtn(
                      icon: Icons.skip_next_rounded,
                      label: 'التالي',
                      size: 38,
                      fill: Colors.transparent,
                      iconColor: colors.onPrimaryContainer,
                      onTap: widget.onNext ?? () {},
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

/// Photos home widget: a mosaic of gradient memory tiles with a caption.
class SukoonPhotosWidget extends StatelessWidget {
  const SukoonPhotosWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.caption = 'ذكريات الصيف',
    this.subtitle = 'قبل عام',
    this.tileGradients,
    this.onTap,
  });

  final SukoonWidgetSize size;
  final String caption;
  final String subtitle;

  /// Gradient pairs for the tiles; defaults derive from the theme.
  final List<List<Color>>? tileGradients;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<List<Color>> tiles =
        tileGradients ??
        <List<Color>>[
          <Color>[colors.primary, colors.tertiary],
          <Color>[colors.tertiary, colors.secondary],
          <Color>[colors.secondary, colors.primary],
          <Color>[colors.primaryContainer, colors.tertiaryContainer],
        ];
    return SukoonHomeWidget(
      size: size,
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: 'الصور: $caption',
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(child: _ArtTile(colors: tiles[0], radius: 0)),
                    Expanded(
                      child: _ArtTile(
                        colors: tiles[2 % tiles.length],
                        radius: 0,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: _ArtTile(
                        colors: tiles[1 % tiles.length],
                        radius: 0,
                      ),
                    ),
                    Expanded(
                      child: _ArtTile(
                        colors: tiles[3 % tiles.length],
                        radius: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          PositionedDirectional(
            start: 14,
            bottom: 12,
            end: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    shadows: const <Shadow>[
                      Shadow(color: Color(0x66000000), blurRadius: 8),
                    ],
                  ),
                ),
                Text(
                  subtitle,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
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

/// One reminder row in [SukoonRemindersWidget].
class SukoonReminderItem {
  const SukoonReminderItem({required this.title, this.done = false, this.due});

  final String title;
  final bool done;

  /// e.g. 'اليوم ٥م'.
  final String? due;
}

/// Reminders home widget with tappable completion circles.
class SukoonRemindersWidget extends StatefulWidget {
  const SukoonRemindersWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.items = const <SukoonReminderItem>[
      SukoonReminderItem(title: 'شراء القهوة', due: 'اليوم'),
      SukoonReminderItem(title: 'الاتصال بأمي'),
      SukoonReminderItem(title: 'تجديد الاشتراك', done: true),
    ],
    this.onToggle,
    this.onTap,
  });

  final SukoonWidgetSize size;
  final List<SukoonReminderItem> items;
  final void Function(int index, bool done)? onToggle;
  final VoidCallback? onTap;

  @override
  State<SukoonRemindersWidget> createState() => _SukoonRemindersWidgetState();
}

class _SukoonRemindersWidgetState extends State<SukoonRemindersWidget> {
  late List<bool> _done = widget.items
      .map((SukoonReminderItem e) => e.done)
      .toList();

  @override
  void didUpdateWidget(SukoonRemindersWidget old) {
    super.didUpdateWidget(old);
    if (old.items.length != widget.items.length) {
      _done = widget.items.map((SukoonReminderItem e) => e.done).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final int remaining = _done.where((bool d) => !d).length;
    final int shown = widget.size == SukoonWidgetSize.large ? 6 : 3;
    return SukoonHomeWidget(
      size: widget.size,
      title: 'التذكيرات',
      icon: Icons.checklist_rounded,
      onTap: widget.onTap,
      semanticLabel: 'التذكيرات: $remaining متبقية',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '$remaining',
            style: context.textTheme.headlineSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w800,
              fontFeatures: _tabular,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          for (int i = 0; i < math.min(shown, widget.items.length); i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2.5),
              child: Semantics(
                button: true,
                label: '${widget.items[i].title}${_done[i] ? '، مكتمل' : ''}',
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _done[i] = !_done[i]);
                    widget.onToggle?.call(i, _done[i]);
                  },
                  child: Row(
                    children: <Widget>[
                      AnimatedContainer(
                        duration: _dur(context, SukoonMotion.quick),
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _done[i] ? colors.primary : Colors.transparent,
                          border: Border.all(
                            color: _done[i] ? colors.primary : colors.outline,
                            width: 1.6,
                          ),
                        ),
                        child: _done[i]
                            ? Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: colors.onPrimary,
                              )
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.items[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: _done[i]
                                ? colors.onSurfaceVariant
                                : colors.onSurface,
                            decoration: _done[i]
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      if (widget.items[i].due != null)
                        Text(
                          widget.items[i].due!,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.error,
                            fontWeight: FontWeight.w700,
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
}

/// Analog clock face painter — petal ticks, seed second hand.
class SukoonAnalogClockPainter extends CustomPainter {
  const SukoonAnalogClockPainter({
    required this.time,
    required this.faceColor,
    required this.handColor,
    required this.accentColor,
    this.showSeconds = true,
  });

  final DateTime time;
  final Color faceColor;
  final Color handColor;
  final Color accentColor;
  final bool showSeconds;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double r = size.shortestSide / 2;
    canvas.drawCircle(center, r, Paint()..color = faceColor);
    final Paint tick = Paint()
      ..strokeCap = StrokeCap.round
      ..color = handColor.withValues(alpha: 0.55);
    for (int i = 0; i < 12; i++) {
      final double a = i * math.pi / 6;
      final bool major = i % 3 == 0;
      tick.strokeWidth = major ? 3 : 1.6;
      final Offset outer = center + Offset(math.sin(a), -math.cos(a)) * (r - 5);
      final Offset inner =
          center + Offset(math.sin(a), -math.cos(a)) * (r - (major ? 13 : 10));
      canvas.drawLine(inner, outer, tick);
    }
    void hand(double turns, double length, double width, Color color) {
      final double a = turns * math.pi * 2;
      canvas.drawLine(
        center,
        center + Offset(math.sin(a), -math.cos(a)) * length,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final double minute = (time.minute + time.second / 60) / 60;
    final double hour = ((time.hour % 12) + minute) / 12;
    hand(hour, r * 0.52, 5.5, handColor);
    hand(minute, r * 0.78, 3.6, handColor);
    if (showSeconds) hand(time.second / 60, r * 0.86, 1.8, accentColor);
    canvas.drawCircle(center, 4.5, Paint()..color = accentColor);
    canvas.drawCircle(center, 2, Paint()..color = faceColor);
  }

  @override
  bool shouldRepaint(SukoonAnalogClockPainter old) =>
      old.time != time ||
      old.faceColor != faceColor ||
      old.handColor != handColor ||
      old.accentColor != accentColor ||
      old.showSeconds != showSeconds;
}

/// Clock home widget: analog face + city + digital time.
class SukoonClockWidget extends StatelessWidget {
  const SukoonClockWidget({
    super.key,
    this.size = SukoonWidgetSize.small,
    this.time,
    this.city = 'القاهرة',
    this.onTap,
  });

  final SukoonWidgetSize size;

  /// Defaults to now.
  final DateTime? time;
  final String city;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime t = time ?? DateTime.now();
    final double face = size == SukoonWidgetSize.large ? 200 : 88;
    return SukoonHomeWidget(
      size: size,
      onTap: onTap,
      semanticLabel: 'الساعة في $city: ${_clockText(t)}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: face,
            height: face,
            child: CustomPaint(
              painter: SukoonAnalogClockPainter(
                time: t,
                faceColor: colors.surfaceContainerHighest,
                handColor: colors.onSurface,
                accentColor: colors.primary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            city,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            _clockText(t),
            style: context.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontFeatures: _tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// A swipeable stack of home widgets (vertical by default) with dots —
/// flick through weather, calendar, music in one cell.
class SukoonWidgetStack extends StatefulWidget {
  const SukoonWidgetStack({
    super.key,
    required this.children,
    this.axis = Axis.vertical,
    this.height = 176,
    this.initialPage = 0,
    this.onPageChanged,
  });

  final List<Widget> children;
  final Axis axis;
  final double height;
  final int initialPage;
  final ValueChanged<int>? onPageChanged;

  @override
  State<SukoonWidgetStack> createState() => _SukoonWidgetStackState();
}

class _SukoonWidgetStackState extends State<SukoonWidgetStack> {
  late final PageController _controller = PageController(
    initialPage: widget.initialPage,
  );
  late int _page = widget.initialPage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool vertical = widget.axis == Axis.vertical;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'مكدّس ودجت، ${_page + 1} من ${widget.children.length}',
      child: SizedBox(
        height: widget.height,
        child: Stack(
          children: <Widget>[
            PageView(
              controller: _controller,
              scrollDirection: widget.axis,
              onPageChanged: (int p) {
                setState(() => _page = p);
                widget.onPageChanged?.call(p);
              },
              children: widget.children,
            ),
            PositionedDirectional(
              end: vertical ? 8 : null,
              bottom: vertical ? null : 8,
              top: vertical ? 0 : null,
              start: vertical ? null : 0,
              child: SizedBox(
                width: vertical ? 10 : widget.height,
                height: vertical ? widget.height : 10,
                child: Center(
                  child: Flex(
                    direction: widget.axis,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (int i = 0; i < widget.children.length; i++)
                        AnimatedContainer(
                          duration: _dur(context, SukoonMotion.quick),
                          margin: const EdgeInsets.all(2.5),
                          width: vertical ? 6 : (i == _page ? 16 : 6),
                          height: vertical ? (i == _page ? 16 : 6) : 6,
                          decoration: BoxDecoration(
                            color: i == _page
                                ? colors.primary
                                : colors.onSurface.withValues(alpha: 0.28),
                            borderRadius: BorderRadius.circular(99),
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
    );
  }
}

/// Home-screen grid with a jiggle edit mode: long-press any cell (or
/// flip [editMode]) and the widgets wobble with minus badges, exactly
/// the affordance people already know. Reduced-motion keeps them still
/// while badges remain tappable.
class SukoonWidgetGrid extends StatefulWidget {
  const SukoonWidgetGrid({
    super.key,
    required this.children,
    this.crossAxisCount = 2,
    this.spacing = SukoonSpacing.md,
    this.childAspectRatio = 1,
    this.editMode,
    this.onEditModeChanged,
    this.onRemove,
  });

  final List<Widget> children;
  final int crossAxisCount;
  final double spacing;
  final double childAspectRatio;

  /// Controlled edit mode; null = internal (long-press toggles).
  final bool? editMode;
  final ValueChanged<bool>? onEditModeChanged;

  /// Called with the cell index when its minus badge is tapped.
  final ValueChanged<int>? onRemove;

  @override
  State<SukoonWidgetGrid> createState() => _SukoonWidgetGridState();
}

class _SukoonWidgetGridState extends State<SukoonWidgetGrid>
    with SingleTickerProviderStateMixin {
  bool _internalEdit = false;
  late final AnimationController _jiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  bool get _editing => widget.editMode ?? _internalEdit;

  void _setEditing(bool value) {
    if (widget.editMode == null) setState(() => _internalEdit = value);
    widget.onEditModeChanged?.call(value);
    _syncJiggle();
  }

  void _syncJiggle() {
    if (_editing && !_reduce(context)) {
      if (!_jiggle.isAnimating) _jiggle.repeat(reverse: true);
    } else {
      _jiggle.stop();
      _jiggle.value = 0.5;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncJiggle();
  }

  @override
  void didUpdateWidget(SukoonWidgetGrid old) {
    super.didUpdateWidget(old);
    _syncJiggle();
  }

  @override
  void dispose() {
    _jiggle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (_editing)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Semantics(
              button: true,
              label: 'تم، إنهاء التحرير',
              child: GestureDetector(
                onTap: () => _setEditing(false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    'تم',
                    style: context.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.children.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.crossAxisCount,
            mainAxisSpacing: widget.spacing,
            crossAxisSpacing: widget.spacing,
            childAspectRatio: widget.childAspectRatio,
          ),
          itemBuilder: (BuildContext context, int i) {
            return GestureDetector(
              onLongPress: () {
                HapticFeedback.mediumImpact();
                _setEditing(!_editing);
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _jiggle,
                      builder: (BuildContext context, Widget? child) {
                        final double phase = i.isEven ? 1 : -1;
                        final double angle = _editing && !_reduce(context)
                            ? (_jiggle.value - 0.5) * 0.035 * phase
                            : 0;
                        return Transform.rotate(angle: angle, child: child);
                      },
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 176,
                          height: 176 / widget.childAspectRatio,
                          child: widget.children[i],
                        ),
                      ),
                    ),
                  ),
                  if (_editing)
                    PositionedDirectional(
                      top: -7,
                      start: -7,
                      child: Semantics(
                        button: true,
                        label: 'إزالة الودجت ${i + 1}',
                        child: GestureDetector(
                          onTap: () => widget.onRemove?.call(i),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              shape: BoxShape.circle,
                              border: Border.all(color: colors.outlineVariant),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: colors.shadow.withValues(alpha: 0.18),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.remove_rounded,
                              size: 17,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 2. StandBy
// ---------------------------------------------------------------------------

/// What [SukoonStandBy] shows while the phone rests sideways.
enum SukoonStandByMode {
  /// Giant tabular clock + Arabic date.
  clock,

  /// Month grid with today blooming.
  calendar,

  /// Memory tiles with the time floating over them.
  photos,
}

/// Full-screen standby surface: huge calm time, Arabic date, and an
/// optional deep-red night tint that spares dark-adapted eyes.
class SukoonStandBy extends StatelessWidget {
  const SukoonStandBy({
    super.key,
    this.mode = SukoonStandByMode.clock,
    this.time,
    this.nightTint = false,
    this.height = 440,
    this.photoGradients,
    this.caption = 'ذكرياتنا',
  });

  final SukoonStandByMode mode;

  /// Defaults to now.
  final DateTime? time;

  /// Deep-red night palette instead of the theme-derived one.
  final bool nightTint;
  final double height;
  final List<List<Color>>? photoGradients;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime t = time ?? DateTime.now();
    const Color nightBg = Color(0xFF140404);
    const Color nightFg = Color(0xFFFF5A4E);
    final Color bg = nightTint ? nightBg : const Color(0xFF0B100E);
    final Color fg = nightTint ? nightFg : Colors.white;
    final Color accent = nightTint ? nightFg : colors.primaryContainer;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'وضع الاستعداد: ${_clockText(t)}، ${_arabicDate(t)}',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: SukoonRadius.petalLarge,
          gradient: nightTint
              ? null
              : LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[
                    Color.alphaBlend(
                      colors.primary.withValues(alpha: 0.35),
                      bg,
                    ),
                    bg,
                  ],
                ),
        ),
        child: ClipRRect(
          borderRadius: SukoonRadius.petalLarge.resolve(
            Directionality.of(context),
          ),
          child: switch (mode) {
            SukoonStandByMode.clock => _standByClock(context, t, fg, accent),
            SukoonStandByMode.calendar => _standByCalendar(
              context,
              t,
              fg,
              accent,
            ),
            SukoonStandByMode.photos => _standByPhotos(context, t, fg),
          },
        ),
      ),
    );
  }

  Widget _standByClock(
    BuildContext context,
    DateTime t,
    Color fg,
    Color accent,
  ) {
    return Padding(
      padding: const EdgeInsets.all(SukoonSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            _arabicDate(t),
            style: context.textTheme.titleMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _clockText(t),
              style: TextStyle(
                color: fg,
                fontSize: 150,
                fontWeight: FontWeight.w800,
                letterSpacing: -4,
                height: 1,
                fontFeatures: _tabular,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 54,
            height: 5,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }

  Widget _standByCalendar(
    BuildContext context,
    DateTime t,
    Color fg,
    Color accent,
  ) {
    final int daysInMonth = DateTime(t.year, t.month + 1, 0).day;
    final int firstWeekday = DateTime(t.year, t.month, 1).weekday; // Mon=1
    final int cells = firstWeekday - 1 + daysInMonth;
    return Padding(
      padding: const EdgeInsets.all(SukoonSpacing.xl),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _monthsAr[t.month - 1],
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _arabicDate(t),
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _clockText(t),
                  style: TextStyle(
                    color: fg,
                    fontSize: 56,
                    fontWeight: FontWeight.w800,
                    fontFeatures: _tabular,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: SukoonSpacing.lg),
          Expanded(
            flex: 5,
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (BuildContext context, int i) {
                final int day = i - (firstWeekday - 1) + 1;
                if (day < 1) return const SizedBox.shrink();
                final bool today = day == t.day;
                return Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: today ? accent : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: today
                          ? (nightTint ? Colors.black : const Color(0xFF0B100E))
                          : fg.withValues(alpha: 0.8),
                      fontSize: 13,
                      fontWeight: today ? FontWeight.w800 : FontWeight.w500,
                      fontFeatures: _tabular,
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

  Widget _standByPhotos(BuildContext context, DateTime t, Color fg) {
    final ColorScheme colors = context.colors;
    final List<List<Color>> tiles =
        photoGradients ??
        <List<Color>>[
          <Color>[colors.primary, colors.tertiary],
          <Color>[colors.tertiary, colors.secondary],
          <Color>[colors.secondary, colors.primary],
        ];
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < 3; i++)
              Expanded(
                child: _ArtTile(colors: tiles[i % tiles.length], radius: 0),
              ),
          ],
        ),
        PositionedDirectional(
          start: 22,
          bottom: 18,
          end: 22,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        shadows: const <Shadow>[
                          Shadow(color: Color(0x77000000), blurRadius: 10),
                        ],
                      ),
                    ),
                    Text(
                      _arabicDate(t),
                      style: context.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _clockText(t),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  fontFeatures: _tabular,
                  height: 1,
                  shadows: <Shadow>[
                    Shadow(color: Color(0x77000000), blurRadius: 10),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 3. Control center
// ---------------------------------------------------------------------------

/// Tall pill slider (brightness / volume style): drag or tap anywhere,
/// fill rises from the bottom, icon rides inside.
class SukoonVerticalSlider extends StatelessWidget {
  const SukoonVerticalSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.icon,
    required this.label,
    this.height = 168,
    this.width = 64,
    this.activeColor,
  });

  /// 0–1.
  final double value;
  final ValueChanged<double> onChanged;
  final IconData icon;

  /// Arabic semantics label, e.g. 'السطوع'.
  final String label;
  final double height;
  final double width;
  final Color? activeColor;

  void _update(Offset local) {
    final double v = (1 - local.dy / height).clamp(0.0, 1.0);
    onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final double v = value.clamp(0.0, 1.0);
    final Color fill = activeColor ?? colors.primary;
    return Semantics(
      slider: true,
      label: label,
      value: '${(v * 100).round()}٪',
      increasedValue: '${((v + 0.1).clamp(0.0, 1.0) * 100).round()}٪',
      decreasedValue: '${((v - 0.1).clamp(0.0, 1.0) * 100).round()}٪',
      onIncrease: () => onChanged((v + 0.1).clamp(0.0, 1.0)),
      onDecrease: () => onChanged((v - 0.1).clamp(0.0, 1.0)),
      child: GestureDetector(
        onTapDown: (TapDownDetails d) => _update(d.localPosition),
        onVerticalDragUpdate: (DragUpdateDetails d) => _update(d.localPosition),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(width / 2.6),
          child: Container(
            width: width,
            height: height,
            color: colors.onSurface.withValues(alpha: 0.22),
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: height * v,
                  child: AnimatedContainer(
                    duration: _dur(context, SukoonMotion.quick),
                    color: fill,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Icon(
                    icon,
                    size: 24,
                    color: v > 0.14
                        ? colors.onPrimary
                        : colors.onSurface.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CcToggle {
  const _CcToggle(this.id, this.icon, this.label, this.color);
  final String id;
  final IconData icon;
  final String label;
  final Color color;
}

/// Sukoon control center: one blurred panel of connectivity toggles,
/// tall brightness/volume sliders and quick-action tiles. Long-press a
/// tile to expand its detail strip. All state is internal with
/// optional callbacks, so it drops into a demo or a real settings page.
class SukoonControlCenter extends StatefulWidget {
  const SukoonControlCenter({
    super.key,
    this.initialWifi = true,
    this.initialBluetooth = true,
    this.initialAirplane = false,
    this.initialCellular = true,
    this.initialBrightness = 0.72,
    this.initialVolume = 0.45,
    this.initialFocus = false,
    this.initialFlashlight = false,
    this.onWifiChanged,
    this.onBluetoothChanged,
    this.onAirplaneChanged,
    this.onCellularChanged,
    this.onBrightnessChanged,
    this.onVolumeChanged,
    this.onFocusChanged,
    this.onFlashlightChanged,
    this.onCameraTap,
    this.onQrTap,
    this.onRecordTap,
  });

  final bool initialWifi;
  final bool initialBluetooth;
  final bool initialAirplane;
  final bool initialCellular;
  final double initialBrightness;
  final double initialVolume;
  final bool initialFocus;
  final bool initialFlashlight;
  final ValueChanged<bool>? onWifiChanged;
  final ValueChanged<bool>? onBluetoothChanged;
  final ValueChanged<bool>? onAirplaneChanged;
  final ValueChanged<bool>? onCellularChanged;
  final ValueChanged<double>? onBrightnessChanged;
  final ValueChanged<double>? onVolumeChanged;
  final ValueChanged<bool>? onFocusChanged;
  final ValueChanged<bool>? onFlashlightChanged;
  final VoidCallback? onCameraTap;
  final VoidCallback? onQrTap;
  final VoidCallback? onRecordTap;

  @override
  State<SukoonControlCenter> createState() => _SukoonControlCenterState();
}

class _SukoonControlCenterState extends State<SukoonControlCenter> {
  late bool _wifi = widget.initialWifi;
  late bool _bluetooth = widget.initialBluetooth;
  late bool _airplane = widget.initialAirplane;
  late bool _cellular = widget.initialCellular;
  late double _brightness = widget.initialBrightness;
  late double _volume = widget.initialVolume;
  late bool _focus = widget.initialFocus;
  late bool _flashlight = widget.initialFlashlight;
  bool _recording = false;
  String? _expanded;

  bool _valueOf(String id) => switch (id) {
    'wifi' => _wifi,
    'bluetooth' => _bluetooth,
    'airplane' => _airplane,
    'cellular' => _cellular,
    'focus' => _focus,
    'flashlight' => _flashlight,
    'record' => _recording,
    _ => false,
  };

  void _toggle(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      switch (id) {
        case 'wifi':
          _wifi = !_wifi;
          widget.onWifiChanged?.call(_wifi);
        case 'bluetooth':
          _bluetooth = !_bluetooth;
          widget.onBluetoothChanged?.call(_bluetooth);
        case 'airplane':
          _airplane = !_airplane;
          widget.onAirplaneChanged?.call(_airplane);
        case 'cellular':
          _cellular = !_cellular;
          widget.onCellularChanged?.call(_cellular);
        case 'focus':
          _focus = !_focus;
          widget.onFocusChanged?.call(_focus);
        case 'flashlight':
          _flashlight = !_flashlight;
          widget.onFlashlightChanged?.call(_flashlight);
        case 'record':
          _recording = !_recording;
          widget.onRecordTap?.call();
      }
    });
  }

  Widget _circle(BuildContext context, _CcToggle t, {double size = 54}) {
    final ColorScheme colors = context.colors;
    final bool on = _valueOf(t.id);
    return Semantics(
      button: true,
      toggled: on,
      label: '${t.label}: ${on ? 'مفعّل' : 'معطّل'}',
      child: GestureDetector(
        onTap: () => _toggle(t.id),
        onLongPress: () {
          HapticFeedback.mediumImpact();
          setState(() => _expanded = _expanded == t.id ? null : t.id);
        },
        child: AnimatedContainer(
          duration: _dur(context, SukoonMotion.quick),
          curve: SukoonMotion.pressCurve,
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: on ? t.color : colors.onSurface.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(
            t.icon,
            size: size * 0.46,
            color: on ? Colors.white : colors.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, _CcToggle t, {VoidCallback? action}) {
    final ColorScheme colors = context.colors;
    final bool on = action == null && _valueOf(t.id);
    return Semantics(
      button: true,
      toggled: action == null ? on : null,
      label: action == null ? '${t.label}: ${on ? 'مفعّل' : 'معطّل'}' : t.label,
      child: GestureDetector(
        onTap: action ?? () => _toggle(t.id),
        onLongPress: () {
          HapticFeedback.mediumImpact();
          setState(() => _expanded = _expanded == t.id ? null : t.id);
        },
        child: AnimatedContainer(
          duration: _dur(context, SukoonMotion.quick),
          height: 72,
          decoration: BoxDecoration(
            color: on ? t.color : colors.onSurface.withValues(alpha: 0.13),
            borderRadius: BorderRadius.circular(SukoonRadius.lg),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  t.icon,
                  size: 25,
                  color: on ? Colors.white : colors.onSurface,
                ),
                const SizedBox(height: 4),
                Text(
                  t.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelSmall?.copyWith(
                    color: on ? Colors.white : colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<_CcToggle> connectivity = <_CcToggle>[
      _CcToggle('airplane', Icons.flight_rounded, 'وضع الطيران', colors.error),
      _CcToggle(
        'cellular',
        Icons.signal_cellular_alt_rounded,
        'البيانات',
        colors.primary,
      ),
      _CcToggle('wifi', Icons.wifi_rounded, 'الواي فاي', colors.tertiary),
      _CcToggle(
        'bluetooth',
        Icons.bluetooth_rounded,
        'البلوتوث',
        colors.secondary,
      ),
    ];
    final Map<String, _CcToggle> all = <String, _CcToggle>{
      for (final _CcToggle t in connectivity) t.id: t,
      'focus': _CcToggle(
        'focus',
        Icons.bedtime_rounded,
        'التركيز',
        colors.tertiary,
      ),
      'flashlight': _CcToggle(
        'flashlight',
        Icons.flashlight_on_rounded,
        'الكشاف',
        colors.primary,
      ),
      'camera': _CcToggle(
        'camera',
        Icons.photo_camera_rounded,
        'الكاميرا',
        colors.secondary,
      ),
      'qr': _CcToggle(
        'qr',
        Icons.qr_code_scanner_rounded,
        'الماسح',
        colors.primary,
      ),
      'record': _CcToggle(
        'record',
        Icons.fiber_manual_record_rounded,
        'تسجيل الشاشة',
        colors.error,
      ),
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'مركز التحكم',
      child: _Glass(
        padding: const EdgeInsets.all(SukoonSpacing.md),
        alpha: 0.62,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Container(
                    height: 168,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(SukoonRadius.lg),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            _circle(context, connectivity[0]),
                            _circle(context, connectivity[1]),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            _circle(context, connectivity[2]),
                            _circle(context, connectivity[3]),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                SukoonVerticalSlider(
                  value: _brightness,
                  icon: Icons.light_mode_rounded,
                  label: 'السطوع',
                  onChanged: (double v) {
                    setState(() => _brightness = v);
                    widget.onBrightnessChanged?.call(v);
                  },
                ),
                const SizedBox(width: SukoonSpacing.sm),
                SukoonVerticalSlider(
                  value: _volume,
                  icon: Icons.volume_up_rounded,
                  label: 'الصوت',
                  onChanged: (double v) {
                    setState(() => _volume = v);
                    widget.onVolumeChanged?.call(v);
                  },
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(child: _tile(context, all['focus']!)),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(child: _tile(context, all['flashlight']!)),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: _tile(
                    context,
                    all['camera']!,
                    action: widget.onCameraTap ?? () {},
                  ),
                ),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: _tile(
                    context,
                    all['qr']!,
                    action: widget.onQrTap ?? () {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.sm),
            Row(
              children: <Widget>[
                Expanded(flex: 2, child: _tile(context, all['record']!)),
                const SizedBox(width: SukoonSpacing.sm),
                Expanded(
                  child: Container(
                    height: 72,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: colors.onSurface.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(SukoonRadius.lg),
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.battery_full_rounded,
                          size: 22,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '٨٢٪',
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            AnimatedSize(
              duration: _dur(context, SukoonMotion.bloom),
              curve: SukoonMotion.bloomCurve,
              alignment: Alignment.topCenter,
              child: _expanded == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: SukoonSpacing.sm),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: all[_expanded]!.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(SukoonRadius.lg),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              all[_expanded]!.icon,
                              color: all[_expanded]!.color,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${all[_expanded]!.label} — '
                                '${_valueOf(_expanded!) ? 'مفعّل الآن' : 'معطّل الآن'}',
                                style: context.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _RoundBtn(
                              icon: Icons.close_rounded,
                              label: 'إغلاق التفاصيل',
                              size: 32,
                              onTap: () => setState(() => _expanded = null),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Lock screen
// ---------------------------------------------------------------------------

/// One notification in [SukoonNotificationStack].
class SukoonNotificationItem {
  const SukoonNotificationItem({
    required this.app,
    required this.title,
    required this.body,
    this.timeLabel = 'الآن',
    this.icon = Icons.notifications_rounded,
    this.color,
  });

  final String app;
  final String title;
  final String body;
  final String timeLabel;
  final IconData icon;
  final Color? color;
}

/// Grouped notification stack: collapsed it peeks like a deck of glass
/// cards with a count; tap to bloom open into the full list.
class SukoonNotificationStack extends StatefulWidget {
  const SukoonNotificationStack({
    super.key,
    required this.items,
    this.initiallyExpanded = false,
    this.onItemTap,
  });

  final List<SukoonNotificationItem> items;
  final bool initiallyExpanded;
  final ValueChanged<int>? onItemTap;

  @override
  State<SukoonNotificationStack> createState() =>
      _SukoonNotificationStackState();
}

class _SukoonNotificationStackState extends State<SukoonNotificationStack> {
  late bool _expanded = widget.initiallyExpanded;

  Widget _card(BuildContext context, SukoonNotificationItem n, int index) {
    final ColorScheme colors = context.colors;
    return Semantics(
      button: true,
      label: '${n.app}: ${n.title}. ${n.body}',
      child: GestureDetector(
        onTap: () {
          if (_expanded) {
            widget.onItemTap?.call(index);
          } else {
            HapticFeedback.selectionClick();
            setState(() => _expanded = true);
          }
        },
        child: _Glass(
          radius: SukoonRadius.lg,
          alpha: 0.72,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: n.color ?? colors.primary,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(n.icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            n.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          n.timeLabel,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      n.body,
                      maxLines: _expanded ? 2 : 1,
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

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) return const SizedBox.shrink();
    final ColorScheme colors = context.colors;
    if (_expanded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < widget.items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 8),
            _card(context, widget.items[i], i),
          ],
          const SizedBox(height: 8),
          Semantics(
            button: true,
            label: 'طيّ الإشعارات',
            child: GestureDetector(
              onTap: () => setState(() => _expanded = false),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'إظهار أقل',
                  style: context.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    final int peek = math.min(2, widget.items.length - 1);
    return Semantics(
      button: true,
      label: '${widget.items.length} إشعارات، اضغط للتوسيع',
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          for (int i = peek; i >= 1; i--)
            Positioned(
              left: i * 10.0,
              right: i * 10.0,
              top: i * 9.0,
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.45 - i * 0.12),
                  borderRadius: BorderRadius.circular(SukoonRadius.lg),
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(bottom: peek * 9.0),
            child: _card(context, widget.items.first, 0),
          ),
          if (widget.items.length > 1)
            PositionedDirectional(
              top: -8,
              end: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${widget.items.length}',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w800,
                    fontFeatures: _tabular,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sukoon lock screen: wallpaper wash, giant time, Arabic date, a
/// widget row, live-activity cards, the notification stack, and the
/// two round shortcut buttons resting at the bottom corners.
class SukoonLockScreen extends StatelessWidget {
  const SukoonLockScreen({
    super.key,
    this.time,
    this.height = 660,
    this.wallpaperColors,
    this.widgets,
    this.liveActivities = const <Widget>[],
    this.notifications = const <SukoonNotificationItem>[
      SukoonNotificationItem(
        app: 'الرسائل',
        title: 'سارة',
        body: 'وصلت؟ أنا عند المدخل',
        icon: Icons.chat_bubble_rounded,
      ),
      SukoonNotificationItem(
        app: 'البريد',
        title: 'تذكير بالاجتماع',
        body: 'اجتماع الفريق بعد ساعة',
        timeLabel: 'قبل ١٠ د',
        icon: Icons.mail_rounded,
      ),
      SukoonNotificationItem(
        app: 'النشاط',
        title: 'أحسنت!',
        body: 'أكملت حلقة الحركة اليوم',
        timeLabel: 'قبل ساعة',
        icon: Icons.directions_run_rounded,
      ),
    ],
    this.onFlashlight,
    this.onCamera,
    this.onNotificationTap,
  });

  /// Defaults to now.
  final DateTime? time;
  final double height;

  /// Wallpaper gradient; defaults to a deep sage wash from the theme.
  final List<Color>? wallpaperColors;

  /// Widget row under the clock; defaults to weather / date / battery
  /// mini chips.
  final List<Widget>? widgets;

  /// Live-activity style cards (any widgets) above the notifications.
  final List<Widget> liveActivities;
  final List<SukoonNotificationItem> notifications;
  final VoidCallback? onFlashlight;
  final VoidCallback? onCamera;
  final ValueChanged<int>? onNotificationTap;

  Widget _miniChip(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    return _Glass(
      radius: 20,
      alpha: 0.4,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 17, color: Colors.white),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                value,
                style: context.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontFeatures: _tabular,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                  height: 1.1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final DateTime t = time ?? DateTime.now();
    final List<Color> wall =
        wallpaperColors ??
        <Color>[
          Color.alphaBlend(
            colors.primary.withValues(alpha: 0.55),
            const Color(0xFF0B100E),
          ),
          Color.alphaBlend(
            colors.tertiary.withValues(alpha: 0.4),
            const Color(0xFF101613),
          ),
          const Color(0xFF0B100E),
        ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'شاشة القفل: ${_clockText(t)}، ${_arabicDate(t)}',
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: wall,
          ),
          borderRadius: SukoonRadius.petalLarge,
        ),
        child: ClipRRect(
          borderRadius: SukoonRadius.petalLarge.resolve(
            Directionality.of(context),
          ),
          child: Stack(
            children: <Widget>[
              PositionedDirectional(
                top: -70,
                end: -40,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.lock_rounded,
                      size: 20,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _arabicDate(t),
                      style: context.textTheme.titleMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.92),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _clockText(t),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 96,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -2,
                          height: 1.05,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children:
                          widgets ??
                          <Widget>[
                            _miniChip(
                              context,
                              Icons.wb_sunny_rounded,
                              '٢٨°',
                              'القاهرة',
                            ),
                            _miniChip(
                              context,
                              Icons.calendar_month_rounded,
                              '${t.day}',
                              _monthsAr[t.month - 1],
                            ),
                            _miniChip(
                              context,
                              Icons.battery_full_rounded,
                              '٨٢٪',
                              'البطارية',
                            ),
                          ],
                    ),
                    const Spacer(),
                    for (final Widget activity in liveActivities) ...<Widget>[
                      activity,
                      const SizedBox(height: 10),
                    ],
                    if (notifications.isNotEmpty)
                      Flexible(
                        child: SingleChildScrollView(
                          child: SukoonNotificationStack(
                            items: notifications,
                            onItemTap: onNotificationTap,
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        _RoundBtn(
                          icon: Icons.flashlight_on_rounded,
                          label: 'الكشاف',
                          size: 50,
                          fill: Colors.black.withValues(alpha: 0.35),
                          iconColor: Colors.white,
                          onTap: onFlashlight ?? () {},
                        ),
                        _RoundBtn(
                          icon: Icons.photo_camera_rounded,
                          label: 'الكاميرا',
                          size: 50,
                          fill: Colors.black.withValues(alpha: 0.35),
                          iconColor: Colors.white,
                          onTap: onCamera ?? () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: 134,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(99),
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

// ---------------------------------------------------------------------------
// 5. Pay sheet + wallet passes
// ---------------------------------------------------------------------------

/// Lifecycle of [SukoonPaySheet].
enum SukoonPayState {
  /// Waiting for the confirm tap.
  idle,

  /// Face-unlock style verification is animating.
  verifying,

  /// Paid — bloom check shown.
  success,
}

/// Face-mark painter: rounded-corner frame, two seed eyes, a calm
/// smile. [progress] sweeps a scan line and then draws the smile in.
class SukoonFaceMarkPainter extends CustomPainter {
  const SukoonFaceMarkPainter({
    required this.progress,
    required this.color,
    this.done = false,
  });

  /// 0–1 scan progress.
  final double progress;
  final Color color;
  final bool done;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..color = color;
    const double corner = 20;
    const double inset = 4;
    void bracket(double x, double y, double dx, double dy) {
      final Path p = Path()
        ..moveTo(x + dx * corner, y)
        ..lineTo(x, y)
        ..lineTo(x, y + dy * corner);
      canvas.drawPath(p, stroke);
    }

    bracket(inset, inset, 1, 1);
    bracket(w - inset, inset, -1, 1);
    bracket(inset, h - inset, 1, -1);
    bracket(w - inset, h - inset, -1, -1);
    // Eyes: two seed dots that bloom when done.
    final Paint fill = Paint()..color = color;
    final double eyeR = done ? 5.5 : 4.2;
    canvas.drawCircle(Offset(w * 0.36, h * 0.42), eyeR, fill);
    canvas.drawCircle(Offset(w * 0.64, h * 0.42), eyeR, fill);
    // Smile arc, drawn in with progress.
    final Rect smile = Rect.fromCenter(
      center: Offset(w / 2, h * 0.52),
      width: w * 0.42,
      height: h * 0.36,
    );
    canvas.drawArc(
      smile,
      math.pi * 0.15,
      math.pi * 0.7 * progress.clamp(0.0, 1.0),
      false,
      stroke..strokeWidth = 4,
    );
    // Scan line while verifying.
    if (!done && progress > 0 && progress < 1) {
      final double y = inset + (h - inset * 2) * progress;
      canvas.drawLine(
        Offset(w * 0.18, y),
        Offset(w * 0.82, y),
        Paint()
          ..color = color.withValues(alpha: 0.55)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(SukoonFaceMarkPainter old) =>
      old.progress != progress || old.color != color || old.done != done;
}

/// Pay sheet: a fanned card stack, the amount, and a confirm button
/// that runs a face-unlock style verification into a bloom check.
class SukoonPaySheet extends StatefulWidget {
  const SukoonPaySheet({
    super.key,
    required this.amount,
    this.currency = 'ر.س',
    this.merchant = 'مقهى السكون',
    this.cardLabel = 'بطاقة سكون',
    this.cardLast4 = '٤٢٤٢',
    this.verifyDuration = const Duration(milliseconds: 1100),
    this.onSuccess,
    this.onStateChanged,
  });

  final double amount;
  final String currency;
  final String merchant;
  final String cardLabel;
  final String cardLast4;

  /// How long the verification animation runs before success.
  final Duration verifyDuration;
  final VoidCallback? onSuccess;
  final ValueChanged<SukoonPayState>? onStateChanged;

  @override
  State<SukoonPaySheet> createState() => _SukoonPaySheetState();
}

class _SukoonPaySheetState extends State<SukoonPaySheet>
    with SingleTickerProviderStateMixin {
  SukoonPayState _state = SukoonPayState.idle;
  Timer? _timer;
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: widget.verifyDuration,
  );

  @override
  void dispose() {
    _timer?.cancel();
    _scan.dispose();
    super.dispose();
  }

  void _setState(SukoonPayState s) {
    setState(() => _state = s);
    widget.onStateChanged?.call(s);
  }

  void _confirm() {
    if (_state != SukoonPayState.idle) return;
    HapticFeedback.mediumImpact();
    _setState(SukoonPayState.verifying);
    if (_reduce(context)) {
      _scan.value = 1;
    } else {
      _scan.forward(from: 0);
    }
    _timer = Timer(
      _reduce(context)
          ? const Duration(milliseconds: 60)
          : widget.verifyDuration,
      () {
        if (!mounted) return;
        HapticFeedback.heavyImpact();
        _setState(SukoonPayState.success);
        widget.onSuccess?.call();
      },
    );
  }

  String get _amountText {
    final String fixed = widget.amount.toStringAsFixed(2);
    return fixed.endsWith('.00') ? fixed.substring(0, fixed.length - 3) : fixed;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'الدفع: $_amountText ${widget.currency} إلى ${widget.merchant}',
      child: _Glass(
        alpha: 0.8,
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Fanned card stack.
            SizedBox(
              height: 118,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  for (int i = 2; i >= 0; i--)
                    Transform.translate(
                      offset: Offset(0, -i * 9.0),
                      child: Transform.rotate(
                        angle: (i - 1) * 0.045,
                        child: Container(
                          width: 230 - i * 14.0,
                          height: 96,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: i == 0
                                  ? <Color>[colors.primary, colors.tertiary]
                                  : <Color>[
                                      colors.surfaceContainerHighest,
                                      colors.surfaceContainer,
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(
                              SukoonRadius.md,
                            ),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: colors.shadow.withValues(alpha: 0.16),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: i == 0
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        const Icon(
                                          Icons.contactless_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                        const Spacer(),
                                        Text(
                                          widget.cardLabel,
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Text(
                                      '•••• ${widget.cardLast4}',
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontFeatures: _tabular,
                                            letterSpacing: 1.2,
                                          ),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              widget.merchant,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$_amountText ${widget.currency}',
              style: context.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: _tabular,
              ),
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: _dur(context, SukoonMotion.bloom),
              child: switch (_state) {
                SukoonPayState.idle => Semantics(
                  key: const ValueKey<String>('pay-idle'),
                  button: true,
                  label: 'تأكيد الدفع بالوجه',
                  child: GestureDetector(
                    onTap: _confirm,
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Icon(
                            Icons.face_rounded,
                            color: colors.onPrimary,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'تأكيد بالوجه',
                            style: context.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SukoonPayState.verifying => Column(
                  key: const ValueKey<String>('pay-verifying'),
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    AnimatedBuilder(
                      animation: _scan,
                      builder: (BuildContext context, Widget? child) {
                        return SizedBox(
                          width: 84,
                          height: 84,
                          child: CustomPaint(
                            painter: SukoonFaceMarkPainter(
                              progress: _scan.value,
                              color: colors.primary,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'جارٍ التحقق…',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SukoonPayState.success => Column(
                  key: const ValueKey<String>('pay-success'),
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: 1),
                      duration: _dur(context, SukoonMotion.settle),
                      curve: SukoonMotion.bloomCurve,
                      builder: (BuildContext context, double v, Widget? child) {
                        return Transform.scale(
                          scale: 0.4 + 0.6 * v,
                          child: Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              Container(
                                width: 84 + 26 * v,
                                height: 84 + 26 * v,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.primary.withValues(
                                      alpha: (1 - v) * 0.6,
                                    ),
                                    width: 2.5,
                                  ),
                                ),
                              ),
                              Container(
                                width: 78,
                                height: 78,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 42,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'تم الدفع بنجاح',
                      style: context.textTheme.titleMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Kind of wallet pass.
enum SukoonPassKind {
  /// Flight / travel boarding pass.
  boarding,

  /// Event ticket.
  ticket,

  /// Loyalty / membership card.
  loyalty,
}

/// One labelled field on a [SukoonWalletPass] (gate, seat, points…).
class SukoonPassField {
  const SukoonPassField({required this.label, required this.value});

  final String label;
  final String value;
}

/// Deterministic barcode painter: the same [seed] always draws the
/// same bars, so a pass looks identical on every rebuild / device.
class SukoonBarcodePainter extends CustomPainter {
  const SukoonBarcodePainter({
    required this.seed,
    required this.color,
    this.barCount = 42,
  });

  final String seed;
  final Color color;
  final int barCount;

  /// Bar widths (in units) for [seed] — pure and deterministic.
  static List<double> barWidthsFor(String seed, {int count = 42}) {
    int state = 0x811c9dc5;
    for (final int unit in seed.codeUnits) {
      state = ((state ^ unit) * 0x01000193) & 0x7fffffff;
    }
    if (state == 0) state = 0x2545;
    final List<double> widths = <double>[];
    for (int i = 0; i < count; i++) {
      // xorshift32 — tiny, stable across platforms.
      state ^= (state << 13) & 0x7fffffff;
      state ^= state >> 17;
      state ^= (state << 5) & 0x7fffffff;
      state &= 0x7fffffff;
      widths.add(1 + (state % 3).toDouble()); // 1, 2 or 3 units
    }
    return widths;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final List<double> widths = barWidthsFor(seed, count: barCount);
    final double totalUnits =
        widths.fold<double>(0, (double a, double b) => a + b) +
        (barCount - 1) * 0.9;
    final double unit = size.width / totalUnits;
    final Paint paint = Paint()..color = color;
    double x = 0;
    for (int i = 0; i < widths.length; i++) {
      final double w = widths[i] * unit;
      final bool guard = i < 2 || i >= widths.length - 2;
      canvas.drawRect(
        Rect.fromLTWH(x, 0, w, guard ? size.height : size.height * 0.92),
        paint,
      );
      x += w + 0.9 * unit;
    }
  }

  @override
  bool shouldRepaint(SukoonBarcodePainter old) =>
      old.seed != seed || old.color != color || old.barCount != barCount;
}

/// Wallet pass: boarding pass / ticket / loyalty card with a
/// perforated stub and a seeded barcode.
class SukoonWalletPass extends StatelessWidget {
  const SukoonWalletPass({
    super.key,
    this.kind = SukoonPassKind.boarding,
    required this.title,
    this.subtitle,
    this.holder,
    this.fields = const <SukoonPassField>[],
    this.seed = 'sukoon-pass',
    this.gradientColors,
    this.onTap,
  });

  final SukoonPassKind kind;
  final String title;
  final String? subtitle;
  final String? holder;
  final List<SukoonPassField> fields;

  /// Barcode seed (booking ref, ticket id…).
  final String seed;
  final List<Color>? gradientColors;
  final VoidCallback? onTap;

  IconData get _icon => switch (kind) {
    SukoonPassKind.boarding => Icons.flight_takeoff_rounded,
    SukoonPassKind.ticket => Icons.confirmation_number_rounded,
    SukoonPassKind.loyalty => Icons.card_membership_rounded,
  };

  String get _kindLabel => switch (kind) {
    SukoonPassKind.boarding => 'بطاقة صعود',
    SukoonPassKind.ticket => 'تذكرة',
    SukoonPassKind.loyalty => 'بطاقة ولاء',
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final List<Color> gradient =
        gradientColors ?? <Color>[colors.primary, colors.tertiary];
    return Semantics(
      button: onTap != null,
      label: '$_kindLabel: $title${subtitle == null ? '' : '، $subtitle'}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: SukoonRadius.petalLarge,
            border: Border.all(color: colors.outlineVariant),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.shadow.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: SukoonRadius.petalLarge.resolve(
              Directionality.of(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: gradient,
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(_icon, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        _kindLabel,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (fields.isNotEmpty || holder != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
                    child: Wrap(
                      spacing: 22,
                      runSpacing: 10,
                      children: <Widget>[
                        if (holder != null) _field(context, 'الاسم', holder!),
                        for (final SukoonPassField f in fields)
                          _field(context, f.label, f.value),
                      ],
                    ),
                  ),
                // Perforation.
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: <Widget>[
                      _notch(colors, left: true),
                      Expanded(
                        child: CustomPaint(
                          size: const Size(double.infinity, 1.5),
                          painter: _DashedLinePainter(
                            color: colors.outlineVariant,
                          ),
                        ),
                      ),
                      _notch(colors, left: false),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(34, 0, 34, 16),
                  child: Column(
                    children: <Widget>[
                      SizedBox(
                        height: 54,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: SukoonBarcodePainter(
                            seed: seed,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        seed,
                        style: context.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontFeatures: _tabular,
                          letterSpacing: 2,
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
    );
  }

  Widget _field(BuildContext context, String label, String value) {
    final ColorScheme colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          value,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            fontFeatures: _tabular,
          ),
        ),
      ],
    );
  }

  Widget _notch(ColorScheme colors, {required bool left}) {
    return Transform.translate(
      offset: Offset(left ? -11 : 11, 0),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: colors.surface,
          shape: BoxShape.circle,
          border: Border.all(color: colors.outlineVariant),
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
      ..strokeWidth = 1.5;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(math.min(x + 6, size.width), size.height / 2),
        paint,
      );
      x += 11;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) => old.color != color;
}

/// A fanned stack of wallet passes — tap to bring the next pass to
/// the front, with a position counter.
class SukoonPassStack extends StatefulWidget {
  const SukoonPassStack({super.key, required this.passes, this.onFrontChanged});

  final List<SukoonWalletPass> passes;
  final ValueChanged<int>? onFrontChanged;

  @override
  State<SukoonPassStack> createState() => _SukoonPassStackState();
}

class _SukoonPassStackState extends State<SukoonPassStack> {
  int _front = 0;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    if (widget.passes.isEmpty) return const SizedBox.shrink();
    final int n = widget.passes.length;
    return Semantics(
      button: true,
      label: 'محفظة البطاقات، ${_front + 1} من $n، اضغط للبطاقة التالية',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _front = (_front + 1) % n);
          widget.onFrontChanged?.call(_front);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                for (int depth = math.min(2, n - 1); depth >= 1; depth--)
                  Positioned(
                    left: depth * 12.0,
                    right: depth * 12.0,
                    top: -depth * 10.0,
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: SukoonRadius.petalLarge,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                    ),
                  ),
                AnimatedSwitcher(
                  duration: _dur(context, SukoonMotion.bloom),
                  switchInCurve: SukoonMotion.bloomCurve,
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.96,
                              end: 1,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                  child: KeyedSubtree(
                    key: ValueKey<int>(_front),
                    child: widget.passes[_front],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int i = 0; i < n; i++)
                  AnimatedContainer(
                    duration: _dur(context, SukoonMotion.quick),
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: i == _front ? 18 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == _front
                          ? colors.primary
                          : colors.onSurface.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 6. Camera kit
// ---------------------------------------------------------------------------

/// Capture modes in [SukoonCameraKit].
enum SukoonCameraMode {
  /// بانوراما
  pano('بانوراما'),

  /// بورتريه
  portrait('بورتريه'),

  /// صورة
  photo('صورة'),

  /// فيديو
  video('فيديو');

  const SukoonCameraMode(this.labelAr);

  /// Arabic mode name.
  final String labelAr;
}

/// Painted viewfinder scene: gradient sky, seed sun, layered hills —
/// a calm stand-in until a real camera texture is dropped in.
class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.colors});

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(size.width, 0),
          Offset(0, size.height),
          colors,
          const <double>[0, 0.55, 1],
        ),
    );
    // Sun with halo.
    final Offset sun = Offset(size.width * 0.72, size.height * 0.26);
    canvas.drawCircle(
      sun,
      64,
      Paint()..color = Colors.white.withValues(alpha: 0.20),
    );
    canvas.drawCircle(sun, 34, Paint()..color = const Color(0xFFFFE3A3));
    // Hills.
    void hill(double baseY, double amp, Color color, double phase) {
      final Path p = Path()..moveTo(0, size.height);
      for (double x = 0; x <= size.width; x += 8) {
        final double y =
            baseY + math.sin(x / size.width * math.pi * 1.6 + phase) * amp;
        p.lineTo(x, y);
      }
      p
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(p, Paint()..color = color);
    }

    hill(size.height * 0.62, 26, colors.last.withValues(alpha: 0.45), 0.4);
    hill(size.height * 0.76, 20, colors.last.withValues(alpha: 0.75), 2.1);
    hill(size.height * 0.9, 12, colors.last, 4.0);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.colors != colors;
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 0.8;
    for (int i = 1; i < 3; i++) {
      canvas.drawLine(
        Offset(size.width * i / 3, 0),
        Offset(size.width * i / 3, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(0, size.height * i / 3),
        Offset(size.width, size.height * i / 3),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => false;
}

/// Sukoon camera kit: painted viewfinder with rule-of-thirds grid,
/// tap-to-focus reticle, mode carousel, zoom dial and an animated
/// shutter with capture flash. Simulated capture — wire [onCapture]
/// to a real camera controller in production.
class SukoonCameraKit extends StatefulWidget {
  const SukoonCameraKit({
    super.key,
    this.height = 580,
    this.initialMode = SukoonCameraMode.photo,
    this.onModeChanged,
    this.onCapture,
    this.onZoomChanged,
  });

  final double height;
  final SukoonCameraMode initialMode;
  final ValueChanged<SukoonCameraMode>? onModeChanged;

  /// Fired on shutter press (photo) or record start/stop (video).
  final ValueChanged<SukoonCameraMode>? onCapture;
  final ValueChanged<double>? onZoomChanged;

  @override
  State<SukoonCameraKit> createState() => _SukoonCameraKitState();
}

class _SukoonCameraKitState extends State<SukoonCameraKit>
    with TickerProviderStateMixin {
  late SukoonCameraMode _mode = widget.initialMode;
  double _zoom = 1;
  bool _grid = true;
  bool _flashOn = false;
  bool _recording = false;
  bool _shutterDown = false;
  Offset? _focusPoint;
  late final AnimationController _focusAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final AnimationController _flashAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  static const List<double> _zooms = <double>[0.5, 1, 2, 3];

  @override
  void dispose() {
    _focusAnim.dispose();
    _flashAnim.dispose();
    super.dispose();
  }

  void _tapFocus(TapDownDetails details) {
    setState(() => _focusPoint = details.localPosition);
    if (_reduce(context)) {
      _focusAnim.value = 1;
    } else {
      _focusAnim.forward(from: 0);
    }
  }

  void _shutter() {
    HapticFeedback.mediumImpact();
    if (_mode == SukoonCameraMode.video) {
      setState(() => _recording = !_recording);
    } else if (!_reduce(context)) {
      _flashAnim.forward(from: 0).then((_) {
        if (mounted) _flashAnim.reverse();
      });
    }
    widget.onCapture?.call(_mode);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool video = _mode == SukoonCameraMode.video;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'الكاميرا، وضع ${_mode.labelAr}',
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: SukoonRadius.petalLarge,
        ),
        child: ClipRRect(
          borderRadius: SukoonRadius.petalLarge.resolve(
            Directionality.of(context),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              GestureDetector(
                onTapDown: _tapFocus,
                child: CustomPaint(
                  painter: _ScenePainter(
                    colors: <Color>[
                      colors.tertiaryContainer,
                      colors.primary,
                      colors.primaryContainer,
                    ],
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              if (_grid)
                const IgnorePointer(
                  child: CustomPaint(painter: _GridPainter()),
                ),
              if (_focusPoint != null)
                Positioned(
                  left: _focusPoint!.dx - 36,
                  top: _focusPoint!.dy - 36,
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _focusAnim,
                      builder: (BuildContext context, Widget? child) {
                        final double v = _focusAnim.value;
                        final double scale =
                            1.5 - 0.5 * Curves.easeOut.transform(v);
                        final double opacity = v < 0.75
                            ? 1
                            : 1 - (v - 0.75) / 0.25;
                        return Opacity(
                          opacity: opacity.clamp(0.0, 1.0),
                          child: Transform.scale(scale: scale, child: child),
                        );
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: const Color(0xFFFFD60A),
                            width: 1.8,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.wb_sunny_rounded,
                            size: 16,
                            color: Color(0xFFFFD60A),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              // Capture flash.
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _flashAnim,
                  builder: (BuildContext context, Widget? child) {
                    return Container(
                      color: Colors.white.withValues(
                        alpha: _flashAnim.value * 0.9,
                      ),
                    );
                  },
                ),
              ),
              // Top bar.
              Positioned(
                top: 14,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _RoundBtn(
                      icon: _flashOn
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,
                      label: _flashOn ? 'إيقاف الفلاش' : 'تشغيل الفلاش',
                      size: 40,
                      fill: Colors.black.withValues(alpha: 0.35),
                      iconColor: _flashOn
                          ? const Color(0xFFFFD60A)
                          : Colors.white,
                      onTap: () => setState(() => _flashOn = !_flashOn),
                    ),
                    if (_recording)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFF453A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              'جارٍ التسجيل',
                              style: context.textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    _RoundBtn(
                      icon: Icons.grid_on_rounded,
                      label: _grid ? 'إخفاء الشبكة' : 'إظهار الشبكة',
                      size: 40,
                      fill: Colors.black.withValues(alpha: 0.35),
                      iconColor: _grid ? const Color(0xFFFFD60A) : Colors.white,
                      onTap: () => setState(() => _grid = !_grid),
                    ),
                  ],
                ),
              ),
              // Bottom controls.
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 26, 16, 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.55),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      // Zoom dial.
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            for (final double z in _zooms)
                              Semantics(
                                button: true,
                                selected: _zoom == z,
                                label: 'تقريب $z',
                                child: GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    setState(() => _zoom = z);
                                    widget.onZoomChanged?.call(z);
                                  },
                                  child: AnimatedContainer(
                                    duration: _dur(context, SukoonMotion.quick),
                                    width: 42,
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: _zoom == z
                                          ? Colors.white.withValues(alpha: 0.92)
                                          : Colors.transparent,
                                      shape: BoxShape.circle,
                                    ),
                                    child: ExcludeSemantics(
                                      child: Text(
                                        z == 0.5 ? '.5' : '${z.toInt()}x',
                                        style: context.textTheme.labelMedium
                                            ?.copyWith(
                                              color: _zoom == z
                                                  ? Colors.black
                                                  : Colors.white,
                                              fontWeight: FontWeight.w800,
                                              fontFeatures: _tabular,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Modes carousel.
                      SizedBox(
                        height: 34,
                        child: Row(
                          children: <Widget>[
                            for (final SukoonCameraMode m
                                in SukoonCameraMode.values)
                              Expanded(
                                child: Semantics(
                                  button: true,
                                  selected: _mode == m,
                                  label: 'وضع ${m.labelAr}',
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        _mode = m;
                                        if (m != SukoonCameraMode.video) {
                                          _recording = false;
                                        }
                                      });
                                      widget.onModeChanged?.call(m);
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                      child: ExcludeSemantics(
                                        child: Text(
                                          m.labelAr,
                                          style: context.textTheme.labelLarge
                                              ?.copyWith(
                                                color: _mode == m
                                                    ? const Color(0xFFFFD60A)
                                                    : Colors.white.withValues(
                                                        alpha: 0.85,
                                                      ),
                                                fontWeight: _mode == m
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          SizedBox(
                            width: 46,
                            height: 46,
                            child: _ArtTile(
                              colors: _seedGradient(colors),
                              radius: 10,
                            ),
                          ),
                          // Shutter.
                          Semantics(
                            button: true,
                            label: video
                                ? (_recording ? 'إيقاف التسجيل' : 'بدء التسجيل')
                                : 'التقاط صورة',
                            child: GestureDetector(
                              onTapDown: (_) =>
                                  setState(() => _shutterDown = true),
                              onTapUp: (_) {
                                setState(() => _shutterDown = false);
                                _shutter();
                              },
                              onTapCancel: () =>
                                  setState(() => _shutterDown = false),
                              child: AnimatedScale(
                                scale: _shutterDown ? 0.9 : 1,
                                duration: _dur(context, SukoonMotion.quick),
                                child: Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 4,
                                    ),
                                  ),
                                  child: Center(
                                    child: AnimatedContainer(
                                      duration: _dur(
                                        context,
                                        SukoonMotion.bloom,
                                      ),
                                      width: video && _recording ? 30 : 62,
                                      height: video && _recording ? 30 : 62,
                                      decoration: BoxDecoration(
                                        color: video
                                            ? const Color(0xFFFF453A)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(
                                          video && _recording ? 9 : 99,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _RoundBtn(
                            icon: Icons.cameraswitch_rounded,
                            label: 'تبديل الكاميرا',
                            size: 46,
                            fill: Colors.black.withValues(alpha: 0.4),
                            iconColor: Colors.white,
                            onTap: () {},
                          ),
                        ],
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

// ---------------------------------------------------------------------------
// 7. Lyrics, podcast, voice memo
// ---------------------------------------------------------------------------

/// Karaoke lyrics: the active line blooms in gradient type while its
/// neighbours soften away (opacity + scale + a whisper of blur), and
/// the list glides to keep the current line centred.
class SukoonLyricsView extends StatefulWidget {
  const SukoonLyricsView({
    super.key,
    required this.lines,
    required this.activeIndex,
    this.height = 380,
    this.autoScroll = true,
    this.onLineTap,
  });

  final List<String> lines;
  final int activeIndex;
  final double height;
  final bool autoScroll;
  final ValueChanged<int>? onLineTap;

  @override
  State<SukoonLyricsView> createState() => _SukoonLyricsViewState();
}

class _SukoonLyricsViewState extends State<SukoonLyricsView> {
  static const double _itemExtent = 62;
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToActive());
  }

  @override
  void didUpdateWidget(SukoonLyricsView old) {
    super.didUpdateWidget(old);
    if (old.activeIndex != widget.activeIndex) _scrollToActive();
  }

  void _scrollToActive() {
    if (!widget.autoScroll || !_controller.hasClients) return;
    final double target =
        (widget.activeIndex * _itemExtent) -
        (widget.height / 2 - _itemExtent / 2);
    final double clamped = target.clamp(
      0.0,
      _controller.position.maxScrollExtent,
    );
    if (_reduce(context)) {
      _controller.jumpTo(clamped);
    } else {
      _controller.animateTo(
        clamped,
        duration: SukoonMotion.settle,
        curve: SukoonMotion.travelCurve,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    return Semantics(
      label:
          'كلمات الأغنية، السطر ${widget.activeIndex + 1} من ${widget.lines.length}',
      child: SizedBox(
        height: widget.height,
        child: ListView.builder(
          controller: _controller,
          itemExtent: _itemExtent,
          padding: EdgeInsets.symmetric(
            vertical: widget.height / 2 - _itemExtent / 2,
          ),
          itemCount: widget.lines.length,
          itemBuilder: (BuildContext context, int i) {
            final int distance = (i - widget.activeIndex).abs();
            final bool active = distance == 0;
            final double opacity = active
                ? 1
                : (0.55 - distance * 0.14).clamp(0.14, 0.55);
            Widget line = Text(
              widget.lines[i],
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.headlineSmall?.copyWith(
                color: active ? colors.onSurface : colors.onSurfaceVariant,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                height: 1.25,
              ),
            );
            if (active) {
              line = ShaderMask(
                shaderCallback: (Rect bounds) => LinearGradient(
                  colors: <Color>[colors.primary, colors.tertiary],
                ).createShader(bounds),
                child: Text(
                  widget.lines[i],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              );
            } else if (distance > 1 && !_reduce(context)) {
              line = ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 1.1, sigmaY: 1.1),
                child: line,
              );
            }
            return Semantics(
              button: widget.onLineTap != null,
              selected: active,
              label: widget.lines[i],
              child: GestureDetector(
                onTap: widget.onLineTap == null
                    ? null
                    : () => widget.onLineTap!(i),
                child: AnimatedOpacity(
                  duration: _dur(context, SukoonMotion.bloom),
                  opacity: opacity,
                  child: AnimatedScale(
                    duration: _dur(context, SukoonMotion.bloom),
                    curve: SukoonMotion.bloomCurve,
                    scale: active ? 1 : 0.94,
                    alignment: Directionality.of(context) == TextDirection.rtl
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Align(
                      alignment: Directionality.of(context) == TextDirection.rtl
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: line,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Podcast player: artwork, seekable progress, ±skip, speed chip.
class SukoonPodcastPlayer extends StatefulWidget {
  const SukoonPodcastPlayer({
    super.key,
    this.title = 'حكايات السكون',
    this.show = 'بودكاست الهدوء',
    this.episode = 'الحلقة ١٢ · فن الإصغاء',
    this.duration = const Duration(minutes: 42, seconds: 18),
    this.initialPosition = const Duration(minutes: 13, seconds: 5),
    this.initiallyPlaying = false,
    this.onPlayPause,
    this.onSpeedChanged,
    this.onSeek,
  });

  final String title;
  final String show;
  final String episode;
  final Duration duration;
  final Duration initialPosition;
  final bool initiallyPlaying;
  final ValueChanged<bool>? onPlayPause;
  final ValueChanged<double>? onSpeedChanged;
  final ValueChanged<Duration>? onSeek;

  @override
  State<SukoonPodcastPlayer> createState() => _SukoonPodcastPlayerState();
}

class _SukoonPodcastPlayerState extends State<SukoonPodcastPlayer> {
  static const List<double> _speeds = <double>[0.8, 1, 1.25, 1.5, 2];
  late bool _playing = widget.initiallyPlaying;
  late Duration _position = widget.initialPosition;
  int _speedIndex = 1;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    if (_playing) _startTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _position += Duration(
          milliseconds: (1000 * _speeds[_speedIndex]).round(),
        );
        if (_position >= widget.duration) {
          _position = widget.duration;
          _playing = false;
          _ticker?.cancel();
        }
      });
    });
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _startTicker();
    } else {
      _ticker?.cancel();
    }
    widget.onPlayPause?.call(_playing);
  }

  void _skip(int seconds) {
    setState(() {
      _position = Duration(
        seconds: (_position.inSeconds + seconds).clamp(
          0,
          widget.duration.inSeconds,
        ),
      );
    });
    widget.onSeek?.call(_position);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final double fraction = widget.duration.inSeconds == 0
        ? 0
        : (_position.inSeconds / widget.duration.inSeconds).clamp(0.0, 1.0);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'مشغّل البودكاست: ${widget.title}',
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.lg),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: SukoonRadius.petalLarge,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 168,
              height: 168,
              child: _ArtTile(
                colors: _seedGradient(colors),
                icon: Icons.graphic_eq_rounded,
                radius: 26,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${widget.show} · ${widget.episode}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                void seek(Offset local) {
                  final double f = (local.dx / constraints.maxWidth).clamp(
                    0.0,
                    1.0,
                  );
                  // RTL: the bar fills from the right.
                  final bool rtl =
                      Directionality.of(context) == TextDirection.rtl;
                  final double value = rtl ? 1 - f : f;
                  setState(() {
                    _position = Duration(
                      seconds: (widget.duration.inSeconds * value).round(),
                    );
                  });
                  widget.onSeek?.call(_position);
                }

                return Semantics(
                  label: 'التقدم',
                  value: '${_mmss(_position)} من ${_mmss(widget.duration)}',
                  child: GestureDetector(
                    onTapDown: (TapDownDetails d) => seek(d.localPosition),
                    onHorizontalDragUpdate: (DragUpdateDetails d) =>
                        seek(d.localPosition),
                    child: SizedBox(
                      height: 22,
                      child: Stack(
                        alignment:
                            Directionality.of(context) == TextDirection.rtl
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        children: <Widget>[
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: fraction,
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: <Color>[
                                    colors.primary,
                                    colors.tertiary,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  _mmss(_position),
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontFeatures: _tabular,
                  ),
                ),
                Text(
                  '-${_mmss(widget.duration - _position)}',
                  style: context.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontFeatures: _tabular,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Semantics(
                  button: true,
                  label: 'سرعة التشغيل ${_speeds[_speedIndex]}',
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(
                        () => _speedIndex = (_speedIndex + 1) % _speeds.length,
                      );
                      widget.onSpeedChanged?.call(_speeds[_speedIndex]);
                    },
                    child: Container(
                      width: 52,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        '${_speeds[_speedIndex]}×',
                        style: context.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontFeatures: _tabular,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _RoundBtn(
                  icon: Icons.replay_30_rounded,
                  label: 'رجوع ٣٠ ثانية',
                  size: 50,
                  fill: Colors.transparent,
                  iconColor: colors.onSurface,
                  onTap: () => _skip(-30),
                ),
                const SizedBox(width: 10),
                _RoundBtn(
                  icon: _playing
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  label: _playing ? 'إيقاف مؤقت' : 'تشغيل',
                  size: 68,
                  fill: colors.primary,
                  iconColor: colors.onPrimary,
                  onTap: _toggle,
                ),
                const SizedBox(width: 10),
                _RoundBtn(
                  icon: Icons.forward_30_rounded,
                  label: 'تقديم ٣٠ ثانية',
                  size: 50,
                  fill: Colors.transparent,
                  iconColor: colors.onSurface,
                  onTap: () => _skip(30),
                ),
                const SizedBox(width: 14),
                _RoundBtn(
                  icon: Icons.bedtime_rounded,
                  label: 'مؤقّت النوم',
                  size: 44,
                  fill: colors.surfaceContainerHighest,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Voice-memo recorder: live simulated waveform, elapsed timer and a
/// big record/stop button. Wire [onStop] to real audio in production.
class SukoonVoiceMemoRecorder extends StatefulWidget {
  const SukoonVoiceMemoRecorder({
    super.key,
    this.title = 'تسجيل جديد',
    this.onStop,
    this.onRecordingChanged,
  });

  final String title;

  /// Fired with the recorded length when stopping.
  final ValueChanged<Duration>? onStop;
  final ValueChanged<bool>? onRecordingChanged;

  @override
  State<SukoonVoiceMemoRecorder> createState() =>
      _SukoonVoiceMemoRecorderState();
}

class _SukoonVoiceMemoRecorderState extends State<SukoonVoiceMemoRecorder> {
  static const int _barCount = 36;
  bool _recording = false;
  Duration _elapsed = Duration.zero;
  int _tick = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.mediumImpact();
    setState(() => _recording = !_recording);
    widget.onRecordingChanged?.call(_recording);
    if (_recording) {
      _elapsed = Duration.zero;
      _tick = 0;
      _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (!mounted) return;
        setState(() {
          _tick++;
          _elapsed += const Duration(milliseconds: 100);
        });
      });
    } else {
      _timer?.cancel();
      widget.onStop?.call(_elapsed);
    }
  }

  double _barHeight(int i, bool animate) {
    if (!animate) {
      return 10 + 14 * (0.5 + 0.5 * math.sin(i * 1.7));
    }
    final double wave =
        0.5 +
        0.5 *
            math.sin(_tick * 0.55 + i * 0.85) *
            math.cos(_tick * 0.23 - i * 0.31);
    return 8 + 44 * wave.clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colors;
    final bool animate = _recording && !_reduce(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'مسجّل الصوت: ${widget.title}',
      child: Container(
        padding: const EdgeInsets.all(SukoonSpacing.lg),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: SukoonRadius.petalLarge,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.mic_rounded,
                  size: 20,
                  color: _recording ? colors.error : colors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (_recording)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              _mmss(_elapsed),
              style: context.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w300,
                fontFeatures: _tabular,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  for (int i = 0; i < _barCount; i++)
                    AnimatedContainer(
                      duration: animate
                          ? const Duration(milliseconds: 110)
                          : Duration.zero,
                      width: 4,
                      height: _barHeight(i, animate),
                      margin: const EdgeInsets.symmetric(horizontal: 1.6),
                      decoration: BoxDecoration(
                        color: _recording
                            ? colors.error.withValues(alpha: 0.85)
                            : colors.primary.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Semantics(
              button: true,
              label: _recording ? 'إيقاف التسجيل' : 'بدء التسجيل',
              child: GestureDetector(
                onTap: _toggle,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.outline, width: 3),
                  ),
                  child: Center(
                    child: AnimatedContainer(
                      duration: _dur(context, SukoonMotion.bloom),
                      curve: SukoonMotion.bloomCurve,
                      width: _recording ? 30 : 58,
                      height: _recording ? 30 : 58,
                      decoration: BoxDecoration(
                        color: colors.error,
                        borderRadius: BorderRadius.circular(
                          _recording ? 9 : 99,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _recording ? 'جارٍ التسجيل…' : 'اضغط للتسجيل',
              style: context.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
