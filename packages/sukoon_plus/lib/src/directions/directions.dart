// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// الاتجاهات — نموذج خطوات ووقت وصول وبطاقة عربية نقية، تعمل مع
// sukoon_maps أو أي مصدر مسار (OSRM/Google/خادمك) بدون اعتماد إضافي.
// Directions — a pure steps/ETA model and Arabic card that works with
// sukoon_maps or any routing source, with no extra dependency.

import 'package:sukoon_ui/sukoon_ui.dart';

import '../common/guarded.dart';

/// نوع المناورة في خطوة اتجاهات.
enum SukoonManeuver {
  depart,
  straight,
  turnLeft,
  turnRight,
  slightLeft,
  slightRight,
  sharpLeft,
  sharpRight,
  uTurn,
  roundabout,
  merge,
  exit,
  arrive,
}

/// أيقونة وتسمية عربية لكل مناورة.
extension SukoonManeuverStyle on SukoonManeuver {
  IconData get icon => switch (this) {
    SukoonManeuver.depart => Icons.trip_origin_rounded,
    SukoonManeuver.straight => Icons.straight_rounded,
    SukoonManeuver.turnLeft => Icons.turn_left_rounded,
    SukoonManeuver.turnRight => Icons.turn_right_rounded,
    SukoonManeuver.slightLeft => Icons.turn_slight_left_rounded,
    SukoonManeuver.slightRight => Icons.turn_slight_right_rounded,
    SukoonManeuver.sharpLeft => Icons.turn_sharp_left_rounded,
    SukoonManeuver.sharpRight => Icons.turn_sharp_right_rounded,
    SukoonManeuver.uTurn => Icons.u_turn_left_rounded,
    SukoonManeuver.roundabout => Icons.roundabout_left_rounded,
    SukoonManeuver.merge => Icons.merge_rounded,
    SukoonManeuver.exit => Icons.exit_to_app_rounded,
    SukoonManeuver.arrive => Icons.flag_rounded,
  };

  String get labelAr => switch (this) {
    SukoonManeuver.depart => 'ابدأ',
    SukoonManeuver.straight => 'تابع مستقيمًا',
    SukoonManeuver.turnLeft => 'انعطف يسارًا',
    SukoonManeuver.turnRight => 'انعطف يمينًا',
    SukoonManeuver.slightLeft => 'ميل يسارًا',
    SukoonManeuver.slightRight => 'ميل يمينًا',
    SukoonManeuver.sharpLeft => 'انعطاف حاد يسارًا',
    SukoonManeuver.sharpRight => 'انعطاف حاد يمينًا',
    SukoonManeuver.uTurn => 'استدر للخلف',
    SukoonManeuver.roundabout => 'ادخل الدوّار',
    SukoonManeuver.merge => 'اندمج',
    SukoonManeuver.exit => 'اخرج',
    SukoonManeuver.arrive => 'وصلت',
  };

  /// تحويل نوع مناورة OSRM إلى مناورة سكون. نقي.
  /// Maps an OSRM maneuver type/modifier pair. Pure.
  static SukoonManeuver fromOsrm(String type, String? modifier) {
    return switch ((type, modifier)) {
      ('depart', _) => SukoonManeuver.depart,
      ('arrive', _) => SukoonManeuver.arrive,
      ('roundabout' || 'rotary', _) => SukoonManeuver.roundabout,
      ('merge', _) => SukoonManeuver.merge,
      ('off ramp' || 'exit', _) => SukoonManeuver.exit,
      (_, 'left') => SukoonManeuver.turnLeft,
      (_, 'right') => SukoonManeuver.turnRight,
      (_, 'slight left') => SukoonManeuver.slightLeft,
      (_, 'slight right') => SukoonManeuver.slightRight,
      (_, 'sharp left') => SukoonManeuver.sharpLeft,
      (_, 'sharp right') => SukoonManeuver.sharpRight,
      (_, 'uturn') => SukoonManeuver.uTurn,
      _ => SukoonManeuver.straight,
    };
  }
}

