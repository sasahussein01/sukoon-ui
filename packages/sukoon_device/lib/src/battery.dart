// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// SukoonBattery — battery level/state in two lines, wired straight
// into Sukoon's adaptive effects: the lower the charge (and the more
// power-saving is on), the calmer glass / shaders / motion become.

import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

import 'device_common.dart';

/// Sukoon's own battery state (mirrors battery_plus, Arabic-labelled).
enum SukoonBatteryState {
  full('مشحونة بالكامل'),
  charging('يتم الشحن'),
  connectedNotCharging('متصلة بالطاقة'),
  discharging('تعمل بالبطارية'),
  unknown('غير معروفة');

  const SukoonBatteryState(this.arabicLabel);

  /// Arabic display name.
  final String arabicLabel;

  /// True while external power is attached (charging / full / held).
  bool get isPluggedIn =>
      this == SukoonBatteryState.charging ||
      this == SukoonBatteryState.full ||
      this == SukoonBatteryState.connectedNotCharging;
}

/// One battery reading plus everything Sukoon needs to react to it.
class SukoonBatterySnapshot {
  const SukoonBatterySnapshot({
    this.level,
    this.state = SukoonBatteryState.unknown,
    this.powerSaveMode = false,
  });

  /// Charge percent 0–100, or null when the platform won't say
  /// (desktop without a battery, tests, …).
  final int? level;

  /// Charging state.
  final SukoonBatteryState state;

  /// OS battery-saver is on.
  final bool powerSaveMode;

  /// Whether the platform reported anything at all.
  bool get isAvailable => level != null;

  /// Effect budget for this reading (core Sukoon thresholds, softened
  /// while plugged in, tightened in power-save mode).
  SukoonEffectBudget get effectBudget => SukoonBattery.budgetFor(
    level: level,
    pluggedIn: state.isPluggedIn,
    powerSaveMode: powerSaveMode,
  );

  /// Single 0..1 intensity for glass, shaders and decorative motion.
  double get effectIntensity => SukoonBattery.intensityFor(
    level: level,
    pluggedIn: state.isPluggedIn,
    powerSaveMode: powerSaveMode,
  );

  /// «٨٥٪ — يتم الشحن» style label (Arabic digits).
  String get arabicLabel => level == null
      ? 'البطارية ${state.arabicLabel}'
      : '${sukoonArabicDigits(level!)}٪ — ${state.arabicLabel}';

  /// Material icon matching level + charging state.
  IconData get icon {
    if (state.isPluggedIn) return Icons.battery_charging_full_rounded;
    final int? l = level;
    if (l == null) return Icons.battery_unknown_rounded;
    if (l >= 90) return Icons.battery_full_rounded;
    if (l >= 60) return Icons.battery_5_bar_rounded;
    if (l >= 40) return Icons.battery_4_bar_rounded;
    if (l >= 25) return Icons.battery_3_bar_rounded;
    if (l >= 12) return Icons.battery_2_bar_rounded;
    return Icons.battery_alert_rounded;
  }

  @override
  bool operator ==(Object other) =>
      other is SukoonBatterySnapshot &&
      other.level == level &&
      other.state == state &&
      other.powerSaveMode == powerSaveMode;

  @override
  int get hashCode => Object.hash(level, state, powerSaveMode);

  @override
  String toString() =>
      'SukoonBatterySnapshot(level: $level, state: $state, '
      'powerSaveMode: $powerSaveMode)';
}

/// Battery in two lines:
///
/// ```dart
/// final snap = await SukoonBattery.current();
/// SukoonBattery.watch().listen((s) => print(s.effectIntensity));
/// final sub = SukoonBattery.bindAdaptive(adaptive); // effects follow charge
/// ```
///
/// Every call is guarded: unsupported platforms report an
/// [SukoonBatterySnapshot] with `level == null` and full intensity.
abstract final class SukoonBattery {
  static Battery? _battery;

  static Battery get _plugin => _battery ??= Battery();

  /// Pure intensity mapping (0..1), unit-tested:
  ///
  /// * unknown level → 1.0 (assume the best, stay beautiful)
  /// * ≥50% → 1.0, 35–49% → 0.85, 20–34% → 0.55,
  ///   15–19% → 0.40, <15% → 0.20
  /// * plugged in lifts the floor to 0.85 (0.55 under 10%)
  /// * power-save mode caps intensity at 0.20
  static double intensityFor({
    int? level,
    bool pluggedIn = false,
    bool powerSaveMode = false,
  }) {
    if (powerSaveMode) return 0.2;
    if (level == null) return 1.0;
    final int l = level.clamp(0, 100);
    double base = switch (l) {
      >= 50 => 1.0,
      >= 35 => 0.85,
      >= 20 => 0.55,
      >= 15 => 0.4,
      _ => 0.2,
    };
    if (pluggedIn) {
      final double floor = l < 10 ? 0.55 : 0.85;
      if (base < floor) base = floor;
    }
    return base;
  }

  /// Pure budget mapping aligned with core
  /// [SukoonBatteryAwareness.budgetForLevel] (≥35 full, 15–34 reduced,
  /// <15 minimal), with plugged-in / power-save adjustments.
  static SukoonEffectBudget budgetFor({
    int? level,
    bool pluggedIn = false,
    bool powerSaveMode = false,
  }) {
    if (powerSaveMode) return SukoonEffectBudget.minimal;
    if (level == null) return SukoonEffectBudget.full;
    final int l = level.clamp(0, 100);
    if (pluggedIn && l >= 10) return SukoonEffectBudget.full;
    return SukoonBatteryAwareness.budgetForLevel(l);
  }