/// خطوة اتجاهات واحدة.
class SukoonDirectionStep {
  const SukoonDirectionStep({
    required this.instructionAr,
    required this.distanceMeters,
    required this.duration,
    this.maneuver = SukoonManeuver.straight,
    this.streetAr,
  });

  final String instructionAr;
  final double distanceMeters;
  final Duration duration;
  final SukoonManeuver maneuver;
  final String? streetAr;
}

/// مسار كامل: خطوات + مجاميع + وقت وصول محسوب.
/// A full route: steps, totals and computed arrival time.
class SukoonRoute {
  const SukoonRoute({
    required this.steps,
    this.fromAr,
    this.toAr,
    this.trafficDelay = Duration.zero,
  });

  final List<SukoonDirectionStep> steps;
  final String? fromAr;
  final String? toAr;

  /// تأخير مروري إضافي فوق زمن الخطوات.
  final Duration trafficDelay;

  double get totalDistanceMeters => steps.fold<double>(
    0,
    (double sum, SukoonDirectionStep s) => sum + s.distanceMeters,
  );

  Duration get totalDuration =>
      steps.fold<Duration>(
        Duration.zero,
        (Duration sum, SukoonDirectionStep s) => sum + s.duration,
      ) +
      trafficDelay;

  /// وقت الوصول المتوقع من لحظة انطلاق معطاة.
  DateTime arrivalAt(DateTime departure) => departure.add(totalDuration);

  /// تقدّم الرحلة ٠..١ بعد قطع [elapsed] من زمنها.
  double progressAfter(Duration elapsed) {
    final int total = totalDuration.inSeconds;
    if (total <= 0) return 1;
    return (elapsed.inSeconds / total).clamp(0.0, 1.0);
  }

  /// مسار تجريبي: التحرير ← مدينة نصر (القاهرة).
  static const SukoonRoute mockCairo = SukoonRoute(
    fromAr: 'ميدان التحرير',
    toAr: 'مدينة نصر',
    trafficDelay: Duration(minutes: 6),
    steps: <SukoonDirectionStep>[
      SukoonDirectionStep(
        instructionAr: 'ابدأ من ميدان التحرير باتجاه كوبري قصر النيل',
        distanceMeters: 650,
        duration: Duration(minutes: 3),
        maneuver: SukoonManeuver.depart,
      ),
      SukoonDirectionStep(
        instructionAr: 'تابع على كورنيش النيل شمالًا',
        distanceMeters: 3200,
        duration: Duration(minutes: 7),
        streetAr: 'كورنيش النيل',
      ),
      SukoonDirectionStep(
        instructionAr: 'انعطف يمينًا إلى شارع رمسيس',
        distanceMeters: 1800,
        duration: Duration(minutes: 5),
        maneuver: SukoonManeuver.turnRight,
        streetAr: 'شارع رمسيس',
      ),
      SukoonDirectionStep(
        instructionAr: 'ادخل دوّار العباسية واخرج من المخرج الثاني',
        distanceMeters: 2400,
        duration: Duration(minutes: 6),
        maneuver: SukoonManeuver.roundabout,
      ),
      SukoonDirectionStep(
        instructionAr: 'تابع على طريق النصر حتى مدينة نصر',
        distanceMeters: 4600,
        duration: Duration(minutes: 9),
        streetAr: 'طريق النصر',
      ),
      SukoonDirectionStep(
        instructionAr: 'وصلت إلى مدينة نصر',
        distanceMeters: 0,
        duration: Duration.zero,
        maneuver: SukoonManeuver.arrive,
      ),
    ],
  );
}

/// تنسيق وقت وصول بالعربية: «١٠:٤٥ ص».
/// Arabic arrival-time label.
String sukoonArabicClock(DateTime time) {
  final bool morning = time.hour < 12;
  int hour = time.hour % 12;
  if (hour == 0) hour = 12;
  final String minute = time.minute.toString().padLeft(2, '0');
  return '${sukoonPlusArabicDigits(hour)}:'
      '${sukoonPlusArabicDigits(minute)} ${morning ? 'ص' : 'م'}';
}

/// بطاقة اتجاهات: ملخص وقت/مسافة/وصول + خط زمني للخطوات.
/// Directions card: time/distance/arrival summary + step timeline.
/// Pair it with a SukoonMap from sukoon_maps for the full experience.
class SukoonDirectionsCard extends StatelessWidget {
  const SukoonDirectionsCard({
    super.key,
    this.route = SukoonRoute.mockCairo,
    this.departure,
    this.currentStepIndex = 0,
    this.onStepTap,
    this.onStart,
  });

  final SukoonRoute route;

  /// لحظة الانطلاق لحساب الوصول (الافتراضي: الآن).
  final DateTime? departure;
  final int currentStepIndex;
  final void Function(int index, SukoonDirectionStep step)? onStepTap;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime arrival = route.arrivalAt(departure ?? DateTime.now());
    return SukoonPlusCard(
      titleAr: route.toAr == null ? 'الاتجاهات' : 'إلى ${route.toAr}',
      subtitleAr: route.fromAr == null ? null : 'من ${route.fromAr}',
      icon: Icons.directions_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              _EtaStat(
                icon: Icons.schedule_rounded,
                valueAr: sukoonPlusArabicDuration(route.totalDuration),
                labelAr: 'زمن الرحلة',
              ),
              _EtaStat(
                icon: Icons.route_rounded,
                valueAr: sukoonPlusArabicDistance(route.totalDistanceMeters),
                labelAr: 'المسافة',
              ),
              _EtaStat(
                icon: Icons.flag_rounded,
                valueAr: sukoonArabicClock(arrival),
                labelAr: 'الوصول المتوقع',
              ),
            ],
          ),
          if (route.trafficDelay > Duration.zero) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Icon(Icons.traffic_rounded, size: 16, color: scheme.error),
                const SizedBox(width: 6),
                Text(
                  'ازدحام يضيف '
                  '${sukoonPlusArabicDuration(route.trafficDelay)}',
                  style: TextStyle(color: scheme.error),
                ),
              ],
            ),
          ],
          const Divider(height: 24),
          for (int i = 0; i < route.steps.length; i++)
            _StepRow(
              step: route.steps[i],
              isCurrent: i == currentStepIndex,
              isLast: i == route.steps.length - 1,
              onTap: onStepTap == null
                  ? null
                  : () => onStepTap!(i, route.steps[i]),
            ),
          if (onStart != null) ...<Widget>[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.navigation_rounded),
              label: const Text('ابدأ الملاحة'),
            ),
          ],
        ],
      ),
    );
  }
}

class _EtaStat extends StatelessWidget {
  const _EtaStat({
    required this.icon,
    required this.valueAr,
    required this.labelAr,
  });

  final IconData icon;
  final String valueAr;
  final String labelAr;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return Expanded(
      child: Column(
        children: <Widget>[
          Icon(icon, color: scheme.primary, size: 20),
          const SizedBox(height: 4),
          Text(
            valueAr,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            labelAr,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.isCurrent,
    required this.isLast,
    this.onTap,
  });

  final SukoonDirectionStep step;
  final bool isCurrent;
  final bool isLast;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SukoonRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    step.maneuver.icon,
                    size: 18,
                    color: isCurrent
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
                ),
                if (!isLast)
                  Container(width: 2, height: 22, color: scheme.outlineVariant),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    step.instructionAr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                  if (step.distanceMeters > 0)
                    Text(
                      '${sukoonPlusArabicDistance(step.distanceMeters)} · '
                      '${sukoonPlusArabicDuration(step.duration)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