  /// Maps a battery_plus state onto [SukoonBatteryState]. Pure.
  static SukoonBatteryState mapState(BatteryState state) => switch (state) {
    BatteryState.full => SukoonBatteryState.full,
    BatteryState.charging => SukoonBatteryState.charging,
    BatteryState.connectedNotCharging =>
      SukoonBatteryState.connectedNotCharging,
    BatteryState.discharging => SukoonBatteryState.discharging,
    BatteryState.unknown => SukoonBatteryState.unknown,
  };

  /// One guarded reading. Never throws.
  static Future<SukoonBatterySnapshot> current() async {
    final int? level = await sukoonDeviceGuard<int?>(
      () async => (await _plugin.batteryLevel).clamp(0, 100),
      null,
    );
    final SukoonBatteryState state = await sukoonDeviceGuard(
      () async => mapState(await _plugin.batteryState),
      SukoonBatteryState.unknown,
    );
    final bool powerSave = await sukoonDeviceGuard(
      () => _plugin.isInBatterySaveMode,
      false,
    );
    return SukoonBatterySnapshot(
      level: level,
      state: state,
      powerSaveMode: powerSave,
    );
  }

  /// Live readings: emits immediately, on every charging-state change,
  /// and every [pollInterval] (battery_plus only streams state, so the
  /// level is polled). Duplicate readings are suppressed. Errors from
  /// the platform become an "unknown" snapshot, never a stream error.
  static Stream<SukoonBatterySnapshot> watch({
    Duration pollInterval = const Duration(seconds: 30),
  }) {
    late StreamController<SukoonBatterySnapshot> controller;
    StreamSubscription<BatteryState>? stateSub;
    Timer? timer;
    SukoonBatterySnapshot? last;

    Future<void> emit() async {
      final SukoonBatterySnapshot snap = await current();
      if (controller.isClosed || snap == last) return;
      last = snap;
      controller.add(snap);
    }

    controller = StreamController<SukoonBatterySnapshot>(
      onListen: () {
        unawaited(emit());
        stateSub = sukoonDeviceGuardSync<StreamSubscription<BatteryState>?>(
          () => _plugin.onBatteryStateChanged.listen(
            (_) => unawaited(emit()),
            onError: (Object _) {},
          ),
          null,
        );
        timer = Timer.periodic(pollInterval, (_) => unawaited(emit()));
      },
      onCancel: () async {
        timer?.cancel();
        await stateSub?.cancel();
      },
    );
    return controller.stream;
  }

  /// Feeds live charge into a [SukoonAdaptiveController] so glass,
  /// shaders and motion calm down as the battery drains (and recover
  /// while charging). Optionally pops a low-battery Island once per
  /// drop under [lowThreshold]. Cancel the returned subscription to
  /// stop (the last override stays until you clear
  /// `adaptive.batteryOverride`).
  static StreamSubscription<SukoonBatterySnapshot> bindAdaptive(
    SukoonAdaptiveController adaptive, {
    BuildContext? context,
    bool islandOnLow = true,
    int lowThreshold = 15,
    Duration pollInterval = const Duration(seconds: 30),
  }) {
    bool warned = false;
    late StreamSubscription<SukoonBatterySnapshot> sub;
    sub = watch(pollInterval: pollInterval).listen((snap) {
      adaptive.batteryOverride = snap.level;
      final int? level = snap.level;
      if (level == null) return;
      if (level >= lowThreshold + 5 || snap.state.isPluggedIn) {
        warned = false;
      }
      if (islandOnLow &&
          !warned &&
          level < lowThreshold &&
          !snap.state.isPluggedIn &&
          context != null &&
          context.mounted) {
        warned = true;
        sukoonDeviceNotify(
          context,
          id: 'sukoon-device-battery-low',
          title: 'البطارية منخفضة',
          body:
              'تبقّى ${sukoonArabicDigits(level)}٪ — خفّفنا التأثيرات للحفاظ على الطاقة',
          icon: Icons.battery_alert_rounded,
          category: 'البطارية',
          priority: SukoonNotifyPriority.high,
        );
      }
    });
    // Clear the override when the caller cancels.
    final Future<void> done = sub.asFuture<void>();
    unawaited(
      done.whenComplete(() {
        adaptive.batteryOverride = null;
      }),
    );
    return sub;
  }
}

/// A calm battery chip that follows [SukoonBattery.watch] — icon,
/// Arabic percent and charging state. Shows «—» on platforms without
/// a battery instead of crashing.
class SukoonBatteryIndicator extends StatelessWidget {
  const SukoonBatteryIndicator({super.key, this.showLabel = true});

  /// Show the percent text next to the icon.
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return StreamBuilder<SukoonBatterySnapshot>(
      stream: SukoonBattery.watch(),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<SukoonBatterySnapshot> snapshot,
          ) {
            final SukoonBatterySnapshot snap =
                snapshot.data ?? const SukoonBatterySnapshot();
            final bool low =
                (snap.level ?? 100) < 15 && !snap.state.isPluggedIn;
            final Color color = low
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant;
            return Semantics(
              label: snap.arabicLabel,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(snap.icon, size: 20, color: color),
                  if (showLabel) ...<Widget>[
                    const SizedBox(width: SukoonSpacing.xxs),
                    Text(
                      snap.level == null
                          ? '—'
                          : '${sukoonArabicDigits(snap.level!)}٪',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
    );
  }
}
